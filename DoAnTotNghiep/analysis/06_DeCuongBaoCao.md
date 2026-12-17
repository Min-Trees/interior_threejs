# ĐỀ CƯƠNG BÁO CÁO ĐỒ ÁN TỐT NGHIỆP (BÁM SÁT MẪU ĐOÀN GIA BẢO)

**Tên đề tài đề xuất:** *Xây dựng Hệ thống Thương mại Điện tử Nội thất 3D Tương tác tích hợp Trợ lý AI RAG và Đa cổng Thanh toán (Phú Quý Furniture E-Commerce & 3D Studio)*  
**Cơ sở lập đề cương:** Bám sát khung 5 chương + Phần đầu + Tài liệu tham khảo + Phụ lục từ `01_PhanTichBaoCaoMau.md`, đồng thời tích hợp đầy đủ các mục chuyên sâu theo yêu cầu kỹ thuật của hệ thống thực tế trong `02_PhanTichSourceCode.md`.

---

## Cấu trúc thư mục xuất bản trong `DoAnTotNghiep/`

- `BaoCaoDoAnTotNghiep.md`: Bản báo cáo hợp nhất đầy đủ (hoặc dẫn liên kết chuẩn xác tới toàn bộ các chương).
- `README.md`: Hướng dẫn đọc tài liệu, danh sách sơ đồ SVG và kết quả kiểm thử.
- `analysis/`: `01_PhanTichBaoCaoMau.md` đến `06_DeCuongBaoCao.md`.
- `chapters/`: Từng chương độc lập trình bày trọn vẹn nội dung học thuật chuẩn A4.
- `diagrams/`: Toàn bộ file sơ đồ nguồn và file `.svg` thực tế đã kiểm chứng chất lượng hiển thị.

---

## Mục lục chi tiết từng tệp chương trong `DoAnTotNghiep/chapters/`

### 1. `00_PhanDau.md` — Phần đầu báo cáo
- Trang bìa chính & Trang bìa phụ (có đánh dấu rõ vùng `[ĐIỀN THÔNG TIN SINH VIÊN / MSSV / GVHD]` không tự bịa đặt)
- Lời cam đoan
- Lời cảm ơn
- Tóm tắt đồ án (Tiếng Việt)
- Abstract (Tiếng Anh)
- Mục lục tổng thể
- Danh mục thuật ngữ viết tắt (Bảng `STT | Viết tắt | Giải nghĩa đầy đủ`)
- Danh mục bảng biểu & Danh mục hình ảnh (đánh số `Bảng <Chương>. <STT>`, `Hình <Chương>. <STT>` đồng bộ 100% với nội dung)

### 2. `01_TongQuanDeTai.md` — CHƯƠNG 1. TỔNG QUAN ĐỀ TÀI
- Mở đầu chương
- `1.1. Tên đề tài`
- `1.2. Lý do chọn đề tài và Bối cảnh thực tế` (bài toán ngành nội thất trực tuyến, hạn chế ảnh 2D tĩnh & quy trình đơn hàng rời rạc, phát biểu bài toán, tính cấp thiết)
- `1.3. Mục tiêu đề tài` (3 nhóm theo mẫu: Mục tiêu cốt lõi; Mục tiêu hỗ trợ; Mục tiêu mở rộng & thử nghiệm AI/3D)
- `1.4. Phương pháp nghiên cứu` (4 giai đoạn: Khảo sát nghiệp vụ & dữ liệu; Phân tích thiết kế; Lập trình & triển khai; Kiểm thử & đánh giá định lượng)
- `1.5. Phạm vi nghiên cứu` (Về chức năng/nghiệp vụ — phần thực hiện & giới hạn; Về công nghệ)
- `1.6. Đối tượng nghiên cứu` (Quy trình nghiệp vụ; Người dùng/User Roles; Công nghệ cốt lõi)
- `1.7. Ý nghĩa khoa học, thực tiễn và Bố cục báo cáo` (đóng góp kỹ thuật của đề tài & tóm tắt 5 chương)

