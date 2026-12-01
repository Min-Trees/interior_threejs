package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.ProductVariant;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductVariantDTO {
    private Long id;
    private Long productId;
    private String sku;
    private String colorName;
    private String materialName;
    private String dimensions;
    private String displayLabel;
    private BigDecimal price;
    private BigDecimal discountPrice;
    private Integer stockQuantity;
    private String imageUrl;
    private Boolean isActive;

    public static ProductVariantDTO fromEntity(ProductVariant v) {
        return ProductVariantDTO.builder()
                .id(v.getId())
                .productId(v.getProduct() != null ? v.getProduct().getId() : null)
                .sku(v.getSku())
                .colorName(v.getColorName())
                .materialName(v.getMaterialName())
                .dimensions(v.getDimensions())
                .displayLabel(v.getDisplayLabel())
                .price(v.getPrice())
                .discountPrice(v.getDiscountPrice())
                .stockQuantity(v.getStockQuantity())
                .imageUrl(v.getImageUrl())
                .isActive(v.getIsActive())
                .build();
    }
}
