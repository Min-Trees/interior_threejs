package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.CreateReturnRequest;
import com.phuquy.furniture.dto.response.ReturnRequestDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.ReturnRequest;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.ReturnRequestRepository;
import com.phuquy.furniture.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ReturnRequestServiceTest {

    @Mock private ReturnRequestRepository returnRequestRepository;
    @Mock private OrderRepository orderRepository;
    @Mock private UserRepository userRepository;
    @Mock private AuditLogService auditLogService;

    @InjectMocks
    private ReturnRequestService returnRequestService;

    private User customer;
    private Order completedOrder;

    @BeforeEach
    void setUp() {
        customer = User.builder().id(1L).email("khach@phuquy.com").fullName("Nguyễn Văn A").build();
        completedOrder = Order.builder()
                .id(10L)
                .orderCode("PQ-261201-7777")
                .user(customer)
                .totalAmount(new BigDecimal("25000000"))
                .status(Order.OrderStatus.COMPLETED)
                .createdAt(LocalDateTime.now().minusDays(5))
                .build();
    }

    @Test
    @DisplayName("Tạo yêu cầu đổi trả trong vòng 30 ngày cho đơn đã hoàn thành")
    void testCreateReturnRequestWithin30DaysSuccess() {
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(orderRepository.findByOrderCode("PQ-261201-7777")).thenReturn(Optional.of(completedOrder));
        when(returnRequestRepository.existsByOrderIdAndStatusIn(eq(10L), any())).thenReturn(false);
        when(returnRequestRepository.save(any(ReturnRequest.class))).thenAnswer(inv -> {
            ReturnRequest r = inv.getArgument(0);
            r.setId(99L);
            return r;
        });

        CreateReturnRequest req = new CreateReturnRequest();
        req.setOrderCode("PQ-261201-7777");
        req.setRequestType(ReturnRequest.RequestType.EXCHANGE);
        req.setReason("Muốn đổi sang màu nâu Cognac");

        ReturnRequestDTO dto = returnRequestService.createReturnRequest("khach@phuquy.com", req);

        assertNotNull(dto);
        assertEquals("PENDING", dto.getStatus());
        assertEquals("EXCHANGE", dto.getRequestType());
        verify(auditLogService).log(eq("CREATE_RMA"), eq("ORDER"), eq("PQ-261201-7777"), anyString());
    }

    @Test
    @DisplayName("Từ chối yêu cầu đổi trả nếu đã quá hạn 30 ngày")
    void testRejectExchangeAfter30Days() {
        completedOrder.setCreatedAt(LocalDateTime.now().minusDays(45));
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(orderRepository.findByOrderCode("PQ-261201-7777")).thenReturn(Optional.of(completedOrder));

        CreateReturnRequest req = new CreateReturnRequest();
        req.setOrderCode("PQ-261201-7777");
        req.setRequestType(ReturnRequest.RequestType.EXCHANGE);
        req.setReason("Quá hạn 30 ngày");

        assertThrows(BadRequestException.class, () -> returnRequestService.createReturnRequest("khach@phuquy.com", req));
    }
}
