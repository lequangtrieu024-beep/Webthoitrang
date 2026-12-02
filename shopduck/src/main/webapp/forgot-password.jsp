<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu - ShopDuck</title>
    <script src="${pageContext.request.contextPath}/js/csrf.js"></script>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS ShopDuck -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">

    <style>
        .step-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            padding: 4px 12px;
            border-radius: 20px;
            background: #f1f5f9;
            color: #475569;
            margin-bottom: 12px;
        }
        .otp-alert-box {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            border-radius: 8px;
            padding: 12px 16px;
            margin-bottom: 20px;
            font-size: 13px;
            color: #1e40af;
        }
        .otp-alert-box strong {
            font-size: 18px;
            letter-spacing: 3px;
            color: #1d4ed8;
            display: inline-block;
            margin: 0 4px;
        }
        .hidden-step {
            display: none !important;
        }
        .success-box {
            text-align: center;
            padding: 20px 10px;
        }
        .success-icon {
            font-size: 54px;
            color: #10b981;
            margin-bottom: 12px;
        }
    </style>
</head>

<body>
<div class="auth-page">

    <!-- BÊN TRÁI -->
    <div class="auth-left">
        <div class="auth-overlay"></div>
        <div class="auth-brand">
            <a href="${pageContext.request.contextPath}/" style="display: inline-block;">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo-white.svg" alt="ShopDuck" style="height: 42px; width: auto; object-fit: contain;">
            </a>
        </div>
        <div class="auth-left-content">
            <p class="auth-subtitle">KHÔI PHỤC TÀI KHOẢN</p>
            <h1>Lấy lại quyền<br>truy cập.</h1>
            <p>Đừng lo lắng! Hãy làm theo các bước đơn giản để thiết lập lại mật khẩu tài khoản ShopDuck của bạn.</p>
        </div>
    </div>

    <!-- BÊN PHẢI -->
    <div class="auth-right">
        <div class="login-container">

            <div class="mobile-logo" style="text-align: center; margin-bottom: 20px;">
                <a href="${pageContext.request.contextPath}/" style="display: inline-block;">
                    <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg" alt="ShopDuck" style="height: 40px; width: auto; object-fit: contain;">
                </a>
            </div>

            <div class="login-heading">
                <div class="step-pill" id="stepPill">
                    <i class="bi bi-shield-lock"></i> Bước 1 / 2: Xác nhận tài khoản
                </div>
                <h2>Quên mật khẩu</h2>
                <span id="headingSubtitle">Nhập email hoặc tên tài khoản để nhận mã xác thực OTP</span>
            </div>

            <!-- THÔNG BÁO LỖI CHUNG -->
            <div id="generalAlert" class="alert alert-danger d-none" role="alert"></div>

            <!-- ======================================================= -->
            <!-- BƯỚC 1: NHẬP EMAIL / USERNAME -->
            <!-- ======================================================= -->
            <form id="step1Form">
                <div class="form-group">
                    <label for="identifier">Email hoặc Tên tài khoản</label>
                    <div class="input-wrapper">
                        <i class="bi bi-person-badge"></i>
                        <input type="text" id="identifier" name="identifier"
                               placeholder="Nhập email hoặc username" required autocomplete="username">
                    </div>
                    <small class="error-message" id="identifierError"></small>
                </div>

                <button type="submit" class="login-button" id="btnSendOtp">
                    <span>GỬI MÃ XÁC THỰC OTP</span>
                    <i class="bi bi-arrow-right"></i>
                </button>
            </form>

            <!-- ======================================================= -->
            <!-- BƯỚC 2: NHẬP MÃ OTP + MẬT KHẨU MỚI -->
            <!-- ======================================================= -->
            <form id="step2Form" class="hidden-step">
                <!-- THÔNG BÁO ĐÃ GỬI OTP QUA EMAIL -->
                <div id="otpNoticeBox" class="otp-alert-box">
                    <i class="bi bi-envelope-check-fill me-1"></i>
                    <span id="otpNoticeMessage">Nếu tài khoản tồn tại, mã OTP đã được gửi đến email đăng ký.</span>
                    <div style="font-size: 12px; color: #64748b; margin-top: 4px;">
                        Vui lòng kiểm tra hộp thư (kể cả mục Spam). Mã có hiệu lực trong vòng 10 phút và tối đa 5 lần nhập sai.
                    </div>
                </div>

                <!-- Ô NHẬP MÃ OTP -->
                <div class="form-group">
                    <label for="otpCode">Mã OTP (6 chữ số)</label>
                    <div class="input-wrapper">
                        <i class="bi bi-key"></i>
                        <input type="text" id="otpCode" name="otp" maxlength="6"
                               placeholder="Nhập 6 số OTP" required autocomplete="one-time-code">
                    </div>
                    <small class="error-message" id="otpError"></small>
                </div>

                <!-- MẬT KHẨU MỚI -->
                <div class="form-group">
                    <label for="newPassword">Mật khẩu mới</label>
                    <div class="input-wrapper">
                        <i class="bi bi-lock"></i>
                        <input type="password" id="newPassword" name="password"
                               placeholder="Ít nhất 6 ký tự" required autocomplete="new-password">
                        <button type="button" class="password-toggle" id="toggleNewPassword" title="Hiện/ẩn mật khẩu">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                    <small class="error-message" id="passwordError"></small>
                </div>

                <!-- XÁC NHẬN MẬT KHẨU MỚI -->
                <div class="form-group">
                    <label for="confirmPassword">Xác nhận mật khẩu mới</label>
                    <div class="input-wrapper">
                        <i class="bi bi-shield-check"></i>
                        <input type="password" id="confirmPassword" name="confirmPassword"
                               placeholder="Nhập lại mật khẩu mới" required autocomplete="new-password">
                    </div>
                    <small class="error-message" id="confirmPasswordError"></small>
                </div>

                <button type="submit" class="login-button" id="btnResetPassword">
                    <span>ĐẶT LẠI MẬT KHẨU</span>
                    <i class="bi bi-check2-circle"></i>
                </button>

                <div class="text-center mt-3">
                    <a href="javascript:void(0)" id="btnBackToStep1" style="font-size: 13px; color: #64748b; text-decoration: none;">
                        <i class="bi bi-arrow-left"></i> Nhập lại email / tài khoản khác
                    </a>
                </div>
            </form>

            <!-- ======================================================= -->
            <!-- BƯỚC 3: THÀNH CÔNG -->
            <!-- ======================================================= -->
            <div id="successBox" class="success-box hidden-step">
                <div class="success-icon">
                    <i class="bi bi-check-circle-fill"></i>
                </div>
                <h3 style="font-weight: 700; color: #0f172a; margin-bottom: 8px;">Đổi mật khẩu thành công!</h3>
                <p style="color: #64748b; font-size: 14px; margin-bottom: 24px;">
                    Mật khẩu của bạn đã được cập nhật an toàn. Bây giờ bạn có thể đăng nhập bằng mật khẩu mới.
                </p>
                <a href="${pageContext.request.contextPath}/login" class="login-button" style="text-decoration: none; justify-content: center;">
                    <span>ĐĂNG NHẬP NGAY</span>
                    <i class="bi bi-box-arrow-in-right"></i>
                </a>
            </div>

            <!-- QUAY VỀ ĐĂNG NHẬP -->
            <div class="register-link mt-4">
                <span>Đã nhớ mật khẩu?</span>
                <a href="${pageContext.request.contextPath}/login">Đăng nhập ngay</a>
            </div>

            <!-- VỀ TRANG CHỦ -->
            <a href="${pageContext.request.contextPath}/" class="back-home">
                <i class="bi bi-arrow-left"></i> Quay về trang chủ
            </a>

        </div>
    </div>