### 3. `02_CoSoLyThuyet.md` — CHƯƠNG 2. CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG
- Mở đầu chương
- `2.1. Ngôn ngữ lập trình Java 17 và JavaScript ES6+`
- `2.2. Framework Backend Spring Boot 3.3.4 và Spring Data JPA`
- `2.3. Hệ quản trị cơ sở dữ liệu PostgreSQL và Khóa bi quan`
- `2.4. Công nghệ Frontend React 18, Vite và Tailwind CSS`
- `2.5. Công nghệ đồ họa WebGL Three.js, PBR Materials và Draco`
- `2.6. Kiến trúc phần mềm phân tầng và Giao thức giao tiếp (REST API & SSE)`
- `2.7. Công nghệ bảo mật (Spring Security, JWT JJWT 0.12.6, Token Blacklist, HMAC-SHA512/SHA256)`
- `2.8. Cổng thanh toán trực tuyến (VNPay, VietQR Napas247, MoMo Webhook)`
- `2.9. Trí tuệ nhân tạo, mô hình ngôn ngữ lớn Groq API và Thuật toán tìm kiếm lai RAG (BM25, Dense Vector Cosine, RRF K=60, Precision@K/Recall@K/MRR)`
- `2.10. Công cụ phát triển, Docker và Hạ tầng triển khai Railway` (kèm bảng tổng hợp đánh giá ưu/nhược điểm và mức độ phù hợp của từng công nghệ)

### 4. `03_PhanTichThietKe.md` — CHƯƠNG 3. PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG
- Mở đầu chương
- `3.1. Phân tích yêu cầu`
  - `3.1.1. Yêu cầu chức năng thiết yếu` (`Bảng 3.1: Bảng phân quyền của các vai trò` + chi tiết chức năng cho Khách vãng lai, Khách hàng, Admin, Staff, Warehouse, Accountant)
  - `3.1.2. Yêu cầu phi chức năng` (Bảo mật & An toàn dữ liệu; Toàn vẹn & Nhất quán giao dịch; Hiệu năng & Phản hồi thời gian thực SSE/3D; UI/UX đa thiết bị)
  - `3.1.3. Quy tắc nghiệp vụ cốt lõi` (Tồn kho khóa bi quan, Voucher 1 lượt/người, Phí ship, Hủy/Thu hồi 30 phút, Đổi trả 30 ngày / Bảo hành 3 năm)
- `3.2. Thiết kế Use Case`
  - `3.2.1. Sơ đồ Use Case tổng quát` (`Hình 3.1`)
  - `3.2.2.`–`3.2.6.` Sơ đồ Use Case phân rã: Khách vãng lai & Mua sắm (`Hình 3.2`), Không gian 3D & Trợ lý AI (`Hình 3.3`), Đặt hàng & Thanh toán/Hậu mãi (`Hình 3.4`), Quản trị Sản phẩm/CMS/AI (`Hình 3.5`), Quản trị Vận hành & RBAC (`Hình 3.6`)
- `3.3. Đặc tả Use Case` (16 bảng đặc tả chuẩn 7 dòng `UC-01` đến `UC-16`: Đăng nhập & Brute-force lock; Đăng xuất & JWT Blacklist; Tìm kiếm & Lọc sản phẩm; Xem 3D & Tùy chỉnh PBR; Thiết kế Phòng 3D Studio; Hỏi đáp Chatbot AI Streaming; Thêm giỏ hàng SKU; Áp dụng Voucher; Tạo đơn hàng khóa bi quan; Thanh toán VNPay; Thanh toán VietQR Polling; Hủy đơn & Hoàn kho; Yêu cầu Đổi trả RMA; Đánh giá sản phẩm & Kiểm duyệt AI; Quản trị Sản phẩm & Biến thể; Quản trị Tri thức RAG & Benchmark)
- `3.4. Sơ đồ hoạt động và Luồng nghiệp vụ (Activity Diagrams & Flowcharts)` (`3.4.1.`–`3.4.7.`: Đăng nhập & JWT; Đặt hàng khóa bi quan & Thu hồi 30 phút; Thanh toán VNPay/VietQR; Đổi trả RMA; Chatbot AI RAG Streaming; Thuật toán Hybrid RRF + Evaluation; Thuật toán Sắp đặt Phòng 3D)
- `3.5. Sơ đồ tuần tự (Sequence Diagrams)` (`3.5.1.`–`3.5.6.`: Đăng nhập & Refresh Token; Tạo đơn hàng & Khóa bi quan; Thanh toán VNPay Callback/IPN; Thanh toán VietQR Polling; Chatbot AI SSE Streaming & Tool Calling; Hoán đổi sản phẩm Phòng 3D)
- `3.6. Thiết kế kiến trúc, Thành phần và Trạng thái` (`3.6.1.` System Context & System Architecture; `3.6.2.` Backend Layered Architecture & Security Auth Flow; `3.6.3.` Frontend Context & Component Architecture; `3.6.4.` Data Flow Diagram DFD mức 0 & 1; `3.6.5.` Class Diagram miền cốt lõi; `3.6.6.` State Diagrams vòng đời `Order` và `ReturnRequest`; `3.6.7.` Deployment & Environment Config Architecture)
- `3.7. Thiết kế cơ sở dữ liệu` (`3.7.1.` Mô hình dữ liệu logic & Sơ đồ ERD tổng thể + ERD phân rã 3 phân hệ; `3.7.2.` Quan hệ các bảng chính và tóm tắt cấu trúc 26 bảng trỏ sang Phụ lục A)

