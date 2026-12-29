package com.phuquy.furniture.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.phuquy.furniture.exception.BadRequestException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class GoogleTokenVerifier {

    @Value("${app.google.client-id:}")
    private String clientId;

    @Value("${app.google.token-info-uri:https://oauth2.googleapis.com/tokeninfo}")
    private String tokenInfoUri;

    private final RestClient restClient = RestClient.create();

    public GoogleUserInfo verify(String idToken) {
        if (clientId == null || clientId.isBlank()) {
            throw new BadRequestException("Google OAuth chưa được cấu hình trên hệ thống.");
        }
        if (idToken == null || idToken.isBlank() || idToken.split("\\.").length != 3) {
            throw new BadRequestException("Phiên đăng nhập Google không hợp lệ. Vui lòng thử lại.");
        }

        JsonNode info;
        try {
            info = restClient.get()
                    .uri(tokenInfoUri + "?id_token={token}", idToken)
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException ex) {
            log.warn("Google token verification failed: {}", ex.getMessage());
            throw new BadRequestException("Không thể xác thực phiên đăng nhập Google. Vui lòng thử lại.");
        }

        if (info == null || info.has("error")) {
            throw new BadRequestException("Token Google đã hết hạn hoặc không hợp lệ.");
        }
        String audience = info.path("aud").asText("");
        if (!clientId.equals(audience)) {
            throw new BadRequestException("Token Google không thuộc ứng dụng này.");
        }
        if (!"true".equalsIgnoreCase(info.path("email_verified").asText(""))) {
            throw new BadRequestException("Email Google chưa được xác minh.");
        }
        String email = info.path("email").asText("").trim().toLowerCase();
        if (email.isEmpty()) {
            throw new BadRequestException("Không lấy được email từ tài khoản Google.");
        }
        String name = info.path("name").asText("");
        if (name.isBlank()) {
            name = info.path("given_name").asText("");
        }
        if (name.isBlank()) {
            name = email.substring(0, email.indexOf('@'));
        }
        String avatar = info.path("picture").asText("");

        return new GoogleUserInfo(email, name, avatar.isBlank() ? null : avatar);
    }

    public record GoogleUserInfo(String email, String name, String avatarUrl) {
    }
}
