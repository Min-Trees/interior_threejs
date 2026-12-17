# DANH SÁCH CHỨC NĂNG CHI TIẾT CỦA HỆ THỐNG

Tài liệu phân loại toàn bộ các chức năng của hệ thống **Phú Quý Furniture E-Commerce & 3D Studio** theo 3 trạng thái thực tế kiểm chứng từ mã nguồn: **(1) Đã triển khai hoàn chỉnh**, **(2) Đã triển khai mức mô phỏng/có giới hạn**, và **(3) Đề xuất phát triển mở rộng**.

---

## 1. Bảng phân quyền tổng hợp theo vai trò (Role-Based Access Matrix)

| Vai trò (`Role`) | Phạm vi chức năng theo mã nguồn Controller & Frontend | Ghi chú thực thi (`SecurityConfig.java`) |
|---|---|---|
| **Khách vãng lai (Guest)** | Xem trang chủ CMS, duyệt/lọc sản phẩm, xem chi tiết 3D 360° & tùy chỉnh vật liệu, thiết kế phòng 3D (`/phong-3d`), dùng Chatbot AI (giới hạn 20 req/phút), đặt lịch showroom, tra phí vận chuyển, thử áp dụng voucher. | Không yêu cầu JWT (`permitAll`). |
| **Khách hàng (`ROLE_CUSTOMER`)** | Toàn bộ quyền Guest + Quản lý giỏ hàng SKU, đặt hàng (COD/VietQR/VNPay/MoMo/Trả góp), xem hóa đơn VAT điện tử, theo dõi timeline vận đơn, hủy đơn hợp lệ, yêu cầu đổi trả/bảo hành RMA (30 ngày), viết đánh giá sản phẩm, quản lý hồ sơ & đổi mật khẩu. | Yêu cầu JWT hợp lệ (`authenticated()`). |
| **Nhân viên bán hàng (`ROLE_STAFF`)** | Thiết kế trong `@PreAuthorize` cho: xem danh sách đơn hàng (`/orders/admin/all`), cập nhật trạng thái/vận đơn (`/orders/admin/{id}/status`), xem thống kê đơn (`/orders/admin/dashboard-stats`), quản lý RMA (`/admin/returns/**`), quản lý CMS Banner (`/admin/cms/banners/**`). | Endpoint dưới `/api/v1/orders/admin/**` hoạt động; các endpoint dưới `/api/v1/admin/**` đang bị matcher `.requestMatchers("/api/v1/admin/**").hasRole("ADMIN")` chặn trước ở filter URL. |
| **Nhân viên kho (`ROLE_WAREHOUSE`)** | Thiết kế trong `@PreAuthorize` cho: xem đơn hàng, xuất kho/cập nhật trạng thái giao & mã vận đơn (`/orders/admin/**`), duyệt kiểm hàng đổi trả RMA (`/admin/returns/**`). | Tương tự trên: `/orders/admin/**` hoạt động cho `ROLE_WAREHOUSE`; `/admin/returns/**` cần chỉnh lại URL matcher nếu triển khai đa tài khoản kho. |
| **Kế toán (`ROLE_ACCOUNTANT`)** | Thiết kế trong `@PreAuthorize` cho: tra cứu danh sách đơn hàng và số liệu doanh thu/dashboard đơn (`/orders/admin/all`, `/orders/admin/dashboard-stats`). | Hoạt động bình thường dưới `/api/v1/orders/**`. |
| **Quản trị viên (`ROLE_ADMIN`)** | Toàn quyền hệ thống: CRUD sản phẩm/biến thể/mô hình 3D, AI sinh nội dung sản phẩm, CRUD danh mục, quản lý người dùng & cấp vai trò RBAC, quản lý voucher, duyệt/phản hồi đánh giá, xử lý đơn & hoàn tiền VNPay, xử lý RMA, lịch hẹn showroom, tri thức RAG/FAQ, CMS Banner, Audit Log, Analytics & Benchmark RAG. | Toàn quyền mọi route và API. |

