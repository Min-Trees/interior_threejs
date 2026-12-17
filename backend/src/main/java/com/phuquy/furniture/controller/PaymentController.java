package com.phuquy.furniture.controller;

import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.dto.request.VietQrWebhookDTO;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.PaymentResultDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.Role;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.UserRepository;
import com.phuquy.furniture.service.VnpayService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import java.security.Principal;

import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final VnpayService vnpayService;
    private final VnpayConfig vnpayConfig;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    /** Đảm bảo người dùng chỉ thao tác với đơn hàng của chính mình (admin được miễn). */
    private Order getOwnedOrder(String orderCode, Principal principal) {
        if (principal == null || principal.getName() == null || principal.getName().isBlank()) {
            throw new BadRequestException("Vui lòng đăng nhập để thực hiện thao tác này");
        }
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));
        User user = userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        boolean isAdmin = user.getRole() != null && Role.ROLE_ADMIN.equals(user.getRole().getName());
        if (!isAdmin && (order.getUser() == null || !order.getUser().getId().equals(user.getId()))) {
            throw new BadRequestException("Bạn không có quyền truy cập đơn hàng này");
        }
        return order;
    }

    /**
     * Tạo liên kết thanh toán VNPAY Sandbox cho đơn hàng đã có
     */
    @GetMapping("/vnpay/create-url")
    public ResponseEntity<ApiResponse<Map<String, String>>> createVnpayUrl(
            @RequestParam String orderCode,
            Principal principal,
            HttpServletRequest request
    ) {
        Order order = getOwnedOrder(orderCode, principal);

        String ipAddress = vnpayConfig.getIpAddress(request);
        String paymentUrl = vnpayService.createPaymentUrl(order, ipAddress);

        Map<String, String> data = new HashMap<>();
        data.put("orderCode", orderCode);
        data.put("paymentUrl", paymentUrl);

        return ResponseEntity.ok(ApiResponse.ok("Tạo liên kết thanh toán VNPAY thành công", data));
    }

    /**
     * Endpoint xử lý phản hồi khi người dùng thanh toán xong và được VNPAY chuyển hướng về
     */
    @GetMapping("/vnpay/callback")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> handleVnpayCallback(
            @RequestParam Map<String, String> queryParams
    ) {
        log.info("Nhận callback từ VNPAY: {}", queryParams);
        PaymentResultDTO result = vnpayService.processCallback(queryParams);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }

    /**
     * Endpoint IPN (Instant Payment Notification) từ Server VNPAY sang Server Phú Quý
     */
    @GetMapping("/vnpay/ipn")
    public ResponseEntity<Map<String, String>> handleVnpayIpn(
            @RequestParam Map<String, String> queryParams
    ) {
        log.info("Nhận IPN từ VNPAY: {}", queryParams);
        PaymentResultDTO result = vnpayService.processCallback(queryParams);
        
        Map<String, String> response = new HashMap<>();
        if (result.isSuccess()) {
            response.put("RspCode", "00");
            response.put("Message", "Confirm Success");
        } else {
            response.put("RspCode", "99");
            response.put("Message", "Payment Failed");
        }
        return ResponseEntity.ok(response);
    }

    /**
     * Webhook nhận tín hiệu thanh toán chuyển khoản ngân hàng VietQR tự động (PayOS, Casso, SePay)
     */
    @PostMapping("/webhook/vietqr")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> handleVietQrWebhook(
            @RequestBody VietQrWebhookDTO webhook
    ) {
        log.info("Nhận Webhook chuyển khoản VietQR: {}", webhook);
        PaymentResultDTO result = vnpayService.processVietQrWebhook(webhook);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }

    /**
     * Webhook xác nhận thanh toán Ví điện tử MoMo
     */
    @PostMapping("/webhook/momo")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> handleMomoWebhook(
            @RequestBody VietQrWebhookDTO webhook
    ) {
        log.info("Nhận Webhook MoMo: {}", webhook);
        PaymentResultDTO result = vnpayService.processMomoWebhook(webhook);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }

    /**
     * Tra cứu trạng thái thanh toán đơn hàng (phục vụ Polling từ Modal VietQR)
     */
    @GetMapping("/status/{orderCode}")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getPaymentStatus(
            @PathVariable String orderCode,
            Principal principal
    ) {
        getOwnedOrder(orderCode, principal);
        Map<String, Object> status = vnpayService.getOrderPaymentStatus(orderCode);
        return ResponseEntity.ok(ApiResponse.ok("Tra cứu trạng thái đơn hàng thành công", status));
    }

    /**
     * Đối soát giao dịch với cổng VNPAY (QueryDR)
     */
    @GetMapping("/vnpay/query")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> queryVnpayTransaction(
            @RequestParam String orderCode,
            Principal principal
    ) {
        getOwnedOrder(orderCode, principal);
        PaymentResultDTO result = vnpayService.queryVnpayTransaction(orderCode);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }

    /**
     * Xác nhận thanh toán thử nghiệm (MoMo/VietQR demo) — có JWT + kiểm tra quyền sở hữu đơn.
     * Webhook công khai chỉ dành cho cổng thanh toán thật (bắt buộc chữ ký khi cấu hình production).
     */
    @PostMapping("/demo/confirm")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> confirmDemoPayment(
            @RequestParam String orderCode,
            @RequestParam(defaultValue = "DEMO") String method,
            Principal principal
    ) {
        getOwnedOrder(orderCode, principal);
        String email = principal != null ? principal.getName() : "demo";
        PaymentResultDTO result = vnpayService.confirmDemoPayment(orderCode, method, email);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }

    /**
     * Hoàn tiền giao dịch VNPAY (Chỉ dành cho Admin)
     */
    @PostMapping("/vnpay/refund")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<PaymentResultDTO>> refundVnpay(
            @RequestParam String orderCode,
            @RequestParam(required = false) BigDecimal amount,
            @RequestParam(required = false, defaultValue = "Admin yêu cầu hoàn tiền") String reason,
            Principal principal
    ) {
        String adminEmail = principal != null ? principal.getName() : "admin";
        PaymentResultDTO result = vnpayService.refundVnpayTransaction(orderCode, amount, reason, adminEmail);
        return ResponseEntity.ok(ApiResponse.ok(result.getMessage(), result));
    }
}
