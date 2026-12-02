<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

            <!DOCTYPE html>

            <html lang="vi">

            <head>

                <meta charset="UTF-8">

                <meta name="viewport" content="width=device-width, initial-scale=1.0">

                <title>Đăng nhập - ShopDuck</title>
                <script src="${pageContext.request.contextPath}/js/csrf.js"></script>


                <!-- Bootstrap -->

                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">


                <!-- Bootstrap Icons -->

                <link rel="stylesheet"
                    href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">


                <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
                <link rel="preconnect" href="https://fonts.googleapis.com">
                <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                <link
                    href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap"
                    rel="stylesheet">

                <!-- CSS ShopDuck -->
                <link rel="stylesheet"
                    href="${pageContext.request.contextPath}/css/auth.css?v=<%= System.currentTimeMillis() %>">

            </head>

            <body>

                <!-- ================================================= -->
                <!-- LOGIN PAGE -->
                <!-- ================================================= -->
                <div class="auth-page">

                    <!-- ============================================= -->
                    <!-- BÊN TRÁI -->
                    <!-- ============================================= -->
                    <div class="auth-left">

                        <div class="auth-overlay"></div>

                        <div class="auth-brand">
                            <a href="${pageContext.request.contextPath}/" class="auth-brand-link" style="display: inline-flex; align-items: center; gap: 10px;">
                                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo-white.svg" alt="ShopDuck" style="height: 42px; width: auto; object-fit: contain;">
                            </a>
                        </div>

                        <div class="auth-left-content">
                            <div class="auth-badge-glow">
                                <i class="bi bi-stars"></i> BỘ SƯU TẬP CAO CẤP 2026
                            </div>

                            <h1>
                                Đẳng cấp<br>
                                <span class="text-glow-gold">phong cách</span><br>
                                của riêng bạn.
                            </h1>

                            <p>
                                Khám phá những thiết kế thời trang nam hiện đại, chuẩn form tôn dáng và nâng tầm diện
                                mạo tại ShopDuck.
                            </p>

                            <div class="auth-left-features">
                                <div class="auth-feature-card">
                                    <div class="feature-card-icon"><i class="bi bi-patch-check-fill"></i></div>
                                    <div class="feature-card-info">
                                        <strong>Cam kết chính hãng 100%</strong>
                                        <span>Chất liệu vải cao cấp tuyển chọn tỉ mỉ</span>
                                    </div>
                                </div>
                                <div class="auth-feature-card">
                                    <div class="feature-card-icon"><i class="bi bi-truck"></i></div>
                                    <div class="feature-card-info">
                                        <strong>Miễn phí vận chuyển toàn quốc</strong>
                                        <span>Áp dụng cho mọi đơn hàng từ 50.000₫</span>
                                    </div>
                                </div>
                                <div class="auth-feature-card">
                                    <div class="feature-card-icon"><i class="bi bi-arrow-repeat"></i></div>
                                    <div class="feature-card-info">
                                        <strong>Đổi size miễn phí trong 15 ngày</strong>
                                        <span>Hỗ trợ thử đồ và đổi tận nơi nhanh chóng</span>
                                    </div>
                                </div>
                            </div>

                        </div>

                    </div>

                    <!-- ============================================= -->
                    <!-- BÊN PHẢI -->
                    <!-- ============================================= -->
                    <div class="auth-right">

                        <div class="login-container">

                            <!-- LOGO MOBILE -->
                            <div class="mobile-logo" style="text-align: center; margin-bottom: 20px;">
                                <a href="${pageContext.request.contextPath}/" style="display: inline-block;">
                                    <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg" alt="ShopDuck" style="height: 40px; width: auto; object-fit: contain;">
                                </a>
                            </div>

                            <!-- TIÊU ĐỀ -->
                            <div class="login-heading">
                                <span class="auth-welcome-pill"><i class="bi bi-stars"></i> CHÀO MỪNG TRỞ LẠI</span>
                                <h2>Đăng nhập</h2>
                                <span>Đăng nhập để nhận ưu đãi thành viên và tiếp tục mua sắm</span>
                            </div>

                            <!-- FORM -->
                            <form id="loginForm" action="#" method="post">

                                <input type="hidden" id="redirectUrl" value="${fn:escapeXml(param.redirect)}">

                                <c:if test="${param.msg == 'checkout'}">
                                    <div class="alert alert-warning d-flex align-items-center mb-3"
                                        style="font-size: 13px; border-radius: 8px;">
                                        <i class="bi bi-shield-lock-fill me-2" style="font-size: 16px;"></i>
                                        <span>Vui lòng đăng nhập tài khoản để tiếp tục thanh toán đơn hàng.</span>
                                    </div>
                                </c:if>
                                <c:if test="${param.msg == 'need_login'}">
                                    <div class="alert alert-warning d-flex align-items-center mb-3"
                                        style="font-size: 13px; border-radius: 8px;">
                                        <i class="bi bi-bag-plus-fill me-2" style="font-size: 16px;"></i>
                                        <span>Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng.</span>
                                    </div>
                                </c:if>
                                <c:if test="${param.msg == 'logged_out'}">
                                    <div class="alert alert-success d-flex align-items-center mb-3"
                                        style="font-size: 13px; border-radius: 8px;">
                                        <i class="bi bi-check-circle-fill me-2" style="font-size: 16px;"></i>
                                        <span>Bạn đã đăng xuất tài khoản thành công!</span>
                                    </div>
                                </c:if>
                                <c:if test="${not empty sessionScope.customerId}">
                                    <div class="alert alert-info mb-3" style="font-size: 13px; border-radius: 8px;">
                                        <i class="bi bi-person-check-fill me-1"></i>
                                        Bạn đang đăng nhập: <strong>
                                            <c:out value="${sessionScope.fullName}" />
                                        </strong>
                                        <div class="mt-2">
                                            <a href="${pageContext.request.contextPath}/index"
                                                class="btn btn-sm btn-dark me-2">Về trang chủ</a>
                                            <a href="${pageContext.request.contextPath}/logout"
                                                class="btn btn-sm btn-outline-danger">Đăng xuất</a>
                                        </div>
                                    </div>
                                </c:if>


                                <!-- TÀI KHOẢN -->

                                <div class="form-group">


                                    <label for="username">

                                        Tên tài khoản

                                    </label>


                                    <div class="input-wrapper">


                                        <i class="bi bi-person"></i>


                                        <input type="text" id="username" name="username"
                                            placeholder="Nhập tên tài khoản" autocomplete="username">


                                    </div>


                                    <small class="error-message" id="usernameError">
                                    </small>


                                </div>


                                <!-- MẬT KHẨU -->

                                <div class="form-group">


                                    <label for="password">

                                        Mật khẩu

                                    </label>


                                    <div class="input-wrapper">


                                        <i class="bi bi-lock"></i>


                                        <input type="password" id="password" name="password" placeholder="Nhập mật khẩu"
                                            autocomplete="current-password">


                                        <button type="button" class="password-toggle" id="togglePassword"
                                            title="Hiện mật khẩu">

                                            <i class="bi bi-eye"></i>

                                        </button>


                                    </div>


                                    <small class="error-message" id="passwordError">
                                    </small>


                                </div>


                                <!-- GHI NHỚ + QUÊN MẬT KHẨU -->

                                <div class="login-options">


                                    <label class="remember-me">


                                        <input type="checkbox" id="remember" name="remember">


                                        <span>

                                            Ghi nhớ đăng nhập

                                        </span>


                                    </label>


                                    <a href="${pageContext.request.contextPath}/forgot-password">
                                        Quên mật khẩu?
                                    </a>


                                </div>


                                <!-- NÚT ĐĂNG NHẬP -->

                                <button type="submit" class="login-button" id="loginButton">


                                    <span>
                                        ĐĂNG NHẬP
                                    </span>


                                    <i class="bi bi-arrow-right"></i>


                                </button>


                            </form>


                            <!-- ĐĂNG KÝ -->

                            <div class="register-link">


                                <span>
                                    Chưa có tài khoản?
                                </span>


                                <a
                                    href="${pageContext.request.contextPath}/register${not empty param.redirect ? '?redirect='.concat(param.redirect) : ''}">

                                    Đăng ký ngay

                                </a>


                            </div>





                            <!-- QUAY VỀ TRANG CHỦ -->
                            <div class="back-home-container">
                                <a href="${pageContext.request.contextPath}/" class="back-home-link">
                                    <i class="bi bi-arrow-left"></i> Quay về trang chủ
                                </a>
                            </div>


                        </div>


                    </div>


                </div>


                <!-- ================================================= -->
                <!-- JAVASCRIPT -->
                <!-- ================================================= -->
                <script>
                    window.contextPath = "${pageContext.request.contextPath}";
                </script>

                <script
                    src="${pageContext.request.contextPath}/js/login.js?v=<%= System.currentTimeMillis() %>"></script>



            </body>

            </html>