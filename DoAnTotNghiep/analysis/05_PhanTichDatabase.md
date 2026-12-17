# PHÂN TÍCH CƠ SỞ DỮ LIỆU HỆ THỐNG PHÚ QUÝ FURNITURE

## 1. Tổng quan kiến trúc cơ sở dữ liệu
- **Hệ quản trị CSDL:** PostgreSQL (`pgvector/pgvector:pg16` trong `docker-compose.yml`; môi trường cloud `railway_migration.sql` chạy PostgreSQL 17.10).
- **ORM & Cấu hình kết nối:** Spring Data JPA / Hibernate (`ddl-auto: update`, `open-in-view: false`), HikariCP với múi giờ ép buộc `-c timezone=Asia/Ho_Chi_Minh`.
- **Tổng số Entity & Bảng thực tế trong mã nguồn (`backend/src/.../entity/`):** Có **27 tệp Java**, gồm **26 bảng quan hệ (`@Entity`)** và **1 kiểu liệt kê (`enum RoomPlacementRole`)**.
- **Tính đồng bộ schema (đã chuẩn hóa):** `backend/src/main/resources/schema.sql` hiện khai báo đầy đủ **26 bảng**, bao gồm 4 bảng bổ sung (`vouchers`, `product_reviews`, `user_preferences`, `wishlists`) và các cột mở rộng trên `products`, `orders`, `order_items`, `cart_items`, `return_requests` (`selected_options`, `refunded_amount`, timestamps RMA...). File dùng `CREATE TABLE IF NOT EXISTS` + `ADD COLUMN IF NOT EXISTS` nên chạy idempotent trên DB trống đã được kiểm chứng. `railway_migration.sql` vẫn là bản dump cũ 16 bảng chỉ dùng cho tham chiếu. Hibernate `ddl-auto: update` tiếp tục đảm bảo đồng bộ khi chạy ứng dụng.

---

## 2. Phân nhóm 26 bảng dữ liệu theo miền nghiệp vụ

| Nhóm miền (Domain) | Danh sách bảng | Số bảng | Vai trò chính |
|---|---|---|---|
| **1. Người dùng, Vai trò & Bảo mật** | `roles`, `users`, `password_reset_tokens`, `audit_logs` | 4 | Xác thực, phân quyền RBAC 5 vai trò, khôi phục OTP, lưu vết thao tác hệ thống. |
| **2. Danh mục & Sản phẩm đa cấu hình** | `categories`, `products`, `product_variants`, `product_options`, `product_option_values`, `product_specifications` | 6 | Cây sản phẩm, biến thể SKU, nhóm tùy chọn swatch/giá chênh, thông số kỹ thuật, kích thước 3D & vector embedding. |
| **3. Giỏ hàng, Yêu thích & Đặt lịch** | `carts`, `cart_items`, `wishlists`, `showroom_appointments` | 4 | Lưu giỏ hàng gắn sản phẩm/biến thể, danh sách yêu thích duy nhất theo `(user, product)`, đặt lịch xem showroom. |
| **4. Đơn hàng, Thanh toán, Khuyến mãi & Hậu mãi** | `orders`, `order_items`, `payment_transactions`, `vouchers`, `voucher_usages`, `return_requests`, `product_reviews` | 7 | Chu trình đặt hàng khóa bi quan, đối soát giao dịch VNPay/VietQR/MoMo, giới hạn mã giảm giá mỗi khách, RMA 30 ngày, đánh giá đã mua hàng. |
| **5. Trợ lý AI, Tri thức RAG & Cá nhân hóa** | `chat_sessions`, `chat_messages`, `user_preferences`, `knowledge_documents` | 4 | Phiên hội thoại AI, tin nhắn kèm JSON thẻ sản phẩm gợi ý, hồ sơ sở thích người dùng, kho tài liệu cẩm nang vector. |
| **6. Quản trị nội dung (CMS)** | `site_banners` | 1 | Banner động theo vị trí (`HERO_MAIN`, `PROMO_STRIP`) hiển thị trang chủ. |

---

## 3. Bảng quan hệ chính giữa các thực thể (Cardinality)

