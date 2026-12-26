# 03. Bảo mật và phân quyền

## Phân quyền

| Câu hỏi | Bảng |
|---|---|
| Được **làm gì**? | `sys004_role_permission` (vai trò có những quyền nào) |
| **Ở đâu**? | `sys004_user_role` (vai trò áp dụng tại đơn vị nào, `data_scope` nào) |
| Module có được dùng không? | `sys001_module.is_enabled` và `sys002_company_module` |

- Quyền dạng `{module}.{thực thể}.{hành động}`. Mặc định là từ chối. Không có quyền "cấm", chỉ có cấp hoặc không cấp.
- Một người có nhiều vai trò, mỗi vai trò tại một đơn vị khác nhau. Quyền và phạm vi phải lấy từ **cùng một dòng gán**: quản lý ở công ty A và chỉ xem ở công ty B thì không được sửa ở B.
- `data_scope`: `own` (bản ghi mình tạo, trong đơn vị và cấp dưới), `unit` (đúng đơn vị), `tree` (đơn vị và mọi cấp dưới).
- `is_super` bỏ qua kiểm tra quyền và phạm vi. Chỉ dành cho quản trị hệ thống, mọi thao tác vẫn ghi log.
- Lấy, sửa, xóa theo id cũng phải lọc phạm vi. Đổi id trên URL không được xem dữ liệu đơn vị khác.
- Không cho người dùng cấp vai trò có quyền hoặc phạm vi rộng hơn chính mình.

Điều kiện lọc chuẩn, viết một lần trong `app/Core` (đã chạy thử với dữ liệu mẫu):

```sql
SELECT p.id, p.code, p.name
FROM mdm002_product p
JOIN sys002_org po ON po.id = p.org_id
WHERE p.deleted_at IS NULL
  AND EXISTS (
    SELECT 1
    FROM sys004_user_role ur
    JOIN sys004_role r ON r.id = ur.role_id AND r.is_active = 1 AND r.deleted_at IS NULL
    JOIN sys004_role_permission rp ON rp.role_id = r.id AND rp.permission_code = 'mdm002.product.view'
    JOIN sys002_org uo ON uo.id = ur.org_id AND uo.is_active = 1 AND uo.deleted_at IS NULL
    WHERE ur.user_id = @user_id
      AND (ur.valid_from IS NULL OR ur.valid_from <= CURDATE())
      AND (ur.valid_to IS NULL OR ur.valid_to >= CURDATE())
      AND CASE ur.data_scope
            WHEN 'unit' THEN p.org_id = ur.org_id
            WHEN 'tree' THEN po.path LIKE CONCAT(uo.path, '%')
            WHEN 'own'  THEN p.created_by = @user_id AND po.path LIKE CONCAT(uo.path, '%')
          END)
```

Kết quả đúng với dữ liệu mẫu: `manager.a` 8 sản phẩm, `sales.a` 1, `viewer.b` 8 (của công ty B). Dùng làm bài kiểm thử cho Core.

## Truy cập nội bộ (LAN) hoặc Internet theo người dùng và vai trò

- Vai trò có `access_mode`: `lan` (mặc định) hoặc `online`.
- Người dùng có `access_mode`: `inherit` (mặc định), `lan` hoặc `online`.
- Cách tính: người dùng đặt `lan` hoặc `online` thì theo người dùng. Nếu `inherit` thì được `online` khi có ít nhất một vai trò đang hiệu lực cho phép `online`, ngược lại là `lan`.
- `lan`: chỉ truy cập từ các dải IP nội bộ khai báo ở `sys008`. `online`: truy cập từ mọi nơi.
- Kiểm tra **ở mọi request**, không chỉ lúc đăng nhập, và áp dụng cả cho API.
- Lấy IP từ `REMOTE_ADDR`. Chỉ tin `X-Forwarded-For` khi request đến từ proxy đã khai báo, nếu không người ngoài có thể giả IP nội bộ.
- Ghi log mọi lần bị từ chối.
- API chỉ có khi làm `sys020`.

## Yêu cầu chung
- CAPTCHA tạo nội bộ bằng GD, dùng một lần, hết hạn sau vài phút.
- Mật khẩu: `password_hash()`. Phiên: đổi session id sau đăng nhập, cookie HttpOnly, SameSite, Secure khi có HTTPS.
- Mọi form và request thay đổi dữ liệu có mã CSRF.
- SQL luôn dùng tham số ràng buộc. Volt luôn bật tự động escape.
- `.env` không đưa lên git và không truy cập được từ trình duyệt.
- Không ghi mật khẩu, token vào log.
- Bảng log của `sys007` có trigger chặn sửa, và chặn xóa dòng dưới 90 ngày. Trigger chống sửa nhầm và sửa từ ứng dụng, không chống được người có tài khoản quản trị MariaDB.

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
