package com.phuquy.furniture.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class UserAddressRequest {
    @NotBlank(message = "Tên địa chỉ không được để trống")
    private String label;

    @NotBlank(message = "Tên người nhận không được để trống")
    private String recipientName;

    @NotBlank(message = "Số điện thoại không được để trống")
    private String recipientPhone;

    @NotBlank(message = "Địa chỉ không được để trống")
    private String addressLine;

    private String ward;
    private String district;
    private String city;
    private Boolean isDefault = false;
}
