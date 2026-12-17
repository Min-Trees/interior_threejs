package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.AddToCartRequest;
import com.phuquy.furniture.dto.request.MergeCartRequest;
import com.phuquy.furniture.dto.response.CartDTO;
import com.phuquy.furniture.entity.Cart;
import com.phuquy.furniture.entity.CartItem;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.entity.ProductOptionValue;
import com.phuquy.furniture.entity.ProductVariant;
import com.phuquy.furniture.entity.User;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.CartItemRepository;
import com.phuquy.furniture.repository.CartRepository;
import com.phuquy.furniture.repository.ProductRepository;
import com.phuquy.furniture.repository.ProductOptionValueRepository;
import com.phuquy.furniture.repository.ProductVariantRepository;
import com.phuquy.furniture.repository.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
public class CartService {

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final ProductOptionValueRepository optionValueRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public Cart getOrCreateCart(User user) {
        return cartRepository.findByUserId(user.getId())
                .orElseGet(() -> cartRepository.save(Cart.builder().user(user).build()));
    }

    @Transactional
    public CartDTO getCart(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Cart cart = getOrCreateCart(user);
        return CartDTO.fromEntity(cart);
    }

    /** Tính chênh lệch giá từ DB (không tin dữ liệu giá do client gửi lên). */
    private BigDecimal calculateOptionDelta(List<Long> optionValueIds, Product product) {
        if (optionValueIds == null || optionValueIds.isEmpty()) return BigDecimal.ZERO;
        BigDecimal total = BigDecimal.ZERO;
        for (Long id : optionValueIds) {
            if (id == null) continue;
            ProductOptionValue value = optionValueRepository.findById(id).orElse(null);
            if (value == null || !Boolean.TRUE.equals(value.getIsActive())
                    || value.getOption() == null || !value.getOption().getProduct().getId().equals(product.getId())) {
                throw new BadRequestException("Lựa chọn cấu hình không hợp lệ cho sản phẩm này");
            }
            if (value.getPriceDelta() != null) total = total.add(value.getPriceDelta());
        }
        return total;
    }

    /** Lưu nhãn lựa chọn để hiển thị lại trong giỏ hàng / hóa đơn. */
    private String serializeSelectedOptions(List<Long> optionValueIds, Product product) {
        if (optionValueIds == null || optionValueIds.isEmpty()) return null;
        try {
            List<Object> picks = new ArrayList<>();
            for (Long id : optionValueIds) {
                if (id == null) continue;
                ProductOptionValue value = optionValueRepository.findById(id).orElse(null);
                if (value == null || value.getOption() == null) continue;
                picks.add(new java.util.LinkedHashMap<String, Object>() {{
                    put("option", value.getOption().getName());
                    put("value", value.getName());
                    put("priceDelta", value.getPriceDelta() != null ? value.getPriceDelta() : BigDecimal.ZERO);
                }});
            }
            return picks.isEmpty() ? null : objectMapper.writeValueAsString(picks);
        } catch (Exception e) {
            log.warn("Không thể serialize lựa chọn option: {}", e.getMessage());
            return null;
        }
    }

    @Transactional
    public CartDTO addToCart(String email, AddToCartRequest request) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy sản phẩm"));

        if (!product.getIsActive()) {
            throw new BadRequestException("Sản phẩm hiện đang tạm ngừng kinh doanh");
        }

        ProductVariant variant = null;
        int availableStock = product.getStockQuantity();
        BigDecimal currentPrice = product.getDiscountPrice() != null ? product.getDiscountPrice() : product.getPrice();

        if (request.getVariantId() != null) {
            variant = productVariantRepository.findById(request.getVariantId())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy phiên bản SKU sản phẩm"));
            if (!variant.getProduct().getId().equals(product.getId()) || !Boolean.TRUE.equals(variant.getIsActive())) {
                throw new BadRequestException("Phiên bản sản phẩm không hợp lệ");
            }
            availableStock = variant.getStockQuantity();
            currentPrice = variant.getDiscountPrice() != null ? variant.getDiscountPrice() : variant.getPrice();
        }

        BigDecimal optionDelta = calculateOptionDelta(request.getOptionValueIds(), product);
        String selectedOptionsJson = serializeSelectedOptions(request.getOptionValueIds(), product);
        currentPrice = currentPrice.add(optionDelta);

