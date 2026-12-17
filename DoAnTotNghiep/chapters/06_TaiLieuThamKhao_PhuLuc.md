# TÀI LIỆU THAM KHẢO VÀ PHỤ LỤC

---

## TÀI LIỆU THAM KHẢO

[1] Oracle Corporation, *Java Platform, Standard Edition 17 Documentation*, Oracle, 2021. [Trực tuyến]. Available: https://docs.oracle.com/en/java/javase/17/.

[2] VMware Tanzu / Broadcom, *Spring Boot Reference Documentation (Version 3.3.4) & Spring Security Reference*, Spring.io, 2024. [Trực tuyến]. Available: https://docs.spring.io/spring-boot/index.html.

[3] The PostgreSQL Global Development Group, *PostgreSQL 16 Documentation: Concurrency Control & Explicit Locking*, PostgreSQL.org, 2023. [Trực tuyến]. Available: https://www.postgresql.org/docs/16/explicit-locking.html.

[4] Meta Platforms, Inc., *React Documentation (v18)* & Evan You, *Vite Guide*, 2024. [Trực tuyến]. Available: https://react.dev/ và https://vite.dev/guide/.

[5] R. Cabello (mrdoob) et al., *Three.js Documentation: GLTFLoader, DRACOLoader, RGBELoader & MeshPhysicalMaterial*, Threejs.org, 2024. [Trực tuyến]. Available: https://threejs.org/docs/.

[6] M. Jones, J. Bradley, và N. Sakimura, *RFC 7519: JSON Web Token (JWT)*, IETF, 2015; kèm tài liệu thư viện JJWT (`io.jsonwebtoken:jjwt`, v0.12.6). [Trực tuyến]. Available: https://datatracker.ietf.org/doc/html/rfc7519.

[7] S. Robertson và H. Zaragoza, “The Probabilistic Relevance Framework: BM25 and Beyond,” *Foundations and Trends in Information Retrieval*, vol. 3, no. 4, pp. 333–389, 2009.

[8] G. V. Cormack, C. L. A. Clarke, và S. Buettcher, “Reciprocal Rank Fusion outperforms Condorcet and individual Rank Learning Methods,” trong *Proceedings of the 32nd International ACM SIGIR Conference*, Boston, MA, 2009, pp. 758–759.

[9] Công ty Cổ phần Giải pháp Thanh toán Việt Nam (VNPAY), *Tài liệu kỹ thuật tích hợp Cổng thanh toán VNPAY (Phiên bản 2.1.0)*, VNPAY Sandbox. [Trực tuyến]. Available: https://sandbox.vnpayment.vn/apis/docs/thanh-toan-pay/pay.html.

[10] Groq Inc., *GroqCloud API Documentation: Chat Completions, Streaming & Vision*, Console.Groq.com, 2024. [Trực tuyến]. Available: https://console.groq.com/docs/overview.

---

## PHỤ LỤC A. TỪ ĐIỂN DỮ LIỆU CHI TIẾT (26 BẢNG POSTGRESQL)

Toàn bộ cấu trúc cột dưới đây được trích xuất trực tiếp từ 26 lớp `@Entity` trong `backend/src/main/java/com/phuquy/furniture/entity/`.

### A.1. Nhóm Người dùng, Bảo mật & Kiểm toán (4 bảng)

