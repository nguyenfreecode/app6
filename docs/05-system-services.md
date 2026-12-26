# 05. Dịch vụ hệ thống

Module nghiệp vụ **dùng lại** các dịch vụ dưới đây, không tự xây lại.

## Tra cứu: cần gì, dùng gì

| Nhu cầu | Module |
|---|---|
| Nhiều công ty, chi nhánh, bộ phận, nhóm | sys002 |
| Đăng nhập, người dùng, CAPTCHA | sys003 |
| Vai trò, quyền (RBAC), phạm vi tổ chức | sys004 |
| Đa ngôn ngữ, định dạng ngày/số/tiền | sys001 |
| Nhật ký thao tác, nhật ký thay đổi dữ liệu | sys005 |
| Quy trình / Phê duyệt | sys006 / sys007 |
| Thông báo | sys008 |
| Đánh số chứng từ | sys009 |
| Bật/tắt module | sys010 |
| Nhập và xuất dữ liệu | sys011 |
| Email và hàng đợi gửi | sys012 |
| Sao lưu và phục hồi | sys013 |
| Giám sát hệ thống | sys014 |
| Tìm kiếm tập trung | sys015 |
| Bộ nhớ đệm | sys016 |
| Trợ lý AI | sys017 |
| Gọi ra hệ thống ngoài qua REST | sys018 |
| Hệ thống ngoài gọi vào (API) | sys019 |
| Lập lịch tác vụ | sys020 |
| Chính sách bảo mật, phát hiện bất thường | sys021 |
| Bảo trì hệ thống | sys022 |
| File / Thư mục / Chia sẻ / Quét virus | fil001 đến fil004 |
| Văn bản, công văn, quy trình tài liệu | nhóm `doc` |
| Xóa mềm, khôi phục, phạm vi dữ liệu, phân trang | `app/Core` |

## Thiết kế từng dịch vụ

### sys009 Đánh số
Tiền tố, hậu tố, độ dài, ngày/tháng/năm, phạm vi theo công ty hoặc đơn vị. Cấp số trong transaction và khóa dòng đếm (`SELECT ... FOR UPDATE`) để hai người lưu cùng lúc không trùng số.

### sys011 Nhập và xuất
- CSV và XLSX. Nhập theo ba bước: tải file → kiểm tra và xem trước lỗi từng dòng → xác nhận ghi.
- Ghi qua Service của module nên vẫn áp dụng quyền, phạm vi, đánh số và log.
- Xuất chỉ gồm dữ liệu người dùng được xem. Ô bắt đầu bằng `= + - @` được vô hiệu hóa để tránh chạy công thức. File lớn chạy nền.

### sys012 Email
- Module chỉ đưa thư vào hàng đợi, không gửi trực tiếp. sys020 gọi bộ gửi mỗi phút, thử lại khi lỗi, có giới hạn số lần.
- `MAIL_MODE=log`: chỉ ghi nhật ký, không gửi. `smtp`: gửi qua SMTP nội bộ hoặc ngoài.
- Người dùng không có email thì quản trị viên đặt lại mật khẩu.

### sys013 Sao lưu và phục hồi
- Sao lưu `app6`, `app6_web` và `storage/files/` trong cùng một bộ, vì database trỏ tới file.
- Dùng `mariadb-dump --single-transaction` với tài khoản chỉ đọc `app6_backup`. Không để mật khẩu trên dòng lệnh, dùng file cấu hình tạm có quyền hạn chế.
- `BACKUP_PATH` nằm ngoài thư mục web, nên ở ổ đĩa hoặc máy khác. Có mã kiểm tra, chính sách giữ bản cũ và cảnh báo khi thất bại.
- Phục hồi: chỉ quản trị viên cấp cao, bật chế độ bảo trì, tự sao lưu hiện trạng trước, xác nhận hai lần. Định kỳ phục hồi thử vào database khác.

### sys014 Giám sát
Dung lượng đĩa, database, thời gian phản hồi, lỗi, hàng đợi email, tác vụ lịch, lần sao lưu cuối. Cảnh báo qua sys008. Chạy hoàn toàn nội bộ.

