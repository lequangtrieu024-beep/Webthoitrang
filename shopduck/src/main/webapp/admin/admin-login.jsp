<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập Admin - ShopDuck</title>
    <script src="${pageContext.request.contextPath}/js/csrf.js"></script>

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-login.css?v=<%= System.currentTimeMillis() %>">
</head>

<body>

<div class="auth-page">

    <!-- ========== LEFT ========== -->
    <div class="auth-left">

        <div class="auth-overlay"></div>

        <!-- Brand -->
        <div class="auth-brand">
            <span class="auth-brand-link" style="display: inline-flex; align-items: center; gap: 10px;">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo-white.svg" alt="ShopDuck" style="height: 42px; width: auto; object-fit: contain;">
                <span class="brand-badge-pill">ADMIN</span>
            </span>
        </div>

        <!-- Content -->
        <div class="auth-left-content">

            <div class="auth-badge-glow">
                <i class="bi bi-shield-check"></i> HỆ THỐNG QUẢN TRỊ 2026
            </div>

            <h1>
                Quản lý<br>
                <span class="text-glow-gold">toàn diện</span><br>
                cửa hàng bạn.
            </h1>

            <p>
                Nền tảng quản trị thời trang thông minh — theo dõi đơn hàng,
                doanh thu và tăng trưởng kinh doanh theo thời gian thực.
            </p>

            <div class="auth-left-features">
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-graph-up-arrow"></i></div>
                    <div class="feature-card-info">
                        <strong>Thống kê doanh thu thời gian thực</strong>
                        <span>Biểu đồ trực quan, báo cáo chi tiết theo kỳ</span>
                    </div>
                </div>
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-box-seam-fill"></i></div>
                    <div class="feature-card-info">
                        <strong>Quản lý sản phẩm & kho hàng</strong>
                        <span>Cập nhật tồn kho, giá và danh mục dễ dàng</span>
                    </div>
                </div>
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-people-fill"></i></div>
                    <div class="feature-card-info">
                        <strong>Quản lý khách hàng & đơn hàng</strong>
                        <span>Theo dõi trạng thái, lịch sử và phản hồi</span>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <!-- ========== RIGHT ========== -->
    <div class="auth-right">

        <div class="login-container">

            <!-- Mobile logo -->
            <div class="mobile-logo" style="text-align: center; margin-bottom: 20px;">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg" alt="ShopDuck" style="height: 40px; width: auto; object-fit: contain;">
            </div>

            <!-- Heading -->
            <div class="login-heading">
                <span class="auth-welcome-pill">
                    <i class="bi bi-shield-lock-fill"></i> ĐĂNG NHẬP QUẢN TRỊ VIÊN
                </span>
                <h2>Đăng nhập Admin</h2>
                <span>Nhập thông tin tài khoản để truy cập hệ thống quản trị</span>
            </div>

            <!-- Error -->
            <% if (request.getAttribute("error") != null) { %>
            <div class="admin-error-box">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <%= request.getAttribute("error") %>
            </div>
            <% } %>

            <!-- Form -->
            <form action="${pageContext.request.contextPath}/admin/login" method="post">

                <!-- Username -->
                <div class="form-group">
                    <label for="username">Tên đăng nhập</label>
                    <div class="input-wrapper">
                        <i class="bi bi-person"></i>
                        <input type="text" id="username" name="username"
                               placeholder="Nhập tên đăng nhập"
                               autocomplete="username" required>
                    </div>
                </div>

                <!-- Password -->
                <div class="form-group">
                    <label for="password">Mật khẩu</label>
                    <div class="input-wrapper">
                        <i class="bi bi-lock"></i>
                        <input type="password" id="password" name="password"
                               placeholder="Nhập mật khẩu"
                               autocomplete="current-password" required>
                        <button type="button" class="password-toggle" id="togglePassword"
                                title="Hiện mật khẩu" onclick="togglePassword()">
                            <i class="bi bi-eye" id="passwordIcon"></i>
                        </button>
                    </div>
                </div>

                <!-- Options -->
                <div class="login-options">
                    <label class="remember-me">
                        <input type="checkbox" name="remember">
                        <span>Ghi nhớ đăng nhập</span>
                    </label>
                </div>

                <!-- Submit -->
                <button type="submit" class="login-button">
                    <span>ĐĂNG NHẬP</span>
                    <i class="bi bi-arrow-right"></i>
                </button>

            </form>

            <!-- Back -->
            <div class="back-home-container">
                <a href="${pageContext.request.contextPath}/" class="back-home-link">
                    <i class="bi bi-arrow-left"></i> Quay về trang chủ
                </a>
            </div>

        </div>
    </div>

</div>

<script>
function togglePassword() {
    const pw = document.getElementById("password");
    const ic = document.getElementById("passwordIcon");
    if (pw.type === "password") {
        pw.type = "text";
        ic.className = "bi bi-eye-slash";
    } else {
        pw.type = "password";
        ic.className = "bi bi-eye";
    }
}
</script>

</body>
</html>
