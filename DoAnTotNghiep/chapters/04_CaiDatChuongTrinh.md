# CHƯƠNG 4. XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG

Chương này trình bày quá trình hiện thực hóa thiết kế thành hệ thống phần mềm hoàn chỉnh, bao gồm thiết lập môi trường phát triển, cấu hình triển khai đa container, giải thích chi tiết cơ chế cài đặt của bảy phân hệ nghiệp vụ trọng tâm (mục đích, quy trình, luồng dữ liệu, thành phần Frontend/Backend, API, bảng dữ liệu, ràng buộc kiểm tra và xử lý lỗi), cùng kết quả kiểm thử tự động thực tế.

---

## 4.1. Môi trường phát triển và Triển khai hệ thống

### 4.1.1. Quy trình phát triển và Cấu trúc mã nguồn

Quá trình xây dựng phần mềm được tổ chức theo mô hình phân nhánh Git trên hai không gian độc lập trong cùng kho lưu trữ (`backend/` và `frontend/`) kết hợp cấu hình container hóa ở thư mục gốc (`docker-compose.yml`, `railway.toml`, `setup-env.js`). Cấu trúc mã nguồn thực tế gồm:
- **`backend/`:** Dự án Maven Spring Boot `3.3.4` trên Java `17`, chia theo 8 gói chuẩn: `config` (5 lớp), `controller` (19 lớp, 107 endpoint), `dto` (24 request DTO và 29 response DTO), `entity` (26 thực thể JPA và 1 enum `RoomPlacementRole`), `exception` (3 lớp xử lý lỗi), `repository` (26 interface JPA), `security` (5 thành phần JWT/RBAC/Blacklist) và `service` (28 lớp nghiệp vụ kèm 1 bộ lập lịch).
- **`frontend/`:** Ứng dụng React `18.3.1` đóng gói bằng Vite `5.4.x`, chia theo: `src/api/client.js`, `src/context/` (4 provider), `src/components/` (16 thành phần tái sử dụng gồm 2 động cơ Three.js và các modal thanh toán/hóa đơn), `src/pages/` (13 trang khách hàng và 12 trang quản trị trong `src/pages/admin/`) và `src/utils/roomTextures.js` cùng kho tài nguyên 3D tại `public/models/furniture/`, `public/hdri/`, `public/draco/gltf/` và `public/textures/`.

### 4.1.2. Yêu cầu phần mềm và Cấu hình môi trường triển khai

Để biên dịch và vận hành hệ thống ở môi trường phát triển hoặc sản phẩm cần đáp ứng cấu hình tối thiểu được xác định trong `pom.xml`, `frontend/package.json` và `docker-compose.yml`:
- **Công cụ phát triển cục bộ:** JDK 17+, Apache Maven 3.9.x, Node.js 20+, PostgreSQL 16+ (khuyến nghị image `pgvector/pgvector:pg16`), hoặc Docker Engine & Docker Compose v3.8.
- **Cơ chế phân giải biến môi trường (`application.yml`, `DataSourceConfig.java`, `.env.example`):** Thông tin nhạy cảm được tách hoàn toàn ra biến môi trường (Bảng 4. 1). Khi khởi động, `DataSourceConfig` tự động ép múi giờ phiên kết nối HikariCP sang `Asia/Ho_Chi_Minh`, ưu tiên đọc `DATABASE_PUBLIC_URL` / `DATABASE_URL` / `DATABASE_PRIVATE_URL`, tự chuyển đổi tên miền nội bộ `.railway.internal` sang `RAILWAY_TCP_PROXY_DOMAIN` nếu có, trước khi quay về cặp tham số cục bộ `DB_HOST`, `DB_PORT`, `DB_NAME`.
- **Triển khai đóng gói (`Dockerfile` & `nginx.conf`):** Backend build đa tầng từ `maven:3.9.6-eclipse-temurin-17-alpine` sang runtime `eclipse-temurin:17-jre-alpine` chạy dưới tài khoản không đặc quyền `spring:spring` trên cổng `8080`. Frontend build qua `node:20-alpine` (`npm run build`) và phục vụ tệp tĩnh bằng `nginx:alpine` trên cổng `80` (ánh xạ cổng `3000` ở Docker Compose), cấu hình proxy `/api/` về `http://backend:8080/api/` và fallback `try_files $uri $uri/ /index.html;` cho SPA.

*Bảng 4. 1: Bảng tổng hợp các biến môi trường cấu hình hệ thống (đã ẩn giá trị bí mật)*

