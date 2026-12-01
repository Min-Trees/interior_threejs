package com.phuquy.furniture.dto.request;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VietQrWebhookDTO {

    /**
     * Mã đơn hàng Phú Quý (Ví dụ: PQ-261201-1234)
     */
    private String orderCode;

    /**
     * Số tiền giao dịch nhận được vào tài khoản ngân hàng
     */
    private BigDecimal amount;

    /**
     * Mã giao dịch ngân hàng / Mã tham chiếu
     */
    private String transactionNo;

    /**
     * Ngân hàng thụ hưởng (MB, VCB, TCB...)
     */
    private String bankCode;

    /**
     * Số tài khoản nhận tiền
     */
    private String accountNumber;

    /**
     * Nội dung chuyển khoản thực tế từ khách hàng
     */
    private String transferContent;

    /**
     * Chữ ký số HMAC xác thực Webhook chống giả mạo
     */
    private String signature;
}