| Quan hệ (`Bảng nguồn` – `Bảng đích`) | Bản số | Khóa ngoại / Ràng buộc | Ý nghĩa nghiệp vụ |
|---|---|---|---|
| `roles` – `users` | `1 : N` | `users.role_id -> roles.id` | Mỗi người dùng mang 1 vai trò (`ROLE_CUSTOMER`, `ROLE_STAFF`, `ROLE_WAREHOUSE`, `ROLE_ACCOUNTANT`, `ROLE_ADMIN`). |
| `categories` – `products` | `1 : N` | `products.category_id -> categories.id` | Mỗi sản phẩm thuộc về 1 danh mục nội thất. |
| `products` – `product_variants` | `1 : N` | `product_variants.product_id -> products.id` | Một sản phẩm có nhiều biến thể SKU (màu sắc, chất liệu, tồn kho, giá riêng). |
| `products` – `product_options` | `1 : N` | `product_options.product_id -> products.id` | Một sản phẩm có nhiều nhóm tùy chọn (`COLOR`, `MATERIAL`, `SIZE`...). |
| `product_options` – `product_option_values` | `1 : N` | `product_option_values.option_id -> product_options.id` | Mỗi nhóm tùy chọn chứa nhiều giá trị kèm mã màu swatch và `price_delta`. |
| `products` – `product_specifications` | `1 : N` | `product_specifications.product_id -> products.id` | Bảng thông số kỹ thuật chi tiết theo từng nhóm (`Vật liệu`, `Kích thước`...). |
| `users` – `carts` | `1 : 1` | `carts.user_id -> users.id` (`UNIQUE`) | Mỗi khách hàng sở hữu duy nhất 1 giỏ hàng đang hoạt động. |
| `carts` – `cart_items` | `1 : N` | `cart_items.cart_id -> carts.id` | Một giỏ hàng chứa nhiều dòng hàng (gắn `product_id` và tùy chọn `variant_id`). |
| `users` – `orders` | `1 : N` | `orders.user_id -> users.id` | Một người dùng có nhiều đơn hàng lịch sử. |
| `orders` – `order_items` | `1 : N` | `order_items.order_id -> orders.id` | Chi tiết sản phẩm/biến thể snapshot giá tại thời điểm đặt hàng. |
| `orders` – `payment_transactions` | `1 : N` | `payment_transactions.order_id -> orders.id` | Lưu nhiều lượt giao dịch/hoàn tiền gắn với một đơn hàng qua cổng thanh toán. |
| `orders` – `return_requests` | `1 : N` | `return_requests.order_id -> orders.id` | Yêu cầu đổi trả/bảo hành RMA gắn với đơn hàng đã hoàn thành và người tạo (`user_id`). |
| `vouchers` – `voucher_usages` (`users`) | `1 : N` (`M : N`) | `voucher_usages.voucher_id -> vouchers.id`, `user_id -> users.id` | Nhật ký sử dụng mã giảm giá nhằm giới hạn mỗi khách dùng tối đa 1 lần cho mỗi voucher. |
| `products` – `product_reviews` (`users`) | `1 : N` | `product_id -> products.id`, `user_id -> users.id` | Đánh giá kèm trạng thái kiểm duyệt AI và cờ `is_verified_purchase`. |
| `users` – `wishlists` – `products` | `M : N` | `UNIQUE(user_id, product_id)` | Bảng trung gian sản phẩm yêu thích của người dùng. |
| `products` – `showroom_appointments` | `1 : N` | `showroom_appointments.product_id -> products.id` (`NULLABLE`) | Khách đặt lịch xem tại showroom có thể gắn sản phẩm quan tâm cụ thể. |
| `chat_sessions` – `chat_messages` | `1 : N` | `chat_messages.session_id -> chat_sessions.id` | Lịch sử hội thoại của một phiên Chat AI (gắn tùy chọn `chat_sessions.user_id`). |
| `users` – `user_preferences` | `1 : N` | `user_preferences.user_id -> users.id` (`NULLABLE`) | Lưu hồ sơ sở thích phong cách, không gian, chất liệu, ngân sách cho AI tư vấn. |

---

## 4. Từ điển dữ liệu tóm tắt 26 bảng (Chi tiết cột đặt tại Phụ lục A của báo cáo)

