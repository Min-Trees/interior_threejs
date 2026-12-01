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
    private LocalDateTime createdAt;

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
                .createdAt(r.getCreatedAt())
                .build();
    }
}
