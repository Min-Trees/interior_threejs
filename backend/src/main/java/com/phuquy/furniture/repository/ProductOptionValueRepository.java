package com.phuquy.furniture.repository;

import com.phuquy.furniture.entity.ProductOptionValue;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductOptionValueRepository extends JpaRepository<ProductOptionValue, Long> {

    List<ProductOptionValue> findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(Long optionId);

    List<ProductOptionValue> findByOptionIdOrderByDisplayOrderAsc(Long optionId);

    void deleteByOptionId(Long optionId);
}
