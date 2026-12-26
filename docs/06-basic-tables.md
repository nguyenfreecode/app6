# 06. Bảng của các module căn bản

Định nghĩa đầy đủ nằm trong `migrations/` của từng module. Đây là bản tra nhanh.

| Module | Bảng | Dùng để |
|---|---|---|
| sys001 Module | `sys001_module_group` | Nhóm và tầng |
| | `sys001_module` | Danh bạ module, bật/tắt |
| | `sys001_permission` | Danh mục quyền, tự đồng bộ từ `module.json` |
| sys002 Tổ chức | `sys002_org` | Cây Công ty → Chi nhánh → Bộ phận → Nhóm |
| | `sys002_company` | Tên pháp lý, mã số thuế, tiền tệ của công ty |
| | `sys002_company_module` | Công ty được dùng module nào |
| sys003 Người dùng | `sys003_user` | Tài khoản |
| | `sys003_user_org` | Thuộc đơn vị nào, đơn vị chính |
| | `sys003_session` | Phiên đăng nhập, đăng xuất từ xa |
| | `sys003_login_his` | Lịch sử đăng nhập, đếm số lần sai |
| | `sys003_password_reset` | Mã đặt lại mật khẩu |
| | `sys003_favorite` | Module yêu thích |
| sys004 Phân quyền | `sys004_role` | Vai trò |
| | `sys004_role_permission` | Vai trò được làm gì |
| | `sys004_user_role` | Ai giữ vai trò nào, ở đơn vị nào |
| sys005 Ngôn ngữ | `sys005_lang` | Ngôn ngữ và định dạng |
| | `sys005_text` | Bản dịch sửa đè |
| sys006 Cấu hình | `sys006_setting` | Tham số theo hệ thống hoặc công ty |
| sys007 Nhật ký | `sys007_operation_log` | Ai làm gì |
| | `sys007_data_log` | Giá trị trước và sau |
| sys008 Bảo mật | `sys008_ip_range` | Dải IP nội bộ, proxy, chặn |
| sys009 Đánh số | `sys009_rule` | Mẫu số |
| | `sys009_counter` | Số hiện tại |
| sys010 Thông báo | `sys010_notification` | Nội dung |
| | `sys010_notification_user` | Người nhận, đã đọc |
| fil001 File | `fil001_file` | Thông tin file |
| | `fil001_link` | File thuộc bản ghi nào |
| mdm001 Đơn vị tính | `mdm001_unit`, `mdm001_unit_lang` | Đơn vị tính, bản dịch |
| mdm002 Sản phẩm | `mdm002_category` | Danh mục nhiều cấp |
| | `mdm002_product`, `mdm002_product_lang` | Sản phẩm, bản dịch |

`sys001_migration` và `sys001_seed` do công cụ trong `bin/` tự tạo.

## Quan hệ chính

```mermaid
erDiagram
  sys002_org ||--o{ sys002_org : "cấp trên"
  sys002_org ||--o{ sys003_user_org : ""
  sys003_user ||--o{ sys003_user_org : ""
  sys003_user ||--o{ sys004_user_role : ""
  sys004_role ||--o{ sys004_user_role : ""
  sys002_org ||--o{ sys004_user_role : "áp dụng tại"
  sys004_role ||--o{ sys004_role_permission : ""
  sys001_permission ||--o{ sys004_role_permission : ""
  sys001_module ||--o{ sys001_permission : ""
  sys002_org ||--o{ mdm002_product : "sở hữu"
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
