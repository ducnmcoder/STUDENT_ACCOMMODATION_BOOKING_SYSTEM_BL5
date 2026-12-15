# Cấu hình thanh toán payOS

1. Chạy `sql/004_payos_compensation.sql` sau `sql/003_incident_compensation.sql` trên cơ sở dữ liệu cần dùng. Migration 004 đã được áp dụng cho SQL Server `localhost` trong workspace này.
2. Điền `ClientId`, `ApiKey`, `ChecksumKey` vào `STUDENT_ACCOMMODATION_BOOKING_SYSTEM/appsettings.Development.local.json`. Tệp này đã được Git bỏ qua và không được đưa vào bản publish.
3. Đặt `PublicBaseUrl` trùng URL ứng dụng trong Visual Studio. Mẫu đang là `https://localhost:7232` (profile HTTPS). Profile HTTP dùng `http://localhost:5118`; IIS Express của dự án dùng `https://localhost:44370`.
4. Khởi động lại ứng dụng. Cơ sở vật chất mở tab **Sự cố thiết bị**, bấm **Định giá** sau khi Admin xác nhận lỗi do sinh viên. Sinh viên bấm **Đền bù qua payOS** để xem QR đúng số tiền.

Trên localhost, payOS không thể gọi webhook vào máy. Trang thanh toán kiểm tra trạng thái bằng API payOS mỗi 10 giây; tác vụ nền cũng đối soát các đơn chờ mỗi phút. Nếu quét QR trên điện thoại, đường dẫn quay về `localhost` sẽ không mở được trên điện thoại, nhưng giao dịch vẫn được ứng dụng trên máy tính đối soát qua API. Điểm uy tín chỉ được tính lại sau khi API payOS trả trạng thái **PAID**. Khi triển khai ra HTTPS công khai, cấu hình webhook của kênh thanh toán tới `https://<domain>/api/payos/webhook`; máy chủ xác minh chữ ký webhook trước khi ghi nhận đã trả tiền.

payOS dùng giao dịch ngân hàng thật. Hãy dùng khoản định giá phù hợp khi kiểm tra luồng thanh toán.
