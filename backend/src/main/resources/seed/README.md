# Bộ dữ liệu sản phẩm đa dạng hóa + tích hợp Groq AI

Tài liệu hướng dẫn cho bộ dữ liệu mở rộng và các tính năng AI sinh nội dung.

---

## 1. Tổng quan

| Hạng mục | Khởi tạo (`DataSeeder`) | Đợt 1 (`seed_products_diverse.sql`) | Bộ 72 sản phẩm (`seed_products_72.sql`) |
|----------|-------------------------|-------------------------------------|-----------------------------------------|
| Danh mục | 5 | 10 | **10** |
| Sản phẩm | 14 | 36 | **72** |
| Biến thể SKU | 0 | 35 | **68** |
| Nhóm option cấu hình | 0 | 20 | **33** |
| Giá trị option | 0 | 39 | **74** |
| Thông số kỹ thuật | 0 | 45 | **92** |

File JSON tham chiếu toàn bộ 72 sản phẩm: `backend/src/main/resources/seed/products_dataset_72.json`.

---

## 2. Schema mới

### `product_options` — Nhóm lựa chọn cấu hình
| Cột | Kiểu | Ý nghĩa |
|------|-------|---------|
| `product_id` | BIGINT FK | Sản phẩm cha |
| `option_type` | VARCHAR(20) | `COLOR` / `MATERIAL` / `SIZE` / `STYLE` / `FINISH` / `FEATURE` |
| `name` | VARCHAR(80) | Tên hiển thị (vd: "Màu sắc") |
| `description` | VARCHAR(300) | Mô tả ngắn |
| `display_order` | INT | Thứ tự hiển thị |

### `product_option_values` — Giá trị cụ thể
| Cột | Kiểu | Ý nghĩa |
|------|-------|---------|
| `option_id` | BIGINT FK | Option cha |
| `name` | VARCHAR(120) | Tên giá trị (vd: "Nâu Cognac") |
| `swatch_hex` | VARCHAR(20) | Mã màu HEX cho UI swatch |
| `price_delta` | NUMERIC(12,2) | Chênh lệch giá so với giá gốc (có thể âm) |
| `image_url` | VARCHAR(500) | Ảnh của giá trị |

### `product_specifications` — Bảng thông số kỹ thuật
| Cột | Kiểu | Ý nghĩa |
|------|-------|---------|
| `product_id` | BIGINT FK | Sản phẩm cha |
| `spec_key` | VARCHAR(100) | Tên thông số (vd: "Đệm ngồi") |
| `spec_value` | VARCHAR(300) | Giá trị (vd: "Mút D40 nguyên khối") |
| `spec_group` | VARCHAR(60) | Nhóm (vd: "Vật liệu") |

---

## 3. Chạy seed SQL

```powershell
$env:PGPASSWORD='postgres'
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -h localhost -d phuquy_db `
  -v ON_ERROR_STOP=1 `
  -f "d:\Job\PhuQuy\backend\src\main\resources\seed\seed_products_diverse.sql"
```

Script là **idempotent** — chạy lại nhiều lần không tạo trùng dữ liệu.

---

## 4. API mới

### Đọc dữ liệu (public, không cần token)

```
GET  /api/v1/products/{id}/options
GET  /api/v1/products/{id}/specifications
GET  /api/v1/products/{id}/variants
```

### Ghi thủ công (role ADMIN)

```
POST   /api/v1/products/{id}/options
DELETE /api/v1/products/options/{optionId}
POST   /api/v1/products/{id}/specifications
DELETE /api/v1/products/specifications/{specId}
```

### Sinh nội dung bằng AI (role ADMIN)

```
POST /api/v1/products/{id}/ai/variants        -> sinh biến thể SKU
POST /api/v1/products/{id}/ai/options         -> sinh nhóm option cấu hình
POST /api/v1/products/{id}/ai/specifications  -> sinh bảng thông số
POST /api/v1/products/{id}/ai/description      -> tái sinh mô tả sản phẩm
POST /api/v1/products/{id}/ai/marketing        -> sinh nội dung landing page
```

Ví dụ:

```bash
# Tái sinh mô tả theo giọng văn LUXURY
curl -X POST http://localhost:8080/api/v1/products/1/ai/description \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{"tone": "LUXURY"}'

# Sinh 5 biến thể SKU
curl -X POST http://localhost:8080/api/v1/products/1/ai/variants \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{"variantCount": 5}'
```

