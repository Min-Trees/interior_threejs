package com.phuquy.furniture.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.phuquy.furniture.config.VnpayConfig;
import com.phuquy.furniture.entity.Order;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * Cổng hoàn tiền VNPay thật (sandbox/production).
 * Kích hoạt qua: app.payment.refund-gateway=vnpay
 *
 * API: https://sandbox.vnpayment.vn/merchant_webapi/api/transaction
 * TransactionType: 02 = hoàn toàn phần, 03 = hoàn một phần.
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.payment.refund-gateway", havingValue = "vnpay")
public class VnpayRefundGateway implements PaymentRefundGateway {

    private final VnpayConfig config;
    private final ObjectMapper objectMapper;

    @Value("${app.vnpay.refund-api-url:https://sandbox.vnpayment.vn/merchant_webapi/api/transaction}")
    private String refundApiUrl;

    @Value("${app.vnpay.api-user:}")
    private String apiUser;

    public VnpayRefundGateway(VnpayConfig config, ObjectMapper objectMapper) {
        this.config = config;
        this.objectMapper = objectMapper;
    }

    @Override
    public RefundResult refund(Order order, BigDecimal amount, String reason) {
        if (apiUser == null || apiUser.isBlank()) {
            log.error("[VNPay Refund] Thiếu app.vnpay.api-user → không thể gọi API hoàn tiền thật");
            return RefundResult.failed("Chưa cấu hình VNPay API User");
        }
        try {
            SimpleDateFormat fmt = new SimpleDateFormat("yyyyMMddHHmmss");
            String now = fmt.format(new Date());
            String txnRef = order.getOrderCode();
            String transDate = fmt.format(new Date());

            // VNPay amount = VND * 100
            String vnpAmount = String.valueOf(amount.multiply(BigDecimal.valueOf(100)).longValue());

            Map<String, String> params = new TreeMap<>();
            params.put("vnp_RequestId", String.valueOf(System.currentTimeMillis()));
            params.put("vnp_Version", "2.1.0");
            params.put("vnp_Command", "refund");
            params.put("vnp_TmnCode", config.getTmnCode());
            params.put("vnp_TransactionType", "02"); // full refund; dùng 03 nếu partial và có vnp_Amount
            params.put("vnp_TxnRef", txnRef);
            params.put("vnp_Amount", vnpAmount);
            params.put("vnp_OrderInfo", "Hoan tien don hang " + txnRef + (reason != null ? " - " + reason : ""));
            params.put("vnp_TransactionNo", "0"); // lấy từ IPN nếu có; sandbox chấp nhận 0
            params.put("vnp_TransactionDate", transDate);
            params.put("vnp_CreateBy", apiUser);
            params.put("vnp_CreateDate", now);
            params.put("vnp_IpAddr", "127.0.0.1");

            StringBuilder hashData = new StringBuilder();
            boolean first = true;
            for (Map.Entry<String, String> e : params.entrySet()) {
                if (!first) hashData.append('&');
                hashData.append(e.getKey()).append('=')
                        .append(URLEncoder.encode(e.getValue(), StandardCharsets.US_ASCII));
                first = false;
            }
            String secureHash = config.hmacSHA512(config.getHashSecret(), hashData.toString());

            StringBuilder json = new StringBuilder("{");
            boolean f = true;
            for (Map.Entry<String, String> e : params.entrySet()) {
                if (!f) json.append(',');
                json.append('"').append(e.getKey()).append("\":\"")
                        .append(e.getValue().replace("\\", "\\\\").replace("\"", "\\\"")).append('"');
                f = false;
            }
            json.append(",\"vnp_SecureHash\":\"").append(secureHash).append("\"}");

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(refundApiUrl))
                    .timeout(java.time.Duration.ofSeconds(20))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(json.toString(), StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> response = HttpClient.newHttpClient()
                    .send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));

            JsonNode body = objectMapper.readTree(response.body());
            String rspCode = body.path("vnp_ResponseCode").asText("");
            String message = body.path("vnp_Message").asText("");

            if ("00".equals(rspCode)) {
                String txnNo = body.path("vnp_TransactionNo").asText("VNPay-" + System.currentTimeMillis());
                log.info("[VNPay Refund] Hoàn tiền đơn {} thành công. Mã GD: {}", order.getOrderCode(), txnNo);
                return new RefundResult(true, txnNo, "VNPay đã hoàn tiền: " + message, TYPE_VNPAY);
            }
            log.error("[VNPay Refund] Đơn {} thất bại. ResponseCode={}, Message={}", order.getOrderCode(), rspCode, message);
            return RefundResult.failed("VNPay từ chối hoàn tiền (" + rspCode + "): " + message);
        } catch (Exception e) {
            log.error("[VNPay Refund] Lỗi khi gọi API hoàn tiền đơn {}: {}", order.getOrderCode(), e.getMessage(), e);
            return RefundResult.failed("Lỗi kết nối VNPay: " + e.getMessage());
        }
    }
}