*Bảng A. 1: Bảng `roles` (Vai trò phân quyền RBAC)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK`, `AUTO_INCREMENT` | Khóa chính vai trò |
| `name` | `VARCHAR(50)` | `NOT NULL`, `UNIQUE` | Tên vai trò (`ROLE_CUSTOMER`, `ROLE_STAFF`, `ROLE_WAREHOUSE`, `ROLE_ACCOUNTANT`, `ROLE_ADMIN`) |

*Bảng A. 2: Bảng `users` (Người dùng hệ thống)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính người dùng |
| `email` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` | Địa chỉ email đăng nhập |
| `password` | `VARCHAR(255)` | `NOT NULL` | Mật khẩu đã băm BCrypt |
| `full_name` | `VARCHAR(100)` | `NOT NULL` | Họ và tên hiển thị |
| `phone` | `VARCHAR(20)` | `NULL` | Số điện thoại liên hệ |
| `address` | `VARCHAR(255)` | `NULL` | Địa chỉ giao hàng mặc định |
| `avatar_url` | `VARCHAR(500)` | `NULL` | Đường dẫn ảnh đại diện |
| `status` | `VARCHAR(20)` | `NOT NULL` | Trạng thái (`ACTIVE`, `BLOCKED`) |
| `role_id` | `BIGINT` | `FK -> roles.id`, `NN` | Khóa ngoại vai trò |
| `created_at` / `updated_at` | `TIMESTAMP` | Auditing | Thời điểm tạo và cập nhật gần nhất |

*Bảng A. 3: Bảng `password_reset_tokens` (Mã OTP đặt lại mật khẩu)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính mã OTP |
| `email` | `VARCHAR(100)` | `NOT NULL` | Email yêu cầu đặt lại mật khẩu |
| `otp_code` | `VARCHAR(10)` | `NOT NULL` | Mã OTP 6 chữ số |
| `expires_at` | `TIMESTAMP` | `NOT NULL` | Thời điểm hết hạn (15 phút) |
| `used` | `BOOLEAN` | `NOT NULL` | Cờ đánh dấu đã sử dụng |

*Bảng A. 4: Bảng `audit_logs` (Nhật ký kiểm toán thao tác)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính nhật ký |
| `actor_email` | `VARCHAR(120)` | `NOT NULL` | Email tác nhân thực hiện (hoặc `system`) |
| `action` | `VARCHAR(80)` | `NOT NULL` | Hành động (`UPDATE_ORDER_STATUS`, `CREATE_PRODUCT`...) |
| `entity_type` | `VARCHAR(60)` | `NOT NULL` | Loại đối tượng (`ORDER`, `PRODUCT`, `PAYMENT`, `USER`, `VOUCHER`...) |
| `entity_id` | `VARCHAR(64)` | `NULL` | Định danh đối tượng tác động |
| `details` | `TEXT` | `NULL` | Mô tả chi tiết thay đổi |
| `created_at` | `TIMESTAMP` | Auditing | Thời điểm ghi nhận |

### A.2. Nhóm Danh mục, Sản phẩm đa biến thể & Tùy chọn 3D (6 bảng)

