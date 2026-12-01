package com.phuquy.furniture.security;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
@Slf4j
public class TokenBlacklistService {

    private final Map<String, Long> blacklistedTokens = new ConcurrentHashMap<>();

    public void blacklistToken(String token, long expirationEpochMs) {
        if (token == null || token.isBlank()) return;
        long now = System.currentTimeMillis();
        if (blacklistedTokens.size() > 1000) {
            blacklistedTokens.entrySet().removeIf(entry -> entry.getValue() <= now);
        }
        blacklistedTokens.put(token, expirationEpochMs);
        log.info("JWT Token blacklisted until epoch {}", expirationEpochMs);
    }

    public boolean isBlacklisted(String token) {
        if (token == null || token.isBlank()) return false;
        Long expiry = blacklistedTokens.get(token);
        if (expiry == null) return false;
        if (expiry <= System.currentTimeMillis()) {
            blacklistedTokens.remove(token);
            return false;
        }
        return true;
    }
}
