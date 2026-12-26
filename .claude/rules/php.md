---
paths:
  - "app/**/*.php"
  - "public/**/*.php"
  - "public_web/**/*.php"
---
# Quy tắc PHP
- `declare(strict_types=1);`, khai báo kiểu đầy đủ, chuẩn PSR-12.
- Controller mỏng: kiểm tra quyền, đọc input, gọi service, trả kết quả. Nghiệp vụ và transaction ở `Services/`.
- Chỉ dùng `Contracts/` của module khác và phải khai báo trong `requires`.
- Không viết chuỗi hiển thị trong code. Dùng khóa ngôn ngữ `{mã}.{thực thể}.{khóa}`.
- Không nối biến vào SQL. Không tự viết lại bộ lọc phạm vi hoặc xóa mềm.
- Không chắc một API của Phalcon 5.23 có tồn tại thì kiểm tra bằng Reflection (`php --rc "Phalcon\\Mvc\\Model"`), không đoán theo Phalcon 3 hoặc 4.