*Bảng A. 5: Bảng `categories` (Danh mục sản phẩm)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính danh mục |
| `name` | `VARCHAR(100)` | `NOT NULL` | Tên danh mục |
| `slug` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` | Đường dẫn SEO |
| `description` | `TEXT` | `NULL` | Mô tả danh mục |
| `image_url` | `VARCHAR(500)` | `NULL` | Ảnh đại diện |
| `display_order` | `INTEGER` | Default `0` | Thứ tự sắp xếp |
| `created_at` / `updated_at` | `TIMESTAMP` | Auditing | Thời điểm tạo và cập nhật |

*Bảng A. 6: Bảng `products` (Sản phẩm nội thất & Thông số 3D/Vector)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính sản phẩm |
| `category_id` | `BIGINT` | `FK -> categories.id`, `NN` | Khóa ngoại danh mục |
| `name` | `VARCHAR(255)` | `NOT NULL` | Tên sản phẩm |
| `slug` | `VARCHAR(255)` | `NOT NULL`, `UNIQUE` | Slug định danh duy nhất |
| `description` | `TEXT` | `NULL` | Mô tả chi tiết (dùng cho UI và BM25) |
| `price` / `discount_price` | `NUMERIC(12,2)` | `price NN` | Giá gốc và giá khuyến mãi (VNĐ) |
| `stock_quantity` | `INTEGER` | `NOT NULL` | Số lượng tồn kho gốc |
| `material` / `dimensions` / `color` | `VARCHAR` | `NULL` | Chất liệu, chuỗi kích thước, màu mặc định |
| `width_cm` / `height_cm` / `depth_cm` | `DOUBLE` | `NULL` | Kích thước thực (cm) dựng không gian 3D |
| `model_3d_url` | `VARCHAR(500)` | `NULL` | Đường dẫn mô hình `.glb`/`.gltf` |
| `room_placement_role` | `VARCHAR(30)` | `NULL` | Vai trò đặt đồ trong `RoomLayoutService` |
| `weight` | `DOUBLE` | `NULL` | Trọng lượng sản phẩm |
| `thumbnail` / `images` | `VARCHAR(500)` / `TEXT` | `NULL` | Ảnh đại diện và danh sách ảnh gallery |
| `is_featured` / `is_active` | `BOOLEAN` | Default `false`/`true` | Cờ nổi bật và trạng thái hiển thị |
| `embedding` | `TEXT` | `NULL` | Chuỗi vector dense 128 chiều chuẩn hóa L2 |
| `created_at` / `updated_at` | `TIMESTAMP` | Auditing | Dấu thời gian |

*Bảng A. 7: Bảng `product_variants` (Biến thể SKU)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính biến thể |
| `product_id` | `BIGINT` | `FK -> products.id`, `NN` | Sản phẩm cha |
| `sku` | `VARCHAR(64)` | `NOT NULL`, `UNIQUE` | Mã SKU biến thể duy nhất |
| `color_name` | `VARCHAR(80)` | `NOT NULL` | Tên màu biến thể |
| `material_name` / `dimensions` | `VARCHAR` | `NULL` | Chất liệu và kích thước riêng |
| `price` / `discount_price` | `NUMERIC(12,2)` | `price NN` | Giá riêng theo SKU |
| `stock_quantity` | `INTEGER` | `NOT NULL` | Tồn kho riêng theo SKU |
| `image_url` | `VARCHAR(500)` | `NULL` | Ảnh biến thể |
| `is_active` | `BOOLEAN` | `NOT NULL` | Trạng thái hoạt động |

*Bảng A. 8: Bảng `product_options` (Nhóm tùy chọn cấu hình)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính nhóm tùy chọn |
| `product_id` | `BIGINT` | `FK -> products.id`, `NN` | Khóa ngoại sản phẩm |
| `option_type` | `VARCHAR(20)` | `NOT NULL` | Loại (`COLOR`, `MATERIAL`, `SIZE`, `STYLE`, `FINISH`, `FEATURE`) |
| `name` / `description` | `VARCHAR(80/300)` | `name NN` | Tên và mô tả nhóm |
| `display_order` / `is_active` | `INT` / `BOOLEAN` | `NOT NULL` | Thứ tự và cờ kích hoạt |

*Bảng A. 9: Bảng `product_option_values` (Giá trị chi tiết nhóm tùy chọn)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính giá trị tùy chọn |
| `option_id` | `BIGINT` | `FK -> product_options.id`, `NN` | Khóa ngoại nhóm tùy chọn |
| `name` | `VARCHAR(120)` | `NOT NULL` | Tên lựa chọn (ví dụ: Nâu da bò Ý) |
| `swatch_hex` | `VARCHAR(20)` | `NULL` | Mã màu hiển thị ô chọn (`#...`) |
| `image_url` | `VARCHAR(500)` | `NULL` | Ảnh minh họa chất liệu |
| `price_delta` | `NUMERIC(12,2)` | `NULL` | Chênh lệch giá cộng thêm |
| `display_order` / `is_active` | `INT` / `BOOLEAN` | `NOT NULL` | Thứ tự và trạng thái |

