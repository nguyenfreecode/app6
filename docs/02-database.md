# 02. Chuẩn database

## Tên bảng: `{mã module}_{thực thể}[_{hậu tố}]`

Mẫu bắt buộc: `^[a-z]{3}[0-9]{3}_[a-z][a-z0-9]*(_[a-z0-9]+)*$`, tối đa 40 ký tự.
Chữ thường, tiếng Anh, số ít. Không đưa tên công ty hoặc chi nhánh vào tên bảng.

| Loại bảng | Hậu tố | Ví dụ |
|---|---|---|
| Chính | | `pur003_order` |
| Chi tiết | `_item` | `pur003_order_item` |
| Nối nhiều-nhiều | `{a}_{b}` | `iam001_user_org` |
| Bản dịch | `_lang` | `mdm002_product_lang` |
| Lịch sử nghiệp vụ | `_his` | `hrm001_contract_his` |
| Cấu hình | `_config` | `hrm001_config` |
| Tạm, import | `_tmp` | `inv002_stock_tmp` |
| View | `_view` | `inv002_stock_view` |

Log thao tác và log thay đổi dữ liệu nằm ở `sys004`. Module không tự tạo bảng log.

## Tên cột

| Đối tượng | Quy tắc | Ví dụ |
|---|---|---|
| Khóa chính | `id BIGINT UNSIGNED AUTO_INCREMENT` | `id` |
| Khóa ngoại | `{thực thể}_id`, thêm vai trò nếu cần | `product_id`, `approver_user_id` |
| Mã nghiệp vụ | `code` hoặc `{loại}_no` | `order_no` |
| Có/không | `is_` | `is_active` |
| Ngày / thời điểm | `_date` (DATE) / `_at` (DATETIME) | `order_date`, `approved_at` |
| Tiền, số lượng | DECIMAL, không dùng FLOAT/DOUBLE | `amount DECIMAL(18,4)` |
| Unique / index | `uk_` / `ix_` + cột | `uk_code`, `ix_status` |
| Ràng buộc FK | `fk_{bảng}_{cột}`, tối đa 64 ký tự | `fk_pur003_order_item_order_id` |

## Cột chuẩn cho bảng nghiệp vụ chính

Chép từ `database/templates/table.sql`.

- `company_id`: công ty sở hữu, dùng cho mã không trùng và lọc nhanh.
- `org_id`: đơn vị sở hữu, ở **bất kỳ cấp nào** (công ty, chi nhánh, bộ phận hoặc nhóm). Cả hai trỏ về `org001_org`. Service bảo đảm `org_id` thuộc `company_id`.
- Không tạo riêng `branch_id`, `department_id`, `group_id`: cây tổ chức đã cho biết cấp trên. Khi chuyển một bộ phận sang chi nhánh khác, không phải sửa dữ liệu nghiệp vụ.
- `row_version`: chống ghi đè khi hai người cùng sửa. Lệnh sửa có `WHERE id = ? AND row_version = ?` và tăng thêm 1; không có dòng nào được sửa thì báo dữ liệu đã thay đổi.
- Dữ liệu dùng chung mọi công ty (ví dụ `mdm001_unit`) không có hai cột phạm vi.
- `created_at/by`, `updated_at/by`, `deleted_at/by`. Các cột `_by` lưu id người dùng, **không tạo khóa ngoại**.
- Bảng chi tiết, bảng nối và bảng dịch theo bảng cha, không cần cột phạm vi.

## Xóa mềm và mã không trùng

`UNIQUE (company_id, code)` sẽ chặn việc tạo lại một mã đã xóa mềm. Vì vậy dùng cột `is_live` tự tính:

```sql
is_live TINYINT GENERATED ALWAYS AS (IF(deleted_at IS NULL, 1, NULL)) VIRTUAL,
UNIQUE KEY uk_code (company_id, code, is_live)
```

- Bản ghi đang dùng không được trùng mã. Bản ghi trong thùng rác không giữ chỗ mã.
- NULL không được tính là trùng. Nếu cột trong khóa được phép NULL (ví dụ `company_id` của vai trò dùng chung) thì thêm cột tự tính `company_key = IFNULL(company_id, 0)` và dùng nó trong khóa.
- Khi khôi phục, nếu mã đã được dùng lại thì báo lỗi rõ ràng cho người dùng.
- Model phải bỏ qua cột này khi ghi: `$this->skipAttributes(['is_live'])`, tương tự với `company_key`, `parent_key`.

## Khóa ngoại và quyền đọc/ghi

- Khóa ngoại: trong cùng module, hoặc sang tầng core (sys, org, iam, com, fil, mdm).
- Ghi: chỉ bảng của module mình. Đọc trực tiếp: bảng của mình và tầng core (sys, org, iam, com, fil, mdm). Riêng `rpt` đọc được mọi nhóm.
- Nhóm `web` không tạo khóa ngoại sang database khác, chỉ lưu id.

## Migration

- Đặt ở `migrations/` của module, tên `{mã}_{YYYYMMDD}_{NN}_{mô_tả}.sql`.
- Chạy theo ngày, số thứ tự, rồi thứ tự nhóm và mã module.
- Lệnh DDL của MariaDB không rollback được. Mỗi file nên chỉ làm một việc.
- Không viết `app6.` hay `app6_web.`. Khi cần tên database (ví dụ tạo view cho web), viết `{{db.main}}` hoặc `{{db.web}}`.
- Không dùng `DELIMITER`. Nghiệp vụ nằm ở PHP, không dùng stored procedure. Trigger chỉ dùng để khóa bảng nhật ký `sys004`.

## Dữ liệu mẫu

- Đặt ở `Seeds/`, tên `{mã}_{NN}_{mô_tả}.sql`, chạy bằng `php bin/seed.php` theo thứ tự phụ thuộc trong `requires`.
- Mỗi file chỉ nạp một lần, ghi nhận trong `sys001_seed`. Chỉ chạy khi `APP_ENV=dev`.
- Tra bản ghi theo mã, không viết cứng id. Không dùng dữ liệu cá nhân thật.
- Dữ liệu bắt buộc để hệ thống chạy (ví dụ danh sách ngôn ngữ) thuộc migration, không thuộc Seeds.

## File đính kèm

Bảng nối chung `fil001_link` (`file_id`, `module_code`, `entity`, `record_id`), chỉ ghi qua service của `fil001`.
