package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.CreateReturnRequest;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.dto.response.ReturnRequestDTO;
import com.phuquy.furniture.entity.Order;
import com.phuquy.furniture.entity.ReturnRequest;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.OrderRepository;
import com.phuquy.furniture.repository.ReturnRequestRepository;
import com.phuquy.furniture.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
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

        // Kiểm tra hạn 30 ngày cho Đổi / Trả hàng (Bảo hành áp dụng 3 năm)
        if (request.getRequestType() != ReturnRequest.RequestType.WARRANTY && order.getCreatedAt() != null) {
            if (order.getCreatedAt().plusDays(30).isBefore(LocalDateTime.now())) {
                throw new BadRequestException("Đã quá thời hạn đổi trả 30 ngày. Vui lòng chọn hình thức Bảo hành chính hãng 3 năm.");
            }
        }

        boolean alreadyOpen = returnRequestRepository.existsByOrderIdAndStatusIn(
                order.getId(),
                List.of(ReturnRequest.ReturnStatus.PENDING, ReturnRequest.ReturnStatus.APPROVED)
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

    @Transactional
    public ReturnRequestDTO updateReturnStatus(Long id, ReturnRequest.ReturnStatus status, String adminNote) {
        ReturnRequest entity = returnRequestRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy yêu cầu RMA ID: " + id));
        entity.setStatus(status);
        if (adminNote != null) {
            entity.setAdminNote(adminNote.trim());
        }
        ReturnRequest saved = returnRequestRepository.save(entity);
        auditLogService.log("UPDATE_RMA", "ORDER", entity.getOrder().getOrderCode(),
                "Cập nhật yêu cầu RMA #" + id + " sang " + status.name());
        return ReturnRequestDTO.fromEntity(saved);
    }
}