*Bảng A. 10: Bảng `product_specifications` (Thông số kỹ thuật sản phẩm)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính thông số |
| `product_id` | `BIGINT` | `FK -> products.id`, `NN` | Khóa ngoại sản phẩm |
| `spec_key` / `spec_value` | `VARCHAR(100/300)` | `NOT NULL` | Tên thông số và giá trị kỹ thuật |
| `spec_group` | `VARCHAR(60)` | `NULL` | Nhóm phân loại thông số |
| `display_order` | `INTEGER` | `NOT NULL` | Thứ tự hiển thị |

### A.3. Nhóm Giỏ hàng, Đơn hàng, Thanh toán & Hậu mãi (11 bảng)

*Bảng A. 11: Bảng `carts` và Bảng A. 12: Bảng `cart_items` (Giỏ hàng)*

| Bảng | Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|---|
| `carts` | `id`, `user_id`, `created_at`, `updated_at` | `BIGINT`, `TIMESTAMP` | `id PK`, `user_id FK UQ` | Giỏ hàng 1-1 theo người dùng |
| `cart_items` | `id`, `cart_id`, `product_id`, `variant_id`, `quantity`, `price` | `BIGINT`, `INT`, `NUM(12,2)` | `id PK`, `cart_id/product_id FK NN`, `variant_id FK` | Dòng hàng trong giỏ gắn tùy chọn SKU |

*Bảng A. 13: Bảng `orders` (Đơn hàng, VAT, Vận đơn)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính đơn hàng |
| `order_code` | `VARCHAR(64)` | `NOT NULL`, `UNIQUE` | Mã đơn (`PQ-yyMMddHHmm-XXXX`) |
| `user_id` | `BIGINT` | `FK -> users.id` | Khách hàng đặt đơn |
| `total_amount` / `discount_amount` / `shipping_fee` | `NUMERIC(12,2)` | `total NN` | Tổng thanh toán, tiền giảm voucher, phí giao hàng |
| `voucher_code` | `VARCHAR(32)` | `NULL` | Mã giảm giá đã áp dụng |
| `status` | `VARCHAR(30)` | `NOT NULL` | `PENDING`, `CONFIRMED`, `SHIPPING`, `COMPLETED`, `CANCELLED` |
| `payment_method` / `payment_status` | `VARCHAR(30)` | `NOT NULL` | `COD/BANKING/MOMO/VNPAY/INSTALLMENT` & `UNPAID/PAID` |
| `recipient_name` / `recipient_phone` / `shipping_address` | `VARCHAR` | `NOT NULL` | Thông tin người nhận |
| `note` | `TEXT` | `NULL` | Ghi chú đơn và nhật ký lý do hủy |
| `company_name` / `tax_code` / `invoice_email` | `VARCHAR` | `NULL` | Thông tin xuất hóa đơn VAT điện tử |
| `installment_months` | `INTEGER` | Default `0` | Số tháng trả góp 0% (`0`, `3`, `6`, `12`) |
| `shipping_carrier` / `tracking_code` | `VARCHAR(80/64)` | `NULL` | Đơn vị vận chuyển và mã vận đơn (`VD-...`) |
| `confirmed_at` / `shipped_at` / `completed_at` / `created_at` / `updated_at` | `TIMESTAMP` | `NULL`/Auditing | Các mốc thời gian cho timeline 4 bước |

*Bảng A. 14: Bảng `order_items` (Chi tiết đơn hàng snapshot)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính dòng đơn |
| `order_id` / `product_id` / `variant_id` | `BIGINT` | `order_id FK NN` | Liên kết đơn, sản phẩm và ID biến thể |
| `variant_label` / `product_name` / `product_thumbnail` | `VARCHAR` | `name NN` | Nhãn biến thể, tên và ảnh lưu cứng lúc mua |
| `quantity` / `unit_price` / `total_price` | `INT` / `NUM(12,2)` | `NOT NULL` | Số lượng, đơn giá và thành tiền |

