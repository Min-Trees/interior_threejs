package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.OrderItem;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderItemDTO {
    private Long id;
    private Long productId;
    private Long variantId;
    private String variantLabel;
    private String productName;
    private String productThumbnail;
    private String material;
    private String dimensions;
    private String selectedOptions;
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal totalPrice;

    public static OrderItemDTO fromEntity(OrderItem item) {
        return OrderItemDTO.builder()
                .id(item.getId())
                .productId(item.getProduct() != null ? item.getProduct().getId() : null)
                .variantId(item.getVariantId())
                .variantLabel(item.getVariantLabel())
                .productName(item.getProductName())
                .productThumbnail(item.getProductThumbnail())
                .material(item.getProduct() != null ? item.getProduct().getMaterial() : null)
                .dimensions(item.getProduct() != null ? item.getProduct().getDimensions() : null)
                .selectedOptions(item.getSelectedOptions())
                .quantity(item.getQuantity())
                .unitPrice(item.getUnitPrice())
                .totalPrice(item.getTotalPrice())
                .build();
    }
}
