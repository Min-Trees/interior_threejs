package com.phuquy.furniture.service;

import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.dto.request.VietQrWebhookDTO;
import com.phuquy.furniture.dto.response.PaymentResultDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.PaymentTransaction;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.PaymentTransactionRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class VnpayServiceTest {

    @Mock private VnpayConfig vnpayConfig;
    @Mock private OrderRepository orderRepository;
    @Mock private PaymentTransactionRepository paymentTransactionRepository;
    @Mock private AuditLogService auditLogService;

    @InjectMocks
    private VnpayService vnpayService;

    private Order pendingOrder;

    @BeforeEach
    void setUp() {
        pendingOrder = Order.builder()
                .id(1L)
                .orderCode("PQ-261201-8888")
                .totalAmount(new BigDecimal("15000000"))
                .status(Order.OrderStatus.PENDING)
                .paymentStatus(Order.PaymentStatus.UNPAID)
                .paymentMethod(Order.PaymentMethod.BANKING)
                .build();
    }

    @Test
    @DisplayName("Webhook VietQR tự động trích xuất mã đơn từ nội dung chuyển khoản và cập nhật PAID")
    void testVietQrWebhookExtractsOrderCodeAndMarksPaid() {
        when(orderRepository.findByOrderCode("PQ-261201-8888")).thenReturn(Optional.of(pendingOrder));
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        VietQrWebhookDTO webhook = VietQrWebhookDTO.builder()
                .transferContent("KHACH CHUYEN KHOAN THANH TOAN PQ-261201-8888")
                .amount(new BigDecimal("15000000"))
                .transactionNo("FT261201999")
                .bankCode("MB")
                .build();

        PaymentResultDTO result = vnpayService.processVietQrWebhook(webhook);

        assertTrue(result.isSuccess());
        assertEquals("PQ-261201-8888", result.getOrderCode());
        assertEquals(Order.PaymentStatus.PAID, pendingOrder.getPaymentStatus());
        assertEquals(Order.OrderStatus.CONFIRMED, pendingOrder.getStatus());
        verify(paymentTransactionRepository).save(any(PaymentTransaction.class));
    }

    @Test
    @DisplayName("Webhook VietQR từ chối khi số tiền chuyển khoản nhỏ hơn giá trị đơn hàng")
    void testVietQrWebhookRejectsUnderpayment() {
        when(orderRepository.findByOrderCode("PQ-261201-8888")).thenReturn(Optional.of(pendingOrder));

        VietQrWebhookDTO webhook = VietQrWebhookDTO.builder()
                .orderCode("PQ-261201-8888")
                .amount(new BigDecimal("10000000")) // Thiếu 5 triệu
                .build();

        assertThrows(BadRequestException.class, () -> vnpayService.processVietQrWebhook(webhook));
        assertEquals(Order.PaymentStatus.UNPAID, pendingOrder.getPaymentStatus());
    }

    @Test
    @DisplayName("Webhook MoMo xác nhận thanh toán ví điện tử thành công")
    void testMomoWebhookMarksOrderPaid() {
        when(orderRepository.findByOrderCode("PQ-261201-8888")).thenReturn(Optional.of(pendingOrder));
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        VietQrWebhookDTO webhook = VietQrWebhookDTO.builder()
                .orderCode("PQ-261201-8888")
                .amount(new BigDecimal("15000000"))
                .transactionNo("MOMO-999999")
                .build();

        PaymentResultDTO result = vnpayService.processMomoWebhook(webhook);

        assertTrue(result.isSuccess());
        assertEquals(Order.PaymentStatus.PAID, pendingOrder.getPaymentStatus());
        assertEquals(Order.OrderStatus.CONFIRMED, pendingOrder.getStatus());
        verify(paymentTransactionRepository).save(any(PaymentTransaction.class));
    }

    @Test
    @DisplayName("Đặt cọc 30% qua VietQR cập nhật DEPOSIT_PAID, paidAmount và remainingAmount chính xác")
    void testDepositPaymentMarksDepositPaidWithRemainingBalance() {
        Order depositOrder = Order.builder()
                .id(2L)
                .orderCode("PQ-261229-3030")
                .totalAmount(new BigDecimal("15000000"))
                .depositPercent(30)
                .depositAmount(new BigDecimal("4500000"))
                .paidAmount(BigDecimal.ZERO)
                .remainingAmount(new BigDecimal("15000000"))
                .status(Order.OrderStatus.PENDING)
                .paymentStatus(Order.PaymentStatus.UNPAID)
                .paymentMethod(Order.PaymentMethod.BANKING)
                .build();

        when(orderRepository.findByOrderCode("PQ-261229-3030")).thenReturn(Optional.of(depositOrder));
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        VietQrWebhookDTO webhook = VietQrWebhookDTO.builder()
                .orderCode("PQ-261229-3030")
                .amount(new BigDecimal("4500000"))
                .transactionNo("FT-DEPOSIT-30")
                .bankCode("MB")
                .build();

        PaymentResultDTO result = vnpayService.processVietQrWebhook(webhook);

        assertTrue(result.isSuccess());
        assertTrue(result.isDepositOrder());
        assertEquals(Order.PaymentStatus.DEPOSIT_PAID, depositOrder.getPaymentStatus());
        assertEquals(Order.OrderStatus.CONFIRMED, depositOrder.getStatus());
        assertEquals(0, new BigDecimal("4500000").compareTo(depositOrder.getPaidAmount()));
        assertEquals(0, new BigDecimal("10500000").compareTo(depositOrder.getRemainingAmount()));
    }
}