| Nhóm cấu hình | Tên biến môi trường | Giá trị mặc định / Vai trò trong mã nguồn |
|---|---|---|
| **Hệ thống & CORS** | `PORT`, `ALLOWED_ORIGINS`, `app.upload.dir` | Cổng `8080`, danh sách origin hợp lệ và thư mục lưu file `uploads` |
| **PostgreSQL** | `DATABASE_URL`, `PGHOST`, `PGPORT`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | Chuỗi kết nối HikariCP (`jdbc:postgresql://...`), múi giờ `Asia/Ho_Chi_Minh` |
| **Bảo mật JWT** | `JWT_SECRET` | Khóa bí mật ký HMAC-SHA (`jjwt 0.12.6`); thời hạn Access Token `86400000 ms` (24 giờ) |
| **Groq AI** | `GROQ_API_KEY`, `GROQ_MODEL`, `GROQ_VISION_MODEL`, `GROQ_CONTENT_MODEL`, `GROQ_TIMEOUT_MS` | Kết nối endpoint Groq Completions cho Chatbot SSE, Vision và sinh nội dung |
| **Thanh toán** | `VNP_TMN_CODE`, `VNP_HASH_SECRET`, `VNP_PAY_URL`, `VNP_RETURN_URL`, `VIETQR_CHECKSUM_KEY` | Tham số Sandbox VNPay 2.1.0 và khóa băm HMAC-SHA256 xác thực Webhook VietQR |
| **Email SMTP** | `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD` | Mặc định `smtp.gmail.com:587` (STARTTLS) phục vụ gửi OTP và xác nhận đơn |

---

## 4.2. Phân hệ Xác thực, Bảo mật JWT Blacklist & Quản lý Hồ sơ

*Ghi chú về minh họa giao diện (theo nguyên tắc 5.6):* Trong phiên thực thi xây dựng báo cáo trên máy trạm hiện tại, tác nhân trình duyệt `chrome_devtools` không thể kết nối tới phiên Chrome cục bộ do cổng gỡ lỗi từ xa (`chrome://inspect/#remote-debugging` / `DevToolsActivePort`) chưa được kích hoạt. Do đó, các hình minh họa giao diện `Hình 4.1` đến `Hình 4.6` trong Chương 4 được trình bày dưới dạng **sơ đồ Wireframe cấu trúc giao diện trích xuất chính xác từ mã nguồn JSX**, không phải ảnh chụp trình duyệt trực tiếp.

- **Mục đích chức năng:** Bảo vệ định danh người dùng, duy trì phiên đăng nhập mượt mà không gián đoạn, chống tấn công dò mật khẩu Brute-force, vô hiệu hóa token sau đăng xuất và cho phép khôi phục mật khẩu tự chủ qua OTP.
- **Quy trình hoạt động và Luồng dữ liệu:** Khi người dùng gửi biểu mẫu từ `Login.jsx` hoặc `Register.jsx`, `AuthContext` gọi `POST /api/v1/auth/login` (hoặc `/register`). `AuthService` kiểm tra bộ đếm sai theo email (nếu sai `>= 5` lần sẽ khóa `300` giây), xác thực qua `AuthenticationManager` và trả về `AuthResponse` chứa Access Token (24 giờ) và Refresh Token (7 ngày). Ở phía Client, `api/client.js` chèn header `Authorization: Bearer` vào mọi yêu cầu; khi gặp mã `401`, interceptor tự động gọi `POST /api/v1/auth/refresh-token` và thử lại yêu cầu ban đầu. Khi đăng xuất, `AuthContext.logout()` gọi `POST /api/v1/auth/logout` để `TokenBlacklistService` đưa JWT vào danh sách thu hồi cho tới khi hết hạn.
- **Thành phần liên quan:**
  - *Frontend:* `Login.jsx`, `Register.jsx`, `ProfilePage.jsx`, `AuthContext.jsx`, `ProtectedRoute.jsx`, `api/client.js`.
  - *Backend & DB:* `AuthController`, `UserController`, `AuthService`, `UserService`, `TokenBlacklistService`, `JwtTokenProvider`, `JwtAuthenticationFilter`, `EmailService` (`@Async`); bảng `users`, `roles`, `password_reset_tokens`, `carts`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** Sử dụng `@NotBlank`, `@Email`, `@Size(min = 6)` trên `RegisterRequest`, `ChangePasswordRequest`, `ResetPasswordRequest`. Nếu sai mật khẩu, `BadCredentialsException` được bắt bởi `GlobalExceptionHandler` trả HTTP `401`; tài khoản bị khóa `BLOCKED` hoặc đang bị khóa Brute-force trả HTTP `400` với thông báo rõ ràng.

---

## 4.3. Phân hệ Trang chủ CMS động, Danh mục & Sản phẩm đa cấu hình

