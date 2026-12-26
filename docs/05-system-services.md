# 05. Dịch vụ hệ thống

Module nghiệp vụ **dùng lại** các dịch vụ dưới đây, không tự xây lại.

## Tra cứu: cần gì, dùng gì

| Nhu cầu | Module | Giai đoạn |
|---|---|---|
| Bật/tắt module, danh mục quyền | sys001 | Căn bản |
| Công ty, chi nhánh, bộ phận, nhóm | sys002 | Căn bản |
| Đăng nhập, người dùng, phiên, CAPTCHA | sys003 | Căn bản |
| Vai trò, quyền, phạm vi dữ liệu | sys004 | Căn bản |
| Đa ngôn ngữ, định dạng ngày/số | sys005 | Căn bản |
| Tham số cấu hình | sys006 | Căn bản |
| Nhật ký thao tác, thay đổi dữ liệu | sys007 | Căn bản |
| Dải IP nội bộ | sys008 | Căn bản |
| Đánh số chứng từ | sys009 | Căn bản |
| Thông báo | sys010 | Căn bản |
| Lưu file, đính kèm | fil001 | Căn bản |
| Cache, xóa mềm, phân trang, chống ghi đè | `app/Core` | Căn bản |
| Lập lịch / Email / Sao lưu | sys011 / sys012 / sys013 | Nâng cao |
| Nhập và xuất / Phê duyệt / Quy trình | sys014 / sys015 / sys016 | Nâng cao |
| Tìm kiếm / Giám sát / Bảo trì | sys017 / sys018 / sys019 | Nâng cao |
| API / Tích hợp / AI | sys020 / sys021 / sys022 | Nâng cao |
| Thư mục / Chia sẻ / Quét virus | fil002 / fil003 / fil004 | Nâng cao |

Phần thiết kế module nâng cao bên dưới là định hướng, sẽ xem lại khi làm tới.

## Thiết kế từng dịch vụ

### sys009 Đánh số
Mẫu như `PO-{ORG}-{YYYY}{MM}-{SEQ:5}`, đếm riêng theo công ty hoặc đơn vị, đặt lại theo năm, tháng, ngày. Tăng số trong cùng transaction với chứng từ bằng `INSERT ... ON DUPLICATE KEY UPDATE last_no = last_no + 1`, nên hai người lưu cùng lúc không trùng số.

### sys014 Nhập và xuất
- CSV và XLSX. Nhập theo ba bước: tải file → kiểm tra và xem trước lỗi từng dòng → xác nhận ghi.
- Ghi qua Service của module nên vẫn áp dụng quyền, phạm vi, đánh số và log.
- Xuất chỉ gồm dữ liệu người dùng được xem. Ô bắt đầu bằng `= + - @` được vô hiệu hóa để tránh chạy công thức. File lớn chạy nền.

### sys012 Email
- Module chỉ đưa thư vào hàng đợi, không gửi trực tiếp. sys011 gọi bộ gửi mỗi phút, thử lại khi lỗi, có giới hạn số lần.
- `MAIL_MODE=log`: chỉ ghi nhật ký, không gửi. `smtp`: gửi qua SMTP nội bộ hoặc ngoài.
- Người dùng không có email thì quản trị viên đặt lại mật khẩu.

### sys013 Sao lưu và phục hồi
- Sao lưu `app6`, `app6_web` và `storage/files/` trong cùng một bộ, vì database trỏ tới file.
- Dùng `mariadb-dump --single-transaction` với tài khoản chỉ đọc `app6_backup`. Không để mật khẩu trên dòng lệnh, dùng file cấu hình tạm có quyền hạn chế.
- `BACKUP_PATH` nằm ngoài thư mục web, nên ở ổ đĩa hoặc máy khác. Có mã kiểm tra, chính sách giữ bản cũ và cảnh báo khi thất bại.
- Phục hồi: chỉ quản trị viên cấp cao, bật chế độ bảo trì, tự sao lưu hiện trạng trước, xác nhận hai lần. Định kỳ phục hồi thử vào database khác.

### sys018 Giám sát
Dung lượng đĩa, database, thời gian phản hồi, lỗi, hàng đợi email, tác vụ lịch, lần sao lưu cuối. Cảnh báo qua sys010. Chạy hoàn toàn nội bộ.

