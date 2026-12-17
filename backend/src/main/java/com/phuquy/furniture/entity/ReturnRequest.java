package com.phuquy.furniture.entity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "return_requests")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EntityListeners(AuditingEntityListener.class)
public class ReturnRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private RequestType requestType;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String reason;

    @Column(length = 500)
    private String evidenceImageUrl;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private ReturnStatus status = ReturnStatus.PENDING;

    @Column(columnDefinition = "TEXT")
    private String adminNote;

    // Số tiền đã hoàn (chỉ cập nhật khi duyệt RETURN/EXCHANGE có hoàn tiền)
    @Column(precision = 12, scale = 2)
    private BigDecimal refundedAmount;

    // Mã giao dịch hoàn tiền (từ cổng hoặc DEMO-...)
    @Column(length = 64)
    private String refundTransactionNo;

    // Mốc thời gian xử lý: duyệt / hoàn tiền / hoàn tất
    private LocalDateTime approvedAt;
    private LocalDateTime refundedAt;
    private LocalDateTime completedAt;

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;

    @LastModifiedDate
    private LocalDateTime updatedAt;

    public enum RequestType {
        EXCHANGE, // Đổi mẫu/màu/kích thước trong 30 ngày
        RETURN,   // Trả hàng hoàn tiền
        WARRANTY  // Bảo hành chính hãng 3 năm
    }

    public enum ReturnStatus {
        PENDING,     // Chờ admin duyệt
        APPROVED,    // Đã duyệt, chờ xử lý
        REFUNDING,   // Đã hoàn kho, đang hoàn tiền
        REJECTED,    // Từ chối
        COMPLETED    // Đã xử lý xong (đã hoàn tiền/đã đổi/đã bảo hành)
    }
}
