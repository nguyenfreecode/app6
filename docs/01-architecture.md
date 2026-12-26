# 01. Kiến trúc

## Tầng và chiều phụ thuộc

| Tầng | Được gọi service của |
|---|---|
| core | core |
| shared | core, shared |
| business | core, shared, business |
| public | core |

- Không được phụ thuộc vòng: A cần B thì B không được cần A, kể cả gián tiếp.
- `rpt` được **đọc** bảng của mọi nhóm để tổng hợp, không được ghi. Báo cáo của riêng một module nằm trong module đó.
- `fil` không biết `doc` tồn tại. `doc` dùng `fil` để lưu file.

Xếp tầng cho nhóm mới, dừng ở câu "có" đầu tiên:
1. Khách ngoài Internet truy cập được? → public
2. Thiếu nó thì phần lớn module khác không chạy được? → core
3. Mọi phòng ban đều dùng và không thuộc nghiệp vụ riêng nào? → shared
4. Còn lại → business

## Ranh giới các nhóm tầng core

| Nhóm | Trả lời câu hỏi | Gồm |
|---|---|---|
| `sys` Hệ thống | Phần mềm **tự vận hành** thế nào? | Module, cấu hình, ngôn ngữ, nhật ký, lập lịch, sao lưu, giám sát, bảo trì |
| `org` Tổ chức | Doanh nghiệp **gồm những đơn vị nào**? | Công ty, chi nhánh, bộ phận, nhóm |
| `iam` Người dùng và phân quyền | **Ai** được vào và làm gì, ở đâu? | Người dùng, vai trò, bảo mật truy cập |
| `com` Dịch vụ chung | Người dùng và nghiệp vụ **dùng chung tính năng gì**? | Đánh số, thông báo, email, nhập/xuất, phê duyệt, quy trình, tìm kiếm, AI |
| `fil` File | File **nằm ở đâu**, ai xem được? | Lưu trữ, thư mục, chia sẻ, quét virus |
| `mdm` Danh mục dùng chung | Nhiều nghiệp vụ **tra cứu dữ liệu gì**? | Đơn vị tính, sản phẩm, sau này có đối tác, tiền tệ |

Phân biệt `sys` và `com`: chỉ quản trị viên kỹ thuật quan tâm thì là `sys`; người dùng thấy và dùng hằng ngày thì là `com`.
`com` nằm ở tầng core vì hầu hết module cần đánh số và thông báo.

## Cấu trúc một module

```
app/Modules/Hrm/Hrm001/
├── module.json          Khai báo module
├── Module.php           Đăng ký service, route
├── Contracts/           Interface và DTO cho module khác gọi (phần công khai duy nhất)
├── Controllers/         Nhận request, kiểm tra quyền, gọi service. Không chứa nghiệp vụ
├── Services/            Nghiệp vụ và transaction
├── Models/              Phalcon Model, chỉ ánh xạ bảng của module này
├── Views/               Giao diện .volt
├── Lang/                vi.json, zh-TW.json, en.json
├── migrations/          SQL thay đổi cấu trúc (thư mục chữ thường)
├── Seeds/               Dữ liệu mẫu, {mã}_{NN}_{mô_tả}.sql
└── Tests/
```

Chỉ tạo thư mục khi có nội dung.

## Một mã dùng xuyên suốt

| Nơi dùng | Ví dụ |
|---|---|
| Thư mục | `app/Modules/Hrm/Hrm001/` |
| Namespace | `App6\Modules\Hrm\Hrm001` |
| URL | `/hrm001/employee` |
| Quyền | `hrm001.employee.edit` |
| Khóa ngôn ngữ | `hrm001.employee.full_name` |
| Bảng | `hrm001_employee` |
| Migration | `hrm001_20261226_01_create_employee.sql` |

Thư mục viết hoa đúng như namespace vì Linux phân biệt hoa thường. Một ánh xạ PSR-4 duy nhất `App6\` → `app/` phục vụ mọi module, không đăng ký từng module.

## module.json

```json
{
  "code": "hrm001",
  "version": "1.0.0",
  "requires": ["org001", "iam001"],
  "permissions": {
    "employee": ["view", "create", "edit", "delete", "restore", "export"]
  },
  "hooks": {
    "search": "Services/EmployeeSearch",
    "import": "Services/EmployeeImport"
  }
}
```

Hành động chuẩn: `view`, `create`, `edit`, `delete`, `restore`, `approve`, `import`, `export`.

## Hooks: để dịch vụ hệ thống dùng được dữ liệu nghiệp vụ

Tầng core không được phụ thuộc tầng business. Vì vậy `com007` Tìm kiếm không gọi `hrm001`, mà `hrm001` **tự khai báo** class phục vụ tìm kiếm trong `hooks`. Class đó triển khai interface đặt ở `app/Core/Contracts/`.

| Hook | Dịch vụ sử dụng |
|---|---|
| `search` | com007 Tìm kiếm |
| `import`, `export` | com004 Nhập và xuất |
| `jobs` | sys005 Lập lịch |
| `health` | sys007 Giám sát |
| `ai` | com008 Trợ lý AI |
| `api` | api001 Cổng API |

Giá trị là đường dẫn class trong module, không có `.php`. Danh sách hook được tạo sẵn trong cache, không quét thư mục khi chạy.

## Dịch vụ nền trong Core

Log, cache, đa ngôn ngữ, xác thực và phân quyền được gần như mọi module dùng. Interface của chúng đặt ở `app/Core/Contracts/`, phần triển khai ở sys003, iam001, iam002, sys004. Riêng cache nằm hẳn trong Core. Module không cần khai báo các dịch vụ này trong `requires`, nhờ đó tránh phụ thuộc vòng giữa các module nền tảng.

## Gọi module khác

```php
use App6\Modules\Hrm\Hrm001\Contracts\EmployeeLookup;

$employee = $this->di->get(EmployeeLookup::class)->findById($id);
```

Không dùng `Models`, `Services`, `Controllers` của module khác. `bin/check-naming.php` sẽ báo lỗi.
Khi cần ghi ở nhiều module trong một thao tác, service gọi đầu tiên mở transaction, các service sau dùng chung kết nối đó.

## Giữ tốc độ khi có hàng ngàn module

- Mỗi request chỉ nạp `Core` và module được gọi. Không quét thư mục `app/Modules` khi chạy.
- Danh bạ module, route và menu được tạo sẵn thành file PHP trong `storage/cache/`, làm mới khi chạy migrate hoặc bật/tắt module.
- Menu chỉ hiển thị nhóm và module người dùng có quyền.
- Bảng danh sách phân trang ở máy chủ, mặc định 10 dòng.

## Database

- `app6`: mọi nhóm trừ web. `app6_web`: nhóm web.
- Model lấy tên database từ cấu hình theo nhóm (`setSchema()`), để sau này tách một nhóm sang database riêng mà không đổi tên bảng.