- **Mục đích chức năng:** Cho phép quản trị viên tùy biến banner trang chủ theo chiến dịch, tổ chức cây danh mục sản phẩm và mô hình hóa sản phẩm nội thất đa biến thể SKU, nhóm tùy chọn swatch màu sắc và thông số kỹ thuật chuẩn hóa.
- **Quy trình hoạt động và Luồng dữ liệu:** Trang chủ `Home.jsx` tải đồng thời sản phẩm nổi bật (`GET /api/v1/products/featured`, cached tại `@Cacheable("featuredProducts")`), danh mục (`GET /api/v1/categories`, cached tại `@Cacheable("categories")`) và banner CMS (`GET /api/v1/cms/banners`, cached tại `@Cacheable("banners")`) để hiển thị `HERO_MAIN` và `PROMO_STRIP`. Tại `Products.jsx`, bộ lọc đa chiều chuyển tham số URL thành truy vấn JPA `Specification` trong `ProductService.getProducts`, hỗ trợ lọc khoảng giá dựa trên giá hiệu lực `coalesce(discountPrice, price)`. Tại `ProductDetail.jsx`, hệ thống gọi song song 4 API phụ (`/variants`, `/options`, `/specifications`, `/reviews/product/{id}`) để dựng bộ chọn SKU (`ProductVariant`) và tùy chọn tăng/giảm giá (`ProductOptions`). Hình 4. 1 minh họa cấu trúc giao diện Trang chủ CMS và Catalog Sản phẩm.

![Wireframe giao diện Trang chủ CMS và Catalog sản phẩm](../diagrams/fig_4_1_ui_home_catalog.svg)

*Hình 4. 1: Wireframe cấu trúc giao diện Trang chủ CMS động & Danh mục Sản phẩm (Minh họa từ Home.jsx, Products.jsx)*

- **Thành phần liên quan:** `Home.jsx`, `Products.jsx`, `ProductDetail.jsx`, `ProductCard.jsx`, `ProductOptions.jsx`, `ProductSpecs.jsx`, `ProductManage.jsx`, `CategoryManage.jsx`, `CmsManage.jsx`; Backend: `ProductController`, `CategoryController`, `CmsController`, `FileUploadController`, `ProductService`, `ProductCustomizationService`, `CategoryService`, `FileUploadService`; các bảng `categories`, `products`, `product_variants`, `product_options`, `product_option_values`, `product_specifications`, `site_banners`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** `ProductVariantRequest` bắt buộc `@NotBlank` SKU (kiểm tra trùng không phân biệt hoa thường tại `ProductService.addProductVariant`), giá `> 0` (`@DecimalMin`), tồn kho `>= 0`. `FileUploadService` giới hạn dung lượng ảnh `<= 15MB` (chỉ nhận `jpg/jpeg/png/webp/svg/gif`) và mô hình 3D `<= 100MB` (`glb/gltf/bin/usdz/obj`).

---

## 4.4. Phân hệ Trình xem 3D PBR 360° & Studio Phòng 3D Tương tác

- **Mục đích chức năng:** Giải quyết trực quan hóa không gian ba chiều trước khi mua hàng thông qua hai cấp độ trải nghiệm: kiểm tra từng sản phẩm đơn lẻ (`Furniture3DViewer`) và phối cảnh toàn bộ căn phòng (`RoomScene3D` + `RoomLayoutService`).
- **Quy trình hoạt động và Luồng dữ liệu:**
  1. **Trình xem đơn sản phẩm (`Furniture3DViewer.jsx`):** Tải mô hình `.glb`/`.gltf` đã nén Draco thông qua `DRACOLoader` và `GLTFLoader` (có cơ chế `modelCacheMap` tránh tải lại), kết hợp bản đồ chiếu sáng môi trường HDRI (`day_environment.hdr` / `night_environment.hdr`) qua `RGBELoader` + `PMREMGenerator`. Người dùng có thể áp dụng tức thì 11 preset vật liệu PBR (`Da thật`, `Vải & Nỉ`, `Gỗ tự nhiên`, `Mặt đá`), bật thước đo kích thước 3D theo `widthCm × heightCm × depthCm`, chế độ khung dây wireframe, chụp ảnh PNG hoặc mở mã QR xem AR trên thiết bị di động (Hình 4. 2).
  2. **Studio Phòng 3D (`RoomConceptPage.jsx` & `RoomScene3D.jsx`):** Khi người dùng chọn một trong 5 loại không gian (`LIVING_ROOM`, `BEDROOM`, `DINING_ROOM`, `HOME_OFFICE`, `LUXURY_VILLA`) và nhập kích thước tùy chọn, Frontend gọi `GET /api/v1/ai/room-concept`. `RoomLayoutService` quy đổi kích thước thực sang mét và trả về `RoomLayoutResponse` chứa tọa độ `(x, y, z)` và góc xoay `rotationY` từng món đồ. `RoomScene3D` dựng phòng bằng Three.js kèm hiệu ứng `UnrealBloomPass`, Minimap radar 2D, hai chế độ điều khiển *Đi bộ góc nhìn thứ nhất* (va chạm AABB + dốc cầu thang biệt thự 2 tầng) và *Orbit 360°*. Khi hoán đổi một sản phẩm, `POST /api/v1/ai/room-concept/refine` tính toán lại bố cục, và người dùng có thể nhấn *Thêm Toàn Bộ Concept* vào giỏ hàng (Hình 4. 3).

![Wireframe giao diện Chi tiết sản phẩm và Trình xem 3D PBR](../diagrams/fig_4_2_ui_product_3d_viewer.svg)

