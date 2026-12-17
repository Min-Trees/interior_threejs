# CHƯƠNG 3. PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

Chương này trình bày toàn bộ quá trình phân tích yêu cầu và thiết kế kỹ thuật cho hệ thống **Phú Quý Furniture E-Commerce & 3D Studio**. Nội dung bao gồm phân tích yêu cầu chức năng theo vai trò, yêu cầu phi chức năng, các quy tắc nghiệp vụ cốt lõi, hệ thống sơ đồ Use Case và đặc tả chi tiết 16 Use Case trọng tâm, sơ đồ hoạt động (Activity Diagram), sơ đồ tuần tự (Sequence Diagram), kiến trúc đa tầng – thành phần – triển khai, mô hình lớp, máy trạng thái và thiết kế cơ sở dữ liệu quan hệ 26 bảng trên PostgreSQL.

---

## 3.1. Phân tích yêu cầu

### 3.1.1. Yêu cầu chức năng thiết yếu

Dựa trên phân tích mã nguồn tầng điều khiển (`Role.java`, `SecurityConfig.java`, 19 REST Controllers) và tầng giao diện (`App.jsx`, `AdminLayout.jsx`), hệ thống phục vụ sáu nhóm tác nhân chính được tổng hợp trong Bảng 3. 1.

*Bảng 3. 1: Bảng phân quyền chức năng của các vai trò trong hệ thống*

| Vai trò (`Role`) | Phạm vi chức năng chính theo thiết kế hệ thống |
|---|---|
| **Khách vãng lai (Guest)** | Xem banner CMS, tìm kiếm/lọc sản phẩm đa tiêu chí, xem thông số & biến thể, xem sản phẩm 3D PBR 360°, trải nghiệm thiết kế Phòng 3D (`/phong-3d`), sử dụng Chatbot AI RAG (giới hạn 20 lượt/phút), đặt lịch hẹn showroom, tra phí vận chuyển, thử áp dụng voucher. |
| **Khách hàng (`ROLE_CUSTOMER`)** | Toàn bộ quyền Khách vãng lai + Quản lý giỏ hàng theo biến thể SKU, áp dụng voucher (tối đa 1 lượt/người), đặt hàng (COD/VietQR/VNPay/MoMo/Trả góp 0%), xuất hóa đơn VAT điện tử, theo dõi timeline vận đơn, hủy đơn hợp lệ, gửi yêu cầu đổi trả/bảo hành RMA (30 ngày / 3 năm), gửi đánh giá sản phẩm, quản lý hồ sơ & đổi mật khẩu. |
| **Nhân viên bán hàng (`ROLE_STAFF`)** | Theo chú thích `@PreAuthorize` tại Controller: Tra cứu danh sách đơn hàng, cập nhật trạng thái/vận đơn (`/orders/admin/**`), xử lý yêu cầu đổi trả RMA (`/admin/returns/**`), quản trị Banner CMS (`/admin/cms/banners/**`). *(Lưu ý: `SecurityConfig` đang giới hạn tiền tố `/api/v1/admin/**` cho `ROLE_ADMIN`)*. |
| **Nhân viên kho (`ROLE_WAREHOUSE`)** | Theo chú thích `@PreAuthorize`: Xem đơn hàng chờ xuất (`/orders/admin/all`), cập nhật trạng thái giao hàng kèm mã vận đơn `VD-...` (`/orders/admin/{id}/status`), kiểm tra và cập nhật trạng thái hàng hoàn trả RMA (`/admin/returns/**`). |
| **Kế toán (`ROLE_ACCOUNTANT`)** | Theo chú thích `@PreAuthorize`: Tra cứu danh sách đơn hàng, đối chiếu trạng thái thanh toán và theo dõi chỉ số doanh thu tổng quan (`/orders/admin/all`, `/orders/admin/dashboard-stats`). |
| **Quản trị viên (`ROLE_ADMIN`)** | Toàn quyền hệ thống: CRUD sản phẩm/biến thể SKU/mô hình 3D & công cụ AI sinh nội dung, CRUD danh mục, quản lý người dùng & cấp vai trò RBAC 5 cấp, quản lý voucher, kiểm duyệt/phản hồi đánh giá, quản lý đơn hàng & hoàn tiền VNPay, xử lý RMA, lịch hẹn showroom, quản trị tri thức RAG/FAQ, CMS Banner, Audit Log, Analytics & Benchmark RAG. |

Chi tiết các nhóm chức năng theo từng phân hệ:
- **Nhóm chức năng Storefront & Khám phá sản phẩm:** Trang chủ hiển thị banner động (`HERO_MAIN`, `PROMO_STRIP`), danh mục sản phẩm nổi bật, lưới sản phẩm đặc trưng; bộ lọc nâng cao theo danh mục, khoảng giá hiệu lực, chất liệu, từ khóa và sắp xếp; trang chi tiết hiển thị biến thể SKU, nhóm tùy chọn swatch màu kèm chênh lệch giá (`priceDelta`), thông số kỹ thuật phân nhóm, danh sách so sánh (tối đa 4 sản phẩm) và danh sách yêu thích.
- **Nhóm chức năng Đồ họa 3D & Phòng 3D Studio:** Trình xem 3D đơn sản phẩm hỗ trợ chiếu sáng HDRI Ngày/Đêm, chuyển đổi 11 chất liệu PBR thời gian thực, thước đo kích thước 3D, khung dây wireframe, chụp ảnh PNG và mã QR xem AR trên di động; không gian Phòng 3D cho phép chọn 5 loại phòng (bao gồm Biệt thự 2 tầng 14m × 9m), tùy chỉnh kích thước phòng, đi bộ góc nhìn thứ nhất có phát hiện va chạm, Minimap radar, hoán đổi sản phẩm tự động (`RoomLayoutService`), lưu/tải cấu hình và thêm toàn bộ concept vào giỏ hàng.
- **Nhóm chức năng Tư vấn AI RAG:** Chatbot truyền tải từng token theo thời gian thực qua SSE, hỗ trợ nhập giọng nói và phát âm TTS tiếng Việt, phân tích ảnh không gian phòng (Vision), truy xuất lai Hybrid (BM25 + Dense Vector 128 chiều + RRF $K=60$), gọi công cụ nội bộ (tra cứu trực tiếp mã đơn `PQ-...` và voucher đang hiệu lực), ghi nhớ sở thích người dùng dài hạn và kiểm soát ngoài miền nội thất.
- **Nhóm chức năng Giao dịch, Thanh toán & Hậu mãi:** Giỏ hàng kiểm tra tồn kho theo biến thể SKU; tính phí vận chuyển theo vùng miền; khóa dòng bi quan DB khi tạo đơn; hỗ trợ thanh toán VNPay (HMAC-SHA512), VietQR (polling 3 giây + HMAC-SHA256), MoMo (modal/webhook mô phỏng), COD và Trả góp 0%; tự động hủy và hoàn kho sau 30 phút đối với đơn online chưa thanh toán; theo dõi timeline 4 bước; hóa đơn VAT; yêu cầu RMA 30 ngày / 3 năm; đánh giá gắn nhãn *Đã mua hàng* có kiểm duyệt AI.

### 3.1.2. Yêu cầu phi chức năng

