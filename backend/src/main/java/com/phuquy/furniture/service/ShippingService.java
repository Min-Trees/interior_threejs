package com.phuquy.furniture.service;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.text.Normalizer;
import java.util.Set;

@Service
public class ShippingService {

    private static final BigDecimal FREE_SHIPPING_THRESHOLD = new BigDecimal("10000000"); // 10 triệu VNĐ
    private static final BigDecimal INNER_CITY_FEE = new BigDecimal("250000");
    private static final BigDecimal PROVINCIAL_HEAVY_FEE = new BigDecimal("650000");

    private static final Set<String> INNER_CITIES = Set.of(
            "ho chi minh", "hcm", "tphcm", "sai gon", "thu duc",
            "ha noi", "hanoi", "cau giay", "hoan kiem", "ba dinh", "hai ba trung", "dong da", "tay ho"
    );

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ShippingQuote {
        private BigDecimal shippingFee;
        private String zone;
        private String estimatedDelivery;
        private boolean freeShipping;
        private String description;
    }

    public ShippingQuote calculateShipping(String shippingAddress, BigDecimal orderAmount) {
        BigDecimal amount = orderAmount != null ? orderAmount : BigDecimal.ZERO;
        String normAddr = removeAccents(shippingAddress != null ? shippingAddress.toLowerCase() : "");

        boolean isInnerCity = INNER_CITIES.stream().anyMatch(normAddr::contains);
        String zone = isInnerCity ? "Nội thành TP.HCM / Hà Nội" : "Giao hàng liên tỉnh (Xe tải chuyên dụng)";
        String estimatedDelivery = isInnerCity ? "24 - 48 giờ (Miễn phí lắp đặt)" : "3 - 5 ngày làm việc";

        // Miễn phí hoàn toàn cho đơn hàng từ 10.000.000đ hoặc nội thành từ 5.000.000đ
        if (amount.compareTo(FREE_SHIPPING_THRESHOLD) >= 0) {
            return ShippingQuote.builder()
                    .shippingFee(BigDecimal.ZERO)
                    .zone(zone)
                    .estimatedDelivery(estimatedDelivery)
                    .freeShipping(true)
                    .description("Miễn phí vận chuyển & lắp đặt tận nơi cho đơn hàng từ 10.000.000đ")
                    .build();
        }

        if (isInnerCity && amount.compareTo(new BigDecimal("5000000")) >= 0) {
            return ShippingQuote.builder()
                    .shippingFee(BigDecimal.ZERO)
                    .zone(zone)
                    .estimatedDelivery(estimatedDelivery)
                    .freeShipping(true)
                    .description("Miễn phí vận chuyển nội thành cho đơn hàng từ 5.000.000đ")
                    .build();
        }

        BigDecimal fee = isInnerCity ? INNER_CITY_FEE : PROVINCIAL_HEAVY_FEE;
        return ShippingQuote.builder()
                .shippingFee(fee)
                .zone(zone)
                .estimatedDelivery(estimatedDelivery)
                .freeShipping(false)
                .description(isInnerCity
                        ? "Phí vận chuyển & lắp đặt tiêu chuẩn nội thành"
                        : "Phí xe tải chuyên dụng vận chuyển nội thất liên tỉnh")
                .build();
    }

    private String removeAccents(String text) {
        if (text == null) return "";
        String normalized = Normalizer.normalize(text, Normalizer.Form.NFD);
        return normalized.replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D');
    }
}
