-- ============================================================================
--  PHÚ QUÝ - BỘ DỮ LIỆU SẢN PHẨM ĐA DẠNG HÓA (PostgreSQL)
--  Tạo thêm danh mục, sản phẩm, biến thể SKU, option cấu hình và thông số kỹ thuật
--
--  CÁCH CHẠY:
--    psql -U postgres -d phuquy_db -f backend/src/main/resources/seed/seed_products_diverse.sql
--
--  Script idempotent: chạy lại nhiều lần không tạo trùng dữ liệu.
-- ============================================================================

BEGIN;

-- ============================================================================
-- PHẦN 1: DANH MỤC MỚI (đa dạng hoá danh mục hiện có)
-- ============================================================================

INSERT INTO categories (name, slug, description, image_url, display_order) VALUES
('Ghế Ăn & Ghế Bar', 'ghe-an-ghe-bar',
 'Ghế ăn gỗ tự nhiên bọc da nệm, ghế bar cao cho quầy bếp và ghế thư giãn đọc sách chuyên dụng',
 'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80', 6),

('Nội Thất Trang Trí', 'noi-that-trang-tri',
 'Đèn ngủ, đèn chùm, gương trang trí, tranh và đồ trang trí tạo điểm nhấn cho không gian sống',
 'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?auto=format&fit=crop&w=800&q=80', 7),

