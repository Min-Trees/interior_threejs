-- ============================================================================
--  PHÚ QUÝ - BỘ DỮ LIỆU MỞ RỘNG 72 SẢN PHẨM NỘI THẤT THỰC TẾ (PostgreSQL)
--  Tổng hợp & chuẩn hóa từ thông số thực tế trên Internet (IKEA, JYSK, Nhà Xinh,
--  Baya, Sihoo, FlexiSpot, Herman Miller, Bosch, Häfele, DummyJSON, Course API)
--
--  CÁCH CHẠY:
--    psql -U postgres -h localhost -d phuquy_db -v ON_ERROR_STOP=1 -f backend/src/main/resources/seed/seed_products_72.sql
--
--  Script idempotent: chạy lại nhiều lần không tạo trùng dữ liệu.
--  Tổng sản phẩm sau khi chạy: 36 (hiện có) + 36 (mới) = 72 sản phẩm.
-- ============================================================================

BEGIN;

-- ============================================================================
-- PHẦN 1: SỬA CÁC ẢNH BỊ LỖI 404 TRÊN DỮ LIỆU CŨ (nếu có)
-- ============================================================================

UPDATE products
SET thumbnail = 'https://www.course-api.com/images/store/product-4.jpeg',
    images    = 'https://www.course-api.com/images/store/product-4.jpeg'
WHERE slug = 'ghe-thu-gian-armchair-barcelona'
  AND thumbnail LIKE '%photo-1580481077195-c3a821a58875%';

UPDATE products
SET thumbnail = 'https://www.course-api.com/images/store/product-19.jpeg',
    images    = 'https://www.course-api.com/images/store/product-19.jpeg'
WHERE slug = 'giuong-ngu-go-soi-tatami-nhat-ban'
  AND thumbnail LIKE '%photo-1540518614846-7ede433c4ef2%';

UPDATE products
SET thumbnail = 'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-conference-chair/thumbnail.webp',
    images    = 'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-conference-chair/thumbnail.webp'
WHERE slug = 'ghe-cong-thai-hoc-luoi-ergonomic-master'
  AND thumbnail LIKE '%photo-1589384267710-7a25a5895780%';

UPDATE products
SET thumbnail = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80',
    images    = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80'
WHERE slug = 'ghe-bar-cao-tru-go-dem-da-xoay-luxbar'
  AND thumbnail LIKE '%photo-1532372320572-cda25653a694%';

UPDATE products
SET thumbnail = 'https://www.course-api.com/images/store/product-1.jpeg',
    images    = 'https://www.course-api.com/images/store/product-1.jpeg'
WHERE slug = 'ghe-lam-viec-nang-lung-cong-thai-hoc-ergoplus'
  AND thumbnail LIKE '%photo-1589384267710-7a25a5895780%';

-- ============================================================================
-- PHẦN 2: BỔ SUNG 36 SẢN PHẨM MỚI (TỔNG CATALOG = 72 SẢN PHẨM)
-- ============================================================================

INSERT INTO products (category_id, name, slug, description, price, discount_price, stock_quantity,
                      material, dimensions, color, weight, thumbnail, images,
                      is_featured, is_active, width_cm, depth_cm, height_cm,
                      room_placement_role, model_3d_url)
SELECT c.id, v.name, v.slug, v.description, v.price, v.discount_price, v.stock_quantity,
       v.material, v.dimensions, v.color, v.weight, v.thumbnail, v.images,
       v.is_featured, TRUE, v.width_cm, v.depth_cm, v.height_cm,
       v.room_placement_role, v.model_3d_url
