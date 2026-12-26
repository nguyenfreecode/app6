---
paths:
  - "app/Modules/Web/**"
  - "public_web/**"
---
# Quy tắc nhóm web
- Đọc phần "Website công khai" trong `docs/03-security.md` trước khi làm.
- Phần công khai kết nối bằng tài khoản `app6_site`, không bao giờ dùng tài khoản nội bộ.
- Không tạo khóa ngoại sang database `app6`. Dữ liệu mdm, fil đọc qua view đã lọc.
