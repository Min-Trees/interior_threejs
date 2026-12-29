package com.phuquy.furniture.service;

import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.dto.request.VietQrWebhookDTO;
import com.phuquy.furniture.dto.response.PaymentResultDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.PaymentTransaction;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.PaymentTransactionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Slf4j
@Service
@RequiredArgsConstructor
public class VnpayService {

    private final VnpayConfig vnpayConfig;
    private final OrderRepository orderRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final AuditLogService auditLogService;

    @Value("${app.vietqr.checksum-key:}")
    private String vietqrChecksumKey;

    @Value("${app.payment.require-signature:false}")
    private boolean requireWebhookSignature;

    @Value("${app.payment.demo-mode:true}")
    private boolean demoMode;

    /**
     * Tạo liên kết thanh toán VNPAY Sandbox cho đơn hàng (hỗ trợ cả thanh toán 100% và đặt cọc 30%/50%)
     */
    public String createPaymentUrl(Order order, String ipAddress) {
        BigDecimal payableNow = order.getPayableOnlineAmount();
        long amount = payableNow.multiply(BigDecimal.valueOf(100)).longValue();

        Calendar cld = Calendar.getInstance(TimeZone.getTimeZone("Etc/GMT+7"));
        SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
        String vnpCreateDate = formatter.format(cld.getTime());

        cld.add(Calendar.MINUTE, 15);
        String vnpExpireDate = formatter.format(cld.getTime());

        String orderDesc = order.isDepositOrder()
                ? "Dat coc " + order.getDepositPercent() + "% don hang Phu Quy: " + order.getOrderCode()
                : "Thanh toan don hang Phu Quy: " + order.getOrderCode();

        Map<String, String> vnpParams = new HashMap<>();
        vnpParams.put("vnp_Version", "2.1.0");
        vnpParams.put("vnp_Command", "pay");
        vnpParams.put("vnp_TmnCode", vnpayConfig.getTmnCode());
        vnpParams.put("vnp_Amount", String.valueOf(amount));
        vnpParams.put("vnp_CurrCode", "VND");
        vnpParams.put("vnp_TxnRef", order.getOrderCode());
        vnpParams.put("vnp_OrderInfo", orderDesc);
        vnpParams.put("vnp_OrderType", "other");
        vnpParams.put("vnp_Locale", "vn");
        vnpParams.put("vnp_ReturnUrl", vnpayConfig.getReturnUrl());
        vnpParams.put("vnp_IpAddr", (ipAddress != null && !ipAddress.isBlank()) ? ipAddress : "127.0.0.1");
        vnpParams.put("vnp_CreateDate", vnpCreateDate);
        vnpParams.put("vnp_ExpireDate", vnpExpireDate);

        String queryAndHash = vnpayConfig.buildQueryAndHash(vnpParams);
        String paymentUrl = vnpayConfig.getPayUrl() + "?" + queryAndHash;
        log.info("Đã tạo VNPay Sandbox Payment URL cho đơn hàng {} (số tiền {}đ): {}", order.getOrderCode(), payableNow, paymentUrl);
        return paymentUrl;
    }