FROM (VALUES
  -- ============ 1. SOFA & GHẾ THƯ GIÃN (+2 => 9) ============
  ('sofa-ghe-thu-gian',
   'Sofa Băng 3 Chỗ Bắc Âu IKEA KIVIK Đệm Lò xo Túi',
   'sofa-bang-3-cho-ikea-kivik-dem-lo-xo',
   'Thiết kế rộng rãi đặc trưng của dòng IKEA KIVIK với tay vịn bản rộng êm ái có thể tựa đầu thoải mái. Đệm ngồi kết hợp mút lạnh đàn hồi cao, lò xo túi độc lập (pocket spring) và lớp memory foam ôm sát cơ thể. Áo bọc polyester 100% tháo rời giặt máy tiện lợi.',
   18500000, 16400000, 12,
   'Khung gỗ tổng hợp + gỗ đặc, mút lạnh + lò xo túi + memory foam, vỏ vải Polyester',
   '228cm x 95cm x 83cm',
   'Xám Anthracite', 68.0,
   'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80,https://www.course-api.com/images/store/product-17.jpeg',
   TRUE, 228.0, 95.0, 83.0, 'SOFA', '/models/furniture/sofa_luxury.glb'),

  ('sofa-ghe-thu-gian',
   'Sofa Giường Góc Đa Năng Có Hộc Chứa Đồ IKEA FRIHETEN',
   'sofa-giuong-goc-da-nang-ikea-friheten',
   'Sofa góc chữ L đa năng chuyển đổi nhanh thành giường ngủ rộng 140x204cm chỉ bằng thao tác kéo khung dưới. Tích hợp khoang chứa đồ ẩn dưới ghế đôn dài giúp lưu trữ chăn ga gọn gàng, tối ưu diện tích cho căn hộ chung cư hiện đại.',
   16900000, 14900000, 10,
   'Khung ván ép, gỗ thông đặc, cơ cấu trượt thép sơn tĩnh điện, vải Skiftebo Polyester',
   '225cm x 151cm x 83cm',
   'Xám đậm Skiftebo', 92.0,
   'https://www.course-api.com/images/store/product-2.jpeg',
   'https://www.course-api.com/images/store/product-2.jpeg,https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=800&q=80',
   TRUE, 225.0, 151.0, 83.0, 'SOFA', '/models/furniture/sofa_luxury.glb'),

  -- ============ 2. BÀN ĂN & BÀN TRÀ (+4 => 8) ============
  ('ban-an-ban-tra',
   'Bàn Ăn Kéo Dài Gỗ Sồi Tự Nhiên IKEA EKEDALEN 4-8 Chỗ',
   'ban-an-keo-dai-go-soi-ikea-ekedalen',
   'Bàn ăn thông minh có lá mở rộng giấu gọn dưới mặt bàn, dễ dàng kéo dài từ 120cm thành 180cm hoặc 240cm chỉ bởi một người. Chân bàn luôn dịch chuyển ra góc khi kéo dài để không vướng chân người ngồi. Mặt bàn phủ veneer gỗ tần bì/sồi sơn bóng mờ.',
   11800000, 10500000, 14,
   'Chân gỗ sồi/bạch dương đặc, mặt bàn veneer gỗ sồi phủ sơn acrylic bảo vệ',
   '180-240cm x 90cm x 75cm',
   'Nâu sồi trầm', 58.0,
   'https://www.course-api.com/images/store/product-5.jpeg',
   'https://www.course-api.com/images/store/product-5.jpeg,https://www.course-api.com/images/store/product-22.jpeg',
   TRUE, 180.0, 90.0, 75.0, 'DINING_TABLE', '/models/furniture/dining_table/scene.gltf'),

  ('ban-an-ban-tra',
   'Bàn Ăn Gỗ Keo Nguyên Khối Dáng Dài IKEA SKOGSTA 235cm',
   'ban-an-go-keo-nguyen-khoi-ikea-skogsta',
   'Bàn ăn cỡ đại 8-10 người làm từ gỗ keo nguyên khối (Solid Acacia) với đường vân gỗ sống động và các khớp mộng truyền thống chắc chắn. Thiết kế vát cạnh tinh tế kết hợp thanh giằng chân vững chãi, phù hợp phòng ăn biệt thự và gia đình đông thành viên.',
   19500000, 17800000, 7,
   '100% Gỗ keo tự nhiên nguyên khối phủ sáp dầu bảo vệ bề mặt',
   '235cm x 100cm x 74cm',
   'Nâu gỗ keo tự nhiên', 84.0,
   'https://www.course-api.com/images/store/product-3.jpeg',
   'https://www.course-api.com/images/store/product-3.jpeg',
   FALSE, 235.0, 100.0, 74.0, 'DINING_TABLE', '/models/furniture/dining_table/scene.gltf'),

  ('ban-an-ban-tra',
   'Bàn Ăn Gỗ Sồi Mỹ Mặt Ghép Thanh IKEA MÖRBYLÅNGA 220cm',
   'ban-an-go-soi-my-ikea-morbylanga-220',
   'Sản phẩm lấy cảm hứng từ bàn thợ mộc cổ điển Bắc Âu. Lớp gỗ sồi thật dày 3mm ghép ván dài trên cốt gỗ cứng tạo vẻ ngoài như một tấm ván nguyên khối nhưng chống cong vênh co ngót tuyệt vời trong khí hậu nóng ẩm.',
   22900000, 20500000, 6,
   'Chân gỗ sồi tự nhiên nguyên khối, mặt bàn ván sồi dày phủ dầu cứng',
   '220cm x 100cm x 75cm',
   'Nâu sồi cổ điển', 79.0,
   'https://www.course-api.com/images/store/product-22.jpeg',
   'https://www.course-api.com/images/store/product-22.jpeg',
   TRUE, 220.0, 100.0, 75.0, 'DINING_TABLE', '/models/furniture/dining_table/scene.gltf'),

  ('ban-an-ban-tra',
   'Bàn Trà Tròn Minimalist Chân Gỗ Tự Nhiên Nordic Round',
   'ban-tra-tron-minimalist-nordic-round',
   'Bàn trà tròn nhỏ gọn đường kính 75cm với mặt bàn bo viền chống tràn, sơn mờ chống bám vân tay. Chân gỗ cao su tự nhiên vát chéo 15 độ tạo sự thanh thoát cho phòng khách chung cư 15-20m2 hoặc góc ban công có mái che.',
   3650000, 3190000, 24,
   'Mặt MDF lõi xanh phủ Melamine nhám, chân gỗ sồi tiện CNC',
   '75cm x 75cm x 44cm',
   'Trắng sữa + Gỗ sồi', 14.5,
   'https://images.unsplash.com/photo-1533090481720-856c6e3c1fdc?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1533090481720-856c6e3c1fdc?auto=format&fit=crop&w=800&q=80',
   FALSE, 75.0, 75.0, 44.0, 'COFFEE_TABLE', '/models/furniture/coffee_table/scene.gltf'),

  -- ============ 3. GIƯỜNG NGỦ CAO CẤP (+4 => 8) ============
  ('giuong-ngu-cao-cap',
   'Giường Ngủ Tối Giản Có Hộc Kéo Lưu Trữ IKEA MALM 160x200',
   'giuong-ngu-toi-gian-co-hoc-keo-ikea-malm',
   'Giường ngủ biểu tượng phong cách tối giản với 4 ngăn kéo gầm giường cỡ lớn gắn bánh xe trượt êm. Thanh đỡ giữa bằng thép mạ kẽm SKORVA chịu tải cao, thành giường điều chỉnh độ cao phù hợp nhiều độ dày nệm từ 15cm đến 30cm.',
   11900000, 10600000, 15,
   'Gỗ ép phủ veneer gỗ sồi/sơn acrylic trắng, thanh đỡ thép mạ kẽm SKORVA',
   '209cm x 176cm x 100cm (Nệm 160x200cm)',
   'Nâu sồi trắng', 68.0,
   'https://www.course-api.com/images/store/product-6.jpeg',
   'https://www.course-api.com/images/store/product-6.jpeg',
   TRUE, 176.0, 209.0, 100.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('giuong-ngu-cao-cap',
   'Giường Ngủ Tân Cổ Điển Bọc Nhung Ý Annibale Colombo Luxury',
   'giuong-ngu-tan-co-dien-annibale-colombo',
   'Thiết kế đầu giường chần nút quả trám sang trọng mang phong cách biệt thự Ý. Khung gỗ tự nhiên gia công tỉ mỉ, lớp nhung tuyết mềm mịn chống bám bụi, mang lại điểm nhấn quý phái cho phòng ngủ Master.',
   38900000, 34900000, 5,
   'Khung gỗ dẻ gai châu Âu, vải nhung Ý cao cấp, chân gỗ sơn mạ đồng',
   '215cm x 195cm x 125cm (Nệm 180x200cm)',
   'Trắng ngà hoàng gia', 98.0,
   'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/thumbnail.webp',
   'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/thumbnail.webp',
   TRUE, 195.0, 215.0, 125.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('giuong-ngu-cao-cap',
   'Giường Ngủ Gỗ Thông Bắc Âu IKEA HEMNES 180x200',
   'giuong-ngu-go-thong-bac-au-ikea-hemnes',
   'Làm từ 100% gỗ thông tự nhiên nguyên khối từ rừng trồng bền vững FSC, sơn phủ lacquer mờ giữ trọn cảm giác mộc mạc. Vạt giường nan gỗ bạch dương đàn hồi giúp lưu thông không khí dưới nệm và hỗ trợ cột sống khi ngủ.',
   13800000, 12200000, 12,
   'Gỗ thông nguyên khối chứng nhận FSC, nan giường gỗ bạch dương uốn cong',
   '211cm x 194cm x 120cm (Nệm 180x200cm)',
   'Trắng sơn mờ', 62.0,
   'https://www.course-api.com/images/store/product-19.jpeg',
   'https://www.course-api.com/images/store/product-19.jpeg',
   FALSE, 194.0, 211.0, 120.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('giuong-ngu-cao-cap',
   'Tủ Đầu Giường Gỗ Anh Đào African Cherry 2 Ngăn Kéo',
   'tu-dau-giuong-go-anh-dao-african-cherry',
   'Tab đầu giường làm từ gỗ anh đào châu Phi sắc nâu đỏ ấm áp, hoàn thiện sơn bóng nhẹ bảo vệ vân gỗ. Hai ngăn kéo ray bi giảm chấn đóng mở nhẹ nhàng không gây tiếng động ban đêm, kích thước gọn vừa vặn cạnh giường.',
   4650000, 3990000, 22,
   'Gỗ anh đào tự nhiên kết hợp veneer cao cấp, ray trượt giảm chấn thép',
   '52cm x 42cm x 56cm',
   'Nâu đỏ anh đào', 18.0,
   'https://cdn.dummyjson.com/product-images/furniture/bedside-table-african-cherry/thumbnail.webp',
   'https://cdn.dummyjson.com/product-images/furniture/bedside-table-african-cherry/thumbnail.webp',
   FALSE, 52.0, 42.0, 56.0, 'WARDROBE', '/models/furniture/cabinet/scene.gltf'),

  -- ============ 4. TỦ QUẦN ÁO & KỆ SÁCH (+3 => 8) ============
  ('tu-quan-ao-ke-sach',
   'Hệ Tủ Quần Áo Module Cánh Lùa IKEA PAX 200x236cm',
   'he-tu-quan-ao-module-canh-lua-ikea-pax',
   'Hệ tủ quần áo kịch trần thông minh theo chuẩn IKEA PAX rộng 200cm, sâu 58cm, cao 236cm. Trang bị hệ cửa lùa tiết kiệm không gian mở cánh, tích hợp thanh treo đồ KOMPLEMENT, khay chia phụ kiện trang sức và 4 ngăn kéo lưới thông thoáng.',
   24500000, 21900000, 8,
   'Ván dăm chống ẩm phủ Melamine cao cấp, phụ kiện ray nhôm KOMPLEMENT',
   '200cm x 58cm x 236cm',
   'Trắng nhám + Gỗ sồi', 148.0,
   'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80',
   TRUE, 200.0, 58.0, 236.0, 'WARDROBE', '/models/furniture/cabinet/scene.gltf'),

  ('tu-quan-ao-ke-sach',
   'Kệ Sách 5 Tầng Kinh Điển IKEA BILLY Oak Veneer 80x202cm',
   'ke-sach-5-tang-kinh-dien-ikea-billy',
   'Mẫu kệ sách bán chạy nhất thế giới nhờ tính linh hoạt vượt trội. Các đợt kệ có thể điều chỉnh độ cao theo từng khổ sách, thiết kế chiều sâu 28cm giúp không chiếm nhiều diện tích hành lang hoặc phòng làm việc tại nhà.',
   3450000, 2990000, 30,
   'Ván dăm phủ veneer gỗ sồi tự nhiên, hậu MDF đồng màu, chốt đỡ kim loại',
   '80cm x 28cm x 202cm',
   'Vân gỗ sồi sáng', 34.0,
   'https://www.course-api.com/images/store/product-13.jpeg',
   'https://www.course-api.com/images/store/product-13.jpeg',
   FALSE, 80.0, 28.0, 202.0, 'BOOKSHELF', '/models/furniture/bookshelf/scene.gltf'),

  ('tu-quan-ao-ke-sach',
   'Kệ Vuông Đa Năng 4x2 Ô Ngăn Phòng IKEA KALLAX',
   'ke-vuong-da-nang-4x2-o-ikea-kallax',
   'Kệ vuông 8 ô đối xứng có thể đặt đứng làm kệ sách hoặc đặt nằm ngang làm kệ tivi kiêm vách ngăn phòng khách. Khung dày 3.5cm chắc chắn, chịu tải 13kg mỗi ô, tương thích các giỏ mây và hộp vải đựng đồ chuẩn 33x33cm.',
   4200000, 3690000, 25,
   'Khung gỗ lõi tổ ong siêu nhẹ bền lực, phủ sơn acrylic mờ chống trầy',
   '77cm x 39cm x 147cm',
   'Trắng tinh tế', 29.0,
   'https://www.course-api.com/images/store/product-7.jpeg',
   'https://www.course-api.com/images/store/product-7.jpeg',
   FALSE, 77.0, 39.0, 147.0, 'BOOKSHELF', '/models/furniture/bookshelf/scene.gltf'),

  -- ============ 5. BÀN GHẾ LÀM VIỆC (+4 => 8) ============
  ('ban-ghe-lam-viec',
   'Ghế Công Thái Học Sihoo M57 Full Lưới Dragon Mesh',
   'ghe-cong-thai-hoc-sihoo-m57-full-luoi',
   'Mẫu ghế công thái học quốc dân sử dụng lưới Dragon Mesh thoáng khí cả phần lưng và mâm ngồi, đặc biệt phù hợp khí hậu nhiệt đới Việt Nam. Hỗ trợ kê tay 3D, tựa đầu điều chỉnh đa hướng, đệm thắt lưng 2 chiều và ngả lưng 126 độ.',
   4290000, 3790000, 28,
   'Lưới Dragon Mesh thoáng khí, chân hợp kim nhôm đúc, Piston Class 3 BIFMA',
   '68cm x 65cm x 110-127cm',
   'Đen / Xám bạc', 19.5,
   'https://www.course-api.com/images/store/product-1.jpeg',
   'https://www.course-api.com/images/store/product-1.jpeg',
   TRUE, 68.0, 65.0, 127.0, 'OFFICE_CHAIR', '/models/furniture/office_chair/scene.gltf'),

  ('ban-ghe-lam-viec',
   'Ghế Công Thái Học Cao Cấp Herman Miller Aeron Size B',
   'ghe-cong-thai-hoc-herman-miller-aeron-size-b',
   'Biểu tượng đỉnh cao về công thái học với màng lưới Pellicle 8Z chia 8 vùng căng độc quyền giúp phân tán áp lực cột sống đồng đều. Hệ thống PostureFit SL nâng đỡ vùng xương cùng, cơ chế ngả Harmonic 2 mượt mà, bảo hành chuẩn 12 năm.',
   28900000, 25900000, 6,
   'Màng lưới Pellicle 8Z độc quyền, khung nhôm đúc tái chế, kê tay vinyl mềm',
   '68cm x 67cm x 104cm (Size B chuẩn 1m60-1m85)',
   'Graphite Xám Than', 20.0,
   'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-conference-chair/thumbnail.webp',
   'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-conference-chair/thumbnail.webp',
   TRUE, 68.0, 67.0, 104.0, 'OFFICE_CHAIR', '/models/furniture/office_chair/scene.gltf'),

  ('ban-ghe-lam-viec',
   'Bàn Nâng Hạ Điện Tử FlexiSpot E7 Khung Thép 3 Cấp Dual-Motor',
   'ban-nang-ha-dien-tu-flexispot-e7-dual-motor',
   'Khung bàn nâng hạ 3 tầng cột thép carbon cán nguội siêu vững, tải trọng lên tới 160kg không rung lắc ở độ cao tối đa 125cm. Bảng điều khiển LED cảm ứng ghi nhớ 4 độ cao, khóa trẻ em và cảm biến chống va chạm tự động dừng.',
   10900000, 9490000, 15,
   'Khung thép carbon SPCC, động cơ kép Dual Motor, mặt bàn gỗ tre/sồi 25mm',
   '160cm x 80cm x Cao 60-125cm',
   'Đen mờ + Mặt gỗ tre', 46.0,
   'https://www.course-api.com/images/store/product-20.jpeg',
   'https://www.course-api.com/images/store/product-20.jpeg',
   TRUE, 160.0, 80.0, 125.0, 'DESK', '/models/furniture/desk/scene.gltf'),

  ('ban-ghe-lam-viec',
   'Bàn Làm Việc IKEA BEKANT Kèm Hộc Tủ 5 Ngăn ALEX',
   'ban-lam-viec-ikea-bekant-kem-hoc-tu-alex',
   'Combo bàn làm việc văn phòng tại gia gồm mặt bàn BEKANT bo góc an toàn 160x80cm kèm lưới đi dây ẩn bên dưới và hộc tủ 5 ngăn ALEX (36x58x70cm) lưu trữ tài liệu, phụ kiện công nghệ gọn gàng.',
   8600000, 7490000, 18,
   'Mặt bàn phủ Melamine chống lóa, chân thép sơn tĩnh điện, tủ MDF sơn acrylic',
   '160cm x 80cm x 75cm',
   'Trắng + Gỗ sồi sáng', 41.0,
   'https://www.course-api.com/images/store/product-21.jpeg',
   'https://www.course-api.com/images/store/product-21.jpeg',
   FALSE, 160.0, 80.0, 75.0, 'DESK', '/models/furniture/desk/scene.gltf'),

  -- ============ 6. GHẾ ĂN & GHẾ BAR (+4 => 7) ============
  ('ghe-an-ghe-bar',
   'Ghế Ăn Bọc Nỉ Chân Thép Vân Gỗ JYSK JONSTRUP',
   'ghe-an-boc-ni-chan-thep-jysk-jonstrup',
   'Dòng ghế ăn Bắc Âu được ưa chuộng nhờ dáng vỏ sò ôm lưng nhẹ nhàng, mặt ngồi bọc vải polyester êm ái dễ lau chùi. Chân thép sơn tĩnh điện giả vân gỗ sồi giúp vừa mang nét ấm áp của gỗ vừa chống mối mọt tuyệt đối.',
   1850000, 1590000, 40,
   'Vỏ đệm mút bọc vải Polyester/da PU, chân thép sơn tĩnh điện vân sồi',
   '44cm x 53cm x 87cm',
   'Xám + Chân sồi', 5.8,
   'https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=800&q=80',
   FALSE, 44.0, 53.0, 87.0, 'DINING_TABLE', '/models/furniture/dining_chair/scene.gltf'),

  ('ghe-an-ghe-bar',
   'Ghế Bar Quầy Bếp Bọc Da Cognac JYSK JONSTRUP High Stool',
   'ghe-bar-quay-bep-jysk-jonstrup-high-stool',
   'Phiên bản ghế bar cao 76cm đồng bộ với bộ sưu tập JONSTRUP, có thanh gác chân thép chắc chắn sơn đen mờ. Phù hợp với đảo bếp cao 90-105cm, quầy bar gia đình hoặc không gian cafe tối giản.',
   2650000, 2290000, 32,
   'Đệm da PU Cognac chống thấm, khung chân thép sơn tĩnh điện đen mờ',
   '44cm x 50cm x 99cm (Cao ngồi 76cm)',
   'Nâu Cognac + Đen', 7.2,
   'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80',
   FALSE, 44.0, 50.0, 99.0, 'DINING_TABLE', '/models/furniture/dining_chair/scene.gltf'),

  ('ghe-an-ghe-bar',
   'Ghế Thư Giãn Uốn Gỗ Bạch Dương Đan Mạch IKEA POÄNG',
   'ghe-thu-gian-uon-go-bach-duong-ikea-poang',
   'Ghế đọc sách kinh điển với khung gỗ bạch dương ép nhiều lớp có độ đàn hồi tự nhiên như nhún nhẹ theo chuyển động cơ thể. Tựa lưng cao nâng đỡ vùng cổ và gáy, đệm ngồi bọc vải cotton/da thật có thể thay đổi vỏ.',
   3950000, 3490000, 22,
   'Khung gỗ bạch dương uốn nhiệt phủ sơn bóng mờ, đệm vải cotton Knisa',
   '68cm x 82cm x 100cm',
   'Gỗ sáng + Be Knisa', 10.5,
   'https://www.course-api.com/images/store/product-14.jpeg',
   'https://www.course-api.com/images/store/product-14.jpeg',
   TRUE, 68.0, 82.0, 100.0, 'SOFA', '/models/furniture/armchair_barcelona.glb'),

  ('ghe-an-ghe-bar',
   'Ghế Bành Bọc Da Lộn Cao Cấp Suede Lounge Chair',
   'ghe-banh-boc-da-lon-suede-lounge-chair',
   'Ghế đơn tiếp khách bọc da lộn cao cấp kết hợp khung chân gỗ tần bì sẫm màu, tạo cảm giác ấm cúng và sang trọng cho góc phòng khách, phòng ngủ master hoặc phòng làm việc giám đốc.',
   7400000, 6500000, 14,
   'Da lộn Microfiber chống xước, đệm mút D40, khung chân gỗ tần bì',
   '74cm x 78cm x 82cm',
   'Nâu da bò nhám', 16.0,
   'https://www.course-api.com/images/store/product-16.jpeg',
   'https://www.course-api.com/images/store/product-16.jpeg',
   FALSE, 74.0, 78.0, 82.0, 'SOFA', '/models/furniture/armchair_barcelona.glb'),

  -- ============ 7. NỘI THẤT TRANG TRÍ (+4 => 7) ============
  ('noi-that-trang-tri',
   'Đèn Thả Trần Chụp Gỗ Tự Nhiên Bắc Âu Wood Pendant Lamp',
   'den-tha-tran-chup-go-bac-au-pendant-lamp',
   'Đèn thả trần tiện từ gỗ tần bì tự nhiên xử lý chống mối mọt, chụp đèn lan tỏa ánh sáng vàng 3000K ấm áp xuống bàn ăn hoặc đảo bếp. Dây treo lõi dù chịu lực điều chỉnh linh hoạt độ cao từ 40cm đến 150cm.',
   1850000, 1550000, 35,
   'Gỗ tần bì tự nhiên, chóa nhôm tản nhiệt, đui đèn E27 kèm bóng LED 9W',
   'Đường kính 35cm x Cao 28cm',
   'Gỗ tự nhiên', 2.4,
   'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80',
   FALSE, 35.0, 35.0, 28.0, 'FLOOR_LAMP', '/models/furniture/lamp/scene.gltf'),

  ('noi-that-trang-tri',
   'Đèn Bàn Kiến Trúc Sư Cần Xoay Kim Loại Đen Architect Lamp',
   'den-ban-kien-truc-su-kim-loai-architect-lamp',
   'Đèn bàn học và làm việc kiểu cần xoay lò xo kép chuẩn kiến trúc sư, dễ dàng điều chỉnh góc chiếu 360 độ mà không chói màn hình máy tính. Đế kim loại nặng vững chãi hoặc kẹp cạnh bàn tiện dụng.',
   980000, 790000, 50,
   'Hợp kim thép sơn tĩnh điện đen mờ, khớp lò xo thép không gỉ',
   '18cm x 45cm x Cao 55cm',
   'Đen mờ', 2.1,
   'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80',
   FALSE, 18.0, 45.0, 55.0, 'FLOOR_LAMP', '/models/furniture/lamp/scene.gltf'),

  ('noi-that-trang-tri',
   'Kệ Treo Tường Tam Giác Hình Học Minimalist Wall Shelf',
   'ke-treo-tuong-hinh-hoc-minimalist-wall-shelf',
   'Bộ kệ treo tường trang trí thiết kế hình học hiện đại kết hợp thanh gỗ thông tự nhiên và khung sắt sơn tĩnh điện. Phù hợp trưng bày nến thơm, bình gốm, cây mini và sách trang trí tại phòng khách.',
   1250000, 990000, 42,
   'Khung sắt hộp sơn tĩnh điện, đợt gỗ thông New Zealand phủ dầu',
   '90cm x 22cm x 45cm',
   'Đen + Gỗ thông', 5.5,
   'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80',
   FALSE, 90.0, 22.0, 45.0, 'BOOKSHELF', '/models/furniture/bookshelf/scene.gltf'),

  ('noi-that-trang-tri',
   'Bộ Chậu Cây Monstera & Bình Gốm Sứ Trang Trí Hanano',
   'bo-chau-cay-monstera-binh-gom-hanano',
   'Cây xanh nội thất Monstera kết hợp bộ bình gốm sứ thủ công phong cách Japandi, mang sắc xanh tươi mát và sự cân bằng thiên nhiên vào góc sofa hoặc bàn trà.',
   1150000, 950000, 38,
   'Chậu gốm sứ tráng men mờ nung 1200°C, cây trang trí cao cấp kèm sỏi trắng',
   '35cm x 35cm x 95cm',
   'Trắng gốm + Xanh lá', 6.8,
   'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80',
   FALSE, 35.0, 35.0, 95.0, 'FLOOR_LAMP', '/models/furniture/plant/scene.gltf'),

  -- ============ 8. NỘI THẤT NGOÀI TRỜI (+4 => 6) ============
  ('noi-that-ngoai-troi',
   'Bộ Bàn Ghế Ban Công Gấp Gọn Gỗ Keo IKEA TÄRNÖ (Bàn + 2 Ghế)',
   'bo-ban-ghe-ban-cong-gap-gon-ikea-tarno',
   'Bộ bàn trà ban công nhỏ gọn gồm 1 bàn 55x54cm và 2 ghế gấp gọn giúp tiết kiệm tối đa diện tích chung cư. Nan gỗ keo xử lý sơn ngoài trời kết hợp khung thép sơn tĩnh điện chống gỉ sét dưới mưa nắng.',
   2450000, 2090000, 28,
   'Nan gỗ keo Acacia đặc phủ sơn ngoài trời, khung thép sơn bột polyester',
   'Bàn: 55x54x70cm; Ghế: 39x40x79cm',
   'Nâu gỗ keo + Đen', 13.5,
   'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80',
   TRUE, 55.0, 54.0, 70.0, 'DINING_TABLE', '/models/furniture/dining_table/scene.gltf'),

  ('noi-that-ngoai-troi',
   'Ghế Bành Sân Vườn Gỗ Keo Ngả Lưng 5 Nấc IKEA ÄPPLARÖ',
   'ghe-banh-san-vuon-go-keo-ikea-applaro',
   'Ghế bành thư giãn ngoài trời có cơ chế điều chỉnh tựa lưng 5 góc độ tiện lợi khi đọc sách hoặc tắm nắng sân thượng. Gỗ keo cứng cáp phủ nhiều lớp dầu bảo vệ chống tia UV và ẩm mốc.',
   3490000, 2990000, 18,
   'Gỗ keo Acacia đặc sơn phủ bảo vệ đa lớp ngoài trời, chốt thép không gỉ',
   '62cm x 65cm x 82cm',
   'Nâu ấm Acacia', 11.2,
   'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80',
   FALSE, 62.0, 65.0, 82.0, 'SOFA', '/models/furniture/armchair_barcelona.glb'),

  ('noi-that-ngoai-troi',
   'Bộ Bàn Ăn Sân Vườn Gỗ Keo 6 Chỗ IKEA NÄMMARÖ 200cm',
   'bo-ban-an-san-vuon-go-keo-ikea-nammaro',
   'Bộ bàn ăn ngoài trời kích thước rộng 200x75cm dành cho sân vườn, hiên nhà hoặc khu tiệc BBQ gia đình. Thiết kế khe thoát nước giữa các thanh gỗ mặt bàn giúp bề mặt nhanh khô sau mưa và dễ vệ sinh.',
   14900000, 13200000, 9,
   'Gỗ keo nguyên khối tẩm sấy xử lý chống thấm ngoài trời chuẩn Bắc Âu',
   '200cm x 75cm x 74cm',
   'Nâu sáng Acacia', 48.0,
   'https://www.course-api.com/images/store/product-5.jpeg',
   'https://www.course-api.com/images/store/product-5.jpeg',
   TRUE, 200.0, 75.0, 74.0, 'DINING_TABLE', '/models/furniture/dining_table/scene.gltf'),

  ('noi-that-ngoai-troi',
   'Ghế Xích Đu Tổ Chim Đan Mây Nhựa PE Kháng UV Decoration Swing',
   'ghe-xich-du-to-chim-dan-may-nhua-swing',
   'Ghế xích đu giọt nước khung thép sơn tĩnh điện chịu lực 150kg kết hợp sợi mây nhựa PE kháng tia UV không giòn gãy ngoài nắng. Kèm bộ đệm vải trượt nước Sunbrella êm ái cho ban công và sân vườn.',
   5450000, 4790000, 14,
   'Khung thép ống dày 2.5mm sơn tĩnh điện, mây nhựa PE kháng UV, đệm trượt nước',
   '105cm x 105cm x 195cm',
   'Nâu mây + Đệm trắng kem', 28.0,
   'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/thumbnail.webp',
   'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/thumbnail.webp',
   FALSE, 105.0, 105.0, 195.0, 'FLOOR_LAMP', '/models/furniture/armchair_barcelona.glb'),

  -- ============ 9. PHÒNG NGỦ TRẺ EM (+4 => 6) ============
  ('phong-ngu-tre-em',
   'Giường Trẻ Em Thông Minh IKEA SLÄKT Kèm Giường Phụ & Ngăn Kéo',
   'giuong-tre-em-thong-minh-ikea-slakt',
   'Giường ngủ 2 tầng trượt kéo dành cho bé từ 6 tuổi, dễ dàng kéo giường phụ bên dưới cho bạn bè hoặc người thân ngủ lại, kèm 2 ngăn kéo lớn đựng quần áo và đồ chơi. Góc cạnh bo tròn an toàn tuyệt đối.',
   8900000, 7850000, 14,
   'Gỗ MDF đạt chuẩn E1 an toàn cho trẻ, lõi tổ ong nhẹ, sơn gốc nước không chì',
   '206cm x 96cm x 78cm (Nệm 90x200cm)',
   'Trắng tinh khôi', 54.0,
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   TRUE, 96.0, 206.0, 78.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('phong-ngu-tre-em',
   'Giường Trẻ Em Kéo Dài Theo Độ Tuổi IKEA BUSUNGE 138-209cm',
   'giuong-tre-em-keo-dai-ikea-busunge',
   'Giường có thể kéo dài chiều dài từ 138cm đến 209cm để lớn lên cùng bé từ 3 đến 14 tuổi mà không cần đổi giường mới. Nan giường gỗ thông chắc chắn chịu tải cao, sơn bo tròn mềm mại.',
   6450000, 5690000, 16,
   'Ván sợi & gỗ thông đặc, sơn gốc nước đạt tiêu chuẩn an toàn trẻ em EN71',
   '138-209cm x 90cm x 100cm',
   'Trắng / Hồng pastel', 42.0,
   'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80',
   FALSE, 90.0, 170.0, 100.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('phong-ngu-tre-em',
   'Cũi & Giường Em Bé Gỗ Sồi Tự Nhiên IKEA SUNDVIK 70x132cm',
   'cui-giuong-em-be-go-soi-ikea-sundvik',
   'Cũi đa năng cho bé sơ sinh đến 4 tuổi làm từ gỗ sồi/dẻ gai tự nhiên bền bỉ. Đáy cũi chỉnh được 2 độ cao an toàn, có thể tháo 1 bên thanh chắn khi bé biết tự trèo lên xuống thành giường nhỏ.',
   5200000, 4590000, 20,
   'Gỗ dẻ gai/thông tự nhiên chứng nhận FSC, sơn bóng acrylic không độc hại',
   '138cm x 76cm x 88cm',
   'Trắng kem', 26.0,
   'https://images.unsplash.com/photo-1591129841117-3adfd313e34f?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1591129841117-3adfd313e34f?auto=format&fit=crop&w=800&q=80',
   FALSE, 76.0, 138.0, 88.0, 'BED', '/models/furniture/bed/scene.gltf'),

  ('phong-ngu-tre-em',
   'Kệ Lưu Trữ Đồ Chơi Trẻ Em 6 Khay Nhựa IKEA TROFAST',
   'ke-luu-tru-do-choi-tre-em-ikea-trofast',
   'Hệ khung gỗ thông thiết kế rãnh trượt kèm 6 hộp nhựa PP an toàn tháo lắp nhẹ nhàng giúp trẻ tự hình thành thói quen phân loại và dọn dẹp đồ chơi. Chiều cao 56cm vừa tầm với của bé mầm non và tiểu học.',
   2950000, 2590000, 34,
   'Khung gỗ thông tự nhiên, hộp nhựa Polypropylene tái chế an toàn BPA-free',
   '99cm x 44cm x 56cm',
   'Gỗ thông + Trắng', 17.0,
   'https://www.course-api.com/images/store/product-11.jpeg',
   'https://www.course-api.com/images/store/product-11.jpeg',
   TRUE, 99.0, 44.0, 56.0, 'BOOKSHELF', '/models/furniture/bookshelf/scene.gltf'),

  -- ============ 10. TỦ BẾP & THIẾT BỊ BẾP (+3 => 5) ============
  ('tu-bep-thiet-bi-bep',
   'Bếp Từ 3 Vùng Nấu Bosch PID675DC1E Series 8 Kính Schott Ceran',
   'bep-tu-3-vung-nau-bosch-pid675dc1e-series-8',
   'Bếp từ cao cấp nhập khẩu Tây Ban Nha thuộc dòng Bosch Series 8 với 3 vùng nấu gồm 1 vùng siêu lớn Maxx 32cm. Mặt kính Schott Ceran vát cạnh bo viền nhôm chống va đập, cảm biến chiên xào 5 cấp độ PerfectFry và gia nhiệt nhanh PowerBoost.',
   16800000, 14900000, 12,
   'Mặt kính Schott Ceran Đức chịu nhiệt 750°C, bo viền nhôm ComfortProfil',
   '60.6cm x 52.7cm x 5.1cm (Khoét đá 56x49cm)',
   'Đen kính vát viền bạc', 14.2,
   'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80',
   TRUE, 60.6, 52.7, 5.1, NULL, NULL),

  ('tu-bep-thiet-bi-bep',
   'Máy Hút Mùi Kính Nghiêng Cảm Ứng Häfele 90cm HH-WI90B',
   'may-hut-mui-kinh-nghieng-hafele-90cm',
   'Máy hút mùi áp tường kính nghiêng sang trọng chuẩn Đức thương hiệu Häfele, công suất hút 900m3/h với động cơ tuabin đôi độ ồn thấp dưới 60dB. Lưới lọc mỡ 5 lớp bằng nhôm tháo rời rửa máy rửa bát được.',
   11400000, 9850000, 10,
   'Thân thép không gỉ + kính cường lực đen bóng, bộ lọc than hoạt tính',
   '90cm x 42cm x 50cm',
   'Đen kính + Inox', 18.5,
   'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80',
   FALSE, 90.0, 42.0, 50.0, NULL, NULL),

  ('tu-bep-thiet-bi-bep',
   'Hệ Tủ Bếp Chữ L Nhựa Đặc Picomat Cánh Acrylic Kịch Trần 3.6m',
   'he-tu-bep-chu-l-picomat-acrylic-360',
   'Giải pháp tủ bếp chữ L hiện đại chống nước 100% với thùng tủ dưới nhựa đặc Picomat chống mối mọt, cánh Acrylic bóng gương không đường line An Cường, kết hợp mặt đá thạch anh Vicostone vân mây chống ố và phụ kiện nâng Blum.',
   36500000, 32900000, 5,
   'Thùng nhựa PVC Picomat, cánh Acrylic An Cường, đá Vicostone, ray Blum',
   '360cm x 60cm x 235cm (Bếp dưới cao 85cm)',
   'Trắng bóng gương + Vân sồi', 195.0,
   'https://cdn.dummyjson.com/product-images/furniture/wooden-bathroom-sink-with-mirror/thumbnail.webp',
   'https://cdn.dummyjson.com/product-images/furniture/wooden-bathroom-sink-with-mirror/thumbnail.webp,https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80',
   TRUE, 360.0, 60.0, 235.0, NULL, NULL)
) AS v(cat_slug, name, slug, description, price, discount_price, stock_quantity,
        material, dimensions, color, weight, thumbnail, images, is_featured,
        width_cm, depth_cm, height_cm, room_placement_role, model_3d_url)
JOIN categories c ON c.slug = v.cat_slug
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.slug = v.slug);

-- ============================================================================
-- PHẦN 3: BIẾN THỂ SKU CHO CÁC SẢN PHẨM MỚI
-- ============================================================================

INSERT INTO product_variants (product_id, sku, color_name, material_name, dimensions,
                              price, discount_price, stock_quantity, image_url, is_active)
SELECT p.id, v.sku, v.color_name, v.material_name, v.dimensions,
       v.price, v.discount_price, v.stock_quantity, p.thumbnail, TRUE
FROM (VALUES
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'KIVIK-3S-ANTHRACITE', 'Xám Anthracite', 'Vải Tibbleby Polyester', '228cm x 95cm x 83cm', 18500000, 16400000, 6),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'KIVIK-3S-BEIGE', 'Be Tresund', 'Vải Polyester tái chế', '228cm x 95cm x 83cm', 18500000, 16400000, 4),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'KIVIK-4S-CHAISE', 'Xám Anthracite (Góc thư giãn)', 'Vải Tibbleby Polyester', '280cm x 163cm x 83cm', 24900000, 22400000, 2),

  ('sofa-giuong-goc-da-nang-ikea-friheten', 'FRIHETEN-SKIFTEBO-GREY', 'Xám đậm Skiftebo', 'Vải Skiftebo Polyester', '225cm x 151cm x 83cm', 16900000, 14900000, 6),
  ('sofa-giuong-goc-da-nang-ikea-friheten', 'FRIHETEN-BOMSTAD-BLACK', 'Đen Bomstad', 'Da tổng hợp Bomstad', '225cm x 151cm x 83cm', 18500000, 16500000, 4),

  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'EKEDALEN-180-OAK', 'Nâu sồi trầm (120-180cm)', 'Gỗ sồi veneer', '120-180cm x 80cm x 75cm', 9900000, 8900000, 8),
  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'EKEDALEN-240-OAK', 'Nâu sồi trầm (180-240cm)', 'Gỗ sồi veneer', '180-240cm x 90cm x 75cm', 11800000, 10500000, 6),
  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'EKEDALEN-240-WHITE', 'Trắng mờ (180-240cm)', 'Gỗ tần bì sơn trắng', '180-240cm x 90cm x 75cm', 11800000, 10500000, 4),

  ('ban-an-go-keo-nguyen-khoi-ikea-skogsta', 'SKOGSTA-235-ACACIA', 'Gỗ keo tự nhiên (235cm)', 'Gỗ keo Acacia đặc', '235cm x 100cm x 74cm', 19500000, 17800000, 5),
  ('ban-an-go-keo-nguyen-khoi-ikea-skogsta', 'SKOGSTA-160-ACACIA', 'Gỗ keo tự nhiên (160cm)', 'Gỗ keo Acacia đặc', '160cm x 81cm x 74cm', 14900000, 13400000, 5),

  ('giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 'MALM-160-OAK', 'Nâu sồi trắng (160x200)', 'Veneer gỗ sồi', '209cm x 176cm x 100cm', 11900000, 10600000, 8),
  ('giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 'MALM-180-WHITE', 'Trắng mờ (180x200)', 'Gỗ công nghiệp sơn Acrylic', '209cm x 196cm x 100cm', 12900000, 11500000, 7),

  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'SIHOO-M57-BLACK', 'Đen Full Lưới', 'Lưới Dragon Mesh + Nhôm', '68cm x 65cm x 127cm', 4290000, 3790000, 16),
  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'SIHOO-M57-GREY', 'Xám Bạc (Có gác chân)', 'Lưới Dragon Mesh + Nhôm', '68cm x 65cm x 127cm', 4790000, 4290000, 12),

  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'AERON-B-GRAPHITE', 'Graphite Xám Than (Size B)', 'Lưới Pellicle 8Z', '68cm x 67cm x 104cm', 28900000, 25900000, 4),
  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'AERON-C-MINERAL', 'Mineral Trắng Xám (Size C)', 'Lưới Pellicle 8Z', '72cm x 70cm x 109cm', 31500000, 28500000, 2),

  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'FLEXISPOT-E7-140', 'Khung đen + Mặt tre 140cm', 'Thép Carbon + Gỗ tre', '140cm x 70cm x 60-125cm', 9900000, 8690000, 8),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'FLEXISPOT-E7-160', 'Khung đen + Mặt tre 160cm', 'Thép Carbon + Gỗ tre', '160cm x 80cm x 60-125cm', 10900000, 9490000, 7),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'FLEXISPOT-E7-WHITE-OAK', 'Khung trắng + Mặt sồi 160cm', 'Thép Carbon + Gỗ sồi', '160cm x 80cm x 60-125cm', 11500000, 9990000, 5),

  ('ghe-an-boc-ni-chan-thep-jysk-jonstrup', 'JONSTRUP-GREY-OAK', 'Xám + Chân vân sồi', 'Vải Polyester + Thép', '44cm x 53cm x 87cm', 1850000, 1590000, 22),
  ('ghe-an-boc-ni-chan-thep-jysk-jonstrup', 'JONSTRUP-COGNAC-BLACK', 'Da nâu Cognac + Chân đen', 'Da PU + Thép sơn đen', '44cm x 53cm x 87cm', 1950000, 1690000, 18),

  ('ghe-thu-gian-uon-go-bach-duong-ikea-poang', 'POANG-BIRCH-BEIGE', 'Gỗ bạch dương + Be', 'Gỗ ép uốn + Vải Cotton', '68cm x 82cm x 100cm', 3950000, 3490000, 12),
  ('ghe-thu-gian-uon-go-bach-duong-ikea-poang', 'POANG-BROWN-LEATHER', 'Gỗ óc chó + Da đen', 'Gỗ ép uốn + Da thật', '68cm x 82cm x 100cm', 5850000, 5200000, 6),

  ('bep-tu-3-vung-nau-bosch-pid675dc1e-series-8', 'BOSCH-PID675DC1E-EU', 'Đen Schott Ceran (Châu Âu)', 'Kính Schott Ceran', '60.6cm x 52.7cm', 16800000, 14900000, 12),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'PICOMAT-L360-WHITE', 'Trắng bóng gương (3.6m)', 'Picomat + Acrylic', '360cm x 60cm x 235cm', 36500000, 32900000, 3),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'PICOMAT-L420-GREIGE', 'Xám ấm Greige (4.2m)', 'Picomat + Acrylic', '420cm x 60cm x 235cm', 42500000, 38500000, 2)
) AS v(product_slug, sku, color_name, material_name, dimensions, price, discount_price, stock_quantity)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (SELECT 1 FROM product_variants pv WHERE pv.sku = v.sku);

