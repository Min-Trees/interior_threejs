package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request tạo thông số kỹ thuật cho sản phẩm.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductSpecificationRequest {

    @NotBlank(message = "Tên thông số không được để trống")
    @Size(max = 100)
    private String specKey;

    @NotBlank(message = "Giá trị thông số không được để trống")
    @Size(max = 300)
    private String specValue;

    @Size(max = 60)
    private String specGroup;
}