*Bảng A. 15: Bảng `payment_transactions` (Lịch sử giao dịch cổng thanh toán)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính giao dịch |
| `order_id` | `BIGINT` | `FK -> orders.id` | Liên kết đơn hàng |
| `order_code` / `transaction_no` / `bank_code` / `card_type` | `VARCHAR` | `order_code NN` | Mã đơn, mã giao dịch cổng thanh toán, ngân hàng |
| `amount` | `NUMERIC(12,2)` | `NOT NULL` | Số tiền (âm nếu là giao dịch `REFUNDED`) |
| `payment_method` / `status` / `response_code` / `pay_date` | `VARCHAR` | `status NN` | Phương thức, trạng thái (`SUCCESS`/`FAILED`/`REFUNDED`) |
| `order_info` / `created_at` | `TEXT` / `TIMESTAMP` | `NULL`/Auditing | Diễn giải giao dịch và thời điểm |

*Bảng A. 16: Bảng `vouchers` & Bảng A. 17: Bảng `voucher_usages` (Mã giảm giá & Lượt sử dụng)*

| Bảng | Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|---|
| `vouchers` | `id (PK)`, `code (UQ)`, `title`, `description`, `discount_type`, `discount_value`, `min_order_value`, `max_discount_amount`, `usage_limit`, `used_count`, `start_date`, `end_date`, `is_active`, `created_at`, `updated_at` | `BIGINT`, `VARCHAR`, `NUM(12,2)`, `INT`, `TIMESTAMP`, `BOOLEAN` | Quản lý mã giảm giá theo % (có trần) hoặc cố định |
| `voucher_usages` | `id (PK)`, `voucher_id (FK)`, `user_id (FK)`, `order_code`, `used_at` | `BIGINT`, `VARCHAR(64)`, `TIMESTAMP` | Ghi nhận lượt sử dụng chống 1 người dùng dùng trùng mã |

*Bảng A. 18: Bảng `return_requests` (Yêu cầu Đổi trả / Bảo hành RMA)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính yêu cầu RMA |
| `order_id` / `user_id` | `BIGINT` | `FK`, `NN` | Đơn hàng và khách hàng gửi yêu cầu |
| `request_type` / `status` | `VARCHAR(20)` | `NOT NULL` | `EXCHANGE`/`RETURN`/`WARRANTY` & `PENDING`/`APPROVED`/`REJECTED`/`COMPLETED` |
| `reason` / `evidence_image_url` / `admin_note` | `TEXT` / `VARCHAR(500)` | `reason NN` | Lý do, ảnh minh chứng và phản hồi quản trị |
| `created_at` / `updated_at` | `TIMESTAMP` | Auditing | Thời điểm tạo và xử lý |

*Bảng A. 19: Bảng `product_reviews` (Đánh giá & Kiểm duyệt AI)*

| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|
| `id` | `BIGINT` | `PK` | Khóa chính đánh giá |
| `product_id` / `user_id` | `BIGINT` | `FK`, `NN` | Sản phẩm và người đánh giá |
| `rating` / `comment` | `INT` / `TEXT` | `NOT NULL` | Số sao (1–5) và nội dung |
| `status` / `moderation_reason` | `VARCHAR(30)` / `TEXT` | `status NN` | `APPROVED`/`PENDING_REVIEW`/`REJECTED` và lý do AI |
| `is_verified_purchase` / `shop_reply` / `replied_at` | `BOOLEAN` / `TEXT` / `TS` | `verified NN` | Huy hiệu Đã mua hàng và phản hồi cửa hàng |

*Bảng A. 20: Bảng `wishlists` & Bảng A. 21: Bảng `showroom_appointments`*

| Bảng | Tên cột | Ràng buộc | Mô tả |
|---|---|---|---|
| `wishlists` | `id (PK)`, `user_id (FK)`, `product_id (FK)`, `created_at` | `UNIQUE(user_id, product_id)` | Danh sách sản phẩm yêu thích của người dùng |
| `showroom_appointments` | `id (PK)`, `customer_name`, `phone`, `appointment_date`, `appointment_time`, `note`, `product_id (FK nullable)`, `status`, `created_at`, `updated_at` | `customer_name/phone/date/status NN` | Lịch hẹn tham quan showroom (`PENDING`/`CONFIRMED`/`COMPLETED`/`CANCELLED`) |

