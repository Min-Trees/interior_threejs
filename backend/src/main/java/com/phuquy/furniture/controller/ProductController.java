package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.request.ProductAiRequest;
import com.phuquy.furniture.dto.request.ProductOptionRequest;
import com.phuquy.furniture.dto.request.ProductRequest;
import com.phuquy.furniture.dto.request.ProductSpecificationRequest;
import com.phuquy.furniture.dto.request.ProductVariantRequest;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.dto.response.ProductDTO;
import com.phuquy.furniture.dto.response.ProductOptionDTO;
import com.phuquy.furniture.dto.response.ProductSpecificationDTO;
import com.phuquy.furniture.dto.response.ProductVariantDTO;
import com.phuquy.furniture.entity.ProductOption;
import com.phuquy.furniture.entity.ProductOptionValue;
import com.phuquy.furniture.service.ProductContentService;
import com.phuquy.furniture.service.ProductService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/v1/products")
@RequiredArgsConstructor
public class ProductController {

    private final ProductService productService;

    @GetMapping
    public ResponseEntity<ApiResponse<PageResponse<ProductDTO>>> getProducts(
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) String material,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(defaultValue = "createdAt") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir
    ) {
        PageResponse<ProductDTO> products = productService.getProducts(
                categoryId, minPrice, maxPrice, material, keyword, page, size, sortBy, sortDir
        );
        return ResponseEntity.ok(ApiResponse.ok(products));
    }

    @GetMapping("/featured")
    public ResponseEntity<ApiResponse<List<ProductDTO>>> getFeaturedProducts() {
        return ResponseEntity.ok(ApiResponse.ok(productService.getFeaturedProducts()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ProductDTO>> getProductById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(productService.getProductById(id)));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<ApiResponse<ProductDTO>> getProductBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(ApiResponse.ok(productService.getProductBySlug(slug)));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductDTO>> createProduct(@Valid @RequestBody ProductRequest request) {
        ProductDTO dto = productService.createProduct(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Thêm sản phẩm mới thành công", dto));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductDTO>> updateProduct(
            @PathVariable Long id,
            @Valid @RequestBody ProductRequest request
    ) {
        ProductDTO dto = productService.updateProduct(id, request);
        return ResponseEntity.ok(ApiResponse.ok("Cập nhật sản phẩm thành công", dto));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteProduct(@PathVariable Long id) {
        productService.deleteProduct(id);
        return ResponseEntity.ok(ApiResponse.ok("Xóa sản phẩm thành công", null));
    }

    @GetMapping("/{id}/variants")
    public ResponseEntity<ApiResponse<List<ProductVariantDTO>>> getProductVariants(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(productService.getProductVariants(id)));
    }

    @PostMapping("/{id}/variants")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductVariantDTO>> addProductVariant(
            @PathVariable Long id,
            @Valid @RequestBody ProductVariantRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Thêm biến thể SKU thành công", productService.addProductVariant(id, request)));
    }

    @DeleteMapping("/variants/{variantId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteProductVariant(@PathVariable Long variantId) {
        productService.deleteProductVariant(variantId);
        return ResponseEntity.ok(ApiResponse.ok("Xóa biến thể thành công", null));
    }

    // =====================================================================
    // ĐA DẠNG HÓA SẢN PHẨM - OPTIONS
    // =====================================================================

    @GetMapping("/{id}/options")
    public ResponseEntity<ApiResponse<List<ProductOptionDTO>>> getProductOptions(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(productService.getProductOptions(id)));
    }

    @PostMapping("/{id}/options")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductOptionDTO>> createProductOption(
            @PathVariable Long id,
            @Valid @RequestBody ProductOptionRequest request
    ) {
        ProductOption.OptionType type;
        try {
            type = ProductOption.OptionType.valueOf(request.getOptionType().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new com.phuquy.furniture.exception.BadRequestException(
                    "Loại option không hợp lệ: " + request.getOptionType());
        }

        List<ProductOptionValue> values = new java.util.ArrayList<>();
        if (request.getValues() != null) {
            for (ProductOptionRequest.ValueRequest v : request.getValues()) {
                values.add(ProductOptionValue.builder()
                        .name(v.getName())
                        .swatchHex(v.getSwatchHex())
                        .imageUrl(v.getImageUrl())
                        .priceDelta(v.getPriceDelta())
                        .build());
            }
        }

        ProductOptionDTO dto = productService.createProductOption(
                id, type, request.getName(), request.getDescription(), values);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Thêm nhóm option thành công", dto));
    }

    @DeleteMapping("/options/{optionId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteProductOption(@PathVariable Long optionId) {
        productService.deleteProductOption(optionId);
        return ResponseEntity.ok(ApiResponse.ok("Xóa nhóm option thành công", null));
    }

    // =====================================================================
    // ĐA DẠNG HÓA SẢN PHẨM - SPECIFICATIONS
    // =====================================================================

    @GetMapping("/{id}/specifications")
    public ResponseEntity<ApiResponse<List<ProductSpecificationDTO>>> getProductSpecifications(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(productService.getProductSpecifications(id)));
    }

    @PostMapping("/{id}/specifications")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductSpecificationDTO>> addProductSpecification(
            @PathVariable Long id,
            @Valid @RequestBody ProductSpecificationRequest request
    ) {
        ProductSpecificationDTO dto = productService.addProductSpecification(
                id, request.getSpecKey(), request.getSpecValue(), request.getSpecGroup());
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Thêm thông số kỹ thuật thành công", dto));
    }

    @DeleteMapping("/specifications/{specId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteProductSpecification(@PathVariable Long specId) {
        productService.deleteProductSpecification(specId);
        return ResponseEntity.ok(ApiResponse.ok("Xóa thông số thành công", null));
    }

    // =====================================================================
    // AI - SINH NỘI DUNG ĐA DẠNG
    // =====================================================================

    /**
     * Sinh bộ biến thể SKU cho sản phẩm bằng Groq AI.
     */
    @PostMapping("/{id}/ai/variants")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<List<ProductVariantDTO>>> generateVariantsWithAi(
            @PathVariable Long id,
            @RequestBody(required = false) ProductAiRequest request
    ) {
        int count = request != null && request.getVariantCount() != null
                ? Math.min(Math.max(request.getVariantCount(), 1), 10)
                : 4;
        List<ProductVariantDTO> variants = productService.generateVariantsWithAi(id, count);
        return ResponseEntity.ok(ApiResponse.ok("Sinh AI " + variants.size() + " biến thể SKU thành công", variants));
    }

    /**
     * Sinh các nhóm option cấu hình bằng Groq AI và lưu vào DB.
     */
    @PostMapping("/{id}/ai/options")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<List<ProductOptionDTO>>> generateOptionsWithAi(@PathVariable Long id) {
        int count = productService.generateOptionsWithAi(id);
        List<ProductOptionDTO> options = productService.getProductOptions(id);
        return ResponseEntity.ok(ApiResponse.ok("Sinh AI " + count + " nhóm option thành công", options));
    }

    /**
     * Sinh bảng thông số kỹ thuật bằng Groq AI và lưu vào DB.
     */
    @PostMapping("/{id}/ai/specifications")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<List<ProductSpecificationDTO>>> generateSpecificationsWithAi(@PathVariable Long id) {
        int count = productService.generateSpecificationsWithAi(id);
        List<ProductSpecificationDTO> specs = productService.getProductSpecifications(id);
        return ResponseEntity.ok(ApiResponse.ok("Sinh AI " + count + " thông số thành công", specs));
    }

    /**
     * Tái sinh mô tả sản phẩm theo giọng văn chọn.
     */
    @PostMapping("/{id}/ai/description")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductContentService.GeneratedDescription>> regenerateDescription(
            @PathVariable Long id,
            @RequestBody(required = false) ProductAiRequest request
    ) {
        ProductContentService.DescriptionTone tone = ProductContentService.DescriptionTone.STORY;
        if (request != null && request.getTone() != null && !request.getTone().isBlank()) {
            try {
                tone = ProductContentService.DescriptionTone.valueOf(request.getTone().toUpperCase());
            } catch (IllegalArgumentException ignored) {
                // giữ mặc định
            }
        }
        ProductContentService.GeneratedDescription result = productService.regenerateDescription(id, tone);
        return ResponseEntity.ok(ApiResponse.ok("Sinh mô tả sản phẩm thành công", result));
    }

    /**
     * Sinh nội dung marketing (hero, story, hướng dẫn bảo quản) cho landing page.
     */
    @PostMapping("/{id}/ai/marketing")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<ProductContentService.MarketingContent>> generateMarketing(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok("Sinh nội dung marketing thành công",
                productService.generateMarketing(id)));
    }
}
