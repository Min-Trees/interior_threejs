package com.phuquy.furniture.service;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

class ShippingServiceTest {

    private final ShippingService shippingService = new ShippingService();

    @Test
    @DisplayName("Miễn phí vận chuyển cho đơn hàng từ 10.000.000đ bất kể tỉnh thành")
    void testFreeShippingAboveThreshold() {
        var quote = shippingService.calculateShipping("123 Lê Lợi, Đà Nẵng", new BigDecimal("15000000"));
        assertTrue(quote.isFreeShipping());
        assertEquals(BigDecimal.ZERO, quote.getShippingFee());
    }

    @Test
    @DisplayName("Tính phí nội thành 250.000đ cho đơn dưới 5.000.000đ tại TP.HCM")
    void testInnerCityFeeForSmallOrder() {
        var quote = shippingService.calculateShipping("88 Xa Lộ Hà Nội, Thủ Đức, TP. Hồ Chí Minh", new BigDecimal("3000000"));
        assertFalse(quote.isFreeShipping());
        assertEquals(new BigDecimal("250000"), quote.getShippingFee());
    }

    @Test
    @DisplayName("Tính phí xe tải chuyên dụng liên tỉnh 650.000đ cho đơn dưới 10.000.000đ")
    void testProvincialFeeForMediumOrder() {
        var quote = shippingService.calculateShipping("45 Trần Phú, Nha Trang, Khánh Hòa", new BigDecimal("7500000"));
        assertFalse(quote.isFreeShipping());
        assertEquals(new BigDecimal("650000"), quote.getShippingFee());
    }
}