### A.4. Nhóm AI RAG, Cá nhân hóa & Quản trị Nội dung CMS (5 bảng)

*Bảng A. 22: Bảng `chat_sessions` & Bảng A. 23: Bảng `chat_messages` (Hội thoại Chatbot)*

| Bảng | Tên cột | Ràng buộc | Mô tả |
|---|---|---|---|
| `chat_sessions` | `id (PK VARCHAR 64)`, `user_id (FK nullable)`, `session_token`, `title`, `created_at`, `updated_at` | UUID làm khóa chính | Phiên hội thoại khách hàng / khách vãng lai |
| `chat_messages` | `id (PK)`, `session_id (FK)`, `sender`, `content (TEXT)`, `product_metadata (TEXT)`, `created_at` | `sender NN` (`USER`/`ASSISTANT`) | Tin nhắn kèm chuỗi JSON thẻ sản phẩm gợi ý |

*Bảng A. 24: Bảng `user_preferences` (Hồ sơ sở thích người dùng cho AI)*

| Tên cột | Kiểu dữ liệu | Mô tả |
|---|---|---|
| `id (PK)`, `user_id (FK)`, `session_id` | `BIGINT` / `VARCHAR(100)` | Liên kết tài khoản hoặc phiên chat |
| `preferred_style`, `room_type`, `budget_range`, `favorite_materials`, `summary` | `VARCHAR` / `TEXT` | Phong cách, loại phòng, tầm giá, chất liệu yêu thích tự trích xuất |

*Bảng A. 25: Bảng `knowledge_documents` & Bảng A. 26: Bảng `site_banners`*

| Bảng | Tên cột | Mô tả |
|---|---|---|
| `knowledge_documents` | `id (PK)`, `title`, `category`, `content (TEXT)`, `embedding (TEXT)`, `is_active`, `created_at`, `updated_at` | Kho tài liệu cẩm nang bảo dưỡng, chính sách, phong thủy kèm vector 128d |
| `site_banners` | `id (PK)`, `slot_key`, `title`, `subtitle`, `image_url`, `cta_text`, `cta_link`, `is_active`, `updated_at` | Banner động CMS tại vị trí `HERO_MAIN` và `PROMO_STRIP` |

---

## PHỤ LỤC B. DANH MỤC API REST ENDPOINTS (19 CONTROLLERS / 107 ENDPOINTS)

*Bảng B. 1: Tổng hợp các RESTful Endpoint theo Controller*