- **Bảo mật và Toàn vẹn dữ liệu:** Mật khẩu phải được băm bằng BCrypt; phiên làm việc sử dụng JWT phi trạng thái kết hợp thu hồi token khi đăng xuất (`TokenBlacklistService`); bảo vệ chống Brute-force (khóa 300 giây sau 5 lần sai liên tiếp). Mọi giao dịch tài chính VNPay/VietQR bắt buộc xác thực chữ ký HMAC-SHA512 / HMAC-SHA256 và kiểm tra tính duy nhất (idempotency). Các thao tác nhạy cảm của quản trị viên phải được ghi vết độc lập trong `audit_logs` bằng `Propagation.REQUIRES_NEW`.
- **Tính nhất quán đồng thời (Concurrency Control):** Thao tác đặt hàng và hoàn kho sử dụng khóa bi quan mức dòng (`LockModeType.PESSIMISTIC_WRITE`) để ngăn chặn tuyệt đối tình trạng hai khách hàng mua vượt số lượng tồn kho thực tế trong cùng một thời điểm.
- **Hiệu năng và Phản hồi thời gian thực:** Phản hồi Chatbot sử dụng luồng Server-Sent Events (SSE, timeout 120s) giúp hiển thị chữ ngay lập tức; danh mục, sản phẩm nổi bật và banner CMS được lưu bộ nhớ đệm qua `@Cacheable`; tác vụ gửi email OTP và xác nhận đơn chạy bất đồng bộ qua `@Async`.
- **Khả năng mở rộng và Đa thiết bị:** Giao diện đáp ứng (responsive) trên máy tính bàn và thiết bị di động (hỗ trợ cả cần điều khiển cảm ứng `MobileJoystick` trong Phòng 3D), đóng gói sẵn sàng dưới dạng container Docker và hỗ trợ triển khai Railway.

### 3.1.3. Quy tắc nghiệp vụ cốt lõi

1. **Quy tắc Khóa tồn kho và Hoàn kho (`OrderService`, `OrderCleanupScheduler`):** Mọi đơn hàng mới đều trừ tồn kho trên `ProductVariant` (nếu có biến thể) hoặc `Product` dưới khóa `PESSIMISTIC_WRITE`. Nếu khách hàng hủy đơn hợp lệ (trước trạng thái `SHIPPING`), Admin hủy/hoàn tiền hoặc đơn online (`VNPAY`, `BANKING`, `MOMO`) quá **30 phút** chưa thanh toán (`OrderCleanupScheduler` quét mỗi 5 phút), hệ thống tự động cộng hoàn tồn kho và thu hồi lượt dùng voucher.
2. **Quy tắc Voucher (`VoucherService`):** Mã giảm giá chỉ hợp lệ khi `isActive = true`, nằm trong khoảng `[startDate, endDate]`, `usedCount < usageLimit`, `orderAmount >= minOrderValue` và người dùng chưa từng sử dụng mã này trước đó (`VoucherUsageRepository.existsByVoucherIdAndUserId`). Mức giảm theo phần trăm được giới hạn trần bởi `maxDiscountAmount`.
3. **Quy tắc Phí vận chuyển (`ShippingService`):** Miễn phí (`0đ`) cho mọi đơn hàng toàn quốc từ **10.000.000đ** trở lên hoặc đơn nội thành TP. Hồ Chí Minh / Hà Nội từ **5.000.000đ** trở lên; dưới ngưỡng áp dụng **250.000đ** (nội thành, giao 24–48 giờ) hoặc **650.000đ** (ngoại tỉnh, xe tải 3–5 ngày làm việc).
4. **Quy tắc Hậu mãi RMA (`ReturnRequestService`):** Khách hàng chỉ được tạo yêu cầu cho đơn thuộc sở hữu của mình ở trạng thái `COMPLETED` và không có yêu cầu RMA nào đang ở trạng thái `PENDING`/`APPROVED`. Loại `EXCHANGE`/`RETURN` chỉ hợp lệ trong vòng **30 ngày** kể từ ngày tạo đơn; sau 30 ngày hệ thống chỉ tiếp nhận yêu cầu bảo hành (`WARRANTY`).

---

## 3.2. Thiết kế Use Case

### 3.2.1. Sơ đồ Use Case tổng quát

Hình 3. 1 biểu diễn bức tranh tổng quan các tác nhân tham gia và toàn bộ các nhóm Use Case nghiệp vụ của hệ thống Phú Quý Furniture.

![Sơ đồ Use Case tổng quát hệ thống Phú Quý Furniture](../diagrams/fig_3_1_usecase_tong_quat.svg)

*Hình 3. 1: Sơ đồ Use Case tổng quát hệ thống Phú Quý Furniture*

### 3.2.2. Sơ đồ Use Case phân hệ Mua sắm, Thanh toán & Hậu mãi

Hình 3. 2 phân rã chi tiết các trường hợp sử dụng của khách hàng từ quản lý giỏ hàng biến thể, đặt hàng khóa bi quan, áp dụng voucher, thanh toán đa kênh đến hủy đơn, đổi trả và đánh giá sản phẩm kèm các quan hệ `<<include>>` và `<<extend>>`.

![Sơ đồ Use Case phân hệ Mua sắm và Hậu mãi](../diagrams/fig_3_2_usecase_khach_hang.svg)

*Hình 3. 2: Sơ đồ Use Case phân hệ Mua sắm, Thanh toán & Hậu mãi*

### 3.2.3. Sơ đồ Use Case phân hệ Không gian 3D & Trợ lý AI RAG

Hình 3. 3 mô tả các tác vụ đặc thù giúp nâng cao trải nghiệm thị giác (xoay 3D PBR, đổi chất liệu, đo kích thước, AR, thiết kế phòng 3D đi bộ góc nhìn thứ nhất) và tương tác thông minh với Trợ lý AI RAG Streaming & Đặt lịch showroom.

![Sơ đồ Use Case phân hệ Không gian 3D và Trợ lý AI](../diagrams/fig_3_3_usecase_3d_ai.svg)

*Hình 3. 3: Sơ đồ Use Case phân hệ Không gian 3D & Trợ lý AI RAG*

### 3.2.4. Sơ đồ Use Case phân hệ Quản trị viên & Vận hành RBAC

Hình 3. 4 thể hiện phân quyền tác nghiệp giữa nhóm nhân sự vận hành (`Staff`, `Warehouse`, `Accountant`) và Quản trị viên cấp cao (`ROLE_ADMIN`) đối với các chức năng xử lý đơn hàng, RMA, sản phẩm 3D, tri thức RAG, benchmark khoa học và nhật ký kiểm toán.

![Sơ đồ Use Case phân hệ Quản trị và Vận hành RBAC](../diagrams/fig_3_4_usecase_admin.svg)

*Hình 3. 4: Sơ đồ Use Case phân hệ Quản trị viên & Vận hành RBAC*

---

## 3.3. Đặc tả Use Case

Dưới đây trình bày đặc tả chi tiết cho **16 Use Case trọng tâm** (`UC-01` đến `UC-16`) theo chuẩn cấu trúc học thuật gồm Mô tả, Actor, Luồng sự kiện chính, Luồng sự kiện phụ/Ngoại lệ, Tiền điều kiện và Hậu điều kiện, bám sát đúng thông báo và xử lý thực tế trong mã nguồn.

### 3.3.1. Đặc tả Use Case Đăng nhập & Bảo vệ Brute-force (`UC-01`)

*Bảng 3. 2: Bảng đặc tả Use Case UC-01 — Đăng nhập hệ thống*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-01** | **Đăng nhập hệ thống & Bảo vệ chống dò mật khẩu** |
| **Mô tả** | Cho phép người dùng xác thực bằng email và mật khẩu để nhận Access Token JWT (24 giờ) và Refresh Token (7 ngày). |
| **Actor** | Khách hàng, Quản trị viên, Nhân viên vận hành (`Staff`/`Warehouse`/`Accountant`). |
| **Luồng sự kiện chính** | 1. Người dùng truy cập `/login`, nhập `email` và `password` hợp lệ rồi gửi `POST /api/v1/auth/login`.<br>2. `AuthService.login` chuẩn hóa email và kiểm tra bộ đếm Brute-force.<br>3. `AuthenticationManager` đối chiếu mật khẩu băm BCrypt thông qua `CustomUserDetailsService`.<br>4. Kiểm tra trạng thái tài khoản `UserStatus.ACTIVE`.<br>5. Hệ thống xóa bộ đếm sai mật khẩu, sinh Access JWT và Refresh Token trả về cho `AuthContext` lưu `localStorage`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Sai mật khẩu (`BadCredentialsException`):** Tăng bộ đếm sai; trả HTTP `401`. Khi sai tới lần thứ 5, khóa tạm tài khoản trong **300 giây**.<br>**Đang bị khóa Brute-force:** Chặn xác thực và trả lỗi `BadRequestException` báo số giây còn lại.<br>**Tài khoản bị khóa (`BLOCKED`):** Trả lỗi `"Tài khoản của bạn đã bị khóa."`. |
| **Tiền điều kiện** | Tài khoản đã tồn tại trong bảng `users` với định dạng email hợp lệ. |
| **Hậu điều kiện** | Người dùng ở trạng thái đã đăng nhập; mọi request sau đính kèm header `Authorization: Bearer <token>`. |

