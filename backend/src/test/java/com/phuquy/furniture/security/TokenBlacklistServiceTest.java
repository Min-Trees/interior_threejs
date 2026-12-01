package com.phuquy.furniture.security;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class TokenBlacklistServiceTest {

    private TokenBlacklistService tokenBlacklistService;

    @BeforeEach
    void setUp() {
        tokenBlacklistService = new TokenBlacklistService();
    }

    @Test
    void blacklistToken_FutureExpiration_ReturnsTrue() {
        long futureExpiry = System.currentTimeMillis() + 60_000L;
        tokenBlacklistService.blacklistToken("jwt-token-active", futureExpiry);

        assertTrue(tokenBlacklistService.isBlacklisted("jwt-token-active"));
        assertFalse(tokenBlacklistService.isBlacklisted("jwt-token-other"));
    }

    @Test
    void blacklistToken_ExpiredToken_ReturnsFalseAndEvicts() {
        long pastExpiry = System.currentTimeMillis() - 1_000L;
        tokenBlacklistService.blacklistToken("jwt-token-expired", pastExpiry);

        assertFalse(tokenBlacklistService.isBlacklisted("jwt-token-expired"));
    }

    @Test
    void blacklistToken_NullOrBlank_IgnoredSafely() {
        tokenBlacklistService.blacklistToken(null, System.currentTimeMillis() + 60_000L);
        tokenBlacklistService.blacklistToken("   ", System.currentTimeMillis() + 60_000L);

        assertFalse(tokenBlacklistService.isBlacklisted(null));
        assertFalse(tokenBlacklistService.isBlacklisted(""));
    }
}