| Controller (`Base Path`) | Các Endpoint (Method + Sub-path) | Phân quyền |
|---|---|---|
| `AuthController` (`/api/v1/auth`) | `POST /register`, `POST /login`, `GET /me`, `POST /refresh-token`, `POST /change-password`, `POST /forgot-password`, `POST /reset-password`, `POST /logout` | `permitAll` (`/me`, `/change-password` kiểm tra `userDetails`) |
| `UserController` (`/api/v1/users`) | `PUT /profile`, `GET /admin/all`, `PUT /admin/{id}/toggle-status`, `PUT /admin/{id}/role` | `authenticated` / Admin endpoints `@PreAuthorize("hasRole('ADMIN')")` |
| `CategoryController` (`/api/v1/categories`) | `GET ""`, `GET /{id}`, `GET /slug/{slug}`, `POST ""`, `PUT /{id}`, `DELETE /{id}` | `GET`: Public; Ghi/Xóa: `ADMIN` |
| `ProductController` (`/api/v1/products`) | `GET ""`, `/featured`, `/{id}`, `/slug/{slug}`, `POST/PUT/DELETE`; `GET/POST /{id}/variants`, `/options`, `/specifications` & `DELETE`; `POST /{id}/ai/{variants,options,specifications,description,marketing}` (21 endpoint) | `GET`: Public; Ghi/AI/Xóa: `ADMIN` |
| `FileUploadController` (`/api/v1/upload`) | `POST /image`, `POST /model-3d` | `/image`: `permitAll`; `/model-3d`: `ADMIN` |
| `CartController` (`/api/v1/cart`) | `GET ""`, `POST /items`, `PUT /items/{itemId}`, `DELETE /items/{itemId}`, `DELETE /clear` | `authenticated` |
| `OrderController` (`/api/v1/orders`) | `GET /shipping-quote` (`permitAll`), `POST ""`, `GET /my-orders`, `GET /{orderCode}`, `POST /{orderCode}/cancel`, `GET /admin/all`, `PUT /admin/{id}/status`, `GET /admin/dashboard-stats` | Admin ops: `@PreAuthorize` đa vai trò (`ADMIN`, `STAFF`, `WAREHOUSE`, `ACCOUNTANT`) |
| `PaymentController` (`/api/v1/payments`) | `GET /vnpay/create-url`, `/vnpay/callback`, `/vnpay/ipn`, `/vnpay/query`, `/status/{orderCode}`, `POST /webhook/vietqr`, `POST /webhook/momo`, `POST /vnpay/refund` | Public/Webhook; `/refund`: `ADMIN` |
| `VoucherController` (`/api/v1`) | `GET /vouchers`, `POST /vouchers/apply`, `GET/POST /admin/vouchers`, `PUT/DELETE /admin/vouchers/{id}` | Public đọc/áp dụng; Admin CRUD |
| `ReturnRequestController` (`/api/v1`) | `POST /returns`, `GET /returns/my-requests`, `GET /admin/returns`, `PUT /admin/returns/{id}` | `authenticated` / `@PreAuthorize` Admin, Staff, Warehouse |
| `ReviewController` (`/api/v1`) | `GET /reviews/product/{id}`, `POST /reviews`, `GET /admin/reviews`, `PATCH /admin/reviews/{id}/status`, `PUT /admin/reviews/{id}/reply` | `GET`: Public; Tạo: Auth; Admin duyệt & reply |
| `WishlistController` (`/api/v1/wishlist`) | `GET ""`, `POST /{productId}/toggle`, `GET /{productId}/status` | `authenticated` |
| `AppointmentController` (`/api/v1/appointments`) | `POST ""`, `GET /admin/all`, `PUT /admin/{id}/status` | Tạo: Public; Admin quản lý |
| `ChatController` (`/api/v1/chat`) | `POST /message`, `POST /stream` (SSE), `GET /history/{sessionId}`, `GET /faqs`, `POST/DELETE /admin/faqs`, `GET /knowledge`, `POST /admin/knowledge`, `POST /admin/knowledge/upload`, `DELETE /admin/knowledge/{id}`, `POST /admin/rag/regenerate-embeddings`, `GET /admin/rag/debug-context` | Chat/Đọc: Public (Rate-limited); Admin endpoints: `ADMIN` |
| `BenchmarkController` (`/api/v1/ai`) | `GET /benchmark`, `POST /sync-embeddings`, `GET /evaluate` | `benchmark`/`evaluate`: Public; `sync`: `ADMIN` |
| `RoomConceptController` (`/api/v1/ai/room-concept`) | `GET ""`, `GET /default`, `POST /layout`, `POST /refine` | `permitAll` |
| `CmsController` (`/api/v1`) | `GET /cms/banners`, `GET/POST /admin/cms/banners`, `PUT/DELETE /admin/cms/banners/{id}` | Public xem; Admin quản trị |
| `AnalyticsController` (`/api/v1/admin/analytics`) | `GET ""` | `ADMIN` |
| `AuditLogController` (`/api/v1/admin/audit-logs`) | `GET ""` | `ADMIN` |

