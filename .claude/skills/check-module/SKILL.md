---
name: check-module
description: Rà soát một module app6 theo quy chuẩn database, ranh giới, bảo mật và giao diện. Dùng trước khi commit hoặc khi người dùng yêu cầu kiểm tra module.
argument-hint: "[mã module]"
---
Rà soát module: $ARGUMENTS. Chỉ báo cáo, chưa sửa.

1. Chạy `php bin/check-naming.php`.
2. Đối chiếu code với `docs/modules/{mã}.md`: thiếu gì, thừa gì.
3. Kiểm tra những điều công cụ không thấy được:
   - Mọi action có kiểm tra quyền ở backend, đúng tên quyền trong `module.json`.
   - Lấy, sửa, xóa theo id có lọc phạm vi dữ liệu.
   - Unique có `is_live`; khôi phục xử lý được trường hợp trùng mã.
   - Không tự xây lại thứ đã có trong `docs/05-system-services.md`.
   - SQL dùng tham số; form có CSRF; không có chuỗi hiển thị viết cứng.
   - Đủ khóa ở cả ba file ngôn ngữ.
   - Truy vấn trong vòng lặp (N+1) và cột lọc thiếu index.
4. Trả kết quả theo mức: **Phải sửa**, **Nên sửa**, kèm file và dòng.
