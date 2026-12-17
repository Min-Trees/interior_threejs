package com.phuquy.furniture.dto.response;

import com.phuquy.furniture.entity.UserAddress;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserAddressDTO {
    private Long id;
    private String label;
    private String recipientName;
    private String recipientPhone;
    private String addressLine;
    private String ward;
    private String district;
    private String city;
    private Boolean isDefault;
    private String fullAddress;

    public static UserAddressDTO fromEntity(UserAddress a) {
        StringBuilder full = new StringBuilder(a.getAddressLine() != null ? a.getAddressLine() : "");
        if (a.getWard() != null && !a.getWard().isBlank()) full.append(", ").append(a.getWard());
        if (a.getDistrict() != null && !a.getDistrict().isBlank()) full.append(", ").append(a.getDistrict());
        if (a.getCity() != null && !a.getCity().isBlank()) full.append(", ").append(a.getCity());
        return UserAddressDTO.builder()
                .id(a.getId())
                .label(a.getLabel())
                .recipientName(a.getRecipientName())
                .recipientPhone(a.getRecipientPhone())
                .addressLine(a.getAddressLine())
                .ward(a.getWard())
                .district(a.getDistrict())
                .city(a.getCity())
                .isDefault(Boolean.TRUE.equals(a.getIsDefault()))
                .fullAddress(full.toString())
                .build();
    }
}
