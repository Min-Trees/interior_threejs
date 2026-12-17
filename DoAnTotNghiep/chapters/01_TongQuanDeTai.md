# CHƯƠNG 1. TỔNG QUAN ĐỀ TÀI

Trong chương này sẽ trình bày bức tranh tổng quan về vấn đề nghiên cứu và xây dựng hệ thống thương mại điện tử nội thất tích hợp không gian 3D và trí tuệ nhân tạo. Nội dung chương bao gồm tên đề tài, lý do chọn đề tài trong bối cảnh chuyển đổi số ngành bán lẻ nội thất, phát biểu bài toán thực tế, mục tiêu nghiên cứu, phương pháp thực hiện, phạm vi và đối tượng nghiên cứu, đồng thời xác định những đóng góp kỹ thuật cốt lõi và bố cục toàn văn của báo cáo.

---

## 1.1. Tên đề tài

**Xây dựng Hệ thống Thương mại Điện tử Nội thất 3D Tương tác tích hợp Trợ lý AI RAG và Đa cổng Thanh toán (Phú Quý Furniture E-Commerce & 3D Studio).**

---

## 1.2. Lý do chọn đề tài và Bối cảnh thực tế

Trong bối cảnh thương mại điện tử (E-Commerce) tăng trưởng nhanh tại Việt Nam, hành vi mua sắm các mặt hàng tiêu dùng phổ thông đã chuyển dịch mạnh sang môi trường trực tuyến. Tuy nhiên, đối với ngành hàng nội thất cao cấp (sofa, bàn ăn, giường ngủ, tủ kệ gỗ tự nhiên), tỷ lệ chuyển đổi mua hàng trực tuyến vẫn đối mặt với nhiều rào cản đặc thù so với hình thức mua tại showroom truyền thống. Khác với sản phẩm tiêu chuẩn hóa kích thước nhỏ, sản phẩm nội thất có giá trị đơn hàng cao (thường từ vài triệu đến hàng trăm triệu đồng), phụ thuộc chặt chẽ vào tỷ lệ kích thước với diện tích căn phòng, độ chân thực của chất liệu bề mặt dưới ánh sáng ngày/đêm, cũng như sự hài hòa tổng thể của cả không gian kiến trúc.

Theo khảo sát thực trạng các website bán lẻ nội thất phổ biến hiện nay cho thấy ba nhóm hạn chế cốt lõi:
1. **Hạn chế về trực quan hóa sản phẩm (Visualization Gap):** Phần lớn hệ thống chỉ cung cấp hình ảnh chụp 2D tĩnh, khiến khách hàng khó hình dung hình khối không gian ba chiều, kích thước thực tế khi đặt trong phòng khách hay phòng ngủ, dẫn đến tâm lý e ngại khi đặt cọc hoặc phát sinh tỷ lệ hoàn trả cao do sai lệch kỳ vọng.
2. **Hạn chế trong khâu tư vấn bán hàng (Advisory Bottleneck):** Khách hàng có nhu cầu hỏi đáp rất đa dạng và ràng buộc nhiều điều kiện cùng lúc (ví dụ tìm sofa da dưới 25 triệu phù hợp phòng khách nhỏ hoặc hỏi chính sách bảo hành, kiểm tra tình trạng mã đơn hàng). Các chatbot kịch bản cứng (rule-based) không đáp ứng được ngữ nghĩa tự nhiên, trong khi nhân viên tư vấn trực tuyến khó túc trực liên tục 24/7 và truy xuất đồng thời thông tin kỹ thuật của hàng chục biến thể SKU.
3. **Rủi ro tính toàn vẹn giao dịch và vận hành (Operational & Transactional Integrity):** Các hệ thống quy mô vừa thường thiếu cơ chế khóa dữ liệu khi nhiều khách đặt cùng một sản phẩm biến thể có tồn kho thấp (dẫn đến bán âm kho), thiếu tác vụ thu hồi giữ chỗ đối với đơn hàng thanh toán trực tuyến bị bỏ dở, thiếu đối soát chữ ký bảo mật đa cổng thanh toán và nhật ký kiểm toán thao tác quản trị.

**Phát biểu bài toán:** Cần thiết kế và xây dựng một hệ thống web thương mại điện tử nội thất hiện đại cho phép khách hàng kiểm tra sản phẩm qua mô hình 3D tương tác vật liệu PBR ngay trên trình duyệt, tự phối cảnh trong phòng 3D đúng kích thước thực tế, tương tác với trợ lý AI sử dụng kỹ thuật Retrieval-Augmented Generation (RAG) kết hợp dữ liệu thời gian thực của cửa hàng, đồng thời bảo đảm quy trình đặt hàng – thanh toán đa kênh – hậu mãi khép kín, an toàn dữ liệu và có phân quyền quản trị rõ ràng.

