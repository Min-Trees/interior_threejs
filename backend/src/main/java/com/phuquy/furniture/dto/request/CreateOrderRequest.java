package com.phuquy.furniture.dto.request;

import com.phuquy.furniture.entity.Order;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CreateOrderRequest {

    @NotBlank(message = "Tên người nhận không được để trống")
    private String recipientName;

    @NotBlank(message = "Số điện thoại người nhận không được để trống")
    private String recipientPhone;

    @NotBlank(message = "Địa chỉ nhận hàng không được để trống")
    private String shippingAddress;

    private String note;

    private String voucherCode;

    private String companyName;
    private String taxCode;
    private String invoiceEmail;
    private Integer installmentMonths = 0;

    /** Tỷ lệ đặt cọc online: 30, 50 hoặc 100 (%). Mặc định 100 = thanh toán đủ. */
    private Integer depositPercent = 100;

    /** Danh sách cart item ID được chọn thanh toán. Để trống/null = đặt tất cả. */
    private java.util.List<Long> cartItemIds;

    @NotNull(message = "Phương thức thanh toán không được để trống")
    private Order.PaymentMethod paymentMethod = Order.PaymentMethod.COD;
}