---

## 2. Danh mục chức năng theo phân hệ & Trạng thái hoàn thiện

### 2.1. Chức năng đã triển khai hoàn chỉnh trong hệ thống

1. **Xác thực, Bảo mật & Tài khoản:**
   - Đăng ký tài khoản kèm khởi tạo giỏ hàng tự động (`AuthService.register`).
   - Đăng nhập cấp Access Token JWT (24 giờ) + Refresh Token (7 ngày) (`JwtTokenProvider`).
   - Tự động làm mới Access Token qua Axios interceptor khi gặp HTTP `401` (`frontend/src/api/client.js`).
   - Đăng xuất thu hồi JWT thông qua `TokenBlacklistService` và `POST /api/v1/auth/logout`.
   - Bảo vệ chống dò mật khẩu Brute-force: khóa tạm 300 giây sau 5 lần đăng nhập sai liên tiếp (`AuthService.login`).
   - Đổi mật khẩu và khôi phục mật khẩu qua mã OTP 6 số có hiệu lực 15 phút (`PasswordResetToken`).
   - Quản trị người dùng: khóa/mở khóa tài khoản, phân công vai trò RBAC 5 cấp (`UserManage.jsx`, `UserService`).
2. **Storefront, Danh mục & Sản phẩm đa cấu hình:**
   - Trang chủ với Banner chính (`HERO_MAIN`) và dải khuyến mãi (`PROMO_STRIP`) cấu hình động qua CMS (`SiteBanner`, `CmsManage.jsx`), có cache `@Cacheable("banners")`.
   - Bộ lọc sản phẩm động qua JPA `Specification` theo danh mục, khoảng giá hiệu lực, chất liệu, từ khóa, phân trang và sắp xếp (`ProductService.getProducts`).
   - Quản lý Biến thể SKU (`ProductVariant`: mã SKU duy nhất, màu sắc, chất liệu, kích thước, giá riêng, tồn kho riêng), Nhóm tùy chọn (`ProductOption`/`ProductOptionValue` kèm `swatchHex` và `priceDelta`) và Thông số kỹ thuật (`ProductSpecification`).
   - Upload hình ảnh (`<= 15MB`) và mô hình 3D `.glb/.gltf/.bin/.usdz/.obj` (`<= 100MB`) phục vụ qua `/uploads/**` (`FileUploadService`, `WebMvcConfig`).
3. **Trải nghiệm 3D & Phòng 3D Studio (Three.js):**
   - `Furniture3DViewer`: Tải mô hình GLTF/GLB nén Draco, chiếu sáng HDRI Ngày/Đêm (`RGBELoader` + `PMREMGenerator`), đổi 11 preset chất liệu PBR thời gian thực, thước đo kích thước 3D, khung dây wireframe, các góc nhìn chuẩn, chụp ảnh PNG và mã QR xem AR trên điện thoại.
   - `RoomScene3D` & `RoomConceptPage`: Dựng 5 loại không gian (`LIVING_ROOM`, `BEDROOM`, `DINING_ROOM`, `HOME_OFFICE`, và biệt thự 2 tầng `LUXURY_VILLA` 14×9m với cầu thang bộ + tầng lửng), chế độ đi bộ góc nhìn thứ nhất (WASD/Shift/Collision/Joystick mobile) & Orbit 360°, Post-Processing Bloom, Minimap radar dịch chuyển nhanh, bảng màu tường, kích thước phòng tùy chỉnh, lưu/tải thiết kế vào `localStorage`, hoán đổi món đồ qua `RoomLayoutService`, thêm trọn bộ concept vào giỏ hàng.
