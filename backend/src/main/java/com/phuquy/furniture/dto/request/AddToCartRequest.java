package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
public class AddToCartRequest {

    @NotNull(message = "ID sản phẩm không được để trống")
    private Long productId;

    private Long variantId;

    @Min(value = 1, message = "Số lượng phải ít nhất là 1")
    private Integer quantity = 1;

    /** Danh sách ID giá trị option đã chọn (màu/chất liệu/size...). Giá được tính lại ở server. */
    private List<Long> optionValueIds;
}
