package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * Request tạo mới nhóm option cấu hình cho sản phẩm.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductOptionRequest {

    /**
     * Loại option: COLOR, MATERIAL, SIZE, STYLE, FINISH, FEATURE
     */
    @NotBlank(message = "Loại option không được để trống")
    @Size(max = 20)
    private String optionType;

    @NotBlank(message = "Tên option không được để trống")
    @Size(max = 80)
    private String name;

    @Size(max = 300)
    private String description;

    private List<ValueRequest> values;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ValueRequest {
        @NotBlank(message = "Tên giá trị không được để trống")
        @Size(max = 120)
        private String name;

        @Size(max = 20)
        private String swatchHex;

        @Size(max = 500)
        private String imageUrl;

        private BigDecimal priceDelta;
    }
}