('Nội Thất Ngoài Trời', 'noi-that-ngoai-troi',
 'Bộ bàn ghế sân vườn chịu thời tiết, ghế đu đỉa và đồ trang trí ngoại thất cho sân thượng, vườn nhà',
 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80', 8),

('Phòng Ngủ Trẻ Em', 'phong-ngu-tre-em',
 'Giường, bàn học, tủ đồ chơi và bộ sưu tập nội thất phòng ngủ cho bé an toàn, thân thiện',
 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80', 9),

('Tủ Bếp & Thiết Bị Bếp', 'tu-bep-thiet-bi-bep',
 'Tủ bếp chống ẩm, bếp thông gió, máy rửa bát âm tủ và bộ thiết bị bếp âm tủ hiện đại',
 'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80', 10)
ON CONFLICT (slug) DO NOTHING;

-- ============================================================================
-- PHẦN 2: SẢN PHẨM MỚI (đa dạng hoá danh mục, giá, chất liệu, phong cách)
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
  -- ============ GHẾ ĂN & GHẾ BAR ============
  ('ghe-an-ghe-bar',
   'Ghế Ăn Gỗ Sồi Tự Nhiên Bọc Da Nệm Đệm Nordic Chair',
   'ghe-an-go-soi-boc-da-nem-nordic',
   'Ghế ăn gỗ sồi trắng tự nhiên với khung gia công CNC thay thế thông thường. Đệm ngồi bọc da Nappa dày 6cm có độ đàn hồi cao, giữ dáng ngồi lâu dài mà không xẹp lún. Chân ghế được gia cường bằng nối thang ngang giúp chịu tải tối đa 120kg, phù hợp cho bàn ăn 6-8 người.',
   3200000, 2750000, 45, 'Gỗ sồi trắng tự nhiên, da Nappa Ý, đệm mút D35',
   '46cm x 52cm x 82cm', 'Nâu tự nhiên + Đen', 7.5,
   'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1592078615290-033ee584e267?auto=format&fit=crop&w=800&q=80,https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=800&q=80',
   TRUE, 46.0, 52.0, 82.0, 'DINING_TABLE', '/models/chair.glb'),

  ('ghe-an-ghe-bar',
   'Ghế Bar Cao Trụ Gỗ + Đệm Da Xoay 360 Độ Luxbar',
   'ghe-bar-cao-tru-go-dem-da-xoay-luxbar',
   'Ghế bar cao 76cm với chân xoay 360 độ bằng cơ chế biến xoong khí tiêu chuẩn Nhật, vận hành êm ru. Đệm da PU tháo gỡ dễ vệ sinh, tay ghế ôm lưng ôm tròn. Phù hợp quầy bar tại gia đình, quán cà phê và bếp mở.',
   4900000, 4250000, 30, 'Chân thép sơn đen tĩnh điện, trụ gỗ sồi, đệm da PU mềm',
   '42cm x 42cm x 105cm', 'Đen + Gỗ tự nhiên', 9.0,
   'https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1532372320572-cda25653a694?auto=format&fit=crop&w=800&q=80',
   FALSE, 42.0, 42.0, 105.0, 'DINING_TABLE', '/models/chair.glb'),

  ('ghe-an-ghe-bar',
   'Ghế Thư Giãn Đọc Sách Bọc Da Và Linh Chiêu Nordic Lounge',
   'ghe-thu-gian-doc-sach-boc-da-linh-chieu',
   'Ghế đọc sách thiết kế lưng cao ôm lưng, kết hợp khung gỗ sồi chịu lực và đệm da bọc nhung mềm. Kê ghế đặt góc phòng đọc sách, đi kèm chân gỗ thon gọn tạo cảm giác thanh thoát. Chịu tải tối đa 100kg.',
   6800000, 5900000, 18, 'Khung gỗ sồi, đệm da microfiber bọc nhung Hàn Quốc',
   '68cm x 75cm x 105cm', 'Xám tro', 14.0,
   'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=800&q=80',
   TRUE, 68.0, 75.0, 105.0, 'SOFA', '/models/chair.glb'),

  -- ============ NỘI THẤT TRANG TRÍ ============
  ('noi-that-trang-tri',
   'Đèn Chùm Pha Crystal Hiện Đại 8 Cánh Luxxe',
   'den-chum-pha-crystal-8-canh-luxxe',
   'Đèn chùm pha crystal 8 cánh với 4000 bóng LED tiết kiệm điện, ánh sáng vàng ấm 3000K tạo không gian lung linh. Đế thép sơn tĩnh điện chống rỉ, dây điện có thể điều chỉnh độ dài từ 30cm đến 150cm. Lắp đặt âm trần hoặc treo trần đều phù hợp.',
   5800000, 4950000, 22, 'Pha crystal, thép sơn tĩnh điện, LED 3000K',
   'Đường kính 60cm x Cao 30cm', 'Vàng champagne', 4.5,
   'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1524484485831-a92ffc0de03f?auto=format&fit=crop&w=800&q=80',
   TRUE, 60.0, 60.0, 30.0, 'FLOOR_LAMP', '/models/lamp.glb'),

  ('noi-that-trang-tri',
   'Đèn Ngủ Đặt Bàn Kim Loại Vàng Mờ Sọc Trang Trí Aurum',
   'den-ngu-dat-ban-kim-loai-vang-mo-aurum',
   'Đèn ngủ đặt bàn dáng bình trụ thấp, thân kim loại sơn vàng mờ chống xước, chụp nhựa mờ ánh sáng dịu nhẹ không chói mắt. Công tắc cảm ứng 3 mức độ sáng thông minh, sạc USB tích hợp ở đế.',
   1450000, 1250000, 60, 'Kim loại sơn vàng mờ, nhựa PMMA, đèn LED 2700K',
   'Đường kính 18cm x Cao 32cm', 'Vàng mờ', 1.8,
   'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80',
   FALSE, 18.0, 18.0, 32.0, 'FLOOR_LAMP', '/models/lamp.glb'),

  ('noi-that-trang-tri',
   'Gương Trang Trí Khung Tròn Vàng Đồng Boho Decor 80cm',
   'guong-trang-tri-khung-tron-vang-dong-boho',
   'Gương tròn khung đồng đúc thủ công hoạ tiết lá cây, mặt gương phủ lớp chống xước phản xạ cao cấp. Treo tường phòng khách, phòng ngủ hoặc dùng đặt bàn trang điểm. Chất liệu đồng thật sẽ tạo lớp patina tự nhiên theo thời gian.',
   2350000, 1950000, 26, 'Đồng thật đúc thủ công, kính gương cường lực trong',
   'Đường kính 80cm x Dày 3cm', 'Vàng đồng cổ', 6.2,
   'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=800&q=80',
   FALSE, 80.0, 3.0, 80.0, NULL, NULL),

  -- ============ NỘI THẤT NGOÀI TRỜI ============
  ('noi-that-ngoai-troi',
   'Bộ Bàn Ghế Sân Vườn Gỗ Teak Chịu Thời Tiết 6 Chỗ Terrace',
   'bo-ban-ghe-san-vuon-go-teak-terrace',
   'Bộ bàn ăn ngoài trời 6 chỗ dùng gỗ teak tự nhiên chịu thời tiết tốt nhất thế giới. Bề mặt gỗ được xử lý dầu teak chống nứt và chống mốc, chịu mưa nắng mà không mất màu. Đệm ngồi dày 8cm bọc vải outdoors chống nước, giúp thoải mái khi tiếp khách ngoài vườn.',
   28900000, 25900000, 6, 'Gỗ teak tự nhiên nhập khẩu, đệm vải outdoor chống UV và nước',
   'Bàn: 180cm x 90cm x 75cm; Ghế: 55cm x 55cm x 82cm', 'Nâu teak tự nhiên', 120.0,
   'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=800&q=80',
   TRUE, 180.0, 90.0, 75.0, 'DINING_TABLE', '/models/table.glb'),

  ('noi-that-ngoai-troi',
   'Ghế Đu Đỉa Lưới Tre Nhẫn Kèm Đế thép Bắc Đầu Trang Trí',
   'ghe-du-dia-luoi-tre-nhan-de-thep',
   'Ghế đu đỉa lưới tay dệt kết hợp khung thép sơn tĩnh điện chống rỉ, đế đá granit tự nhiên nặng chống lật. Màu be tự nhiên phù hợp phong cách Địa Trung Hải, tạo cảm giác thư giãn cho góc đọc sách ngoài vườn hoặc sân thượng.',
   8600000, 7900000, 14, 'Khung thép sơn tĩnh điện, lưới tay dệt PE, đế đá granit',
   '78cm x 80cm x 160cm', 'Be + Đá xám', 32.0,
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   TRUE, 78.0, 80.0, 160.0, 'FLOOR_LAMP', '/models/chair.glb'),

  -- ============ PHÒNG NGỦ TRẺ EM ============
  ('phong-ngu-tre-em',
   'Giường Trẻ Em Gỗ Thông Sơn Trắng Kèm Bộ Đệm Cảm Giác An Toàn',
   'giuong-tre-em-go-thong-son-trang-nem-an-toan',
   'Giường ngủ cho bé từ 3-10 tuổi làm từ gỗ thông tự nhiên sơn 2 lớp không chứa chất độc, bo tròn cạnh an toàn. Đệm mút 8cm đạt chuẩn an toàn trẻ em với lớp vải cotton thoáng khí, kèm chăn mỏng theo mùa.',
   5900000, 4950000, 20, 'Gỗ thông tự nhiên sơn không chứa chất độc, mút D35, vải cotton',
   '90cm x 190cm (lọt đệm)', 'Trắng kem', 32.0,
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   TRUE, 90.0, 190.0, 85.0, 'BED', '/models/bed.glb'),

  ('phong-ngu-tre-em',
   'Bàn Học Trẻ Em Điều Chỉnh Chiều Cao Gỗ Thông Bé Yêu',
   'ban-hoc-tre-em-dieu-chinh-chieu-cao-be-yeu',
   'Bàn học cho bé điều chỉnh chiều cao 5 mức từ 52cm đến 72cm, giúp trẻ luôn ngồi đúng tư thế theo lứa tuổi. Mặt bàn bo tròn an toàn, ngăn kéo chứa đồ dùng học tập. Chân bàn chắc chắn không xê dịch khi trẻ vẽ hay học.',
   4200000, 3590000, 28, 'Gỗ thông sơn thân thiện, bản lề Blum chịu lực',
   '100cm x 55cm x Cao 52-72cm', 'Vàng pastel + Trắng', 18.0,
   'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=800&q=80',
   FALSE, 100.0, 55.0, 72.0, 'DESK', '/models/desk.glb'),

  -- ============ TỦ BẾP & THIẾT BỊ BẾP ============
  ('tu-bep-thiet-bi-bep',
   'Tủ Bếp Chống Ẩm MDF Lõi Xanh An Cường Kitchen Pro 2.4m',
   'tu-bep-chong-am-loi-xanh-kitchen-pro',
   'Tủ bếp dưới 2.4m dùng MDF lõi xanh chống ẩm của An Cường, bề mặt Melamine chống xước dễ vệ sinh. Ngăn kéo hít giảm chấn Hafele êm ái, chân bếp inox 304 chịu lực và tháo lắp dễ dàng. Bề mặt chịu nhiệt và chống ẩm phù hợp khu vực bếp nước.',
   13500000, 11900000, 10, 'MDF lõi xanh chống ẩm An Cường, Melamine, bản lề Blum, chân inox 304',
   '240cm x 60cm x 90cm (kèm mặt bếp)', 'Trắng ngà', 85.0,
   'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1556912172-45b7abe8b7e1?auto=format&fit=crop&w=800&q=80',
   TRUE, 240.0, 60.0, 90.0, NULL, NULL),

  ('tu-bep-thiet-bi-bep',
   'Bộ Bếp Thông Gió Hút Mùi 3 Mặt Bếp Âm Tủ Induction',
   'bo-bep-thong-gio-hut-mui-am-tu-induction',
   'Bộ bếp âm tủ 3 vùng nấu với bếp từ induction tiết kiệm 30% điện năng, mặt kính Vitroceramic chịu nhiệt và dễ lau chùi. Máy hút mùi công suất 1500m3/h kèm độ lọc than hoạt tính khử mùi hiệu quả. Bộ bếp âm tủ giúp tối ưu mặt bếp và tăng diện tích bàn chuẩn bị.',
   24900000, 21500000, 6, 'Kính Vitroceramic, thép không gỉ, động cơ hút mùi êm',
   'Bếp: 80cm x 52cm; Hút mùi: 90cm x 50cm', 'Đen mờ', 32.0,
   'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=800&q=80',
   TRUE, 90.0, 52.0, 90.0, NULL, NULL),

  -- ============ BỔ SUNG CHO DANH MỤC CŨ (đa dạng hoá sản phẩm hiện có) ============
  ('sofa-ghe-thu-gian',
   'Sofa Góc L Dây Nhung Nỉ Capybara SofaCloud',
   'sofa-goc-day-nhung-ni-capybara-sofacloud',
   'Sofa góc dây với vải nhung Capybara mềm mại đặc trưng, tạo cảm giác êm ái như thuộc da. Đệm 25cm gồm lớp lông vũ kết hợp foam cao su non, lưng ôm vai chắc chắn. Chân gỗ sồi tiện thon cho phòng khách 20-25m2.',
   18900000, 16900000, 10, 'Vải nhung Capybara, khung gỗ tần bì, lông vũ + mút cao su non',
   '260cm x 165cm x 78cm', 'Nâu caramel', 72.0,
   'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1550226891-ef816aed4a98?auto=format&fit=crop&w=800&q=80',
   TRUE, 260.0, 165.0, 78.0, 'SOFA', '/models/sofa.glb'),

  ('sofa-ghe-thu-gian',
   'Sofa Băng 2 Chỗ Vải Linen Dệt Nắng Hàn Quốc Minh Long',
   'sofa-bang-2-cho-vai-linen-han-quoc',
   'Sofa băng 2 chỗ vải linen dệt thoi thấm hút tốt, thoáng mát vào mùa hè và giữ ấm vừa phải vào mùa đông. Khung gỗ tự nhiên đã qua xử lý chống mối, đệm cao cấp 22cm. Phù hợp phòng khách vừa hoặc làm sofa phòng đọc sách.',
   8900000, 7800000, 18, 'Vải linen Hàn Quốc, khung gỗ tự nhiên, đệm foam 22cm',
   '170cm x 85cm x 78cm', 'Xám tro + Be', 42.0,
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   FALSE, 170.0, 85.0, 78.0, 'SOFA', '/models/sofa.glb'),

  ('ban-an-ban-tra',
   'Bàn Trà Tròn Mặt Đá Cẩm Thạch Nhân Tạo Aurora 80cm',
   'ban-tra-tron-mat-da-cam-thach-aurora',
   'Bàn trà tròn mặt đá cẩm thạch nhân tạo vân marble tự nhiên, chân thép sơn đen mờ. Đường kính 80cm vừa phòng khách vừa phòng ngủ. Mặt đá chống xước chống ố, dễ lau chùi, chịu nhiệt đặt nóng trực tiếp.',
   4400000, 3850000, 28, 'Mặt đá cẩm thạch nhân tạo 12mm, chân thép sơn tĩnh điện',
   'Đường kính 80cm x Cao 42cm', 'Trắng vân marble', 26.0,
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=800&q=80',
   FALSE, 80.0, 80.0, 42.0, 'COFFEE_TABLE', '/models/coffee-table.glb'),

  ('ban-an-ban-tra',
   'Bàn Ăn Gỗ Sồi Trắng Bốn Chân Retro 6 Người Farmhouse',
   'ban-an-go-soi-trang-bon-chan-farmhouse',
   'Bàn ăn gỗ sồi trắng 6 người phong cách farmhouse, chân bốn chân bản thứ truyền thống kết hợp mặt bàn dày chắc chắn. Đã qua xử lý chống cong vênh, sơn mở vân gỗ tự nhiên. Phù hợp phòng ăn gia đình và không gian ăn uống kết hợp.',
   16500000, 14900000, 8, 'Gỗ sồi trắng tự nhiên, sơn mở vân gỗ, chân bốn chân',
   '200cm x 95cm x 76cm', 'Nâu sồi tự nhiên', 78.0,
   'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1615066390971-03e4e1c36ddf?auto=format&fit=crop&w=800&q=80',
   TRUE, 200.0, 95.0, 76.0, 'DINING_TABLE', '/models/table.glb'),

  ('giuong-ngu-cao-cap',
   'Giường Ngủ Bọc Da Nappa Nệm Đệm Cao Cấp 180x200 Milan',
   'giuong-ngu-boc-da-nappa-nem-milan',
   'Giường ngủ bọc da Nappa thật với đầu giường đệm nổi 12cm, trụ gỗ thông chịu lực cao. Nệm đệm lót 25cm gồm lớp lông vũ và cao su non, tạo cảm giác êm như nệm khách sạn 5 sao. Giường đi kèm khung giường gỗ tự nhiên chịu tải 500kg.',
   24500000, 21900000, 9, 'Da Nappa bò Ý, khung gỗ thông + thép, nệm lông vũ + cao su non',
   '180cm x 200cm (lọt nệm)', 'Nâu chocolate', 90.0,
   'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=800&q=80',
   TRUE, 180.0, 200.0, 110.0, 'BED', '/models/bed.glb'),

  ('giuong-ngu-cao-cap',
   'Giường Ngủ Gỗ Óc Chó Bọc Vải Nỉ Bo Mềm Artisan',
   'giuong-ngu-go-oc-cho-boc-vai-ni-artisan',
   'Giường ngủ gỗ óc chó bọc vải nỉ bo tròn mềm mại, gỗ óc chó vân tự nhiên sang trọng hiếm gặp. Chân giường gỗ óc chó chạy dọc tạo điểm nhấn thị giác. Đầu giường cao 95cm chống đỡ lưng khi ngồi đọc.',
   19500000, 17500000, 7, 'Gỗ óc chó Walnut, vải nỉ Hàn Quốc, chân gỗ tự nhiên',
   '180cm x 200cm (lọt nệm)', 'Be kem', 68.0,
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=800&q=80',
   FALSE, 180.0, 200.0, 95.0, 'BED', '/models/bed.glb'),

  ('tu-quan-ao-ke-sach',
   'Tủ Quần Áo Gỗ Óc Chó Cổ Điển 4 Cánh Sherwood',
   'tu-quan-ao-go-oc-cho-co-dien-sherwood',
   'Tủ quần áo gỗ óc chó 4 cánh thiết kế cổ điển với hoa văn đục nổi thủ công, khung cửa kính cường lực phản quang. Bên trong 8 khoang treo, 4 ngăn kéo có thanh treo thanh nhôm. Tủ cao 2.3m, rộng 2.2m cho phòng master rộng rãi.',
   32000000, 29500000, 5, 'Gỗ óc chó nguyên khối, kính cường lực, phụ kiện Blum',
   '220cm x 60cm x 230cm', 'Nâu óc chó', 165.0,
   'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=800&q=80',
   TRUE, 220.0, 60.0, 230.0, 'WARDROBE', '/models/wardrobe.glb'),

  ('tu-quan-ao-ke-sach',
   'Kệ Sách Gỗ Sồi Kết Hợp Kim Loại Đen 5 Tầng Library Mix',
   'ke-sach-go-soi-kim-loai-den-library-mix',
   'Kệ sách 5 tầng kết hợp gỗ sồi tự nhiên và khung sắt đen sơn tĩnh điện, phong cách công nghiệp hiện đại. Đợt gỗ dày 4cm chịu tải 40kg mỗi tầng, có chống lật phía sau. Kết hợp kho sách và không gian trưng bày đồ trang trí.',
   6500000, 5400000, 16, 'Gỗ sồi tự nhiên, thép sơn tĩnh điện, chống lật',
   '120cm x 38cm x 190cm', 'Gỗ + Đen', 42.0,
   'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80',
   FALSE, 120.0, 38.0, 190.0, 'BOOKSHELF', '/models/shelf.glb'),

  ('ban-ghe-lam-viec',
   'Ghế Làm Việc Ghế Nâng Lưng Công Thái Học Lưới ErgoPlus Pro',
   'ghe-lam-viec-nang-lung-cong-thai-hoc-ergoplus',
   'Ghế công thái học với cơ chế nâng lưng độc lập điều chỉnh độ cong 4 mức, hỗ trợ cột sống thật sự. Lưới Elastomer Hàn Quốc đàn hồi tốt, gối tựa đầu 2D tác dụng giảm áp lực cổ. Chân nhôm đúc nguyên khối chịu tải 150kg, piston Class 4 bảo hành 10 năm.',
   8900000, 7600000, 20, 'Lưới Elastomer, chân nhôm đúc nguyên khối, piston Class 4 BIFMA',
   '68cm x 68cm x 120-135cm', 'Đen than', 23.0,
   'https://images.unsplash.com/photo-1589384267710-7a25a5895780?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1589384267710-7a25a5895780?auto=format&fit=crop&w=800&q=80',
   TRUE, 68.0, 68.0, 135.0, 'OFFICE_CHAIR', '/models/office-chair.glb'),

  ('ban-ghe-lam-viec',
   'Bàn Làm Việc Gỗ Sồi Hộp Kéo Có Ngăn Kéo Bảo Mật Compact Pro',
   'ban-lam-viec-go-soi-hop-keo-compact-pro',
   'Bàn làm việc gỗ sồi 120cm kết hợp hộp kéo 3 ngăn có khóa bảo mật, phù hợp văn phòng tại nhà. Mặt bàn dày 25mm chịu tải 80kg, chân thép chữ T ổn định. Bề mặt sơn chống xước, dễ lau chùi, giữ màu gỗ tự nhiên lâu dài.',
   7900000, 6900000, 14, 'Mặt gỗ sồi ghép thanh 25mm, khung thép cán nguội, khóa Blum',
   '120cm x 60cm x 75cm', 'Nâu sồi', 38.0,
   'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80',
   'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?auto=format&fit=crop&w=800&q=80',
   FALSE, 120.0, 60.0, 75.0, 'DESK', '/models/desk.glb')
) AS v(cat_slug, name, slug, description, price, discount_price, stock_quantity,
        material, dimensions, color, weight, thumbnail, images, is_featured,
        width_cm, depth_cm, height_cm, room_placement_role, model_3d_url)
JOIN categories c ON c.slug = v.cat_slug
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.slug = v.slug);

