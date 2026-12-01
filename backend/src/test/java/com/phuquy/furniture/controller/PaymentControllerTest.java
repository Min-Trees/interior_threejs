package com.phuquy.furniture.controller;

import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.dto.response.PaymentResultDTO;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.service.VnpayService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.math.BigDecimal;
import java.util.Map;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
class PaymentControllerTest {

    private MockMvc mockMvc;

    @Mock private VnpayService vnpayService;
    @Mock private VnpayConfig vnpayConfig;
    @Mock private OrderRepository orderRepository;

    @InjectMocks
    private PaymentController paymentController;

    @BeforeEach
    void setup() {
        mockMvc = MockMvcBuilders.standaloneSetup(paymentController).build();
    }

    @Test
    @DisplayName("GET /api/v1/payments/status/{orderCode} trả về trạng thái thanh toán đơn hàng")
    void testGetPaymentStatusEndpoint() throws Exception {
        when(vnpayService.getOrderPaymentStatus("PQ-TEST-01")).thenReturn(Map.of(
                "orderCode", "PQ-TEST-01",
                "paymentStatus", "PAID",
                "orderStatus", "CONFIRMED"
        ));

        mockMvc.perform(get("/api/v1/payments/status/PQ-TEST-01"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.paymentStatus").value("PAID"));
    }

    @Test
    @DisplayName("POST /api/v1/payments/webhook/vietqr xử lý webhook ngân hàng thành công")
    void testVietQrWebhookEndpoint() throws Exception {
        when(vnpayService.processVietQrWebhook(any())).thenReturn(PaymentResultDTO.builder()
                .success(true)
                .orderCode("PQ-TEST-01")
                .amount(new BigDecimal("10000000"))
                .message("Xác nhận thanh toán VietQR tự động thành công")
                .build());

        mockMvc.perform(post("/api/v1/payments/webhook/vietqr")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"orderCode\":\"PQ-TEST-01\",\"amount\":10000000,\"transactionNo\":\"FT123\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.orderCode").value("PQ-TEST-01"));
    }
}