Xuất phát từ nhu cầu thực tiễn và tính cấp thiết trên, đề tài được lựa chọn nhằm giải quyết đồng thời bài toán trải nghiệm người dùng (WebGL 3D + AI RAG) và bài toán tin cậy nghiệp vụ phần mềm (Concurrency Control, Webhook HMAC Security, RBAC, RMA và Audit Trail).

---

## 1.3. Mục tiêu đề tài

Để giải quyết triệt để các vấn đề đặt ra, mục tiêu của đề tài được chia thành ba nhóm rõ ràng:

- **Mục tiêu cốt lõi (Nghiệp vụ thương mại điện tử khép kín):**
  - Xây dựng đầy đủ phân hệ quản lý danh mục, sản phẩm đa biến thể SKU (`ProductVariant`), nhóm tùy chọn cấu hình (`ProductOption`) và thông số kỹ thuật chuẩn hóa (`ProductSpecification`).
  - Hoàn thiện chu trình mua sắm từ giỏ hàng theo biến thể, áp dụng mã giảm giá có giới hạn lượt mỗi tài khoản (`VoucherUsage`), tính phí vận chuyển theo khu vực và ngưỡng giá trị, đặt hàng với khóa bi quan chống âm kho (`PESSIMISTIC_WRITE`), đến theo dõi tiến trình vận đơn 4 bước, xuất hóa đơn VAT điện tử và yêu cầu đổi trả/bảo hành (RMA).
- **Mục tiêu hỗ trợ (Quản trị, bảo mật và vận hành):**
  - Thiết lập cơ chế xác thực phi trạng thái bằng JSON Web Token (JWT) kết hợp Refresh Token, danh sách thu hồi token khi đăng xuất (`TokenBlacklistService`), khóa chống dò mật khẩu Brute-force và khôi phục mật khẩu qua OTP.
  - Xây dựng bảng điều khiển quản trị tích hợp kiểm toán thao tác (`AuditLog`), quản trị nội dung banner động (CMS), kiểm duyệt đánh giá tự động gắn huy hiệu *Đã mua hàng*, và tác vụ nền tự động hủy đơn online quá hạn thanh toán để hoàn kho (`OrderCleanupScheduler`).
- **Mục tiêu mở rộng và nghiên cứu ứng dụng (Công nghệ 3D WebGL & AI RAG):**
  - Triển khai trình xem sản phẩm 3D 360° nén Draco tích hợp chiếu sáng HDRI ngày/đêm, thay đổi chất liệu PBR thời gian thực, thước đo 3D và xem AR trên di động (`Furniture3DViewer`).
  - Xây dựng không gian Phòng 3D Tương tác (`RoomScene3D` & `RoomLayoutService`) cho 5 loại phòng (bao gồm Biệt thự 2 tầng) hỗ trợ di chuyển góc nhìn thứ nhất, bản đồ radar thu nhỏ và thuật toán sắp đặt tọa độ theo công thái học.
  - Tích hợp Trợ lý AI Chatbot streaming qua giao thức SSE (`GroqChatService` + `RagService`) áp dụng tìm kiếm lai **Hybrid Retrieval (BM25 + Dense Vector 128 chiều + RRF $K=60$)**, hỗ trợ thị giác ảnh phòng, giọng nói tiếng Việt và công cụ đánh giá khoa học chỉ số truy xuất (`Precision@K`, `Recall@K`, `MRR`).

---

## 1.4. Phương pháp nghiên cứu

Quá trình thực hiện đồ án được triển khai tuần tự theo quy trình kỹ nghệ phần mềm gồm bốn giai đoạn chính:

