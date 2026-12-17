package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.CartItem;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CartItemDTO {
    private Long id;
    private Long productId;
    private Long variantId;
    private String variantLabel;
    private String productName;
    private String productSlug;
    private String productThumbnail;
    private String material;
    private String dimensions;
    private BigDecimal unitPrice;
    private Integer quantity;
    private BigDecimal totalPrice;
    private Integer stockQuantity;
    private Object selectedOptions;

    public static CartItemDTO fromEntity(CartItem item) {
        BigDecimal unit = item.getPrice();
        BigDecimal total = unit.multiply(BigDecimal.valueOf(item.getQuantity()));
        var variant = item.getVariant();
        Object parsedOptions = null;
        if (item.getSelectedOptions() != null && !item.getSelectedOptions().isBlank()) {
            try {
                parsedOptions = new com.fasterxml.jackson.databind.ObjectMapper()
                        .readValue(item.getSelectedOptions(), Object.class);
            } catch (Exception ignored) {
                parsedOptions = item.getSelectedOptions();
            }
        }
        return CartItemDTO.builder()
                .id(item.getId())
                .productId(item.getProduct().getId())
                .variantId(variant != null ? variant.getId() : null)
                .variantLabel(variant != null ? variant.getDisplayLabel() : null)
                .productName(item.getProduct().getName() + (variant != null ? " (" + variant.getColorName() + ")" : ""))
                .productSlug(item.getProduct().getSlug())
                .productThumbnail(variant != null && variant.getImageUrl() != null && !variant.getImageUrl().isBlank()
                        ? variant.getImageUrl() : item.getProduct().getThumbnail())
                .material(variant != null && variant.getMaterialName() != null ? variant.getMaterialName() : item.getProduct().getMaterial())
                .dimensions(variant != null && variant.getDimensions() != null ? variant.getDimensions() : item.getProduct().getDimensions())
                .unitPrice(unit)
                .quantity(item.getQuantity())
                .totalPrice(total)
                .stockQuantity(variant != null ? variant.getStockQuantity() : item.getProduct().getStockQuantity())
                .selectedOptions(parsedOptions)
                .build();
    }
}