        if (availableStock < request.getQuantity()) {
            throw new BadRequestException("Số lượng trong kho không đủ (Hiện còn: " + availableStock + ")");
        }

        Cart cart = getOrCreateCart(user);
        final Long targetVariantId = variant != null ? variant.getId() : null;
        final String targetOptions = selectedOptionsJson != null ? selectedOptionsJson : "";

        Optional<CartItem> existingItemOpt = cart.getItems().stream()
                .filter(item -> item.getProduct().getId().equals(product.getId()))
                .filter(item -> {
                    Long itemVarId = item.getVariant() != null ? item.getVariant().getId() : null;
                    String itemOpts = item.getSelectedOptions() != null ? item.getSelectedOptions() : "";
                    return (targetVariantId == null && itemVarId == null) || (targetVariantId != null && targetVariantId.equals(itemVarId));
                })
                .filter(item -> targetOptions.equals(item.getSelectedOptions() != null ? item.getSelectedOptions() : ""))
                .findFirst();

        if (existingItemOpt.isPresent()) {
            CartItem item = existingItemOpt.get();
            int newQty = item.getQuantity() + request.getQuantity();
            if (newQty > availableStock) {
                throw new BadRequestException("Số lượng vượt quá tồn kho hiện có (" + availableStock + ")");
            }
            item.setQuantity(newQty);
            item.setPrice(currentPrice);
            cartItemRepository.save(item);
        } else {
            CartItem newItem = CartItem.builder()
                    .cart(cart)
                    .product(product)
                    .variant(variant)
                    .quantity(request.getQuantity())
                    .price(currentPrice)
                    .selectedOptions(selectedOptionsJson)
                    .build();
            cart.getItems().add(newItem);
            cartItemRepository.save(newItem);
        }

        return CartDTO.fromEntity(cart);
    }

    /** Gộp giỏ khách vãng lai vào giỏ user sau khi đăng nhập. */
    @Transactional
    public CartDTO mergeGuestCart(String email, MergeCartRequest request) {
        if (request == null || request.getItems() == null || request.getItems().isEmpty()) {
            return getCart(email);
        }
        for (MergeCartRequest.GuestCartItem guestItem : request.getItems()) {
            if (guestItem == null || guestItem.getProductId() == null) continue;
            AddToCartRequest add = new AddToCartRequest();
            add.setProductId(guestItem.getProductId());
            add.setVariantId(guestItem.getVariantId());
            add.setQuantity(guestItem.getQuantity() != null ? guestItem.getQuantity() : 1);
            add.setOptionValueIds(guestItem.getOptionValueIds());
            try {
                addToCart(email, add);
            } catch (BadRequestException | ResourceNotFoundException e) {
                log.warn("Bỏ qua item giỏ khách không hợp lệ (productId={}): {}", guestItem.getProductId(), e.getMessage());
            }
        }
        return getCart(email);
    }

    @Transactional
    public CartDTO updateCartItemQuantity(String email, Long itemId, int quantity) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        Cart cart = getOrCreateCart(user);

        CartItem item = cartItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy sản phẩm trong giỏ hàng"));

        if (!item.getCart().getId().equals(cart.getId())) {
            throw new BadRequestException("Sản phẩm này không thuộc giỏ hàng của bạn");
        }

        if (quantity <= 0) {
            cart.getItems().remove(item);
            cartItemRepository.delete(item);
        } else {
            int maxStock = item.getVariant() != null ? item.getVariant().getStockQuantity() : item.getProduct().getStockQuantity();
            if (quantity > maxStock) {
                throw new BadRequestException("Số lượng tồn kho không đủ (Còn: " + maxStock + ")");
            }
            item.setQuantity(quantity);
            cartItemRepository.save(item);
        }

        return CartDTO.fromEntity(cart);
    }

    @Transactional
    public CartDTO removeCartItem(String email, Long itemId) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        Cart cart = getOrCreateCart(user);

        CartItem item = cartItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy sản phẩm trong giỏ hàng"));

        if (!item.getCart().getId().equals(cart.getId())) {
            throw new BadRequestException("Sản phẩm này không thuộc giỏ hàng của bạn");
        }

        cart.getItems().remove(item);
        cartItemRepository.delete(item);

        return CartDTO.fromEntity(cart);
    }

    @Transactional
    public void clearCart(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Cart cart = getOrCreateCart(user);
        cart.getItems().clear();
        cartItemRepository.deleteByCartId(cart.getId());
    }
}
