# app6 – Hệ sinh thái ứng dụng doanh nghiệp

Modular Monolith, thiết kế để phát triển tới hàng ngàn module, chia theo nhóm và tầng.
Trả lời, viết tài liệu và chú thích code bằng **tiếng Việt**. Tên bảng, cột, class, biến dùng **tiếng Anh**.

## Công nghệ (không tự ý đổi hoặc thêm framework)
- PHP 8.5, Phalcon 5.23 (extension C), MariaDB 10.11, AdminLTE 4.10.5 (Bootstrap 5)
- Dev: Windows + XAMPP. Chạy thật: Linux. Code phải chạy đúng trên cả hai.
- Chạy trong mạng nội bộ, không bắt buộc Internet: không CDN, không Redis/Memcached, CAPTCHA tạo bằng GD, cache bằng file. AI mặc định dùng engine nội bộ; kết nối ra ngoài chỉ khi quản trị viên bật. Mọi thư viện JS/CSS nằm trong `public/assets/vendor/`.

## Lệnh
- `php bin/check-naming.php` kiểm tra đặt tên và ranh giới module. **Phải đạt trước khi báo xong việc.**
- `php bin/migrate.php --status` xem migration chưa chạy
- `php bin/migrate.php` chạy migration và đồng bộ danh bạ module, quyền
- `php bin/reset.php --yes` xóa sạch bảng để cài lại từ đầu, chỉ khi `APP_ENV=dev`. **Luôn hỏi người dùng trước.**
- `php bin/seed.php` nạp dữ liệu mẫu chưa nạp (chỉ chạy khi `APP_ENV=dev`)

## Bốn tầng, 20 nhóm (nguồn chính: `config/module-groups.csv`)
| Tầng | Nhóm |
|---|---|
| core | sys Hệ thống, org Tổ chức, iam Người dùng và phân quyền, com Dịch vụ chung, fil File, mdm Danh mục dùng chung |
| shared | doc Tài liệu, rpt Báo cáo, api Kết nối ngoài |
| business | hrm, crm, sal, pur, inv, mfg, qms, eam, fin, prj |
| public | web (database riêng `app6_web`) |

Chọn nhóm cho module mới theo bảng "Ranh giới các nhóm" trong `docs/01-architecture.md`.

## Quy tắc bắt buộc
1. Mã module = nhóm 3 chữ + 3 số (`hrm001`). Phải có trong `config/module-registry.csv` TRƯỚC khi viết code. Không đổi, không tái sử dụng mã. Thêm nhóm mới phải hỏi người dùng.
2. Tên bảng `{mã module}_{thực thể}`: chữ thường, số ít, tối đa 40 ký tự.
3. Module chỉ GHI vào bảng của chính nó. Cần dữ liệu module khác thì gọi interface trong `Contracts/` của module đó và khai báo ở `requires` trong `module.json`.
4. Khóa ngoại sang module khác chỉ được trỏ về tầng core (sys, org, iam, com, fil, mdm).
5. Không viết cứng tên database trong SQL hoặc PHP.
6. Thư mục và tên file PHP khớp chính xác hoa thường với namespace (`app/Modules/Hrm/Hrm001`), nếu không sẽ lỗi trên Linux.
7. Mọi truy vấn nghiệp vụ phải lọc theo phạm vi dữ liệu và bỏ bản ghi đã xóa mềm, thực hiện ở lớp nền trong `app/Core`, không viết lại ở từng module.
8. Quyền luôn kiểm tra ở backend. Ẩn nút trên giao diện không thay cho kiểm tra quyền.
9. Không sửa migration đã chạy. Tạo migration mới.
10. File đính kèm luôn đi qua `fil001`. Module không tự tạo bảng đính kèm hoặc tự ghi file.
11. Module nghiệp vụ dùng lại dịch vụ hệ thống (email, thông báo, đánh số, nhập/xuất, tìm kiếm, lịch, cache, AI...), không tự xây lại. Tra bảng trong `docs/05-system-services.md`.
12. **Hiện chỉ làm module có `phase` = `basic`** trong danh bạ. Không tự làm module `advanced` khi người dùng chưa yêu cầu.
13. Mỗi module có đủ migration tạo bảng và dữ liệu mẫu trong `Seeds/`. Dữ liệu mẫu có ít nhất 2 công ty để thử phạm vi dữ liệu.

## Tài liệu, đọc khi cần
- Kiến trúc, cấu trúc module, gọi giữa các module: `docs/01-architecture.md`
- Chuẩn database đầy đủ: `docs/02-database.md`
- Bảo mật, phân quyền, website công khai: `docs/03-security.md`
- Lộ trình và phạm vi module hệ thống: `docs/04-roadmap.md`
- **Bảng của 13 module căn bản, tài khoản mẫu: `docs/06-basic-tables.md`**
- Dịch vụ hệ thống, truy cập LAN/Internet, AI, sao lưu: `docs/05-system-services.md`
- Đặc tả từng module: `docs/modules/{mã}.md`

## Cách làm việc
- Module mới: dùng skill `/new-module`. Viết đặc tả và chờ người dùng duyệt rồi mới code.
- Làm từng module một, theo thứ tự lộ trình. Không tự mở rộng phạm vi.
- Báo cáo đúng thực tế: phần nào đã chạy thử, phần nào chưa.
