# PHÂN TÍCH TOÀN BỘ SOURCE CODE HỆ THỐNG PHÚ QUÝ FURNITURE

## 1. Tổng quan dự án
- **Tên hệ thống:** Hệ thống Thương mại Điện tử Nội thất Cao cấp & Trải nghiệm Không gian 3D Tương tác tích hợp Trợ lý AI Tư vấn (**Phú Quý Furniture E-Commerce & 3D Interior Studio**).
- **Bài toán thực tế cần giải quyết:** Mua sắm nội thất giá trị cao trực tuyến gặp rào cản lớn về trực quan hóa kích thước, chất liệu, sự hài hòa không gian thực tế, tư vấn chuyên sâu theo ngân sách/phong cách, đồng thời đòi hỏi quy trình giao dịch trực tuyến an toàn (chống bán vượt tồn kho khi tranh chấp đồng thời, đa kênh thanh toán tự động đối soát, hậu mãi đổi trả 30 ngày, hóa đơn VAT, vận đơn và phân quyền vận hành đa bộ phận).
- **Đối tượng sử dụng & Các tác nhân (Actors):**
  1. **Khách vãng lai (Guest):** Duyệt danh mục/sản phẩm, lọc đa chiều, xem mô hình 3D xoay 360° & tùy chỉnh chất liệu PBR, trải nghiệm phòng 3D Studio (`/phong-3d`), sử dụng Chatbot AI (có giới hạn tần suất), đặt lịch hẹn showroom, xem banner CMS.
  2. **Khách hàng đã đăng nhập (`ROLE_CUSTOMER`):** Quản lý hồ sơ & đổi mật khẩu, giỏ hàng theo biến thể SKU, áp dụng voucher, đặt hàng (COD/VietQR/VNPay/MoMo/Trả góp 0%), xuất hóa đơn VAT điện tử, theo dõi timeline vận đơn, hủy đơn hợp lệ, gửi đánh giá sản phẩm (gắn nhãn *Đã mua hàng*), yêu cầu đổi trả/bảo hành RMA (30 ngày / 3 năm), quản lý danh sách yêu thích & so sánh.
  3. **Quản trị viên hệ thống (`ROLE_ADMIN`):** Toàn quyền quản trị sản phẩm/biến thể SKU/mô hình 3D & công cụ AI sinh mô tả/biến thể/thông số, danh mục, người dùng & phân quyền RBAC, voucher, duyệt/phản hồi đánh giá, quản trị đơn hàng & hoàn tiền VNPay, xử lý RMA, đặt lịch showroom, quản trị tri thức RAG & FAQ, quản trị CMS Banner, xem nhật ký kiểm toán (`AuditLog`) và bảng điều khiển Analytics + A/B Benchmark RAG.
  4. **Nhân viên bán hàng / CSKH (`ROLE_STAFF`):** Theo thiết kế RBAC tại `Role.java`, `OrderController`, `ReturnRequestController`, `CmsController`, `AuthContext.jsx`, hỗ trợ xử lý đơn hàng, cập nhật trạng thái/vận đơn, xử lý RMA và quản trị CMS Banner *(ghi chú kỹ thuật: trong `SecurityConfig.java`, tiền tố `/api/v1/admin/**` hiện khóa `hasRole("ADMIN")`, tạo độ lệch cần phản ánh trung thực trong báo cáo)*.
  5. **Nhân viên kho vận (`ROLE_WAREHOUSE`):** Được phân quyền qua `@PreAuthorize` trên `/api/v1/orders/admin/all`, `/api/v1/orders/admin/{id}/status`, `/api/v1/orders/admin/dashboard-stats` và `ReturnRequestController` để chuẩn bị hàng, cấp mã vận đơn/chuyển trạng thái giao hàng và kiểm tra hàng hoàn trả.
  6. **Nhân viên kế toán (`ROLE_ACCOUNTANT`):** Được phân quyền tra cứu danh sách đơn hàng và số liệu dashboard tài chính tại `/api/v1/orders/admin/all` và `/api/v1/orders/admin/dashboard-stats`.
  7. **Tác nhân hệ thống & Dịch vụ ngoài:** **VNPay Sandbox Gateway** (Payment URL, Callback, IPN, QueryDR), **VietQR / MoMo Webhook**, **Groq Cloud API** (LLM Chat, Vision, AI Content Generation), **SMTP Mail Server** (Email xác nhận & OTP) và **OrderCleanupScheduler** (Tác vụ định kỳ thu hồi đơn online quá hạn).

