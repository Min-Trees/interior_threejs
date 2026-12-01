package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class ProductVariantRequest {

    @NotBlank(message = "Mã SKU không được để trống")
    private String sku;

    @NotBlank(message = "Tên màu sắc không được để trống")
    private String colorName;

    private String materialName;

    private String dimensions;

    @NotNull(message = "Giá biến thể không được để trống")
    @DecimalMin(value = "0.0", inclusive = false, message = "Giá phải lớn hơn 0")
    private BigDecimal price;

    private BigDecimal discountPrice;

    @Min(value = 0, message = "Tồn kho không được âm")
    private Integer stockQuantity = 5;

    private String imageUrl;
}
