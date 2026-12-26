---
name: new-module
description: Tạo một module mới cho app6 theo đúng quy chuẩn, từ đặc tả đến kiểm tra
argument-hint: "[mã module, ví dụ hrm001]"
disable-model-invocation: true
---
Tạo module: $ARGUMENTS

Nếu module đã có sẵn `migrations/` (13 module căn bản), giữ nguyên bảng và bỏ qua bước tạo migration. Thấy bảng cần đổi thì nêu lý do và hỏi người dùng.

1. **Kiểm tra mã** trong `config/module-registry.csv`. Chưa có thì đề xuất số tiếp theo của nhóm và tên module, chờ người dùng đồng ý rồi mới thêm dòng. Không dùng lại số cũ.
2. **Đọc** `docs/01-architecture.md`, `docs/02-database.md`, `docs/03-security.md`, `docs/05-system-services.md` và phần liên quan trong `docs/04-roadmap.md`.
3. **Viết đặc tả** `docs/modules/{mã}.md` từ `docs/modules/_template.md`. Ghi rõ các câu hỏi còn mở. **Dừng lại, chờ người dùng duyệt.**
4. Sau khi được duyệt, làm theo thứ tự: `module.json` → migration → Models → Services và Contracts → Controllers → Views → Lang (vi, zh-TW, en) → Seeds → Tests.
   Nếu `mdm002` đã hoàn thành, dùng nó làm mẫu cấu trúc.
   Seeds có ít nhất 2 công ty. Khai báo `hooks` khi module cần tìm kiếm, nhập/xuất, lịch, AI hoặc API.
5. **Chạy** `php bin/check-naming.php`. Sửa đến khi đạt.
6. **Xem** `php bin/migrate.php --status`, hỏi người dùng rồi mới chạy migration và `php bin/seed.php`.
7. **Kiểm tra thật**: danh sách, thêm, sửa, xóa, khôi phục, người không có quyền, dữ liệu của đơn vị khác, người dùng chỉ được LAN.
8. Module mới: đổi trạng thái trong danh bạ từ `planned` sang `dev`. Chỉ người dùng quyết định chuyển sang `active`.
9. Báo cáo: đã làm gì, đã thử gì, còn gì chưa thử.
