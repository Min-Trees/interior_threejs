package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.entity.AuditLog;
import com.phuquy.furniture.repository.AuditLogRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuditLogService {

    private final AuditLogRepository auditLogRepository;

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void log(String action, String entityType, String entityId, String details) {
        try {
            String actor = resolveCurrentActor();
            AuditLog entry = AuditLog.builder()
                    .actorEmail(actor)
                    .action(action)
                    .entityType(entityType)
                    .entityId(entityId)
                    .details(details)
                    .build();
            auditLogRepository.save(entry);
        } catch (Exception e) {
            log.warn("Không thể ghi AuditLog ({} {}): {}", action, entityType, e.getMessage());
        }
    }

    @Transactional(readOnly = true)
    public PageResponse<AuditLog> getLogs(int page, int size, String entityType) {
        Pageable pageable = PageRequest.of(page, size);
        Page<AuditLog> logsPage = (entityType != null && !entityType.isBlank())
                ? auditLogRepository.findByEntityTypeIgnoreCaseOrderByCreatedAtDesc(entityType.trim(), pageable)
                : auditLogRepository.findAllByOrderByCreatedAtDesc(pageable);
        return PageResponse.from(logsPage);
    }

    private String resolveCurrentActor() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated() && !"anonymousUser".equals(auth.getName())) {
            return auth.getName();
        }
        return "system";
    }
}
