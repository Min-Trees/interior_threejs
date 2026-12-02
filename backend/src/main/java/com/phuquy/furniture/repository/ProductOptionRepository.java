package com.phuquy.furniture.repository;

import com.phuquy.furniture.entity.ProductOption;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ProductOptionRepository extends JpaRepository<ProductOption, Long> {

    List<ProductOption> findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(Long productId);

    Optional<ProductOption> findByIdAndProductId(Long id, Long productId);

    boolean existsByProductIdAndOptionTypeAndName(Long productId, ProductOption.OptionType optionType, String name);
}
