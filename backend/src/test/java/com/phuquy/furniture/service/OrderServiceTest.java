package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.CreateOrderRequest;
import com.phuquy.furniture.dto.response.OrderDTO;
import com.phuquy.furniture.entity.*;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock private OrderRepository orderRepository;
    @Mock private OrderItemRepository orderItemRepository;
    @Mock private UserRepository userRepository;
    @Mock private CartRepository cartRepository;
    @Mock private CartItemRepository cartItemRepository;
    @Mock private ProductRepository productRepository;
    @Mock private ProductVariantRepository productVariantRepository;
    @Mock private VoucherService voucherService;
    @Mock private VnpayService vnpayService;
    @Mock private ShippingService shippingService;
    @Mock private EmailService emailService;
    @Mock private AuditLogService auditLogService;

    @InjectMocks
    private OrderService orderService;

    private User customer;
    private Product sofa;
    private Cart cart;

    @BeforeEach
    void setUp() {
        Role role = Role.builder().id(1L).name(Role.ROLE_CUSTOMER).build();
        customer = User.builder()
                .id(10L)
                .email("khach@phuquy.com")
                .fullName("Nguyễn Văn A")
                .role(role)
                .build();

        sofa = Product.builder()
                .id(100L)
                .name("Sofa Da Ý")
                .price(new BigDecimal("20000000"))
                .stockQuantity(5)
                .build();

        cart = Cart.builder()
                .id(1L)
                .user(customer)
                .items(new ArrayList<>())
                .build();

        CartItem item = CartItem.builder()
                .id(1L)
                .cart(cart)
                .product(sofa)
                .quantity(2)
                .price(new BigDecimal("20000000"))
                .build();
        cart.getItems().add(item);
    }

    @Test
    @DisplayName("Đặt hàng trừ tồn kho bằng Pessimistic Lock và tính tổng tiền chính xác")
    void testCreateOrderLocksAndDeductsStock() {
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(cartRepository.findByUserId(10L)).thenReturn(Optional.of(cart));
        when(productRepository.findByIdWithLock(100L)).thenReturn(Optional.of(sofa));
        when(shippingService.calculateShipping(any(), any())).thenReturn(
                ShippingService.ShippingQuote.builder().shippingFee(BigDecimal.ZERO).freeShipping(true).build()
        );
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        CreateOrderRequest req = new CreateOrderRequest();
        req.setRecipientName("Nguyễn Văn A");
        req.setRecipientPhone("0909123456");
        req.setShippingAddress("TP. Hồ Chí Minh");
        req.setPaymentMethod(Order.PaymentMethod.COD);

        OrderDTO dto = orderService.createOrder("khach@phuquy.com", req);

        assertNotNull(dto);
        assertEquals(3, sofa.getStockQuantity()); // 5 - 2 = 3
        assertEquals(new BigDecimal("40000000"), dto.getTotalAmount());
        verify(productRepository).findByIdWithLock(100L);
        verify(emailService).sendOrderConfirmation(eq("khach@phuquy.com"), any(Order.class));
    }

    @Test
    @DisplayName("Từ chối đặt hàng khi tồn kho không đủ")
    void testCreateOrderThrowsWhenInsufficientStock() {
        sofa.setStockQuantity(1); // Chỉ còn 1 nhưng giỏ đặt 2
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(cartRepository.findByUserId(10L)).thenReturn(Optional.of(cart));
        when(productRepository.findByIdWithLock(100L)).thenReturn(Optional.of(sofa));

        CreateOrderRequest req = new CreateOrderRequest();
        req.setRecipientName("Nguyễn Văn A");
        req.setRecipientPhone("0909123456");
        req.setShippingAddress("TP.HCM");
        req.setPaymentMethod(Order.PaymentMethod.COD);

        assertThrows(BadRequestException.class, () -> orderService.createOrder("khach@phuquy.com", req));
    }

    @Test
    @DisplayName("Hủy đơn hàng tự động hoàn trả lại tồn kho và voucher")
    void testCancelOrderRestoresStockAndVoucher() {
        Order order = Order.builder()
                .id(1L)
                .orderCode("PQ-261201-9999")
                .user(customer)
                .status(Order.OrderStatus.PENDING)
                .voucherCode("PHUQUY10")
                .totalAmount(new BigDecimal("36000000"))
                .items(List.of(OrderItem.builder().product(sofa).quantity(2).build()))
                .build();

        when(orderRepository.findByOrderCode("PQ-261201-9999")).thenReturn(Optional.of(order));
        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(productRepository.findByIdWithLock(100L)).thenReturn(Optional.of(sofa));
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        OrderDTO cancelled = orderService.cancelOrder("PQ-261201-9999", "khach@phuquy.com", "Đổi ý");

        assertEquals("CANCELLED", cancelled.getStatus());
        assertEquals(7, sofa.getStockQuantity()); // 5 + 2 = 7
        verify(voucherService).revertVoucherUsage("PHUQUY10", "PQ-261201-9999");
    }

    @Test
    @DisplayName("Đặt hàng theo biến thể SKU trừ tồn kho riêng của biến thể")
    void testCreateOrderWithVariantLocksAndDeductsVariantStock() {
        ProductVariant variant = ProductVariant.builder()
                .id(555L)
                .product(sofa)
                .sku("SF-COGNAC-2M4")
                .colorName("Nâu Cognac")
                .price(new BigDecimal("24000000"))
                .stockQuantity(4)
                .isActive(true)
                .build();

        CartItem variantCartItem = CartItem.builder()
                .id(2L)
                .cart(cart)
                .product(sofa)
                .variant(variant)
                .quantity(1)
                .price(new BigDecimal("24000000"))
                .build();
        cart.setItems(new ArrayList<>(List.of(variantCartItem)));

        when(userRepository.findByEmail("khach@phuquy.com")).thenReturn(Optional.of(customer));
        when(cartRepository.findByUserId(10L)).thenReturn(Optional.of(cart));
        when(productRepository.findByIdWithLock(100L)).thenReturn(Optional.of(sofa));
        when(productVariantRepository.findByIdWithLock(555L)).thenReturn(Optional.of(variant));
        when(shippingService.calculateShipping(any(), any())).thenReturn(
                ShippingService.ShippingQuote.builder().shippingFee(BigDecimal.ZERO).freeShipping(true).build()
        );
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        CreateOrderRequest req = new CreateOrderRequest();
        req.setRecipientName("Nguyễn Văn A");
        req.setRecipientPhone("0909123456");
        req.setShippingAddress("TP.HCM");
        req.setPaymentMethod(Order.PaymentMethod.INSTALLMENT);
        req.setInstallmentMonths(6);

        OrderDTO dto = orderService.createOrder("khach@phuquy.com", req);

        assertEquals(3, variant.getStockQuantity()); // 4 - 1 = 3
        assertEquals(5, sofa.getStockQuantity()); // Product stock unchanged
        assertEquals(6, dto.getInstallmentMonths());
        assertEquals("INSTALLMENT", dto.getPaymentMethod());
        verify(productVariantRepository).findByIdWithLock(555L);
    }

    @Test
    @DisplayName("Tự động hủy đơn hàng thanh toán online quá hạn và hoàn trả tồn kho")
    void testCancelExpiredUnpaidOnlineOrders() {
        Order expiredOrder = Order.builder()
                .id(77L)
                .orderCode("PQ-EXPIRED-01")
                .status(Order.OrderStatus.PENDING)
                .paymentStatus(Order.PaymentStatus.UNPAID)
                .paymentMethod(Order.PaymentMethod.VNPAY)
                .items(List.of(OrderItem.builder().product(sofa).quantity(2).build()))
                .build();

        when(orderRepository.findExpiredUnpaidOnlineOrders(any())).thenReturn(List.of(expiredOrder));
        when(productRepository.findByIdWithLock(100L)).thenReturn(Optional.of(sofa));

        int count = orderService.cancelExpiredUnpaidOnlineOrders(30);

        assertEquals(1, count);
        assertEquals(Order.OrderStatus.CANCELLED, expiredOrder.getStatus());
        assertEquals(7, sofa.getStockQuantity()); // 5 + 2 restored
    }
}