*Hình 4. 2: Wireframe cấu trúc giao diện Chi tiết Sản phẩm & Trình xem 3D PBR (Minh họa từ ProductDetail.jsx, Furniture3DViewer.jsx)*

![Wireframe giao diện Studio Phòng 3D tương tác](../diagrams/fig_4_3_ui_room_studio_3d.svg)

*Hình 4. 3: Wireframe cấu trúc giao diện Studio Phòng 3D Tương tác (Minh họa từ RoomConceptPage.jsx, RoomScene3D.jsx)*

- **Thành phần liên quan:** `Furniture3DViewer.jsx`, `ProductQuickView3DModal.jsx`, `RoomScene3D.jsx`, `RoomConceptPage.jsx`, `roomTextures.js`, `RoomConceptController`, `RoomLayoutService`, bảng `products` (`width_cm`, `height_cm`, `depth_cm`, `model_3d_url`, `room_placement_role`).
- **Kiểm tra dữ liệu và Xử lý lỗi:** Nếu sản phẩm thiếu mô hình 3D hoặc gặp lỗi tải mạng, `Furniture3DViewer` và `RoomScene3D` tự động ánh xạ sang mô hình theo vai trò (`ROLE_TO_MODEL_MAP`) hoặc tạo hình khối 3D vật lý (`createProceduralFurniture`) khớp kích thước thực để không làm gián đoạn trải nghiệm.

---

## 4.5. Phân hệ Trợ lý AI Chatbot RAG Streaming & Quản trị Tri thức

- **Mục đích chức năng:** Tư vấn nội thất thông minh theo ngữ cảnh sản phẩm thật, chính sách chăm sóc nội thất, tra cứu đơn hàng/voucher trực tiếp và hỗ trợ đa phương thức (Streaming SSE, giọng nói tiếng Việt, nhận diện ảnh phòng).
- **Quy trình hoạt động và Luồng dữ liệu:** `ChatWidget.jsx` gửi yêu cầu tới `POST /api/v1/chat/stream` (hoặc `/chat/message` khi gửi ảnh `imageBase64`). Tại Backend, `ChatController` kiểm tra `ChatRateLimiterService` (tối đa 20 yêu cầu trong 60 giây/client), đối chiếu `ChatFaqCacheService` và bộ lọc ngoài miền `isOutOfDomain`. Sau đó `RagService` kết hợp điểm xếp hạng BM25 ($k_1=1.2, b=0.75$), Vector Cosine 128 chiều và hợp nhất RRF ($K=60$) có thưởng ngân sách để chọn top 4 sản phẩm cùng top 2 tài liệu `KnowledgeDocument`. `GroqChatService` chèn thêm dữ liệu đơn hàng (`PQ-...`) hoặc voucher thực tế từ DB, cập nhật sở thích dài hạn `UserPreference` và phát luồng SSE (`meta` $\rightarrow$ `token` $\rightarrow$ `done`) về giao diện (Hình 4. 4 bên trái).
- **Thành phần liên quan:** `ChatWidget.jsx`, `AiKnowledgeManage.jsx`; `ChatController`, `GroqChatService`, `RagService`, `ChatRateLimiterService`, `ChatFaqCacheService`, `UserPreferenceService`; các bảng `chat_sessions`, `chat_messages`, `knowledge_documents`, `user_preferences`, `products`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** Nếu vượt ngưỡng 20 yêu cầu/phút trả HTTP `429`; nếu không có `GROQ_API_KEY` hoặc API Groq quá tải/lỗi, hệ thống tự động chuyển về `generateSmartFallbackReply` / `generateVisionFallbackReply` và vẫn phát SSE/JSON hợp lệ chứa thẻ sản phẩm RAG thật từ cơ sở dữ liệu.

---

## 4.6. Phân hệ Giỏ hàng, Voucher, Vận chuyển & Thanh toán Đa kênh

- **Mục đích chức năng:** Bảo đảm quy trình thanh toán chính xác từ giỏ hàng biến thể SKU, áp mã giảm giá, tính phí ship theo địa chỉ đến đặt đơn khóa bi quan và đối soát đa cổng thanh toán.
- **Quy trình hoạt động và Luồng dữ liệu:** `Checkout.jsx` gọi `GET /api/v1/orders/shipping-quote` theo địa chỉ người nhận và cho phép chọn 1 trong 5 phương thức (`COD`, `BANKING`, `VNPAY`, `MOMO`, `INSTALLMENT`). Khi gửi `POST /api/v1/orders`, `OrderService.createOrder` mở giao dịch `@Transactional`, dùng `findByIdWithLock()` khóa bi quan `ProductVariant`/`Product`, trừ tồn kho, kiểm tra `VoucherUsage` chống dùng trùng mỗi tài khoản, cộng phí ship, lưu `Order` và xóa giỏ hàng. Nếu chọn `VNPAY`, khách được chuyển tới cổng VNPay ký `HMAC-SHA512`; nếu chọn `BANKING` (VietQR), `VietQRCodeModal.jsx` tự động polling `GET /payments/status/{orderCode}` mỗi 3 giây chờ webhook xác thực `HMAC-SHA256` (Hình 4. 4). Song song, `OrderCleanupScheduler` chạy định kỳ 5 phút để tự động hủy và hoàn kho các đơn online treo `UNPAID` quá 30 phút.

