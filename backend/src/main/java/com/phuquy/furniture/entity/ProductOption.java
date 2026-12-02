package com.phuquy.furniture.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;

/**
 * Lựa chọn cấu hình cho sản phẩm (màu sắc / chất liệu / kích thước).
 * Mỗi sản phẩm có nhiều option, mỗi option có nhiều value.
 * Ví dụ: option "Màu sắc" -> values "Nâu Cognac", "Xám tro", "Đen Huyền Bí"
 */
@Entity
@Table(name = "product_options")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductOption {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    @JsonIgnore
    private Product product;

    /**
     * Loại option: COLOR (màu sắc), MATERIAL (chất liệu), SIZE (kích thước), STYLE (phong cách), FINISH (hoàn thiện)
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "option_type", nullable = false, length = 20)
    private OptionType optionType;

    @Column(nullable = false, length = 80)
    private String name;

    @Column(length = 300)
    private String description;

    /**
     * Thứ tự hiển thị
     */
    @Builder.Default
    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 0;

    @Builder.Default
    @Column(nullable = false)
    private Boolean isActive = true;

    public enum OptionType {
        COLOR,       // Màu sắc
        MATERIAL,    // Chất liệu
        SIZE,        // Kích thước
        STYLE,       // Phong cách
        FINISH,      // Hoàn thiện bề mặt
        FEATURE      // Tính năng nổi bật
    }
}
