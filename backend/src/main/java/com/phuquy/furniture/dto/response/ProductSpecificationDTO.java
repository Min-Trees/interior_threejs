package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.ProductSpecification;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductSpecificationDTO {

    private Long id;
    private Long productId;
    private String specKey;
    private String specValue;
    private String specGroup;
    private Integer displayOrder;

    public static ProductSpecificationDTO fromEntity(ProductSpecification s) {
        return ProductSpecificationDTO.builder()
                .id(s.getId())
                .productId(s.getProduct() != null ? s.getProduct().getId() : null)
                .specKey(s.getSpecKey())
                .specValue(s.getSpecValue())
                .specGroup(s.getSpecGroup())
                .displayOrder(s.getDisplayOrder())
                .build();
    }
}
