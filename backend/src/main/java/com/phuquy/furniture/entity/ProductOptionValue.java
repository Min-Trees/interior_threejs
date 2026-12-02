package com.phuquy.furniture.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;

/**
 * Giá trị cụ thể của một option (ví dụ "Nâu Cognac" thuộc option "Màu sắc").
 * Trỏ tới biến thể SKU cụ thể nếu option này ảnh hưởng tới giá/tồn kho.
 */
@Entity
@Table(name = "product_option_values")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductOptionValue {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "option_id", nullable = false)
    @JsonIgnore
    private ProductOption option;

    @Column(nullable = false, length = 120)
    private String name;

    /**
     * Mã màu hex để hiển thị swatch trên UI (vd #8B5E3C)
     */
    @Column(name = "swatch_hex", length = 20)
    private String swatchHex;

    @Column(length = 500)
    private String imageUrl;

    /**
     * Chênh lệch giá so với giá gốc của sản phẩm (có thể âm nếu rẻ hơn)
     */
    @Column(name = "price_delta", precision = 12, scale = 2)
    private java.math.BigDecimal priceDelta;

    @Builder.Default
    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 0;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isActive = true;
}
