# app6

Hệ sinh thái ứng dụng doanh nghiệp: PHP 8.5, Phalcon 5.23, MariaDB 10.11, AdminLTE 4.10.5.

Bộ file này là **nền tảng quy chuẩn**, chưa phải ứng dụng chạy được. Claude Code sẽ xây khung ứng dụng ở giai đoạn 0.

## Cài đặt trên XAMPP (Windows)

1. Giải nén thành `C:\xampp\htdocs\app6`.
2. Thêm `C:\xampp\php` vào biến PATH, mở lại terminal, kiểm tra: `php -v` và `php -m` (phải có `phalcon`, `pdo_mysql`, `gd`, `mbstring`, `zip`).
3. Sửa các mật khẩu `CHANGE_ME` trong `database/init/001_databases.sql`, rồi chạy file đó bằng tài khoản root (phpMyAdmin, thẻ SQL). Không commit mật khẩu thật.
4. Chép `.env.example` thành `.env` và điền đúng các mật khẩu vừa đặt.
5. Chạy:

```
php bin/check-naming.php
php bin/migrate.php --status
php bin/migrate.php
php bin/seed.php
git init
git add .
git commit -m "Khoi tao app6"
```

6. Mở Claude Code tại thư mục `app6`.

## Các câu lệnh đầu tiên cho Claude Code

Chạy từng câu, kiểm tra kết quả và commit trước khi sang câu tiếp theo.

1. `Đọc CLAUDE.md và toàn bộ docs/. Lập kế hoạch cho Giai đoạn 0 trong docs/04-roadmap.md, chưa viết code.`
2. `Thực hiện Giai đoạn 0 theo kế hoạch đã duyệt.`
3. `/new-module iam001`, rồi lần lượt theo các bước của Giai đoạn 1.

Tài khoản mẫu: `admin`, `manager.a`, `sales.a`, `viewer.b`. Mật khẩu: `App6@2026`.

## Cài lại từ bản trước

1. Xóa thư mục `app/Modules` cũ, rồi giải nén bản mới đè lên. Giữ nguyên `.env`.
2. Chạy lần lượt. Lệnh đầu **xóa mọi bảng** trong `app6` và `app6_web`, không ảnh hưởng tài khoản và quyền:

```
php bin/check-naming.php
php bin/reset.php --yes
php bin/migrate.php
php bin/seed.php
```

## Thư mục

```
.claude/        Cấu hình, quy tắc và skill cho Claude Code
app/Core/       Lớp nền dùng chung
app/Modules/    Các module, chia theo nhóm
bin/            Công cụ dòng lệnh
config/         Danh sách nhóm và danh bạ module
database/       SQL khởi tạo và mẫu bảng
docs/           Tài liệu kiến trúc và đặc tả
storage/        Log, cache, file tải lên (không đưa lên git)
```