### 3.3.2. Đặc tả Use Case Đăng xuất & Thu hồi JWT (`UC-02`)

*Bảng 3. 3: Bảng đặc tả Use Case UC-02 — Đăng xuất và Thu hồi JWT*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-02** | **Đăng xuất và Thu hồi JWT (Token Blacklist)** |
| **Mô tả** | Hủy hiệu lực của Access Token hiện tại trên máy chủ ngay khi người dùng đăng xuất, ngăn chặn việc tái sử dụng token nếu bị rò rỉ. |
| **Actor** | Tất cả người dùng đã đăng nhập. |
| **Luồng sự kiện chính** | 1. Người dùng nhấn nút *Đăng xuất* trên thanh điều hướng hoặc Admin sidebar.<br>2. `AuthContext.logout()` gọi `POST /api/v1/auth/logout` kèm Bearer Token.<br>3. `AuthController.logout` xác thực token qua `JwtTokenProvider.validateToken`, trích xuất thời điểm hết hạn `getExpirationMsFromToken`.<br>4. `TokenBlacklistService.blacklistToken` lưu cặp `(token, expiryMs)` vào `ConcurrentHashMap`.<br>5. Frontend xóa `phuquy_token`, `phuquy_refresh_token`, `phuquy_user` khỏi `localStorage`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Token không hợp lệ / hết hạn:** Máy chủ vẫn trả thành công để client dọn sạch phiên cục bộ.<br>**Tái sử dụng token đã logout:** `JwtAuthenticationFilter` phát hiện `isBlacklisted(jwt) == true`, không cấp `SecurityContext` và trả HTTP `401`. |
| **Tiền điều kiện** | Người dùng đang có phiên đăng nhập và Access Token chưa hết hạn. |
| **Hậu điều kiện** | Token bị vô hiệu hóa tới hết thời hạn; phiên client được giải phóng hoàn toàn. |

### 3.3.3. Đặc tả Use Case Khôi phục mật khẩu qua OTP (`UC-03`)

*Bảng 3. 4: Bảng đặc tả Use Case UC-03 — Quên mật khẩu và Đặt lại qua OTP*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-03** | **Khôi phục mật khẩu bằng mã OTP** |
| **Mô tả** | Cho phép người dùng quên mật khẩu yêu cầu mã xác thực OTP 6 chữ số (hiệu lực 15 phút) và đặt lại mật khẩu mới. |
| **Actor** | Khách hàng / Người dùng chưa đăng nhập. |
| **Luồng sự kiện chính** | 1. Người dùng mở modal Quên mật khẩu tại `/login`, nhập email và gửi `POST /api/v1/auth/forgot-password`.<br>2. `AuthService.forgotPassword` tạo mã OTP 6 chữ số (`100000`–`999999`), lưu vào `password_reset_tokens` với `expiresAt = now + 15 phút` và gọi `EmailService.sendPasswordResetOtp` (`@Async`).<br>3. Người dùng nhập OTP và `newPassword` (`>= 6` ký tự) gửi `POST /api/v1/auth/reset-password`.<br>4. Hệ thống kiểm tra bản ghi OTP mới nhất chưa sử dụng và còn hạn, băm mật khẩu mới bằng BCrypt, đánh dấu `used = true` và xóa bộ đếm khóa đăng nhập. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Chưa cấu hình SMTP (`spring.mail.username` trống):** Hệ thống ghi log console và trả `sandboxOtp` trong phản hồi JSON phục vụ kiểm thử.<br>**OTP sai hoặc hết hạn:** Báo lỗi `BadRequestException` và giữ nguyên mật khẩu cũ. |
| **Tiền điều kiện** | Email tồn tại trong hệ thống và tài khoản không ở trạng thái `BLOCKED`. |
| **Hậu điều kiện** | Mật khẩu mới được cập nhật; mã OTP đã sử dụng bị vô hiệu hóa. |

### 3.3.4. Đặc tả Use Case Tìm kiếm và Lọc sản phẩm đa tiêu chí (`UC-04`)

*Bảng 3. 5: Bảng đặc tả Use Case UC-04 — Tìm kiếm và Lọc sản phẩm*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-04** | **Tìm kiếm và Lọc sản phẩm đa tiêu chí** |
| **Mô tả** | Cho phép người dùng tìm sản phẩm theo từ khóa, danh mục, chất liệu, khoảng giá hiệu lực và sắp xếp kết quả phân trang. |
| **Actor** | Khách vãng lai, Khách hàng. |
| **Luồng sự kiện chính** | 1. Người dùng truy cập `/products` hoặc nhập từ khóa ở Navbar.<br>2. Frontend gửi `GET /api/v1/products` với các tham số `categoryId`, `minPrice`, `maxPrice`, `material`, `keyword`, `page`, `size`, `sortBy`, `sortDir`.<br>3. `ProductService.getProducts` xây dựng tiêu chí động `JPA Specification` kết hợp biểu thức `coalesce(discountPrice, price)` cho khoảng giá.<br>4. Trả về `PageResponse<ProductDTO>` kèm thông tin phân trang. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Không có sản phẩm khớp điều kiện:** Trả về danh sách rỗng (`totalElements = 0`), giao diện hiển thị trạng thái rỗng kèm nút đặt lại bộ lọc. |
| **Tiền điều kiện** | Cơ sở dữ liệu có các sản phẩm đang hoạt động (`isActive = true`). |
| **Hậu điều kiện** | Danh sách sản phẩm phù hợp được hiển thị chính xác theo trang và thứ tự sắp xếp. |

### 3.3.5. Đặc tả Use Case Xem sản phẩm 3D 360° & Đổi chất liệu PBR (`UC-05`)

*Bảng 3. 6: Bảng đặc tả Use Case UC-05 — Trải nghiệm mô hình 3D PBR*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-05** | **Xem sản phẩm 3D 360° và Tùy biến chất liệu PBR** |
| **Mô tả** | Hiển thị mô hình nội thất 3D trên trình duyệt với ánh sáng HDRI, cho phép đổi chất liệu bề mặt, đo kích thước 3D và xem AR trên di động. |
| **Actor** | Khách vãng lai, Khách hàng. |
| **Luồng sự kiện chính** | 1. Tại trang chi tiết sản phẩm hoặc modal Xem nhanh 3D, người dùng kích hoạt chế độ `3D 360°`.<br>2. `Furniture3DViewer` khởi tạo WebGLRenderer, tải HDRI môi trường (`/hdri/day_environment.hdr` hoặc `night_environment.hdr`) qua `RGBELoader` + `PMREMGenerator`.<br>3. Giải mã mô hình `.glb`/`.gltf` qua `DRACOLoader` + `GLTFLoader` và lưu bộ nhớ đệm `modelCacheMap`.<br>4. Người dùng xoay/thu phóng `OrbitControls`, chọn 1 trong 11 preset chất liệu (`Da thật`, `Vải & Nỉ`, `Gỗ tự nhiên`, `Mặt đá`), bật/tắt thước đo 3D, chụp ảnh PNG hoặc quét mã QR AR. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Lỗi tải file 3D hoặc sản phẩm chưa có `model3dUrl`:** Bộ ánh xạ tự động khớp theo vai trò/tên sản phẩm hoặc tạo khối hộp 3D đại diện theo đúng tỷ lệ `widthCm × heightCm × depthCm`. |
| **Tiền điều kiện** | Trình duyệt thiết bị hỗ trợ WebGL. |
| **Hậu điều kiện** | Người dùng quan sát được hình khối, tỷ lệ kích thước và phản xạ bề mặt chất liệu trực quan. |

