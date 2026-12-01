package com.phuquy.furniture.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class OrderCleanupScheduler {

    private final OrderService orderService;
    private static final int PAYMENT_RESERVATION_TTL_MINUTES = 30;

    /**
     * Quét định kỳ mỗi 5 phút để hủy các đơn thanh toán online (VNPAY/VietQR/MoMo) quá hạn 30 phút
     * và hoàn trả tồn kho giữ chỗ (Stock Reservation TTL)
     */
    @Scheduled(fixedDelay = 300_000, initialDelay = 60_000)
    public void releaseExpiredReservations() {
        try {
            int released = orderService.cancelExpiredUnpaidOnlineOrders(PAYMENT_RESERVATION_TTL_MINUTES);
            if (released > 0) {
                log.info("OrderCleanupScheduler: Đã tự động giải phóng tồn kho cho {} đơn hàng quá hạn thanh toán.", released);
            }
        } catch (Exception e) {
            log.warn("Lỗi trong tiến trình giải phóng tồn kho quá hạn: {}", e.getMessage());
        }
    }
}