### Giọng văn mô tả (`tone`)

| Giá trị | Mô tả |
|---------|-------|
| `STORY` | Kể chuyện cảm xúc, gợi hình dung không gian sống |
| `TECHNICAL` | Nhấn mạnh chất liệu, cấu trúc, thông số kỹ thuật |
| `LUXURY` | Sang trọng, nguồn gốc vật liệu, giá trị thời gian |
| `CONCISE` | Ngắn gọn tối đa 3 câu cho listing |
| `YOUNG` | Trẻ trung, bắt trend |

---

## 5. Cấu hình Groq AI

`.env` và `backend/.env`:

```bash
GROQ_API_KEY=gsk_...
GROQ_MODEL=openai/openai/gpt-oss-20b
```

`backend/src/main/resources/application.yml`:

```yaml
app:
  groq:
    api-key: "${GROQ_API_KEY:}"
    api-url: "https://api.groq.com/openai/v1/chat/completions"
    model: "${GROQ_MODEL:openai/openai/gpt-oss-20b}"
    chat-model: "${GROQ_CHAT_MODEL:openai/gpt-oss-20b}"
    vision-model: "${GROQ_VISION_MODEL:openai/gpt-oss-20b-preview}"
    content-model: "${GROQ_CONTENT_MODEL:openai/openai/gpt-oss-20b}"
    timeout-ms: "${GROQ_TIMEOUT_MS:60000}"
```

| Biến | Cấu hình | Dùng cho |
|------|----------|----------|
| `GROQ_MODEL` | `openai/openai/gpt-oss-20b` | Model chung (chat RAG) |
| `GROQ_CHAT_MODEL` | `openai/gpt-oss-20b` | Chat RAG |
| `GROQ_VISION_MODEL` | `openai/gpt-oss-20b-preview` | Phân tích ảnh |
| `GROQ_CONTENT_MODEL` | `openai/openai/gpt-oss-20b` | Sinh nội dung sản phẩm (JSON mode) |

---

## 6. File liên quan

### Backend
| File | Vai trò |
|------|---------|
| `entity/ProductOption.java` | Entity nhóm option |
| `entity/ProductOptionValue.java` | Entity giá trị option |
| `entity/ProductSpecification.java` | Entity thông số |
| `repository/ProductOptionRepository.java` | Truy vấn option |
| `repository/ProductOptionValueRepository.java` | Truy vấn giá trị |
| `repository/ProductSpecificationRepository.java` | Truy vấn thông số |
| `service/ProductContentService.java` | **Sinh nội dung bằng Groq AI** |
| `service/ProductCustomizationService.java` | Quản lý option / spec |
| `controller/ProductController.java` | Endpoint mới |
| `dto/request/ProductAiRequest.java` | DTO request AI |
| `dto/request/ProductOptionRequest.java` | DTO tạo option |
| `dto/request/ProductSpecificationRequest.java` | DTO tạo thông số |
| `dto/response/ProductOptionDTO.java` | DTO trả về option |
| `dto/response/ProductSpecificationDTO.java` | DTO trả về thông số |

### SQL
| File | Vai trò |
|------|---------|
| `resources/schema.sql` | DDL (đã thêm 3 bảng mới + index) |
| `resources/seed/seed_products_diverse.sql` | **Script seed dữ liệu đa dạng hóa** |

---

## 7. Cơ chế fallback

Khi Groq API lỗi / timeout / chưa cấu hình key:

| Chức năng | Hành vi |
|-----------|---------|
| Sinh biến thể | Trả về bảng màu chuẩn 6 màu theo danh mục |
| Sinh mô tả | Giữ nguyên mô tả hiện tại, `aiGenerated = false` |
| Sinh option / spec / marketing | Trả về danh sách rỗng, log cảnh báo |

Không có lỗi 500 — mọi API đều trả 200 với dữ liệu hợp lệ.

---

## 8. RAG tự động cập nhật

Khi tái sinh mô tả sản phẩm, `RagService.refreshProductEmbedding()` được gọi tự động để
đồng bộ vector embedding — chatbot Groq sẽ trả lời dựa trên nội dung mới ngay lập tức.