### 3.3.6. Đặc tả Use Case Thiết kế Phòng 3D Tương tác (`UC-06`)

*Bảng 3. 7: Bảng đặc tả Use Case UC-06 — Thiết kế Phòng 3D Studio*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-06** | **Thiết kế không gian Phòng 3D & Hoán đổi nội thất** |
| **Mô tả** | Tự động sắp đặt bộ sản phẩm vào không gian 3D theo loại phòng và kích thước thực tế, hỗ trợ đi bộ góc nhìn thứ nhất và đặt mua trọn bộ. |
| **Actor** | Khách vãng lai, Khách hàng. |
| **Luồng sự kiện chính** | 1. Người dùng mở `/phong-3d`, chọn loại phòng (`LIVING_ROOM`, `BEDROOM`, `DINING_ROOM`, `HOME_OFFICE`, hoặc `LUXURY_VILLA`) và tùy chỉnh kích thước (rộng × dài).<br>2. Gọi `GET /api/v1/ai/room-concept`; `RoomLayoutService` tính toán vị trí `(x, y, z)` và góc xoay `rotationY` theo ràng buộc công thái học.<br>3. `RoomScene3D` kết xuất phòng 3D (có Post-processing Bloom, Minimap radar, điều khiển WASD hoặc Orbit 360°).<br>4. Khi người dùng chọn một món đồ (double-click hoặc phím `[E]`) và bấm *Đổi món khác*, Frontend gọi `POST /api/v1/ai/room-concept/refine` để tính lại bố cục tức thì.<br>5. Người dùng có thể lưu/tải bố cục vào `localStorage` hoặc nhấn *Thêm toàn bộ Concept* vào giỏ hàng. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Kích thước phòng tùy chỉnh vượt giới hạn hoặc quá nhỏ:** Service dùng kích thước chuẩn fallback và giữ khoảng hở an toàn tránh chồng lấn tọa độ. |
| **Tiền điều kiện** | Sản phẩm mẫu đã được gán kích thước 3D và `RoomPlacementRole`. |
| **Hậu điều kiện** | Bản phối cảnh 3D hoàn chỉnh được dựng với tổng giá trị đơn hàng ước tính và lời khuyên kiến trúc. |

### 3.3.7. Đặc tả Use Case Hỏi đáp Chatbot AI RAG Streaming (`UC-07`)

*Bảng 3. 8: Bảng đặc tả Use Case UC-07 — Tư vấn qua Chatbot AI RAG*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-07** | **Hỏi đáp Trợ lý AI RAG Streaming & Tool Calling** |
| **Mô tả** | Cung cấp kênh tư vấn nội thất thông minh theo thời gian thực qua SSE dựa trên dữ liệu sản phẩm thật, kho cẩm nang, tra cứu đơn hàng/voucher và thị giác ảnh phòng. |
| **Actor** | Khách vãng lai, Khách hàng. |
| **Luồng sự kiện chính** | 1. Người dùng mở `ChatWidget`, nhập câu hỏi (hoặc dùng giọng nói `vi-VN`, hoặc tải ảnh phòng).<br>2. `ChatController` kiểm tra `ChatRateLimiterService` (tối đa 20 yêu cầu/60 giây), đối chiếu `ChatFaqCacheService` và bộ lọc ngoài miền `isOutOfDomain`.<br>3. `RagService` thực thi Hybrid Search (BM25 + Dense Vector 128d + RRF $K=60$ + Budget Regex) lấy top 4 sản phẩm và top 2 tài liệu `KnowledgeDocument`.<br>4. `GroqChatService.detectAndExecuteTools` kiểm tra mã đơn `PQ-...` hoặc từ khóa voucher để nạp dữ liệu thực từ PostgreSQL và hồ sơ `UserPreference`.<br>5. Kết nối Groq Cloud `stream=true`, đẩy SSE `event: meta` (kèm thẻ sản phẩm), các `event: token` liên tục và `event: done`, rồi lưu `ChatMessage` vào DB. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Vượt ngưỡng Rate Limit (>20 req/60s):** Trả HTTP `429` yêu cầu chờ.<br>**Hỏi ngoài miền (lập trình, chính trị, thời tiết...):** Guardrail từ chối lịch sự.<br>**Mất kết nối hoặc chưa cấu hình `GROQ_API_KEY`:** Chuyển sang chế độ `generateSmartFallbackReply` tổng hợp trực tiếp dữ liệu RAG tìm được. |
| **Tiền điều kiện** | Hệ thống đã nạp chỉ mục vector sản phẩm và cẩm nang tri thức vào bộ nhớ. |
| **Hậu điều kiện** | Câu trả lời kèm thẻ sản phẩm gợi ý và lịch sử hội thoại được lưu vào `chat_sessions`/`chat_messages`. |

### 3.3.8. Đặc tả Use Case Quản lý Giỏ hàng theo Biến thể SKU (`UC-08`)

*Bảng 3. 9: Bảng đặc tả Use Case UC-08 — Quản lý Giỏ hàng SKU*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-08** | **Thêm và Cập nhật Giỏ hàng theo Biến thể SKU** |
| **Mô tả** | Cho phép khách hàng thêm sản phẩm hoặc biến thể màu sắc/chất liệu cụ thể vào giỏ hàng, gộp số lượng và kiểm soát tồn kho thực tế. |
| **Actor** | Khách hàng đã đăng nhập (`ROLE_CUSTOMER`). |
| **Luồng sự kiện chính** | 1. Khách hàng chọn biến thể SKU (nếu có) và số lượng trên trang chi tiết sản phẩm rồi nhấn *Thêm vào giỏ*.<br>2. Gửi `POST /api/v1/cart/items` (`productId`, `variantId`, `quantity`).<br>3. `CartService.addToCart` kiểm tra trạng thái hoạt động của sản phẩm và tính hợp lệ của `variantId` thuộc đúng sản phẩm đó.<br>4. Kiểm tra tồn kho tối đa (`variant.stockQuantity` hoặc `product.stockQuantity`).<br>5. Nếu cặp `(productId, variantId)` đã có trong giỏ, cộng dồn số lượng và cập nhật giá mới nhất; lưu `cart_items` và trả về `CartDTO`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Chưa đăng nhập:** Giao diện chuyển hướng sang `/login`.<br>**Số lượng vượt quá tồn kho:** Ném `BadRequestException` nêu rõ số lượng còn lại cho phép. |
| **Tiền điều kiện** | Tài khoản đã đăng nhập và có bản ghi `Cart` gắn kèm. |
| **Hậu điều kiện** | Giỏ hàng được cập nhật chính xác đơn giá biến thể và tổng tiền tạm tính. |

### 3.3.9. Đặc tả Use Case Áp dụng Mã giảm giá (`UC-09`)

*Bảng 3. 10: Bảng đặc tả Use Case UC-09 — Áp dụng Mã giảm giá*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-09** | **Kiểm tra và Áp dụng Mã giảm giá (Voucher)** |
| **Mô tả** | Tính toán số tiền được giảm theo phần trăm (có giới hạn trần) hoặc số tiền cố định và ngăn chặn một người dùng sử dụng lặp lại cùng một mã. |
| **Actor** | Khách hàng. |
| **Luồng sự kiện chính** | 1. Khách hàng chọn mã từ danh sách voucher công khai (`GET /api/v1/vouchers`) hoặc nhập mã tại Giỏ hàng / Checkout.<br>2. Gửi `POST /api/v1/vouchers/apply` kèm `code` và `orderAmount`.<br>3. `VoucherService.calculateDiscount` kiểm tra `isActive`, thời hạn `[startDate, endDate]`, `usedCount < usageLimit`, `orderAmount >= minOrderValue` và kiểm tra bảng `voucher_usages` theo `(voucherId, userId)`.<br>4. Tính `discountAmount` (`PERCENTAGE` làm tròn `HALF_UP` và giới hạn bởi `maxDiscountAmount`; hoặc `FIXED_AMOUNT`) và trả `ApplyVoucherResponse`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Đã dùng trước đó / Hết lượt / Chưa đạt đơn tối thiểu / Hết hạn:** Trả `BadRequestException` với thông báo lý do cụ thể. |
| **Tiền điều kiện** | Mã giảm giá tồn tại và giỏ hàng có tổng tiền `> 0`. |
| **Hậu điều kiện** | Hiển thị mức giảm chính xác trước khi khách hàng xác nhận đặt đơn. |

