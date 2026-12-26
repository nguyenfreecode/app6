# 05. Dịch vụ nền tảng

Module nghiệp vụ **dùng lại** các dịch vụ dưới đây, không tự xây lại.

## Tra cứu: cần gì, dùng gì

| Nhóm | Module | Chức năng | Giai đoạn |
|---|---|---|---|
| `sys` Hệ thống | sys001 | Quản lý module | **Căn bản** |
|  | sys002 | Cấu hình hệ thống | **Căn bản** |
|  | sys003 | Ngôn ngữ | **Căn bản** |
|  | sys004 | Nhật ký | **Căn bản** |
|  | sys005 | Lập lịch tác vụ | Nâng cao |
|  | sys006 | Sao lưu và phục hồi | Nâng cao |
|  | sys007 | Giám sát hệ thống | Nâng cao |
|  | sys008 | Bảo trì hệ thống | Nâng cao |
| `org` Tổ chức | org001 | Cơ cấu tổ chức | **Căn bản** |
| `iam` Người dùng và phân quyền | iam001 | Người dùng | **Căn bản** |
|  | iam002 | Vai trò và phân quyền | **Căn bản** |
|  | iam003 | Bảo mật truy cập | **Căn bản** |
| `com` Dịch vụ chung | com001 | Đánh số | **Căn bản** |
|  | com002 | Thông báo | **Căn bản** |
|  | com003 | Email và hàng đợi gửi | Nâng cao |
|  | com004 | Nhập và xuất dữ liệu | Nâng cao |
|  | com005 | Phê duyệt | Nâng cao |
|  | com006 | Quy trình | Nâng cao |
|  | com007 | Tìm kiếm | Nâng cao |
|  | com008 | Trợ lý AI | Nâng cao |
| `fil` File | fil001 | Lưu trữ file | **Căn bản** |
|  | fil002 | Thư mục | Nâng cao |
|  | fil003 | Chia sẻ file | Nâng cao |
|  | fil004 | Quét virus, kiểm tra file | Nâng cao |
| `mdm` Danh mục dùng chung | mdm001 | Đơn vị tính | **Căn bản** |
|  | mdm002 | Sản phẩm | **Căn bản** |
| `api` Kết nối hệ thống ngoài | api001 | Cổng API | Nâng cao |
|  | api002 | Tích hợp hệ thống ngoài | Nâng cao |
| Core | `app/Core` | Cache, xóa mềm, phân trang, chống ghi đè | **Căn bản** |

Phần thiết kế module nâng cao bên dưới là định hướng, sẽ xem lại khi làm tới.

## Thiết kế từng dịch vụ

### sys005 Lập lịch
- Hệ điều hành chỉ gọi một lệnh mỗi phút: Task Scheduler trên Windows, cron trên Linux. Lịch cụ thể quản lý trong ứng dụng.
- Mỗi tác vụ có khóa chống chạy chồng, thời gian tối đa và lịch sử chạy.

### sys006 Sao lưu và phục hồi
- Sao lưu `app6`, `app6_web` và `storage/files/` trong cùng một bộ, vì database trỏ tới file.
- Dùng `mariadb-dump --single-transaction` với tài khoản chỉ đọc `app6_backup`. Không để mật khẩu trên dòng lệnh, dùng file cấu hình tạm có quyền hạn chế.
- `BACKUP_PATH` nằm ngoài thư mục web, nên ở ổ đĩa hoặc máy khác. Có mã kiểm tra, chính sách giữ bản cũ và cảnh báo khi thất bại.
- Phục hồi: chỉ quản trị viên cấp cao, bật chế độ bảo trì, tự sao lưu hiện trạng trước, xác nhận hai lần. Định kỳ phục hồi thử vào database khác.

### sys007 Giám sát
Dung lượng đĩa, database, thời gian phản hồi, lỗi, hàng đợi email, tác vụ lịch, lần sao lưu cuối. Cảnh báo qua com002. Chạy hoàn toàn nội bộ.

### sys008 Bảo trì
Chế độ bảo trì (quản trị viên vẫn vào được), dọn log, cache, bảng tạm, thùng rác quá hạn. Thời hạn cấu hình được.

### iam003 Bảo mật
Dải IP ở `iam003_ip_range`; chính sách mật khẩu, thời hạn phiên, số lần sai ở `sys002_setting`. Giai đoạn sau: phát hiện bất thường bằng luật: đăng nhập sai liên tục, IP lạ, giờ lạ, xuất dữ liệu lớn. Quy tắc truy cập LAN/Internet ở `docs/03-security.md`.