### 5. `04_CaiDatChuongTrinh.md` — CHƯƠNG 4. XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG
- Mở đầu chương
- `4.1. Môi trường phát triển và Triển khai hệ thống` (`4.1.1.` Quy trình phát triển; `4.1.2.` Cấu hình môi trường, biến môi trường ẩn thông tin nhạy cảm, Docker Compose & Railway)
- `4.2.`–`4.8.` Giải thích chi tiết cài đặt các module & giao diện thực tế (mục đích, quy trình, luồng dữ liệu, Frontend, Backend, API, bảng DB, kiểm tra dữ liệu, xử lý lỗi):
  - `4.2.` Phân hệ Xác thực, Bảo mật JWT Blacklist & Quản lý Hồ sơ
  - `4.3.` Phân hệ Trang chủ CMS động, Danh mục & Catalog Sản phẩm đa cấu hình
  - `4.4.` Phân hệ Trình xem 3D 360° PBR & Studio Phòng 3D Tương tác
  - `4.5.` Phân hệ Trợ lý AI Chatbot RAG Streaming, Voice/Vision & Quản trị Tri thức
  - `4.6.` Phân hệ Giỏ hàng, Voucher, Vận chuyển, Đặt hàng khóa bi quan & Thanh toán đa kênh
  - `4.7.` Phân hệ Theo dõi Vận đơn, Hóa đơn VAT, Đánh giá & Đổi trả RMA
  - `4.8.` Phân hệ Bảng điều khiển Quản trị, RBAC, Audit Log & Đánh giá RAG Benchmark
- `4.9. Kiểm thử hệ thống và Đánh giá thực nghiệm` (`4.9.1.` Môi trường, phương pháp & kết quả chạy Unit Test JUnit 5/Mockito + Vite Build thực tế; `4.9.2.` Kết quả đánh giá truy xuất RAG thực nghiệm; `4.9.3.` Bảng tổng hợp Test Case nghiệp vụ)

### 6. `05_KetLuanKienNghi.md` — CHƯƠNG 5. KẾT LUẬN VÀ KIẾN NGHỊ
- `5.1. Kết luận`:
  - `5.1.1. Các phần đã làm được` + Bảng `5.1` đánh giá mức độ hoàn thành từng mục tiêu kèm minh chứng truy vết
  - `5.1.2. Đóng góp kỹ thuật và Giá trị thực tiễn`
  - `5.1.3. Những hạn chế còn tồn tại` (trình bày trung thực các phát hiện từ source code: xung đột matcher `/api/v1/admin/**`, schema drift `schema.sql`, in-memory state, bug nhỏ ở Wishlist/Compare/link `/room-concept`, MoMo webhook mô phỏng, Analytics ngưỡng nền, chưa Load Test)
- `5.2. Kiến nghị và Hướng phát triển trong tương lai`

### 7. `06_TaiLieuThamKhao_PhuLuc.md` — TÀI LIỆU THAM KHẢO VÀ PHỤ LỤC
- `TÀI LIỆU THAM KHẢO` (chuẩn IEEE, chỉ trích dẫn tài liệu chính thức có thật)
- `PHỤ LỤC A. TỪ ĐIỂN DỮ LIỆU CHI TIẾT (DATA DICTIONARY - 26 BẢNG)`
- `PHỤ LỤC B. DANH MỤC API REST ENDPOINTS (107 ENDPOINTS / 19 CONTROLLERS)`
- `PHỤ LỤC C. HƯỚNG DẪN CÀI ĐẶT, CẤU HÌNH VÀ TRIỂN KHAI`
- `PHỤ LỤC D. CÁC ĐOẠN MÃ NGUỒN THUẬT TOÁN TRỌNG TÂM` (trích đoạn súc tích minh họa BM25+RRF, Khóa bi quan, Sắp đặt 3D, HMAC Signature)
- `PHỤ LỤC E. BẢNG CHI TIẾT CÁC KỊCH BẢN KIỂM THỬ (TEST CASES)`
