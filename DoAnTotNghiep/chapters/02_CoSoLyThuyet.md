# CHƯƠNG 2. CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG

Chương này trình bày cơ sở lý thuyết và phân tích chi tiết các công nghệ, nền tảng, giao thức và thuật toán được lựa chọn để xây dựng hệ thống **Phú Quý Furniture E-Commerce & 3D Studio**. Mọi thành phần công nghệ được đối chiếu trực tiếp với vai trò triển khai thực tế trong mã nguồn, kèm đánh giá ưu điểm, hạn chế và mức độ phù hợp với bài toán thương mại điện tử nội thất 3D.

---

## 2.1. Bản đồ Công nghệ tổng thể của Hệ thống

Hệ thống được xây dựng theo kiến trúc ứng dụng Web hiện đại tách biệt rạch ròi giữa tầng giao diện người dùng (Single-Page Application kết hợp đồ họa WebGL 3D) và tầng máy chủ nghiệp vụ (Spring Boot RESTful API + SSE Streaming) lưu trữ trên hệ quản trị cơ sở dữ liệu quan hệ PostgreSQL. Hình 2. 1 minh họa toàn cảnh các nhóm công nghệ thực tế được trích xuất từ `pom.xml`, `frontend/package.json`, `application.yml` và các tệp cấu hình Docker/Railway của dự án.

![Bản đồ công nghệ hệ thống Phú Quý Furniture](../diagrams/fig_2_1_tech_stack.svg)

*Hình 2. 1: Bản đồ công nghệ hệ thống Phú Quý Furniture & 3D Studio*

---

## 2.2. Ngôn ngữ lập trình Java 17 và JavaScript ES6+

### 2.2.1. Java 17 (LTS) cho tầng Backend
Java 17 là phiên bản hỗ trợ dài hạn (Long-Term Support) cung cấp hiệu năng ổn định của máy ảo JVM, hệ thống kiểu tĩnh chặt chẽ, `Text Blocks`, `Record`/biểu thức `switch` cải tiến và tương thích hoàn toàn với Spring Boot 3.x [1]. Trong dự án (`backend/pom.xml` khai báo `<java.version>17</java.version>`), Java 17 giúp kiểm soát an toàn kiểu dữ liệu tài chính bằng lớp `java.math.BigDecimal` (tránh sai số dấu phẩy động khi tính giá biến thể, chiết khấu voucher, thuế VAT 8% và đối soát số tiền thanh toán) và hỗ trợ xử lý đồng thời hiệu quả cho `ConcurrentHashMap`, luồng SSE `Executors.newSingleThreadExecutor()` và tác vụ bất đồng bộ `@Async`.

### 2.2.2. JavaScript (ES6+) và JSX cho tầng Frontend
Toàn bộ mã nguồn giao diện trong `frontend/src/` sử dụng JavaScript chuẩn ES Modules (`"type": "module"` trong `frontend/package.json`) kết hợp cú pháp JSX của React. Việc dùng ES6+ cho phép tích hợp nhanh hệ sinh thái Three.js (`three/examples/jsm/*`), sử dụng `async/await` và `Promise.all` để tải song song thông tin sản phẩm, biến thể, thông số, đánh giá hoặc chạy đồng thời benchmark và đánh giá IR trên bảng điều khiển quản trị. Điểm hạn chế so với TypeScript là thiếu kiểm tra kiểu tĩnh ở thời điểm biên dịch, đòi hỏi lập trình viên phải tuân thủ chặt chẽ cấu trúc `ApiResponse` trả về từ máy chủ.

---

## 2.3. Framework Backend Spring Boot 3.3.4 và Spring Data JPA

