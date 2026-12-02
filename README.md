# Webthoitrang - Hệ Thống Website Thời Trang ShopDuck Luxury

Dự án Website thương mại điện tử chuyên kinh doanh thời trang cao cấp ShopDuck Luxury, phát triển trên nền tảng **Java Servlet/JSP (Jakarta EE 10)** kết hợp cơ sở dữ liệu **MySQL/MariaDB**.

---

## 🌟 Tính Năng Nổi Bật

### 1. Dành cho Khách hàng:
- **Giao diện hiện đại**: Thiết kế phong cách Luxury Dark Theme, tương thích hoàn toàn trên thiết bị di động (Responsive).
- **Bộ sưu tập & Tìm kiếm**: Phân loại theo danh mục (áo, quần, phụ kiện, giày dép), lọc theo giá, màu sắc, sắp xếp thông minh.
- **Chi tiết sản phẩm**: Xem thư viện hình ảnh HD, lựa chọn phân loại kích cỡ (Size) và màu sắc (Color) theo tồn kho thực tế.
- **Giỏ hàng & Thanh toán**:
  - Giỏ hàng động, tự động đồng bộ giữa Session và CSDL khi đăng nhập/đăng xuất.
  - Áp dụng mã giảm giá (Coupon) kiểm tra và trừ lượt dùng nguyên tử trong transaction.
  - Thanh toán hỗ trợ: COD, Chuyển khoản ngân hàng (VietQR + đối soát Webhook/SePay/Casso có xác thực secret & idempotent), Ví nội bộ ghi sổ kép (`wallet_transactions`). *(Lưu ý: Cổng redirect MoMo Gateway API v2 đang tắt trong `CheckoutServlet`; các endpoint giả lập chỉ khả dụng khi bật cờ dev).*
- **Tra cứu đơn hàng**: Theo dõi trạng thái đơn hàng bắt buộc khớp cả mã đơn hàng và số điện thoại đặt hàng (hoặc tài khoản chủ đơn), có giới hạn tần suất truy vấn.
- **Bảo mật & Đăng nhập**:
  - Mã hóa mật khẩu chuẩn **PBKDF2WithHmacSHA256** (600.000 vòng lặp, Salt 16 byte, constant-time verification), tự động nâng cấp hash cũ khi đăng nhập, từ chối plain text.
  - Bảo vệ CSRF (Synchronizer Token + `SameSite=Lax`), chống brute-force (khóa tạm sau 5 lần sai/15 phút), chống Session Fixation (`changeSessionId()`), HTTP Security Headers (`CSP`, `X-Content-Type-Options: nosniff`, `X-Frame-Options`).
  - Đăng nhập bằng tài khoản hoặc liên kết **Google OAuth 2.0** (có kiểm tra `state`, yêu cầu cấu hình `google.properties` / biến môi trường).
  - Quên mật khẩu qua xác thực mã OTP gửi qua SMTP (`mail.properties` — cần cấu hình SMTP thật; không trả OTP về response).
- **Trợ lý tư vấn AI**: Widget chatbot tra cứu dữ liệu cửa hàng kết hợp OpenAI Responses API (tùy chọn cấu hình `openai.properties`, có giới hạn tần suất theo phiên/IP).

### 2. Dành cho Quản trị viên (Admin & Nhân viên):
- **Phân quyền người dùng**:
  - `admin`: Toàn quyền quản trị hệ thống.
  - `warehouse`: Nhân viên quản lý kho, nhập hàng và cập nhật tồn kho.
  - `sales`: Nhân viên bán hàng, xử lý và cập nhật đơn hàng.
- **Bảng điều khiển (Dashboard)**: Thống kê doanh thu ngày/tháng, lượng đơn hàng mới, khách hàng đăng ký, sản phẩm bán chạy.
- **Quản lý danh mục & Sản phẩm**: Thêm/sửa/xóa sản phẩm, tải ảnh lên thư viện, quản lý phân loại kích cỡ/màu sắc.
- **Quản lý tồn kho**: Cập nhật số lượng theo từng biến thể màu sắc sản phẩm.
- **Quản lý mã giảm giá (Coupons)**: Tạo mã khuyến mãi theo phần trăm hoặc số tiền cố định, giới hạn lượt dùng và thời hạn.
- **Quản lý đánh giá**: Kiểm duyệt các đánh giá và phản hồi của khách hàng.

---

## 🛠️ Công Nghệ Sử Dụng

- **Ngôn ngữ**: Java 17+
- **Nền tảng Web**: Jakarta Servlet 6.0, Jakarta Server Pages (JSP) 3.1, JSTL 3.0
- **Cơ sở dữ liệu & Pool**: MySQL / MariaDB (`mysql-connector-j 9.3.0`) + **HikariCP 5.1.0**
- **Logging & Kiểm thử**: SLF4J + Logback, JUnit 5 + Mockito
- **Quản lý thư viện & Build**: Apache Maven 3.x
- **Bảo mật**: PBKDF2WithHmacSHA256 (600.000 vòng), Salt 16-byte, CSRF Filter, RBAC fail-closed, Upload Whitelist + Magic Bytes
- **Thanh toán**: VietQR / SePay / Casso Webhook (xác thực secret & idempotent), Ví nội bộ ghi sổ kép *(MoMo Gateway redirect: chưa kích hoạt)*
- **Web Server**: Apache Tomcat 10.1+

---

## 🚀 Hướng Dẫn Cài Đặt & Chạy Dự Án

### 1. Chuẩn bị môi trường:
- JDK 17 hoặc mới hơn.
- Apache Tomcat 10.1+.
- MySQL / MariaDB (XAMPP hoặc MySQL Server).
- Apache Maven.

### 2. Cấu hình cơ sở dữ liệu:
1. Mở phpMyAdmin hoặc MySQL Workbench, tạo cơ sở dữ liệu:
   ```sql
   CREATE DATABASE shopduck CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

### 3. Cấu hình môi trường & bí mật:
Không lưu mật khẩu/khóa API trong mã nguồn. Sử dụng biến môi trường hoặc tạo file `*.properties` từ các file mẫu `*.properties.example` trong `shopduck/src/main/resources/` (đã được `.gitignore` loại trừ):
- `SHOPDUCK_DB_URL` / `SHOPDUCK_DB_HOST`, `SHOPDUCK_DB_PORT`, `SHOPDUCK_DB_NAME`, `SHOPDUCK_DB_USER`, `SHOPDUCK_DB_PASSWORD` (chạy `database/setup_least_privilege_user.sql` để tạo user `shopduck_app` phân quyền tối thiểu).
- `SHOPDUCK_UPLOAD_DIR`: Thư mục lưu ảnh upload ngoài webroot (mặc định `~/shopduck/uploads/images`).
- `bank.properties`, `mail.properties`, `google.properties`, `openai.properties` (tùy chọn).

### 4. Chạy test, Build và Khởi động:
```bash
cd shopduck
mvn test package
```
Sau đó copy file `target/ShopDuck.war` vào thư mục `webapps/` của Tomcat và khởi động server (hoặc dùng `deploy.bat`).

---


