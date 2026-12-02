<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>

<html lang="vi">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Đăng ký - ShopDuck</title>
    <script src="${pageContext.request.contextPath}/js/csrf.js"></script>


    <!-- Bootstrap -->

    <link
        href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
        rel="stylesheet">


    <!-- Bootstrap Icons -->

    <link
        rel="stylesheet"
        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">


    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css?v=<%= System.currentTimeMillis() %>">
</head>


<body>


<div class="auth-page">


    <!-- ==========================================
         LEFT
    =========================================== -->

    <div class="auth-left">

        <div class="auth-overlay"></div>

        <div class="auth-brand">
            <a href="${pageContext.request.contextPath}/" class="auth-brand-link" style="display: inline-flex; align-items: center; gap: 10px;">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo-white.svg" alt="ShopDuck" style="height: 42px; width: auto; object-fit: contain;">
            </a>
        </div>

        <div class="auth-left-content">
            <div class="auth-badge-glow">
                <i class="bi bi-stars"></i> GIA NHẬP SHOPDUCK
            </div>

            <h1>
                Tạo phong cách<br>
                <span class="text-glow-gold">của riêng bạn.</span>
            </h1>

            <p>
                Tạo tài khoản ShopDuck để nhận ngay voucher thành viên, tích điểm mua sắm và khám phá những bộ sưu tập thời trang mới nhất.
            </p>

            <div class="auth-left-features">
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-gift-fill"></i></div>
                    <div class="feature-card-info">
                        <strong>Tặng ngay Voucher 50.000₫</strong>
                        <span>Dành cho thành viên đăng ký mới hôm nay</span>
                    </div>
                </div>
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-truck"></i></div>
                    <div class="feature-card-info">
                        <strong>Freeship toàn quốc từ 50.000₫</strong>
                        <span>Giao hàng nhanh 1 - 2 ngày làm việc</span>
                    </div>
                </div>
                <div class="auth-feature-card">
                    <div class="feature-card-icon"><i class="bi bi-arrow-repeat"></i></div>
                    <div class="feature-card-info">
                        <strong>Đổi size miễn phí 15 ngày</strong>
                        <span>Hỗ trợ thử đồ và đổi tận nơi hoàn toàn an tâm</span>
                    </div>
                </div>
            </div>

        </div>

    </div>



    <!-- ==========================================
         RIGHT
    =========================================== -->

    <div class="auth-right">


        <div class="login-container">


            <!-- MOBILE LOGO -->
            <div class="mobile-logo" style="text-align: center; margin-bottom: 20px;">
                <a href="${pageContext.request.contextPath}/" style="display: inline-block;">
                    <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg" alt="ShopDuck" style="height: 40px; width: auto; object-fit: contain;">
                </a>
            </div>



            <!-- HEADING -->
            <div class="login-heading">
                <span class="auth-welcome-pill"><i class="bi bi-stars"></i> THÀNH VIÊN MỚI</span>
                <h2>Đăng ký</h2>
                <span>Tạo tài khoản mới để nhận ưu đãi thành viên và bắt đầu mua sắm</span>
            </div>



            <!-- ==================================
                 REGISTER FORM
            =================================== -->

            <form
                id="registerForm"
                action="${pageContext.request.contextPath}/register"
                method="post">


                <!-- HỌ VÀ TÊN -->

                <div class="form-group">

                    <label for="fullName">

                        Họ và tên

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-person"></i>


                        <input
                            type="text"
                            id="fullName"
                            name="fullName"
                            placeholder="Nhập họ và tên"
                            autocomplete="name">

                    </div>


                    <small
                        class="error-message"
                        id="fullNameError">
                    </small>

                </div>



                <!-- TÊN TÀI KHOẢN -->

                <div class="form-group">

                    <label for="username">

                        Tên tài khoản

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-person-badge"></i>


                        <input
                            type="text"
                            id="username"
                            name="username"
                            placeholder="Nhập tên tài khoản"
                            autocomplete="username">

                    </div>


                    <small
                        class="error-message"
                        id="usernameError">
                    </small>

                </div>



                <!-- EMAIL -->

                <div class="form-group">

                    <label for="email">

                        Email

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-envelope"></i>


                        <input
                            type="email"
                            id="email"
                            name="email"
                            placeholder="example@gmail.com"
                            autocomplete="email">

                    </div>


                    <small
                        class="error-message"
                        id="emailError">
                    </small>

                </div>



                <!-- SỐ ĐIỆN THOẠI -->

                <div class="form-group">

                    <label for="phone">

                        Số điện thoại

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-telephone"></i>


                        <input
                            type="tel"
                            id="phone"
                            name="phone"
                            placeholder="Nhập số điện thoại"
                            autocomplete="tel">

                    </div>


                    <small
                        class="error-message"
                        id="phoneError">
                    </small>

                </div>



                <!-- ĐỊA CHỈ NHÀ (SỐ NHÀ, TÊN ĐƯỜNG) -->

                <div class="form-group">

                    <label for="address">

                        Địa chỉ nhà (Số nhà, Tên đường)

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-geo-alt"></i>


                        <input
                            type="text"
                            id="address"
                            name="address"
                            placeholder="Ví dụ: Số 123 đường Cầu Giấy"
                            autocomplete="street-address">

                    </div>


                    <small
                        class="error-message"
                        id="addressError">
                    </small>

                </div>



                <!-- TỈNH / THÀNH PHỐ VÀ QUẬN / HUYỆN -->

                <div class="form-row-2">

                    <div class="form-group">

                        <label for="city">

                            Tỉnh / Thành phố

                        </label>


                        <div class="input-wrapper">

                            <i class="bi bi-buildings"></i>


                            <select id="city" name="city">
                                <option value="">-- Chọn Tỉnh / TP --</option>
                                <option value="Hà Nội" selected>Hà Nội</option>
                                <option value="Hồ Chí Minh">TP. Hồ Chí Minh</option>
                                <option value="Đà Nẵng">Đà Nẵng</option>
                                <option value="Hải Phòng">Hải Phòng</option>
                                <option value="Cần Thơ">Cần Thơ</option>
                                <option value="Bình Dương">Bình Dương</option>
                                <option value="Đồng Nai">Đồng Nai</option>
                                <option value="Quảng Ninh">Quảng Ninh</option>
                                <option value="Khánh Hòa">Khánh Hòa</option>
                                <option value="Khác">Tỉnh thành khác</option>
                            </select>

                        </div>


                        <small
                            class="error-message"
                            id="cityError">
                        </small>

                    </div>


                    <div class="form-group">

                        <label for="district">

                            Quận / Huyện

                        </label>


                        <div class="input-wrapper">

                            <i class="bi bi-pin-map"></i>


                            <select id="district" name="district">
                                <option value="">-- Chọn Quận / Huyện --</option>
                                <option value="Cầu Giấy" selected>Quận Cầu Giấy</option>
                                <option value="Đống Đa">Quận Đống Đa</option>
                                <option value="Ba Đình">Quận Ba Đình</option>
                                <option value="Hoàn Kiếm">Quận Hoàn Kiếm</option>
                                <option value="Hai Bà Trưng">Quận Hai Bà Trưng</option>
                                <option value="Thanh Xuân">Quận Thanh Xuân</option>
                                <option value="Nam Từ Liêm">Quận Nam Từ Liêm</option>
                                <option value="Bắc Từ Liêm">Quận Bắc Từ Liêm</option>
                                <option value="Hà Đông">Quận Hà Đông</option>
                                <option value="Quận 1">Quận 1 (TP.HCM)</option>
                                <option value="Quận 3">Quận 3 (TP.HCM)</option>
                                <option value="Khác">Quận / Huyện khác</option>
                            </select>

                        </div>


                        <small
                            class="error-message"
                            id="districtError">
                        </small>

                    </div>

                </div>



                <!-- MẬT KHẨU -->

                <div class="form-group">

                    <label for="password">

                        Mật khẩu

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-lock"></i>


                        <input
                            type="password"
                            id="password"
                            name="password"
                            placeholder="Nhập mật khẩu"
                            autocomplete="new-password">


                        <button
                            type="button"
                            class="password-toggle"
                            id="togglePassword"
                            title="Hiện mật khẩu">

                            <i class="bi bi-eye"></i>

                        </button>

                    </div>


                    <small
                        class="error-message"
                        id="passwordError">
                    </small>

                </div>



                <!-- NHẬP LẠI MẬT KHẨU -->

                <div class="form-group">

                    <label for="confirmPassword">

                        Nhập lại mật khẩu

                    </label>


                    <div class="input-wrapper">

                        <i class="bi bi-lock-fill"></i>


                        <input
                            type="password"
                            id="confirmPassword"
                            name="confirmPassword"
                            placeholder="Nhập lại mật khẩu"
                            autocomplete="new-password">


                        <button
                            type="button"
                            class="password-toggle"
                            id="toggleConfirmPassword"
                            title="Hiện mật khẩu">

                            <i class="bi bi-eye"></i>

                        </button>

                    </div>


                    <small
                        class="error-message"
                        id="confirmPasswordError">
                    </small>

                </div>



                <!-- ĐIỀU KHOẢN -->

                <div class="register-terms">

                    <label>

                        <input
                            type="checkbox"
                            id="terms"
                            name="terms">


                        <span>

                            Tôi đồng ý với
                            
                            <a href="#">
                                điều khoản sử dụng
                            </a>

                        </span>

                    </label>


                    <small
                        class="error-message"
                        id="termsError">
                    </small>

                </div>



                <!-- BUTTON -->

                <button
                    type="submit"
                    class="login-button"
                    id="registerButton">

                    <span>

                        ĐĂNG KÝ

                    </span>


                    <i class="bi bi-arrow-right"></i>

                </button>


            </form>





            <!-- LOGIN -->

            <div class="register-link">

                <span>

                    Đã có tài khoản?

                </span>


                <a
                    href="${pageContext.request.contextPath}/login">

                    Đăng nhập

                </a>

            </div>



            <!-- HOME -->

            <a
                href="${pageContext.request.contextPath}/"
                class="back-home">

                <i class="bi bi-arrow-left"></i>

                Quay về trang chủ

            </a>


        </div>

    </div>

</div>


<!-- CONTEXT PATH CHO JS -->

<script>
    window.contextPath = "${pageContext.request.contextPath}";
</script>


<!-- REGISTER JS -->

   <script src="${pageContext.request.contextPath}/js/register.js?v=<%= System.currentTimeMillis() %>"></script>

<!-- MODAL ĐĂNG NHẬP / ĐĂNG KÝ GOOGLE & FACEBOOK -->
<jsp:include page="/includes/social-auth-modal.jsp" />

</body>

</html>
