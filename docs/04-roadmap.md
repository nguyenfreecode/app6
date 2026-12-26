# 04. Lộ trình

Mỗi giai đoạn chỉ bắt đầu khi giai đoạn trước đã chạy được và đã commit.

## Giai đoạn 0: Khung ứng dụng
- `public/index.php`, nạp `.env`, autoload PSR-4, DI, router theo mã module, xử lý lỗi.
- `app/Core`: BaseController, BaseModel (schema theo nhóm, xóa mềm, cột chuẩn), bộ lọc phạm vi, kiểm tra quyền, phân trang.
- Layout AdminLTE 4.10.5 với file đặt tại máy. Menu trên bên trái: chi nhánh, nhóm, nhóm module, mục yêu thích. Bên phải: ngôn ngữ, thông báo, người dùng.
- Trang kiểm tra trạng thái: PHP, Phalcon, kết nối database.
- Xong khi: mở `http://localhost/app6` thấy layout, URL sai trả 404 đúng.

## Giai đoạn 1: Hệ thống cốt lõi
| Thứ tự | Module | Phạm vi |
|---|---|---|
| 1 | sys010 Quản lý module | Danh sách nhóm, module, bật/tắt (đã có migration) |
| 2 | sys002 Cơ cấu tổ chức | Nhiều công ty; Công ty → Chi nhánh → Bộ phận → Nhóm (đã có migration và dữ liệu mẫu) |
| 3 | sys016 Bộ nhớ đệm | Cache bằng file, xóa theo nhóm |
| 4 | sys003 Người dùng | Đăng nhập, khóa/mở, quên mật khẩu, CAPTCHA bằng GD, lịch sử đăng nhập, thuộc nhiều đơn vị, chế độ LAN/Internet |
| 5 | sys004 Phân quyền | Vai trò, quyền, phạm vi tổ chức, nhiều vai trò, kế thừa, chế độ LAN/Internet |
| 6 | sys001 Ngôn ngữ | vi (mặc định), zh-TW, en; định dạng ngày, số, tiền |
| 7 | sys005 Log | Log thao tác, log thay đổi dữ liệu trước/sau, tìm kiếm |
| 8 | sys021 Bảo mật | Dải IP nội bộ, chính sách mật khẩu, khóa tạm khi sai nhiều lần |

## Giai đoạn 2: Module mẫu
`mdm001` Sản phẩm: danh sách, thêm, sửa, xóa, thùng rác, khôi phục, đa ngôn ngữ, phân quyền, log, dữ liệu mẫu, kiểm thử.
Người dùng duyệt kỹ module này, vì **mọi module sau sẽ sao theo nó**.

## Giai đoạn 3: Dịch vụ vận hành
Làm trước khi có dữ liệu thật.
| Thứ tự | Module |
|---|---|
| 1 | sys020 Lập lịch |
| 2 | sys013 Sao lưu và phục hồi |
| 3 | sys012 Email và hàng đợi |
| 4 | sys008 Thông báo |
| 5 | sys014 Giám sát, sys022 Bảo trì |

## Giai đoạn 4: Dịch vụ cho nghiệp vụ
fil001 Lưu trữ file, fil002 Thư mục, sys009 Đánh số, sys011 Nhập/xuất, sys007 Phê duyệt, sys006 Quy trình, sys015 Tìm kiếm.

## Giai đoạn 5: Nghiệp vụ
Người dùng chọn nhóm đầu tiên. Đăng ký mã rồi dùng `/new-module`.

## Giai đoạn 6: Kết nối và AI
sys019 Cổng API, sys018 Tích hợp, sys017 Trợ lý AI. Làm sau khi đã có dữ liệu nghiệp vụ để dùng.

## Giai đoạn 7: Website công ty
web001 đến web007, theo `docs/03-security.md`.
