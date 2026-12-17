# CHƯƠNG 5. KẾT LUẬN VÀ KIẾN NGHỊ

Chương này tổng kết toàn bộ kết quả đạt được trong quá trình nghiên cứu, thiết kế và xây dựng hệ thống **Phú Quý Furniture E-Commerce & 3D Studio**, đối chiếu mức độ hoàn thành với các mục tiêu đặt ra ban đầu, đồng thời chỉ ra trung thực các hạn chế kỹ thuật còn tồn tại trong mã nguồn hiện tại để đề xuất hướng hoàn thiện trong tương lai.

---

## 5.1. Kết luận

### 5.1.1. Các phần đã làm được

Qua quá trình phân tích bài toán và hiện thực hóa mã nguồn hoàn chỉnh trên cả Backend (Java 17 / Spring Boot 3.3.4 / PostgreSQL) lẫn Frontend (React 18 / Three.js 0.185.1 / Tailwind CSS), đồ án đã hoàn thành các mục tiêu trọng tâm sau:
- **Hoàn thiện hệ thống thương mại điện tử nội thất chuẩn doanh nghiệp:** Hỗ trợ đầy đủ danh mục, sản phẩm đa biến thể SKU (`ProductVariant`), nhóm tùy chọn cấu hình (`ProductOption`), thông số kỹ thuật, giỏ hàng biến thể, mã giảm giá có giới hạn mỗi người dùng (`VoucherUsage`), tính phí vận chuyển tự động và hóa đơn VAT 8%.
- **Xây dựng thành công hai phân hệ trải nghiệm 3D WebGL:** Trình xem sản phẩm 3D 360° nén Draco hỗ trợ HDRI Ngày/Đêm, 11 preset chất liệu PBR, thước đo 3D và xem AR trên di động (`Furniture3DViewer`); cùng Studio Phòng 3D (`RoomScene3D` + `RoomLayoutService`) hỗ trợ 5 loại không gian bao gồm Biệt thự 2 tầng 14m × 9m, điều khiển đi bộ góc nhìn thứ nhất và thuật toán bố trí tọa độ công thái học.
- **Triển khai Trợ lý AI Hybrid RAG có khả năng đo lường khoa học:** Kết hợp **BM25** ($k_1=1.2, b=0.75$), **Dense Vector Cosine 128 chiều** và hợp nhất thứ hạng **RRF ($K=60$)** truyền phát qua SSE, tích hợp Agentic Tool Calling (tra cứu đơn hàng `PQ-...` và voucher), giọng nói/thị giác và bảng đánh giá định lượng `Precision@K`, `Recall@K`, `MRR`.
- **Bảo đảm an toàn giao dịch và vận hành hệ thống:** Áp dụng khóa dòng bi quan `PESSIMISTIC_WRITE` chống âm kho, tác vụ nền tự động hủy đơn online quá 30 phút (`OrderCleanupScheduler`), chữ ký HMAC-SHA512 cho VNPay IPN (có idempotency), HMAC-SHA256 cho Webhook VietQR, thu hồi JWT qua Blacklist khi đăng xuất, chống Brute-force đăng nhập, quy trình RMA 30 ngày và nhật ký kiểm toán `AuditLog` (`REQUIRES_NEW`).
- **Kiểm chứng bằng kiểm thử tự động thực tế:** Toàn bộ 10 test suite Backend với **30/30 test cases đều đạt Pass** (`mvn -f backend/pom.xml test`) và tiến trình đóng gói Frontend `npm --prefix frontend run build` biên dịch thành công **1853 module** trong `7.55 giây`.

Bảng 5. 1 tổng hợp mức độ hoàn thành đối với từng nhóm mục tiêu của đề tài kèm minh chứng truy vết trực tiếp trong mã nguồn.

*Bảng 5. 1: Đánh giá mức độ hoàn thành các chức năng của hệ thống*

