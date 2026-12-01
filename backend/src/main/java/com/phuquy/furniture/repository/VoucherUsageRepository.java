package com.phuquy.furniture.repository;

import com.phuquy.furniture.entity.VoucherUsage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface VoucherUsageRepository extends JpaRepository<VoucherUsage, Long> {

    boolean existsByVoucherIdAndUserId(Long voucherId, Long userId);

    long countByVoucherIdAndUserId(Long voucherId, Long userId);

    @Query("SELECT vu FROM VoucherUsage vu WHERE LOWER(vu.voucher.code) = LOWER(:code) AND vu.orderCode = :orderCode")
    Optional<VoucherUsage> findByVoucherCodeAndOrderCode(@Param("code") String code, @Param("orderCode") String orderCode);

    @Modifying
    @Query("DELETE FROM VoucherUsage vu WHERE LOWER(vu.voucher.code) = LOWER(:code) AND vu.orderCode = :orderCode")
    void deleteByVoucherCodeAndOrderCode(@Param("code") String code, @Param("orderCode") String orderCode);
}