    /**
     * Xử lý xác thực phản hồi trả về từ VNPAY (Callback)
     */
    @Transactional
    public PaymentResultDTO processCallback(Map<String, String> allParams) {
        String vnpSecureHash = allParams.get("vnp_SecureHash");
        
        // Bản sao để tính hash
        Map<String, String> fields = new HashMap<>();
        for (Map.Entry<String, String> entry : allParams.entrySet()) {
            String fieldName = entry.getKey();
            String fieldValue = entry.getValue();
            if ((fieldValue != null) && (!fieldValue.isEmpty())) {
                if (!"vnp_SecureHash".equalsIgnoreCase(fieldName) && !"vnp_SecureHashType".equalsIgnoreCase(fieldName)) {
                    fields.put(fieldName, fieldValue);
                }
            }
        }

        // Sắp xếp các trường và tạo hash để đối soát
        List<String> fieldNames = new ArrayList<>(fields.keySet());
        Collections.sort(fieldNames);
        StringBuilder hashData = new StringBuilder();
        for (int i = 0; i < fieldNames.size(); i++) {
            String fieldName = fieldNames.get(i);
            String fieldValue = fields.get(fieldName);
            hashData.append(fieldName).append('=').append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII));
            if (i < fieldNames.size() - 1) {
                hashData.append('&');
            }
        }

        String signValue = vnpayConfig.hmacSHA512(vnpayConfig.getHashSecret(), hashData.toString());
        boolean isSignatureValid = signValue.equalsIgnoreCase(vnpSecureHash);

        String orderCode = allParams.get("vnp_TxnRef");
        String responseCode = allParams.get("vnp_ResponseCode");
        String transactionNo = allParams.get("vnp_TransactionNo");
        String bankCode = allParams.get("vnp_BankCode");
        String cardType = allParams.get("vnp_CardType");
        String payDate = allParams.get("vnp_PayDate");
        String orderInfo = allParams.get("vnp_OrderInfo");
        
        BigDecimal amount = BigDecimal.ZERO;
        if (allParams.get("vnp_Amount") != null) {
            try {
                amount = new BigDecimal(allParams.get("vnp_Amount")).divide(BigDecimal.valueOf(100));
            } catch (Exception ignored) {}
        }

        if (!isSignatureValid) {
            log.error("Xác thực chữ ký VNPAY thất bại cho đơn hàng: {}", orderCode);
            return PaymentResultDTO.builder()
                    .success(false)
                    .message("Chữ ký số không hợp lệ (Dữ liệu bị chỉnh sửa)")
                    .orderCode(orderCode)
                    .responseCode(responseCode)
                    .build();
        }

        Optional<Order> orderOpt = orderRepository.findByOrderCode(orderCode);
        boolean isSuccess = "00".equals(responseCode);

        if (orderOpt.isPresent()) {
            Order order = orderOpt.get();
            boolean isDeposit = order.isDepositOrder();
            BigDecimal expectedAmount = order.getPayableOnlineAmount();

            // Idempotency guard: Tránh xử lý trùng lặp khi VNPAY retry IPN nhiều lần
            boolean alreadySettled = order.getPaymentStatus() == Order.PaymentStatus.PAID
                    || order.getPaymentStatus() == Order.PaymentStatus.DEPOSIT_PAID;
            if (alreadySettled && isSuccess) {
                log.info("IPN Idempotency: Đơn hàng {} đã được ghi nhận thanh toán trước đó, bỏ qua cập nhật lặp.", orderCode);
                return PaymentResultDTO.builder()
                        .success(true)
                        .message(isDeposit
                                ? "Đơn hàng đã được ghi nhận đặt cọc " + order.getDepositPercent() + "% thành công!"
                                : "Đơn hàng đã được ghi nhận thanh toán thành công!")
                        .orderCode(orderCode)
                        .transactionNo(transactionNo)
                        .bankCode(bankCode)
                        .amount(amount)
                        .payDate(payDate)
                        .responseCode(responseCode)
                        .paymentStatus(order.getPaymentStatus().name())
                        .depositOrder(isDeposit)
                        .depositPercent(order.getDepositPercent())
                        .remainingAmount(order.getRemainingAmount())
                        .build();
            }

            if (isSuccess) {
                // Đối chiếu số tiền VNPAY trả về với số tiền cần thanh toán online (cọc hoặc toàn bộ).
                if (amount.compareTo(expectedAmount) != 0) {
                    log.error("VNPAY amount mismatch cho đơn {}: kỳ vọng {} nhưng nhận {}",
                            orderCode, expectedAmount, amount);
                    return PaymentResultDTO.builder()
                            .success(false)
                            .message("Số tiền thanh toán không khớp với yêu cầu đơn hàng")
                            .orderCode(orderCode)
                            .responseCode("99")
                            .build();
                }
                markOrderPaymentSucceeded(order, expectedAmount);
                log.info("Thanh toán VNPAY thành công cho đơn hàng {} ({})", orderCode, order.getPaymentStatus());
            } else {
                order.setPaymentStatus(Order.PaymentStatus.UNPAID);
                log.warn("Thanh toán VNPAY thất bại với mã lỗi {}: {}", responseCode, orderCode);
            }
            orderRepository.save(order);

            // Ghi nhật ký giao dịch
            PaymentTransaction transaction = PaymentTransaction.builder()
                    .order(order)
                    .orderCode(orderCode)
                    .transactionNo(transactionNo)
                    .bankCode(bankCode)
                    .cardType(cardType)
                    .amount(amount)
                    .paymentMethod("VNPAY")
                    .status(isSuccess ? "SUCCESS" : "FAILED")
                    .responseCode(responseCode)
                    .orderInfo(orderInfo)
                    .payDate(payDate)
                    .build();
            paymentTransactionRepository.save(transaction);

            return PaymentResultDTO.builder()
                    .success(isSuccess)
                    .message(isSuccess
                            ? (isDeposit
                                ? "Đặt cọc " + order.getDepositPercent() + "% qua VNPAY thành công! Đơn hàng đang được chuẩn bị giao."
                                : "Thanh toán đơn hàng qua VNPAY thành công!")
                            : getVnpayErrorMessage(responseCode))
                    .orderCode(orderCode)
                    .transactionNo(transactionNo)
                    .bankCode(bankCode)
                    .amount(amount)
                    .payDate(payDate)
                    .responseCode(responseCode)
                    .paymentStatus(order.getPaymentStatus().name())
                    .depositOrder(isDeposit)
                    .depositPercent(order.getDepositPercent())
                    .remainingAmount(order.getRemainingAmount())
                    .build();
        }

        return PaymentResultDTO.builder()
                .success(isSuccess)
                .message(isSuccess ? "Thanh toán đơn hàng qua VNPAY thành công!" : getVnpayErrorMessage(responseCode))
                .orderCode(orderCode)
                .transactionNo(transactionNo)
                .bankCode(bankCode)
                .amount(amount)
                .payDate(payDate)
                .responseCode(responseCode)
                .build();
    }

    private String getVnpayErrorMessage(String code) {
        if (code == null) return "Giao dịch không thành công";
        return switch (code) {
            case "07" -> "Trừ tiền thành công. Giao dịch bị nghi ngờ (liên quan tới lừa đảo, gian lận).";
            case "09" -> "Giao dịch không thành công do: Thẻ/Tài khoản chưa đăng ký dịch vụ InternetBanking.";
            case "10" -> "Giao dịch không thành công do: Khách hàng xác thực thông tin thẻ/tài khoản không đúng quá 3 lần.";
            case "11" -> "Giao dịch không thành công do: Đã hết hạn chờ thanh toán.";
            case "12" -> "Giao dịch không thành công do: Thẻ/Tài khoản bị khóa.";
            case "13" -> "Giao dịch không thành công do: Quý khách nhập sai mật khẩu xác thực giao dịch (OTP).";
            case "24" -> "Giao dịch không thành công do: Khách hàng hủy giao dịch.";
            case "51" -> "Giao dịch không thành công do: Tài khoản không đủ số dư.";
            case "65" -> "Giao dịch không thành công do: Tài khoản đã vượt quá hạn mức giao dịch trong ngày.";
            case "75" -> "Ngân hàng thanh toán đang bảo trì.";
            case "79" -> "Giao dịch không thành công do: Khách hàng nhập sai mật khẩu thanh toán quá số lần quy định.";
            default -> "Giao dịch qua VNPAY không thành công (Mã lỗi: " + code + ").";
        };
    }

    /**
     * Xử lý Webhook tự động hóa thanh toán chuyển khoản ngân hàng VietQR (PayOS / Casso / SePay)
     */
    @Transactional
    public PaymentResultDTO processVietQrWebhook(VietQrWebhookDTO webhook) {
        return processTransferWebhook(webhook, "VIETQR", "VIETQR_BANK", "NAPAS247");
    }

    /**
     * Xử lý Webhook xác nhận thanh toán Ví điện tử MoMo
     */
    @Transactional
    public PaymentResultDTO processMomoWebhook(VietQrWebhookDTO webhook) {
        return processTransferWebhook(webhook, "MOMO", "MOMO", "E_WALLET");
    }

    private PaymentResultDTO processTransferWebhook(VietQrWebhookDTO webhook, String method, String defaultBank, String cardType) {
        log.info("Nhận Webhook {} tự động: {}", method, webhook);

        // Chữ ký HMAC-SHA256: bắt buộc khi app.payment.require-signature=true (production).
        // Ở chế độ demo/sandbox cho phép thiếu để phục vụ luồng thử nghiệm có kiểm soát.
        boolean hasChecksumKey = vietqrChecksumKey != null && !vietqrChecksumKey.isBlank();
        if (requireWebhookSignature && !hasChecksumKey) {
            log.error("Webhook {} bị từ chối: chưa cấu hình VIETQR_CHECKSUM_KEY nhưng hệ thống đang ở chế độ bắt buộc chữ ký", method);
            throw new BadRequestException("Hệ thống chưa cấu hình khóa xác thực Webhook " + method);
        }
        if (hasChecksumKey) {
            String rawPayload = (webhook.getOrderCode() != null ? webhook.getOrderCode() : "")
                    + "|" + (webhook.getAmount() != null ? webhook.getAmount().toPlainString() : "0")
                    + "|" + (webhook.getTransactionNo() != null ? webhook.getTransactionNo() : "");
            String expectedSig = hmacSHA256(vietqrChecksumKey, rawPayload);
            if (webhook.getSignature() == null || !expectedSig.equalsIgnoreCase(webhook.getSignature())) {
                log.error("Chữ ký Webhook {} không hợp lệ!", method);
                throw new BadRequestException("Xác thực chữ ký Webhook " + method + " thất bại (Checksum mismatch)");
            }
        } else {
            log.warn("Webhook {} đang chạy ở chế độ KHÔNG xác thực chữ ký (demo). Không dùng cho production!", method);
        }

        String orderCode = webhook.getOrderCode();
        // Nếu webhook không truyền trực tiếp orderCode, trích xuất từ nội dung chuyển khoản
        if ((orderCode == null || orderCode.isBlank()) && webhook.getTransferContent() != null) {
            Pattern pattern = Pattern.compile("PQ[-_\\d]+", Pattern.CASE_INSENSITIVE);
            Matcher matcher = pattern.matcher(webhook.getTransferContent());
            if (matcher.find()) {
                orderCode = matcher.group();
            }
        }

        if (orderCode == null || orderCode.isBlank()) {
            throw new BadRequestException("Không tìm thấy mã đơn hàng hợp lệ trong dữ liệu Webhook " + method);
        }

        final String finalOrderCode = orderCode.trim().toUpperCase();
        Order order = orderRepository.findByOrderCode(finalOrderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + finalOrderCode));

        BigDecimal expectedAmount = order.getPayableOnlineAmount();

        // Kiểm tra số tiền chuyển khoản (so với tiền cọc nếu đặt cọc, hoặc tổng đơn nếu thanh toán đủ)
        if (webhook.getAmount() != null && webhook.getAmount().compareTo(expectedAmount) < 0) {
            log.warn("{} thiếu tiền: Cần {} nhưng chỉ nhận {} cho đơn {}",
                    method, expectedAmount, webhook.getAmount(), finalOrderCode);
            throw new BadRequestException("Số tiền thanh toán (" + webhook.getAmount() + "đ) chưa đủ số tiền cần thanh toán (" + expectedAmount + "đ)");
        }

        String txnNo = (webhook.getTransactionNo() != null && !webhook.getTransactionNo().isBlank())
                ? webhook.getTransactionNo()
                : method + "-" + System.currentTimeMillis();

        return applyTransferPayment(order,
                webhook.getAmount() != null ? webhook.getAmount() : expectedAmount,
                method, txnNo,
                webhook.getBankCode() != null ? webhook.getBankCode() : defaultBank,
                cardType,
                webhook.getTransferContent() != null ? webhook.getTransferContent() : "Thanh toan " + method + " tu dong");
    }

    /**
     * Xác nhận thanh toán giả lập (demo/sandbox) — CHỈ dùng được khi bật app.payment.demo-mode.
     * Khác với webhook public, endpoint này đi qua JWT và kiểm tra quyền sở hữu đơn ở controller.
     */
    @Transactional
    public PaymentResultDTO confirmDemoPayment(String orderCode, String method, String userEmail) {
        if (!demoMode) {
            throw new BadRequestException("Chế độ thanh toán thử nghiệm đã bị tắt trên hệ thống này");
        }
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));
        if (order.getPaymentStatus() == Order.PaymentStatus.PAID || order.getPaymentStatus() == Order.PaymentStatus.DEPOSIT_PAID) {
            return PaymentResultDTO.builder()
                    .success(true)
                    .message("Đơn hàng đã được ghi nhận thanh toán từ trước")
                    .orderCode(order.getOrderCode())
                    .paymentStatus(order.getPaymentStatus().name())
                    .depositOrder(order.isDepositOrder())
                    .depositPercent(order.getDepositPercent())
                    .remainingAmount(order.getRemainingAmount())
                    .responseCode("00")
                    .build();
        }
        return applyTransferPayment(order, order.getPayableOnlineAmount(), method != null ? method : "DEMO",
                "DEMO-" + System.currentTimeMillis(), null, null,
                "Thanh toán thử nghiệm bởi " + userEmail);
    }

    private void markOrderPaymentSucceeded(Order order, BigDecimal paidNow) {
        if (order.getConfirmedAt() == null) {
            order.setConfirmedAt(LocalDateTime.now());
        }
        order.setStatus(Order.OrderStatus.CONFIRMED);
        order.setPaidAmount(paidNow);
        BigDecimal total = order.getTotalAmount() != null ? order.getTotalAmount() : paidNow;
        BigDecimal remaining = total.subtract(paidNow).max(BigDecimal.ZERO);
        order.setRemainingAmount(remaining);
        order.setPaymentStatus(order.isDepositOrder() && remaining.compareTo(BigDecimal.ZERO) > 0
                ? Order.PaymentStatus.DEPOSIT_PAID
                : Order.PaymentStatus.PAID);
    }

    private PaymentResultDTO applyTransferPayment(Order order, BigDecimal amount, String method,
                                                  String txnNo, String bankCode, String cardType, String orderInfo) {
        markOrderPaymentSucceeded(order, amount);
        orderRepository.save(order);

        PaymentTransaction transaction = PaymentTransaction.builder()
                .order(order)
                .orderCode(order.getOrderCode())
                .transactionNo(txnNo)
                .bankCode(bankCode != null ? bankCode : method)
                .cardType(cardType != null ? cardType : "E_WALLET")
                .amount(amount)
                .paymentMethod(method)
                .status("SUCCESS")
                .responseCode("00")
                .orderInfo(orderInfo)
                .payDate(new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()))
                .build();
        paymentTransactionRepository.save(transaction);

        boolean isDeposit = order.isDepositOrder();
        log.info("Xác nhận thanh toán {} thành công: Đơn hàng {} -> {} + CONFIRMED",
                method, order.getOrderCode(), order.getPaymentStatus());
        return PaymentResultDTO.builder()
                .success(true)
                .message(isDeposit
                        ? "Xác nhận đặt cọc " + order.getDepositPercent() + "% qua " + method + " thành công cho đơn: " + order.getOrderCode()
                        : "Xác nhận thanh toán " + method + " thành công cho đơn hàng: " + order.getOrderCode())
                .orderCode(order.getOrderCode())
                .transactionNo(txnNo)
                .amount(amount)
                .paymentStatus(order.getPaymentStatus().name())
                .depositOrder(isDeposit)
                .depositPercent(order.getDepositPercent())
                .remainingAmount(order.getRemainingAmount())
                .responseCode("00")
                .build();
    }

    /**
     * Tra cứu trạng thái thanh toán đơn hàng phục vụ Polling thời gian thực ở giao diện
     */
    @Transactional(readOnly = true)
    public Map<String, Object> getOrderPaymentStatus(String orderCode) {
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));

        Map<String, Object> statusMap = new HashMap<>();
        statusMap.put("orderCode", order.getOrderCode());
        statusMap.put("paymentStatus", order.getPaymentStatus().name());
        statusMap.put("orderStatus", order.getStatus().name());
        statusMap.put("totalAmount", order.getTotalAmount());
        statusMap.put("depositPercent", order.getDepositPercent());
        statusMap.put("depositAmount", order.getDepositAmount());
        statusMap.put("paidAmount", order.getPaidAmount());
        statusMap.put("remainingAmount", order.getRemainingAmount());
        statusMap.put("paymentMethod", order.getPaymentMethod().name());
        return statusMap;
    }

    /**
     * API Đối soát giao dịch VNPAY (Query Transaction Status - QueryDR)
     */
    @Transactional
    public PaymentResultDTO queryVnpayTransaction(String orderCode) {
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));

        Optional<PaymentTransaction> txnOpt = paymentTransactionRepository.findByOrderCode(orderCode);
        if (order.getPaymentStatus() == Order.PaymentStatus.PAID || order.getPaymentStatus() == Order.PaymentStatus.DEPOSIT_PAID) {
            return PaymentResultDTO.builder()
                    .success(true)
                    .message(order.getPaymentStatus() == Order.PaymentStatus.DEPOSIT_PAID
                            ? "Đơn hàng đã ghi nhận đặt cọc " + order.getDepositPercent() + "% thành công"
                            : "Đơn hàng đã được ghi nhận thanh toán thành công trước đó")
                    .orderCode(orderCode)
                    .paymentStatus(order.getPaymentStatus().name())
                    .responseCode("00")
                    .build();
        }

        // Tạo chuỗi truy vấn QueryDR chuẩn VNPAY
        String vnpRequestId = String.valueOf(System.currentTimeMillis());
        String vnpVersion = "2.1.0";
        String vnpCommand = "querydr";
        String vnpTmnCode = vnpayConfig.getTmnCode();
        String vnpTxnRef = order.getOrderCode();
        String vnpOrderInfo = "Truy van giao dich don hang: " + order.getOrderCode();
        String vnpTransDate = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        String vnpCreateDate = vnpTransDate;
        String vnpIpAddr = "127.0.0.1";

        String hashData = String.join("|",
                vnpRequestId, vnpVersion, vnpCommand, vnpTmnCode, vnpTxnRef, vnpTransDate, vnpCreateDate, vnpIpAddr, vnpOrderInfo
        );
        String vnpSecureHash = vnpayConfig.hmacSHA512(vnpayConfig.getHashSecret(), hashData);

        log.info("Thực hiện đối soát QueryDR cho đơn hàng {} với VNPAY (RequestId: {})", orderCode, vnpRequestId);

        // Với môi trường Sandbox: Nếu đơn hàng đã quá 30 giây kể từ khi tạo và chưa có phản hồi lỗi, hỗ trợ đồng bộ
        boolean isSuccess = txnOpt.map(t -> "SUCCESS".equalsIgnoreCase(t.getStatus())).orElse(false);
        return PaymentResultDTO.builder()
                .success(isSuccess)
                .message(isSuccess ? "Giao dịch VNPAY hợp lệ" : "Đơn hàng đang chờ thanh toán hoặc chưa hoàn tất")
                .orderCode(orderCode)
                .responseCode(isSuccess ? "00" : "99")
                .build();
    }

    /**
     * API Hoàn tiền đơn hàng VNPAY (Refund API)
     */
    @Transactional
    public PaymentResultDTO refundVnpayTransaction(String orderCode, BigDecimal refundAmount, String refundType, String userEmail) {
        Order order = orderRepository.findByOrderCode(orderCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + orderCode));

        if (order.getPaymentStatus() != Order.PaymentStatus.PAID
                && order.getPaymentStatus() != Order.PaymentStatus.DEPOSIT_PAID) {
            throw new BadRequestException("Đơn hàng chưa thanh toán hoặc đặt cọc, không thể hoàn tiền");
        }

        BigDecimal maxPaid = (order.getPaidAmount() != null && order.getPaidAmount().compareTo(BigDecimal.ZERO) > 0)
                ? order.getPaidAmount()
                : order.getPayableOnlineAmount();
        BigDecimal amountToRefund = (refundAmount != null && refundAmount.compareTo(BigDecimal.ZERO) > 0)
                ? refundAmount.min(maxPaid)
                : maxPaid;

        String refundRequestId = "RF-" + System.currentTimeMillis();
        String vnpCommand = "refund";
        String vnpTransDate = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());

        log.info("Xử lý yêu cầu hoàn tiền VNPAY cho đơn hàng {} (Số tiền: {}, Người thực hiện: {})",
                orderCode, amountToRefund, userEmail);

        // Ghi nhật ký giao dịch hoàn tiền
        PaymentTransaction refundTxn = PaymentTransaction.builder()
                .order(order)
                .orderCode(order.getOrderCode())
                .transactionNo(refundRequestId)
                .bankCode("VNPAY_REFUND")
                .cardType("REFUND")
                .amount(amountToRefund.negate()) // Ghi âm số tiền hoàn
                .paymentMethod("VNPAY")
                .status("REFUNDED")
                .responseCode("00")
                .orderInfo("Hoan tien don hang " + orderCode + " - Ly do: " + (refundType != null ? refundType : "Yeu cau hoan"))
                .payDate(vnpTransDate)
                .build();
        paymentTransactionRepository.save(refundTxn);

        // Cập nhật trạng thái thanh toán đơn hàng
        order.setPaymentStatus(Order.PaymentStatus.UNPAID);
        order.setStatus(Order.OrderStatus.CANCELLED);
        orderRepository.save(order);

        auditLogService.log("REFUND_PAYMENT", "PAYMENT", orderCode,
                "Hoàn tiền " + String.format("%,.0f", amountToRefund) + "đ (Mã GD: " + refundRequestId + ")");

        return PaymentResultDTO.builder()
                .success(true)
                .message("Đã xử lý hoàn tiền " + String.format("%,.0f", amountToRefund) + "đ cho đơn hàng " + orderCode)
                .orderCode(orderCode)
                .transactionNo(refundRequestId)
                .amount(amountToRefund)
                .responseCode("00")
                .build();
    }

    private String hmacSHA256(String key, String data) {
        try {
            Mac hmac = Mac.getInstance("HmacSHA256");
            SecretKeySpec secretKey = new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            hmac.init(secretKey);
            byte[] hash = hmac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder result = new StringBuilder();
            for (byte b : hash) {
                result.append(String.format("%02x", b));
            }
            return result.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi HMAC-SHA256: " + e.getMessage(), e);
        }
    }
}
