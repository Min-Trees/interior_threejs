package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.ChangePasswordRequest;
import com.phuquy.furniture.dto.request.ForgotPasswordRequest;
import com.phuquy.furniture.dto.request.LoginRequest;
import com.phuquy.furniture.dto.request.RegisterRequest;
import com.phuquy.furniture.dto.request.ResetPasswordRequest;
import com.phuquy.furniture.dto.response.AuthResponse;
import com.phuquy.furniture.dto.response.UserResponse;
import com.phuquy.furniture.entity.Cart;
import com.phuquy.furniture.entity.PasswordResetToken;
import com.phuquy.furniture.entity.Role;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.CartRepository;
import com.phuquy.furniture.repository.PasswordResetTokenRepository;
import com.phuquy.furniture.repository.RoleRepository;
import com.phuquy.furniture.repository.UserRepository;
import com.phuquy.furniture.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final CartRepository cartRepository;
    private final PasswordResetTokenRepository resetTokenRepository;
    private final EmailService emailService;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider tokenProvider;

    private static final int MAX_FAILED_ATTEMPTS = 5;
    private static final long LOCK_DURATION_SECONDS = 300; // 5 phút
    private final Map<String, FailedAttempt> failedAttempts = new ConcurrentHashMap<>();

    private static class FailedAttempt {
        int count;
        long lockUntilEpoch;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Email '" + request.getEmail() + "' đã được sử dụng.");
        }

        Role customerRole = roleRepository.findByName(Role.ROLE_CUSTOMER)
                .orElseGet(() -> roleRepository.save(Role.builder().name(Role.ROLE_CUSTOMER).build()));

        User user = User.builder()
                .email(request.getEmail().trim().toLowerCase())
                .password(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .phone(request.getPhone())
                .address(request.getAddress())
                .role(customerRole)
                .status(User.UserStatus.ACTIVE)
                .build();

        user = userRepository.save(user);

        // Tạo giỏ hàng tự động cho user
        Cart cart = Cart.builder()
                .user(user)
                .build();
        cartRepository.save(cart);

        String token = tokenProvider.generateToken(user.getEmail(), customerRole.getName());
        String refreshToken = tokenProvider.generateRefreshToken(user.getEmail());
        log.info("User registered successfully: {}", user.getEmail());

        return AuthResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .user(UserResponse.fromEntity(user))
                .build();
    }

    public AuthResponse login(LoginRequest request) {
        String normalizedEmail = request.getEmail().trim().toLowerCase();
        long now = Instant.now().getEpochSecond();

        FailedAttempt attempt = failedAttempts.get(normalizedEmail);
        if (attempt != null && attempt.lockUntilEpoch > now) {
            long remainingSeconds = attempt.lockUntilEpoch - now;
            throw new BadRequestException("Tài khoản tạm thời bị khóa do nhập sai mật khẩu nhiều lần. Vui lòng thử lại sau "
                    + ((remainingSeconds / 60) + 1) + " phút.");
        }

        Authentication authentication;
        try {
            authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(normalizedEmail, request.getPassword())
            );
            failedAttempts.remove(normalizedEmail);
        } catch (BadCredentialsException ex) {
            failedAttempts.compute(normalizedEmail, (k, v) -> {
                FailedAttempt current = (v == null || v.lockUntilEpoch <= now && v.count >= MAX_FAILED_ATTEMPTS)
                        ? new FailedAttempt()
                        : v;
                current.count++;
                if (current.count >= MAX_FAILED_ATTEMPTS) {
                    current.lockUntilEpoch = now + LOCK_DURATION_SECONDS;
                }
                return current;
            });
            throw new BadRequestException("Email hoặc mật khẩu không chính xác.");
        }

        SecurityContextHolder.getContext().setAuthentication(authentication);

        User user = userRepository.findByEmail(normalizedEmail)
                .orElseThrow(() -> new ResourceNotFoundException("Tài khoản không tồn tại"));

        if (user.getStatus() == User.UserStatus.BLOCKED) {
            throw new BadRequestException("Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.");
        }

        String token = tokenProvider.generateToken(user.getEmail(), user.getRole().getName());
        String refreshToken = tokenProvider.generateRefreshToken(user.getEmail());
        log.info("User logged in successfully: {}", user.getEmail());

        return AuthResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .user(UserResponse.fromEntity(user))
                .build();
    }

    @Transactional
    public String forgotPassword(ForgotPasswordRequest request) {
        String email = request.getEmail().trim().toLowerCase();
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản với email: " + email));

        if (user.getStatus() == User.UserStatus.BLOCKED) {
            throw new BadRequestException("Tài khoản này hiện đang bị khóa.");
        }

        String otpCode = String.valueOf(ThreadLocalRandom.current().nextInt(100000, 999999));
        PasswordResetToken resetToken = PasswordResetToken.builder()
                .email(email)
                .otpCode(otpCode)
                .expiresAt(LocalDateTime.now().plusMinutes(15))
                .used(false)
                .build();
        resetTokenRepository.save(resetToken);

        emailService.sendPasswordResetOtp(email, user.getFullName(), otpCode);
        log.info("Generated password reset OTP for {}", email);
        return otpCode;
    }

    @Transactional
    public void resetPassword(ResetPasswordRequest request) {
        String email = request.getEmail().trim().toLowerCase();
        PasswordResetToken resetToken = resetTokenRepository
                .findFirstByEmailIgnoreCaseAndOtpCodeAndUsedFalseOrderByExpiresAtDesc(email, request.getOtpCode().trim())
                .orElseThrow(() -> new BadRequestException("Mã OTP không hợp lệ hoặc đã được sử dụng."));

        if (LocalDateTime.now().isAfter(resetToken.getExpiresAt())) {
            throw new BadRequestException("Mã OTP đã hết hạn (quá 15 phút). Vui lòng yêu cầu lại mã mới.");
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản"));

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        resetToken.setUsed(true);
        resetTokenRepository.save(resetToken);
        failedAttempts.remove(email);
        log.info("Password reset successfully for {}", email);
    }

    @Transactional
    public AuthResponse loginWithGoogle(GoogleTokenVerifier.GoogleUserInfo googleUser) {
        String email = googleUser.email();
        User user = userRepository.findByEmail(email).orElseGet(() -> {
            Role customerRole = roleRepository.findByName(Role.ROLE_CUSTOMER)
                    .orElseGet(() -> roleRepository.save(Role.builder().name(Role.ROLE_CUSTOMER).build()));
            // Google accounts have no local password; store a random unguessable hash
            byte[] randomBytes = new byte[32];
            new java.security.SecureRandom().nextBytes(randomBytes);
            User created = User.builder()
                    .email(email)
                    .password(passwordEncoder.encode(java.util.Base64.getUrlEncoder().withoutPadding()
                            .encodeToString(randomBytes)))
                    .fullName(googleUser.name())
                    .avatarUrl(googleUser.avatarUrl())
                    .role(customerRole)
                    .status(User.UserStatus.ACTIVE)
                    .build();
            created = userRepository.save(created);
            cartRepository.save(Cart.builder().user(created).build());
            log.info("New user registered via Google: {}", email);
            return created;
        });

        if (user.getStatus() == User.UserStatus.BLOCKED) {
            throw new BadRequestException("Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.");
        }

        String token = tokenProvider.generateToken(user.getEmail(), user.getRole().getName());
        String refreshToken = tokenProvider.generateRefreshToken(user.getEmail());
        log.info("User logged in via Google: {}", email);

        return AuthResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .user(UserResponse.fromEntity(user))
                .build();
    }

    public AuthResponse refreshToken(String refreshToken) {
        if (refreshToken == null || !tokenProvider.validateToken(refreshToken)) {
            throw new BadRequestException("Refresh token không hợp lệ hoặc đã hết hạn. Vui lòng đăng nhập lại.");
        }

        String email = tokenProvider.getEmailFromToken(refreshToken);
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản người dùng"));

        if (user.getStatus() == User.UserStatus.BLOCKED) {
            throw new BadRequestException("Tài khoản của bạn đã bị khóa.");
        }

        String newToken = tokenProvider.generateToken(user.getEmail(), user.getRole().getName());
        String newRefreshToken = tokenProvider.generateRefreshToken(user.getEmail());

        return AuthResponse.builder()
                .token(newToken)
                .refreshToken(newRefreshToken)
                .user(UserResponse.fromEntity(user))
                .build();
    }

    @Transactional
    public void changePassword(String email, ChangePasswordRequest request) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản"));

        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPassword())) {
            throw new BadRequestException("Mật khẩu hiện tại không chính xác");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
        log.info("Password updated successfully for: {}", email);
    }

    public UserResponse getCurrentUser(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với email: " + email));
        return UserResponse.fromEntity(user);
    }
}