4. **Giỏ hàng, Thanh toán, Vận chuyển & Vòng đời Đơn hàng:**
   - Giỏ hàng hỗ trợ chọn biến thể SKU cụ thể và kiểm soát tồn kho thực tế (`CartService`).
   - Kiểm tra & áp dụng Voucher theo thời hạn, giá trị tối thiểu, giới hạn tổng lượt và chống dùng trùng mỗi người dùng qua `VoucherUsage`.
   - Báo giá vận chuyển tự động (`ShippingService`): miễn phí từ 10 triệu (toàn quốc) hoặc từ 5 triệu (nội thành HCM/Hà Nội), dưới ngưỡng tính 250.000đ (nội thành) hoặc 650.000đ (đi tỉnh).
   - Tạo đơn hàng sử dụng khóa bi quan `PESSIMISTIC_WRITE` trên sản phẩm/biến thể tránh âm kho khi tranh chấp đồng thời; tự động hoàn kho & hoàn lượt voucher khi hủy đơn hoặc tác vụ nền `OrderCleanupScheduler` thu hồi đơn online chưa thanh toán sau 30 phút.
   - Hỗ trợ 5 hình thức: COD, Chuyển khoản VietQR (tự động polling 3s & webhook xác thực HMAC-SHA256 + regex mã `PQ-...`), VNPay (tạo URL HMAC-SHA512, Callback, IPN Idempotent, QueryDR, Refund), MoMo, Trả góp 0% (3/6/12 tháng).
   - Hỗ trợ xuất hóa đơn VAT điện tử (`EInvoiceModal`) và theo dõi tiến trình giao hàng 4 bước kèm đơn vị vận chuyển/mã vận đơn (`OrderHistory.jsx`, `OrderManage.jsx`).
5. **Hậu mãi, Đánh giá & Quản trị Vận hành:**
   - Yêu cầu đổi trả/bảo hành RMA (`ReturnRequest`): kiểm tra quyền sở hữu, đơn đã hoàn thành, giới hạn đổi trả 30 ngày (hoặc bảo hành 3 năm), chống gửi trùng yêu cầu đang mở (`ReturnManage.jsx`).
   - Đánh giá sản phẩm gắn huy hiệu *Đã mua hàng* (`hasUserPurchasedProduct`), lọc thô tục/spam + AI Groq kiểm duyệt tự động (`ContentModerationService`), cho phép cửa hàng phản hồi (`ReviewManage.jsx`).
   - Đặt lịch hẹn Showroom (`AppointmentManage.jsx`), Nhật ký kiểm toán `AuditLog` ghi bằng giao dịch độc lập `REQUIRES_NEW` (`AuditLogManage.jsx`), giám sát sức khỏe qua Spring Boot Actuator.
6. **Hệ thống AI RAG & Đánh giá Khoa học:**
   - Chatbot AI Streaming SSE (`GroqChatService` + `ChatWidget`) có nhập giọng nói, đọc phản hồi TTS tiếng Việt, phân tích ảnh không gian phòng (Vision), Guardrail chặn câu hỏi ngoài miền nội thất, Rate Limiter 20 req/60s, FAQ Cache 6 câu hỏi phổ biến, Agentic Tooling tra cứu đơn `PQ-...` & voucher thực tế, ghi nhớ sở thích dài hạn (`UserPreferenceService`).
   - Truy xuất lai Hybrid Retrieval: BM25 ($k_1=1.2, b=0.75$) + Vector Cosine (128-dim L2 Hashing) + RRF ($K=60$) + lọc ngân sách; quản trị tài liệu cẩm nang `KnowledgeDocument` (`AiKnowledgeManage.jsx`).
   - Công cụ đo lường khoa học `BenchmarkService`: so sánh A/B thời gian/thứ hạng và tính chỉ số `Precision@K`, `Recall@K`, `MRR` hiển thị trực tiếp trên `Dashboard.jsx`.

---

### 2.2. Chức năng đã triển khai ở mức mô phỏng / còn giới hạn kỹ thuật