![Wireframe giao diện Chatbot AI và Thanh toán Đa kênh](../diagrams/fig_4_4_ui_chat_checkout_qr.svg)

*Hình 4. 4: Wireframe cấu trúc giao diện Chatbot AI Streaming, Thanh toán Đa kênh & Hóa đơn VAT (Minh họa từ ChatWidget.jsx, Checkout.jsx, VietQRCodeModal.jsx, EInvoiceModal.jsx)*

- **Thành phần liên quan:** `Cart.jsx`, `Checkout.jsx`, `VNPayCallback.jsx`, `VietQRCodeModal.jsx`, `MomoPaymentModal.jsx`, `EInvoiceModal.jsx`; `CartController`, `OrderController`, `PaymentController`, `VoucherController`, `CartService`, `OrderService`, `VnpayService`, `VoucherService`, `ShippingService`, `OrderCleanupScheduler`; các bảng `carts`, `cart_items`, `orders`, `order_items`, `payment_transactions`, `vouchers`, `voucher_usages`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** Phát hiện không đủ tồn kho hoặc voucher không hợp lệ ném `BadRequestException` và rollback toàn bộ transaction; Callback/IPN VNPay kiểm tra chữ ký `vnp_SecureHash` và bảo vệ Idempotency (bỏ qua nếu đơn đã `PAID`); Webhook VietQR từ chối giao dịch thiếu tiền (`amount < totalAmount`).

---

## 4.7. Phân hệ Vận đơn, Hóa đơn VAT, Đánh giá & Đổi trả RMA

- **Mục đích chức năng:** Cung cấp minh bạch sau mua hàng thông qua timeline giao hàng 4 bước, xuất hóa đơn VAT 8% điện tử, đánh giá sản phẩm có kiểm duyệt AI và quy trình đổi trả/bảo hành RMA.
- **Quy trình hoạt động và Luồng dữ liệu:** Tại `OrderHistory.jsx` (Hình 4. 5), khách hàng theo dõi tiến trình 4 bước (`PENDING` $\rightarrow$ `CONFIRMED` $\rightarrow$ `SHIPPING` $\rightarrow$ `COMPLETED`) hiển thị mã vận đơn (`VD-...`) và đơn vị vận chuyển được cập nhật từ `OrderManage.jsx`. Khách hàng có thể xem/in hóa đơn VAT (`EInvoiceModal.jsx`), hủy đơn trước khi giao để hệ thống tự hoàn kho + hoàn voucher, hoặc tạo yêu cầu RMA (`POST /api/v1/returns`) kèm ảnh tải lên qua `/upload/image`. Với bình luận đánh giá (`POST /api/v1/reviews`), `ContentModerationService` lọc ngôn từ vi phạm và `ReviewService` gắn nhãn `isVerifiedPurchase` dựa trên lịch sử mua hàng.

![Wireframe giao diện Theo dõi Vận đơn và Đổi trả RMA](../diagrams/fig_4_5_ui_orders_rma.svg)

*Hình 4. 5: Wireframe cấu trúc giao diện Theo dõi Vận đơn & Yêu cầu Đổi trả RMA 30 ngày (Minh họa từ OrderHistory.jsx)*

- **Thành phần liên quan:** `OrderHistory.jsx`, `EInvoiceModal.jsx`, `OrderManage.jsx`, `ReturnManage.jsx`, `ReviewManage.jsx`; `ReturnRequestController`, `ReviewController`, `ReturnRequestService`, `ReviewService`, `ContentModerationService`; các bảng `orders`, `return_requests`, `product_reviews`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** `ReturnRequestService` từ chối tạo RMA nếu đơn không thuộc chủ sở hữu, chưa `COMPLETED`, đã quá 30 ngày với loại `EXCHANGE`/`RETURN`, hoặc đã tồn tại yêu cầu `PENDING`/`APPROVED`. Bình luận vi phạm quy chuẩn cộng đồng bị lưu trạng thái `REJECTED` và trả thông báo từ chối.

---

## 4.8. Phân hệ Quản trị Tổng quan, RBAC, Audit Log & RAG Benchmark

