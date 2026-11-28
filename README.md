# Webthoitrang - Hệ Thống Website Thời Trang ShopDuck Luxury

Dự án Website thương mại điện tử chuyên kinh doanh thời trang cao cấp ShopDuck Luxury, phát triển trên nền tảng **Java Servlet/JSP (Jakarta EE 10)** kết hợp cơ sở dữ liệu **MySQL/MariaDB**.

---

## 🌟 Tính Năng Nổi Bật

### 1. Dành cho Khách hàng:
- **Giao diện hiện đại**: Thiết kế phong cách Luxury Dark Theme, tương thích hoàn toàn trên thiết bị di động (Responsive).
- **Bộ sưu tập & Tìm kiếm**: Phân loại theo danh mục (áo, quần, phụ kiện, giày dép), lọc theo giá, màu sắc, sắp xếp thông minh.
- **Chi tiết sản phẩm**: Xem thư viện hình ảnh HD, lựa chọn phân loại kích cỡ (Size) và màu sắc (Color) theo tồn kho thực tế.
- **Giỏ hàng & Thanh toán**:
  - Giỏ hàng động, tự động đồng bộ giữa Session và CSDL khi đăng nhập.
  - Áp dụng mã giảm giá (Coupon).
  - Thanh toán linh hoạt: COD, Ví điện tử MoMo (tạo mã thanh toán trực tuyến), Chuyển khoản ngân hàng tự động (VietQR).
- **Tra cứu đơn hàng**: Theo dõi trạng thái đơn hàng nhanh chóng qua mã đơn hoặc số điện thoại mà không cần đăng nhập.
- **Bảo mật & Đăng nhập**:
  - Mã hóa mật khẩu toàn diện với thuật toán **PBKDF2WithHmacSHA256** và Salt ngẫu nhiên.
  - Đăng nhập bằng tài khoản hoặc liên kết **Google OAuth 2.0**.
  - Quên mật khẩu qua xác thực mã OTP.
- **Trợ lý tư vấn AI**: Widget chatbot tư vấn thời trang trực tuyến tích hợp OpenAI GPT.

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
- **Cơ sở dữ liệu**: MySQL / MariaDB (kết nối qua `mysql-connector-j 9.3.0`)
- **Quản lý thư viện & Build**: Apache Maven 3.x
- **Bảo mật**: PBKDF2 with HMAC-SHA256, 16-byte Cryptographic Salt, Constant-time verification
- **Thanh toán**: MoMo Payment Gateway API, VietQR Banking API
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
2. Import file CSDL:
   - [shopduck/database/shopduck.sql](file:///d:/ShopDuck/shopduck/database/shopduck.sql)
   - [shopduck/database/migration_colors.sql](file:///d:/ShopDuck/shopduck/database/migration_colors.sql)

### 3. Cấu hình kết nối:
Chỉnh sửa thông tin kết nối DB tại [shopduck/src/main/java/com/shopduck/config/DBConnection.java](file:///d:/ShopDuck/shopduck/src/main/java/com/shopduck/config/DBConnection.java):
```java
private static final String URL = "jdbc:mysql://localhost:3306/shopduck?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
private static final String USER = "root";
private static final String PASSWORD = "";
```

### 4. Build và Khởi động:
Chạy script tự động:
```bat
deploy.bat
```
Hoặc dùng Maven:
```bash
cd shopduck
mvn clean package
```
Sau đó copy file `target/ShopDuck.war` vào thư mục `webapps/` của Tomcat và khởi động server.

---

## 🔑 Tài Khoản Mặc Định

| Vai trò | Tên đăng nhập | Mật khẩu |
| :--- | :--- | :--- |
| Quản trị viên (Admin) | `admin` | `123456` |
| Nhân viên kho (Warehouse) | `nhanvienkho` | `123456` |
| Nhân viên bán hàng (Sales) | `nhanvienbanhang` | `123456` |
| Khách hàng mẫu (Customer) | `user1` | `12345678` |
