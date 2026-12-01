package com.phuquy.furniture.entity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "site_banners")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EntityListeners(AuditingEntityListener.class)
public class SiteBanner {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 50)
    @Builder.Default
    private String slotKey = "HERO_MAIN"; // HERO_MAIN | PROMO_STRIP

    @Column(nullable = false, length = 255)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String subtitle;

    @Column(length = 500)
    private String imageUrl;

    @Column(length = 100)
    private String ctaText;

    @Column(length = 255)
    private String ctaLink;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isActive = true;

    @LastModifiedDate
    private LocalDateTime updatedAt;
}