### sys017 Tìm kiếm
- Module khai báo hook `search`, đưa tiêu đề, nội dung, URL, quyền cần có, `company_id` và `org_id` vào bảng chỉ mục chung.
- Kết quả **luôn** lọc theo quyền và phạm vi của người tìm.
- Dùng FULLTEXT của MariaDB cho tiếng Việt và tiếng Anh. Tiếng Trung không có dấu cách giữa các từ nên dùng thêm `LIKE`.

### Core: Bộ nhớ đệm
- Cache của Phalcon với adapter Stream, lưu ở `storage/cache/`. Không Redis, Memcached.
- Khóa cache của dữ liệu theo phạm vi phải chứa công ty và quyền, để không lộ dữ liệu giữa các đơn vị.
- Giới hạn: phù hợp một máy chủ. Nếu sau này chạy nhiều máy chủ thì đổi phần triển khai, interface giữ nguyên.

### sys022 Trợ lý AI
| Nhà cung cấp | Dữ liệu đi đâu | Mặc định |
|---|---|---|
| `internal` | Không rời máy chủ | Bật |
| `ollama` | Máy chủ Ollama trong LAN | Tắt |
| `cloud` | Ra Internet | Tắt, quản trị viên cấp cao bật, có cảnh báo và log |

- Engine nội bộ: hỏi đáp theo mẫu câu ánh xạ tới truy vấn đã định nghĩa sẵn; dự báo bằng thống kê (trung bình trượt, san mũ, xu hướng); trích xuất chữ từ DOCX, XLSX, PDF có lớp chữ. **Không phải mô hình ngôn ngữ lớn**: không hiểu câu hỏi tự do bất kỳ và không đọc ảnh chụp.
- Muốn hỏi đáp tự nhiên thì dùng Ollama. Đọc bản scan cần thêm phần mềm OCR cài trên máy chủ.
- AI chỉ lấy dữ liệu qua hook `ai` của module, với quyền và phạm vi của người hỏi. Không cho AI tự viết SQL chạy trực tiếp. AI không tự ghi dữ liệu; người dùng xác nhận.
- Kết quả dự báo và trích xuất luôn ghi rõ là do AI tạo.

### sys021 Tích hợp
Danh sách kết nối REST, có thời gian chờ, thử lại, log và ánh xạ dữ liệu. Chỉ gọi tới địa chỉ quản trị viên đã khai báo. Thông tin đăng nhập được mã hóa khi lưu.

### sys020 Cổng API
- `/api/v1/{mã module}/{thực thể}`. API key gắn với một người dùng, nên theo đúng quyền, phạm vi và chế độ LAN/Internet của người đó.
- Chỉ lưu bản băm của key, hiển thị key một lần. Có hạn dùng, thu hồi, giới hạn tần suất và log.

### sys011 Lập lịch
- Hệ điều hành chỉ gọi một lệnh mỗi phút: Task Scheduler trên Windows, cron trên Linux. Lịch cụ thể quản lý trong ứng dụng.
- Mỗi tác vụ có khóa chống chạy chồng, thời gian tối đa và lịch sử chạy.

### sys008 Bảo mật
Dải IP ở `sys008_ip_range`; chính sách mật khẩu, thời hạn phiên, số lần sai ở `sys006_setting`. Giai đoạn sau: phát hiện bất thường bằng luật: đăng nhập sai liên tục, IP lạ, giờ lạ, xuất dữ liệu lớn. Quy tắc truy cập LAN/Internet ở `docs/03-security.md`.

### sys019 Bảo trì
Chế độ bảo trì (quản trị viên vẫn vào được), dọn log, cache, bảng tạm, thùng rác quá hạn. Thời hạn cấu hình được.

## Hoạt động ngoại tuyến
- Cài thư viện PHP (Composer) và JS/CSS trên máy có Internet, rồi đóng gói cả `vendor/` khi đưa lên máy chủ nội bộ.
- Mỗi tính năng cần Internet phải có chế độ nội bộ thay thế và mặc định tắt.
- Đồng hồ các máy cần đồng bộ qua NTP nội bộ, vì hạn phiên, CAPTCHA và log phụ thuộc thời gian.
