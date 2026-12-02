package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Request sinh nội dung đa dạng hóa sản phẩm bằng AI.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductAiRequest {

    /**
     * Giọng văn mô tả: STORY, TECHNICAL, LUXURY, CONCISE, YOUNG
     */
    @Size(max = 30)
    private String tone;

    /**
     * Số lượng biến thể SKU cần sinh
     */
    private Integer variantCount;

    /**
     * Danh sách option cần tạo (rỗng = dùng mặc định COLOR/MATERIAL/SIZE)
     */
    private List<String> optionTypes;

    /**
     * Có tự động lưu kết quả vào database hay không
     */
    private Boolean persist;
}