### 3.3.10. Đặc tả Use Case Tạo Đơn hàng Khóa Bi quan (`UC-10`)

*Bảng 3. 11: Bảng đặc tả Use Case UC-10 — Đặt hàng với Khóa Bi quan DB*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-10** | **Tạo Đơn hàng (Khóa dòng Bi quan, VAT & Shipping)** |
| **Mô tả** | Chuyển giỏ hàng thành đơn hàng chính thức dưới giao dịch `@Transactional`, đảm bảo trừ tồn kho an toàn khi tranh chấp đồng thời, lưu thông tin VAT và kích hoạt thanh toán. |
| **Actor** | Khách hàng đã đăng nhập (`ROLE_CUSTOMER`). |
| **Luồng sự kiện chính** | 1. Tại `/checkout`, khách điền người nhận, địa chỉ (tự động báo giá ship qua `/orders/shipping-quote`), chọn bật/tắt Hóa đơn VAT (`companyName`, `taxCode`, `invoiceEmail`) và phương thức thanh toán (`COD`, `BANKING`, `VNPAY`, `MOMO`, `INSTALLMENT`).<br>2. Gửi `POST /api/v1/orders`.<br>3. `OrderService.createOrder` duyệt từng mục giỏ, gọi `findByIdWithLock()` (`PESSIMISTIC_WRITE`) để khóa dòng sản phẩm/biến thể trên PostgreSQL và trừ tồn kho.<br>4. Xác thực lại và ghi nhận `VoucherUsage` (nếu có mã), cộng phí `ShippingService`, lưu `Order` + `OrderItem` snapshot, xóa sạch `CartItem`.<br>5. Gửi email xác nhận bất đồng bộ `@Async`. Nếu chọn `VNPAY`, sinh `paymentUrl` trả kèm trong `OrderDTO`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Giỏ hàng trống hoặc hết tồn kho sau khi khóa dòng:** Rollback toàn bộ giao dịch, không phát sinh đơn hàng hay trừ voucher.<br>**Lỗi kết nối tạo URL VNPay:** Đơn hàng vẫn được lưu ở trạng thái `PENDING` (`UNPAID`) để khách thanh toán lại sau. |
| **Tiền điều kiện** | Người dùng đã đăng nhập và giỏ hàng có ít nhất 1 sản phẩm hợp lệ. |
| **Hậu điều kiện** | Đơn hàng có mã `PQ-yyMMddHHmm-XXXX` được lưu, tồn kho đã trừ và giỏ hàng được làm trống. |

### 3.3.11. Đặc tả Use Case Thanh toán qua Cổng VNPay (`UC-11`)

*Bảng 3. 12: Bảng đặc tả Use Case UC-11 — Thanh toán trực tuyến VNPay 2.1.0*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-11** | **Thanh toán trực tuyến qua Cổng VNPay (HMAC-SHA512 & IPN)** |
| **Mô tả** | Chuyển hướng khách hàng sang cổng VNPay thanh toán, sau đó xác thực chữ ký HMAC-SHA512 từ Callback/IPN để tự động xác nhận đơn hàng. |
| **Actor** | Khách hàng, VNPay Sandbox Gateway. |
| **Luồng sự kiện chính** | 1. Sau khi tạo đơn với `paymentMethod = VNPAY`, trình duyệt chuyển hướng đến `paymentUrl` đã ký `HmacSHA512`.<br>2. Khách thực hiện thanh toán thẻ/QR trên VNPay Sandbox.<br>3. VNPay trả kết quả về `ReturnUrl` (`/payment/vnpay/callback`) và gọi `GET /api/v1/payments/vnpay/ipn`.<br>4. `VnpayService.processCallback` sắp xếp tham số theo alphabet, tính lại `hmacSHA512(hashSecret, hashData)` và kiểm tra khớp chữ ký.<br>5. Kiểm tra Idempotency (nếu đã `PAID` và mã `"00"` thì trả thành công ngay); ngược lại chuyển đơn sang `PAID` + `CONFIRMED` và lưu `PaymentTransaction`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Sai chữ ký (`Invalid Signature`):** Từ chối cập nhật đơn, trả mã lỗi `97` cho IPN.<br>**Khách hủy giao dịch (`vnp_ResponseCode != "00"`):** Lưu giao dịch thất bại `FAILED`, giữ `paymentStatus = UNPAID`. |
| **Tiền điều kiện** | Đơn hàng đã tạo hợp lệ ở trạng thái chờ thanh toán. |
| **Hậu điều kiện** | Trạng thái thanh toán và lịch sử giao dịch được ghi nhận nhất quán, không bị ghi trùng giữa Callback và IPN. |

### 3.3.12. Đặc tả Use Case Thanh toán VietQR Polling tự động (`UC-12`)

*Bảng 3. 13: Bảng đặc tả Use Case UC-12 — Thanh toán VietQR và Đối soát Webhook*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-12** | **Thanh toán VietQR Napas247 & Đối soát Webhook** |
| **Mô tả** | Hiển thị mã QR chuyển khoản đúng số tiền và nội dung mã đơn, đồng thời tự động kiểm tra trạng thái thanh toán mỗi 3 giây cho đến khi nhận Webhook xác nhận. |
| **Actor** | Khách hàng, Hệ thống Webhook ngân hàng (`VietQR`). |
| **Luồng sự kiện chính** | 1. Khách chọn `BANKING` khi đặt hàng; `VietQRCodeModal` mở bộ đếm ngược 15 phút và hiển thị mã QR kèm `orderCode`.<br>2. Giao diện chạy vòng lặp `setInterval(3000ms)` gọi `GET /api/v1/payments/status/{orderCode}`.<br>3. Khi có biến động số dư, dịch vụ trung gian gửi `POST /api/v1/payments/webhook/vietqr`.<br>4. `VnpayService.processVietQrWebhook` xác thực `HMAC-SHA256` (nếu cấu hình `VIETQR_CHECKSUM_KEY`), trích xuất mã đơn `PQ-[-_\\d]+` từ nội dung chuyển khoản và đối chiếu số tiền `>= totalAmount`.<br>5. Cập nhật đơn thành `PAID` + `CONFIRMED`, lưu `PaymentTransaction`; vòng poll kế tiếp chuyển hướng khách sang `/orders`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Chữ ký Webhook sai hoặc chuyển thiếu tiền:** Ném `BadRequestException`, giữ đơn ở `UNPAID`.<br>**Hết 30 phút chưa chuyển khoản:** `OrderCleanupScheduler` tự động hủy đơn và hoàn kho. |
| **Tiền điều kiện** | Đơn hàng đã tạo thành công ở phương thức `BANKING`. |
| **Hậu điều kiện** | Đơn hàng được gạch nợ tự động mà không cần thu ngân đối soát thủ công. |

### 3.3.13. Đặc tả Use Case Hủy đơn hàng & Tự động Hoàn kho (`UC-13`)

