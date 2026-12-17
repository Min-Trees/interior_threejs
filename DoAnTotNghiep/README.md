# HỒ SƠ BÁO CÁO ĐỒ ÁN TỐT NGHIỆP — PHÚ QUÝ FURNITURE E-COMMERCE & 3D STUDIO

Thư mục `DoAnTotNghiep/` chứa toàn bộ tài liệu phân tích hệ thống, đề cương bám sát báo cáo mẫu, 31 sơ đồ kỹ thuật định dạng vector SVG và toàn văn báo cáo đồ án tốt nghiệp được biên soạn trực tiếp từ mã nguồn thực tế của dự án.

## Cấu trúc thư mục

```text
DoAnTotNghiep/
├── BaoCaoDoAnTotNghiep.md              # Bản báo cáo hợp nhất đầy đủ (từ Phần đầu đến Phụ lục)
├── README.md                           # Hướng dẫn cấu trúc và tra cứu tài liệu
├── analysis/                           # Hồ sơ phân tích kỹ thuật trước khi viết báo cáo
│   ├── 01_PhanTichBaoCaoMau.md         # Phân tích 99 trang báo cáo mẫu PDF
│   ├── 02_PhanTichSourceCode.md        # Phân tích kiến trúc, thuật toán, ưu/nhược điểm mã nguồn
│   ├── 03_TraceabilityMatrix.md        # Ma trận truy vết 26 nhóm tính năng <-> File nguồn
│   ├── 04_DanhSachChucNang.md          # Phân loại đã làm, mô phỏng/giới hạn và đề xuất
│   ├── 05_PhanTichDatabase.md          # Phân tích 26 bảng PostgreSQL và quan hệ thực thể
│   └── 06_DeCuongBaoCao.md             # Mục lục chi tiết đối chiếu theo báo cáo mẫu
├── chapters/                           # Nội dung từng chương tách rời phục vụ chỉnh sửa/dàn trang
│   ├── 00_PhanDau.md                   # Trang bìa, Lời cam đoan, Tóm tắt, Abstract, Danh mục
│   ├── 01_TongQuanDeTai.md             # Chương 1. Tổng quan đề tài
│   ├── 02_CoSoLyThuyet.md              # Chương 2. Cơ sở lý thuyết và Công nghệ sử dụng
│   ├── 03_PhanTichThietKe.md           # Chương 3. Phân tích và Thiết kế hệ thống
│   ├── 04_CaiDatChuongTrinh.md         # Chương 4. Xây dựng, Triển khai và Kiểm thử hệ thống
│   ├── 05_KetLuanKienNghi.md           # Chương 5. Kết luận và Kiến nghị
│   └── 06_TaiLieuThamKhao_PhuLuc.md    # Tài liệu tham khảo (IEEE) & Phụ lục A–D
└── diagrams/                           # 31 sơ đồ SVG chuẩn vector khổ A4 + tệp nguồn Mermaid
    ├── fig_2_1_tech_stack.svg
    ├── fig_3_1_usecase_tong_quat.svg ... fig_3_24_erd_ai_cms.svg
    ├── fig_4_1_ui_home_catalog.svg ... fig_4_6_ui_admin_dashboard_benchmark.svg
    └── sources/*.mmd
```

## Kết quả kiểm chứng tự động đã thực thi trên mã nguồn hiện tại

- **Kiểm thử Backend (`mvn -f backend/pom.xml test`):** 10 bộ kiểm thử với **30/30 test cases đạt Pass** (`0` Failures, `0` Errors, `0` Skipped).
- **Biên dịch Frontend (`npm --prefix frontend run build`):** Thành công (**1853 modules transformed**, chunk `three` `574.12 kB`, hoàn tất trong `7.55s`).
- **Kiểm tra SVG (`31/31` tệp):** Đạt chuẩn XML hợp lệ, nền trắng, font hỗ trợ tiếng Việt, `0` nhãn tràn khung `viewBox`.
- **Giới hạn ghi nhận trung thực:** Do tác nhân trình duyệt `chrome_devtools` không kết nối được Chrome Remote Debugging trên máy trạm (`DevToolsActivePort` ENOENT), các hình minh họa giao diện `fig_4_1`–`fig_4_6` sử dụng Wireframe trích xuất chính xác từ mã nguồn JSX, và các kịch bản kiểm thử tương tác trình duyệt thủ công được đánh dấu `Not Executed` trong Bảng 4. 3.