-- ============================================================================
-- PHẦN 3: BIẾN THỂ SKU (đa dạng hóa theo màu sắc / chất liệu / kích thước)
-- ============================================================================

INSERT INTO product_variants (product_id, sku, color_name, material_name, dimensions,
                              price, discount_price, stock_quantity, image_url, is_active)
SELECT p.id, v.sku, v.color_name, v.material_name, v.dimensions,
       v.price, v.discount_price, v.stock_quantity, p.thumbnail, TRUE
FROM (VALUES
  -- Sofa góc Florence
  ('sofa-goc-chu-l-da-bo-y-florence', 'FLORENCE-COGNAC', 'Nâu Cognac', 'Da bò Ý Mastrotto', '280cm x 170cm x 85cm', 28500000, 25900000, 6),
  ('sofa-goc-chu-l-da-bo-y-florence', 'FLORENCE-ESPRESSO', 'Nâu Espresso', 'Da bò Ý Mastrotto', '280cm x 170cm x 85cm', 28500000, 25900000, 4),
  ('sofa-goc-chu-l-da-bo-y-florence', 'FLORENCE-CREAM', 'Be Kem', 'Da bò Ý Mastrotto', '280cm x 170cm x 85cm', 29900000, 26900000, 2),
  ('sofa-goc-chu-l-da-bo-y-florence', 'FLORENCE-ONYX', 'Đen Onyx', 'Da bò Ý Mastrotto', '280cm x 170cm x 85cm', 30500000, 27500000, 0),

  -- Sofa băng Oslo
  ('sofa-bang-vai-ni-bac-au-oslo', 'OSLO-LTGREY', 'Xám tro nhạt', 'Vải nỉ nhung Bỉ', '210cm x 85cm x 80cm', 12800000, 11200000, 12),
  ('sofa-bang-vai-ni-bac-au-oslo', 'OSLO-SAND', 'Be cát', 'Vải nỉ nhung Bỉ', '210cm x 85cm x 80cm', 12800000, 11200000, 8),
  ('sofa-bang-vai-ni-bac-au-oslo', 'OSLO-FOREST', 'Xanh rừng', 'Vải nỉ nhung Bỉ', '210cm x 85cm x 80cm', 13500000, 11800000, 0),

  -- Bàn ăn Royal
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'ROYAL-6-NATURAL', 'Nâu tự nhiên', 'Gỗ óc chó Walnut', 'Bàn: 180cm x 90cm x 75cm', 34500000, 31900000, 4),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'ROYAL-6-ESPRESSO', 'Nâu espresso sơn mỏ', 'Gỗ óc chó Walnut', 'Bàn: 180cm x 90cm x 75cm', 35500000, 32900000, 3),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'ROYAL-8-EXTEND', 'Nâu tự nhiên (mở rộng 8 chỗ)', 'Gỗ óc chó Walnut', 'Bàn: 220cm x 90cm x 75cm', 39500000, 36500000, 1),

  -- Giường Grand
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'GRAND-SMOKE', 'Xám khói', 'Vải nỉ Bỉ cao cấp', '180cm x 200cm', 19800000, 17900000, 5),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'GRAND-BEIGE', 'Be kem', 'Vải nỉ Bỉ cao cấp', '180cm x 200cm', 19800000, 17900000, 5),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'GRAND-160', 'Xám khói (kích thước 160cm)', 'Vải nỉ Bỉ cao cấp', '160cm x 200cm', 18500000, 16800000, 0),

  -- Giường Tatami
  ('giuong-ngu-go-soi-tatami-nhat-ban', 'TATAMI-160-OAK', 'Màu gỗ sồi sáng', 'Gỗ sồi trắng tự nhiên', '160cm x 200cm', 14500000, 13200000, 8),
  ('giuong-ngu-go-soi-tatami-nhat-ban', 'TATAMI-180-OAK', 'Màu gỗ sồi sáng', 'Gỗ sồi trắng tự nhiên', '180cm x 200cm', 15800000, 14300000, 6),

  -- Tủ Lumina
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'LUMINA-SMOKE-GLASS', 'Kính trà viền nhôm đen', 'MDF lõi xanh + kính cường lực', '240cm x 60cm x 240cm', 22500000, 20500000, 4),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'LUMINA-MIRROR', 'Kính gương + LED', 'MDF lõi xanh + kính gương', '240cm x 60cm x 240cm', 24500000, 22300000, 3),

  -- SmartDesk Pro
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'SMARTDESK-140-OAK', 'Mặt gỗ vàng nhạt', 'Gỗ sồi ghép thanh 25mm', '140cm x 70cm', 9800000, 8650000, 9),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'SMARTDESK-160-WALNUT', 'Mặt gỗ óc chó', 'Gỗ óc chó ghép thanh 25mm', '160cm x 80cm', 11500000, 10200000, 7),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'SMARTDESK-140-WHITE', 'Mặt trắng', 'MDF sơn chống xước', '140cm x 70cm', 8800000, 7800000, 0),

  -- Ghế công thái học
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'ERGONOMIC-SPACE-GREY', 'Xám Không Gian', 'Lưới Wintex + chân nhôm', '68cm x 68cm x 115-125cm', 6500000, 5500000, 14),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'ERGONOMIC-BLACK', 'Đen than', 'Lưới Wintex + chân nhôm', '68cm x 68cm x 115-125cm', 6500000, 5500000, 8),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'ERGONOMIC-BROWN', 'Nâu chocolate', 'Lưới Wintex + chân nhôm', '68cm x 68cm x 115-125cm', 6800000, 5800000, 0),

  -- Ghế ăn Nordic mới
  ('ghe-an-go-soi-boc-da-nem-nordic', 'NORDIC-CHAIR-NATURAL', 'Nâu tự nhiên', 'Gỗ sồi + da Nappa', '46cm x 52cm x 82cm', 3200000, 2750000, 25),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'NORDIC-CHAIR-BLACK', 'Đen', 'Gỗ sồi + da Nappa', '46cm x 52cm x 82cm', 3200000, 2750000, 12),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'NORDIC-CHAIR-WHITE', 'Trắng', 'Gỗ sồi sơn trắng + da Nappa', '46cm x 52cm x 82cm', 3350000, 2900000, 8),

  -- Bàn trà Aurora
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'AURORA-MARBLE-80', 'Trắng vân marble', 'Đá cẩm thạch + thép', 'Đường kính 80cm', 4400000, 3850000, 16),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'AURORA-BLACK-80', 'Đen vân marble', 'Đá cẩm thạch + thép', 'Đường kính 80cm', 4600000, 4050000, 9),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'AURORA-MARBLE-60', 'Trắng vân marble (nhỏ)', 'Đá cẩm thạch + thép', 'Đường kính 60cm', 3900000, 3400000, 7),

  -- Ghế bar Luxbar
  ('ghe-bar-cao-tru-go-dem-da-xoay-luxbar', 'LUXBAR-NATURAL', 'Gỗ tự nhiên + đen', 'Thép + gỗ sồi + da PU', '42cm x 42cm x 105cm', 4900000, 4250000, 18),
  ('ghe-bar-cao-tru-go-dem-da-xoay-luxbar', 'LUXBAR-WALNUT', 'Gỗ óc chó + đen', 'Thép + gỗ óc chó + da PU', '42cm x 42cm x 105cm', 5600000, 4900000, 6),

  -- Tủ bếp Kitchen Pro
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'KITCHEN-240-OVEN', 'Trắng ngà (có lò nướng)', 'MDF lõi xanh An Cường', '240cm x 60cm x 90cm', 13500000, 11900000, 6),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'KITCHEN-240-STD', 'Trắng ngà (tiêu chuẩn)', 'MDF lõi xanh An Cường', '240cm x 60cm x 90cm', 11900000, 10400000, 4),

  -- Bộ bếp induction
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'INDUCTION-3-BLACK', 'Đen mờ', 'Kính Vitroceramic', 'Bếp 80cm x Hút mùi 90cm', 24900000, 21500000, 3),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'INDUCTION-3-SILVER', 'Bạc mờ', 'Kính Vitroceramic', 'Bếp 80cm x Hút mùi 90cm', 25900000, 22400000, 3)
) AS v(product_slug, sku, color_name, material_name, dimensions, price, discount_price, stock_quantity)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (SELECT 1 FROM product_variants pv WHERE pv.sku = v.sku);

