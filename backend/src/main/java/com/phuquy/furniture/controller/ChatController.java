package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.request.ChatMessageRequest;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.ChatMessageResponse;
import com.phuquy.furniture.dto.response.ChatSessionDTO;
import com.phuquy.furniture.service.GroqChatService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/chat")
@RequiredArgsConstructor
public class ChatController {

    private final GroqChatService groqChatService;
    private final com.phuquy.furniture.service.ChatRateLimiterService rateLimiterService;
    private final com.phuquy.furniture.service.ChatFaqCacheService faqCacheService;
    private final com.phuquy.furniture.service.RagService ragService;

    @PostMapping("/message")
    public ResponseEntity<ApiResponse<ChatMessageResponse>> sendMessage(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ChatMessageRequest request,
            jakarta.servlet.http.HttpServletRequest httpRequest
    ) {
        String clientIp = httpRequest.getRemoteAddr();
        String userEmail = userDetails != null ? userDetails.getUsername() : null;
        String clientId = userEmail != null ? userEmail : clientIp;

        if (!rateLimiterService.tryAcquire(clientId)) {
            throw new com.phuquy.furniture.exception.BadRequestException("Bạn đang gửi tin nhắn quá nhanh. Vui lòng đợi 30 giây để tiếp tục nhé!");
        }

        // Kiểm tra In-Memory FAQ Cache nếu không có hình ảnh
        boolean hasImage = (request.getImageBase64() != null && !request.getImageBase64().isBlank())
                || (request.getImageUrl() != null && !request.getImageUrl().isBlank());

        if (!hasImage && request.getMessage() != null) {
            var cached = faqCacheService.lookupFaq(request.getMessage());
            if (cached.isPresent()) {
                ChatMessageResponse res = ChatMessageResponse.builder()
                        .sessionId(request.getSessionId() != null ? request.getSessionId() : java.util.UUID.randomUUID().toString())
                        .reply(cached.get())
                        .suggestedProducts(java.util.Collections.emptyList())
                        .createdAt(java.time.LocalDateTime.now())
                        .build();
                return ResponseEntity.ok(ApiResponse.ok(res));
            }
        }

        ChatMessageResponse response = groqChatService.processMessage(request, userEmail);
        return ResponseEntity.ok(ApiResponse.ok(response));
    }

    @PostMapping(value = "/stream", produces = org.springframework.http.MediaType.TEXT_EVENT_STREAM_VALUE)
    public org.springframework.web.servlet.mvc.method.annotation.SseEmitter streamMessage(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody ChatMessageRequest request,
            jakarta.servlet.http.HttpServletRequest httpRequest
    ) {
        String clientIp = httpRequest.getRemoteAddr();
        String userEmail = userDetails != null ? userDetails.getUsername() : null;
        String clientId = userEmail != null ? userEmail : clientIp;

        // Với endpoint SSE, luôn trả về luồng event thay vì ném exception
        // (tránh lỗi chuyển đổi ApiResponse sang text/event-stream trên một số môi trường).
        if (!rateLimiterService.tryAcquire(clientId)) {
            return plainSseReply("Bạn đang gửi tin nhắn quá nhanh. Vui lòng đợi 30 giây để tiếp tục nhé!");
        }
        if (request.getMessage() != null && groqChatService.isOutOfDomain(request.getMessage())) {
            return plainSseReply("Dạ, chuyên gia AI Phú Quý chỉ phụ trách tư vấn nội thất, thiết kế không gian sống và chính sách của showroom Phú Quý ạ. Anh/Chị có đang cần tìm món đồ nào cho tổ ấm không?");
        }
        return groqChatService.streamMessage(request, userEmail);
    }

    private org.springframework.web.servlet.mvc.method.annotation.SseEmitter plainSseReply(String text) {
        org.springframework.web.servlet.mvc.method.annotation.SseEmitter emitter =
                new org.springframework.web.servlet.mvc.method.annotation.SseEmitter(10_000L);
        com.fasterxml.jackson.databind.ObjectMapper mapper = new com.fasterxml.jackson.databind.ObjectMapper();
        try {
            emitter.send(org.springframework.web.servlet.mvc.method.annotation.SseEmitter.event()
                    .name("token").data(mapper.writeValueAsString(text)));
            emitter.send(org.springframework.web.servlet.mvc.method.annotation.SseEmitter.event()
                    .name("done").data("[DONE]"));
            emitter.complete();
        } catch (Exception e) {
            emitter.completeWithError(e);
        }
        return emitter;
    }

    @GetMapping("/sessions")
    public ResponseEntity<ApiResponse<java.util.List<ChatSessionDTO>>> getMySessions(
            @AuthenticationPrincipal UserDetails userDetails) {
        String userEmail = userDetails != null ? userDetails.getUsername() : null;
        if (userEmail == null) {
            return ResponseEntity.ok(ApiResponse.ok(java.util.Collections.emptyList()));
        }
        return ResponseEntity.ok(ApiResponse.ok(groqChatService.getMySessions(userEmail)));
    }

