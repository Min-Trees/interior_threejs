package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.ReturnRequest;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ReturnRequestDTO {
    private Long id;
    private Long orderId;
    private String orderCode;
    private BigDecimal orderTotalAmount;
    private String customerEmail;
    private String customerName;
    private String requestType;
    private String reason;
    private String evidenceImageUrl;
    private String status;
    private String adminNote;
    private BigDecimal refundedAmount;
    private String refundTransactionNo;
    private LocalDateTime approvedAt;
    private LocalDateTime refundedAt;
    private LocalDateTime completedAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public static ReturnRequestDTO fromEntity(ReturnRequest r) {
        return ReturnRequestDTO.builder()
                .id(r.getId())
                .orderId(r.getOrder().getId())
                .orderCode(r.getOrder().getOrderCode())
                .orderTotalAmount(r.getOrder().getTotalAmount())
                .customerEmail(r.getUser().getEmail())
                .customerName(r.getUser().getFullName())
                .requestType(r.getRequestType().name())
                .reason(r.getReason())
                .evidenceImageUrl(r.getEvidenceImageUrl())
                .status(r.getStatus().name())
                .adminNote(r.getAdminNote())
                .refundedAmount(r.getRefundedAmount())
                .refundTransactionNo(r.getRefundTransactionNo())
                .approvedAt(r.getApprovedAt())
                .refundedAt(r.getRefundedAt())
                .completedAt(r.getCompletedAt())
                .createdAt(r.getCreatedAt())
                .updatedAt(r.getUpdatedAt())
                .build();
    }
}
