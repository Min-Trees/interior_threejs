package com.phuquy.furniture.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;

/**
 * Bảng thông số kỹ thuật của sản phẩm.
 * Dùng cho các thuộc tính dạng key-value có thứ tự hiển thị tùy chỉnh
 * (Kích thước, Khối lượng, Chất liệu khung, Loại mút, Bảo hành...).
 */
@Entity
@Table(name = "product_specifications")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductSpecification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    @JsonIgnore
    private Product product;

    @Column(name = "spec_key", nullable = false, length = 100)
    private String specKey;

    @Column(name = "spec_value", nullable = false, length = 300)
    private String specValue;

    /**
     * Nhóm thông số để gom lại khi hiển thị (vd: "Kích thước", "Vật liệu", "Bảo hành")
     */
    @Column(name = "spec_group", length = 60)
    private String specGroup;

    @Builder.Default
    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 0;
}
