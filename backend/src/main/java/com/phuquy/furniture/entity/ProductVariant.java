package com.phuquy.furniture.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Entity
@Table(name = "product_variants")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductVariant {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    @JsonIgnore
    private Product product;

    @Column(nullable = false, unique = true, length = 64)
    private String sku;

    @Column(nullable = false, length = 80)
    private String colorName;

    @Column(length = 120)
    private String materialName;

    @Column(length = 100)
    private String dimensions;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal price;

    @Column(precision = 12, scale = 2)
    private BigDecimal discountPrice;

    @Builder.Default
    @Column(nullable = false)
    private Integer stockQuantity = 0;

    @Column(length = 500)
    private String imageUrl;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isActive = true;

    public String getDisplayLabel() {
        StringBuilder sb = new StringBuilder(colorName != null ? colorName : "");
        if (materialName != null && !materialName.isBlank()) {
            if (sb.length() > 0) sb.append(" • ");
            sb.append(materialName);
        }
        if (dimensions != null && !dimensions.isBlank()) {
            if (sb.length() > 0) sb.append(" • ");
            sb.append(dimensions);
        }
        return sb.toString();
    }
}
