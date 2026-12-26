# 06. Bảng của các module căn bản

Định nghĩa đầy đủ nằm trong `migrations/` của từng module. Đây là bản tra nhanh.

| Module | Bảng | Dùng để |
|---|---|---|
| sys001 Module | `sys001_module_group` | Nhóm và tầng |
| | `sys001_module` | Danh bạ module, bật/tắt |
| | `sys001_permission` | Danh mục quyền, tự đồng bộ từ `module.json` |
| sys002 Cấu hình | `sys002_setting` | Tham số theo hệ thống hoặc công ty |
| sys003 Ngôn ngữ | `sys003_lang` | Ngôn ngữ và định dạng |
| | `sys003_text` | Bản dịch sửa đè |
| sys004 Nhật ký | `sys004_operation_log` | Ai làm gì |
| | `sys004_data_log` | Giá trị trước và sau |
| org001 Tổ chức | `org001_org` | Cây Công ty → Chi nhánh → Bộ phận → Nhóm |
| | `org001_company` | Tên pháp lý, mã số thuế, tiền tệ của công ty |
| | `org001_company_module` | Công ty được dùng module nào |
| iam001 Người dùng | `iam001_user` | Tài khoản |
| | `iam001_user_org` | Thuộc đơn vị nào, đơn vị chính |
| | `iam001_session` | Phiên đăng nhập, đăng xuất từ xa |
| | `iam001_login_his` | Lịch sử đăng nhập, đếm số lần sai |
| | `iam001_password_reset` | Mã đặt lại mật khẩu |
| | `iam001_favorite` | Module yêu thích |
| iam002 Phân quyền | `iam002_role` | Vai trò |
| | `iam002_role_permission` | Vai trò được làm gì |
| | `iam002_user_role` | Ai giữ vai trò nào, ở đơn vị nào |
| iam003 Bảo mật | `iam003_ip_range` | Dải IP nội bộ, proxy, chặn |
| com001 Đánh số | `com001_rule` | Mẫu số |
| | `com001_counter` | Số hiện tại |
| com002 Thông báo | `com002_notification` | Nội dung |
| | `com002_notification_user` | Người nhận, đã đọc |
| fil001 File | `fil001_file` | Thông tin file |
| | `fil001_link` | File thuộc bản ghi nào |
| mdm001 Đơn vị tính | `mdm001_unit`, `mdm001_unit_lang` | Đơn vị tính, bản dịch |
| mdm002 Sản phẩm | `mdm002_category` | Danh mục nhiều cấp |
| | `mdm002_product`, `mdm002_product_lang` | Sản phẩm, bản dịch |

`sys001_migration` và `sys001_seed` do công cụ trong `bin/` tự tạo.

## Quan hệ chính

```mermaid
erDiagram
  org001_org ||--o{ org001_org : "cấp trên"
  org001_org ||--o{ iam001_user_org : ""
  iam001_user ||--o{ iam001_user_org : ""
  iam001_user ||--o{ iam002_user_role : ""
  iam002_role ||--o{ iam002_user_role : ""
  org001_org ||--o{ iam002_user_role : "áp dụng tại"
  iam002_role ||--o{ iam002_role_permission : ""
  sys001_permission ||--o{ iam002_role_permission : ""
  sys001_module ||--o{ sys001_permission : ""
  org001_org ||--o{ mdm002_product : "sở hữu"
  mdm001_unit ||--o{ mdm002_product : ""
  mdm002_category ||--o{ mdm002_product : ""
  fil001_file ||--o{ fil001_link : ""
```

## Tài khoản mẫu (mật khẩu `App6@2026`, chỉ dùng khi phát triển)

| Tài khoản | Vai trò | Thấy sản phẩm | Truy cập |
|---|---|---|---|
| `admin` | Quản trị hệ thống | Tất cả (16) | LAN |
| `manager.a` | Quản lý, toàn công ty A | 8 | Internet |
| `sales.a` | Nhân viên, Kinh doanh Hà Nội, chỉ bản ghi mình tạo | 1 | LAN |
| `viewer.b` | Chỉ xem, toàn công ty B | 8 | LAN |
