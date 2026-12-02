package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.KnowledgeDocument;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.entity.ProductOption;
import com.phuquy.furniture.entity.ProductOptionValue;
import com.phuquy.furniture.entity.ProductSpecification;
import com.phuquy.furniture.entity.ProductVariant;
import com.phuquy.furniture.repository.KnowledgeDocumentRepository;
import com.phuquy.furniture.repository.ProductOptionRepository;
import com.phuquy.furniture.repository.ProductOptionValueRepository;
import com.phuquy.furniture.repository.ProductRepository;
import com.phuquy.furniture.repository.ProductSpecificationRepository;
import com.phuquy.furniture.repository.ProductVariantRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.Normalizer;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class RagService {

    private final ProductRepository productRepository;
    private final ProductOptionRepository productOptionRepository;
    private final ProductOptionValueRepository productOptionValueRepository;
    private final ProductSpecificationRepository productSpecificationRepository;
    private final ProductVariantRepository productVariantRepository;

    @Autowired(required = false)
    private KnowledgeDocumentRepository knowledgeDocumentRepository;

    public static final int VECTOR_DIM = 128;
    private final Map<Long, float[]> vectorCache = new ConcurrentHashMap<>();
    private final Map<Long, float[]> knowledgeVectorCache = new ConcurrentHashMap<>();

    private static final Set<String> STOP_WORDS = Set.of(
            "la", "va", "cua", "cho", "cac", "nhung", "mot", "co", "khong", "duoc",
            "toi", "ban", "em", "anh", "chi", "minh", "muon", "can", "tim", "tu", "van",
            "xem", "hoi", "shop", "ad", "oi", "voi", "o", "trong", "tai", "nao", "gi", "sao"
    );

    @PostConstruct
    public void initEmbeddings() {
        try {
            ensureProductEmbeddings();
            ensureKnowledgeEmbeddings();
        } catch (Exception e) {
            log.warn("Không thể khởi tạo embeddings tự động khi khởi động: {}", e.getMessage());
        }
    }

    /**
     * Đồng bộ hóa và sinh Vector Embedding cho các sản phẩm chưa có
     */
    @Transactional
    public void ensureProductEmbeddings() {
        List<Product> products = productRepository.findByIsActiveTrue();
        int generatedCount = 0;
        for (Product p : products) {
            float[] vec;
            if (p.getEmbedding() != null && !p.getEmbedding().isBlank()) {
                vec = parseVector(p.getEmbedding());
            } else {
                String text = buildRichRagContext(p);
                vec = generateDenseEmbedding(text);
                p.setEmbedding(vectorToString(vec));
                productRepository.save(p);
                generatedCount++;
            }
            if (vec != null && p.getId() != null) {
                vectorCache.put(p.getId(), vec);
            }
        }
        log.info("RAG Vector Index: Đã nạp {} sản phẩm vào Vector Cache (Tạo mới: {})", products.size(), generatedCount);
    }

    /**
     * Đồng bộ hóa ngay lập tức Vector Embedding khi Admin thêm mới hoặc chỉnh sửa sản phẩm
     */
    public void refreshProductEmbedding(Product product) {
        if (product == null || product.getId() == null) return;
        float[] vec = generateDenseEmbedding(buildRichRagContext(product));
        product.setEmbedding(vectorToString(vec));
        productRepository.save(product);
        vectorCache.put(product.getId(), vec);
        log.info("Đã đồng bộ Vector Embedding thời gian thực cho sản phẩm ID={}", product.getId());
    }

    /**
     * Tái sinh toàn bộ Vector Embedding cho mọi sản phẩm đang hoạt động.
     * Dùng sau khi bổ sung option / biến thể / thông số kỹ thuật hàng loạt.
     */
    @Transactional
    public int regenerateAllEmbeddings() {
        List<Product> products = productRepository.findByIsActiveTrue();
        int count = 0;
        for (Product p : products) {
            try {
                float[] vec = generateDenseEmbedding(buildRichRagContext(p));
                if (vec != null) {
                    p.setEmbedding(vectorToString(vec));
                    productRepository.save(p);
                    vectorCache.put(p.getId(), vec);
                    count++;
                }
            } catch (Exception e) {
                log.warn("Lỗi tái sinh embedding cho sản phẩm {}: {}", p.getId(), e.getMessage());
            }
        }
        log.info("Đã tái sinh {} vector embedding cho sản phẩm", count);
        return count;
    }

    /**
     * Xây dựng văn bản context RAG đầy đủ cho sản phẩm, bao gồm:
     * thông tin cơ bản + các lựa chọn cấu hình (màu sắc/chất liệu/kích thước)
     * + biến thể SKU + bảng thông số kỹ thuật.
     *
     * <p>Nhờ vậy chatbot Groq biết đầy đủ các phiên bản sản phẩm để tư vấn chính xác.
     */
    @Transactional(readOnly = true)
    public String buildRichRagContext(Product product) {
        if (product == null) return "";

        StringBuilder sb = new StringBuilder(product.toRagContextText());

        try {
            // 1. Các lựa chọn cấu hình (option groups + values)
            List<ProductOption> options =
                    productOptionRepository.findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(product.getId());
            if (!options.isEmpty()) {
                sb.append("\n\nCÁC LỰA CHỌN CẤU HÌNH:");
                for (ProductOption option : options) {
                    List<ProductOptionValue> values = productOptionValueRepository
                            .findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(option.getId());
                    if (values.isEmpty()) continue;

                    sb.append("\n- ").append(option.getName()).append(": ");
                    sb.append(values.stream()
                            .map(v -> v.getName() + (v.getPriceDelta() != null && v.getPriceDelta().signum() != 0
                                    ? " (chênh lệch " + v.getPriceDelta().longValue() + " đ)" : ""))
                            .collect(Collectors.joining(", ")));
                }
            }
        } catch (Exception e) {
            log.debug("Không tải được option cho sản phẩm {}: {}", product.getId(), e.getMessage());
        }

        try {
            // 2. Biến thể SKU (màu sắc / chất liệu / kích thước với giá riêng)
            List<ProductVariant> variants =
                    productVariantRepository.findByProductIdAndIsActiveTrueOrderByIdAsc(product.getId());
            if (!variants.isEmpty()) {
                sb.append("\n\nBIẾN THỂ SẢN PHẨM (SKU):");
                for (ProductVariant v : variants) {
                    sb.append("\n- ").append(v.getDisplayLabel());
                    if (v.getPrice() != null) {
                        sb.append(" | Giá: ").append(v.getPrice().toPlainString()).append(" đ");
                    }
                    if (v.getDiscountPrice() != null) {
                        sb.append(" (ưu đãi ").append(v.getDiscountPrice().toPlainString()).append(" đ)");
                    }
                    if (v.getStockQuantity() != null) {
                        sb.append(" | Tồn kho: ").append(v.getStockQuantity());
                    }
                }
            }
        } catch (Exception e) {
            log.debug("Không tải được biến thể cho sản phẩm {}: {}", product.getId(), e.getMessage());
        }

        try {
            // 3. Bảng thông số kỹ thuật
            List<ProductSpecification> specs =
                    productSpecificationRepository.findByProductIdOrderByDisplayOrderAsc(product.getId());
            if (!specs.isEmpty()) {
                sb.append("\n\nTHÔNG SỐ KỸ THUẬT:");
                for (ProductSpecification spec : specs) {
                    sb.append("\n- ").append(spec.getSpecKey()).append(": ").append(spec.getSpecValue());
                }
            }
        } catch (Exception e) {
            log.debug("Không tải được thông số cho sản phẩm {}: {}", product.getId(), e.getMessage());
        }

        return sb.toString();
    }

    public void evictProductEmbedding(Long productId) {
        if (productId != null) {
            vectorCache.remove(productId);
        }
    }

    /**
     * Khởi tạo và lập chỉ mục Vector cho Kho Tri Thức (Unstructured Knowledge Base)
     */
    @Transactional
    public void ensureKnowledgeEmbeddings() {
        if (knowledgeDocumentRepository == null) return;
        List<KnowledgeDocument> docs = knowledgeDocumentRepository.findByIsActiveTrueOrderByIdDesc();
        if (docs.isEmpty()) {
            seedDefaultKnowledgeDocs();
            docs = knowledgeDocumentRepository.findByIsActiveTrueOrderByIdDesc();
        }
        for (KnowledgeDocument doc : docs) {
            float[] vec;
            if (doc.getEmbedding() != null && !doc.getEmbedding().isBlank()) {
                vec = parseVector(doc.getEmbedding());
            } else {
                vec = generateDenseEmbedding(doc.getTitle() + " " + doc.getCategory() + " " + doc.getContent());
                doc.setEmbedding(vectorToString(vec));
                knowledgeDocumentRepository.save(doc);
            }
            if (vec != null && doc.getId() != null) {
                knowledgeVectorCache.put(doc.getId(), vec);
            }
        }
        log.info("RAG Knowledge Base: Đã nạp {} tài liệu tri thức vào Vector Index.", docs.size());
    }

    private void seedDefaultKnowledgeDocs() {
        List<KnowledgeDocument> defaults = List.of(
                KnowledgeDocument.builder()
                        .title("Hướng dẫn bảo dưỡng Sofa Da Bò Ý tự nhiên")
                        .category("BẢO DƯỠNG")
                        .content("Da bò Ý thuộc thảo mộc tự nhiên cần tránh ánh nắng gắt trực tiếp và nguồn nhiệt cao. Định kỳ 3-6 tháng nên dùng khăn mềm ẩm lau sạch bụi và thoa kem dưỡng da chuyên dụng. Showroom Phú Quý hỗ trợ bảo dưỡng da định kỳ miễn phí tại nhà trong 3 năm đầu.")
                        .isActive(true)
                        .build(),
                KnowledgeDocument.builder()
                        .title("Chính sách Bảo hành 3 Năm & Đổi trả 30 Ngày")
                        .category("CHÍNH SÁCH")
                        .content("Toàn bộ nội thất gỗ óc chó, gỗ sồi và khung sofa tại Phú Quý được bảo hành kết cấu 3-5 năm. Khách hàng được quyền đổi mẫu/màu hoặc trả hàng hoàn tiền 100% trong vòng 30 ngày nếu phát sinh lỗi kỹ thuật sản xuất.")
                        .isActive(true)
                        .build(),
                KnowledgeDocument.builder()
                        .title("Tư vấn Phong thủy & Bố trí Phòng khách cao cấp")
                        .category("PHONG THỦY")
                        .content("Sofa phòng khách nên đặt tựa lưng vào tường vững chắc (tạo thế Tọa Sơn), tránh đặt ngay dưới xà ngang hoặc đối diện trực tiếp cửa chính. Gam màu Nâu Cognac, Kem Ivory và Gỗ Óc Chó mang lại vượng khí ấm áp cho gia chủ mệnh Thổ và Mộc.")
                        .isActive(true)
                        .build()
        );
        for (KnowledgeDocument d : defaults) {
            d.setEmbedding(vectorToString(generateDenseEmbedding(d.getTitle() + " " + d.getCategory() + " " + d.getContent())));
            knowledgeDocumentRepository.save(d);
        }
    }

    @Transactional(readOnly = true)
    public List<KnowledgeDocument> getAllKnowledgeDocuments() {
        if (knowledgeDocumentRepository == null) return Collections.emptyList();
        return knowledgeDocumentRepository.findByIsActiveTrueOrderByIdDesc();
    }

    @Transactional
    public KnowledgeDocument ingestKnowledgeDocument(String title, String category, String content) {
        if (knowledgeDocumentRepository == null) {
            throw new IllegalStateException("KnowledgeDocumentRepository chưa sẵn sàng");
        }
        float[] vec = generateDenseEmbedding(title + " " + (category != null ? category : "") + " " + content);
        KnowledgeDocument doc = KnowledgeDocument.builder()
                .title(title.trim())
                .category(category != null && !category.isBlank() ? category.trim().toUpperCase() : "CẨM NANG")
                .content(content.trim())
                .embedding(vectorToString(vec))
                .isActive(true)
                .build();
        KnowledgeDocument saved = knowledgeDocumentRepository.save(doc);
        knowledgeVectorCache.put(saved.getId(), vec);
        return saved;
    }

    @Transactional
    public void deleteKnowledgeDocument(Long id) {
        if (knowledgeDocumentRepository == null) return;
        knowledgeDocumentRepository.findById(id).ifPresent(doc -> {
            doc.setIsActive(false);
            knowledgeDocumentRepository.save(doc);
            knowledgeVectorCache.remove(id);
        });
    }

    @Transactional(readOnly = true)
    public List<KnowledgeDocument> retrieveRelevantKnowledge(String query, int topK) {
        if (knowledgeDocumentRepository == null || query == null || query.isBlank()) {
            return Collections.emptyList();
        }
        List<KnowledgeDocument> docs = knowledgeDocumentRepository.findByIsActiveTrueOrderByIdDesc();
        if (docs.isEmpty()) return Collections.emptyList();

        float[] qVec = generateDenseEmbedding(query);
        return docs.stream()
                .map(d -> {
                    float[] dVec = knowledgeVectorCache.getOrDefault(d.getId(),
                            d.getEmbedding() != null ? parseVector(d.getEmbedding()) : generateDenseEmbedding(d.getTitle() + " " + d.getContent()));
                    double sim = computeCosineSimilarity(qVec, dVec);
                    return new AbstractMap.SimpleEntry<>(d, sim);
                })
                .filter(e -> e.getValue() > 0.12)
                .sorted((a, b) -> Double.compare(b.getValue(), a.getValue()))
                .limit(topK)
                .map(Map.Entry::getKey)
                .collect(Collectors.toList());
    }

    public String buildKnowledgeContext(List<KnowledgeDocument> docs) {
        if (docs == null || docs.isEmpty()) return "";
        StringBuilder sb = new StringBuilder("\n[CẨM NANG TRI THỨC & CHÍNH SÁCH SHOWROOM PHÚ QUÝ]:\n");
        for (KnowledgeDocument d : docs) {
            sb.append("• **").append(d.getTitle()).append("** (").append(d.getCategory()).append("): ")
              .append(d.getContent()).append("\n");
        }
        return sb.toString();
    }

    /**
     * Truy xuất các sản phẩm nội thất phù hợp nhất với câu hỏi người dùng bằng thuật toán Hybrid RRF Search
     */
    @Transactional(readOnly = true)
    public List<Product> retrieveRelevantProducts(String query, int topK) {
        return retrieveHybridRrfProducts(query, topK);
    }

    /**
     * Tìm kiếm kết hợp (Hybrid Search) qua thuật toán Reciprocal Rank Fusion (RRF)
     */
    @Transactional(readOnly = true)
    public List<Product> retrieveHybridRrfProducts(String query, int topK) {
        List<Product> allProducts = productRepository.findByIsActiveTrue();
        if (allProducts.isEmpty()) {
            return Collections.emptyList();
        }

        // 1. Sparse BM25 Search
        List<ProductScore> bm25List = searchBm25(allProducts, query, allProducts.size());

        // 2. Dense Vector Search (Cosine Similarity)
        List<ProductScore> vectorList = searchVectorCosine(allProducts, query, allProducts.size());

        // 3. Reciprocal Rank Fusion (K=60)
        final int K = 60;
        Map<Long, Double> rrfMap = new HashMap<>();
        Map<Long, Product> productMap = allProducts.stream()
                .collect(Collectors.toMap(Product::getId, p -> p, (a, b) -> a));

        for (int rank = 0; rank < bm25List.size(); rank++) {
            Long pid = bm25List.get(rank).product.getId();
            double rrfScore = 1.0 / (K + rank + 1);
            rrfMap.merge(pid, rrfScore, Double::sum);
        }

        for (int rank = 0; rank < vectorList.size(); rank++) {
            Long pid = vectorList.get(rank).product.getId();
            double rrfScore = 1.0 / (K + rank + 1);
            rrfMap.merge(pid, rrfScore, Double::sum);
        }

        // 4. Boost theo ngân sách nếu người dùng có nhắc đến tầm giá
        String normQuery = removeAccents(query.toLowerCase());
        Double budget = extractBudget(normQuery);

        // 4b. Boost trực tiếp cho sản phẩm có tên chứa từ khóa đặc biệt trong câu hỏi
        // (vd: "Sofa góc Florence" -> ưu tiên sản phẩm có "Florence" trong tên).
        // RRF chỉ dùng thứ hạng nên cần cộng thêm điểm trực tiếp ở bước này.
        Map<Long, Double> nameMatchBonus = new HashMap<>();
        for (String term : extractDistinctiveTerms(normQuery, allProducts)) {
            for (Product p : allProducts) {
                String nameNorm = removeAccents(p.getName().toLowerCase());
                String slugNorm = p.getSlug() != null
                        ? removeAccents(p.getSlug().toLowerCase()) : "";
                if (nameNorm.contains(term) || slugNorm.contains(term)) {
                    nameMatchBonus.merge(p.getId(), 0.5, Double::sum);
                }
            }
        }
        rrfMap.forEach((pid, score) ->
                rrfMap.merge(pid, nameMatchBonus.getOrDefault(pid, 0.0), Double::sum));

        return rrfMap.entrySet().stream()
                .sorted((e1, e2) -> {
                    double s1 = e1.getValue();
                    double s2 = e2.getValue();

                    if (budget != null) {
                        Product p1 = productMap.get(e1.getKey());
                        Product p2 = productMap.get(e2.getKey());
                        s1 += calculateBudgetBonus(p1, normQuery, budget);
                        s2 += calculateBudgetBonus(p2, normQuery, budget);
                    }
                    return Double.compare(s2, s1);
                })
                .limit(topK)
                .map(e -> productMap.get(e.getKey()))
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm BM25 thật với TF-IDF và chuẩn hóa độ dài văn bản
     */
    public List<ProductScore> searchBm25(List<Product> products, String query, int topK) {
        String cleanQuery = removeAccents(query.toLowerCase());
        Set<String> queryTerms = tokenize(cleanQuery);
        if (queryTerms.isEmpty()) {
            return products.stream().limit(topK).map(p -> new ProductScore(p, 0.0)).collect(Collectors.toList());
        }

        // Tính độ dài trung bình của tài liệu
        double totalLen = 0;
        Map<Product, List<String>> tokenizedDocs = new HashMap<>();
        Map<Product, String> corpusMap = new HashMap<>();
        for (Product p : products) {
            String corpus = removeAccents(buildSearchableCorpus(p).toLowerCase());
            List<String> docTokens = Arrays.asList(corpus.split("\\s+"));
            tokenizedDocs.put(p, docTokens);
            corpusMap.put(p, corpus);
            totalLen += docTokens.size();
        }
        double avgDocLen = products.isEmpty() ? 1.0 : totalLen / products.size();

        // Tính IDF cho mỗi term
        int N = products.size();
        Map<String, Double> idfMap = new HashMap<>();
        for (String term : queryTerms) {
            if (term.length() < 2 || STOP_WORDS.contains(term)) continue;
            long docCount = tokenizedDocs.values().stream()
                    .filter(tokens -> tokens.contains(term))
                    .count();
            double idf = Math.log(1.0 + (N - docCount + 0.5) / (docCount + 0.5));
            idfMap.put(term, Math.max(idf, 0.1));
        }

        // Tính BM25: score = sum(IDF * (TF * (k1 + 1)) / (TF + k1 * (1 - b + b * (docLen / avgDocLen))))
        final double k1 = 1.2;
        final double b = 0.75;
        List<ProductScore> scores = new ArrayList<>();

        for (Product p : products) {
            List<String> docTokens = tokenizedDocs.get(p);
            int docLen = docTokens != null ? docTokens.size() : 1;
            double score = 0.0;

            for (Map.Entry<String, Double> entry : idfMap.entrySet()) {
                String term = entry.getKey();
                double idf = entry.getValue();
                long tf = docTokens.stream().filter(t -> t.equals(term) || t.contains(term)).count();
                if (tf > 0) {
                    double numerator = tf * (k1 + 1.0);
                    double denominator = tf + k1 * (1.0 - b + b * (docLen / avgDocLen));
                    score += idf * (numerator / denominator);

                    // Boost tên sản phẩm
                    String nameNorm = removeAccents(p.getName().toLowerCase());
                    if (nameNorm.contains(term)) {
                        score += idf * 2.5;
                    }
                    if (p.getSlug() != null && removeAccents(p.getSlug().toLowerCase()).contains(term)) {
                        score += idf * 2.0;
                    }
                }
            }
            if (Boolean.TRUE.equals(p.getIsFeatured())) {
                score += 0.3;
            }
            scores.add(new ProductScore(p, score));
        }

        // Boost khi tên sản phẩm chứa nguyên cụm từ trong câu hỏi
        // (vd: hỏi "Sofa góc Florence" -> sản phẩm có "Florence" trong tên)
        for (String phrase : extractPhrases(cleanQuery)) {
            if (phrase.length() < 4) continue;
            for (ProductScore ps : scores) {
                String nameNorm = removeAccents(ps.product.getName().toLowerCase());
                if (nameNorm.contains(phrase)) {
                    ps.score += 8.0;
                } else if (ps.product.getSlug() != null
                        && removeAccents(ps.product.getSlug().toLowerCase()).contains(phrase)) {
                    ps.score += 5.0;
                }
            }
        }

        // Boost mạnh cho từ đặc biệt (tên riêng / mã sản phẩm) trong câu hỏi
        for (String term : extractDistinctiveTerms(cleanQuery, products)) {
            for (ProductScore ps : scores) {
                String nameNorm = removeAccents(ps.product.getName().toLowerCase());
                String slugNorm = ps.product.getSlug() != null
                        ? removeAccents(ps.product.getSlug().toLowerCase()) : "";
                if (nameNorm.contains(term) || slugNorm.contains(term)) {
                    ps.score += 12.0;
                }
            }
        }

        return scores.stream()
                .sorted((a, bScore) -> Double.compare(bScore.score, a.score))
                .limit(topK)
                .collect(Collectors.toList());
    }

    private String buildSearchableCorpus(Product p) {
        StringBuilder sb = new StringBuilder();
        sb.append(p.getName()).append(' ');
        if (p.getSlug() != null) sb.append(p.getSlug()).append(' ');
        if (p.getColor() != null) sb.append(p.getColor()).append(' ');
        if (p.getMaterial() != null) sb.append(p.getMaterial()).append(' ');
        if (p.getDimensions() != null) sb.append(p.getDimensions()).append(' ');
        if (p.getDescription() != null) sb.append(p.getDescription()).append(' ');
        if (p.getCategory() != null) sb.append(p.getCategory().getName()).append(' ');

        if (p.getId() != null) {
            try {
                for (ProductOption option : productOptionRepository
                        .findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(p.getId())) {
                    sb.append(option.getName()).append(' ');
                    for (ProductOptionValue v : productOptionValueRepository
                            .findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(option.getId())) {
                        sb.append(v.getName()).append(' ');
                    }
                }
            } catch (Exception ignored) {
            }
            try {
                for (ProductVariant v : productVariantRepository
                        .findByProductIdAndIsActiveTrueOrderByIdAsc(p.getId())) {
                    sb.append(v.getColorName()).append(' ');
                    if (v.getMaterialName() != null) sb.append(v.getMaterialName()).append(' ');
                    if (v.getDimensions() != null) sb.append(v.getDimensions()).append(' ');
                }
            } catch (Exception ignored) {
            }
            try {
                for (ProductSpecification s : productSpecificationRepository
                        .findByProductIdOrderByDisplayOrderAsc(p.getId())) {
                    sb.append(s.getSpecKey()).append(' ').append(s.getSpecValue()).append(' ');
                }
            } catch (Exception ignored) {
            }
        }
        return sb.toString();
    }

    private List<String> extractPhrases(String normalizedQuery) {
        List<String> phrases = new ArrayList<>();
        String[] words = normalizedQuery.split("\\s+");
        for (int n = 4; n >= 2; n--) {
            for (int i = 0; i + n <= words.length; i++) {
                StringBuilder sb = new StringBuilder();
                for (int j = 0; j < n; j++) {
                    if (j > 0) sb.append(' ');
                    sb.append(words[i + j]);
                }
                String phrase = sb.toString().trim();
                if (phrase.length() >= 4 && !STOP_WORDS.contains(phrase)) {
                    phrases.add(phrase);
                }
            }
        }
        return phrases;
    }

    /**
     * Trích các từ đặc biệt trong câu hỏi (tên riêng / mã sản phẩm) dựa trên độ hiếm
     * trong toàn bộ tên sản phẩm. Ví dụ: "florence" chỉ xuất hiện ở 1 sản phẩm -> rất đặc biệt.
     */
    private List<String> extractDistinctiveTerms(String normalizedQuery, List<Product> products) {
        Set<String> corpus = new HashSet<>();
        for (Product p : products) {
            String name = removeAccents(p.getName().toLowerCase());
            corpus.addAll(Arrays.asList(name.split("\\s+")));
            if (p.getSlug() != null) {
                corpus.addAll(Arrays.asList(removeAccents(p.getSlug().toLowerCase()).split("[^a-z0-9]+")));
            }
        }

        List<String> distinctive = new ArrayList<>();
        for (String word : normalizedQuery.split("\\s+")) {
            if (word.length() < 4 || STOP_WORDS.contains(word)) continue;
            int freq = 0;
            for (String c : corpus) {
                if (c.contains(word)) freq++;
            }
            // Chỉ giữ từ xuất hiện rất hiếm -> gần như chắc chắn là tên riêng
            if (freq > 0 && freq <= 2) {
                distinctive.add(word);
            }
        }
        return distinctive;
    }

    /**
     * Tìm kiếm Cosine Similarity trên Vector Embeddings thật
     */
    public List<ProductScore> searchVectorCosine(List<Product> products, String query, int topK) {
        float[] queryVec = generateDenseEmbedding(query);
        List<ProductScore> scores = new ArrayList<>();

        for (Product p : products) {
            float[] prodVec = vectorCache.get(p.getId());
            if (prodVec == null) {
                if (p.getEmbedding() != null && !p.getEmbedding().isBlank()) {
                    prodVec = parseVector(p.getEmbedding());
                } else {
                    prodVec = generateDenseEmbedding(buildRichRagContext(p));
                }
                if (prodVec != null && p.getId() != null) {
                    vectorCache.put(p.getId(), prodVec);
                }
            }

            double cosineSim = 0.0;
            if (prodVec != null) {
                cosineSim = computeCosineSimilarity(queryVec, prodVec);
            }
            scores.add(new ProductScore(p, cosineSim));
        }

        return scores.stream()
                .sorted((a, b) -> Double.compare(b.score, a.score))
                .limit(topK)
                .collect(Collectors.toList());
    }

    /**
     * Sinh Dense Vector Embedding từ văn bản (Hashing Vectorizer với chuẩn hóa L2)
     */
    public float[] generateDenseEmbedding(String text) {
        if (text == null) text = "";
        String norm = removeAccents(text.toLowerCase());
        float[] vector = new float[VECTOR_DIM];

        // 1. Phân rã từ và ký tự n-gram để bắt ngữ nghĩa
        String[] words = norm.split("\\s+");
        for (String w : words) {
            if (w.isBlank() || STOP_WORDS.contains(w)) continue;
            int hash = Math.abs(w.hashCode()) % VECTOR_DIM;
            vector[hash] += 2.0f;

            // Character tri-grams
            if (w.length() >= 3) {
                for (int i = 0; i <= w.length() - 3; i++) {
                    String tri = w.substring(i, i + 3);
                    int triHash = Math.abs(tri.hashCode()) % VECTOR_DIM;
                    vector[triHash] += 0.8f;
                }
            }
        }

        // 2. Chuẩn hóa L2 Unit Vector: ||v|| = 1.0
        double normSum = 0;
        for (float v : vector) {
            normSum += v * v;
        }
        float normLen = (float) Math.sqrt(normSum);
        if (normLen > 0) {
            for (int i = 0; i < VECTOR_DIM; i++) {
                vector[i] /= normLen;
            }
        }
        return vector;
    }

    /**
     * Tính Cosine Similarity giữa 2 Vector Embeddings
     */
    public double computeCosineSimilarity(float[] vecA, float[] vecB) {
        if (vecA == null || vecB == null || vecA.length != vecB.length) return 0.0;
        double dotProduct = 0.0;
        for (int i = 0; i < vecA.length; i++) {
            dotProduct += vecA[i] * vecB[i];
        }
        return Math.max(0.0, Math.min(1.0, dotProduct));
    }

    public static class ProductScore {
        public final Product product;
        public double score;

        public ProductScore(Product product, double score) {
            this.product = product;
            this.score = score;
        }
    }

    private double calculateBudgetBonus(Product p, String normQuery, double budget) {
        if (p == null) return 0.0;
        BigDecimal price = p.getDiscountPrice() != null ? p.getDiscountPrice() : p.getPrice();
        if (price == null) return 0.0;
        double pVal = price.doubleValue();

        if (normQuery.contains("duoi") || normQuery.contains("<") || normQuery.contains("nho hon")) {
            return pVal <= budget ? 0.02 : -0.02;
        } else if (normQuery.contains("tren") || normQuery.contains(">") || normQuery.contains("lon hon")) {
            return pVal >= budget ? 0.02 : 0.0;
        } else {
            double diff = Math.abs(pVal - budget);
            if (diff <= budget * 0.25) return 0.02;
            if (diff <= budget * 0.5) return 0.01;
        }
        return 0.0;
    }

    private String vectorToString(float[] vec) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < vec.length; i++) {
            sb.append(String.format(Locale.US, "%.5f", vec[i]));
            if (i < vec.length - 1) sb.append(",");
        }
        return sb.toString();
    }

    private float[] parseVector(String str) {
        if (str == null || str.isBlank()) return null;
        try {
            String[] parts = str.split(",");
            float[] vec = new float[parts.length];
            for (int i = 0; i < parts.length; i++) {
                vec[i] = Float.parseFloat(parts[i].trim());
            }
            return vec;
        } catch (Exception e) {
            return null;
        }
    }

    @Transactional(readOnly = true)
    public String buildRagContext(List<Product> products) {
        if (products == null || products.isEmpty()) {
            return "Hiện tại hệ thống không tìm thấy sản phẩm cụ thể nào khớp với yêu cầu.";
        }

        DecimalFormat df = new DecimalFormat("#,###");
        StringBuilder sb = new StringBuilder();
        sb.append("DANH SÁCH SẢN PHẨM NỘI THẤT THỰC TẾ CỦA SHOWROOM PHÚ QUÝ (ĐÃ TRUY XUẤT QUA RAG SEMANTIC SEARCH):\n\n");

        int index = 1;
        for (Product p : products) {
            BigDecimal price = p.getPrice();
            BigDecimal discountPrice = p.getDiscountPrice();
            String priceStr = df.format(price) + " VNĐ";
            if (discountPrice != null && discountPrice.compareTo(BigDecimal.ZERO) > 0) {
                priceStr = df.format(discountPrice) + " VNĐ (Giá gốc niêm yết: " + df.format(price) + " VNĐ)";
            }

            sb.append(String.format("--- Sản phẩm %d ---\n", index++));
            sb.append("Mã ID: ").append(p.getId()).append("\n");
            sb.append("Tên sản phẩm: ").append(p.getName()).append("\n");
            sb.append("Danh mục: ").append(p.getCategory() != null ? p.getCategory().getName() : "Khác").append("\n");
            sb.append("Giá bán: ").append(priceStr).append("\n");
            sb.append("Chất liệu: ").append(p.getMaterial() != null ? p.getMaterial() : "Cao cấp").append("\n");
            sb.append("Kích thước: ").append(p.getDimensions() != null ? p.getDimensions() : "Tiêu chuẩn").append("\n");
            sb.append("Màu sắc: ").append(p.getColor() != null ? p.getColor() : "Tự nhiên").append("\n");
            sb.append("Tình trạng tồn kho: ").append(p.getStockQuantity() > 0 ? "Còn hàng (" + p.getStockQuantity() + " chiếc)" : "Tạm hết hàng").append("\n");
            sb.append("Mô tả chi tiết: ").append(p.getDescription()).append("\n");

            appendCustomizationDetails(sb, p);
            sb.append("\n");
        }

        return sb.toString();
    }

    /**
     * Bổ sung thông tin đa dạng hóa (lựa chọn cấu hình, biến thể SKU, thông số kỹ thuật)
     * vào RAG context để chatbot tư vấn chính xác các phiên bản sản phẩm.
     */
    private void appendCustomizationDetails(StringBuilder sb, Product p) {
        if (p.getId() == null) return;

        try {
            List<ProductOption> options =
                    productOptionRepository.findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(p.getId());
            if (!options.isEmpty()) {
                sb.append("Các lựa chọn cấu hình:\n");
                for (ProductOption option : options) {
                    List<ProductOptionValue> values = productOptionValueRepository
                            .findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(option.getId());
                    if (values.isEmpty()) continue;
                    sb.append("  + ").append(option.getName()).append(": ");
                    sb.append(values.stream()
                            .map(v -> v.getName() + (v.getPriceDelta() != null && v.getPriceDelta().signum() != 0
                                    ? " (chênh lệch " + df0(v.getPriceDelta()) + " đ)" : ""))
                            .collect(Collectors.joining(", ")));
                    sb.append("\n");
                }
            }
        } catch (Exception e) {
            log.warn("Không tải được option cho sản phẩm {}: {}", p.getId(), e.getMessage());
        }

        try {
            List<ProductVariant> variants =
                    productVariantRepository.findByProductIdAndIsActiveTrueOrderByIdAsc(p.getId());
            if (!variants.isEmpty()) {
                sb.append("Biến thể SKU (màu / chất liệu / kích thước):\n");
                for (ProductVariant v : variants) {
                    sb.append("  - ").append(v.getDisplayLabel());
                    if (v.getPrice() != null) {
                        sb.append(" | ").append(df0(v.getPrice())).append(" đ");
                        if (v.getDiscountPrice() != null) {
                            sb.append(" (ưu đãi ").append(df0(v.getDiscountPrice())).append(" đ)");
                        }
                    }
                    if (v.getStockQuantity() != null && v.getStockQuantity() > 0) {
                        sb.append(" | còn ").append(v.getStockQuantity()).append(" chiếc");
                    }
                    sb.append("\n");
                }
            }
        } catch (Exception e) {
            log.warn("Không tải được biến thể cho sản phẩm {}: {}", p.getId(), e.getMessage());
        }

        try {
            List<ProductSpecification> specs =
                    productSpecificationRepository.findByProductIdOrderByDisplayOrderAsc(p.getId());
            if (!specs.isEmpty()) {
                sb.append("Thông số kỹ thuật:\n");
                for (ProductSpecification spec : specs) {
                    sb.append("  - ").append(spec.getSpecKey()).append(": ").append(spec.getSpecValue()).append("\n");
                }
            }
        } catch (Exception e) {
            log.warn("Không tải được thông số cho sản phẩm {}: {}", p.getId(), e.getMessage());
        }
    }

    private String df0(BigDecimal value) {
        return new DecimalFormat("#,###").format(value);
    }

    private Set<String> tokenize(String text) {
        return Arrays.stream(text.split("[\\s,\\.!\\?\\(\\)\\[\\]\\\"\\':;\\/\\-]+"))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toSet());
    }

    private Double extractBudget(String query) {
        Pattern pTrieu = Pattern.compile("(\\d+(\\.\\d+)?)\\s*(trieu|tr|cu|m)\\b");
        Matcher mTrieu = pTrieu.matcher(query);
        if (mTrieu.find()) {
            try {
                double val = Double.parseDouble(mTrieu.group(1));
                return val * 1_000_000.0;
            } catch (Exception ignored) {}
        }

        Pattern pVnd = Pattern.compile("(\\d{1,3}(?:\\.\\d{3})+)\\s*(vnd|d|dong)?");
        Matcher mVnd = pVnd.matcher(query);
        if (mVnd.find()) {
            try {
                String raw = mVnd.group(1).replace(".", "");
                return Double.parseDouble(raw);
            } catch (Exception ignored) {}
        }

        return null;
    }

    private String removeAccents(String text) {
        if (text == null) return "";
        String normalized = Normalizer.normalize(text, Normalizer.Form.NFD);
        return normalized.replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D');
    }
}
