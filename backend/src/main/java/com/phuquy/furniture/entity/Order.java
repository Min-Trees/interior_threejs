package com.phuquy.furniture.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EntityListeners(AuditingEntityListener.class)
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 64)
    private String orderCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal totalAmount;

    @Column(precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal discountAmount = BigDecimal.ZERO;

    @Column(length = 32)
    private String voucherCode;

    @Column(precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal shippingFee = BigDecimal.ZERO;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    @Builder.Default
    private OrderStatus status = OrderStatus.PENDING;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    @Builder.Default
    private PaymentMethod paymentMethod = PaymentMethod.COD;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    @Builder.Default
    private PaymentStatus paymentStatus = PaymentStatus.UNPAID;

    @Column(nullable = false, length = 100)
    private String recipientName;

    @Column(nullable = false, length = 20)
    private String recipientPhone;

    @Column(nullable = false, length = 255)
    private String shippingAddress;

    @Column(columnDefinition = "TEXT")
    private String note;

    // Thông tin Hóa đơn điện tử GTGT (e-Invoice)
    @Column(length = 200)
    private String companyName;

    @Column(length = 32)
    private String taxCode;

    @Column(length = 120)
    private String invoiceEmail;

    // Đặt cọc trước giao hàng (100 = thanh toán đủ, 30/50 = đặt cọc %, 0 = COD/trả góp)
    @Builder.Default
    private Integer depositPercent = 100;

    @Column(precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal depositAmount = BigDecimal.ZERO;

    @Column(precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal paidAmount = BigDecimal.ZERO;

    @Column(precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal remainingAmount = BigDecimal.ZERO;

    // Trả góp 0% (0 = thanh toán thẳng, 3/6/12 = số kỳ trả góp)
    @Builder.Default
    private Integer installmentMonths = 0;

    // Thông tin Vận đơn & Lộ trình giao hàng (Tracking)
    @Column(length = 80)
    private String shippingCarrier;

    @Column(length = 64)
    private String trackingCode;

    private LocalDateTime confirmedAt;
    private LocalDateTime shippedAt;
    private LocalDateTime completedAt;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<OrderItem> items = new ArrayList<>();

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;

    @LastModifiedDate
    private LocalDateTime updatedAt;

    public enum OrderStatus {
        PENDING,     // Chờ xác nhận
        CONFIRMED,   // Đã xác nhận
        SHIPPING,    // Đang giao hàng
        COMPLETED,   // Đã hoàn thành
        RETURNED,    // Đã trả hàng / hoàn tất bảo hành
        CANCELLED    // Đã hủy
    }

    public enum PaymentMethod {
        COD,         // Thanh toán khi nhận hàng
        BANKING,     // Chuyển khoản ngân hàng / VietQR
        MOMO,        // Ví điện tử MoMo
        VNPAY,       // Cổng thanh toán VNPAY
        INSTALLMENT  // Trả góp 0% lãi suất (BNPL / Thẻ tín dụng)
    }

    public enum PaymentStatus {
        UNPAID,
        DEPOSIT_PAID,
        PAID,
        PARTIALLY_REFUNDED,
        REFUNDED
    }

    public boolean isDepositOrder() {
        return depositPercent != null && depositPercent > 0 && depositPercent < 100;
    }

    public BigDecimal getPayableOnlineAmount() {
        if (isDepositOrder() && depositAmount != null && depositAmount.compareTo(BigDecimal.ZERO) > 0) {
            return depositAmount;
        }
        return totalAmount != null ? totalAmount : BigDecimal.ZERO;
    }
}
