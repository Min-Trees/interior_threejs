package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.request.CreateReturnRequest;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.dto.response.ReturnRequestDTO;
import com.phuquy.furniture.entity.ReturnRequest;
import com.phuquy.furniture.service.ReturnRequestService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class ReturnRequestController {

    private final ReturnRequestService returnRequestService;

    @PostMapping("/returns")
    public ResponseEntity<ApiResponse<ReturnRequestDTO>> createReturn(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody CreateReturnRequest request
    ) {
        ReturnRequestDTO dto = returnRequestService.createReturnRequest(userDetails.getUsername(), request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Đã gửi yêu cầu đổi trả / bảo hành thành công!", dto));
    }

    @GetMapping("/returns/my-requests")
    public ResponseEntity<ApiResponse<List<ReturnRequestDTO>>> getMyReturns(
            @AuthenticationPrincipal UserDetails userDetails
    ) {
        return ResponseEntity.ok(ApiResponse.ok(returnRequestService.getMyReturnRequests(userDetails.getUsername())));
    }

    @GetMapping("/admin/returns")
    @PreAuthorize("hasAnyRole('ADMIN','STAFF','WAREHOUSE')")
    public ResponseEntity<ApiResponse<PageResponse<ReturnRequestDTO>>> getAllReturns(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        return ResponseEntity.ok(ApiResponse.ok(returnRequestService.getAllReturnRequests(page, size)));
    }

    @PutMapping("/admin/returns/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','STAFF','WAREHOUSE')")
    public ResponseEntity<ApiResponse<ReturnRequestDTO>> updateReturnStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> body
    ) {
        ReturnRequest.ReturnStatus status = ReturnRequest.ReturnStatus.valueOf(body.get("status").toUpperCase());
        ReturnRequestDTO dto = returnRequestService.updateReturnStatus(id, status, body.get("adminNote"));
        return ResponseEntity.ok(ApiResponse.ok("Cập nhật trạng thái yêu cầu đổi trả / bảo hành thành công", dto));
    }
}