Backend sử dụng **Spring Boot `3.3.4`** (`spring-boot-starter-parent`) làm khung phát triển trung tâm với các mô-đun tích hợp đồng bộ [2]:
- **`spring-boot-starter-web`:** Xây dựng 19 REST Controller với 107 endpoint chuẩn RESTful và `SseEmitter` phục vụ truyền luồng token AI Chat theo thời gian thực.
- **`spring-boot-starter-data-jpa` & Hibernate ORM:** Ánh xạ hướng đối tượng (ORM) cho 26 bảng cơ sở dữ liệu quan hệ, tận dụng `@EnableJpaAuditing` tự động ghi nhận `createdAt`/`updatedAt`, `JpaSpecificationExecutor` cho bộ lọc sản phẩm đa tiêu chí và `@Lock(LockModeType.PESSIMISTIC_WRITE)` để khóa bi quan bản ghi khi trừ tồn kho.
- **`spring-boot-starter-validation`:** Kiểm tra hợp lệ đầu vào ngay ở lớp Request DTO (`@NotBlank`, `@NotNull`, `@Min`, `@DecimalMin`, `@Email`, `@Size`) kết hợp `@RestControllerAdvice` (`GlobalExceptionHandler`) chuẩn hóa phản hồi lỗi HTTP `400/401/403/404/500`.
- **`spring-boot-starter-mail` & `@EnableAsync`:** Gửi email xác nhận đơn hàng, cập nhật trạng thái và mã OTP đặt lại mật khẩu bất đồng bộ qua `EmailService` mà không làm chậm luồng HTTP chính.
- **`spring-boot-starter-actuator` & `@EnableScheduling` / `@EnableCaching`:** Giám sát sức khỏe hệ thống (`/actuator/health`, `/actuator/info`), lập lịch dọn dẹp đơn online treo quá 30 phút (`OrderCleanupScheduler`), và lưu bộ nhớ đệm cho danh mục (`categories`), sản phẩm nổi bật (`featuredProducts`) và banner (`banners`).

Lựa chọn Spring Boot thay cho các BaaS hoặc framework nhẹ giúp hệ thống toàn quyền kiểm soát giao dịch ACID nhiều bảng (`OrderService.createOrder`), áp đặt các thuật toán tùy biến trong Java và triển khai thuận tiện dưới dạng một tệp JAR độc lập trong container Alpine.

---

## 2.4. Hệ quản trị Cơ sở dữ liệu PostgreSQL

**PostgreSQL** là hệ quản trị cơ sở dữ liệu quan hệ mã nguồn mở mạnh mẽ, hỗ trợ đầy đủ chuẩn ACID và các cơ chế khóa mức dòng (`SELECT ... FOR UPDATE`) [3]. Trong dự án, `docker-compose.yml` sử dụng image `pgvector/pgvector:pg16`, trong khi tệp sao lưu cloud `railway_migration.sql` ghi nhận phiên bản PostgreSQL `17.10`. PostgreSQL được quản lý kết nối qua **HikariCP** (`DataSourceConfig.java`) với thiết lập múi giờ phiên `-c timezone=Asia/Ho_Chi_Minh`.

PostgreSQL đáp ứng xuất sắc ba yêu cầu khắt khe của đồ án:
1. Lưu trữ dữ liệu quan hệ phức tạp (26 bảng từ biến thể SKU, thuộc tính tùy chọn, giỏ hàng đến đơn hàng và nhật ký kiểm toán).
2. Hỗ trợ kiểu `NUMERIC(12,2)` chính xác tuyệt đối cho các phép tính tài chính tiền Việt Nam Đồng (VNĐ).
3. Hỗ trợ khóa dòng bi quan trong giao dịch giúp ngăn chặn hiện tượng tranh chấp tồn kho (race condition) khi nhiều khách hàng cùng mua sản phẩm còn số lượng ít.

---

## 2.5. Công nghệ Frontend React 18, Vite và Tailwind CSS

- **React `18.3.1` & React Router DOM `6.26.2`:** Tổ chức giao diện theo kiến trúc hướng thành phần (Component-Based Architecture), chia tách lớp trạng thái toàn cục bằng React Context API (`AuthContext`, `CartContext`, `WishlistContext`, `CompareContext`) và bảo vệ route quản trị bằng `ProtectedRoute` [4].
- **Vite `5.4.x`:** Công cụ đóng gói và máy chủ phát triển siêu nhanh dùng ESBuild, hỗ trợ proxy `/api` tới `http://localhost:8080` khi phát triển (`vite.config.js`) và tách chunk riêng cho thư viện `three` (`manualChunks: { three: ['three'] }`) khi build production để tối ưu bộ nhớ đệm trình duyệt.
- **Tailwind CSS `3.4.13`:** Hệ thống utility-first CSS giúp chuẩn hóa bảng màu thương hiệu nội thất (`brand` tông gỗ ấm `#af7e59`, `gold` nhấn sang trọng `#cb9131`) và bộ phông chữ tiếng Việt (`Be Vietnam Pro`, `Playfair Display`) được định nghĩa trong `frontend/tailwind.config.js`.
- **Axios `1.7.7`:** Thư viện HTTP client cấu hình trong `frontend/src/api/client.js`, tự động đính kèm header `Authorization: Bearer` và chặn mã lỗi `401` để tự động gọi `/api/v1/auth/refresh-token` rồi thực thi lại yêu cầu ban đầu.