-- ============================================================================
-- PHẦN 4: OPTION CẤU HÌNH & GIÁ TRỊ OPTION CHO SẢN PHẨM MỚI
-- ============================================================================

INSERT INTO product_options (product_id, option_type, name, description, display_order, is_active)
SELECT p.id, v.option_type, v.name, v.description, v.display_order, TRUE
FROM (VALUES
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'COLOR', 'Màu vỏ bọc', 'Áo bọc KIVIK tháo giặt được', 0),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'SIZE', 'Cấu hình chỗ ngồi', 'Băng 3 chỗ hoặc kèm góc chữ L', 1),
  ('sofa-giuong-goc-da-nang-ikea-friheten', 'COLOR', 'Màu chất liệu', 'Vải Skiftebo hoặc da Bomstad', 0),
  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'SIZE', 'Kích thước kéo dài', 'Phiên bản 4-6 chỗ hoặc 6-8 chỗ', 0),
  ('giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 'SIZE', 'Kích thước nệm', '160x200cm hoặc 180x200cm', 0),
  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'COLOR', 'Màu sắc & Phụ kiện', 'Bản tiêu chuẩn hoặc có kê chân', 0),
  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'SIZE', 'Kích cỡ ghế (A/B/C)', 'Chọn theo chiều cao & cân nặng', 0),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'SIZE', 'Kích thước mặt bàn', '140x70cm hoặc 160x80cm', 0),
  ('ghe-thu-gian-uon-go-bach-duong-ikea-poang', 'MATERIAL', 'Chất liệu đệm', 'Vải Knisa hoặc Da bò thật', 0),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'COLOR', 'Màu cánh Acrylic', 'Bảng màu An Cường không đường line', 0)
) AS v(product_slug, option_type, name, description, display_order)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (
  SELECT 1 FROM product_options po
  WHERE po.product_id = p.id AND po.option_type = v.option_type AND po.name = v.name
);

