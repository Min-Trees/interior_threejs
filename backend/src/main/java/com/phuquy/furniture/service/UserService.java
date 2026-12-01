package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.UpdateProfileRequest;
import com.phuquy.furniture.dto.response.PageResponse;
import com.phuquy.furniture.dto.response.UserResponse;
import com.phuquy.furniture.entity.Role;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.RoleRepository;
import com.phuquy.furniture.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final AuditLogService auditLogService;

    @Transactional
    public UserResponse updateProfile(String email, UpdateProfileRequest request) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        user.setFullName(request.getFullName());
        if (request.getPhone() != null) user.setPhone(request.getPhone());
        if (request.getAddress() != null) user.setAddress(request.getAddress());
        if (request.getAvatarUrl() != null) user.setAvatarUrl(request.getAvatarUrl());

        return UserResponse.fromEntity(userRepository.save(user));
    }

    @Transactional(readOnly = true)
    public PageResponse<UserResponse> getAllUsers(int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        Page<User> userPage = userRepository.findAllByOrderByCreatedAtDesc(pageable);
        return PageResponse.from(userPage.map(UserResponse::fromEntity));
    }

    @Transactional
    public UserResponse toggleUserStatus(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        if (user.getRole().getName().equals("ROLE_ADMIN")) {
            throw new BadRequestException("Không thể khóa tài khoản quản trị viên tối cao");
        }

        user.setStatus(user.getStatus() == User.UserStatus.ACTIVE ? User.UserStatus.BLOCKED : User.UserStatus.ACTIVE);
        User saved = userRepository.save(user);
        auditLogService.log("TOGGLE_USER_STATUS", "USER", String.valueOf(saved.getId()),
                "Đổi trạng thái tài khoản " + saved.getEmail() + " sang " + saved.getStatus().name());
        return UserResponse.fromEntity(saved);
    }

    @Transactional
    public UserResponse updateUserRole(Long userId, String roleName) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        String normalized = roleName != null ? roleName.trim().toUpperCase() : "";
        if (!normalized.startsWith("ROLE_")) {
            normalized = "ROLE_" + normalized;
        }
        final String targetRoleName = normalized;

        if (!java.util.Set.of(Role.ROLE_CUSTOMER, Role.ROLE_STAFF, Role.ROLE_WAREHOUSE, Role.ROLE_ACCOUNTANT, Role.ROLE_ADMIN)
                .contains(targetRoleName)) {
            throw new BadRequestException("Vai trò không hợp lệ: " + targetRoleName);
        }

        Role role = roleRepository.findByName(targetRoleName)
                .orElseGet(() -> roleRepository.save(Role.builder().name(targetRoleName).build()));

        user.setRole(role);
        User saved = userRepository.save(user);
        auditLogService.log("UPDATE_USER_ROLE", "USER", String.valueOf(saved.getId()),
                "Cấp quyền " + targetRoleName + " cho tài khoản " + saved.getEmail());
        return UserResponse.fromEntity(saved);
    }
}