---

## 2. Phạm vi hệ thống & Các nhóm chức năng
1. **Nhóm Storefront & Mua sắm:** Trang chủ CMS động, Danh mục, Lọc sản phẩm theo JPA `Specification` (danh mục, khoảng giá hiệu lực, chất liệu, từ khóa, sắp xếp), Chi tiết sản phẩm (Biến thể SKU, Nhóm tùy chọn cấu hình, Thông số kỹ thuật nhóm), So sánh sản phẩm (tối đa 4), Yêu thích, Đặt lịch showroom.
2. **Nhóm Không gian 3D & Studio Nội thất (Three.js):** Trình xem sản phẩm 3D 360° (`Furniture3DViewer`: HDRI ngày/đêm, 11 preset chất liệu PBR, thước đo 3D, chế độ khung dây, chụp PNG, QR AR cho iOS/Android); Không gian Phòng 3D (`RoomScene3D`: 5 loại phòng từ phòng khách đến Biệt thự 2 tầng 14×9m, chế độ First-Person đi bộ + Orbit, Minimap radar, hiệu ứng Post-Processing Bloom, tùy biến kích thước phòng, hoán đổi sản phẩm tự động qua `RoomLayoutService`).
3. **Nhóm AI Tư vấn & Tri thức RAG:** Chatbot AI Streaming SSE (`GroqChatService` + `ChatWidget`) hỗ trợ nhập giọng nói tiếng Việt & TTS, phân tích ảnh không gian phòng (Vision), Hybrid Retrieval (**BM25** $k_1=1.2, b=0.75$ + **Dense Vector 128-dim Hashing** Cosine + **RRF $K=60$** + trích xuất ngân sách), Agentic Tool Calling (tra cứu đơn `PQ-...`, gợi ý Voucher), FAQ Cache, Out-of-Domain Guardrail, Rate Limiter (20 req/60s), kiểm duyệt bình luận (`ContentModerationService`), AI sinh nội dung sản phẩm (`ProductContentService`), và đánh giá định lượng A/B (`BenchmarkService`: Precision@K, Recall@K, MRR).
4. **Nhóm Giao dịch, Thanh toán & Hậu mãi:** Giỏ hàng SKU, Áp dụng Voucher kiểm tra lượt/người dùng (`VoucherUsage`), Tính phí ship theo vùng/ngưỡng (`ShippingService`), Tạo đơn hàng khóa bi quan DB (`PESSIMISTIC_WRITE`), Tự động hoàn kho khi hủy/quá hạn 30 phút (`OrderCleanupScheduler`), Thanh toán đa kênh (COD, VietQR polling 3s + HMAC-SHA256, VNPay HMAC-SHA512 + IPN idempotency + QueryDR + Refund, MoMo modal/webhook, Trả góp 0% kỳ hạn 3/6/12 tháng), Hóa đơn VAT điện tử (`EInvoiceModal`), Theo dõi timeline vận đơn 4 bước, Đổi trả RMA 30 ngày / Bảo hành 3 năm.
5. **Nhóm Quản trị, Bảo mật & Vận hành:** JWT Stateless + Refresh Token 7 ngày + Blacklist thu hồi token khi đăng xuất (`TokenBlacklistService`), Khóa đăng nhập Brute-force (5 lần sai khóa 300s), Quên mật khẩu OTP 15 phút + Email `@Async`, RBAC 5 vai trò, Nhật ký kiểm toán `AuditLog` (`REQUIRES_NEW` transaction), Spring Boot Actuator (`/actuator/health`, `/actuator/info`).

---

## 3. Kiến trúc phần mềm & Kiến trúc triển khai

### 3.1. Kiến trúc phần mềm
- **Phong cách kiến trúc:** Monolithic Modular Backend (Spring Boot 3.3.4 phân tầng **Controller → Service → Repository → Entity**) giao tiếp qua **RESTful JSON API + Server-Sent Events (SSE)** với **Single-Page Application (React 18 + Vite)** ở Frontend.
- **Frontend Architecture:** Tổ chức theo Context API (`AuthContext`, `CartContext`, `WishlistContext`, `CompareContext`), Axios client có interceptor tự động làm mới token `401 -> /auth/refresh-token`, tách biệt `CustomerLayout` và `AdminLayout` dưới `ProtectedRoute`, cùng lớp engine Three.js (`utils/roomTextures.js`, `Furniture3DViewer.jsx`, `RoomScene3D.jsx`).
- **Backend Cross-Cutting Mechanisms:**
  - `@EnableJpaAuditing`: Tự động điền `createdAt`, `updatedAt`.
  - `@EnableAsync`: Gửi email xác nhận đơn hàng, cập nhật trạng thái và OTP bất đồng bộ.
  - `@EnableCaching`: Cache bộ nhớ cho `categories`, `featuredProducts`, `banners`.
  - `@EnableScheduling`: Cron/FixedDelay 5 phút hủy đơn thanh toán online treo quá 30 phút.
  - `@RestControllerAdvice`: Chuẩn hóa mọi ngoại lệ về `ApiResponse<T>`.