*Bảng 3. 14: Bảng đặc tả Use Case UC-13 — Hủy đơn hàng và Hoàn kho / Hoàn Voucher*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-13** | **Hủy đơn hàng và Hoàn trả Tồn kho / Voucher** |
| **Mô tả** | Cho phép chủ đơn hàng (hoặc Admin/Tác vụ tự động) hủy đơn chưa giao, đồng thời cộng trả lại tồn kho sản phẩm/biến thể và giải phóng lượt dùng voucher. |
| **Actor** | Khách hàng, Quản trị viên, `OrderCleanupScheduler`. |
| **Luồng sự kiện chính** | 1. Tại `/orders`, khách chọn hủy đơn (hoặc Admin đổi trạng thái sang `CANCELLED`, hoặc Cron phát hiện đơn online quá 30 phút).<br>2. `OrderService.cancelOrder` kiểm tra quyền sở hữu và xác nhận đơn chưa ở trạng thái `SHIPPING`, `COMPLETED`, `CANCELLED`.<br>3. Đổi trạng thái đơn sang `CANCELLED` và ghi lý do vào `note`.<br>4. Gọi `restoreStockAndVoucher`: khóa bi quan từng sản phẩm/biến thể, cộng hoàn số lượng đã đặt và gọi `voucherService.revertVoucherUsage`.<br>5. Ghi `AuditLog` (`CANCEL_ORDER` hoặc `AUTO_CANCEL_EXPIRED`). |
| **Luồng sự kiện phụ / Ngoại lệ** | **Đơn đang giao hoặc đã hoàn tất (`SHIPPING`/`COMPLETED`):** Hệ thống từ chối hủy và hướng dẫn khách tạo yêu cầu đổi trả RMA sau khi nhận hàng.<br>**Không phải chủ sở hữu:** Ném `BadRequestException` từ chối thao tác. |
| **Tiền điều kiện** | Đơn hàng tồn tại trong CSDL. |
| **Hậu điều kiện** | Tồn kho và lượt dùng voucher được khôi phục nguyên vẹn. |

### 3.3.14. Đặc tả Use Case Yêu cầu Đổi trả / Bảo hành RMA (`UC-14`)

*Bảng 3. 15: Bảng đặc tả Use Case UC-14 — Gửi và Xử lý Yêu cầu RMA*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-14** | **Gửi và Xử lý Yêu cầu Đổi trả / Bảo hành (RMA)** |
| **Mô tả** | Cho phép khách hàng gửi yêu cầu đổi hàng, hoàn trả trong vòng 30 ngày hoặc bảo hành 3 năm kèm ảnh minh chứng để nhân sự vận hành xét duyệt. |
| **Actor** | Khách hàng, Quản trị viên / Staff / Warehouse. |
| **Luồng sự kiện chính** | 1. Tại `/orders`, với đơn `COMPLETED`, khách mở modal RMA, tải ảnh minh chứng (`POST /api/v1/upload/image`), chọn loại (`EXCHANGE`, `RETURN`, `WARRANTY`) và nhập lý do.<br>2. Gửi `POST /api/v1/returns`.<br>3. `ReturnRequestService` kiểm tra chủ sở hữu, trạng thái `COMPLETED`, quy tắc thời hạn 30 ngày (nếu không phải `WARRANTY`) và kiểm tra chưa có RMA nào đang mở (`PENDING`/`APPROVED`).<br>4. Lưu `ReturnRequest` ở `PENDING`, ghi AuditLog `CREATE_RMA`.<br>5. Quản trị viên tại `/admin/returns` duyệt (`APPROVED`), từ chối (`REJECTED`) hoặc hoàn tất (`COMPLETED`) kèm ghi chú phản hồi. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Đơn quá 30 ngày khi chọn Đổi/Trả:** Chặn tạo và gợi ý chọn loại Bảo hành `WARRANTY`.<br>**Đã có RMA đang xử lý cho đơn này:** Chặn tạo trùng lặp. |
| **Tiền điều kiện** | Đơn hàng đã chuyển sang trạng thái `COMPLETED`. |
| **Hậu điều kiện** | Yêu cầu RMA được lưu vết minh bạch và cập nhật tiến độ xử lý tới khách hàng. |

### 3.3.15. Đặc tả Use Case Đánh giá Sản phẩm & Kiểm duyệt AI (`UC-15`)

*Bảng 3. 16: Bảng đặc tả Use Case UC-15 — Gửi Đánh giá Verified Purchase và Kiểm duyệt AI*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-15** | **Đánh giá Sản phẩm (Verified Purchase) và Kiểm duyệt AI** |
| **Mô tả** | Xác minh người đánh giá đã từng mua sản phẩm, tự động kiểm duyệt ngôn từ thô tục/spam bằng heuristic kết hợp Groq AI và hỗ trợ cửa hàng phản hồi. |
| **Actor** | Khách hàng, Quản trị viên. |
| **Luồng sự kiện chính** | 1. Khách hàng nhập số sao (1–5) và bình luận gửi `POST /api/v1/reviews`.<br>2. `ContentModerationService.moderateContent` kiểm tra biểu thức chính quy từ cấm/số điện thoại/link rác; nếu hợp lệ gọi tiếp Groq AI (`temperature = 0.0`, định dạng JSON) phân loại `APPROVED` hoặc `REJECTED`.<br>3. `ReviewService` kiểm tra `hasUserPurchasedProduct(userId, productId)` để gắn cờ `isVerifiedPurchase`.<br>4. Lưu bản ghi vào `product_reviews`. Nếu `APPROVED`, hiển thị công khai kèm huy hiệu *Đã mua hàng*; Admin có thể phản hồi qua `/admin/reviews/{id}/reply`. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Bình luận chứa từ thô tục hoặc spam:** Lưu trạng thái `REJECTED` kèm lý do vào DB để kiểm toán và trả lỗi `BadRequestException` thông báo từ chối đăng công khai.<br>**Groq API không khả dụng:** Bộ lọc quy tắc Heuristic đảm bảo vẫn chặn được từ cấm/spam và cho qua đánh giá hợp lệ. |
| **Tiền điều kiện** | Khách hàng đã đăng nhập và sản phẩm tồn tại. |
| **Hậu điều kiện** | Chỉ các đánh giá sạch mới hiển thị công khai trên trang chi tiết sản phẩm. |

### 3.3.16. Đặc tả Use Case Quản trị Tri thức RAG & Đánh giá Benchmark (`UC-16`)

*Bảng 3. 17: Bảng đặc tả Use Case UC-16 — Quản trị Tri thức RAG & Đo lường Khoa học IR*

| Thành phần | Nội dung đặc tả |
|---|---|
| **UC-16** | **Quản trị Tri thức RAG và Đánh giá Chỉ số Benchmark IR** |
| **Mô tả** | Cho phép Quản trị viên nạp/xóa tài liệu cẩm nang vào kho vector RAG, đồng bộ embedding sản phẩm và chạy thực nghiệm so sánh BM25, Vector Cosine, Hybrid RRF. |
| **Actor** | Quản trị viên (`ROLE_ADMIN`). |
| **Luồng sự kiện chính** | 1. Tại `/admin/ai-knowledge`, Admin nhập tài liệu text hoặc tải file `.txt/.md/.csv` gửi `POST /api/v1/chat/admin/knowledge[/upload]`, hoặc nhấn *Đồng bộ Vector RAG* (`POST /api/v1/ai/sync-embeddings`).<br>2. `RagService` sinh vector 128 chiều L2-normalized, lưu `KnowledgeDocument`/`Product` và cập nhật bộ nhớ đệm vector.<br>3. Tại tab *A/B Benchmark* trên `/admin`, Admin nhập truy vấn kiểm thử; Frontend gọi song song `GET /api/v1/ai/benchmark` và `GET /api/v1/ai/evaluate?topK=4`.<br>4. `BenchmarkService` tính thời gian phản hồi (ms), danh sách xếp hạng từng thuật toán và bảng chỉ số `Precision@4`, `Recall@4`, `MRR` trên 5 truy vấn chuẩn. |
| **Luồng sự kiện phụ / Ngoại lệ** | **Truy vấn kiểm thử rỗng hoặc chưa có sản phẩm khớp từ khóa ground-truth:** Bỏ qua truy vấn không có ground-truth và trả giá trị `0.0` an toàn (không chia cho 0). |
| **Tiền điều kiện** | Người dùng đăng nhập quyền `ROLE_ADMIN`. |
| **Hậu điều kiện** | Kho tri thức AI được cập nhật tức thì vào Chatbot và số liệu đánh giá IR hiển thị trực quan. |