-- ============================================================================
-- PHẦN 4: OPTION CẤU HÌNH (màu sắc / chất liệu / kích thước) - đa dạng hoá UI
-- ============================================================================

INSERT INTO product_options (product_id, option_type, name, description, display_order, is_active)
SELECT p.id, v.option_type, v.name, v.description, v.display_order, TRUE
FROM (VALUES
  ('sofa-goc-chu-l-da-bo-y-florence', 'COLOR', 'Màu sắc', 'Bảng màu da bò Ý tự nhiên', 0),
  ('sofa-goc-chu-l-da-bo-y-florence', 'MATERIAL', 'Chất liệu da', 'Các loại da bò nhập khẩu', 1),
  ('sofa-goc-chu-l-da-bo-y-florence', 'SIZE', 'Kích thước', 'Các size sofa góc', 2),
  ('sofa-bang-vai-ni-bac-au-oslo', 'COLOR', 'Màu sắc', 'Màu vải nỉ Bỉ', 0),
  ('sofa-bang-vai-ni-bac-au-oslo', 'SIZE', 'Kích thước', 'Các size sofa băng', 1),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'COLOR', 'Màu sắc', 'Sắc màu gỗ óc chó', 0),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'SIZE', 'Sức chứa', 'Số chỗ ngồi', 1),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'COLOR', 'Màu sắc', 'Màu vải nỉ phòng ngủ', 0),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'SIZE', 'Kích thước', 'Size giường tiêu chuẩn', 1),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'COLOR', 'Màu sắc', 'Màu kính và viền nhôm', 0),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'COLOR', 'Màu sắc', 'Màu mặt bàn', 0),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'SIZE', 'Kích thước', 'Size mặt bàn', 1),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'COLOR', 'Màu sắc', 'Màu khung và lưới', 0),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'FINISH', 'Phủ bề mặt', 'Loại lưới', 1),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'COLOR', 'Màu sắc', 'Màu khung gỗ và đệm da', 0),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'COLOR', 'Màu sắc', 'Màu mặt đá', 0),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'SIZE', 'Kích thước', 'Đường kính bàn', 1),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'COLOR', 'Màu sắc', 'Màu tủ bếp', 0),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'SIZE', 'Kích thước', 'Chiều dài tủ', 1),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'COLOR', 'Màu sắc', 'Màu mặt kính', 0)
) AS v(product_slug, option_type, name, description, display_order)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (
  SELECT 1 FROM product_options po
  WHERE po.product_id = p.id AND po.option_type = v.option_type AND po.name = v.name
);