### 3.2. Công nghệ sử dụng & phiên bản thực tế
- **Backend:** Java `17`, Spring Boot `3.3.4` (`spring-boot-starter-web`, `data-jpa`, `security`, `validation`, `mail`, `actuator`), `jjwt` `0.12.6`, `postgresql` runtime driver, Lombok, JUnit 5 + Mockito + Spring Security Test.
- **Database:** PostgreSQL (`pgvector/pgvector:pg16` trong `docker-compose.yml`; PostgreSQL `17.10` theo dump `railway_migration.sql`), HikariCP timezone `Asia/Ho_Chi_Minh`.
- **Frontend:** React `18.3.1`, React Router DOM `6.26.2`, Axios `1.7.7`, Three.js `0.185.1` (cùng `@react-three/fiber: ^8.18.0` và `@react-three/drei: ^9.122.0` được khai báo trong `package.json` nhưng mã nguồn thực tế dùng Three.js imperative API), Tailwind CSS `3.4.13`, Lucide React `0.446.0`, React Markdown `9.0.1`, Vite `5.4.8` (build thực tế qua `vite v5.4.21`).
- **Triển khai:** Multi-stage Docker (`maven:3.9.6-eclipse-temurin-17-alpine` -> `eclipse-temurin:17-jre-alpine`; `node:20-alpine` -> `nginx:alpine` reverse proxy `/api/` -> `backend:8080`), `docker-compose.yml`, và `railway.toml`.

---

## 4. Các thuật toán và cơ chế bảo mật trọng tâm
1. **Hybrid Search RAG & Đánh giá IR (`RagService`, `BenchmarkService`):**
   - **BM25 (`searchBm25`):** $k_1 = 1.2$, $b = 0.75$, chuẩn hóa bỏ dấu tiếng Việt (NFD), loại bỏ 33 từ dừng (`STOP_WORDS`), cộng thưởng khớp tên sản phẩm (`idf * 2.5`), slug (`idf * 2.0`), cụm n-gram 2–4 từ (`+8.0`/`+5.0`) và từ phân biệt (`+12.0`).
   - **Dense Vector Hashing (`generateDenseEmbedding`):** Vector 128 chiều L2-normalized từ token (`+2.0f`) và character 3-gram (`+0.8f`), đo tương đồng Cosine trong `[0, 1]`.
   - **RRF Fusion (`retrieveHybridRrfProducts`):** Kết hợp thứ hạng BM25 & Cosine với $K = 60$ theo công thức $\sum \frac{1}{60 + rank + 1}$, cộng thưởng từ phân biệt (`+0.5`) và ngân sách trích xuất từ regex (`calculateBudgetBonus`).
   - **Đánh giá khoa học (`evaluateRetrievalQuality`):** Đo `Precision@K`, `Recall@K`, `MRR` trên 5 truy vấn chuẩn.
2. **Sắp đặt không gian 3D tự động (`RoomLayoutService`):** Ánh xạ kích thước thực `cm -> m`, tính toán tọa độ `(x, y, z)` và góc xoay `rotationY` dựa trên khoảng hở công thái học (cách tường 5–8cm, lối đi sofa–bàn trà 50cm, nâng thảm `y=0.005m` chống z-fighting, bố cục 2 tầng biệt thự `y=0` và `y=3.6m`).
3. **Khóa bi quan chống tranh chấp tồn kho (`ProductRepository.findByIdWithLock`, `ProductVariantRepository.findByIdWithLock`):** Dùng `@Lock(LockModeType.PESSIMISTIC_WRITE)` (`SELECT ... FOR UPDATE`) trong giao dịch `@Transactional` khi đặt đơn và khi hoàn trả tồn kho.
4. **Bảo mật & Toàn vẹn thanh toán:** BCrypt password hashing; JWT HMAC-SHA + TokenBlacklistService; Brute-force lock 5 lần / 300 giây; VNPay **HMAC-SHA512** + IPN idempotency; VietQR/MoMo **HMAC-SHA256** + regex đối soát mã `PQ-...` & kiểm tra chống thiếu tiền.