---

## 3.4. Sơ đồ hoạt động và Lưu đồ Thuật toán (Activity Diagrams & Flowcharts)

### 3.4.1. Sơ đồ hoạt động Đặt hàng Khóa Bi quan & Thu hồi quá hạn 30 phút

Hình 3. 5 mô tả luồng kiểm tra, khóa dòng dữ liệu `SELECT ... FOR UPDATE`, áp dụng voucher, tính phí vận chuyển và nhánh thu hồi tồn kho tự động sau 30 phút đối với đơn thanh toán trực tuyến bị bỏ dở.

![Sơ đồ hoạt động Đặt hàng khóa bi quan và Thu hồi 30 phút](../diagrams/fig_3_11_activity_order_lock.svg)

*Hình 3. 5: Sơ đồ hoạt động Đặt hàng khóa bi quan & Thu hồi quá hạn 30 phút*

### 3.4.2. Sơ đồ hoạt động Đối soát Thanh toán & Quy trình Đổi trả RMA

Hình 3. 6 trình bày song song hai quy trình tài chính – hậu mãi có độ rủi ro cao: kiểm tra chữ ký bảo mật + idempotency khi cổng thanh toán gửi phản hồi và quy trình xác thực giới hạn 30 ngày cho yêu cầu đổi trả hàng.

![Sơ đồ hoạt động Đối soát thanh toán và Quy trình RMA](../diagrams/fig_3_12_activity_payment_rma.svg)

*Hình 3. 6: Sơ đồ hoạt động Đối soát thanh toán & Quy trình đổi trả RMA 30 ngày*

### 3.4.3. Lưu đồ thuật toán Chatbot AI Hybrid RAG & Streaming SSE

Hình 3. 7 minh họa đường ống xử lý câu hỏi qua 4 lớp lọc bảo vệ và tăng cường tri thức trước khi truyền token qua giao thức Server-Sent Events tới trình duyệt khách hàng.

![Lưu đồ thuật toán Chatbot AI Hybrid RAG Streaming](../diagrams/fig_3_13_activity_ai_rag.svg)

*Hình 3. 7: Lưu đồ thuật toán Chatbot AI Hybrid RAG & Streaming SSE*

### 3.4.4. Lưu đồ thuật toán Sắp đặt Không gian Phòng 3D tự động

Hình 3. 8 chi tiết hóa thuật toán quy đổi kích thước thực tế từ centimet sang mét, ánh xạ vai trò đồ nội thất (`RoomPlacementRole`) và phân nhánh tọa độ cho phòng đơn tầng so với biệt thự hai tầng trong `RoomLayoutService`.

![Lưu đồ thuật toán Sắp đặt không gian phòng 3D](../diagrams/fig_3_14_flowchart_room3d.svg)

*Hình 3. 8: Lưu đồ thuật toán Sắp đặt không gian phòng 3D (RoomLayoutService)*

---

## 3.5. Sơ đồ tuần tự (Sequence Diagrams)

### 3.5.1. Sơ đồ tuần tự Xác thực JWT, Làm mới Token & Đăng xuất Blacklist

Hình 3. 9 mô tả sự phối hợp giữa Axios Interceptor phía Client và `AuthService`, `JwtAuthenticationFilter`, `TokenBlacklistService` phía Backend trong cả ba tình huống: đăng nhập có Brute-force lock, tự động làm mới token khi gặp mã `401`, và thu hồi token khi đăng xuất.

![Sơ đồ tuần tự Xác thực JWT và Thu hồi Blacklist](../diagrams/fig_3_15_sequence_auth_jwt.svg)

*Hình 3. 9: Sơ đồ tuần tự Xác thực JWT, Brute-force Lock & Logout Blacklist*

### 3.5.2. Sơ đồ tuần tự Tạo Đơn hàng Khóa Bi quan & Khởi tạo VNPay

Hình 3. 10 thể hiện trình tự trao đổi thông điệp bên trong giao dịch `@Transactional` của `OrderService.createOrder`, nhấn mạnh bước khóa dòng bi quan trên bảng `products` / `product_variants` trước khi trừ tồn kho và ký URL thanh toán VNPay.

![Sơ đồ tuần tự Tạo đơn hàng khóa bi quan](../diagrams/fig_3_16_sequence_order_pessimistic.svg)

*Hình 3. 10: Sơ đồ tuần tự Tạo đơn hàng khóa bi quan & Khởi tạo thanh toán VNPay*

### 3.5.3. Sơ đồ tuần tự Đối soát VNPay IPN & VietQR Polling

Hình 3. 11 đối chiếu cơ chế bất đồng bộ kép bảo đảm đơn hàng không bao giờ bị cập nhật sai hoặc trùng lặp: luồng IPN/Callback sử dụng chữ ký HMAC-SHA512 của VNPay và luồng VietQR kết hợp Frontend polling 3 giây với HMAC-SHA256 webhook.

![Sơ đồ tuần tự Đối soát VNPay IPN và VietQR Polling](../diagrams/fig_3_17_sequence_vnpay_vietqr.svg)

*Hình 3. 11: Sơ đồ tuần tự Đối soát VNPay IPN (HMAC-SHA512) & VietQR Polling*

### 3.5.4. Sơ đồ tuần tự Chatbot AI Streaming SSE & Tool Calling

Hình 3. 12 trình bày trình tự thực thi khi khách hàng gửi yêu cầu tư vấn: từ lấy ngữ cảnh Hybrid RAG, gọi công cụ đọc đơn hàng/voucher thực tế, đẩy sự kiện `meta`, đọc từng token stream từ Groq API cho tới phát các sự kiện `token` và `done`.

![Sơ đồ tuần tự Chatbot AI Streaming SSE](../diagrams/fig_3_18_sequence_rag_streaming.svg)

*Hình 3. 12: Sơ đồ tuần tự Chatbot AI Streaming SSE & Agentic Tooling*

---

## 3.6. Thiết kế Kiến trúc, Thành phần, Lớp và Trạng thái

### 3.6.1. Sơ đồ Ngữ cảnh (System Context) và Kiến trúc Tổng thể

Hình 3. 13 xác định ranh giới hệ thống Phú Quý Furniture với các nhóm tác nhân người dùng và 4 hệ thống bên ngoài (Groq Cloud AI, VNPay Sandbox, VietQR/MoMo Webhook, SMTP Mail). Hình 3. 14 đi sâu vào kiến trúc tổng thể kết nối SPA React + Three.js qua Proxy tới cụm dịch vụ Spring Boot.

![Sơ đồ Ngữ cảnh hệ thống](../diagrams/fig_3_5_system_context.svg)

*Hình 3. 13: Sơ đồ Ngữ cảnh Hệ thống (System Context Diagram)*

![Sơ đồ Kiến trúc tổng thể và Giao tiếp API](../diagrams/fig_3_6_system_architecture.svg)

*Hình 3. 14: Kiến trúc Tổng thể và Giao tiếp API Hệ thống*

### 3.6.2. Kiến trúc Phân tầng Backend và Kiến trúc Frontend SPA

Hình 3. 15 chi tiết hóa 5 tầng kiến trúc bên trong gói `com.phuquy.furniture` từ lớp lọc bảo mật tới lớp thực thể JPA; Hình 3. 16 mô tả cấu trúc Frontend React 18 chia theo 4 Provider ngữ cảnh, tầng Axios Client, cụm trang khách hàng tích hợp WebGL và cụm 12 trang quản trị được bảo vệ.

![Kiến trúc phân tầng Backend Spring Boot](../diagrams/fig_3_7_backend_layered.svg)

*Hình 3. 15: Kiến trúc Phân tầng và Tổ chức Module Backend*

![Kiến trúc Frontend SPA và Động cơ 3D](../diagrams/fig_3_8_frontend_architecture.svg)

