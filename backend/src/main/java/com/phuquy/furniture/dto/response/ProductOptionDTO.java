package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.ProductOption;
import com.phuquy.furniture.entity.ProductOptionValue;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductOptionDTO {

    private Long id;
    private Long productId;
    private String optionType;
    private String name;
    private String description;
    private Integer displayOrder;
    private List<ValueDTO> values;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ValueDTO {
        private Long id;
        private String name;
        private String swatchHex;
        private String imageUrl;
        private BigDecimal priceDelta;
        private Integer displayOrder;

        public static ValueDTO fromEntity(ProductOptionValue v) {
            if (v == null) return null;
            return ValueDTO.builder()
                    .id(v.getId())
                    .name(v.getName())
                    .swatchHex(v.getSwatchHex())
                    .imageUrl(v.getImageUrl())
                    .priceDelta(v.getPriceDelta())
                    .displayOrder(v.getDisplayOrder())
                    .build();
        }
    }

    public static ProductOptionDTO fromEntity(ProductOption option, List<ProductOptionValue> values) {
        List<ValueDTO> dtos = new ArrayList<>();
        if (values != null) {
            for (ProductOptionValue v : values) {
                dtos.add(ValueDTO.fromEntity(v));
            }
        }
        return ProductOptionDTO.builder()
                .id(option.getId())
                .productId(option.getProduct() != null ? option.getProduct().getId() : null)
                .optionType(option.getOptionType() != null ? option.getOptionType().name() : null)
                .name(option.getName())
                .description(option.getDescription())
                .displayOrder(option.getDisplayOrder())
                .values(dtos)
                .build();
    }
}