| STT | Thành phần | Mô tả hiện trạng thực tế trong mã nguồn |
|---|---|---|
| 1 | **Thanh toán MoMo** | `MomoPaymentModal.jsx` tạo QR qua `api.qrserver.com` và có nút mô phỏng gọi trực tiếp `POST /api/v1/payments/webhook/momo` thay vì tích hợp SDK/Merchant API chính thức của MoMo. |
| 2 | **VNPay QueryDR & Refund** | Có ký HMAC-SHA512 nhưng `queryVnpayTransaction` và `refundVnpayTransaction` trong `VnpayService.java` xử lý đối chiếu/hoàn tiền nội bộ trên `PaymentTransaction` trong DB ở chế độ sandbox, chưa gọi HTTP POST tới API `merchant.html` của VNPay. |
| 3 | **Gửi Email (`EmailService`)** | Hỗ trợ `JavaMailSender` SMTP nhưng khi không cấu hình `MAIL_USERNAME`, hệ thống ghi log console và `AuthController` trả thẳng `sandboxOtp` trong JSON phục vụ kiểm thử. |
| 4 | **Chatbot RAG Embeddings** | Dùng Hashing Vectorizer 128 chiều tự cài đặt trong Java (không phải mô hình neural embedding như `text-embedding-3` hay lưu vector `pgvector` trong DB), nên khả năng hiểu đồng nghĩa ngữ nghĩa thuần túy phụ thuộc vào n-gram ký tự và BM25. |
| 5 | **Analytics Dashboard (`AnalyticsService`)** | Khi số lượng đơn hàng thực tế còn ít, service cộng thêm các hằng số nền (ví dụ doanh thu nền +185 triệu, số đơn tối thiểu 34, số liệu biểu đồ mẫu theo ngày) để hiển thị giao diện phân tích. |
| 6 | **Phân quyền Staff/Warehouse/Accountant trên Admin API** | `SecurityConfig.java` đặt luật URL `/api/v1/admin/** -> hasRole("ADMIN")`, khiến một số `@PreAuthorize("hasAnyRole('ADMIN','STAFF','WAREHOUSE')")` trên `CmsController` và `ReturnRequestController` bị chặn nếu không đăng nhập `ROLE_ADMIN`. |
| 7 | **Một số lỗi liên kết UI Frontend** | (a) `WishlistContext.jsx` kiểm tra `isAuthenticated` không tồn tại trên `AuthContext` nên chỉ lưu `localStorage`; (b) `ComparePage.jsx` và `WishlistPage.jsx` gọi `addToCart(productObj, 1)` thay vì `productObj.id`; (c) Link `/room-concept` ở 3 file không khớp route `/phong-3d`; (d) API AI sinh mô tả/biến thể trong `ProductController` chưa có nút gọi từ giao diện `ProductManage.jsx`. |

---

### 2.3. Chức năng đề xuất phát triển trong tương lai

1. Tích hợp mô hình Neural Text Embedding đa ngôn ngữ (tiếng Việt) kết hợp lưu trữ & chỉ mục HNSW của `pgvector` đã chuẩn bị sẵn trên container PostgreSQL.
2. Nâng cấp `TokenBlacklistService`, `ChatRateLimiterService` và `@Cacheable` sang Redis phân tán để hỗ trợ triển khai đa node (Horizontal Scaling).
3. Bổ sung công cụ quản lý Schema Migration chuẩn mực (**Flyway** hoặc **Liquibase**) thay thế hoàn toàn `ddl-auto: update`, đồng bộ hóa 26 bảng dữ liệu.
4. Sửa dứt điểm các sai lệch nhỏ đã định vị (`SecurityConfig` matcher cho `STAFF`/`WAREHOUSE`, `AuthContext.isAuthenticated`, tham số `addToCart` tại Compare/Wishlist, route `/room-concept`, CORS đọc từ cấu hình).
5. Tích hợp cổng thanh toán MoMo OpenAPI thực tế, API QueryDR/Refund trực tiếp tới VNPay, đơn vị vận chuyển ngoài (GHN/GHTK API), kiểm thử tải với `k6`/`JMeter` và kiểm thử E2E với `Playwright`.