-- ============================================================================
-- PHẦN 5: GIÁ TRỊ OPTION (màu sắc + mã HEX + chênh lệch giá)
-- ============================================================================

INSERT INTO product_option_values (option_id, name, swatch_hex, image_url, price_delta, display_order, is_active)
SELECT po.id, v.name, v.swatch_hex, p.thumbnail, v.price_delta, v.display_order, TRUE
FROM (VALUES
  -- Florence - màu
  ('sofa-goc-chu-l-da-bo-y-florence', 'Màu sắc', 'Nâu Cognac', '#8B5E3C', 0, 0),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Màu sắc', 'Nâu Espresso', '#4A2C1A', 0, 1),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Màu sắc', 'Be Kem', '#E8DCC8', 1400000, 2),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Màu sắc', 'Đen Onyx', '#1C1C1C', 2000000, 3),
  -- Florence - chất liệu
  ('sofa-goc-chu-l-da-bo-y-florence', 'Chất liệu da', 'Da bò Ý Mastrotto (cao cấp)', NULL, 0, 0),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Chất liệu da', 'Da bò Nappa mềm', NULL, 500000, 1),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Chất liệu da', 'Da Eco cao cấp', NULL, -2000000, 2),
  -- Florence - size
  ('sofa-goc-chu-l-da-bo-y-florence', 'Kích thước', '240cm - 3 chỗ', NULL, -1500000, 0),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Kích thước', '280cm - 4 chỗ', NULL, 0, 1),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Kích thước', '320cm - 5 chỗ', NULL, 2500000, 2),
  -- Oslo - màu
  ('sofa-bang-vai-ni-bac-au-oslo', 'Màu sắc', 'Xám tro nhạt', '#C4C4C4', 0, 0),
  ('sofa-bang-vai-ni-bac-au-oslo', 'Màu sắc', 'Be cát', '#D9C7B0', 0, 1),
  ('sofa-bang-vai-ni-bac-au-oslo', 'Màu sắc', 'Xanh rừng', '#3D5A45', 700000, 2),
  -- Royal - màu
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Màu sắc', 'Nâu tự nhiên', '#8B6F47', 0, 0),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Màu sắc', 'Nâu espresso sơn mỏ', '#5C4033', 1000000, 1),
  -- Grand - màu
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Màu sắc', 'Xám khói', '#8C8C8C', 0, 0),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Màu sắc', 'Be kem', '#EDE0CE', 0, 1),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Màu sắc', 'Xám than', '#4A4A4A', 500000, 2),
  -- Lumina - màu
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Màu sắc', 'Kính trà viền nhôm đen', '#2C2C2C', 0, 0),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Màu sắc', 'Kính gương + LED', '#D8D8D8', 2000000, 1),
  -- SmartDesk - màu
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Màu sắc', 'Mặt gỗ vàng nhạt', '#D2B48C', 0, 0),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Màu sắc', 'Mặt gỗ óc chó', '#6B4226', 1700000, 1),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Màu sắc', 'Mặt trắng', '#F5F5F5', -1000000, 2),
  -- Ergonomic - màu
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Màu sắc', 'Xám Không Gian', '#5A5A5A', 0, 0),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Màu sắc', 'Đen than', '#1F1F1F', 0, 1),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Màu sắc', 'Nâu chocolate', '#4E342E', 300000, 2),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Phủ bề mặt', 'Lưới Wintex (Hàn Quốc)', NULL, 0, 0),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Phủ bề mặt', 'Lưới Elastomer 3D', NULL, 800000, 1),
  -- Nordic chair - màu
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Màu sắc', 'Nâu tự nhiên', '#A0785A', 0, 0),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Màu sắc', 'Đen', '#1C1C1C', 0, 1),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Màu sắc', 'Trắng', '#F0EDE4', 150000, 2),
  -- Aurora - màu
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'Màu sắc', 'Trắng vân marble', '#EDE9E3', 0, 0),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'Màu sắc', 'Đen vân marble', '#1A1A1A', 200000, 1),
  ('ban-tra-tron-mat-da-cam-thach-aurora', 'Màu sắc', 'Xám đá', '#9E9E9E', 100000, 2),
  -- Kitchen - màu
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Màu sắc', 'Trắng ngà', '#F5F2ED', 0, 0),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Màu sắc', 'Xám than', '#4A4A4A', 300000, 1),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Màu sắc', 'Xanh navy', '#2B3A55', 500000, 2),
  -- Induction - màu
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Màu sắc', 'Đen mờ', '#181818', 0, 0),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Màu sắc', 'Bạc mờ', '#B8B8B8', 1000000, 1)
) AS v(product_slug, option_name, name, swatch_hex, price_delta, display_order)
JOIN products p ON p.slug = v.product_slug
JOIN product_options po ON po.product_id = p.id AND po.name = v.option_name
WHERE NOT EXISTS (
  SELECT 1 FROM product_option_values pov WHERE pov.option_id = po.id AND pov.name = v.name
);

