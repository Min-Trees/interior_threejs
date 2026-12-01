package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.service.BenchmarkService;
import com.phuquy.furniture.service.RagService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/ai")
@RequiredArgsConstructor
public class BenchmarkController {

    private final BenchmarkService benchmarkService;
    private final RagService ragService;

    @GetMapping("/benchmark")
    public ResponseEntity<ApiResponse<BenchmarkService.BenchmarkComparisonResponse>> runBenchmark(
            @RequestParam(defaultValue = "sofa da bò phòng khách hiện đại") String query,
            @RequestParam(defaultValue = "5") int topK
    ) {
        var response = benchmarkService.compareRetrievalMethods(query, topK);
        return ResponseEntity.ok(ApiResponse.success("Thực nghiệm so sánh A/B Retrieval thành công", response));
    }

    @PostMapping("/sync-embeddings")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> syncProductEmbeddings() {
        ragService.ensureProductEmbeddings();
        return ResponseEntity.ok(ApiResponse.ok("Đã đồng bộ lại toàn bộ Vector Embeddings cho hệ thống RAG", null));
    }

    @GetMapping("/evaluate")
    public ResponseEntity<ApiResponse<BenchmarkService.RagEvaluationResponse>> evaluateRag(
            @RequestParam(defaultValue = "4") int topK
    ) {
        return ResponseEntity.ok(ApiResponse.success(
                "Đánh giá chất lượng truy xuất RAG (Precision@K, Recall@K, MRR) thành công",
                benchmarkService.evaluateRetrievalQuality(topK)
        ));
    }
}
