---
paths:
  - "**/*.volt"
  - "public/assets/**"
---
# Quy tắc giao diện
- AdminLTE 4.10.5 và Bootstrap 5.3. Không dùng jQuery hoặc class của AdminLTE 3 / Bootstrap 4.
- Không CDN. Không dùng font hoặc icon tải từ Internet.
- Ưu tiên component có sẵn trong layout chung. CSS riêng của module chỉ khi thật cần.
- Danh sách: phân trang ở máy chủ, mặc định 10 dòng, có tìm kiếm và nút thùng rác khi có quyền.
- Mọi chữ qua khóa ngôn ngữ, đủ vi, zh-TW, en. Ngày hiển thị theo định dạng của ngôn ngữ.
- Form có mã CSRF. Thao tác xóa có xác nhận.
