---
paths:
  - "**/*.sql"
  - "app/Modules/**/Models/**/*.php"
---
# Quy tắc database
- Đọc `docs/02-database.md` trước khi tạo hoặc sửa bảng. Bắt đầu từ `database/templates/table.sql`.
- Bảng nghiệp vụ chính có đủ `company_id`, `org_id`, `row_version`, cột người tạo/sửa/xóa và `is_live`. Khóa unique phải chứa `is_live`.
- Khóa ngoại luôn đặt tên `fk_{bảng}_{cột}`.
- Model: khai báo `setSource()` rõ ràng, bỏ qua `is_live` khi ghi.
- Không sửa migration đã chạy, không viết cứng tên database.
- Sau khi sửa, chạy `php bin/check-naming.php`.
