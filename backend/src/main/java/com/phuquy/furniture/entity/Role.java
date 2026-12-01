package com.phuquy.furniture.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "roles")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Role {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 50)
    private String name;

    public static final String ROLE_CUSTOMER = "ROLE_CUSTOMER";
    public static final String ROLE_STAFF = "ROLE_STAFF";           // Nhân viên CSKH & Tư vấn
    public static final String ROLE_WAREHOUSE = "ROLE_WAREHOUSE";   // Thủ kho & Vận đơn
    public static final String ROLE_ACCOUNTANT = "ROLE_ACCOUNTANT"; // Kế toán & Đối soát
    public static final String ROLE_ADMIN = "ROLE_ADMIN";
}