---

## 5. Điểm nổi bật, Hạn chế hiện tại & Rủi ro kỹ thuật (Đánh giá trung thực từ source code)

### 5.1. Điểm nổi bật
- Kiến trúc đầy đủ từ Storefront 3D PBR + AI RAG Hybrid Streaming đến Checkout đa cổng thanh toán và Admin Console 12 phân hệ.
- Có sẵn 10 bộ kiểm thử JUnit 5/Mockito (30 test cases) bao phủ các luồng rủi ro cao: khóa tồn kho, hoàn kho quá hạn, VNPay/VietQR/MoMo webhook, BM25/Vector/RRF & Precision/Recall/MRR, vận chuyển, voucher, RMA, kiểm duyệt bình luận, token blacklist.

### 5.2. Hạn chế & Sai lệch kỹ thuật phát hiện trực tiếp trong source code
1. **Xung đột phân quyền URL vs Method-level Security (`SecurityConfig.java`):** `SecurityConfig` khóa toàn bộ `/api/v1/admin/**` bằng `.hasRole("ADMIN")`, làm chặn các vai trò `ROLE_STAFF`, `ROLE_WAREHOUSE` dù `@PreAuthorize` trên `CmsController` và `ReturnRequestController` cho phép họ. Ngoài ra `AdminLayout.jsx` chưa ẩn menu theo vai trò chi tiết.
2. **Không đồng bộ giữa `schema.sql`, `railway_migration.sql` và JPA Entities:** Hiện có 27 Entity (trong đó 26 bảng DB + 1 enum `RoomPlacementRole`), nhưng `schema.sql` chỉ khai báo 22 bảng và thiếu nhiều cột mới (`variant_id`, `tracking_code`, `width_cm`, v.v.); hệ thống đang phụ thuộc `hibernate.ddl-auto: update` thay vì Flyway/Liquibase migration.
3. **CORS cấu hình rộng trong Java (`SecurityConfig.java`):** `allowedOriginPatterns` đang đặt `List.of("*")` kèm `allowCredentials(true)` thay vì đọc biến `app.cors.allowed-origins` trong `application.yml`.
4. **Lỗi tích hợp nhỏ ở Frontend phát hiện qua kiểm tra mã nguồn:**
   - `WishlistContext.jsx` destructure `isAuthenticated` từ `useAuth()` nhưng `AuthContext.jsx` chỉ export `user`/`token` (không có `isAuthenticated`), khiến danh sách yêu thích hiện chỉ hoạt động cục bộ trên `localStorage` mà chưa gọi `/api/v1/wishlist`.
   - `ComparePage.jsx` và `WishlistPage.jsx` truyền nhầm cả object sản phẩm (`addToCart(p, 1)`) thay vì `p.id` khi gọi `CartContext.addToCart(productId, quantity)`.
   - `ProductDetail.jsx`, `ProductQuickView3DModal.jsx`, `Furniture3DViewer.jsx` gắn link `/room-concept`, trong khi `App.jsx` khai báo `/phong-3d` và `/ai-room-3d` (nên route fallback về `Home`).
5. **Trạng thái in-memory chưa phù hợp multi-instance:** `TokenBlacklistService`, `ChatRateLimiterService`, `ChatFaqCacheService`, `AuthService.failedAttempts`, `RagService.vectorCache` đang lưu trên `ConcurrentHashMap` RAM đơn node (chưa dùng Redis) và sẽ mất khi khởi động lại server.
6. **Dữ liệu Analytics bổ sung ngưỡng mẫu & Sandbox dịch vụ ngoài:** `AnalyticsService` cộng thêm ngưỡng baseline demo khi DB ít đơn hàng; `MoMo` sử dụng modal + webhook mô phỏng; `EmailService` chạy chế độ log console sandbox nếu chưa cấu hình SMTP thật; `ProductRepository.save` và một số hàm giữ `AnalyticsService` dùng seed tổng hợp cho biểu đồ.
7. **Thư viện dư thừa & thiếu kiểm thử E2E/Load Test:** `@react-three/fiber` và `@react-three/drei` có trong `frontend/package.json` nhưng không được import trong `src/`; chưa có kiểm thử hiệu năng/tải (`JMeter`/`k6`) hay kiểm thử tự động UI E2E (`Playwright`/`Cypress`).