1. **`roles`**: `id (PK)`, `name (UNIQUE, NOT NULL)`.
2. **`users`**: `id (PK)`, `email (UNIQUE)`, `password`, `full_name`, `phone`, `address`, `avatar_url`, `status (ACTIVE|BLOCKED)`, `role_id (FK)`, `created_at`, `updated_at`.
3. **`password_reset_tokens`**: `id (PK)`, `email`, `otp_code`, `expires_at`, `used`.
4. **`audit_logs`**: `id (PK)`, `actor_email`, `action`, `entity_type`, `entity_id`, `details`, `created_at`.
5. **`categories`**: `id (PK)`, `name`, `slug (UNIQUE)`, `description`, `image_url`, `display_order`, `created_at`, `updated_at`.
6. **`products`**: `id (PK)`, `category_id (FK)`, `name`, `slug (UNIQUE)`, `description`, `price (12,2)`, `discount_price (12,2)`, `stock_quantity`, `material`, `dimensions`, `width_cm`, `height_cm`, `depth_cm`, `model_3d_url`, `room_placement_role`, `color`, `weight`, `thumbnail`, `images (TEXT JSON)`, `is_featured`, `is_active`, `embedding (TEXT)`, `created_at`, `updated_at`.
7. **`product_variants`**: `id (PK)`, `product_id (FK)`, `sku (UNIQUE)`, `color_name`, `material_name`, `dimensions`, `price (12,2)`, `discount_price (12,2)`, `stock_quantity`, `image_url`, `is_active`.
8. **`product_options`**: `id (PK)`, `product_id (FK)`, `option_type`, `name`, `description`, `display_order`, `is_active`.
9. **`product_option_values`**: `id (PK)`, `option_id (FK)`, `name`, `swatch_hex`, `image_url`, `price_delta (12,2)`, `display_order`, `is_active`.
10. **`product_specifications`**: `id (PK)`, `product_id (FK)`, `spec_key`, `spec_value`, `spec_group`, `display_order`.
11. **`carts`**: `id (PK)`, `user_id (FK UNIQUE)`, `created_at`, `updated_at`.
12. **`cart_items`**: `id (PK)`, `cart_id (FK)`, `product_id (FK)`, `variant_id (FK NULLABLE)`, `quantity`, `price (12,2)`.
13. **`orders`**: `id (PK)`, `order_code (UNIQUE)`, `user_id (FK)`, `total_amount`, `discount_amount`, `voucher_code`, `shipping_fee`, `status`, `payment_method`, `payment_status`, `recipient_name`, `recipient_phone`, `shipping_address`, `note`, `company_name`, `tax_code`, `invoice_email`, `installment_months`, `shipping_carrier`, `tracking_code`, `confirmed_at`, `shipped_at`, `completed_at`, `created_at`, `updated_at`.
14. **`order_items`**: `id (PK)`, `order_id (FK)`, `product_id (FK)`, `variant_id`, `variant_label`, `product_name`, `product_thumbnail`, `quantity`, `unit_price`, `total_price`.
15. **`payment_transactions`**: `id (PK)`, `order_id (FK)`, `order_code`, `transaction_no`, `bank_code`, `amount`, `card_type`, `payment_method`, `status`, `response_code`, `order_info`, `pay_date`, `created_at`.
16. **`vouchers`**: `id (PK)`, `code (UNIQUE)`, `title`, `description`, `discount_type`, `discount_value`, `min_order_value`, `max_discount_amount`, `usage_limit`, `used_count`, `start_date`, `end_date`, `is_active`, `created_at`, `updated_at`.
17. **`voucher_usages`**: `id (PK)`, `voucher_id (FK)`, `user_id (FK)`, `order_code`, `used_at`.
18. **`return_requests`**: `id (PK)`, `order_id (FK)`, `user_id (FK)`, `request_type`, `reason`, `evidence_image_url`, `status`, `admin_note`, `created_at`, `updated_at`.
19. **`product_reviews`**: `id (PK)`, `product_id (FK)`, `user_id (FK)`, `rating`, `comment`, `status`, `moderation_reason`, `is_verified_purchase`, `shop_reply`, `replied_at`, `created_at`.
20. **`wishlists`**: `id (PK)`, `user_id (FK)`, `product_id (FK)`, `created_at` (`UNIQUE(user_id, product_id)`).
21. **`showroom_appointments`**: `id (PK)`, `customer_name`, `phone`, `appointment_date`, `appointment_time`, `note`, `product_id (FK NULLABLE)`, `status`, `created_at`, `updated_at`.
22. **`chat_sessions`**: `id (PK String 64)`, `user_id (FK NULLABLE)`, `session_token`, `title`, `created_at`, `updated_at`.
23. **`chat_messages`**: `id (PK)`, `session_id (FK String 64)`, `sender (USER|ASSISTANT)`, `content (TEXT)`, `product_metadata (TEXT JSON)`, `created_at`.
24. **`user_preferences`**: `id (PK)`, `user_id (FK NULLABLE)`, `session_id`, `preferred_style`, `room_type`, `budget_range`, `favorite_materials`, `summary`, `created_at`, `updated_at`.
25. **`knowledge_documents`**: `id (PK)`, `title`, `category`, `content (TEXT)`, `embedding (TEXT)`, `is_active`, `created_at`, `updated_at`.
26. **`site_banners`**: `id (PK)`, `slot_key`, `title`, `subtitle`, `image_url`, `cta_text`, `cta_link`, `is_active`, `updated_at`.