INSERT INTO product_option_values (option_id, name, swatch_hex, image_url, price_delta, display_order, is_active)
SELECT po.id, v.name, v.swatch_hex, p.thumbnail, v.price_delta, v.display_order, TRUE
FROM (VALUES
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Màu vỏ bọc', 'Xám Anthracite', '#3E4246', 0, 0),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Màu vỏ bọc', 'Be Tresund', '#DCD3C5', 0, 1),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Cấu hình chỗ ngồi', 'Băng 3 chỗ (228cm)', NULL, 0, 0),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Cấu hình chỗ ngồi', 'Góc 4 chỗ có Chaise (280cm)', NULL, 6000000, 1),

  ('sofa-giuong-goc-da-nang-ikea-friheten', 'Màu chất liệu', 'Vải Xám đậm Skiftebo', '#4A4E54', 0, 0),
  ('sofa-giuong-goc-da-nang-ikea-friheten', 'Màu chất liệu', 'Da tổng hợp Đen Bomstad', '#1C1C1E', 1600000, 1),

  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'Kích thước kéo dài', '120-180cm (4-6 người)', NULL, -1600000, 0),
  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'Kích thước kéo dài', '180-240cm (6-8 người)', NULL, 0, 1),

  ('giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 'Kích thước nệm', '160 x 200 cm (Queen)', NULL, 0, 0),
  ('giuong-ngu-toi-gian-co-hoc-keo-ikea-malm', 'Kích thước nệm', '180 x 200 cm (King)', NULL, 900000, 1),

  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'Màu sắc & Phụ kiện', 'Đen Tiêu chuẩn', '#1F2022', 0, 0),
  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'Màu sắc & Phụ kiện', 'Xám Bạc (Kèm kê chân)', '#8E9299', 500000, 1),

  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'Kích cỡ ghế (A/B/C)', 'Size B (Phổ thông 1m60-1m85)', '#383A3E', 0, 0),
  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'Kích cỡ ghế (A/B/C)', 'Size C (Dáng lớn > 1m80)', '#C8C9CB', 2600000, 1),

  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'Kích thước mặt bàn', '140 x 70 cm', NULL, -800000, 0),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'Kích thước mặt bàn', '160 x 80 cm', NULL, 0, 1),

  ('ghe-thu-gian-uon-go-bach-duong-ikea-poang', 'Chất liệu đệm', 'Vải Cotton Be Knisa', '#DFD8CC', 0, 0),
  ('ghe-thu-gian-uon-go-bach-duong-ikea-poang', 'Chất liệu đệm', 'Da bò thật Đen Glose', '#1A1A1A', 1710000, 1),

  ('he-tu-bep-chu-l-picomat-acrylic-360', 'Màu cánh Acrylic', 'Trắng bóng gương', '#F6F6F4', 0, 0),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'Màu cánh Acrylic', 'Xám ấm Greige', '#A8A29E', 1200000, 1)
) AS v(product_slug, option_name, name, swatch_hex, price_delta, display_order)
JOIN products p ON p.slug = v.product_slug
JOIN product_options po ON po.product_id = p.id AND po.name = v.option_name
WHERE NOT EXISTS (
  SELECT 1 FROM product_option_values pov WHERE pov.option_id = po.id AND pov.name = v.name
);

