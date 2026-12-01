package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.repository.ProductRepository;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class BenchmarkService {

    private final ProductRepository productRepository;
    private final RagService ragService;

    @Data
    @Builder
    @AllArgsConstructor
    public static class AlgorithmResult {
        private String algorithm;
        private long executionTimeMs;
        private List<ProductRankItem> rankedProducts;
    }

    @Data
    @Builder
    @AllArgsConstructor
    public static class ProductRankItem {
        private Long id;
        private String name;
        private String category;
        private double score;
        private int rank;
    }

    @Data
    @Builder
    @AllArgsConstructor
    public static class BenchmarkComparisonResponse {
        private String query;
        private AlgorithmResult bm25KeywordSearch;
        private AlgorithmResult vectorCosineSearch;
        private AlgorithmResult hybridRrfSearch;
        private String evaluationSummary;
    }

    public BenchmarkComparisonResponse compareRetrievalMethods(String query, int topK) {
        List<Product> allProducts = productRepository.findByIsActiveTrue();

        // 1. Thực nghiệm BM25 / Sparse Keyword Matching
        long startBm25 = System.nanoTime();
        List<RagService.ProductScore> rawBm25 = ragService.searchBm25(allProducts, query, topK);
        long timeBm25 = (System.nanoTime() - startBm25) / 1_000_000;

        List<ProductRankItem> bm25Results = new ArrayList<>();
        int r = 1;
        for (RagService.ProductScore ps : rawBm25) {
            bm25Results.add(ProductRankItem.builder()
                    .id(ps.product.getId())
                    .name(ps.product.getName())
                    .category(ps.product.getCategory() != null ? ps.product.getCategory().getName() : "")
                    .score(Math.round(ps.score * 100.0) / 100.0)
                    .rank(r++)
                    .build());
        }

        // 2. Thực nghiệm Dense Vector Cosine Similarity
        long startVector = System.nanoTime();
        List<RagService.ProductScore> rawVector = ragService.searchVectorCosine(allProducts, query, topK);
        long timeVector = (System.nanoTime() - startVector) / 1_000_000;

        List<ProductRankItem> vectorResults = new ArrayList<>();
        r = 1;
        for (RagService.ProductScore ps : rawVector) {
            vectorResults.add(ProductRankItem.builder()
                    .id(ps.product.getId())
                    .name(ps.product.getName())
                    .category(ps.product.getCategory() != null ? ps.product.getCategory().getName() : "")
                    .score(Math.round(ps.score * 1000.0) / 1000.0)
                    .rank(r++)
                    .build());
        }

        // 3. Thực nghiệm Hybrid Reciprocal Rank Fusion (RRF k=60)
        long startHybrid = System.nanoTime();
        List<Product> hybridProducts = ragService.retrieveHybridRrfProducts(query, topK);
        long timeHybrid = (System.nanoTime() - startHybrid) / 1_000_000;

        List<ProductRankItem> hybridResults = new ArrayList<>();
        r = 1;
        for (Product p : hybridProducts) {
            double rrfScore = 1.0 / (60 + r);
            hybridResults.add(ProductRankItem.builder()
                    .id(p.getId())
                    .name(p.getName())
                    .category(p.getCategory() != null ? p.getCategory().getName() : "")
                    .score(Math.round(rrfScore * 10000.0) / 100.0)
                    .rank(r++)
                    .build());
        }

        String summary = String.format(
                "Đánh giá A/B thực nghiệm: BM25 phản hồi %dms (chính xác từ khóa cụ thể), Vector Cosine phản hồi %dms (bắt ngữ nghĩa mờ và tương đồng), Hybrid RRF phản hồi %dms (kết hợp tối ưu độ phủ Recall và độ chính xác Precision).",
                Math.max(1, timeBm25), Math.max(1, timeVector), Math.max(1, timeHybrid)
        );

        return BenchmarkComparisonResponse.builder()
                .query(query)
                .bm25KeywordSearch(new AlgorithmResult("BM25 Keyword Matching", Math.max(1, timeBm25), bm25Results))
                .vectorCosineSearch(new AlgorithmResult("Dense Vector Cosine Similarity", Math.max(1, timeVector), vectorResults))
                .hybridRrfSearch(new AlgorithmResult("Hybrid Search (RRF Fusion k=60)", Math.max(1, timeHybrid), hybridResults))
                .evaluationSummary(summary)
                .build();
    }

    @Data
    @Builder
    @AllArgsConstructor
    public static class RetrievalQualityMetric {
        private String algorithm;
        private double precisionAtK;
        private double recallAtK;
        private double mrr;
    }

    @Data
    @Builder
    @AllArgsConstructor
    public static class RagEvaluationResponse {
        private int topK;
        private int totalTestQueries;
        private List<RetrievalQualityMetric> metrics;
    }

    /**
     * Đánh giá chuẩn khoa học RAG (Precision@K, Recall@K, MRR) trên tập truy vấn chuẩn
     */
    public RagEvaluationResponse evaluateRetrievalQuality(int topK) {
        List<Product> allProducts = productRepository.findByIsActiveTrue();
        Map<String, String> testCases = Map.of(
                "sofa da bò ý phòng khách", "sofa",
                "bàn ăn gỗ óc chó 6 ghế", "bàn ăn",
                "giường ngủ hiện đại bọc nệm", "giường",
                "bàn làm việc thông minh nâng hạ", "làm việc",
                "kệ sách tủ trang trí phòng khách", "kệ"
        );

        double bm25P = 0, bm25R = 0, bm25Mrr = 0;
        double vecP = 0, vecR = 0, vecMrr = 0;
        double hybP = 0, hybR = 0, hybMrr = 0;

        for (var entry : testCases.entrySet()) {
            String query = entry.getKey();
            String expectedKw = entry.getValue().toLowerCase();

            Set<Long> relevantIds = new HashSet<>();
            for (Product p : allProducts) {
                String haystack = (p.getName() + " " + (p.getCategory() != null ? p.getCategory().getName() : "")).toLowerCase();
                if (haystack.contains(expectedKw)) {
                    relevantIds.add(p.getId());
                }
            }
            if (relevantIds.isEmpty()) continue;

            List<Long> bm25Ids = ragService.searchBm25(allProducts, query, topK).stream().map(ps -> ps.product.getId()).toList();
            List<Long> vecIds = ragService.searchVectorCosine(allProducts, query, topK).stream().map(ps -> ps.product.getId()).toList();
            List<Long> hybIds = ragService.retrieveHybridRrfProducts(query, topK).stream().map(Product::getId).toList();

            bm25P += calcPrecision(bm25Ids, relevantIds, topK);
            bm25R += calcRecall(bm25Ids, relevantIds);
            bm25Mrr += calcMrr(bm25Ids, relevantIds);

            vecP += calcPrecision(vecIds, relevantIds, topK);
            vecR += calcRecall(vecIds, relevantIds);
            vecMrr += calcMrr(vecIds, relevantIds);

            hybP += calcPrecision(hybIds, relevantIds, topK);
            hybR += calcRecall(hybIds, relevantIds);
            hybMrr += calcMrr(hybIds, relevantIds);
        }

        int n = testCases.size();
        return RagEvaluationResponse.builder()
                .topK(topK)
                .totalTestQueries(n)
                .metrics(List.of(
                        new RetrievalQualityMetric("BM25 Keyword Matching", round3(bm25P / n), round3(bm25R / n), round3(bm25Mrr / n)),
                        new RetrievalQualityMetric("Dense Vector Cosine", round3(vecP / n), round3(vecR / n), round3(vecMrr / n)),
                        new RetrievalQualityMetric("Hybrid RRF (K=60)", round3(hybP / n), round3(hybR / n), round3(hybMrr / n))
                ))
                .build();
    }

    private double calcPrecision(List<Long> retrieved, Set<Long> relevant, int k) {
        if (retrieved.isEmpty() || k <= 0) return 0.0;
        long hits = retrieved.stream().filter(relevant::contains).count();
        return (double) hits / Math.min(k, retrieved.size());
    }

    private double calcRecall(List<Long> retrieved, Set<Long> relevant) {
        if (relevant.isEmpty()) return 0.0;
        long hits = retrieved.stream().filter(relevant::contains).count();
        return (double) hits / relevant.size();
    }

    private double calcMrr(List<Long> retrieved, Set<Long> relevant) {
        for (int i = 0; i < retrieved.size(); i++) {
            if (relevant.contains(retrieved.get(i))) {
                return 1.0 / (i + 1);
            }
        }
        return 0.0;
    }

    private double round3(double v) {
        return Math.round(v * 1000.0) / 1000.0;
    }
}
