# 03. Bảo mật và phân quyền

## Phân quyền
- Quyền dạng `{module}.{thực thể}.{hành động}`. Mặc định là từ chối.
- Người dùng có nhiều vai trò. Vai trò gán theo công ty, chi nhánh, bộ phận hoặc nhóm.
- Hai lớp kiểm tra độc lập, cả hai ở backend: **được làm gì** (quyền) và **trên dữ liệu nào** (phạm vi).
- Lấy bản ghi theo id cũng phải lọc phạm vi. Người dùng đổi id trên URL không được xem dữ liệu đơn vị khác.

## Truy cập nội bộ (LAN) hoặc Internet theo người dùng và vai trò

- Vai trò có `access_mode`: `lan` (mặc định) hoặc `online`.
- Người dùng có `access_mode`: `inherit` (mặc định), `lan` hoặc `online`.
- Cách tính: người dùng đặt `lan` hoặc `online` thì theo người dùng. Nếu `inherit` thì được `online` khi có ít nhất một vai trò đang hiệu lực cho phép `online`, ngược lại là `lan`.
- `lan`: chỉ truy cập từ các dải IP nội bộ khai báo ở `sys021`. `online`: truy cập từ mọi nơi.
- Kiểm tra **ở mọi request**, không chỉ lúc đăng nhập, và áp dụng cả cho API.
- Lấy IP từ `REMOTE_ADDR`. Chỉ tin `X-Forwarded-For` khi request đến từ proxy đã khai báo, nếu không người ngoài có thể giả IP nội bộ.
- Ghi log mọi lần bị từ chối.

## Yêu cầu chung
- CAPTCHA tạo nội bộ bằng GD, dùng một lần, hết hạn sau vài phút.
- Mật khẩu: `password_hash()`. Phiên: đổi session id sau đăng nhập, cookie HttpOnly, SameSite, Secure khi có HTTPS.
- Mọi form và request thay đổi dữ liệu có mã CSRF.
- SQL luôn dùng tham số ràng buộc. Volt luôn bật tự động escape.
- `.env` không đưa lên git và không truy cập được từ trình duyệt.
- Không ghi mật khẩu, token vào log.
- Người dùng thường không sửa, xóa được log của `sys005`.

## File tải lên
- Lưu ở `storage/files/`, ngoài thư mục public, tên ngẫu nhiên. Tên gốc chỉ lưu trong database.
- Kiểm tra đuôi file theo danh sách cho phép, loại nội dung thật và dung lượng.
- Tải xuống luôn đi qua controller có kiểm tra quyền.

## Website công khai (nhóm web)
- Điểm vào riêng `public_web/`, tách khỏi `public/` nội bộ. Trang quản trị nội dung web nằm ở ứng dụng nội bộ.
- Dùng tài khoản MariaDB riêng `app6_site`, không có quyền trên các bảng của `app6`.
- Cấp quyền **theo từng bảng**: SELECT cho bảng nội dung, chỉ INSERT cho bảng nhận dữ liệu khách (`web006_contact`, `web007_application`). Không cấp `SELECT ON app6_web.*`, vì như vậy phần công khai đọc được liên hệ và hồ sơ ứng viên.
- Dữ liệu từ mdm, fil lấy qua view trong `app6_web`, chỉ gồm bản ghi đã cho phép công khai và các cột cần thiết.
- Form công khai có giới hạn tần suất và CAPTCHA bằng GD, không dùng dịch vụ ngoài.
