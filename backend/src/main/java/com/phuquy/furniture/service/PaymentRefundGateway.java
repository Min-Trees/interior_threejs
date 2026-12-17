package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.Order;

import java.math.BigDecimal;

/**
 * Cổng hoàn tiền trừu tượng. Hiện có 2 implementation:
 *  - SimulatedRefundGateway: ghi nhận giao dịch giả lập (mặc định, sandbox local).
 *  - VnpayRefundGateway: gọi API refund thật của VNPay sandbox khi cấu hình đầy đủ.
 *
 * Chọn implementation qua app.payment.refund-gateway=simulated|vnpay.
 */
public interface PaymentRefundGateway {

    String TYPE_SIMULATED = "simulated";
    String TYPE_VNPAY = "vnpay";

    RefundResult refund(Order order, BigDecimal amount, String reason);

    record RefundResult(boolean success, String transactionNo, String message, String gatewayType) {
        public static RefundResult simulated(String transactionNo) {
            return new RefundResult(true, transactionNo, "Đã ghi nhận hoàn tiền (chế độ thử nghiệm)", TYPE_SIMULATED);
        }

        public static RefundResult failed(String message) {
            return new RefundResult(false, null, message, TYPE_SIMULATED);
        }
    }
}
