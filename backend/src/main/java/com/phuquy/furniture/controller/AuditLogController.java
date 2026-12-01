package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.entity.AuditLog;
import com.phuquy.furniture.service.AuditLogService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/admin/audit-logs")
@RequiredArgsConstructor
public class AuditLogController {

    private final AuditLogService auditLogService;

    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<PageResponse<AuditLog>>> getAuditLogs(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "25") int size,
            @RequestParam(required = false) String entityType
    ) {
        return ResponseEntity.ok(ApiResponse.ok(
                "Lấy nhật ký hoạt động hệ thống thành công",
                auditLogService.getLogs(page, size, entityType)
        ));
    }
}