    @GetMapping("/history/{sessionId}")
    public ResponseEntity<ApiResponse<ChatSessionDTO>> getHistory(
            @PathVariable String sessionId,
            @AuthenticationPrincipal UserDetails userDetails) {
        String userEmail = userDetails != null ? userDetails.getUsername() : null;
        ChatSessionDTO history = groqChatService.getSessionHistory(sessionId, userEmail);
        return ResponseEntity.ok(ApiResponse.ok(history));
    }

    @GetMapping("/faqs")
    public ResponseEntity<ApiResponse<java.util.Map<String, String>>> getAllFaqs() {
        return ResponseEntity.ok(ApiResponse.ok(faqCacheService.getAllFaqs()));
    }

    @PostMapping("/admin/faqs")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<java.util.Map<String, String>>> upsertFaq(
            @RequestBody java.util.Map<String, String> body
    ) {
        faqCacheService.upsertFaq(body.get("keyword"), body.get("answer"));
        return ResponseEntity.ok(ApiResponse.ok("Cập nhật tri thức FAQ cho AI thành công", faqCacheService.getAllFaqs()));
    }

    @DeleteMapping("/admin/faqs")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<java.util.Map<String, String>>> deleteFaq(@RequestParam String keyword) {
        faqCacheService.deleteFaq(keyword);
        return ResponseEntity.ok(ApiResponse.ok("Đã xóa mục FAQ thành công", faqCacheService.getAllFaqs()));
    }

    @GetMapping("/knowledge")
    public ResponseEntity<ApiResponse<java.util.List<com.phuquy.furniture.entity.KnowledgeDocument>>> getAllKnowledge() {
        return ResponseEntity.ok(ApiResponse.ok(ragService.getAllKnowledgeDocuments()));
    }

    @PostMapping("/admin/knowledge")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<com.phuquy.furniture.entity.KnowledgeDocument>> ingestKnowledgeText(
            @RequestBody java.util.Map<String, String> body
    ) {
        var doc = ragService.ingestKnowledgeDocument(body.get("title"), body.get("category"), body.get("content"));
        return ResponseEntity.ok(ApiResponse.ok("Đã nạp tài liệu tri thức vào RAG Vector Index", doc));
    }

    @PostMapping(value = "/admin/knowledge/upload", consumes = org.springframework.http.MediaType.MULTIPART_FORM_DATA_VALUE)
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<com.phuquy.furniture.entity.KnowledgeDocument>> uploadKnowledgeFile(
            @RequestParam("file") org.springframework.web.multipart.MultipartFile file,
            @RequestParam(required = false) String title,
            @RequestParam(required = false, defaultValue = "CẨM NANG") String category
    ) throws java.io.IOException {
        if (file == null || file.isEmpty()) {
            throw new com.phuquy.furniture.exception.BadRequestException("Tệp tài liệu không được để trống");
        }
        String content = new String(file.getBytes(), java.nio.charset.StandardCharsets.UTF_8);
        String docTitle = (title != null && !title.isBlank()) ? title : file.getOriginalFilename();
        var doc = ragService.ingestKnowledgeDocument(docTitle, category, content);
        return ResponseEntity.ok(ApiResponse.ok("Đã đọc tệp và lập chỉ mục Vector RAG thành công", doc));
    }

    @DeleteMapping("/admin/knowledge/{id}")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteKnowledge(@PathVariable Long id) {
        ragService.deleteKnowledgeDocument(id);
        return ResponseEntity.ok(ApiResponse.ok("Đã xóa tài liệu tri thức", null));
    }

    /**
     * Tái sinh toàn bộ Vector Embedding cho sản phẩm.
     * Cần chạy sau khi bổ sung/sửa option, biến thể SKU hoặc thông số kỹ thuật hàng loạt
     * để chatbot RAG nạp lại đầy đủ thông tin đa dạng hóa.
     */
    @PostMapping("/admin/rag/regenerate-embeddings")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<java.util.Map<String, Object>>> regenerateEmbeddings() {
        int count = ragService.regenerateAllEmbeddings();
        java.util.Map<String, Object> result = new java.util.HashMap<>();
        result.put("regenerated", count);
        result.put("message", "Đã tái sinh " + count + " vector embedding cho sản phẩm");
        return ResponseEntity.ok(ApiResponse.ok("Tái sinh vector embedding thành công", result));
    }

    /**
     * Debug: xem RAG context thực tế được gửi cho LLM cho một câu hỏi.
     */
    @GetMapping("/admin/rag/debug-context")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<java.util.Map<String, Object>>> debugContext(
            @RequestParam String query,
            @RequestParam(defaultValue = "4") int topK
    ) {
        java.util.List<com.phuquy.furniture.entity.Product> products =
                ragService.retrieveRelevantProducts(query, topK);
        String ctx = ragService.buildRagContext(products);

        java.util.List<java.util.Map<String, Object>> items = new java.util.ArrayList<>();
        for (com.phuquy.furniture.entity.Product p : products) {
            java.util.Map<String, Object> m = new java.util.HashMap<>();
            m.put("id", p.getId());
            m.put("name", p.getName());
            items.add(m);
        }

        java.util.Map<String, Object> result = new java.util.HashMap<>();
        result.put("retrieved", items);
        result.put("contextLength", ctx.length());
        result.put("context", ctx);
        return ResponseEntity.ok(ApiResponse.ok("Debug RAG context", result));
    }
}
