# 🚀 Chạy Hệ Thống Phú Quý - 1 Click

## Cách nhanh nhất

**Double-click file `CHAY-HE-THONG.bat`**

Kết quả: Database → Backend (:8080) → Frontend (:5173) → trình duyệt tự mở.

## Cách dùng dòng lệnh

```powershell
# Chạy đầy đủ
powershell -ExecutionPolicy Bypass -File start-system.ps1

# Bỏ qua database (đã có sẵn)
powershell -ExecutionPolicy Bypass -File start-system.ps1 -SkipDb

# Xóa & tạo lại database từ đầu
powershell -ExecutionPolicy Bypass -File start-system.ps1 -ResetDb

# Không tự mở trình duyệt
powershell -ExecutionPolicy Bypass -File start-system.ps1 -NoBrowser

# Dừng toàn bộ hệ thống
powershell -ExecutionPolicy Bypass -File stop-system.ps1
```

## Địa chỉ sau khi chạy

| Dịch vụ | URL |
|---|---|
| Website | http://localhost:5173 |
| Backend REST API | http://localhost:8080/api/v1 |
| Admin | http://localhost:5173/admin |
| Tài khoản admin | `admin@phuquy.com` / `admin123` |

## Cấu trúc script

```
CHAY-HE-THONG.bat   <- file để double-click
  └─ start-system.ps1   <- launcher chính (4 bước)
       ├─ db-setup.ps1  <- bước 1: tạo DB + schema + seed
       ├─ backend       <- bước 2: Spring Boot :8080
       └─ frontend      <- bước 3: Vite + React :5173
  └─ stop-system.ps1    <- dừng backend + frontend
```

## Log

Sau khi chạy, log nằm trong thư mục `logs/`:

- `logs/backend.log` — output Maven + Spring Boot
- `logs/frontend.log` — output Vite

Kiểm tra nhanh backend có lỗi gì không:

```powershell
Get-Content logs\backend.log -Tail 30
```

## Yêu cầu môi trường

| Công cụ | Phiên bản | Ghi chú |
|---|---|---|
| Java | 17+ | Bắt buộc cho Spring Boot 3 |
| Node.js | 18+ | Bắt buộc cho Vite 5 |
| PostgreSQL | 15+ | Tự tìm `psql.exe` trong `C:\Program Files\PostgreSQL\*\bin` |
| Maven | — | Tự động qua `mvnw.cmd` (không cần cài) |

## Biến môi trường

File `.env` ở thư mục gốc được nạp tự động vào cả backend lẫn frontend.
Cần thiết lập tối thiểu:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=phuquy_db
DB_USER=postgres
DB_PASSWORD=postgres

GROQ_API_KEY=gsk_...
GROQ_CONTENT_MODEL=openai/gpt-oss-20b
```

> `.env` đã được `.gitignore` loại khỏi git — key của bạn **không** bị push lên GitHub.
> Lấy key Groq miễn phí tại [console.groq.com/keys](https://console.groq.com/keys).
