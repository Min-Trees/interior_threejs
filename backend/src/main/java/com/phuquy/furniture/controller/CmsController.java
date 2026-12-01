package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.entity.SiteBanner;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.SiteBannerRepository;
import com.phuquy.furniture.service.AuditLogService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Slf4j
public class CmsController {

    private final SiteBannerRepository bannerRepository;
    private final AuditLogService auditLogService;

    @PostConstruct
    public void seedDefaultBanners() {
        try {
            if (bannerRepository.count() == 0) {
                bannerRepository.save(SiteBanner.builder()
                        .slotKey("HERO_MAIN")
                        .title("Nội Thất Tinh Tế, Tư Vấn Thông Minh")
                        .subtitle("Khám phá bộ sưu tập sofa da Ý, bàn ăn gỗ óc chó nguyên khối và giường ngủ phong cách Bắc Âu. Trải nghiệm trợ lý ảo Phú Quý AI tư vấn theo kích thước và phong cách phòng khách của bạn trong vài giây.")
                        .imageUrl("https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1920&q=80")
                        .ctaText("Khám phá bộ sưu tập")
                        .ctaLink("/products")
                        .isActive(true)
                        .build());
            }
        } catch (Exception e) {
            log.warn("Không thể khởi tạo banner CMS mặc định: {}", e.getMessage());
        }
    }

    @GetMapping("/cms/banners")
    @Cacheable("banners")
    public ResponseEntity<ApiResponse<List<SiteBanner>>> getActiveBanners() {
        return ResponseEntity.ok(ApiResponse.ok(bannerRepository.findByIsActiveTrueOrderByIdAsc()));
    }

    @GetMapping("/admin/cms/banners")
    @PreAuthorize("hasAnyRole('ADMIN','STAFF')")
    public ResponseEntity<ApiResponse<List<SiteBanner>>> getAllBanners() {
        return ResponseEntity.ok(ApiResponse.ok(bannerRepository.findAll()));
    }

    @PostMapping("/admin/cms/banners")
    @PreAuthorize("hasAnyRole('ADMIN','STAFF')")
    @CacheEvict(value = "banners", allEntries = true)
    public ResponseEntity<ApiResponse<SiteBanner>> createBanner(@RequestBody SiteBanner banner) {
        SiteBanner saved = bannerRepository.save(banner);
        auditLogService.log("CREATE_BANNER", "CMS", String.valueOf(saved.getId()), "Tạo banner CMS: " + saved.getTitle());
        return ResponseEntity.ok(ApiResponse.ok("Tạo banner trang chủ thành công", saved));
    }

    @PutMapping("/admin/cms/banners/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','STAFF')")
    @CacheEvict(value = "banners", allEntries = true)
    public ResponseEntity<ApiResponse<SiteBanner>> updateBanner(@PathVariable Long id, @RequestBody SiteBanner req) {
        SiteBanner existing = bannerRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy banner ID: " + id));
        existing.setSlotKey(req.getSlotKey() != null ? req.getSlotKey() : existing.getSlotKey());
        existing.setTitle(req.getTitle());
        existing.setSubtitle(req.getSubtitle());
        existing.setImageUrl(req.getImageUrl());
        existing.setCtaText(req.getCtaText());
        existing.setCtaLink(req.getCtaLink());
        if (req.getIsActive() != null) existing.setIsActive(req.getIsActive());
        SiteBanner saved = bannerRepository.save(existing);
        auditLogService.log("UPDATE_BANNER", "CMS", String.valueOf(saved.getId()), "Cập nhật banner CMS: " + saved.getTitle());
        return ResponseEntity.ok(ApiResponse.ok("Cập nhật banner thành công", saved));
    }

    @DeleteMapping("/admin/cms/banners/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @CacheEvict(value = "banners", allEntries = true)
    public ResponseEntity<ApiResponse<Void>> deleteBanner(@PathVariable Long id) {
        bannerRepository.deleteById(id);
        auditLogService.log("DELETE_BANNER", "CMS", String.valueOf(id), "Xóa banner CMS ID " + id);
        return ResponseEntity.ok(ApiResponse.ok("Đã xóa banner", null));
    }
}
