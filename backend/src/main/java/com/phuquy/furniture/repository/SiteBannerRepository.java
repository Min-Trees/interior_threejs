package com.phuquy.furniture.repository;

import com.phuquy.furniture.entity.SiteBanner;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SiteBannerRepository extends JpaRepository<SiteBanner, Long> {

    List<SiteBanner> findByIsActiveTrueOrderByIdAsc();
}
