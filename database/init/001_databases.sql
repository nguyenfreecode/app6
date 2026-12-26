-- Chạy MỘT LẦN bằng tài khoản root. Thay các CHANGE_ME trước khi chạy.
CREATE DATABASE IF NOT EXISTS app6 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS app6_web CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Đổi cấu trúc bảng (chỉ dùng cho bin/migrate.php)
CREATE USER IF NOT EXISTS 'app6_migrate'@'localhost' IDENTIFIED BY 'CHANGE_ME';
GRANT ALL PRIVILEGES ON app6.* TO 'app6_migrate'@'localhost';
GRANT ALL PRIVILEGES ON app6_web.* TO 'app6_migrate'@'localhost';

-- Ứng dụng nội bộ
CREATE USER IF NOT EXISTS 'app6_app'@'localhost' IDENTIFIED BY 'CHANGE_ME';
GRANT SELECT, INSERT, UPDATE, DELETE ON app6.* TO 'app6_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON app6_web.* TO 'app6_app'@'localhost';

-- Website công khai: chưa có quyền nào. Cấp theo từng bảng khi làm nhóm web (docs/03-security.md).
CREATE USER IF NOT EXISTS 'app6_site'@'localhost' IDENTIFIED BY 'CHANGE_ME';

-- Sao lưu: chỉ đọc. Phục hồi dùng tài khoản app6_migrate.
CREATE USER IF NOT EXISTS 'app6_backup'@'localhost' IDENTIFIED BY 'CHANGE_ME';
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON app6.* TO 'app6_backup'@'localhost';
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON app6_web.* TO 'app6_backup'@'localhost';