---

## PHỤ LỤC C. HƯỚNG DẪN CÀI ĐẶT, CẤU HÌNH VÀ TRIỂN KHAI

1. **Chuẩn bị biến môi trường:** Sao chép tệp `.env.example` thành `.env`, điền tham số PostgreSQL, `JWT_SECRET`, `GROQ_API_KEY` (nếu dùng LLM online), `VNP_TMN_CODE`/`VNP_HASH_SECRET` và `MAIL_*` nếu bật SMTP thật.
2. **Chạy toàn bộ bằng Docker Compose:**
   ```bash
   docker compose up -d --build
   ```
   Hệ thống sẽ khởi tạo container `phuquy_postgres` (`pgvector:pg16` cổng `5432`), `phuquy_backend` (cổng `8080`) và `phuquy_frontend` (`nginx:alpine` cổng `3000`).
3. **Chạy phát triển cục bộ:**
   - Backend: `mvn -f backend/pom.xml spring-boot:run` (tài khoản seed mặc định trong `DataSeeder`: `admin@phuquy.com` và `khachhang@gmail.com`).
   - Frontend: `npm --prefix frontend install` rồi `npm --prefix frontend run dev` (truy cập `http://localhost:5173`).
4. **Chạy kiểm thử và Build:**
   - Kiểm thử đơn vị Backend: `mvn -f backend/pom.xml test`.
   - Build Frontend production: `npm --prefix frontend run build`.

---

## PHỤ LỤC D. TRÍCH ĐOẠN MÃ NGUỒN THUẬT TOÁN TRỌNG TÂM

### D.1. Hợp nhất RRF ($K=60$) kết hợp ngân sách trong `RagService.java`

```java
final int K = 60;
Map<Long, Double> rrfMap = new HashMap<>();
for (int rank = 0; rank < bm25List.size(); rank++) {
    Long pid = bm25List.get(rank).product.getId();
    rrfMap.merge(pid, 1.0 / (K + rank + 1), Double::sum);
}
for (int rank = 0; rank < vectorList.size(); rank++) {
    Long pid = vectorList.get(rank).product.getId();
    rrfMap.merge(pid, 1.0 / (K + rank + 1), Double::sum);
}
```

### D.2. Khóa dòng bi quan chống âm tồn kho trong `OrderService.java`

```java
Product product = productRepository.findByIdWithLock(cartItem.getProduct().getId())
        .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy sản phẩm"));
if (cartItem.getVariant() != null) {
    ProductVariant lockedVariant = productVariantRepository.findByIdWithLock(cartItem.getVariant().getId())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy biến thể"));
    if (lockedVariant.getStockQuantity() < cartItem.getQuantity()) {
        throw new BadRequestException("Phân loại sản phẩm chỉ còn " + lockedVariant.getStockQuantity() + " sản phẩm.");
    }
    lockedVariant.setStockQuantity(lockedVariant.getStockQuantity() - cartItem.getQuantity());
    productVariantRepository.save(lockedVariant);
}
```

### D.3. Đo lường `Precision@K`, `Recall@K`, `MRR` trong `BenchmarkService.java`

```java
private double calcPrecision(List<Long> retrieved, Set<Long> relevant, int k) {
    if (retrieved.isEmpty() || k <= 0) return 0.0;
    long hits = retrieved.stream().filter(relevant::contains).count();
    return (double) hits / Math.min(k, retrieved.size());
}
private double calcRecall(List<Long> retrieved, Set<Long> relevant) {
    if (relevant.isEmpty()) return 0.0;
    long hits = retrieved.stream().filter(relevant::contains).count();
    return (double) hits / relevant.size();
}
private double calcMrr(List<Long> retrieved, Set<Long> relevant) {
    for (int i = 0; i < retrieved.size(); i++) {
        if (relevant.contains(retrieved.get(i))) return 1.0 / (i + 1);
    }
    return 0.0;
}
```
