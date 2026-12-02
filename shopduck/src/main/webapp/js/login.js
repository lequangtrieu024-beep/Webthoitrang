
document.addEventListener("DOMContentLoaded", function () {

    const loginForm = document.getElementById("loginForm");
    const username = document.getElementById("username");
    const password = document.getElementById("password");
    const loginButton = document.getElementById("loginButton");

    // ========================================
    // HIỆN / ẨN MẬT KHẨU
    // ========================================

    const togglePassword = document.getElementById("togglePassword");

    if (togglePassword && password) {

        togglePassword.addEventListener("click", function () {

            // Kiểm tra mật khẩu đang ẩn hay đang hiện
            if (password.type === "password") {

                // HIỆN mật khẩu
                password.type = "text";

                // Đổi icon thành mắt bị gạch
                const icon = togglePassword.querySelector("i");

                if (icon) {
                    icon.classList.remove("bi-eye");
                    icon.classList.add("bi-eye-slash");
                }

                togglePassword.title = "Ẩn mật khẩu";

            } else {

                // ẨN mật khẩu
                password.type = "password";

                // Đổi icon thành mắt bình thường
                const icon = togglePassword.querySelector("i");

                if (icon) {
                    icon.classList.remove("bi-eye-slash");
                    icon.classList.add("bi-eye");
                }

                togglePassword.title = "Hiện mật khẩu";
            }

        });
    }


    // ========================================
    // XỬ LÝ ĐĂNG NHẬP
    // ========================================

    if (loginForm) {

        loginForm.addEventListener("submit", function (event) {

            event.preventDefault();

            clearErrors();

            const usernameValue = username.value.trim();
            const passwordValue = password.value;

            let valid = true;

            // Kiểm tra tên tài khoản
            if (usernameValue === "") {
                showError(
                    "username",
                    "Vui lòng nhập tên tài khoản."
                );

                valid = false;
            }

            // Kiểm tra mật khẩu
            if (passwordValue === "") {
                showError(
                    "password",
                    "Vui lòng nhập mật khẩu."
                );

                valid = false;
            }

            // Nếu dữ liệu không hợp lệ
            if (!valid) {
                return;
            }

            // Khóa nút đăng nhập
            if (loginButton) {
                loginButton.disabled = true;
            }

            // Dữ liệu gửi lên Servlet
            const body = new URLSearchParams({
                username: usernameValue,
                password: passwordValue
            });

            fetch(window.contextPath + "/login", {
                method: "POST",

                headers: {
                    "Content-Type":
                        "application/x-www-form-urlencoded"
                },

                body: body
            })

                .then(function (res) {
                    return res.json();
                })

                .then(function (result) {

                    if (result.success) {

                        // Đăng nhập thành công -> chuyển về trang redirect hoặc trang chủ
                        const redirectInput = document.getElementById("redirectUrl");
                        let targetUrl = (redirectInput && redirectInput.value.trim()) ? redirectInput.value.trim() : "";
                        if (!targetUrl) {
                            const urlParams = new URLSearchParams(window.location.search);
                            targetUrl = urlParams.get("redirect") || "";
                        }

                        if (targetUrl && isSafeInternalRedirect(targetUrl, window.contextPath)) {
                            window.location.href = targetUrl;
                        } else {
                            window.location.href =
                                window.contextPath + "/";
                        }

                    } else if (result.field) {

                        // Lỗi liên quan đến username/password
                        showError(
                            result.field,
                            result.message
                        );

                    } else {

                        alert(
                            result.message ||
                            "Đăng nhập thất bại!"
                        );
                    }
                })

                .catch(function (err) {

                    console.error(
                        "Lỗi khi gọi /login:",
                        err
                    );

                    alert(
                        "Có lỗi xảy ra, vui lòng thử lại sau."
                    );
                })

                .finally(function () {

                    if (loginButton) {
                        loginButton.disabled = false;
                    }
                });
        });
    }


    // ========================================
    // HIỂN THỊ LỖI
    // ========================================

    function showError(fieldId, message) {

        const field =
            document.getElementById(fieldId);

        const error =
            document.getElementById(
                fieldId + "Error"
            );

        if (field) {
            field.classList.add("input-error");
        }

        if (error) {
            error.textContent = message;
        }
    }


    // ========================================
    // XÓA LỖI
    // ========================================

    function clearErrors() {

        ["username", "password"].forEach(
            function (id) {

                const field =
                    document.getElementById(id);

                if (field) {
                    field.classList.remove(
                        "input-error"
                    );
                }
            }
        );

        ["usernameError", "passwordError"].forEach(
            function (id) {

                const error =
                    document.getElementById(id);

                if (error) {
                    error.textContent = "";
                }
            }
        );
    }

    function isSafeInternalRedirect(url, contextPath) {
        if (!url || typeof url !== "string") return false;
        const trimmed = url.trim();
        if (!trimmed.startsWith("/") || trimmed.startsWith("//") || trimmed.startsWith("/\\")) {
            return false;
        }
        return !contextPath || trimmed.startsWith(contextPath) || trimmed.startsWith("/");
    }

});
