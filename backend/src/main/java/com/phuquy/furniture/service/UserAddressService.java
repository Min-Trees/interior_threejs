package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.UserAddressRequest;
import com.phuquy.furniture.dto.response.UserAddressDTO;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.entity.UserAddress;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.UserAddressRepository;
import com.phuquy.furniture.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class UserAddressService {

    private final UserAddressRepository addressRepository;
    private final UserRepository userRepository;

    private User getUser(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }

    @Transactional(readOnly = true)
    public List<UserAddressDTO> getMyAddresses(String email) {
        User user = getUser(email);
        return addressRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(user.getId())
                .stream().map(UserAddressDTO::fromEntity).collect(Collectors.toList());
    }

    @Transactional
    public UserAddressDTO createAddress(String email, UserAddressRequest request) {
        User user = getUser(email);
        boolean shouldBeDefault = Boolean.TRUE.equals(request.getIsDefault())
                || addressRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(user.getId()).isEmpty();
        if (shouldBeDefault) clearDefaults(user.getId());

        UserAddress address = toEntity(request, user);
        address.setIsDefault(shouldBeDefault);
        return UserAddressDTO.fromEntity(addressRepository.save(address));
    }

    @Transactional
    public UserAddressDTO updateAddress(String email, Long id, UserAddressRequest request) {
        User user = getUser(email);
        UserAddress address = addressRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy địa chỉ ID: " + id));

        boolean shouldBeDefault = Boolean.TRUE.equals(request.getIsDefault());
        if (shouldBeDefault && !Boolean.TRUE.equals(address.getIsDefault())) clearDefaults(user.getId());

        address.setLabel(request.getLabel());
        address.setRecipientName(request.getRecipientName());
        address.setRecipientPhone(request.getRecipientPhone());
        address.setAddressLine(request.getAddressLine());
        address.setWard(request.getWard());
        address.setDistrict(request.getDistrict());
        address.setCity(request.getCity());
        address.setIsDefault(shouldBeDefault || Boolean.TRUE.equals(address.getIsDefault()));
        return UserAddressDTO.fromEntity(addressRepository.save(address));
    }

    @Transactional
    public UserAddressDTO setDefaultAddress(String email, Long id) {
        User user = getUser(email);
        UserAddress address = addressRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy địa chỉ ID: " + id));
        clearDefaults(user.getId());
        address.setIsDefault(true);
        return UserAddressDTO.fromEntity(addressRepository.save(address));
    }

    @Transactional
    public void deleteAddress(String email, Long id) {
        User user = getUser(email);
        UserAddress address = addressRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy địa chỉ ID: " + id));
        addressRepository.delete(address);
        if (Boolean.TRUE.equals(address.getIsDefault())) {
            List<UserAddress> remaining = addressRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(user.getId());
            if (!remaining.isEmpty()) {
                remaining.get(0).setIsDefault(true);
                addressRepository.save(remaining.get(0));
            }
        }
    }

    private void clearDefaults(Long userId) {
        addressRepository.findByUserIdAndIsDefaultTrue(userId).ifPresent(a -> {
            a.setIsDefault(false);
            addressRepository.save(a);
        });
    }

    private UserAddress toEntity(UserAddressRequest r, User user) {
        return UserAddress.builder()
                .user(user)
                .label(r.getLabel())
                .recipientName(r.getRecipientName())
                .recipientPhone(r.getRecipientPhone())
                .addressLine(r.getAddressLine())
                .ward(r.getWard())
                .district(r.getDistrict())
                .city(r.getCity())
                .build();
    }
}