-- ============================================================================
-- PHẦN 6: THÔNG SỐ KỸ THUẬT
-- ============================================================================

INSERT INTO product_specifications (product_id, spec_key, spec_value, spec_group, display_order)
SELECT p.id, v.spec_key, v.spec_value, v.spec_group, v.display_order
FROM (VALUES
  ('sofa-goc-chu-l-da-bo-y-florence', 'Khung', 'Gỗ sồi Nga sấy kiln, gia cường thép', 'Cấu trúc', 0),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Đệm ngồi', 'Mút D40 nguyên khối + lông vũ', 'Vật liệu', 1),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Chân sản phẩm', 'Gỗ sồi tiện, chân thấp 6cm', 'Cấu trúc', 2),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Chịu tải', 'Tối đa 350kg', 'Thông số', 3),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Bảo hành', '10 năm khung - 3 năm da', 'Bảo hành', 4),
  ('sofa-goc-chu-l-da-bo-y-florence', 'Hoàn thiện', 'Sơn Inchem Mỹ 5 lớp', 'Hoàn thiện', 5),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Độ cao nâng hạ', '65cm - 125cm (4 vị trí ghi nhớ)', 'Thông số', 0),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Động cơ', 'Dual motor êm dưới 45dB', 'Thông số', 1),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Tải trọng', 'Tối đa 80kg', 'Thông số', 2),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'An toàn', 'Cảm biến chống va chạm, dừng khẩn cấp', 'Tính năng', 3),
  ('ban-lam-viec-nang-ha-dien-tu-smartdesk-pro', 'Bộ nhớ', '4 vị trí độ cao', 'Tính năng', 4),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Tựa lưng', 'Lưới 3D điều chỉnh 4 mức độ cong', 'Tính năng', 0),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Đệm ngồi', 'Mút cao su non + gel làm mát', 'Vật liệu', 1),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Chân ghế', 'Nhôm đúc nguyên khối 5 cánh', 'Cấu trúc', 2),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Chứng nhận', 'BIFMA Class 4, piston bảo hành 10 năm', 'Bảo hành', 3),
  ('ghe-cong-thai-hoc-luoi-ergonomic-master', 'Góc ngả', 'Đến 135 độ có khóa', 'Tính năng', 4),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Mặt bàn', 'Gỗ óc chó nguyên tấm 4cm, vân cuộn sóng', 'Vật liệu', 0),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Ghế', 'Bọc da microfiber, khung thép', 'Vật liệu', 1),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Sức chứa', '6 người ngồi thoải mái', 'Thông số', 2),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Hoàn thiện', 'Sơn phủ Inchem Mỹ 5 lớp chống xước', 'Hoàn thiện', 3),
  ('bo-ban-an-go-oc-cho-kem-6-ghe-royal', 'Bảo hành', '5 năm', 'Bảo hành', 4),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Thùng tủ', 'MDF lõi xanh chống ẩm An Cường', 'Vật liệu', 0),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Cánh cửa', 'Kính cường lực 5mm viền nhôm xước', 'Vật liệu', 1),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Chiếu sáng', 'Dải LED cảm biến đóng mở cửa', 'Tính năng', 2),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Phụ kiện', 'Bản lề Blum, ray hít Hafele', 'Cấu trúc', 3),
  ('tu-quan-ao-canh-kinh-cuong-luc-lumina', 'Khoang treo', '8 khoang treo + 4 ngăn kéo', 'Tính năng', 4),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Đầu giường', 'Đệm nổi 15cm bọc nỉ', 'Vật liệu', 0),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Khung giường', 'Gỗ thông + thép cường lực', 'Cấu trúc', 1),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Nệm kèm theo', 'Lông vũ + cao su non 25cm', 'Vật liệu', 2),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Chịu tải', 'Tối đa 500kg', 'Thông số', 3),
  ('giuong-ngu-boc-nem-ni-luxury-grand', 'Bảo hành', '7 năm', 'Bảo hành', 4),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Vỏ tủ', 'MDF lõi xanh chống ẩm An Cường', 'Vật liệu', 0),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Mặt bếp', 'Nhựa phenolic chống nước', 'Vật liệu', 1),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Phụ kiện', 'Bản lề Blum, ngăn kéo hít Hafele', 'Cấu trúc', 2),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Chân bếp', 'Inox 304 cao 15cm', 'Cấu trúc', 3),
  ('tu-bep-chong-am-loi-xanh-kitchen-pro', 'Bảo hành', '10 năm thân tủ', 'Bảo hành', 4),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Bếp từ', '3 vùng nấu, công suất 7400W', 'Tính năng', 0),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Mặt kính', 'Vitroceramic chịu nhiệt 750°C', 'Vật liệu', 1),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Hút mùi', '1500m³/h, động cơ êm 58dB', 'Thông số', 2),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Lọc', 'Than hoạt tính khử mùi', 'Tính năng', 3),
  ('bo-bep-thong-gio-hut-mui-am-tu-induction', 'Bảo hành', '3 năm bếp - 2 năm hút mùi', 'Bảo hành', 4),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Khung ghế', 'Gỗ sồi CNC gia cường nối ngang', 'Cấu trúc', 0),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Đệm ngồi', 'Mút D35 bọc da Nappa 6cm', 'Vật liệu', 1),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Chịu tải', 'Tối đa 120kg', 'Thông số', 2),
  ('ghe-an-go-soi-boc-da-nem-nordic', 'Bảo hành', '3 năm', 'Bảo hành', 3)
) AS v(product_slug, spec_key, spec_value, spec_group, display_order)
JOIN products p ON p.slug = v.product_slug
WHERE NOT EXISTS (
  SELECT 1 FROM product_specifications ps
  WHERE ps.product_id = p.id AND ps.spec_key = v.spec_key AND ps.spec_value = v.spec_value
);

COMMIT;

-- ============================================================================
-- GHI CHÚ VÀ CÁCH KIỂM TRA
-- ============================================================================
--
-- 1. Kiểm tra số lượng sau khi seed:
--      SELECT COUNT(*) FROM products WHERE is_active = TRUE;
--      SELECT COUNT(*) FROM product_variants WHERE is_active = TRUE;
--      SELECT COUNT(*) FROM product_options;
--
-- 2. Kết hợp với Groq AI:
--      Đăng nhập admin, gọi POST /api/v1/products/{id}/ai/variants
--      POST /api/v1/products/{id}/ai/options
--      POST /api/v1/products/{id}/ai/specifications
--      POST /api/v1/products/{id}/ai/description  { "tone": "LUXURY" }
--
-- 3. Embedding RAG được làm mới tự động qua RagService.refreshProductEmbedding()
-- ============================================================================
