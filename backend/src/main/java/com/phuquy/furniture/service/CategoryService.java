package com.phuquy.furniture.service;

import com.phuquy.furniture.dto.request.CategoryRequest;
import com.phuquy.furniture.dto.response.CategoryDTO;
import com.phuquy.furniture.entity.Category;
import com.phuquy.furniture.exception.BadRequestException;
import com.phuquy.furniture.exception.ResourceNotFoundException;
import com.phuquy.furniture.repository.CategoryRepository;
import com.phuquy.furniture.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;

    @Transactional(readOnly = true)
    @Cacheable("categories")
    public List<CategoryDTO> getAllCategories() {
        return categoryRepository.findAllByOrderByDisplayOrderAsc()
                .stream()
                .map(CategoryDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public CategoryDTO getCategoryById(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy danh mục với ID: " + id));
        return CategoryDTO.fromEntity(category);
    }

    @Transactional(readOnly = true)
    public CategoryDTO getCategoryBySlug(String slug) {
        Category category = categoryRepository.findBySlug(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy danh mục với slug: " + slug));
        return CategoryDTO.fromEntity(category);
    }

    @Transactional
    @CacheEvict(value = "categories", allEntries = true)
    public CategoryDTO createCategory(CategoryRequest request) {
        String slug = request.getSlug() != null && !request.getSlug().isBlank()
                ? request.getSlug()
                : toSlug(request.getName());

        if (categoryRepository.existsBySlug(slug)) {
            slug = slug + "-" + System.currentTimeMillis();
        }

        Category category = Category.builder()
                .name(request.getName())
                .slug(slug)
                .description(request.getDescription())
                .imageUrl(request.getImageUrl())
                .parent(resolveParent(request.getParentId(), null))
                .displayOrder(request.getDisplayOrder() != null ? request.getDisplayOrder() : 0)
                .build();

        return CategoryDTO.fromEntity(categoryRepository.save(category));
    }

    @Transactional
    @CacheEvict(value = "categories", allEntries = true)
    public CategoryDTO updateCategory(Long id, CategoryRequest request) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy danh mục với ID: " + id));

        category.setName(request.getName());
        if (request.getSlug() != null && !request.getSlug().isBlank()) {
            category.setSlug(request.getSlug());
        }
        category.setDescription(request.getDescription());
        category.setImageUrl(request.getImageUrl());
        category.setParent(resolveParent(request.getParentId(), id));
        if (request.getDisplayOrder() != null) {
            category.setDisplayOrder(request.getDisplayOrder());
        }

        return CategoryDTO.fromEntity(categoryRepository.save(category));
    }

    @Transactional
    @CacheEvict(value = "categories", allEntries = true)
    public void deleteCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy danh mục với ID: " + id));
        long children = categoryRepository.countByParentId(id);
        if (children > 0) {
            throw new BadRequestException("Không thể xóa danh mục còn " + children + " danh mục con. Hãy xóa/chuyển các danh mục con trước.");
        }
        long products = productRepository.countByCategoryId(id);
        if (products > 0) {
            throw new BadRequestException("Không thể xóa danh mục đang có " + products + " sản phẩm. Hãy chuyển sản phẩm sang danh mục khác trước.");
        }
        categoryRepository.delete(category);
    }

    /** Trả về category cha, chặn tự làm cha chính nó và vòng lặp ancestor. */
    private Category resolveParent(Long parentId, Long selfId) {
        if (parentId == null) return null;
        if (selfId != null && parentId.equals(selfId)) {
            throw new BadRequestException("Danh mục không thể làm cha của chính nó");
        }
        Category parent = categoryRepository.findById(parentId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy danh mục cha ID: " + parentId));
        Long cursor = parent.getId();
        java.util.Set<Long> visited = new java.util.HashSet<>();
        while (cursor != null && visited.add(cursor)) {
            if (selfId != null && cursor.equals(selfId)) {
                throw new BadRequestException("Không thể tạo vòng lặp danh mục (danh mục cha là hậu duệ của chính nó)");
            }
            cursor = categoryRepository.findById(cursor)
                    .map(c -> c.getParent() != null ? c.getParent().getId() : null)
                    .orElse(null);
        }
        return parent;
    }

    public static String toSlug(String input) {
        if (input == null) return "";
        String nonLatin = Pattern.compile("[^\\w-]").matcher(
                Normalizer.normalize(input, Normalizer.Form.NFD)
                        .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                        .replace('đ', 'd').replace('Đ', 'D')
        ).replaceAll("-");
        return nonLatin.toLowerCase(Locale.ENGLISH).replaceAll("-+", "-").replaceAll("^-|-$", "");
    }
}