### sys015 Tìm kiếm
- Module khai báo hook `search`, đưa tiêu đề, nội dung, URL, quyền cần có và bốn cột phạm vi vào bảng chỉ mục chung.
- Kết quả **luôn** lọc theo quyền và phạm vi của người tìm.
- Dùng FULLTEXT của MariaDB cho tiếng Việt và tiếng Anh. Tiếng Trung không có dấu cách giữa các từ nên dùng thêm `LIKE`.

### sys016 Bộ nhớ đệm
- Cache của Phalcon với adapter Stream, lưu ở `storage/cache/`. Không Redis, Memcached.
- Khóa cache của dữ liệu theo phạm vi phải chứa công ty và quyền, để không lộ dữ liệu giữa các đơn vị.
- Giới hạn: phù hợp một máy chủ. Nếu sau này chạy nhiều máy chủ thì đổi phần triển khai, interface giữ nguyên.

### sys017 Trợ lý AI
| Nhà cung cấp | Dữ liệu đi đâu | Mặc định |
|---|---|---|
| `internal` | Không rời máy chủ | Bật |
| `ollama` | Máy chủ Ollama trong LAN | Tắt |
| `cloud` | Ra Internet | Tắt, quản trị viên cấp cao bật, có cảnh báo và log |

- Engine nội bộ: hỏi đáp theo mẫu câu ánh xạ tới truy vấn đã định nghĩa sẵn; dự báo bằng thống kê (trung bình trượt, san mũ, xu hướng); trích xuất chữ từ DOCX, XLSX, PDF có lớp chữ. **Không phải mô hình ngôn ngữ lớn**: không hiểu câu hỏi tự do bất kỳ và không đọc ảnh chụp.
- Muốn hỏi đáp tự nhiên thì dùng Ollama. Đọc bản scan cần thêm phần mềm OCR cài trên máy chủ.
- AI chỉ lấy dữ liệu qua hook `ai` của module, với quyền và phạm vi của người hỏi. Không cho AI tự viết SQL chạy trực tiếp. AI không tự ghi dữ liệu; người dùng xác nhận.
- Kết quả dự báo và trích xuất luôn ghi rõ là do AI tạo.

### sys018 Tích hợp
Danh sách kết nối REST, có thời gian chờ, thử lại, log và ánh xạ dữ liệu. Chỉ gọi tới địa chỉ quản trị viên đã khai báo. Thông tin đăng nhập được mã hóa khi lưu.

### sys019 Cổng API
- `/api/v1/{mã module}/{thực thể}`. API key gắn với một người dùng, nên theo đúng quyền, phạm vi và chế độ LAN/Internet của người đó.
- Chỉ lưu bản băm của key, hiển thị key một lần. Có hạn dùng, thu hồi, giới hạn tần suất và log.

### sys020 Lập lịch
- Hệ điều hành chỉ gọi một lệnh mỗi phút: Task Scheduler trên Windows, cron trên Linux. Lịch cụ thể quản lý trong ứng dụng.
- Mỗi tác vụ có khóa chống chạy chồng, thời gian tối đa và lịch sử chạy.

### sys021 Bảo mật
Dải IP nội bộ, chính sách mật khẩu, thời hạn phiên, khóa tạm khi sai nhiều lần. Phát hiện bất thường bằng luật: đăng nhập sai liên tục, IP lạ, giờ lạ, xuất dữ liệu lớn. Quy tắc truy cập LAN/Internet ở `docs/03-security.md`.

### sys022 Bảo trì
Chế độ bảo trì (quản trị viên vẫn vào được), dọn log, cache, bảng tạm, thùng rác quá hạn. Thời hạn cấu hình được.

## Hoạt động ngoại tuyến
- Cài thư viện PHP (Composer) và JS/CSS trên máy có Internet, rồi đóng gói cả `vendor/` khi đưa lên máy chủ nội bộ.
- Mỗi tính năng cần Internet phải có chế độ nội bộ thay thế và mặc định tắt.
- Đồng hồ các máy cần đồng bộ qua NTP nội bộ, vì hạn phiên, CAPTCHA và log phụ thuộc thời gian.
