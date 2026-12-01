package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.KnowledgeDocument;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.repository.KnowledgeDocumentRepository;
import com.phuquy.furniture.repository.ProductRepository;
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
                String text = p.toRagContextText();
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
        float[] vec = generateDenseEmbedding(product.toRagContextText());
        product.setEmbedding(vectorToString(vec));
        productRepository.save(product);
        vectorCache.put(product.getId(), vec);
        log.info("Đã đồng bộ Vector Embedding thời gian thực cho sản phẩm ID={}", product.getId());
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
        for (Product p : products) {
            String corpus = removeAccents((p.getName() + " " + (p.getMaterial() != null ? p.getMaterial() : "") + " "
                    + (p.getDescription() != null ? p.getDescription() : "") + " "
                    + (p.getCategory() != null ? p.getCategory().getName() : "")).toLowerCase());
            List<String> docTokens = Arrays.asList(corpus.split("\\s+"));
            tokenizedDocs.put(p, docTokens);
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
                }
            }
            if (Boolean.TRUE.equals(p.getIsFeatured())) {
                score += 0.3;
            }
            scores.add(new ProductScore(p, score));
        }

        return scores.stream()
                .sorted((a, bScore) -> Double.compare(bScore.score, a.score))
                .limit(topK)
                .collect(Collectors.toList());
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
                    prodVec = generateDenseEmbedding(p.toRagContextText());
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
        public final double score;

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
            sb.append("Mô tả chi tiết: ").append(p.getDescription()).append("\n\n");
        }

        return sb.toString();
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