### com001 Đánh số
Mẫu như `PO-{ORG}-{YYYY}{MM}-{SEQ:5}`, đếm riêng theo công ty hoặc đơn vị, đặt lại theo năm, tháng, ngày. Tăng số trong cùng transaction với chứng từ bằng `INSERT ... ON DUPLICATE KEY UPDATE last_no = last_no + 1`, nên hai người lưu cùng lúc không trùng số.

### com003 Email
- Module chỉ đưa thư vào hàng đợi, không gửi trực tiếp. sys005 gọi bộ gửi mỗi phút, thử lại khi lỗi, có giới hạn số lần.
- `MAIL_MODE=log`: chỉ ghi nhật ký, không gửi. `smtp`: gửi qua SMTP nội bộ hoặc ngoài.
- Người dùng không có email thì quản trị viên đặt lại mật khẩu.

### com004 Nhập và xuất
- CSV và XLSX. Nhập theo ba bước: tải file → kiểm tra và xem trước lỗi từng dòng → xác nhận ghi.
- Ghi qua Service của module nên vẫn áp dụng quyền, phạm vi, đánh số và log.
- Xuất chỉ gồm dữ liệu người dùng được xem. Ô bắt đầu bằng `= + - @` được vô hiệu hóa để tránh chạy công thức. File lớn chạy nền.

### com007 Tìm kiếm
- Module khai báo hook `search`, đưa tiêu đề, nội dung, URL, quyền cần có, `company_id` và `org_id` vào bảng chỉ mục chung.
- Kết quả **luôn** lọc theo quyền và phạm vi của người tìm.
- Dùng FULLTEXT của MariaDB cho tiếng Việt và tiếng Anh. Tiếng Trung không có dấu cách giữa các từ nên dùng thêm `LIKE`.

### com008 Trợ lý AI
| Nhà cung cấp | Dữ liệu đi đâu | Mặc định |
|---|---|---|
| `internal` | Không rời máy chủ | Bật |
| `ollama` | Máy chủ Ollama trong LAN | Tắt |
| `cloud` | Ra Internet | Tắt, quản trị viên cấp cao bật, có cảnh báo và log |

- Engine nội bộ: hỏi đáp theo mẫu câu ánh xạ tới truy vấn đã định nghĩa sẵn; dự báo bằng thống kê (trung bình trượt, san mũ, xu hướng); trích xuất chữ từ DOCX, XLSX, PDF có lớp chữ. **Không phải mô hình ngôn ngữ lớn**: không hiểu câu hỏi tự do bất kỳ và không đọc ảnh chụp.
- Muốn hỏi đáp tự nhiên thì dùng Ollama. Đọc bản scan cần thêm phần mềm OCR cài trên máy chủ.
- AI chỉ lấy dữ liệu qua hook `ai` của module, với quyền và phạm vi của người hỏi. Không cho AI tự viết SQL chạy trực tiếp. AI không tự ghi dữ liệu; người dùng xác nhận.
- Kết quả dự báo và trích xuất luôn ghi rõ là do AI tạo.

### api001 Cổng API
- `/api/v1/{mã module}/{thực thể}`. API key gắn với một người dùng, nên theo đúng quyền, phạm vi và chế độ LAN/Internet của người đó.
- Chỉ lưu bản băm của key, hiển thị key một lần. Có hạn dùng, thu hồi, giới hạn tần suất và log.

### api002 Tích hợp
Danh sách kết nối REST, có thời gian chờ, thử lại, log và ánh xạ dữ liệu. Chỉ gọi tới địa chỉ quản trị viên đã khai báo. Thông tin đăng nhập được mã hóa khi lưu.

### Core: Bộ nhớ đệm
- Cache của Phalcon với adapter Stream, lưu ở `storage/cache/`. Không Redis, Memcached.
- Khóa cache của dữ liệu theo phạm vi phải chứa công ty và quyền, để không lộ dữ liệu giữa các đơn vị.
- Giới hạn: phù hợp một máy chủ. Nếu sau này chạy nhiều máy chủ thì đổi phần triển khai, interface giữ nguyên.

## Hoạt động ngoại tuyến
- Cài thư viện PHP (Composer) và JS/CSS trên máy có Internet, rồi đóng gói cả `vendor/` khi đưa lên máy chủ nội bộ.
- Mỗi tính năng cần Internet phải có chế độ nội bộ thay thế và mặc định tắt.
- Đồng hồ các máy cần đồng bộ qua NTP nội bộ, vì hạn phiên, CAPTCHA và log phụ thuộc thời gian.
