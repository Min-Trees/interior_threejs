package com.phuquy.furniture.dto.request;

import lombok.Data;

import java.util.List;

@Data
public class MergeCartRequest {
    private List<GuestCartItem> items;

    @Data
    public static class GuestCartItem {
        private Long productId;
        private Long variantId;
        private Integer quantity;
        private List<Long> optionValueIds;
    }
}
