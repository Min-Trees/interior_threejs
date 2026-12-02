package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.response.ProductOptionDTO;
import com.phuquy.furniture.dto.response.ProductSpecificationDTO;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.entity.ProductOption;
import com.phuquy.furniture.entity.ProductOptionValue;
import com.phuquy.furniture.entity.ProductSpecification;
import com.phuquy.furniture.repository.ProductOptionRepository;
import com.phuquy.furniture.repository.ProductOptionValueRepository;
import com.phuquy.furniture.repository.ProductRepository;
import com.phuquy.furniture.repository.ProductSpecificationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
public class ProductCustomizationService {

    private final ProductOptionRepository productOptionRepository;
    private final ProductOptionValueRepository productOptionValueRepository;
    private final ProductSpecificationRepository productSpecificationRepository;
    private final ProductRepository productRepository;
    private final ProductContentService productContentService;

    // ================= OPTIONS =================

    @Transactional(readOnly = true)
    public List<ProductOptionDTO> getOptions(Long productId) {
        List<ProductOption> options = productOptionRepository.findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(productId);
        List<ProductOptionDTO> result = new ArrayList<>();
        for (ProductOption option : options) {
            List<ProductOptionValue> values = productOptionValueRepository
                    .findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(option.getId());
            result.add(ProductOptionDTO.fromEntity(option, values));
        }
        return result;
    }

    /**
     * Lấy option kèm giá trị theo dạng map để tiện xử lý.
     */
    @Transactional(readOnly = true)
    public Map<String, List<ProductOptionValue>> getOptionValueMap(Long productId) {
        Map<String, List<ProductOptionValue>> map = new LinkedHashMap<>();
        for (ProductOption option : productOptionRepository.findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(productId)) {
            map.put(option.getOptionType().name(),
                    productOptionValueRepository.findByOptionIdAndIsActiveTrueOrderByDisplayOrderAsc(option.getId()));
        }
        return map;
    }

    @Transactional
    public ProductOptionDTO createOption(Long productId, ProductOption.OptionType type, String name,
                                        String description, List<ProductOptionValue> values) {
        Product product = requireProduct(productId);

        ProductOption option = ProductOption.builder()
                .optionType(type)
                .name(name)
                .description(description)
                .displayOrder(productOptionRepository.findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(productId).size())
                .isActive(true)
                .build();
        option.setProduct(product);
        ProductOption saved = productOptionRepository.save(option);

        if (values != null) {
            int order = 0;
            for (ProductOptionValue v : values) {
                v.setOption(saved);
                v.setDisplayOrder(order++);
                v.setIsActive(true);
                productOptionValueRepository.save(v);
            }
        }
        return getOptions(productId).stream()
                .filter(o -> o.getId().equals(saved.getId()))
                .findFirst()
                .orElse(null);
    }

    @Transactional
    public void deleteOption(Long optionId) {
        productOptionValueRepository.deleteByOptionId(optionId);
        productOptionRepository.deleteById(optionId);
    }

    /**
     * Sinh option groups bằng AI cho sản phẩm và lưu vào DB.
     */
    @Transactional
    public int generateOptionsWithAi(Long productId) {
        Product product = requireProduct(productId);
        List<ProductContentService.GeneratedOptionGroup> groups =
                productContentService.generateOptionGroups(product.getCategory());

        if (groups.isEmpty()) {
            return 0;
        }

        // Xóa option cũ để tránh trùng lặp
        List<ProductOption> existing = productOptionRepository
                .findByProductIdAndIsActiveTrueOrderByDisplayOrderAsc(productId);
        for (ProductOption o : existing) {
            productOptionValueRepository.deleteByOptionId(o.getId());
        }
        productOptionRepository.deleteAll(existing);

        int optionOrder = 0;
        for (ProductContentService.GeneratedOptionGroup group : groups) {
            ProductOption option = ProductOption.builder()
                    .optionType(group.optionType())
                    .name(group.name())
                    .description(group.description())
                    .displayOrder(optionOrder++)
                    .isActive(true)
                    .build();
            option.setProduct(product);
            ProductOption saved = productOptionRepository.save(option);

            int valueOrder = 0;
            for (ProductContentService.GeneratedOptionValue v : group.values()) {
                ProductOptionValue value = ProductOptionValue.builder()
                        .name(v.name())
                        .swatchHex(v.swatchHex())
                        .priceDelta(v.priceDelta())
                        .displayOrder(valueOrder++)
                        .isActive(true)
                        .build();
                value.setOption(saved);
                productOptionValueRepository.save(value);
            }
        }
        log.info("Đã sinh AI {} nhóm option cho sản phẩm {}", groups.size(), productId);
        return groups.size();
    }

    // ================= SPECIFICATIONS =================

    @Transactional(readOnly = true)
    public List<ProductSpecificationDTO> getSpecifications(Long productId) {
        return productSpecificationRepository.findByProductIdOrderByDisplayOrderAsc(productId).stream()
                .map(ProductSpecificationDTO::fromEntity)
                .toList();
    }

    @Transactional
    public ProductSpecificationDTO addSpecification(Long productId, String key, String value, String group) {
        Product product = requireProduct(productId);
        ProductSpecification spec = ProductSpecification.builder()
                .specKey(key)
                .specValue(value)
                .specGroup(group)
                .displayOrder(productSpecificationRepository.findByProductIdOrderByDisplayOrderAsc(productId).size())
                .build();
        spec.setProduct(product);
        return ProductSpecificationDTO.fromEntity(productSpecificationRepository.save(spec));
    }

    @Transactional
    public int generateSpecificationsWithAi(Long productId) {
        Product product = requireProduct(productId);
        List<ProductContentService.GeneratedSpec> specs = productContentService.generateSpecifications(product);
        if (specs.isEmpty()) {
            return 0;
        }

        productSpecificationRepository.deleteByProductId(productId);

        int order = 0;
        for (ProductContentService.GeneratedSpec s : specs) {
            ProductSpecification spec = ProductSpecification.builder()
                    .specKey(s.specKey())
                    .specValue(s.specValue())
                    .specGroup(s.specGroup())
                    .displayOrder(order++)
                    .build();
            spec.setProduct(product);
            productSpecificationRepository.save(spec);
        }
        log.info("Đã sinh AI {} thông số cho sản phẩm {}", specs.size(), productId);
        return specs.size();
    }

    @Transactional
    public void deleteSpecification(Long specId) {
        productSpecificationRepository.deleteById(specId);
    }

    private Product requireProduct(Long productId) {
        return productRepository.findById(productId)
                .orElseThrow(() -> new com.phuquy.furniture.exception.ResourceNotFoundException(
                        "Không tìm thấy sản phẩm với id " + productId));
    }
}