- **Mục đích chức năng:** Cung cấp trung tâm điều hành 12 phân hệ cho ban quản trị, giám sát biến động dữ liệu qua Audit Log và kiểm chứng khoa học chất lượng truy xuất AI RAG.
- **Quy trình hoạt động và Luồng dữ liệu:** Sau khi qua `ProtectedRoute`, `AdminLayout.jsx` cung cấp thanh điều hướng tới 12 màn hình quản trị. `Dashboard.jsx` (Hình 4. 6) tích hợp 3 tab: Tab *Tổng quan* và *AI Chatbot Analytics* tải dữ liệu từ `/orders/admin/dashboard-stats` và `/admin/analytics`; Tab *A/B Benchmark* gọi song song `GET /api/v1/ai/benchmark?topK=4` và `GET /api/v1/ai/evaluate?topK=4` để đối chiếu trực tiếp thời gian phản hồi, thứ hạng Top-4 và bảng chỉ số `Precision@4`, `Recall@4`, `MRR` giữa 3 thuật toán truy xuất. Mọi tác động quan trọng trên sản phẩm, đơn hàng, voucher, người dùng, RMA và banner đều ghi nhật ký qua `AuditLogService.log` (`REQUIRES_NEW`) để tra cứu tại `AuditLogManage.jsx`.

![Wireframe bảng điều khiển Quản trị và Đánh giá RAG Benchmark](../diagrams/fig_4_6_ui_admin_dashboard_benchmark.svg)

*Hình 4. 6: Wireframe cấu trúc Bảng điều khiển Quản trị & Đánh giá RAG Benchmark (Minh họa từ AdminLayout.jsx, Dashboard.jsx)*

- **Thành phần liên quan:** `AdminLayout.jsx`, `Dashboard.jsx`, `UserManage.jsx`, `AuditLogManage.jsx`, `AiKnowledgeManage.jsx`, `CmsManage.jsx`, `AnalyticsController`, `BenchmarkController`, `AuditLogController`, `UserController`, `AnalyticsService`, `BenchmarkService`, `AuditLogService`.
- **Kiểm tra dữ liệu và Xử lý lỗi:** `UserService.toggleUserStatus` chặn khóa tài khoản mang quyền `ROLE_ADMIN`; `UserService.updateUserRole` chuẩn hóa tiền tố `ROLE_` và kiểm tra danh sách 5 vai trò hợp lệ trước khi ghi xuống DB.

---

## 4.9. Kiểm thử hệ thống và Đánh giá thực nghiệm

### 4.9.1. Kết quả kiểm thử tự động Backend (JUnit 5, Mockito & MockMvc) và Build Frontend

Trong môi trường thực tế của dự án tại thời điểm lập báo cáo, toàn bộ bộ kiểm thử tự động Backend (`mvn -f backend/pom.xml test`) và tiến trình biên dịch đóng gói Frontend (`npm --prefix frontend run build`) đã được thực thi thành công sau chỉnh sửa mã nguồn cuối cùng, đạt kết quả cụ thể như Bảng 4. 2:

*Bảng 4. 2: Kết quả thực thi kiểm thử tự động Backend và Build Frontend thực tế*

| Hạng mục kiểm tra | Công cụ / Lệnh thực thi | Phạm vi / Tệp nguồn kiểm chứng | Kết quả thực tế quan sát |
|---|---|---|---|
| **Backend Test Suite (Tổng)** | `mvn -f backend/pom.xml test` | 10 lớp kiểm thử (`154` source files, `10` test files) | **30/30 Pass** (`Failures: 0, Errors: 0, Skipped: 0`) trong `10.356s` |
| `PaymentControllerTest` | MockMvc + MockitoExtension | API `/payments/status/{code}`, `/webhook/vietqr` | **2/2 Pass** (`3.599s`) |
| `TokenBlacklistServiceTest` | JUnit 5 | Thu hồi JWT còn hạn, tự xóa token hết hạn, null/blank | **3/3 Pass** (`0.013s`) |
| `BenchmarkServiceTest` | JUnit 5 + Mockito | `evaluateRetrievalQuality(4)` & `compareRetrievalMethods` | **2/2 Pass** (`0.545s`) |
| `ContentModerationServiceTest` | JUnit 5 (Offline heuristic) | Duyệt bình luận sạch, chặn thô tục, chặn link/SĐT spam | **3/3 Pass** (`0.052s`) |
| `OrderServiceTest` | JUnit 5 + Mockito | Khóa bi quan Product/Variant, báo thiếu kho, hủy hoàn kho/voucher, TTL 30p | **5/5 Pass** (`0.579s`) |
| `RagServiceTest` | JUnit 5 + Mockito | Khớp truy vấn Sofa/Bàn ăn, build RAG context, Vector 128d Cosine | **4/4 Pass** (`0.037s`) |
| `ReturnRequestServiceTest` | JUnit 5 + Mockito | Tạo RMA hợp lệ trong 30 ngày, chặn đổi trả quá 30 ngày | **2/2 Pass** (`0.096s`) |
| `ShippingServiceTest` | JUnit 5 | Freeship `>=10M`, nội thành `250k`, ngoại tỉnh `650k` | **3/3 Pass** (`0.007s`) |
| `VnpayServiceTest` | JUnit 5 + Mockito | VietQR regex `PQ-`, chặn chuyển thiếu tiền, MoMo webhook | **3/3 Pass** (`0.088s`) |
| `VoucherServiceTest` | JUnit 5 + Mockito | Giảm % có trần `maxDiscount`, giảm tiền cố định, chặn dưới `minOrder` | **3/3 Pass** (`0.088s`) |
| **Frontend Production Build** | `npm --prefix frontend run build` | Vite `v5.4.21` biên dịch toàn bộ ứng dụng React + Three.js | **Thành công** (`1853 modules`, `7.55s`, chunk `three` `574.12 kB`) |