1. **Khảo sát nghiệp vụ và thu thập dữ liệu:** Nghiên cứu quy trình mua sắm nội thất trực tuyến, chuẩn dữ liệu biến thể SKU, quy tắc tính phí vận chuyển, quy trình đối soát thanh toán VNPay 2.1.0 / VietQR Napas247 và tiêu chuẩn hậu mãi đổi trả 30 ngày / bảo hành 3 năm. Chuẩn hóa bộ dữ liệu mẫu gồm các danh mục, sản phẩm nội thất kèm kích thước 3D (cm), mô hình `.glb`/`.gltf` và tài liệu cẩm nang chăm sóc nội thất.
2. **Phân tích và thiết kế hệ thống:** Xác định các tác nhân và phân rã Use Case theo từng nhóm nghiệp vụ; mô hình hóa quy trình bằng sơ đồ hoạt động (Activity Diagram), sơ đồ tuần tự (Sequence Diagram), sơ đồ trạng thái (State Diagram) và thiết kế cơ sở dữ liệu quan hệ 26 bảng trên PostgreSQL bảo đảm tính toàn vẹn tham chiếu.
3. **Lập trình và tích hợp công nghệ:**
   - **Backend:** Phát triển RESTful API và SSE Stream trên nền tảng Java 17, Spring Boot 3.3.4, Spring Security, Spring Data JPA, cài đặt thuật toán BM25 + Vector Hashing + RRF trong Java thuần và tích hợp Groq Cloud API, VNPay Sandbox, JavaMailSender.
   - **Frontend:** Phát triển Single-Page Application bằng React 18, Vite, Tailwind CSS, tích hợp Three.js cho các mô-đun 3D PBR (`Furniture3DViewer`, `RoomScene3D`) và Axios Interceptor tự động làm mới token.
   - **Đóng gói triển khai:** Thiết lập multi-stage Docker (`docker-compose.yml`) với PostgreSQL `pgvector:pg16`, Nginx reverse proxy và cấu hình triển khai Railway (`railway.toml`).
4. **Kiểm thử và đánh giá thực nghiệm:** Xây dựng bộ kiểm thử đơn vị và tích hợp bằng JUnit 5, Mockito và Spring MockMvc (30 test cases trên 10 test suites); thực hiện kiểm thử đóng gói sản phẩm frontend qua Vite build; đo lường định lượng chất lượng truy xuất thông tin của các thuật toán BM25, Dense Vector Cosine và Hybrid RRF bằng `BenchmarkService`.

---

## 1.5. Phạm vi nghiên cứu

### 1.5.1. Phạm vi về mặt chức năng nghiệp vụ
Hệ thống tập trung giải quyết trọn vẹn chu trình thương mại điện tử B2C cho cửa hàng nội thất **Phú Quý Furniture**, bao gồm:
- Khám phá sản phẩm, lọc đa thuộc tính, so sánh kỹ thuật, trực quan hóa 3D PBR 360° và thiết kế bố cục phòng 3D tự động.
- Tư vấn bán hàng bằng AI Chatbot RAG đa phương thức (văn bản SSE, giọng nói tiếng Việt, nhận diện ảnh phòng, tra cứu đơn hàng/voucher trực tiếp) và đặt lịch hẹn showroom.
- Đặt hàng theo biến thể SKU, áp dụng mã giảm giá theo người dùng, tính phí giao hàng, thanh toán (COD, VietQR, VNPay, mô phỏng MoMo, chọn kỳ hạn trả góp 0%), xuất hóa đơn VAT điện tử, theo dõi vận đơn, hủy/hoàn kho và yêu cầu RMA.
- Quản trị hệ thống 12 phân hệ: Tổng quan & A/B Benchmark RAG, Sản phẩm/Biến thể/3D, Danh mục, Đơn hàng/Vận đơn/Hoàn tiền, Người dùng & RBAC, Voucher, Đánh giá, Đổi trả RMA, Tri thức AI & FAQ, CMS Banner, Lịch hẹn Showroom và Audit Log.

**Giới hạn phạm vi:** Đề tài chưa triển khai nghiệp vụ quản lý chuỗi cung ứng đa kho hàng/nhập xuất nguyên vật liệu sản xuất (ERP/WMS), chưa kết nối trực tiếp API vận đơn của đơn vị giao nhận bên thứ ba (GHN/GHTK) và phần thanh toán ví MoMo hiện dừng ở mức luồng giao diện QR kết hợp webhook mô phỏng nội bộ.

### 1.5.2. Phạm vi về mặt công nghệ
- **Backend:** Java 17, Spring Boot 3.3.4, Spring Security + JJWT 0.12.6, Spring Data JPA / Hibernate trên PostgreSQL 16/17.
- **Frontend:** React 18.3.1, Vite 5.4, Tailwind CSS 3.4, Three.js 0.185.1 (Draco, GLTF/GLB, HDRI PMREM, UnrealBloomPass).
- **AI & Tích hợp ngoài:** Groq Cloud REST API, tìm kiếm lai BM25/Dense Vector 128 chiều/RRF cài đặt trực tiếp ở Backend, cổng thanh toán VNPay Sandbox 2.1.0, VietQR Webhook và SMTP Mail.