*Hình 3. 16: Kiến trúc Frontend SPA và Động cơ Đồ họa 3D*

### 3.6.3. Sơ đồ Luồng Dữ liệu (DFD mức 0 & mức 1) và Kiến trúc Triển khai

Hình 3. 17 theo dõi dòng chảy dữ liệu qua 4 tiến trình chính và 4 kho lưu trữ (`D1`–`D4`). Hình 3. 18 trình bày mô hình triển khai container hóa bằng Docker Compose và Railway PaaS cùng phân tách các nhóm biến môi trường bảo mật.

![Sơ đồ Luồng Dữ liệu DFD mức 0 và 1](../diagrams/fig_3_9_dfd_level0_1.svg)

*Hình 3. 17: Sơ đồ Luồng Dữ liệu (DFD mức 0 và mức 1)*

![Sơ đồ Triển khai Docker Compose và Railway](../diagrams/fig_3_10_deployment_env.svg)

*Hình 3. 18: Kiến trúc Triển khai (Docker Compose / Railway) & Cấu hình Môi trường*

### 3.6.4. Sơ đồ Lớp miền (Class Diagram) và Sơ đồ Trạng thái (State Diagram)

Hình 3. 19 khái quát hóa cấu trúc lớp miền trọng tâm gồm thuộc tính chính, phương thức nghiệp vụ và bản số liên kết; Hình 3. 20 mô tả máy trạng thái chuyển tiếp hợp lệ của thực thể `Order` (`PENDING`, `CONFIRMED`, `SHIPPING`, `COMPLETED`, `CANCELLED`) và `ReturnRequest` (`PENDING`, `APPROVED`, `REJECTED`, `COMPLETED`).

![Sơ đồ Lớp miền nghiệp vụ cốt lõi](../diagrams/fig_3_19_class_diagram.svg)

*Hình 3. 19: Sơ đồ Lớp miền nghiệp vụ cốt lõi (UML Class Diagram)*

![Sơ đồ Trạng thái vòng đời Order và ReturnRequest](../diagrams/fig_3_20_state_order_rma.svg)

*Hình 3. 20: Sơ đồ Trạng thái (State Diagrams): Order & ReturnRequest*

---

## 3.7. Thiết kế Cơ sở dữ liệu

### 3.7.1. Mô hình Cơ sở dữ liệu Tổng thể và Phân rã theo Phân hệ

Cơ sở dữ liệu của hệ thống gồm **26 bảng quan hệ** lưu trữ trên PostgreSQL (kèm 1 kiểu liệt kê `RoomPlacementRole` ánh xạ chuỗi trong bảng `products`). Hình 3. 21 trình bày sơ đồ Thực thể Quan hệ (ERD) tổng thể phân vùng theo 5 miền nghiệp vụ. Tiếp theo, các Hình 3. 22, Hình 3. 23 và Hình 3. 24 thể hiện mô hình dữ liệu vật lý chi tiết đầy đủ tên cột, kiểu dữ liệu (`BIGINT`, `VARCHAR`, `NUMERIC(12,2)`, `TEXT`, `BOOLEAN`, `TIMESTAMP`), khóa chính (`PK`), khóa ngoại (`FK`), ràng buộc duy nhất (`UQ`) và không rỗng (`NN`) cho từng phân hệ.

![Sơ đồ Thực thể Quan hệ tổng thể 26 bảng](../diagrams/fig_3_21_erd_tong_the.svg)

*Hình 3. 21: Sơ đồ Thực thể Quan hệ Tổng thể (ERD — 26 Bảng PostgreSQL)*

![Mô hình vật lý phân hệ Người dùng và Sản phẩm 3D/SKU](../diagrams/fig_3_22_erd_product_user.svg)

*Hình 3. 22: Mô hình Vật lý chi tiết: Người dùng, RBAC & Sản phẩm đa biến thể 3D/SKU*

![Mô hình vật lý phân hệ Giỏ hàng, Đơn hàng, Thanh toán và RMA](../diagrams/fig_3_23_erd_order_payment.svg)

*Hình 3. 23: Mô hình Vật lý chi tiết: Giỏ hàng, Đơn hàng, Thanh toán, Voucher & Hậu mãi*

![Mô hình vật lý phân hệ AI RAG, Lịch hẹn Showroom và CMS](../diagrams/fig_3_24_erd_ai_cms.svg)

*Hình 3. 24: Mô hình Vật lý chi tiết: AI Chatbot, Tri thức RAG, Lịch hẹn Showroom & CMS*

### 3.7.2. Quan hệ các bảng chính và Từ điển dữ liệu

Bảng 3. 18 tổng hợp các mối quan hệ xương sống kết nối giữa 5 miền dữ liệu trong PostgreSQL. Chi tiết cấu trúc từng cột, kiểu dữ liệu và mô tả ngữ nghĩa của toàn bộ **26 bảng** được trình bày đầy đủ tại **Phụ lục A (Từ điển dữ liệu chi tiết — Bảng A.1 đến Bảng A.26)** cuối báo cáo nhằm bảo đảm mạch trình bày súc tích cho Chương 3 tương tự quy cách của báo cáo mẫu.

*Bảng 3. 18: Bảng quan hệ của các thực thể chính trong cơ sở dữ liệu*

| Quan hệ (`Bảng cha – Bảng con`) | Bản số | Ràng buộc khóa ngoại / Duy nhất | Ý nghĩa nghiệp vụ |
|---|---|---|---|
| `roles – users` | `1 : N` | `users.role_id -> roles.id` | Mỗi tài khoản gắn với một vai trò phân quyền RBAC. |
| `categories – products` | `1 : N` | `products.category_id -> categories.id` | Phân loại sản phẩm theo danh mục không gian nội thất. |
| `products – product_variants` | `1 : N` | `product_variants.product_id -> products.id` (`sku UQ`) | Quản lý giá, ảnh và tồn kho riêng theo từng mã SKU biến thể. |
| `products – product_options – product_option_values` | `1 : N : N` | `option_id -> product_options.id -> products.id` | Mô hình hóa nhóm tùy chọn cấu hình (swatch màu, chất liệu, chênh lệch giá). |
| `products – product_specifications` | `1 : N` | `product_id -> products.id` | Lưu bảng thông số kỹ thuật phân nhóm cho trang chi tiết. |
| `users – carts – cart_items` | `1 : 1 : N` | `carts.user_id UQ`; `cart_items.variant_id` (tùy chọn) | Giỏ hàng duy nhất theo người dùng, hỗ trợ chọn biến thể SKU. |
| `users – orders – order_items` | `1 : N : N` | `orders.order_code UQ`; `order_items.order_id` | Lưu đơn hàng, hóa đơn VAT, vận đơn và snapshot giá/tên lúc đặt. |
| `orders – payment_transactions` | `1 : N` | `payment_transactions.order_id -> orders.id` | Theo dõi nhiều lượt thanh toán hoặc hoàn tiền cho cùng một đơn hàng. |
| `vouchers – voucher_usages – users` | `1 : N : 1` | `voucher_usages.(voucher_id, user_id)` | Giới hạn mỗi khách hàng chỉ sử dụng mỗi mã giảm giá tối đa 1 lần. |
| `orders – return_requests` | `1 : N` | `return_requests.order_id -> orders.id` | Tiếp nhận và theo dõi yêu cầu đổi trả 30 ngày / bảo hành 3 năm. |
| `products – product_reviews – users` | `1 : N : 1` | `product_reviews.(product_id, user_id)` | Lưu đánh giá gắn trạng thái kiểm duyệt AI, *Đã mua hàng* và phản hồi shop. |
| `users – wishlists – products` | `M : N` | `UNIQUE(user_id, product_id)` | Danh sách sản phẩm yêu thích không trùng lặp của từng khách hàng. |
| `chat_sessions – chat_messages` | `1 : N` | `chat_messages.session_id -> chat_sessions.id` | Lưu toàn bộ lịch sử hỏi đáp AI và JSON thẻ sản phẩm gợi ý. |
