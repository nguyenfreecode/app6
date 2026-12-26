# 04. Lộ trình

Mỗi giai đoạn chỉ bắt đầu khi giai đoạn trước đã chạy được và đã commit.

## Giai đoạn 0: Khung ứng dụng
- `public/index.php`, nạp `.env`, autoload PSR-4, DI, router theo mã module, xử lý lỗi.
- `app/Core`: BaseController, BaseModel (schema theo nhóm, xóa mềm, cột chuẩn), bộ lọc phạm vi, kiểm tra quyền, phân trang.
- Layout AdminLTE 4.10.5 với file đặt tại máy. Menu trên bên trái: chi nhánh, nhóm, nhóm module, mục yêu thích. Bên phải: ngôn ngữ, thông báo, người dùng.
- Trang kiểm tra trạng thái: PHP, Phalcon, kết nối database.
- Xong khi: mở `http://localhost/app6` thấy layout, URL sai trả 404 đúng.

## Giai đoạn 1: Module căn bản
**Chỉ làm phần này trước.** Bảng và dữ liệu mẫu của cả 13 module đã có sẵn, xem `docs/06-basic-tables.md`.

| Bước | Module | Xong khi |
|---|---|---|
| 1 | iam001 Người dùng: đăng nhập, đăng xuất, phiên, CAPTCHA bằng GD, khóa tạm | Đăng nhập được bằng tài khoản mẫu |
| 2 | iam002 Phân quyền, iam003 Bảo mật truy cập | Phạm vi đúng như ví dụ trong `docs/03-security.md`; chặn đúng LAN/Internet |
| 3 | sys004 Nhật ký | Mọi thao tác sau đó đều có log |
| 4 | sys003 Ngôn ngữ, sys002 Cấu hình | Đổi được 3 ngôn ngữ |
| 5 | mdm001 Đơn vị tính, rồi mdm002 Sản phẩm (cần com001 Đánh số) | **Người dùng duyệt kỹ mdm002**, vì mọi module sau sao theo nó |
| 6 | Màn hình quản lý: org001 Tổ chức, iam001, iam002, sys001 Module | Quản trị được không cần phpMyAdmin |
| 7 | fil001 File, com002 Thông báo | Đính kèm ảnh cho sản phẩm; chuông thông báo hoạt động |

- iam001 cần có lệnh `php bin/create-admin.php` để tạo quản trị viên đầu tiên trên máy thật (không nạp dữ liệu mẫu).
- Khi chưa có com003 Email, quản trị viên đặt lại mật khẩu cho người dùng.

## Giai đoạn 2: Vận hành
Phải xong trước khi có dữ liệu thật: sys005 Lập lịch, sys006 Sao lưu, com003 Email. Trong lúc chờ, sao lưu thủ công bằng `mariadb-dump`.

## Giai đoạn 3: Nghiệp vụ đầu tiên
Người dùng chọn nhóm. Đăng ký mã rồi dùng `/new-module`.

## Giai đoạn 4: Nâng cao, làm khi có nhu cầu thật
com004 Nhập/xuất, com005 Phê duyệt, com006 Quy trình, com007 Tìm kiếm, sys007 Giám sát, sys008 Bảo trì, fil002 đến fil004, nhóm doc, rpt, api001 API, api002 Tích hợp, com008 AI, nhóm web (có chọn chế độ LAN/Internet cho từng website).