-- ============================================================================
-- PHẦN 5: THÔNG SỐ KỸ THUẬT CHO SẢN PHẨM MỚI
-- ============================================================================

INSERT INTO product_specifications (product_id, spec_key, spec_value, spec_group, display_order)
SELECT p.id, v.spec_key, v.spec_value, v.spec_group, v.display_order
FROM (VALUES
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Cấu trúc đệm', 'Mút lạnh HR + Lò xo túi + Memory Foam', 'Vật liệu', 0),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Áo bọc', '100% Polyester tháo rời giặt máy', 'Tính năng', 1),
  ('sofa-bang-3-cho-ikea-kivik-dem-lo-xo', 'Bảo hành', '10 năm khung & lò xo', 'Bảo hành', 2),

  ('sofa-giuong-goc-da-nang-ikea-friheten', 'Kích thước giường mở', '140cm x 204cm', 'Thông số', 0),
  ('sofa-giuong-goc-da-nang-ikea-friheten', 'Khoang chứa đồ', 'Tích hợp hộc ẩn dưới ghế đôn', 'Tính năng', 1),
  ('sofa-giuong-goc-da-nang-ikea-friheten', 'Góc lắp đặt', 'Đảo chiều trái/phải linh hoạt', 'Cấu trúc', 2),

  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'Cơ chế mở rộng', '1 lá mở rộng giấu dưới gầm bàn', 'Tính năng', 0),
  ('ban-an-keo-dai-go-soi-ikea-ekedalen', 'Sức chứa', '6 đến 8 người ngồi thoải mái', 'Thông số', 1),

  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'Chất liệu lưới', 'Dragon Mesh đàn hồi cao thoáng khí', 'Vật liệu', 0),
  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'Kê tay & Tựa đầu', 'Kê tay 3D PU mềm, tựa đầu 2D', 'Tính năng', 1),
  ('ghe-cong-thai-hoc-sihoo-m57-full-luoi', 'Tải trọng', 'Tối đa 150kg (Piston Class 3)', 'Thông số', 2),

  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'Công nghệ lưới', 'Pellicle 8Z 8 vùng căng độc quyền', 'Vật liệu', 0),
  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'Hỗ trợ cột sống', 'PostureFit SL điều chỉnh xương cùng', 'Tính năng', 1),
  ('ghe-cong-thai-hoc-herman-miller-aeron-size-b', 'Bảo hành', '12 năm chính hãng toàn cầu', 'Bảo hành', 2),

  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'Dải độ cao', '58cm - 123cm (3 đốt chân)', 'Thông số', 0),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'Tải trọng tĩnh', '160kg (355 lbs), độ ồn < 50dB', 'Thông số', 1),
  ('ban-nang-ha-dien-tu-flexispot-e7-dual-motor', 'Tiện ích', '4 vị trí nhớ, khóa trẻ em, chống va chạm', 'Tính năng', 2),

  ('bep-tu-3-vung-nau-bosch-pid675dc1e-series-8', 'Xuất xứ', 'Tây Ban Nha (Bosch Series 8)', 'Thông số', 0),
  ('bep-tu-3-vung-nau-bosch-pid675dc1e-series-8', 'Mặt kính', 'Schott Ceran Đức bo viền kim loại', 'Vật liệu', 1),
  ('bep-tu-3-vung-nau-bosch-pid675dc1e-series-8', 'Kích thước khoét đá', '560 x 490-500 mm, Tổng công suất 7400W', 'Thông số', 2),

  ('he-tu-bep-chu-l-picomat-acrylic-360', 'Thùng tủ dưới', 'Nhựa PVC đặc Picomat chống nước 100%', 'Vật liệu', 0),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'Mặt đá', 'Đá thạch anh nhân tạo Vicostone 20mm', 'Vật liệu', 1),
  ('he-tu-bep-chu-l-picomat-acrylic-360', 'Phụ kiện', 'Ray âm & bản lề giảm chấn Blum Áo', 'Cấu trúc', 2)
) AS v(product_slug, spec_key, spec_value, spec_group, display_order)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (
  SELECT 1 FROM product_specifications ps
  WHERE ps.product_id = p.id AND ps.spec_key = v.spec_key AND ps.spec_value = v.spec_value
);