### 4.9.2. Bảng tổng hợp các kịch bản kiểm thử chức năng

Bảng 4. 3 tổng hợp chi tiết các kịch bản kiểm thử cốt lõi trên toàn hệ thống. Tuân thủ nghiêm ngặt nguyên tắc trung thực học thuật: chỉ các ca đã được thực thi bằng kiểm thử tự động JUnit 5 / MockMvc hoặc lệnh build thực tế ở mục 4.9.1 mới được đánh dấu **Pass**; các kịch bản kiểm thử tương tác giao diện/trình duyệt thủ công hoặc tích hợp mạng thật chưa chạy trực tiếp trong phiên kiểm thử cuối cùng được ghi nhận minh bạch là **Not Executed**.

*Bảng 4. 3: Bảng danh sách Test Case kiểm thử hệ thống*

| Mã TC | Tên chức năng | Điều kiện & Dữ liệu đầu vào | Các bước thực hiện | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|---|---|---|---|---|---|---|
| **TC-01** | Đặt hàng khóa bi quan (Sản phẩm thường) | Giỏ hàng có 2 ghế giá 20.000.000đ, tồn kho = 5 | Gọi `OrderService.createOrder` | Khóa `findByIdWithLock`, tồn kho giảm còn 3, tổng tiền = 40.000.000đ, gọi `sendOrderConfirmation` | Khớp hoàn toàn với mong đợi (`OrderServiceTest`) | **Pass** |
| **TC-02** | Chặn đặt hàng khi thiếu tồn kho | Tồn kho = 1, giỏ hàng đặt số lượng = 2 | Gọi `OrderService.createOrder` | Ném ngoại lệ `BadRequestException` và không trừ kho | Ném `BadRequestException` đúng quy định (`OrderServiceTest`) | **Pass** |
| **TC-03** | Đặt hàng biến thể SKU & Trả góp 0% | Biến thể ID `555` tồn kho = 4, `installmentMonths = 6` | Gọi `OrderService.createOrder` | Khóa biến thể `555`, tồn kho biến thể còn 3, tồn kho gốc giữ nguyên 5 | Khớp hoàn toàn với mong đợi (`OrderServiceTest`) | **Pass** |
| **TC-04** | Hủy đơn hàng & Hoàn kho / Hoàn Voucher | Đơn `PQ-261201-9999` áp mã `PHUQUY10`, tồn kho = 5, SL đặt = 2 | Gọi `OrderService.cancelOrder` | Đơn chuyển `CANCELLED`, tồn kho cộng lại thành 7, gọi `revertVoucherUsage` | Đã hoàn kho thành 7 và thu hồi voucher (`OrderServiceTest`) | **Pass** |
| **TC-05** | Thu hồi đơn online treo quá hạn 30 phút | Đơn `VNPAY` trạng thái `PENDING`, `UNPAID` tạo > 30 phút | Chạy `cancelExpiredUnpaidOnlineOrders(30)` | Trả số lượng hủy = 1, đơn về `CANCELLED`, hoàn tồn kho | Trả count = 1, tồn kho phục hồi (`OrderServiceTest`) | **Pass** |
| **TC-06** | Đối soát Webhook VietQR qua nội dung CK | `transferContent = "... PQ-261201-8888"`, `amount = 15.000.000` | Gửi `POST /payments/webhook/vietqr` | Bóc tách mã `PQ-261201-8888`, đơn sang `PAID` + `CONFIRMED`, lưu transaction | Cập nhật thành công (`PaymentControllerTest`, `VnpayServiceTest`) | **Pass** |
| **TC-07** | Chặn Webhook VietQR chuyển thiếu tiền | Đơn cần `15.000.000đ`, Webhook gửi `10.000.000đ` | Gọi `VnpayService.processVietQrWebhook` | Ném `BadRequestException`, đơn giữ nguyên trạng thái `UNPAID` | Chặn thiếu tiền thành công (`VnpayServiceTest`) | **Pass** |
| **TC-08** | Đối soát Webhook MoMo mô phỏng | `orderCode = PQ-261201-8888`, `amount = 15.000.000` | Gọi `VnpayService.processMomoWebhook` | Đơn chuyển `PAID` + `CONFIRMED`, lưu bản ghi `PaymentTransaction` | Cập nhật thành công (`VnpayServiceTest`) | **Pass** |
| **TC-09** | Áp dụng Voucher phần trăm có giới hạn trần | Đơn `20.000.000đ`, mã giảm 10% trần `1.000.000đ` | Gọi `VoucherService.calculateDiscount` | `discountAmount = 1.000.000đ`, `finalAmount = 19.000.000đ` | Tính đúng `1.000.000đ` (`VoucherServiceTest`) | **Pass** |
| **TC-10** | Chặn Voucher chưa đủ giá trị đơn tối thiểu | Đơn `3.000.000đ` < `minOrderValue = 5.000.000đ` | Gọi `VoucherService.calculateDiscount` | Ném `BadRequestException` | Ném ngoại lệ đúng quy định (`VoucherServiceTest`) | **Pass** |
| **TC-11** | Tính phí vận chuyển miễn phí và theo vùng | 3 trường hợp: 15M Đà Nẵng / 3M Thủ Đức / 7.5M Nha Trang | Gọi `ShippingService.calculateShipping` | Lần lượt trả phí `0đ`, `250.000đ`, `650.000đ` | Cả 3 ca đều khớp (`ShippingServiceTest`) | **Pass** |
| **TC-12** | Tạo yêu cầu đổi trả RMA trong 30 ngày | Đơn `COMPLETED` cách 5 ngày, loại `EXCHANGE` | Gọi `ReturnRequestService.createReturnRequest` | Lưu RMA trạng thái `PENDING` và ghi `AuditLog` (`CREATE_RMA`) | Tạo thành công & ghi audit (`ReturnRequestServiceTest`) | **Pass** |
| **TC-13** | Từ chối đổi trả RMA khi đơn quá 30 ngày | Đơn `COMPLETED` cách 45 ngày, loại `EXCHANGE` | Gọi `ReturnRequestService.createReturnRequest` | Ném `BadRequestException` từ chối đổi trả | Ném ngoại lệ đúng chính sách (`ReturnRequestServiceTest`) | **Pass** |
| **TC-14** | Kiểm duyệt đánh giá sạch, thô tục và spam | 3 chuỗi đánh giá mẫu ở chế độ Heuristic | Gọi `ContentModerationService.moderateContent` | Sạch $\rightarrow$ `APPROVED`; thô tục hoặc kèm link/SĐT $\rightarrow$ `REJECTED` | Phân loại đúng 3/3 trường hợp (`ContentModerationServiceTest`) | **Pass** |
| **TC-15** | Thu hồi JWT khi đăng xuất (Token Blacklist) | Token còn hạn 60s, token hết hạn `-1s`, token rỗng | Gọi `blacklistToken` và `isBlacklisted` | Token còn hạn trả `true`; token hết hạn tự xóa trả `false`; rỗng trả `false` | Khớp cả 3 test case (`TokenBlacklistServiceTest`) | **Pass** |
| **TC-16** | Truy xuất Hybrid RAG & Vector Cosine 128d | Tập sản phẩm mock Sofa & Bàn ăn, truy vấn tiếng Việt | Gọi `RagService.retrieveRelevantProducts` & embedding | Top-1 khớp đúng Sofa / Bàn ăn; vector 128 chiều cùng miền có Cosine cao hơn | Khớp 4/4 test (`RagServiceTest`) | **Pass** |
| **TC-17** | Đánh giá IR RAG (`Precision@K`, `Recall@K`, `MRR`) | 5 sản phẩm chuẩn & `topK = 4` | Gọi `BenchmarkService.evaluateRetrievalQuality(4)` | Trả 3 thuật toán (`BM25`, `Dense Vector`, `Hybrid RRF`), giá trị thuộc `[0, 1]`, Hybrid Recall/MRR `> 0.5` | Khớp cả 2 test (`BenchmarkServiceTest`) | **Pass** |
| **TC-18** | Đóng gói sản phẩm Frontend React + Three.js | Toàn bộ mã nguồn `frontend/src` | Chạy `npm --prefix frontend run build` | Biên dịch thành công không lỗi JSX/module | 1853 modules transformed, built in `7.55s` | **Pass** |
| **TC-19** | Hiển thị WebGL RoomScene3D & Walkthrough trên Chrome | Trình duyệt hỗ trợ WebGL truy cập `/phong-3d` | Di chuyển WASD, mở Minimap, đổi món đồ `/refine` | Khung hình mượt, không lỗi WebGL context, cập nhật tổng giá | Chưa kết nối được Chrome DevTools trên máy trạm | **Not Executed** |
| **TC-20** | Luồng thanh toán Sandbox VNPay đầu-cuối trên trình duyệt | Đơn hàng chọn `VNPAY` & thẻ test NCB trên cổng VNPay | Chuyển hướng sang Sandbox VNPay và quay về Callback | Giao dịch `"00"` tự động chuyển đơn sang `PAID` | Chưa kiểm thử tương tác trình duyệt thực tế | **Not Executed** |
| **TC-21** | Streaming Chatbot SSE & Gửi ảnh phòng (Groq Vision) | Có `GROQ_API_KEY` hợp lệ tại thời điểm chạy live | Mở `ChatWidget`, gửi câu hỏi hoặc ảnh phòng | Token SSE hiển thị mượt và trả thẻ sản phẩm gợi ý | Chưa chạy kiểm thử tương tác trình duyệt trực tiếp | **Not Executed** |
