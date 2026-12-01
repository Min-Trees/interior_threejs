package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.service.FileUploadService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/upload")
@RequiredArgsConstructor
public class FileUploadController {

    private final FileUploadService fileUploadService;

    @PostMapping(value = "/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ApiResponse<Map<String, String>>> uploadImage(
            @RequestParam("file") MultipartFile file
    ) {
        String url = fileUploadService.uploadImage(file);
        return ResponseEntity.ok(ApiResponse.ok("Tải hình ảnh lên máy chủ thành công", Map.of("url", url)));
    }

    @PostMapping(value = "/model-3d", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Map<String, String>>> uploadModel3D(
            @RequestParam("file") MultipartFile file
    ) {
        String url = fileUploadService.uploadModel3D(file);
        return ResponseEntity.ok(ApiResponse.ok("Tải mô hình 3D lên máy chủ thành công", Map.of("url", url)));
    }
}