| Mục tiêu | Kết quả đạt được | Minh chứng truy vết | Mức độ |
|---|---|---|---|
| Quản lý Sản phẩm, Biến thể SKU & Tùy chọn | Đầy đủ CRUD, lọc `Specification`, biến thể SKU duy nhất, nhóm tùy chọn & thông số | `ProductController`, `ProductService`, `ProductManage.jsx` | **Hoàn thành** |
| Trực quan hóa 3D PBR & Phòng 3D Studio | Xem 3D 360° Draco/HDRI/11 PBR; Phòng 3D 5 loại (có Villa 2 tầng), Walk/Orbit, `RoomLayoutService` | `Furniture3DViewer.jsx`, `RoomScene3D.jsx`, `RoomLayoutService` | **Hoàn thành** |
| Đặt hàng khóa bi quan, Voucher & Vận chuyển | Khóa `PESSIMISTIC_WRITE`, chống trùng `VoucherUsage`, hoàn kho khi hủy/quá hạn 30p | `OrderService`, `VoucherService`, `OrderCleanupScheduler`, `OrderServiceTest` | **Hoàn thành** |
| Thanh toán Đa kênh & Hóa đơn VAT | VNPay 2.1.0 (HMAC-SHA512 + IPN Idempotent), VietQR Polling 3s (SHA256), E-Invoice VAT, Trả góp 0% | `PaymentController`, `VnpayService`, `VietQRCodeModal`, `EInvoiceModal` | **Hoàn thành** (VNPay Sandbox; MoMo mức mô phỏng) |
| Hậu mãi RMA, Vận đơn & Đánh giá AI | RMA 30 ngày / BH 3 năm, Timeline 4 bước + mã `VD-`, Verified Review + Kiểm duyệt AI | `ReturnRequestService`, `ReviewService`, `ContentModerationService`, `OrderHistory.jsx` | **Hoàn thành** |
| Trợ lý AI Chatbot RAG & Benchmark IR | Streaming SSE, Voice/Vision, Tooling, BM25 + Vector 128d + RRF, Precision@K/Recall@K/MRR | `GroqChatService`, `RagService`, `BenchmarkService`, `Dashboard.jsx` | **Hoàn thành** |
| Bảo mật JWT, Blacklist, RBAC & CMS | JWT + Refresh, `TokenBlacklistService`, Brute-force 5x/300s, OTP 15p, Banner CMS, AuditLog | `AuthService`, `TokenBlacklistService`, `CmsController`, `AuditLogService` | **Hoàn thành** (Còn lệch URL matcher cho Staff/Kho) |

### 5.1.2. Đóng góp về mặt kỹ thuật và Giá trị thực tiễn

Về mặt kỹ thuật, đồ án minh họa cách kết hợp giữa kiến trúc Spring Boot truyền thống ổn định về giao dịch ACID với các công nghệ trải nghiệm hiện đại như WebGL Three.js và AI RAG streaming không cần hạ tầng Vector Database phức tạp ban đầu. Bộ công cụ A/B Benchmark và đánh giá IR (`Precision@K`, `Recall@K`, `MRR`) giúp định lượng hiệu quả truy xuất một cách minh bạch. Về mặt thực tiễn, hệ thống đã sẵn sàng đóng gói Docker Compose (`postgres + backend + nginx frontend`) và triển khai Railway Cloud.

### 5.1.3. Những hạn chế còn tồn tại

Qua rà soát toàn diện mã nguồn thực tế, báo cáo ghi nhận trung thực các hạn chế và sai lệch kỹ thuật hiện còn tồn tại:

1. **Xung đột phân quyền URL và Method-level Security (`SecurityConfig.java`):** Dù `OrderController`, `ReturnRequestController`, `CmsController` và `AuthContext.jsx` đã phân quyền cho `ROLE_STAFF`, `ROLE_WAREHOUSE`, `ROLE_ACCOUNTANT`, nhưng trong `SecurityConfig.java` dòng quy tắc `.requestMatchers("/api/v1/admin/**").hasRole("ADMIN")` chặn trước ở tầng filter, khiến nhóm nhân viên không mang `ROLE_ADMIN` không gọi được `/api/v1/admin/returns/**` hay `/api/v1/admin/cms/**`. Ngoài ra `AdminLayout.jsx` chưa ẩn bớt mục menu theo từng vai trò cụ thể.
2. **Độ lệch Schema giữa `schema.sql` và Hibernate Entities:** `schema.sql` chỉ khai báo 22 bảng và thiếu nhiều cột mở rộng (`variant_id` trong `cart_items`, `tracking_code` và VAT trong `orders`, `width_cm`/`model_3d_url` trong `products`), khiến hệ thống hiện đang phụ thuộc `hibernate.ddl-auto: update` thay vì công cụ migration có kiểm soát phiên bản.
3. **Trạng thái bảo mật và bộ nhớ đệm lưu đơn nút (In-Memory State):** `TokenBlacklistService`, `ChatRateLimiterService`, `ChatFaqCacheService`, bộ đếm Brute-force trong `AuthService` và `vectorCache` trong `RagService` đều sử dụng `ConcurrentHashMap` trên RAM JVM đơn lẻ; dữ liệu thu hồi token sẽ bị xóa nếu máy chủ khởi động lại và không đồng bộ khi mở rộng nhiều instance.
4. **Một số sai lệch tích hợp nhỏ trên Frontend và CORS:**
   - `WishlistContext.jsx` kiểm tra thuộc tính `isAuthenticated` không tồn tại trên `AuthContext`, dẫn đến danh sách yêu thích hiện chỉ lưu cục bộ ở `localStorage` mà chưa đồng bộ với `WishlistController`.
   - `ComparePage.jsx` và `WishlistPage.jsx` truyền cả đối tượng sản phẩm thay vì `product.id` vào `addToCart(...)`.
   - Liên kết `/room-concept` trong `ProductDetail.jsx`, `ProductQuickView3DModal.jsx` và `Furniture3DViewer.jsx` chưa khớp với route `/phong-3d` trong `App.jsx`.
   - `SecurityConfig.corsConfigurationSource` đang cấu hình `allowedOriginPatterns = List.of("*")` thay vì đọc biến `app.cors.allowed-origins`.
5. **Dịch vụ ngoài và dữ liệu thống kê ở mức Sandbox/Mô phỏng:** Cổng MoMo dùng modal QR + webhook mô phỏng; `VnpayService.queryVnpayTransaction` và `refundVnpayTransaction` cập nhật trên bảng `payment_transactions` nội bộ ở chế độ sandbox; `EmailService` ghi log console nếu chưa cấu hình SMTP; `AnalyticsService` cộng thêm hằng số mẫu nền khi cơ sở dữ liệu còn ít đơn hàng; và chưa thực hiện kiểm thử giao diện trực tiếp qua Chrome hoặc kiểm thử chịu tải (`Load Testing`).

---

## 5.2. Kiến nghị và Hướng phát triển

Từ các hạn chế đã nhận diện, hướng phát triển tiếp theo của hệ thống được đề xuất gồm:
1. **Khắc phục dứt điểm lỗi tích hợp và phân quyền:** Điều chỉnh rule `/api/v1/admin/**` trong `SecurityConfig.java` khớp với `@PreAuthorize` của từng vai trò, ẩn menu `AdminLayout` theo quyền, sửa thuộc tính `isAuthenticated` trong `AuthContext`/`WishlistContext`, sửa tham số `addToCart(p.id)` tại trang So sánh/Yêu thích, đồng bộ route `/phong-3d` và ánh xạ biến cấu hình `app.cors.allowed-origins`.
2. **Chuyển sang hạ tầng phân tán và Migration chuẩn hóa:** Thay `ddl-auto: update` bằng **Flyway** quản lý phiên bản SQL cho toàn bộ 26 bảng; chuyển `TokenBlacklistService`, `ChatRateLimiterService` và Spring Cache sang **Redis** để hỗ trợ triển khai đa node.
3. **Nâng cấp AI Semantic Search với `pgvector` và Neural Embedding:** Tận dụng container `pgvector/pgvector:pg16` đã cấu hình sẵn để lưu trữ vector embedding từ mô hình đa ngôn ngữ (hỗ trợ tiếng Việt sâu về ngữ nghĩa) kết hợp chỉ mục HNSW thay cho Hashing 128 chiều trên RAM.
4. **Hoàn thiện tích hợp đối tác thực tế và Kiểm thử toàn diện:** Tích hợp API sản phẩm thật của VNPay QueryDR/Refund, MoMo Merchant API, API đơn vị vận chuyển (GHN/GHTK), bổ sung kiểm thử tự động End-to-End bằng Playwright và kiểm thử hiệu năng chịu tải bằng k6/JMeter.
