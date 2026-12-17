package com.phuquy.furniture.controller;

import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.dto.response.PaymentResultDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.Role;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.GlobalExceptionHandler;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.UserRepository;
import com.phuquy.furniture.service.VnpayService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;

import java.security.Principal;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.math.BigDecimal;
import java.util.Map;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
class PaymentControllerTest {

    private MockMvc mockMvc;
    private Principal principal;

    @Mock private VnpayService vnpayService;
    @Mock private VnpayConfig vnpayConfig;
    @Mock private OrderRepository orderRepository;
    @Mock private UserRepository userRepository;

    @InjectMocks
    private PaymentController paymentController;

    @BeforeEach
    void setup() {
        mockMvc = MockMvcBuilders.standaloneSetup(paymentController)
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
        principal = () -> "khach@phuquy.com";
    }

    private void mockOwnedOrder() {
        User owner = User.builder().id(7L).email("khach@phuquy.com").build();
        Role role = Role.builder().name("ROLE_USER").build();
        owner.setRole(role);
        Order order = Order.builder().id(1L).orderCode("PQ-TEST-01").user(owner).build();
        when(orderRepository.findByOrderCode("PQ-TEST-01")).thenReturn(Optional.of(order));
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(owner));
    }

    @Test
    @DisplayName("GET /payments/status/{orderCode} trả về trạng thái cho đơn thuộc quyền người dùng")
    void testGetPaymentStatusEndpoint() throws Exception {
        mockOwnedOrder();
        when(vnpayService.getOrderPaymentStatus("PQ-TEST-01")).thenReturn(Map.of(
                "orderCode", "PQ-TEST-01",
                "paymentStatus", "PAID",
                "orderStatus", "CONFIRMED"
        ));

        mockMvc.perform(get("/api/v1/payments/status/PQ-TEST-01").principal(principal))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.paymentStatus").value("PAID"));
    }

    @Test
    @DisplayName("GET /payments/status/{orderCode} từ chối khi không có người dùng đăng nhập")
    void testGetPaymentStatusRequiresAuth() throws Exception {
        mockMvc.perform(get("/api/v1/payments/status/PQ-TEST-01"))
                .andExpect(status().isBadRequest());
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
