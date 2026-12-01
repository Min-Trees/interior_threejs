package com.phuquy.furniture.repository;

import com.phuquy.furniture.entity.PasswordResetToken;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface PasswordResetTokenRepository extends JpaRepository<PasswordResetToken, Long> {

    Optional<PasswordResetToken> findFirstByEmailIgnoreCaseAndOtpCodeAndUsedFalseOrderByExpiresAtDesc(String email, String otpCode);
}
