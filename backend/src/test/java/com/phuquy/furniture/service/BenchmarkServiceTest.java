package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.Category;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.repository.ProductOptionRepository;
import com.phuquy.furniture.repository.ProductOptionValueRepository;
import com.phuquy.furniture.repository.ProductRepository;
import com.phuquy.furniture.repository.ProductSpecificationRepository;
import com.phuquy.furniture.repository.ProductVariantRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class BenchmarkServiceTest {

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductOptionRepository productOptionRepository;

    @Mock
    private ProductOptionValueRepository productOptionValueRepository;

    @Mock
    private ProductSpecificationRepository productSpecificationRepository;

    @Mock
    private ProductVariantRepository productVariantRepository;

    private BenchmarkService benchmarkService;

    @BeforeEach
    void setUp() {
        RagService ragService = new RagService(
                productRepository,
                productOptionRepository,
                productOptionValueRepository,
                productSpecificationRepository,
                productVariantRepository);
        benchmarkService = new BenchmarkService(productRepository, ragService);

        Category catSofa = Category.builder().id(1L).name("Sofa").build();
        Category catDining = Category.builder().id(2L).name("Bàn Ăn").build();
        Category catBed = Category.builder().id(3L).name("Giường Ngủ").build();
        Category catDesk = Category.builder().id(4L).name("Bàn Làm Việc").build();
        Category catShelf = Category.builder().id(5L).name("Kệ Trang Trí").build();

        List<Product> products = List.of(
                Product.builder().id(1L).name("Sofa da bò Ý phòng khách").category(catSofa)
                        .material("Da bò Ý").price(new BigDecimal("28000000")).isActive(true).build(),
                Product.builder().id(2L).name("Bàn ăn gỗ óc chó 6 ghế").category(catDining)
                        .material("Gỗ óc chó").price(new BigDecimal("19000000")).isActive(true).build(),
                Product.builder().id(3L).name("Giường ngủ hiện đại bọc nệm").category(catBed)
                        .material("Nỉ bọc nệm").price(new BigDecimal("14000000")).isActive(true).build(),
                Product.builder().id(4L).name("Bàn làm việc thông minh nâng hạ").category(catDesk)
                        .material("Gỗ công nghiệp").price(new BigDecimal("8500000")).isActive(true).build(),
                Product.builder().id(5L).name("Kệ sách tủ trang trí phòng khách").category(catShelf)
                        .material("Gỗ sồi").price(new BigDecimal("6500000")).isActive(true).build()
        );

        when(productRepository.findByIsActiveTrue()).thenReturn(products);
    }

    @Test
    void evaluateRetrievalQuality_ReturnsThreeAlgorithmsWithValidMetrics() {
        BenchmarkService.RagEvaluationResponse response = benchmarkService.evaluateRetrievalQuality(4);

        assertNotNull(response);
        assertEquals(4, response.getTopK());
        assertEquals(5, response.getTotalTestQueries());
        assertEquals(3, response.getMetrics().size());

        for (BenchmarkService.RetrievalQualityMetric metric : response.getMetrics()) {
            assertNotNull(metric.getAlgorithm());
            assertTrue(metric.getPrecisionAtK() >= 0.0 && metric.getPrecisionAtK() <= 1.0);
            assertTrue(metric.getRecallAtK() >= 0.0 && metric.getRecallAtK() <= 1.0);
            assertTrue(metric.getMrr() >= 0.0 && metric.getMrr() <= 1.0);
        }

        BenchmarkService.RetrievalQualityMetric hybrid = response.getMetrics().stream()
                .filter(m -> m.getAlgorithm().contains("Hybrid RRF"))
                .findFirst()
                .orElseThrow();
        assertTrue(hybrid.getRecallAtK() > 0.5);
        assertTrue(hybrid.getMrr() > 0.5);
    }

    @Test
    void compareRetrievalMethods_ReturnsRankedProductsForAllAlgorithms() {
        BenchmarkService.BenchmarkComparisonResponse comparison =
                benchmarkService.compareRetrievalMethods("sofa da bò ý", 3);

        assertNotNull(comparison);
        assertEquals("sofa da bò ý", comparison.getQuery());
        assertFalse(comparison.getBm25KeywordSearch().getRankedProducts().isEmpty());
        assertFalse(comparison.getVectorCosineSearch().getRankedProducts().isEmpty());
        assertFalse(comparison.getHybridRrfSearch().getRankedProducts().isEmpty());
    }
}