-- ============================================================================
-- PHẦN 4: ĐỒNG BỘ ẢNH SẢN PHẨM ĐÃ XÁC THỰC (TRÁNH ẢNH LỖI / SAI CHỦ ĐỀ)
-- ============================================================================
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80,https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80' WHERE slug = 'sofa-goc-chu-l-da-bo-y-florence';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&q=80' WHERE slug = 'sofa-bang-vai-ni-bac-au-oslo';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-4.jpeg', images = 'https://www.course-api.com/images/store/product-4.jpeg' WHERE slug = 'ghe-thu-gian-armchair-barcelona';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80' WHERE slug = 'bo-ban-an-go-oc-cho-kem-6-ghe-royal';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800,https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ban-tra-doi-mat-da-ceramic-venus';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80' WHERE slug = 'giuong-ngu-boc-nem-ni-luxury-grand';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-19.jpeg', images = 'https://www.course-api.com/images/store/product-19.jpeg' WHERE slug = 'giuong-ngu-go-soi-tatami-nhat-ban';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/8135001/pexels-photo-8135001.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'tu-quan-ao-canh-kinh-cuong-luc-lumina';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ke-sach-trang-tri-khung-thep-loft';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ban-lam-viec-nang-ha-dien-tu-smartdesk-pro';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-cong-thai-hoc-luoi-ergonomic-master';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/1714433/pexels-photo-1714433.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/1714433/pexels-photo-1714433.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ke-tivi-go-oc-cho-sony';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=800&q=80' WHERE slug = 'tham-sofa-scandinavian-nordic';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80' WHERE slug = 'den-cay-dung-arco-lamp';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80,https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ghe-an-go-soi-boc-da-nem-nordic';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ghe-bar-cao-tru-go-dem-da-xoay-luxbar';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ghe-thu-gian-doc-sach-boc-da-linh-chieu';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80' WHERE slug = 'den-chum-pha-crystal-8-canh-luxxe';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80' WHERE slug = 'den-ngu-dat-ban-kim-loai-vang-mo-aurum';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80' WHERE slug = 'guong-trang-tri-khung-tron-vang-dong-boho';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80' WHERE slug = 'bo-ban-ghe-san-vuon-go-teak-terrace';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-du-dia-luoi-tre-nhan-de-thep';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'giuong-tre-em-go-thong-son-trang-nem-an-toan';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ban-hoc-tre-em-dieu-chinh-chieu-cao-be-yeu';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80' WHERE slug = 'tu-bep-chong-am-loi-xanh-kitchen-pro';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'bo-bep-thong-gio-hut-mui-am-tu-induction';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80' WHERE slug = 'sofa-goc-day-nhung-ni-capybara-sofacloud';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/6758245/pexels-photo-6758245.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/6758245/pexels-photo-6758245.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'sofa-bang-2-cho-vai-linen-han-quoc';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/19991831/pexels-photo-19991831.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ban-tra-tron-mat-da-cam-thach-aurora';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ban-an-go-soi-trang-bon-chan-farmhouse';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80' WHERE slug = 'giuong-ngu-boc-da-nappa-nem-milan';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'giuong-ngu-go-oc-cho-boc-vai-ni-artisan';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1593069431672-f903a33c286f?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1593069431672-f903a33c286f?auto=format&fit=crop&w=800&q=80' WHERE slug = 'tu-quan-ao-go-oc-cho-co-dien-sherwood';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1543248939-4296e1fea89b?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ke-sach-go-soi-kim-loai-den-library-mix';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-lam-viec-nang-lung-cong-thai-hoc-ergoplus';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ban-lam-viec-go-soi-hop-keo-compact-pro';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1550254478-ead40cc54513?auto=format&fit=crop&w=800&q=80,https://www.course-api.com/images/store/product-17.jpeg' WHERE slug = 'sofa-bang-3-cho-ikea-kivik-dem-lo-xo';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-2.jpeg', images = 'https://www.course-api.com/images/store/product-2.jpeg,https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=800&q=80' WHERE slug = 'sofa-giuong-goc-da-nang-ikea-friheten';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-5.jpeg', images = 'https://www.course-api.com/images/store/product-5.jpeg,https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ban-an-keo-dai-go-soi-ikea-ekedalen';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-3.jpeg', images = 'https://www.course-api.com/images/store/product-3.jpeg' WHERE slug = 'ban-an-go-keo-nguyen-khoi-ikea-skogsta';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ban-an-go-soi-my-ikea-morbylanga-220';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/7607460/pexels-photo-7607460.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ban-tra-tron-minimalist-nordic-round';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/7587809/pexels-photo-7587809.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'giuong-ngu-toi-gian-co-hoc-keo-ikea-malm';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80' WHERE slug = 'giuong-ngu-tan-co-dien-annibale-colombo';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-19.jpeg', images = 'https://www.course-api.com/images/store/product-19.jpeg' WHERE slug = 'giuong-ngu-go-thong-bac-au-ikea-hemnes';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/6580401/pexels-photo-6580401.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/6580401/pexels-photo-6580401.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'tu-dau-giuong-go-anh-dao-african-cherry';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/19878531/pexels-photo-19878531.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/19878531/pexels-photo-19878531.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'he-tu-quan-ao-module-canh-lua-ikea-pax';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-13.jpeg', images = 'https://www.course-api.com/images/store/product-13.jpeg' WHERE slug = 'ke-sach-5-tang-kinh-dien-ikea-billy';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-7.jpeg', images = 'https://www.course-api.com/images/store/product-7.jpeg' WHERE slug = 'ke-vuong-da-nang-4x2-o-ikea-kallax';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/5483245/pexels-photo-5483245.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-cong-thai-hoc-sihoo-m57-full-luoi';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/9300770/pexels-photo-9300770.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-cong-thai-hoc-herman-miller-aeron-size-b';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-20.jpeg', images = 'https://www.course-api.com/images/store/product-20.jpeg' WHERE slug = 'ban-nang-ha-dien-tu-flexispot-e7-dual-motor';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-21.jpeg', images = 'https://www.course-api.com/images/store/product-21.jpeg' WHERE slug = 'ban-lam-viec-ikea-bekant-kem-hoc-tu-alex';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/32562036/pexels-photo-32562036/free-photo-of-minimalist-white-chair-against-neutral-backdrop.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-an-boc-ni-chan-thep-jysk-jonstrup';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1551298370-9d3d53740c72?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ghe-bar-quay-bep-jysk-jonstrup-high-stool';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-14.jpeg', images = 'https://www.course-api.com/images/store/product-14.jpeg' WHERE slug = 'ghe-thu-gian-uon-go-bach-duong-ikea-poang';
UPDATE products SET thumbnail = 'https://www.course-api.com/images/store/product-16.jpeg', images = 'https://www.course-api.com/images/store/product-16.jpeg' WHERE slug = 'ghe-banh-boc-da-lon-suede-lounge-chair';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1530603907829-659ab5ec057b?auto=format&fit=crop&w=800&q=80' WHERE slug = 'den-tha-tran-chup-go-bac-au-pendant-lamp';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1534105615256-13940a56ff44?auto=format&fit=crop&w=800&q=80' WHERE slug = 'den-ban-kien-truc-su-kim-loai-architect-lamp';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1593085260707-5377ba37f868?auto=format&fit=crop&w=800&q=80' WHERE slug = 'ke-treo-tuong-hinh-hoc-minimalist-wall-shelf';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1578500351865-d6c3706f46bc?auto=format&fit=crop&w=800&q=80' WHERE slug = 'bo-chau-cay-monstera-binh-gom-hanano';
UPDATE products SET thumbnail = 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', images = 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80' WHERE slug = 'bo-ban-ghe-ban-cong-gap-gon-ikea-tarno';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-banh-san-vuon-go-keo-ikea-applaro';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/12715508/pexels-photo-12715508.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'bo-ban-an-san-vuon-go-keo-ikea-nammaro';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/29052539/pexels-photo-29052539.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ghe-xich-du-to-chim-dan-may-nhua-swing';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/5137981/pexels-photo-5137981.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'giuong-tre-em-thong-minh-ikea-slakt';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/4221413/pexels-photo-4221413.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/4221413/pexels-photo-4221413.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'giuong-tre-em-keo-dai-ikea-busunge';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/3875085/pexels-photo-3875085.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/3875085/pexels-photo-3875085.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'cui-giuong-em-be-go-soi-ikea-sundvik';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/17495866/pexels-photo-17495866/free-photo-of-orange-kids-bedroom.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'ke-luu-tru-do-choi-tre-em-ikea-trofast';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/7166645/pexels-photo-7166645.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'bep-tu-3-vung-nau-bosch-pid675dc1e-series-8';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/8146322/pexels-photo-8146322.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/8146322/pexels-photo-8146322.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'may-hut-mui-kinh-nghieng-hafele-90cm';
UPDATE products SET thumbnail = 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800', images = 'https://images.pexels.com/photos/4030055/pexels-photo-4030055.jpeg?auto=compress&cs=tinysrgb&w=800' WHERE slug = 'he-tu-bep-chu-l-picomat-acrylic-360';
UPDATE product_variants pv SET image_url = p.thumbnail FROM products p WHERE pv.product_id = p.id;
UPDATE product_option_values pov SET image_url = p.thumbnail FROM product_options po JOIN products p ON po.product_id = p.id WHERE pov.option_id = po.id;

COMMIT;
