package com.phuquy.furniture.controller;

import com.phuquy.furniture.dto.request.UserAddressRequest;
import com.phuquy.furniture.dto.response.ApiResponse;
import com.phuquy.furniture.dto.response.UserAddressDTO;
import com.phuquy.furniture.service.UserAddressService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/addresses")
@RequiredArgsConstructor
public class UserAddressController {

    private final UserAddressService addressService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<UserAddressDTO>>> getMyAddresses(
            @AuthenticationPrincipal UserDetails userDetails) {
        return ResponseEntity.ok(ApiResponse.ok(addressService.getMyAddresses(userDetails.getUsername())));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<UserAddressDTO>> createAddress(
            @AuthenticationPrincipal UserDetails userDetails,
            @Valid @RequestBody UserAddressRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(
                "Đã thêm địa chỉ mới", addressService.createAddress(userDetails.getUsername(), request)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<UserAddressDTO>> updateAddress(
            @AuthenticationPrincipal UserDetails userDetails,
            @PathVariable Long id,
            @Valid @RequestBody UserAddressRequest request) {
        return ResponseEntity.ok(ApiResponse.ok(
                "Đã cập nhật địa chỉ", addressService.updateAddress(userDetails.getUsername(), id, request)));
    }

    @PutMapping("/{id}/default")
    public ResponseEntity<ApiResponse<UserAddressDTO>> setDefault(
            @AuthenticationPrincipal UserDetails userDetails,
            @PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(
                "Đã đặt làm địa chỉ mặc định", addressService.setDefaultAddress(userDetails.getUsername(), id)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<String>> deleteAddress(
            @AuthenticationPrincipal UserDetails userDetails,
            @PathVariable Long id) {
        addressService.deleteAddress(userDetails.getUsername(), id);
        return ResponseEntity.ok(ApiResponse.ok("Đã xóa địa chỉ"));
    }
}