---

## 1.6. Đối tượng nghiên cứu

- **Về quy trình và bài toán nghiệp vụ:** Chu trình giao dịch thương mại điện tử ngành nội thất từ tiếp cận trực quan 3D, tư vấn ngữ cảnh, giữ tồn kho an toàn đến đối soát thanh toán và hậu mãi 30 ngày.
- **Về nhóm người dùng hệ thống:** Khách vãng lai, Khách hàng đã đăng ký (`ROLE_CUSTOMER`), Quản trị viên (`ROLE_ADMIN`) cùng các vai trò vận hành chuyên biệt được mô hình hóa trong hệ thống (`ROLE_STAFF`, `ROLE_WAREHOUSE`, `ROLE_ACCOUNTANT`).
- **Về kỹ thuật và thuật toán:** Kỹ thuật kết xuất đồ họa WebGL PBR trên trình duyệt, thuật toán bố trí không gian nội thất 3D theo ràng buộc công thái học, thuật toán truy xuất thông tin lai (BM25 + Cosine + RRF) và cơ chế khóa bi quan cơ sở dữ liệu.

---

## 1.7. Ý nghĩa khoa học, thực tiễn và Bố cục báo cáo

### 1.7.1. Ý nghĩa khoa học và đóng góp kỹ thuật
- Chứng minh tính khả thi của việc kết hợp **Information Retrieval lai (BM25 kết hợp Dense Vector Hashing và Reciprocal Rank Fusion)** vào bài toán tư vấn sản phẩm thương mại điện tử tiếng Việt, có đo lường định lượng khách quan bằng `Precision@K`, `Recall@K` và `MRR` thay vì chỉ đánh giá cảm tính.
- Xây dựng thuật toán tính toán tọa độ bố trí nội thất 3D (`RoomLayoutService`) tự động quy đổi kích thước thực từ dữ liệu sản phẩm và tránh giao cắt/che khuất trong cả không gian một tầng lẫn biệt thự hai tầng.
- Triển khai chuẩn mực các cơ chế an toàn giao dịch mức doanh nghiệp trong hệ thống Java Spring Boot: khóa dòng bi quan `PESSIMISTIC_WRITE`, idempotency cho VNPay IPN, chữ ký HMAC-SHA512/HMAC-SHA256 và giao dịch độc lập `REQUIRES_NEW` cho nhật ký kiểm toán.

### 1.7.2. Ý nghĩa thực tiễn
Hệ thống mang lại một giải pháp hoàn chỉnh có thể triển khai ngay qua Docker hoặc dịch vụ đám mây Railway cho các doanh nghiệp kinh doanh nội thất vừa và lớn, giúp nâng cao trải nghiệm thị giác của người mua, giảm tải cho đội ngũ tư vấn viên và hạn chế sai sót vận hành.

### 1.7.3. Bố cục báo cáo
Báo cáo đồ án tốt nghiệp được cấu trúc gồm **5 chương chính**, **Tài liệu tham khảo** và **Phụ lục**:
- **Chương 1. Tổng quan đề tài:** Trình bày bối cảnh, lý do chọn đề tài, mục tiêu, phương pháp, phạm vi, đối tượng và bố cục báo cáo.
- **Chương 2. Cơ sở lý thuyết và Công nghệ sử dụng:** Phân tích nền tảng lý thuyết và các công nghệ cốt lõi (Java/Spring Boot, PostgreSQL, React/Three.js, JWT/HMAC, Hybrid RAG, Docker/Railway) gắn với vai trò thực tế trong dự án.
- **Chương 3. Phân tích và Thiết kế hệ thống:** Trình bày yêu cầu chức năng/phi chức năng, phân quyền RBAC, hệ thống Use Case, đặc tả chi tiết 16 Use Case, sơ đồ hoạt động, tuần tự, kiến trúc phân tầng, sơ đồ lớp, trạng thái và mô hình cơ sở dữ liệu 26 bảng.
- **Chương 4. Xây dựng và Triển khai hệ thống:** Mô tả chi tiết cấu hình môi trường, triển khai từng phân hệ Backend/Frontend/3D/AI cùng giao diện thực tế và kết quả kiểm thử tự động JUnit 5, Vite build và thực nghiệm RAG Benchmark.
- **Chương 5. Kết luận và Kiến nghị:** Đánh giá mức độ hoàn thành mục tiêu, phân tích trung thực các hạn chế kỹ thuật tồn tại trong mã nguồn hiện tại và đề xuất hướng phát triển tiếp theo.
