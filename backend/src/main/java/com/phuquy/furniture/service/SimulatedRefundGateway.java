package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.Order;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;

/** Hoàn tiền giả lập: chỉ ghi log, không trừ tiền thật. Dùng cho demo/local. */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.payment.refund-gateway", havingValue = "simulated", matchIfMissing = true)
public class SimulatedRefundGateway implements PaymentRefundGateway {

    @Override
    public RefundResult refund(Order order, BigDecimal amount, String reason) {
        String txnNo = "SIMULATED-RF-" + System.currentTimeMillis();
        log.info("[REFUND SIMULATED] Đơn {} - Số tiền {}đ - Lý do: {} - Mã: {}",
                order.getOrderCode(), amount, reason, txnNo);
        return RefundResult.simulated(txnNo);
    }
}