---

## 2.6. Công nghệ Đồ họa 3D WebGL Three.js, PBR và Nén Draco

Để giải quyết bài toán trực quan hóa không gian nội thất trên nền tảng web mà không yêu cầu người dùng cài đặt phần mềm chuyên dụng, hệ thống ứng dụng thư viện **Three.js `0.185.1`** trực tiếp qua API mệnh lệnh (imperative WebGL API) [5] (*ghi chú kỹ thuật: `package.json` có khai báo `@react-three/fiber` và `@react-three/drei`, song toàn bộ mã nguồn thực tế trong `Furniture3DViewer.jsx` và `RoomScene3D.jsx` sử dụng trực tiếp Three.js core để kiểm soát chặt vòng đời bộ nhớ GPU và hiệu ứng hậu kỳ*):

- **Tải mô hình nén Draco & GLTF/GLB (`DRACOLoader`, `GLTFLoader`):** Giảm đáng kể dung lượng truyền tải của các mô hình nội thất 3D chi tiết thông qua bộ giải mã cục bộ `/draco/gltf/`.
- **Chiếu sáng vật lý HDRI & Vật liệu PBR (`RGBELoader`, `PMREMGenerator`, `MeshPhysicalMaterial`):** Ánh xạ môi trường dải tương phản động cao (day/night `.hdr`) để tạo phản xạ tự nhiên trên bề mặt da thật (`clearcoat`), vải nỉ (`sheen`), gỗ sồi/óc chó (kèm map `diffuse`, `normal`, `roughness`, `ao` trong `roomTextures.js`), kim loại xước và kính truyền sáng.
- **Hiệu ứng hậu kỳ và Điều hướng không gian (`RoomScene3D.jsx`):** Tích hợp `EffectComposer` + `UnrealBloomPass`, hai chế độ camera *Đi bộ góc nhìn thứ nhất* (kiểm tra va chạm AABB và độ dốc cầu thang) và *Xoay 360° Orbit*, cùng Minimap radar 2D hỗ trợ dịch chuyển nhanh trong phòng và trong biệt thự 2 tầng.

---

## 2.7. Kiến trúc Phần mềm phân tầng và Giao thức Giao tiếp

Hệ thống Backend tuân thủ chặt chẽ kiến trúc phân tầng (**Layered Architecture**): **Security Filter Layer $\rightarrow$ Controller Layer $\rightarrow$ Service Layer $\rightarrow$ Repository Layer $\rightarrow$ Entity/Database Layer**. Mỗi tầng đảm nhận trách nhiệm đơn nhất: Controller tiếp nhận HTTP/validation DTO; Service thực thi logic nghiệp vụ, giao dịch `@Transactional`, kiểm tra quy tắc và ghi nhật ký; Repository giao tiếp PostgreSQL thông qua Spring Data JPA.

Về giao thức giao tiếp giữa Client và Server, dự án phối hợp linh hoạt ba mô hình:
1. **RESTful HTTP/JSON:** Phục vụ hầu hết thao tác CRUD, tìm kiếm, thanh toán và quản trị, chuẩn hóa gói dữ liệu trả về qua `ApiResponse<T>` (`success`, `message`, `data`, `timestamp`).
2. **Server-Sent Events (SSE):** Được sử dụng tại endpoint `POST /api/v1/chat/stream` (`produces = TEXT_EVENT_STREAM_VALUE`) giúp máy chủ đẩy từng token văn bản AI xuống trình duyệt (`event: meta`, `event: token`, `event: done`) ngay khi Groq sinh câu trả lời, giảm độ trễ cảm nhận của người dùng.
3. **Short Polling & Webhook:** Áp dụng cho luồng thanh toán VietQR/MoMo (modal Frontend truy vấn `GET /api/v1/payments/status/{orderCode}` định kỳ 3 giây trong khi chờ ngân hàng/ví gửi POST webhook xác thực chữ ký về Server).

---

## 2.8. Công nghệ Bảo mật và Toàn vẹn Giao dịch

