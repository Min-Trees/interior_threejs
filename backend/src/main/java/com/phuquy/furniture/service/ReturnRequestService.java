package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.CreateReturnRequest;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.dto.response.ReturnRequestDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.PaymentTransaction;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.entity.ReturnRequest;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.PaymentTransactionRepository;
import com.phuquy.furniture.repository.ProductRepository;
import com.phuquy.furniture.repository.ProductVariantRepository;
import com.phuquy.furniture.repository.ReturnRequestRepository;
import com.phuquy.furniture.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ReturnRequestService {

    private final ReturnRequestRepository returnRequestRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final AuditLogService auditLogService;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final PaymentTransactionRepository paymentTransactionRepository;
    private final PaymentRefundGateway refundGateway;
    private final EmailService emailService;

    @Transactional
    public ReturnRequestDTO createReturnRequest(String email, CreateReturnRequest request) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        Order order = orderRepository.findByOrderCode(request.getOrderCode().trim().toUpperCase())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng: " + request.getOrderCode()));

        if (order.getUser() == null || !order.getUser().getId().equals(user.getId())) {
            throw new BadRequestException("Bạn không có quyền gửi yêu cầu cho đơn hàng này");
        }

        if (order.getStatus() != Order.OrderStatus.COMPLETED) {
            throw new BadRequestException("Chỉ có thể yêu cầu đổi trả / bảo hành cho đơn hàng đã hoàn thành");
        }

        // Hạn 30 ngày tính từ lúc KHÁCH NHẬN HÀNG (completedAt), không phải lúc đặt hàng.
        // Bảo hành chính hãng áp dụng 3 năm tính từ completedAt.
        LocalDateTime deliveryTime = order.getCompletedAt() != null ? order.getCompletedAt() : order.getCreatedAt();
        if (request.getRequestType() != ReturnRequest.RequestType.WARRANTY && deliveryTime != null) {
            if (deliveryTime.plusDays(30).isBefore(LocalDateTime.now())) {
                throw new BadRequestException("Đã quá thời hạn đổi trả 30 ngày kể từ ngày nhận hàng. Vui lòng chọn hình thức Bảo hành chính hãng 3 năm.");
            }
        }

        boolean alreadyOpen = returnRequestRepository.existsByOrderIdAndStatusIn(
                order.getId(),
                List.of(ReturnRequest.ReturnStatus.PENDING, ReturnRequest.ReturnStatus.APPROVED,
                        ReturnRequest.ReturnStatus.REFUNDING)
        );
        if (alreadyOpen) {
            throw new BadRequestException("Đơn hàng này đang có một yêu cầu đổi trả/bảo hành đang được xử lý");
        }

        ReturnRequest entity = ReturnRequest.builder()
                .order(order)
                .user(user)
                .requestType(request.getRequestType())
                .reason(request.getReason().trim())
                .evidenceImageUrl(request.getEvidenceImageUrl())
                .status(ReturnRequest.ReturnStatus.PENDING)
                .build();

        ReturnRequest saved = returnRequestRepository.save(entity);
        auditLogService.log("CREATE_RMA", "ORDER", order.getOrderCode(),
                "Khách gửi yêu cầu " + request.getRequestType().name() + " cho đơn " + order.getOrderCode());
        return ReturnRequestDTO.fromEntity(saved);
    }

    @Transactional(readOnly = true)
    public List<ReturnRequestDTO> getMyReturnRequests(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        return returnRequestRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(ReturnRequestDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public PageResponse<ReturnRequestDTO> getAllReturnRequests(int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<ReturnRequest> p = returnRequestRepository.findAllByOrderByCreatedAtDesc(pageable);
        return PageResponse.from(p.map(ReturnRequestDTO::fromEntity));
    }

    /**
     * Cập nhật trạng thái RMA với đầy đủ tác vụ khi duyệt/từ chối/hoàn tất:
     *  - APPROVED: ghi nhận ngày duyệt.
     *  - COMPLETED: hoàn kho, hoàn tiền (nếu đơn đã thanh toán), ghi log giao dịch, gửi email, đánh dấu đơn RETURNED.
     *  - REJECTED: ghi lý do từ chối, gửi email thông báo.
     */
    @Transactional
    public ReturnRequestDTO updateReturnStatus(Long id, ReturnRequest.ReturnStatus status, String adminNote) {
        ReturnRequest entity = returnRequestRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy yêu cầu RMA ID: " + id));

        ReturnRequest.ReturnStatus oldStatus = entity.getStatus();
        if (oldStatus == status) {
            throw new BadRequestException("Yêu cầu đã ở trạng thái " + status.name());
        }
        if (oldStatus == ReturnRequest.ReturnStatus.COMPLETED || oldStatus == ReturnRequest.ReturnStatus.REJECTED) {
            throw new BadRequestException("Yêu cầu đã hoàn tất, không thể cập nhật trạng thái thêm");
        }

        if (adminNote != null && !adminNote.isBlank()) {
            entity.setAdminNote(adminNote.trim());
        }

        String email = entity.getUser().getEmail();
        Order order = entity.getOrder();

        switch (status) {
            case APPROVED -> {
                entity.setApprovedAt(LocalDateTime.now());
                sendRmaEmail(email, order, "Đã duyệt yêu cầu " + entity.getRequestType().name(),
                        "Yêu cầu đổi trả/bảo hành của bạn đã được đội ngũ Phú Quý duyệt. Chúng tôi sẽ liên hệ để hoàn tất.");
            }
            case REFUNDING -> entity.setApprovedAt(entity.getApprovedAt() != null ? entity.getApprovedAt() : LocalDateTime.now());
            case REJECTED -> {
                entity.setCompletedAt(LocalDateTime.now());
                sendRmaEmail(email, order, "Yêu cầu đổi trả/bảo hành bị từ chối",
                        "Rất tiếc yêu cầu của bạn chưa được chấp nhận." +
                                (entity.getAdminNote() != null ? " Lý do: " + entity.getAdminNote() : ""));
            }
            case COMPLETED -> completeReturn(entity, order);
            default -> throw new BadRequestException("Trạng thái RMA không hợp lệ: " + status);
        }

        entity.setStatus(status);
        ReturnRequest saved = returnRequestRepository.save(entity);
        auditLogService.log("UPDATE_RMA", "ORDER", order.getOrderCode(),
                "Cập nhật yêu cầu RMA #" + id + " từ " + oldStatus.name() + " sang " + status.name()
                        + (saved.getRefundedAmount() != null
                        ? " - Hoàn tiền: " + saved.getRefundedAmount() + "đ (Mã: " + saved.getRefundTransactionNo() + ")"
                        : ""));
        return ReturnRequestDTO.fromEntity(saved);
    }

    /** Hoàn kho + hoàn tiền + gửi email khi hoàn tất yêu cầu. */
    private void completeReturn(ReturnRequest entity, Order order) {
        // 1. Hoàn kho cho các mặt hàng thuộc đơn (trừ bảo hành không trả hàng thì vẫn cộng lại tồn kho đổi/trả)
        if (order.getItems() != null) {
            for (var item : order.getItems()) {
                if (item.getVariantId() != null) {
                    productVariantRepository.findByIdWithLock(item.getVariantId()).ifPresent(v -> {
                        v.setStockQuantity(v.getStockQuantity() + item.getQuantity());
                        productVariantRepository.save(v);
                    });
                } else if (item.getProduct() != null) {
                    Product p = productRepository.findByIdWithLock(item.getProduct().getId())
                            .orElse(item.getProduct());
                    p.setStockQuantity(p.getStockQuantity() + item.getQuantity());
                    productRepository.save(p);
                }
            }
        }

        // 2. Hoàn tiền nếu đơn đã thu tiền thật
        BigDecimal refundAmount = BigDecimal.ZERO;
        String txnNo = null;
        if (order.getPaymentStatus() == Order.PaymentStatus.PAID) {
            refundAmount = order.getTotalAmount().subtract(order.getDiscountAmount() != null ? order.getDiscountAmount() : BigDecimal.ZERO);
            if (refundAmount.compareTo(BigDecimal.ZERO) < 0) refundAmount = order.getTotalAmount();

            PaymentRefundGateway.RefundResult result = refundGateway.refund(order, refundAmount,
                    entity.getRequestType().name() + " - RMA #" + entity.getId());
            if (!result.success()) {
                // Không hoàn tất RMA nếu cổng từ chối: để admin kiểm tra và thử lại
                throw new BadRequestException("Không thể hoàn tất yêu cầu: " + result.message());
            }
            txnNo = result.transactionNo();
            entity.setRefundedAmount(refundAmount);
            entity.setRefundTransactionNo(txnNo);
            entity.setRefundedAt(LocalDateTime.now());

            PaymentTransaction refundTxn = PaymentTransaction.builder()
                    .order(order)
                    .orderCode(order.getOrderCode())
                    .transactionNo(txnNo)
                    .bankCode("REFUND_" + result.gatewayType().toUpperCase())
                    .cardType("REFUND")
                    .amount(refundAmount.negate())
                    .paymentMethod(order.getPaymentMethod().name())
                    .status("REFUNDED")
                    .responseCode("00")
                    .orderInfo("Hoan tien RMA #" + entity.getId() + " - " + entity.getRequestType().name())
                    .payDate(new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()))
                    .build();
            paymentTransactionRepository.save(refundTxn);

            order.setPaymentStatus(Order.PaymentStatus.REFUNDED);
        }
        order.setStatus(Order.OrderStatus.RETURNED);
        orderRepository.save(order);

        entity.setCompletedAt(LocalDateTime.now());

        // 3. Email thông báo kết quả
        String moneyText = refundAmount.compareTo(BigDecimal.ZERO) > 0
                ? "Số tiền đã hoàn: " + String.format("%,.0f", refundAmount) + " VNĐ. Mã giao dịch: " + txnNo + "."
                : "Yêu cầu bảo hành/đổi mẫu đã được xử lý, không phát sinh hoàn tiền.";
        sendRmaEmail(entity.getUser().getEmail(), order,
                "Hoàn tất yêu cầu " + entity.getRequestType().name() + " đơn #" + order.getOrderCode(),
                "Yêu cầu đổi trả/bảo hành của bạn đã được xử lý hoàn tất. " + moneyText +
                        " Số tiền sẽ được chuyển về phương thức thanh toán ban đầu trong 3-7 ngày làm việc.");
    }

    private void sendRmaEmail(String toEmail, Order order, String subject, String body) {
        if (toEmail == null || toEmail.isBlank()) return;
        emailService.sendRmaStatusEmail(toEmail, order, subject, body);
    }
}
