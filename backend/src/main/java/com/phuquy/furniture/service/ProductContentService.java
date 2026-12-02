package com.phuquy.furniture.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.phuquy.furniture.entity.Category;
import com.phuquy.furniture.entity.Product;
import com.phuquy.furniture.entity.ProductOption;
import com.phuquy.furniture.entity.ProductOptionValue;
import com.phuquy.furniture.entity.ProductSpecification;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Service sinh nội dung đa dạng hóa sản phẩm bằng Groq AI.
 *
 * <p>Các khả năng chính:
 * <ul>
 *   <li>Sinh mô tả sản phẩm marketing theo nhiều giọng văn (kể chuyện, kỹ thuật, ngắn gọn)</li>
 *   <li>Sinh bộ biến thể SKU (màu sắc / chất liệu / kích thước) từ danh mục sản phẩm</li>
 *   <li>Sinh bảng thông số kỹ thuật chuẩn hoá cho sản phẩm</li>
 *   <li>Sinh nội dung marketing cho website (SEO title, meta description, bullet bán hàng)</li>
 * </ul>
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class ProductContentService {

    private final ObjectMapper objectMapper = new ObjectMapper();
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${app.groq.api-key:}")
    private String groqApiKey;

    @Value("${app.groq.api-url:https://api.groq.com/openai/v1/chat/completions}")
    private String groqApiUrl;

    @Value("${app.groq.content-model:openai/gpt-oss-20b}")
    private String groqModel;

    private boolean isGroqConfigured() {
        return groqApiKey != null && !groqApiKey.isBlank()
                && !groqApiKey.equalsIgnoreCase("your_groq_api_key_here");
    }

    // =====================================================================
    // 1. SINH MÔ TẢ SẢN PHẨM ĐA DẠNG
    // =====================================================================

    public enum DescriptionTone {
        STORY,        // Kể chuyện cảm xúc
        TECHNICAL,    // Thiên về kỹ thuật, thông số
        LUXURY,       // Sang trọng, khách sàng điệu
        CONCISE,      // Ngắn gọn cho listing
        YOUNG         // Trẻ trung, bắt trend
    }

    public record GeneratedDescription(
            String description,
            String seoTitle,
            String metaDescription,
            List<String> highlights,
            List<String> tags,
            boolean aiGenerated
    ) {
        public static GeneratedDescription fallback(String description) {
            return new GeneratedDescription(
                    description, null, null, List.of(), List.of(), false);
        }
    }

    /**
     * Sinh mô tả sản phẩm đa dạng theo giọng văn yêu cầu.
     */
    public GeneratedDescription generateDescription(Product product, DescriptionTone tone) {
        if (!isGroqConfigured()) {
            log.warn("Groq chưa cấu hình, trả về mô tả gốc cho sản phẩm {}", product.getId());
            return GeneratedDescription.fallback(product.getDescription());
        }

        String toneInstruction = switch (tone) {
            case STORY -> "Viết theo phong cách kể chuyện cảm xúc, gợi hình dung về không gian sống sau khi sản phẩm được đặt trong nhà. 3-4 đoạn.";
            case TECHNICAL -> "Viết thiên về kỹ thuật, nhấn mạnh chất liệu, cấu trúc khung, kích thước chính xác và công nghệ gia công. 3-4 đoạn.";
            case LUXURY -> "Viết theo giọng cao cấp, sang trọng, nhấn mạnh nguồn gốc vật liệu và giá trị thời gian của sản phẩm. 3-4 đoạn.";
            case CONCISE -> "Viết ngắn gọn súc tích, tối đa 3 câu, làm nổi bật lợi ích chính.";
            case YOUNG -> "Viết trẻ trung, gần gũi, nhấn mạnh trải nghiệm sống và cách sản phẩm thay đổi không gian. 2-3 đoạn.";
        };

        String prompt = """
                Bạn là copywriter chuyên nghiệp cho showroom nội thất cao cấp tại Việt Nam.

                Hãy viết nội dung cho sản phẩm dưới đây.

                TÊN SẢN PHẨM: %s
                DANH MỤC: %s
                CHẤT LIỆU: %s
                KÍCH THƯỚC: %s
                MÀU SẮC: %s
                GIÁ: %s đ
                MÔ TẢ HIỆN TẠI: %s

                YÊU CẦU VỀ GIỌNG VĂN: %s

                YÊU CẦU KỸ THUẬT:
                - Trả về JSON hợp lệ DUY NHẤT, không có markdown, không có code fence.
                - Cấu trúc: {"description": "...", "seoTitle": "...", "metaDescription": "...", "highlights": ["...", "..."], "tags": ["...", "..."]}
                - "description": mô tả bằng tiếng Việt, có dấu, 150-250 từ, tự nhiên cuốn hút.
                - "seoTitle": tối đa 60 ký tự, chứa tên sản phẩm và từ khóa chính.
                - "metaDescription": tối đa 155 ký tự, mô tả lợi ích + từ khóa.
                - "highlights": 4-5 gạch đầu dòng ngắn, mỗi gạch tối đa 80 ký tự.
                - "tags": 5-8 từ khóa ngắn, phân cách bằng dấu phẩy, dùng để gắn thẻ sản phẩm.
                - KHÔNG bịa đặt tính năng, thông số hoặc giá không có trong dữ liệu trên.
                - Viết tự nhiên như người viết thật, tránh từ ngữ rao mắng quá mức.
                """.formatted(
                product.getName(),
                product.getCategory() != null ? product.getCategory().getName() : "Nội thất",
                product.getMaterial() != null ? product.getMaterial() : "Chất liệu cao cấp",
                product.getDimensions() != null ? product.getDimensions() : "Tiêu chuẩn",
                product.getColor() != null ? product.getColor() : "Đa dạng",
                product.getDiscountPrice() != null ? product.getDiscountPrice().toPlainString()
                        : (product.getPrice() != null ? product.getPrice().toPlainString() : "0"),
                product.getDescription() != null ? product.getDescription() : "(chưa có)",
                toneInstruction
        );

        String raw = callGroq(prompt, 0.75, 2048);
        if (raw == null) {
            return GeneratedDescription.fallback(product.getDescription());
        }

        try {
            String json = extractJson(raw);
            JsonNode root = objectMapper.readTree(json);

            List<String> highlights = new ArrayList<>();
            if (root.path("highlights").isArray()) {
                root.path("highlights").forEach(n -> highlights.add(n.asText()));
            }
            List<String> tags = new ArrayList<>();
            if (root.path("tags").isArray()) {
                root.path("tags").forEach(n -> tags.add(n.asText()));
            } else if (root.hasNonNull("tags")) {
                for (String t : root.path("tags").asText().split(",")) {
                    if (!t.isBlank()) tags.add(t.trim());
                }
            }

            return new GeneratedDescription(
                    root.path("description").asText(product.getDescription()),
                    root.path("seoTitle").asText(null),
                    root.path("metaDescription").asText(null),
                    highlights,
                    tags,
                    true
            );
        } catch (Exception e) {
            log.warn("Không parse được JSON mô tả sản phẩm {}: {}", product.getId(), e.getMessage());
            return GeneratedDescription.fallback(product.getDescription());
        }
    }

    // =====================================================================
    // 2. SINH BỘ BIẾN THỂ SKU
    // =====================================================================

    public record GeneratedVariant(
            String colorName,
            String swatchHex,
            String materialName,
            String dimensions,
            BigDecimal price,
            BigDecimal discountPrice,
            Integer stockQuantity
    ) {}

    public record GeneratedOptionGroup(
            ProductOption.OptionType optionType,
            String name,
            String description,
            List<GeneratedOptionValue> values
    ) {}

    public record GeneratedOptionValue(
            String name,
            String swatchHex,
            BigDecimal priceDelta
    ) {}

    /**
     * Sinh bộ biến thể SKU cho sản phẩm dựa trên danh mục và chất liệu hiện có.
     */
    public List<GeneratedVariant> generateVariants(Product product, Category category, int variantCount) {
        if (!isGroqConfigured()) {
            return buildDeterministicVariants(product, variantCount);
        }

        String prompt = """
                Bạn là chuyên gia thiết kế bảng màu và chất liệu cho showroom nội thất cao cấp Việt Nam.

                Sản phẩm: %s
                Danh mục: %s
                Chất liệu chính: %s
                Màu sắc hiện tại: %s
                Kích thước hiện tại: %s
                Giá gốc: %s đ
                Khoảng giá cho biến thể: %s đ

                Hãy đề xuất %d biến thể SKU thực tế của sản phẩm này.

                YÊU CẦU:
                - Trả về JSON hợp lệ DUY NHẤT, không markdown.
                - Cấu trúc: {"variants": [{"colorName": "...", "swatchHex": "#RRGGBB", "materialName": "...", "dimensions": "...", "price": 0, "discountPrice": 0, "stockQuantity": 0}]}
                - "swatchHex": mã màu HEX thực tế phù hợp với màu sắc, KHÔNG dùng màu giả.
                - "price": giá biến thể, số nguyên (đơn vị đồng). Cao hơn cho chất liệu/variant cao cấp hơn.
                - "discountPrice": giá khuyến mãi, nhỏ hơn price, KHÔNG quá thấp (ít nhất 88%% price).
                - "stockQuantity": số lượng tồn kho nguyên dương, 3-25.
                - Tên màu tiếng Việt tự nhiên (vd: "Nâu Cognac", "Xám tro", "Be cát").
                - "materialName": chất liệu cụ thể của biến thể.
                - "dimensions": kích thước dạng "280cm x 170cm x 85cm".
                - Mỗi biến thể phải khác biệt rõ về màu sắc hoặc chất liệu.
                """.formatted(
                product.getName(),
                category != null ? category.getName() : "Nội thất",
                product.getMaterial() != null ? product.getMaterial() : "Chất liệu cao cấp",
                product.getColor() != null ? product.getColor() : "Đa dạng",
                product.getDimensions() != null ? product.getDimensions() : "Tiêu chuẩn",
                product.getPrice() != null ? product.getPrice().toPlainString() : "0",
                product.getPrice() != null ? product.getPrice().multiply(new BigDecimal("1.25")).toPlainString() : "0",
                variantCount
        );

        String raw = callGroq(prompt, 0.9, 2048);
        if (raw == null) {
            return buildDeterministicVariants(product, variantCount);
        }

        try {
            JsonNode root = objectMapper.readTree(extractJson(raw));
            List<GeneratedVariant> variants = new ArrayList<>();
            if (root.path("variants").isArray()) {
                for (JsonNode n : root.path("variants")) {
                    variants.add(new GeneratedVariant(
                            n.path("colorName").asText(),
                            n.path("swatchHex").asText(null),
                            n.path("materialName").asText(null),
                            n.path("dimensions").asText(null),
                            decimalOf(n.path("price")),
                            decimalOf(n.path("discountPrice")),
                            n.path("stockQuantity").asInt(10)
                    ));
                }
            }
            return variants.isEmpty() ? buildDeterministicVariants(product, variantCount) : variants;
        } catch (Exception e) {
            log.warn("Không parse được JSON biến thể sản phẩm {}: {}", product.getId(), e.getMessage());
            return buildDeterministicVariants(product, variantCount);
        }
    }

    /**
     * Sinh các nhóm option (Màu sắc / Chất liệu / Kích thước) từ danh mục.
     */
    public List<GeneratedOptionGroup> generateOptionGroups(Category category) {
        if (!isGroqConfigured()) {
            return List.of();
        }

        String prompt = """
                Bạn là chuyên gia về nội thất. Hãy tạo bộ lựa chọn cấu hình (options) cho danh mục sản phẩm sau:

                DANH MỤC: %s
                MÔ TẢ: %s

                Cần 3 nhóm option: COLOR (Màu sắc), MATERIAL (Chất liệu), SIZE (Kích thước).
                Mỗi nhóm có 4-6 giá trị phù hợp thực tế với danh mục này.

                YÊU CẦU:
                - Trả về JSON hợp lệ DUY NHẤT, không markdown.
                - Cấu trúc: {"options": [{"optionType": "COLOR", "name": "Màu sắc", "description": "...", "values": [{"name": "Nâu Cognac", "swatchHex": "#8B5E3C", "priceDelta": 0}]}]}
                - "optionType" chỉ dùng: COLOR, MATERIAL, SIZE, STYLE, FINISH.
                - "swatchHex": HEX thực tế, chỉ đặt cho COLOR. Với MATERIAL/SIZE để null.
                - "priceDelta": chênh lệch giá so với giá gốc (0 = không đổi). Số nguyên.
                - Tên tiếng Việt tự nhiên, dùng cho khách hàng Việt Nam.
                - Giá trị phải đúng với thực tế ngành nội thất, không bịa đặt.
                """.formatted(
                category != null ? category.getName() : "Nội thất",
                category != null && category.getDescription() != null ? category.getDescription() : ""
        );

        String raw = callGroq(prompt, 0.85, 2048);
        if (raw == null) {
            return List.of();
        }

        try {
            JsonNode root = objectMapper.readTree(extractJson(raw));
            List<GeneratedOptionGroup> groups = new ArrayList<>();
            if (root.path("options").isArray()) {
                for (JsonNode n : root.path("options")) {
                    List<GeneratedOptionValue> values = new ArrayList<>();
                    if (n.path("values").isArray()) {
                        for (JsonNode v : n.path("values")) {
                            values.add(new GeneratedOptionValue(
                                    v.path("name").asText(),
                                    v.path("swatchHex").isNull() ? null : v.path("swatchHex").asText(null),
                                    decimalOf(v.path("priceDelta"))
                            ));
                        }
                    }
                    ProductOption.OptionType type;
                    try {
                        type = ProductOption.OptionType.valueOf(n.path("optionType").asText("COLOR"));
                    } catch (IllegalArgumentException e) {
                        continue;
                    }
                    groups.add(new GeneratedOptionGroup(
                            type,
                            n.path("name").asText(),
                            n.path("description").asText(null),
                            values));
                }
            }
            return groups;
        } catch (Exception e) {
            log.warn("Không parse được JSON option groups cho danh mục {}: {}",
                    category != null ? category.getId() : null, e.getMessage());
            return List.of();
        }
    }

    // =====================================================================
    // 3. SINH THÔNG SỐ KỸ THUẬT
    // =====================================================================

    public record GeneratedSpec(String specKey, String specValue, String specGroup) {}

    public List<GeneratedSpec> generateSpecifications(Product product) {
        if (!isGroqConfigured()) {
            return List.of();
        }

        String prompt = """
                Bạn là kỹ sư nội thất. Hãy lập bảng thông số kỹ thuật chuẩn cho sản phẩm:

                TÊN: %s
                DANH MỤC: %s
                CHẤT LIỆU: %s
                KÍCH THƯỚC: %s
                MÀU SẮC: %s
                KHỐI LƯỢNG: %s kg

                Tạo 8-12 thông số, gom theo nhóm. Các nhóm nên gồm: "Kích thước", "Vật liệu", "Cấu trúc", "Bảo hành".

                YÊU CẦU:
                - Trả về JSON hợp lệ DUY NHẤT, không markdown.
                - Cấu trúc: {"specs": [{"specKey": "...", "specValue": "...", "specGroup": "..."}]}
                - "specKey" là tên thông số (vd: "Khung", "Đệm ngồi", "Chân sản phẩm").
                - "specValue" là giá trị cụ thể (vd: "Gỗ sồi tự nhiên sấy kiln", "Mút D40").
                - "specGroup" là nhóm hiển thị.
                - Dùng đúng các số liệu đã cho ở trên cho kích thước và khối lượng, KHÔNG bịa.
                - Các thông số còn lại dựa trên thực tế sản phẩm cùng loại.
                """.formatted(
                product.getName(),
                product.getCategory() != null ? product.getCategory().getName() : "Nội thất",
                product.getMaterial() != null ? product.getMaterial() : "Nội thất cao cấp",
                product.getDimensions() != null ? product.getDimensions() : "Theo thiết kế",
                product.getColor() != null ? product.getColor() : "Đa dạng",
                product.getWeight() != null ? String.valueOf(product.getWeight()) : "Không xác định"
        );

        String raw = callGroq(prompt, 0.6, 2048);
        if (raw == null) {
            return List.of();
        }

        try {
            JsonNode root = objectMapper.readTree(extractJson(raw));
            List<GeneratedSpec> specs = new ArrayList<>();
            if (root.path("specs").isArray()) {
                for (JsonNode n : root.path("specs")) {
                    specs.add(new GeneratedSpec(
                            n.path("specKey").asText(),
                            n.path("specValue").asText(),
                            n.path("specGroup").asText("Thông số")));
                }
            }
            return specs;
        } catch (Exception e) {
            log.warn("Không parse được JSON specs cho sản phẩm {}: {}", product.getId(), e.getMessage());
            return List.of();
        }
    }

    // =====================================================================
    // 4. NỘI DUNG MARKETING
    // =====================================================================

    public record MarketingContent(
            String heroHeadline,
            String heroSubheadline,
            String storyParagraph,
            String careInstruction,
            List<String> sellingPoints,
            boolean aiGenerated
    ) {}

    public MarketingContent generateMarketing(Product product, Category category) {
        if (!isGroqConfigured()) {
            return new MarketingContent(null, null, null, null, List.of(), false);
        }

        String prompt = """
                Bạn là chuyên gia content marketing ngành nội thất cao cấp Việt Nam.

                Sản phẩm: %s
                Danh mục: %s
                Chất liệu: %s
                Giá: %s đ

                Viết bộ nội dung marketing cho landing page sản phẩm này.

                YÊU CẦU:
                - Trả về JSON hợp lệ DUY NHẤT, không markdown.
                - Cấu trúc: {"heroHeadline": "...", "heroSubheadline": "...", "storyParagraph": "...", "careInstruction": "...", "sellingPoints": ["...", "..."]}
                - "heroHeadline": tối đa 60 ký tự, mạnh mẽ, gợi cảm xúc.
                - "heroSubheadline": tối đa 120 ký tự, bổ sung thông tin giá trị.
                - "storyParagraph": 100-150 từ, kể chuyện về sản phẩm.
                - "careInstruction": hướng dẫn bảo quản cụ thể, 2-3 câu, dùng đúng vật liệu.
                - "sellingPoints": 4-5 điểm bán hàng ngắn gọn.
                - Không bịa giá trị hoặc thông số không có.
                """.formatted(
                product.getName(),
                category != null ? category.getName() : "Nội thất",
                product.getMaterial() != null ? product.getMaterial() : "Chất liệu cao cấp",
                product.getDiscountPrice() != null ? product.getDiscountPrice().toPlainString()
                        : (product.getPrice() != null ? product.getPrice().toPlainString() : "0")
        );

        String raw = callGroq(prompt, 0.8, 2048);
        if (raw == null) {
            return new MarketingContent(null, null, null, null, List.of(), false);
        }

        try {
            JsonNode root = objectMapper.readTree(extractJson(raw));
            List<String> points = new ArrayList<>();
            if (root.path("sellingPoints").isArray()) {
                root.path("sellingPoints").forEach(n -> points.add(n.asText()));
            }
            return new MarketingContent(
                    root.path("heroHeadline").asText(null),
                    root.path("heroSubheadline").asText(null),
                    root.path("storyParagraph").asText(null),
                    root.path("careInstruction").asText(null),
                    points,
                    true
            );
        } catch (Exception e) {
            log.warn("Không parse được JSON marketing cho sản phẩm {}: {}", product.getId(), e.getMessage());
            return new MarketingContent(null, null, null, null, List.of(), false);
        }
    }

    // =====================================================================
    // HELPER
    // =====================================================================

    /**
     * Gọi Groq chat completions và trả về nội dung text.
     *
     * <p>Có 2 chế độ:
     * <ol>
     *   <li>JSON mode: yêu cầu model trả JSON hợp lệ ({@code response_format})</li>
     *   <li>Fallback: gọi lại không kèm {@code response_format} nếu model từ chối
     *       (thường do reasoning model dùng hết token trước khi xuất JSON)</li>
     * </ol>
     */
    private String callGroq(String prompt, double temperature, int maxTokens) {
        if (!isGroqConfigured()) return null;

        String content = callGroqInternal(prompt, temperature, maxTokens, true);
        if (content == null) {
            log.warn("Groq JSON mode thất bại, thử lại không dùng response_format...");
            content = callGroqInternal(prompt, temperature, maxTokens * 2, false);
        }
        return content;
    }

    private String callGroqInternal(String prompt, double temperature, int maxTokens, boolean useJsonMode) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.setBearerAuth(groqApiKey);

            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("model", groqModel);
            requestBody.put("messages", List.of(Map.of("role", "user", "content", prompt)));
            requestBody.put("temperature", temperature);
            requestBody.put("max_tokens", maxTokens);
            if (useJsonMode) {
                requestBody.put("response_format", Map.of("type", "json_object"));
            }

            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(requestBody, headers);
            ResponseEntity<String> response = restTemplate.postForEntity(groqApiUrl, entity, String.class);

            if (response.getStatusCode().is2xxSuccessful() && response.getBody() != null) {
                JsonNode root = objectMapper.readTree(response.getBody());
                JsonNode choices = root.path("choices");
                if (choices.isArray() && choices.size() > 0) {
                    String content = choices.get(0).path("message").path("content").asText();
                    return content != null && !content.isBlank() ? content : null;
                }
            }
        } catch (Exception e) {
            log.error("Groq API call failed cho ProductContentService: {}", e.getMessage());
        }
        return null;
    }

    /**
     * Bóc tách JSON từ phản hồi Groq (có thể bọc trong ```json ... ``` hoặc có text thừa).
     */
    private String extractJson(String raw) {
        if (raw == null) return "{}";
        String text = raw.trim();

        // Bỏ code fence nếu có
        if (text.startsWith("```")) {
            text = text.replaceFirst("^```[a-zA-Z]*\\s*", "");
            text = text.replaceFirst("\\s*```$", "");
        }

        // Tìm đoạn bắt đầu bằng { và kết thúc bằng }
        int start = text.indexOf('{');
        int end = text.lastIndexOf('}');
        if (start >= 0 && end > start) {
            return text.substring(start, end + 1);
        }
        return text;
    }

    private BigDecimal decimalOf(JsonNode node) {
        if (node == null || node.isNull() || node.isMissingNode()) return null;
        if (node.isNumber()) return node.decimalValue();
        try {
            return new BigDecimal(node.asText().replaceAll("[^0-9.\\-]", ""));
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Sinh biến thể dự phòng khi AI không khả dụng - dùng bảng màu chuẩn theo danh mục.
     */
    private List<GeneratedVariant> buildDeterministicVariants(Product product, int count) {
        String[][] palette = {
                {"Nâu Cognac", "#8B5E3C"},
                {"Xám tro", "#9E9E9E"},
                {"Be cát", "#D9C7B0"},
                {"Đen mờ", "#2C2C2C"},
                {"Nâu sồi", "#A0785A"},
                {"Xám khói", "#6B6B6B"}
        };
        List<GeneratedVariant> variants = new ArrayList<>();
        BigDecimal base = product.getPrice() != null ? product.getPrice() : new BigDecimal("10000000");

        for (int i = 0; i < Math.min(count, palette.length); i++) {
            BigDecimal price = base.multiply(new BigDecimal("1.0").add(new BigDecimal(i).multiply(new BigDecimal("0.08"))));
            BigDecimal discount = price.multiply(new BigDecimal("0.92"));
            variants.add(new GeneratedVariant(
                    palette[i][0],
                    palette[i][1],
                    product.getMaterial(),
                    product.getDimensions(),
                    price.setScale(0, java.math.RoundingMode.HALF_UP),
                    discount.setScale(0, java.math.RoundingMode.HALF_UP),
                    8 + i * 2
            ));
        }
        return variants;
    }
}