Cơ chế bảo mật được thiết kế theo chiều sâu trên nhiều lớp:
- **Xác thực Stateless JWT (thư viện `jjwt 0.12.6`):** Sinh Access Token (hạn 24 giờ) chứa `email` và `role`, cùng Refresh Token (hạn 7 ngày) ký bằng thuật toán HMAC-SHA [6]. Khi người dùng đăng xuất (`POST /api/v1/auth/logout`), token bị đưa vào `TokenBlacklistService` cho tới thời điểm hết hạn để ngăn chặn tái sử dụng token bị đánh cắp.
- **Mã hóa mật khẩu & Chống Brute-force:** Mật khẩu người dùng được băm một chiều bằng `BCryptPasswordEncoder`. Cơ chế chống dò mật khẩu tại `AuthService.login` đếm số lần sai theo email và khóa tạm thời **300 giây** nếu sai quá **5 lần** liên tiếp.
- **Phân quyền RBAC (`@EnableMethodSecurity`):** Định nghĩa 5 vai trò trong `Role.java` (`ROLE_CUSTOMER`, `ROLE_STAFF`, `ROLE_WAREHOUSE`, `ROLE_ACCOUNTANT`, `ROLE_ADMIN`), kiểm soát quyền truy cập ở cả `SecurityFilterChain` và chú thích `@PreAuthorize` trên từng phương thức Controller.
- **Chữ ký mật mã đối soát thanh toán:** Sử dụng **HMAC-SHA512** (theo chuẩn VNPay 2.1.0 trên chuỗi tham số sắp xếp tăng dần mã hóa `US_ASCII`) và **HMAC-SHA256** (cho webhook VietQR đối chiếu chuỗi `orderCode|amount|transactionNo`), kết hợp kiểm tra tính duy nhất giao dịch (Idempotency Guard) và kiểm tra chống thanh toán thiếu tiền.

---

## 2.9. Trí tuệ Nhân tạo, Groq Cloud API và Thuật toán RAG Lai

Trợ lý AI trong hệ thống kết hợp mô hình ngôn ngữ lớn (LLM) trên **Groq Cloud API** với đường ống truy xuất tăng cường **Hybrid RAG** do hệ thống tự xây dựng tại `RagService.java` và `BenchmarkService.java`:

### 2.9.1. Mô hình tìm kiếm thưa BM25 (Best Matching 25)
Thuật toán BM25 xếp hạng mức độ liên quan giữa câu truy vấn $Q$ và tài liệu mô tả sản phẩm $D$ (gồm tên, chất liệu, mô tả, danh mục, biến thể và thông số đã được chuẩn hóa bỏ dấu tiếng Việt theo chuẩn Unicode NFD và loại bỏ 33 từ dừng tiếng Việt):

$$\text{Score}_{BM25}(D, Q) = \sum_{t \in Q} \text{IDF}(t) \cdot \frac{f(t, D) \cdot (k_1 + 1)}{f(t, D) + k_1 \cdot \left(1 - b + b \cdot \frac{|D|}{\text{avgdl}}\right)} + \text{Boost}(D, Q)$$

Trong mã nguồn `RagService.searchBm25`, hệ số bão hòa tần suất từ được chọn là $k_1 = 1.2$, hệ số chuẩn hóa độ dài tài liệu $b = 0.75$ [7], và cộng thêm điểm thưởng có trọng số khi khớp tên sản phẩm (`idf * 2.5`), slug (`idf * 2.0`), cụm n-gram 2–4 từ (`+8.0` / `+5.0`) hoặc từ khóa đặc trưng phân biệt (`+12.0`).

### 2.9.2. Biểu diễn Vector dày 128 chiều và Độ tương đồng Cosine
Để khắc phục hạn chế sai lệch chính tả hoặc tìm kiếm mờ theo cụm ký tự của từ khóa rời rạc, `RagService.generateDenseEmbedding` ánh xạ văn bản thành vector 128 chiều thông qua kỹ thuật Feature Hashing trên cả mức từ (`+2.0f`) và mức character 3-gram (`+0.8f`), sau đó chuẩn hóa về độ dài đơn vị $L_2$ ($\|\vec{v}\|_2 = 1$). Độ tương đồng giữa câu hỏi $\vec{q}$ và sản phẩm/tài liệu cẩm nang $\vec{d}$ được tính bằng tích vô hướng Cosine:

$$\text{Cosine}(\vec{q}, \vec{d}) = \frac{\vec{q} \cdot \vec{d}}{\|\vec{q}\|_2 \|\vec{d}\|_2} = \sum_{i=0}^{127} q_i d_i$$

### 2.9.3. Hợp nhất thứ hạng Reciprocal Rank Fusion (RRF) và Thước đo đánh giá IR
Thay vì cộng trực tiếp hai thang điểm có phân phối khác nhau của BM25 và Cosine, hệ thống sử dụng thuật toán **RRF** với hằng số làm mượt $K = 60$ [8]:

$$\text{RRF}(d) = \frac{1}{60 + \text{rank}_{BM25}(d) + 1} + \frac{1}{60 + \text{rank}_{Cosine}(d) + 1} + \text{Bonus}_{\text{term}} + \text{Bonus}_{\text{budget}}$$

Hiệu quả của ba bộ truy xuất (BM25, Dense Vector Cosine, Hybrid RRF) được `BenchmarkService.evaluateRetrievalQuality` đánh giá định lượng trên tập câu hỏi kiểm thử chuẩn bằng ba độ đo chuẩn ngành Truy xuất Thông tin (IR): **Precision@K** (độ chính xác trong top $K$ kết quả), **Recall@K** (độ phủ kết quả liên quan tìm được) và **MRR** (Mean Reciprocal Rank — trung bình nghịch đảo hạng của kết quả đúng đầu tiên).

---

## 2.10. Công cụ Phát triển, Đóng gói và Tổng hợp Đánh giá Công nghệ

Dự án sử dụng **Maven 3.9.x** quản lý vòng đời mã nguồn Backend, **Docker / Docker Compose** đóng gói đa tầng (multi-stage build `maven:3.9.6-eclipse-temurin-17-alpine` chạy trên JRE 17 Alpine; Frontend đóng gói qua `node:20-alpine` phục vụ bằng `nginx:alpine`) và cấu hình triển khai đám mây **Railway** (`railway.toml`). Bảng 2. 1 tổng hợp ưu điểm, hạn chế và mức độ phù hợp thực tế của từng công nghệ trong đồ án.

*Bảng 2. 1: Đánh giá sự phù hợp, ưu điểm và hạn chế của các công nghệ sử dụng*

| Công nghệ | Vai trò trong hệ thống | Ưu điểm nổi bật | Hạn chế / Lưu ý thực tế |
|---|---|---|---|
| **Java 17 & Spring Boot 3.3.4** | Xử lý REST API, SSE, bảo mật, giao dịch đơn hàng | Ổn định, hỗ trợ `BigDecimal`, transaction `@Transactional` chặt chẽ | Thời gian khởi động JVM lâu hơn runtime nhẹ; tiêu thụ RAM cao hơn Node.js |
| **PostgreSQL 16/17 + JPA** | Lưu trữ 26 bảng quan hệ và khóa dòng bi quan | Toàn vẹn ACID cao, hỗ trợ `SELECT ... FOR UPDATE`, tương thích `pgvector` | Đang bật `ddl-auto: update`, cần bổ sung Flyway/Liquibase cho môi trường lớn |
| **React 18 + Vite + Tailwind** | Xây dựng SPA cửa hàng và 12 màn hình Admin | Tốc độ build nhanh, tách chunk tốt, tái sử dụng component cao | Dùng JS thuần thay vì TypeScript nên cần kiểm tra hợp đồng DTO cẩn thận |
| **Three.js 0.185.1 (WebGL)** | Trình xem 3D PBR 360° và Studio Phòng 3D | Kiểm soát sâu HDRI, PBR, Bloom, Draco, collision walkthrough | Tải ban đầu nặng với các model `.glb`/`.bin` và HDRI độ phân giải cao |
| **Spring Security + JJWT** | Xác thực JWT, Blacklist đăng xuất, RBAC 5 vai trò | Chuẩn Stateless dễ mở rộng, ngăn brute-force và tái sử dụng token | `TokenBlacklistService` đang lưu trong RAM, mất trạng thái nếu restart/đa node |
| **Hybrid RAG (BM25 + 128d + RRF)** | Tìm kiếm ngữ nghĩa nội thất, cẩm nang và Benchmark | Tốc độ truy xuất rất nhanh bằng Java thuần, không tốn chi phí Vector DB ngoài | Hashing 128d phụ thuộc vào n-gram từ vựng, chưa mạnh về đồng nghĩa sâu bằng Neural Embedding |
| **VNPay & VietQR Webhooks** | Cổng thanh toán trực tuyến và đối soát tự động | Bảo mật HMAC-SHA512 / SHA256, chống trùng IPN, có QueryDR/Refund | Tích hợp hiện chạy trên Sandbox; luồng MoMo đang dùng webhook mô phỏng |
| **Docker & Railway** | Đóng gói và triển khai môi trường đồng nhất | Tái lập nhanh toàn bộ stack (PostgreSQL + Backend + Nginx) chỉ với một lệnh | Cấu hình mặc định chưa tích hợp Redis phân tán cho cache và rate limit |
