package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.request.ForgotPasswordRequest;
import com.phuquy.furniture.dto.request.GoogleAuthRequest;
import com.phuquy.furniture.dto.request.LoginRequest;
import com.phuquy.furniture.dto.request.RegisterRequest;
import com.phuquy.furniture.dto.request.ResetPasswordRequest;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.AuthResponse;
import com.phuquy.furniture.dto.response.UserResponse;
import com.phuquy.furniture.service.AuthService;
import com.phuquy.furniture.service.GoogleTokenVerifier;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final GoogleTokenVerifier googleTokenVerifier;
    private final com.phuquy.furniture.security.TokenBlacklistService tokenBlacklistService;
    private final com.phuquy.furniture.security.JwtTokenProvider jwtTokenProvider;

    @Value("${spring.mail.username:}")
    private String mailUsername;

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Đăng ký tài khoản thành công", response));
    }

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.login(request);
        return ResponseEntity.ok(ApiResponse.ok("Đăng nhập thành công", response));
    }

    @PostMapping("/google")
    public ResponseEntity<ApiResponse<AuthResponse>> loginWithGoogle(
            @Valid @RequestBody GoogleAuthRequest request
    ) {
        var googleUser = googleTokenVerifier.verify(request.getCredential());
        AuthResponse response = authService.loginWithGoogle(googleUser);
        return ResponseEntity.ok(ApiResponse.ok("Đăng nhập bằng Google thành công", response));
    }

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UserResponse>> getCurrentUser(@AuthenticationPrincipal UserDetails userDetails) {
        if (userDetails == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Người dùng chưa đăng nhập"));
        }
        UserResponse response = authService.getCurrentUser(userDetails.getUsername());
        return ResponseEntity.ok(ApiResponse.ok(response));
    }

    @PostMapping("/refresh-token")
    public ResponseEntity<ApiResponse<AuthResponse>> refreshToken(@RequestParam String refreshToken) {
        AuthResponse response = authService.refreshToken(refreshToken);
        return ResponseEntity.ok(ApiResponse.ok("Làm mới token thành công", response));
    }

    @PostMapping("/change-password")
    public ResponseEntity<ApiResponse<Void>> changePassword(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody com.phuquy.furniture.dto.request.ChangePasswordRequest request
    ) {
        if (userDetails == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Người dùng chưa đăng nhập"));
        }
        authService.changePassword(userDetails.getUsername(), request);
        return ResponseEntity.ok(ApiResponse.ok("Đổi mật khẩu thành công", null));
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<ApiResponse<Map<String, String>>> forgotPassword(
            @Valid @RequestBody ForgotPasswordRequest request
    ) {
        String otp = authService.forgotPassword(request);
        Map<String, String> info = new HashMap<>();
        info.put("email", request.getEmail().trim().toLowerCase());
        // Trả về sandboxOtp khi chưa cấu hình SMTP thực tế để tiện test demo
        if (mailUsername == null || mailUsername.isBlank()) {
            info.put("sandboxOtp", otp);
        }
        return ResponseEntity.ok(ApiResponse.ok(
                "Mã OTP khôi phục mật khẩu đã được gửi tới email của bạn (có hiệu lực 15 phút)", info));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<ApiResponse<Void>> resetPassword(
            @Valid @RequestBody ResetPasswordRequest request
    ) {
        authService.resetPassword(request);
        return ResponseEntity.ok(ApiResponse.ok("Đặt lại mật khẩu thành công! Vui lòng đăng nhập bằng mật khẩu mới.", null));
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Void>> logout(
            jakarta.servlet.http.HttpServletRequest httpRequest
    ) {
        String bearer = httpRequest.getHeader("Authorization");
        if (bearer != null && bearer.startsWith("Bearer ")) {
            String jwt = bearer.substring(7);
            if (jwtTokenProvider.validateToken(jwt)) {
                long expiry = jwtTokenProvider.getExpirationMsFromToken(jwt);
                tokenBlacklistService.blacklistToken(jwt, expiry);
            }
        }
        return ResponseEntity.ok(ApiResponse.ok("Đăng xuất và thu hồi phiên token thành công", null));
    }
}