</div>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const contextPath = "${pageContext.request.contextPath}";

    const step1Form = document.getElementById("step1Form");
    const step2Form = document.getElementById("step2Form");
    const successBox = document.getElementById("successBox");

    const identifierInput = document.getElementById("identifier");
    const btnSendOtp = document.getElementById("btnSendOtp");

    const otpInput = document.getElementById("otpCode");
    const newPasswordInput = document.getElementById("newPassword");
    const confirmPasswordInput = document.getElementById("confirmPassword");
    const btnResetPassword = document.getElementById("btnResetPassword");
    const otpNoticeMessage = document.getElementById("otpNoticeMessage");

    const generalAlert = document.getElementById("generalAlert");
    const stepPill = document.getElementById("stepPill");
    const headingSubtitle = document.getElementById("headingSubtitle");

    // Toggle ẩn/hiện mật khẩu
    const toggleNewPassword = document.getElementById("toggleNewPassword");
    if (toggleNewPassword && newPasswordInput) {
        toggleNewPassword.addEventListener("click", function () {
            const isPassword = newPasswordInput.type === "password";
            newPasswordInput.type = isPassword ? "text" : "password";
            confirmPasswordInput.type = isPassword ? "text" : "password";
            const icon = toggleNewPassword.querySelector("i");
            if (icon) {
                icon.className = isPassword ? "bi bi-eye-slash" : "bi bi-eye";
            }
        });
    }

    function showAlert(msg) {
        generalAlert.textContent = msg;
        generalAlert.classList.remove("d-none");
    }

    function hideAlert() {
        generalAlert.classList.add("d-none");
        generalAlert.textContent = "";
    }

    function clearErrors() {
        hideAlert();
        document.querySelectorAll(".error-message").forEach(el => el.textContent = "");
    }

    // BƯỚC 1: GỬI YÊU CẦU LẤY OTP
    step1Form.addEventListener("submit", function (e) {
        e.preventDefault();
        clearErrors();

        const identifier = identifierInput.value.trim();
        if (!identifier) {
            document.getElementById("identifierError").textContent = "Vui lòng nhập Email hoặc Tên tài khoản.";
            return;
        }

        btnSendOtp.disabled = true;
        btnSendOtp.querySelector("span").textContent = "ĐANG XỬ LÝ...";

        const params = new URLSearchParams();
        params.append("action", "send_otp");
        params.append("identifier", identifier);

        fetch(contextPath + "/forgot-password", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: params.toString()
        })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                // Chuyển sang Bước 2
                step1Form.classList.add("hidden-step");
                step2Form.classList.remove("hidden-step");

                otpNoticeMessage.textContent = data.message || "Nếu tài khoản tồn tại, mã OTP đã được gửi đến email đăng ký.";
                otpInput.value = "";

                stepPill.innerHTML = '<i class="bi bi-shield-check"></i> Bước 2 / 2: Đặt lại mật khẩu';
                headingSubtitle.textContent = "Nhập mã OTP đã nhận qua email và thiết lập mật khẩu mới.";
            } else {
                showAlert(data.message || "Không thể xử lý yêu cầu, vui lòng thử lại!");
            }
        })
        .catch(err => {
            console.error(err);
            showAlert("Có lỗi kết nối đến máy chủ, vui lòng thử lại!");
        })
        .finally(() => {
            btnSendOtp.disabled = false;
            btnSendOtp.querySelector("span").textContent = "GỬI MÃ XÁC THỰC OTP";
        });
    });

    // QUAY LẠI BƯỚC 1
    document.getElementById("btnBackToStep1").addEventListener("click", function () {
        step2Form.classList.add("hidden-step");
        step1Form.classList.remove("hidden-step");
        stepPill.innerHTML = '<i class="bi bi-shield-lock"></i> Bước 1 / 2: Xác nhận tài khoản';
        headingSubtitle.textContent = "Nhập email hoặc tên tài khoản để nhận mã xác thực OTP";
        clearErrors();
    });

    // BƯỚC 2: ĐẶT LẠI MẬT KHẨU
    step2Form.addEventListener("submit", function (e) {
        e.preventDefault();
        clearErrors();

        const otp = otpInput.value.trim();
        const pwd = newPasswordInput.value;
        const confirmPwd = confirmPasswordInput.value;

        let valid = true;
        if (!/^\d{6}$/.test(otp)) {
            document.getElementById("otpError").textContent = "Mã OTP phải gồm đúng 6 chữ số.";
            valid = false;
        }

        if (!pwd || pwd.length < 6) {
            document.getElementById("passwordError").textContent = "Mật khẩu phải có ít nhất 6 ký tự.";
            valid = false;
        }

        if (pwd !== confirmPwd) {
            document.getElementById("confirmPasswordError").textContent = "Mật khẩu xác nhận không khớp.";
            valid = false;
        }

        if (!valid) return;

        btnResetPassword.disabled = true;
        btnResetPassword.querySelector("span").textContent = "ĐANG CẬP NHẬT...";

        const params = new URLSearchParams();
        params.append("action", "reset_password");
        params.append("otp", otp);
        params.append("password", pwd);
        params.append("confirmPassword", confirmPwd);

        fetch(contextPath + "/forgot-password", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: params.toString()
        })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                step2Form.classList.add("hidden-step");
                successBox.classList.remove("hidden-step");
                stepPill.classList.add("hidden-step");
                headingSubtitle.classList.add("hidden-step");
            } else {
                showAlert(data.message || "Đặt lại mật khẩu thất bại!");
            }
        })
        .catch(err => {
            console.error(err);
            showAlert("Có lỗi kết nối đến máy chủ, vui lòng thử lại!");
        })
        .finally(() => {
            btnResetPassword.disabled = false;
            btnResetPassword.querySelector("span").textContent = "ĐẶT LẠI MẬT KHẨU";
        });
    });
});
</script>
</body>
</html>
