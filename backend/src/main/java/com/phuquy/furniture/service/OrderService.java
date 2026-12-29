package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.AddToCartRequest;
import com.phuquy.furniture.dto.request.CreateOrderRequest;
import com.phuquy.furniture.dto.request.UpdateOrderStatusRequest;
import com.phuquy.furniture.dto.response.DashboardStatsDTO;
import com.phuquy.furniture.dto.response.OrderDTO;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.entity.*;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class OrderService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final UserRepository userRepository;
    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final VoucherService voucherService;
    private final VnpayService vnpayService;
    private final ShippingService shippingService;
    private final EmailService emailService;
    private final AuditLogService auditLogService;
    private final CartService cartService;

    /** Mua lại: đưa toàn bộ sản phẩm trong đơn cũ vào giỏ (bỏ qua sản phẩm đã ngừng bán/hết hàng). */
    @Transactional
    public int reorder(String email, String orderCode) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Order order = orderRepository.findByOrderCodeAndUserId(orderCode, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng " + orderCode));

        int added = 0;
        for (OrderItem item : order.getItems()) {
            if (item.getProduct() == null) continue;
            AddToCartRequest req = new AddToCartRequest();
            req.setProductId(item.getProduct().getId());
            req.setVariantId(item.getVariantId());
            req.setQuantity(item.getQuantity());
            req.setOptionValueIds(null); // chọn lại option khi cần
            try {
                cartService.addToCart(email, req);
                added++;
            } catch (BadRequestException | ResourceNotFoundException e) {
                log.warn("Reorder bỏ qua item {}: {}", item.getProductName(), e.getMessage());
            }
        }
        return added;
    }

    @Transactional
    public OrderDTO createOrder(String email, CreateOrderRequest request) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        Cart cart = cartRepository.findByUserId(user.getId())
                .orElseThrow(() -> new BadRequestException("Giỏ hàng của bạn đang trống"));

        if (cart.getItems() == null || cart.getItems().isEmpty()) {
            throw new BadRequestException("Giỏ hàng của bạn đang trống, không thể đặt hàng");
        }

        List<CartItem> itemsToOrder = new ArrayList<>(cart.getItems());
        if (request.getCartItemIds() != null && !request.getCartItemIds().isEmpty()) {
            itemsToOrder = itemsToOrder.stream()
                    .filter(i -> request.getCartItemIds().contains(i.getId()))
                    .collect(Collectors.toList());
            if (itemsToOrder.isEmpty()) {
                throw new BadRequestException("Không tìm thấy sản phẩm nào được chọn trong giỏ hàng");
            }
        }

        // Tạo mã đơn hàng độc nhất
        String timestamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyMMddHHmm"));
        int randomSuffix = ThreadLocalRandom.current().nextInt(1000, 9999);
        String orderCode = "PQ-" + timestamp + "-" + randomSuffix;

        BigDecimal totalAmount = BigDecimal.ZERO;
        List<OrderItem> orderItems = new ArrayList<>();

        Order order = Order.builder()
                .orderCode(orderCode)
                .user(user)
                .shippingFee(BigDecimal.ZERO)
                .status(Order.OrderStatus.PENDING)
                .paymentMethod(request.getPaymentMethod())
                .paymentStatus(Order.PaymentStatus.UNPAID)
                .recipientName(request.getRecipientName())
                .recipientPhone(request.getRecipientPhone())
                .shippingAddress(request.getShippingAddress())
                .note(request.getNote())
                .companyName(request.getCompanyName())
                .taxCode(request.getTaxCode())
                .invoiceEmail(request.getInvoiceEmail())
                .installmentMonths(request.getInstallmentMonths() != null ? request.getInstallmentMonths() : 0)
                .build();

        for (CartItem cartItem : itemsToOrder) {
            Long prodId = cartItem.getProduct().getId();
            Product product = productRepository.findByIdWithLock(prodId)
                    .orElseThrow(() -> new BadRequestException("Sản phẩm ID: " + prodId + " không tồn tại"));

            Long variantId = null;
            String variantLabel = null;
            String itemName = product.getName();
            String itemThumb = product.getThumbnail();

            if (cartItem.getVariant() != null) {
                ProductVariant variant = productVariantRepository.findByIdWithLock(cartItem.getVariant().getId())
                        .orElseThrow(() -> new BadRequestException("Biến thể SKU không tồn tại"));
                if (variant.getStockQuantity() < cartItem.getQuantity()) {
                    throw new BadRequestException("Phiên bản '" + variant.getDisplayLabel() + "' của sản phẩm '" + product.getName() + "' không đủ tồn kho");
                }
                variant.setStockQuantity(variant.getStockQuantity() - cartItem.getQuantity());
                productVariantRepository.save(variant);
                variantId = variant.getId();
                variantLabel = variant.getDisplayLabel();
                itemName = product.getName() + " (" + variant.getColorName() + ")";
                if (variant.getImageUrl() != null && !variant.getImageUrl().isBlank()) {
                    itemThumb = variant.getImageUrl();
                }
            } else {
                if (product.getStockQuantity() < cartItem.getQuantity()) {
                    throw new BadRequestException("Sản phẩm '" + product.getName() + "' không đủ số lượng trong kho");
                }
                // Trừ số lượng tồn kho an toàn với khóa bi quan
                product.setStockQuantity(product.getStockQuantity() - cartItem.getQuantity());
                productRepository.save(product);
            }

            BigDecimal unitPrice = cartItem.getPrice();
            BigDecimal itemTotal = unitPrice.multiply(BigDecimal.valueOf(cartItem.getQuantity()));
            totalAmount = totalAmount.add(itemTotal);

            OrderItem orderItem = OrderItem.builder()
                    .order(order)
                    .product(product)
                    .variantId(variantId)
                    .variantLabel(variantLabel)
                    .productName(itemName)
                    .productThumbnail(itemThumb)
                    .quantity(cartItem.getQuantity())
                    .unitPrice(unitPrice)
                    .totalPrice(itemTotal)
                    .selectedOptions(cartItem.getSelectedOptions())
                    .build();

            orderItems.add(orderItem);
        }

        BigDecimal discountAmount = BigDecimal.ZERO;
        String voucherCode = null;
        if (request.getVoucherCode() != null && !request.getVoucherCode().isBlank()) {
            voucherCode = request.getVoucherCode().trim().toUpperCase();
            com.phuquy.furniture.dto.request.ApplyVoucherRequest applyReq = new com.phuquy.furniture.dto.request.ApplyVoucherRequest();
            applyReq.setCode(voucherCode);
            applyReq.setOrderAmount(totalAmount);
            com.phuquy.furniture.dto.response.ApplyVoucherResponse voucherRes = voucherService.calculateDiscount(applyReq, user.getId());
            discountAmount = voucherRes.getDiscountAmount();
            totalAmount = voucherRes.getFinalAmount();
            voucherService.recordVoucherUsage(voucherCode, user, orderCode);
        }

        // Tính phí vận chuyển tự động theo vùng & giá trị đơn hàng
        ShippingService.ShippingQuote shippingQuote = shippingService.calculateShipping(request.getShippingAddress(), totalAmount);
        BigDecimal shippingFee = shippingQuote.getShippingFee();
        totalAmount = totalAmount.add(shippingFee);

        order.setDiscountAmount(discountAmount);
        order.setVoucherCode(voucherCode);
        order.setShippingFee(shippingFee);
        order.setTotalAmount(totalAmount);

        // Tính số tiền đặt cọc (nếu chọn cọc 30% / 50% qua VNPAY / VietQR / MoMo)
        boolean supportsOnlineDeposit = request.getPaymentMethod() == Order.PaymentMethod.VNPAY
                || request.getPaymentMethod() == Order.PaymentMethod.BANKING
                || request.getPaymentMethod() == Order.PaymentMethod.MOMO;

        int depositPct;
        BigDecimal depositAmt;
        if (supportsOnlineDeposit) {
            int requestedPct = request.getDepositPercent() != null ? request.getDepositPercent() : 100;
            if (requestedPct != 30 && requestedPct != 50 && requestedPct != 100) {
                throw new BadRequestException("Tỷ lệ đặt cọc chỉ hỗ trợ 30%, 50% hoặc thanh toán toàn bộ 100%");
            }
            depositPct = requestedPct;
            depositAmt = (depositPct == 100)
                    ? totalAmount
                    : totalAmount.multiply(BigDecimal.valueOf(depositPct))
                            .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
        } else {
            depositPct = 0;
            depositAmt = BigDecimal.ZERO;
        }
        order.setDepositPercent(depositPct);
        order.setDepositAmount(depositAmt);
        order.setPaidAmount(BigDecimal.ZERO);
        order.setRemainingAmount(totalAmount);

        order.setItems(orderItems);

        Order savedOrder = orderRepository.save(order);

        // Chỉ xóa các item đã thanh toán khỏi giỏ (hỗ trợ checkout một phần)
        List<Long> orderedItemIds = itemsToOrder.stream().map(CartItem::getId).collect(Collectors.toList());
        cart.getItems().removeIf(i -> orderedItemIds.contains(i.getId()));
        if (!orderedItemIds.isEmpty()) cartItemRepository.deleteByIdIn(orderedItemIds);

        // Gửi email xác nhận đơn hàng bất đồng bộ
        emailService.sendOrderConfirmation(user.getEmail(), savedOrder);

        log.info("Order created successfully: {} by {}", savedOrder.getOrderCode(), user.getEmail());
        OrderDTO orderDTO = OrderDTO.fromEntity(savedOrder);

        if (savedOrder.getPaymentMethod() == Order.PaymentMethod.VNPAY) {
            try {
                String paymentUrl = vnpayService.createPaymentUrl(savedOrder, "127.0.0.1");
                orderDTO.setPaymentUrl(paymentUrl);
            } catch (Exception e) {
                log.error("Không thể tạo liên kết thanh toán VNPAY cho đơn {}: {}", savedOrder.getOrderCode(), e.getMessage());
            }
        }

        return orderDTO;
    }

    @Transactional(readOnly = true)
    public List<OrderDTO> getUserOrders(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        return orderRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(OrderDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public OrderDTO getOrderByCode(String orderCode, String email) {
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        boolean isAdmin = user.getRole().getName().equals(Role.ROLE_ADMIN);
        if (!isAdmin && (order.getUser() == null || !order.getUser().getId().equals(user.getId()))) {
            throw new BadRequestException("Bạn không có quyền xem đơn hàng này");
        }

        return OrderDTO.fromEntity(order);
    }

    @Transactional(readOnly = true)
    public PageResponse<OrderDTO> getAllOrders(int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("createdAt").descending());
        Page<Order> orderPage = orderRepository.findAllByOrderByCreatedAtDesc(pageable);
        return PageResponse.from(orderPage.map(OrderDTO::fromEntity));
    }

    @Transactional
    public OrderDTO updateOrderStatus(Long orderId, UpdateOrderStatusRequest request) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng với ID: " + orderId));

        Order.OrderStatus oldStatus = order.getStatus();
        Order.OrderStatus newStatus = request.getStatus();

        // Nếu chuyển sang trạng thái CANCELLED và trước đó chưa hủy -> Hoàn trả tồn kho và voucher
        if (newStatus == Order.OrderStatus.CANCELLED && oldStatus != Order.OrderStatus.CANCELLED) {
            restoreStockAndVoucher(order);
        }

        order.setStatus(newStatus);
        if (request.getPaymentStatus() != null) {
            order.setPaymentStatus(request.getPaymentStatus());
            if (request.getPaymentStatus() == Order.PaymentStatus.PAID) {
                order.setPaidAmount(order.getTotalAmount());
                order.setRemainingAmount(BigDecimal.ZERO);
            } else if (request.getPaymentStatus() == Order.PaymentStatus.DEPOSIT_PAID) {
                BigDecimal dep = order.getPayableOnlineAmount();
                order.setPaidAmount(dep);
                order.setRemainingAmount(order.getTotalAmount().subtract(dep).max(BigDecimal.ZERO));
            } else if (request.getPaymentStatus() == Order.PaymentStatus.UNPAID) {
                order.setPaidAmount(BigDecimal.ZERO);
                order.setRemainingAmount(order.getTotalAmount());
            }
        }
        if (request.getShippingCarrier() != null && !request.getShippingCarrier().isBlank()) {
            order.setShippingCarrier(request.getShippingCarrier().trim());
        }
        if (request.getTrackingCode() != null && !request.getTrackingCode().isBlank()) {
            order.setTrackingCode(request.getTrackingCode().trim().toUpperCase());
        }

        // Ghi nhận dấu mốc thời gian & tự động cấp mã vận đơn khi giao hàng
        if (newStatus == Order.OrderStatus.CONFIRMED && order.getConfirmedAt() == null) {
            order.setConfirmedAt(LocalDateTime.now());
        } else if (newStatus == Order.OrderStatus.SHIPPING) {
            if (order.getConfirmedAt() == null) order.setConfirmedAt(LocalDateTime.now());
            if (order.getShippedAt() == null) order.setShippedAt(LocalDateTime.now());
            if (order.getShippingCarrier() == null || order.getShippingCarrier().isBlank()) {
                order.setShippingCarrier("Phú Quý Express");
            }
            if (order.getTrackingCode() == null || order.getTrackingCode().isBlank()) {
                order.setTrackingCode("VD-" + order.getOrderCode().replace("PQ-", ""));
            }
        } else if (newStatus == Order.OrderStatus.COMPLETED) {
            if (order.getConfirmedAt() == null) order.setConfirmedAt(LocalDateTime.now());
            if (order.getShippedAt() == null) order.setShippedAt(LocalDateTime.now());
            if (order.getCompletedAt() == null) order.setCompletedAt(LocalDateTime.now());
            order.setPaymentStatus(Order.PaymentStatus.PAID);
            order.setPaidAmount(order.getTotalAmount());
            order.setRemainingAmount(BigDecimal.ZERO);
        }

        Order saved = orderRepository.save(order);
        if (saved.getUser() != null) {
            emailService.sendOrderStatusUpdate(saved.getUser().getEmail(), saved);
        }
        auditLogService.log("UPDATE_ORDER_STATUS", "ORDER", saved.getOrderCode(),
                "Cập nhật trạng thái từ " + oldStatus.name() + " -> " + newStatus.name());

        return OrderDTO.fromEntity(saved);
    }

    @Transactional
    public OrderDTO cancelOrder(String orderCode, String email, String reason) {
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        boolean isAdmin = user.getRole().getName().equals(Role.ROLE_ADMIN);
        if (!isAdmin && (order.getUser() == null || !order.getUser().getId().equals(user.getId()))) {
            throw new BadRequestException("Bạn không có quyền hủy đơn hàng này");
        }

        if (order.getStatus() == Order.OrderStatus.SHIPPING || order.getStatus() == Order.OrderStatus.COMPLETED) {
            throw new BadRequestException("Đơn hàng đang giao hoặc đã hoàn thành, không thể hủy");
        }

        if (order.getStatus() == Order.OrderStatus.CANCELLED) {
            throw new BadRequestException("Đơn hàng này đã được hủy trước đó");
        }

        order.setStatus(Order.OrderStatus.CANCELLED);
        if (reason != null && !reason.isBlank()) {
            order.setNote((order.getNote() != null ? order.getNote() + " | " : "") + "Lý do hủy: " + reason);
        }

        // Hoàn trả tồn kho và voucher
        restoreStockAndVoucher(order);

        log.info("Order {} cancelled by {}. Stock and voucher restored successfully.", orderCode, email);
        auditLogService.log("CANCEL_ORDER", "ORDER", orderCode,
                "Hủy đơn hàng bởi " + email + (reason != null ? " - Lý do: " + reason : ""));
        return OrderDTO.fromEntity(orderRepository.save(order));
    }

    @Transactional
    public int cancelExpiredUnpaidOnlineOrders(int timeoutMinutes) {
        LocalDateTime cutoff = LocalDateTime.now().minusMinutes(timeoutMinutes);
        List<Order> expiredOrders = orderRepository.findExpiredUnpaidOnlineOrders(cutoff);
        int count = 0;
        for (Order order : expiredOrders) {
            order.setStatus(Order.OrderStatus.CANCELLED);
            order.setNote((order.getNote() != null ? order.getNote() + " | " : "")
                    + "Tự động hủy do quá hạn thanh toán " + timeoutMinutes + " phút");
            restoreStockAndVoucher(order);
            orderRepository.save(order);
            auditLogService.log("AUTO_CANCEL_EXPIRED", "ORDER", order.getOrderCode(),
                    "Tự động giải phóng tồn kho do đơn thanh toán online quá hạn " + timeoutMinutes + " phút");
            count++;
        }
        return count;
    }

    private void restoreStockAndVoucher(Order order) {
        if (order.getItems() != null) {
            for (OrderItem item : order.getItems()) {
                if (item.getVariantId() != null) {
                    productVariantRepository.findByIdWithLock(item.getVariantId()).ifPresent(variant -> {
                        variant.setStockQuantity(variant.getStockQuantity() + item.getQuantity());
                        productVariantRepository.save(variant);
                    });
                } else if (item.getProduct() != null) {
                    Product product = productRepository.findByIdWithLock(item.getProduct().getId())
                            .orElse(item.getProduct());
                    product.setStockQuantity(product.getStockQuantity() + item.getQuantity());
                    productRepository.save(product);
                }
            }
        }
        if (order.getVoucherCode() != null && !order.getVoucherCode().isBlank()) {
            voucherService.revertVoucherUsage(order.getVoucherCode(), order.getOrderCode());
        }
    }

    @Transactional(readOnly = true)
    public DashboardStatsDTO getDashboardStats() {
        long totalOrders = orderRepository.countTotalOrders();
        BigDecimal totalRevenue = orderRepository.calculateTotalRevenue();
        long totalProducts = productRepository.count();
        long totalUsers = userRepository.count();

        return DashboardStatsDTO.builder()
                .totalRevenue(totalRevenue != null ? totalRevenue : BigDecimal.ZERO)
                .totalOrders(totalOrders)
                .totalProducts(totalProducts)
                .totalUsers(totalUsers)
                .build();
    }
}
