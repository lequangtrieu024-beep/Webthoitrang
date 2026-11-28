document.addEventListener("DOMContentLoaded", function () {

    console.log("SHOPDUCK REGISTER.JS DA CHAY");


    // ==========================================
    // ELEMENTS
    // ==========================================

    const registerForm =
        document.getElementById("registerForm");

    const fullName =
        document.getElementById("fullName");

    const username =
        document.getElementById("username");

    const email =
        document.getElementById("email");

    const phone =
        document.getElementById("phone");

    const address =
        document.getElementById("address");

    const city =
        document.getElementById("city");

    const district =
        document.getElementById("district");

    const password =
        document.getElementById("password");

    const confirmPassword =
        document.getElementById("confirmPassword");

    const terms =
        document.getElementById("terms");

    const registerButton =
        document.getElementById("registerButton");


    // ==========================================
    // DỮ LIỆU QUẬN/HUYỆN ĐỘNG THEO TỈNH THÀNH
    // ==========================================

    const DISTRICT_MAP = {
        "Hà Nội": [
            "Quận Cầu Giấy", "Quận Đống Đa", "Quận Ba Đình", "Quận Hoàn Kiếm",
            "Quận Hai Bà Trưng", "Quận Thanh Xuân", "Quận Nam Từ Liêm",
            "Quận Bắc Từ Liêm", "Quận Hà Đông", "Quận Tây Hồ", "Quận Hoàng Mai",
            "Quận Long Biên", "Huyện Gia Lâm", "Huyện Đông Anh", "Huyện Thanh Trì", "Khác"
        ],
        "Hồ Chí Minh": [
            "Quận 1", "Quận 3", "Quận 4", "Quận 5", "Quận 6", "Quận 7", "Quận 8",
            "Quận 10", "Quận 11", "Quận 12", "Quận Bình Thạnh", "Quận Tân Bình",
            "Quận Gò Vấp", "Quận Phú Nhuận", "Quận Tân Phú", "TP. Thủ Đức", "Khác"
        ],
        "Đà Nẵng": [
            "Quận Hải Châu", "Quận Thanh Khê", "Quận Sơn Trà", "Quận Ngũ Hành Sơn",
            "Quận Liên Chiểu", "Quận Cẩm Lệ", "Huyện Hòa Vang", "Khác"
        ],
        "Hải Phòng": [
            "Quận Hồng Bàng", "Quận Ngô Quyền", "Quận Lê Chân", "Quận Hải An",
            "Quận Kiến An", "Quận Đồ Sơn", "Huyện Thủy Nguyên", "Huyện An Dương", "Khác"
        ],
        "Cần Thơ": [
            "Quận Ninh Kiều", "Quận Bình Thủy", "Quận Cái Răng", "Quận Ô Môn",
            "Quận Thốt Nốt", "Huyện Phong Điền", "Khác"
        ]
    };

    if (city && district) {
        city.addEventListener("change", function () {
            const selectedCity = city.value;
            district.innerHTML = "";
            const list = DISTRICT_MAP[selectedCity] || [
                "Quận / Huyện trung tâm", "Quận / Huyện ngoại thành", "Khu vực khác"
            ];
            list.forEach(function (d) {
                const opt = document.createElement("option");
                opt.value = d;
                opt.textContent = d;
                district.appendChild(opt);
            });
        });
    }


    // ==========================================
    // SHOW / HIDE PASSWORD
    // ==========================================

    const togglePassword =
        document.getElementById("togglePassword");

    if (togglePassword && password) {

        togglePassword.addEventListener(
            "click",
            function () {

                if (password.type === "password") {

                    password.type = "text";

                    togglePassword.innerHTML =
                        '<i class="bi bi-eye-slash"></i>';

                    togglePassword.title =
                        "Ẩn mật khẩu";

                } else {

                    password.type = "password";

                    togglePassword.innerHTML =
                        '<i class="bi bi-eye"></i>';

                    togglePassword.title =
                        "Hiện mật khẩu";

                }

            }
        );

    }


    // ==========================================
    // SHOW / HIDE CONFIRM PASSWORD
    // ==========================================

    const toggleConfirmPassword =
        document.getElementById(
            "toggleConfirmPassword"
        );


    if (
        toggleConfirmPassword &&
        confirmPassword
    ) {

        toggleConfirmPassword.addEventListener(
            "click",
            function () {

                if (
                    confirmPassword.type ===
                    "password"
                ) {

                    confirmPassword.type =
                        "text";

                    toggleConfirmPassword.innerHTML =
                        '<i class="bi bi-eye-slash"></i>';

                    toggleConfirmPassword.title =
                        "Ẩn mật khẩu";

                } else {

                    confirmPassword.type =
                        "password";

                    toggleConfirmPassword.innerHTML =
                        '<i class="bi bi-eye"></i>';

                    toggleConfirmPassword.title =
                        "Hiện mật khẩu";

                }

            }
        );

    }


    // ==========================================
    // SUBMIT
    // ==========================================

    registerForm.addEventListener(
        "submit",
        function (event) {

            event.preventDefault();


            clearErrors();


            let valid = true;


            const fullNameValue =
                fullName.value.trim();

            const usernameValue =
                username.value.trim();

            const emailValue =
                email.value.trim();

            const phoneValue =
                phone.value.trim();

            const passwordValue =
                password.value;

            const confirmPasswordValue =
                confirmPassword.value;


            // =====================================
            // HỌ TÊN
            // =====================================

            if (fullNameValue === "") {

                showError(
                    "fullName",
                    "Vui lòng nhập họ và tên."
                );

                valid = false;

            } else if (fullNameValue.length < 2) {

                showError(
                    "fullName",
                    "Họ và tên không hợp lệ."
                );

                valid = false;

            }


            // =====================================
            // USERNAME
            // =====================================

            if (usernameValue === "") {

                showError(
                    "username",
                    "Vui lòng nhập tên tài khoản."
                );

                valid = false;

            } else if (usernameValue.length < 4) {

                showError(
                    "username",
                    "Tên tài khoản phải có ít nhất 4 ký tự."
                );

                valid = false;

            } else if (
                !/^[a-zA-Z0-9_]+$/.test(usernameValue)
            ) {

                showError(
                    "username",
                    "Tên tài khoản chỉ được chứa chữ, số và dấu gạch dưới."
                );

                valid = false;

            }


            // =====================================
            // EMAIL
            // =====================================

            const emailRegex =
                /^[^\s@]+@[^\s@]+\.[^\s@]+$/;


            if (emailValue === "") {

                showError(
                    "email",
                    "Vui lòng nhập email."
                );

                valid = false;

            } else if (!emailRegex.test(emailValue)) {

                showError(
                    "email",
                    "Email không đúng định dạng."
                );

                valid = false;

            }


            // =====================================
            // PHONE
            // =====================================

            const phoneRegex =
                /^(0|\+84)[0-9]{9}$/;


            if (phoneValue === "") {

                showError(
                    "phone",
                    "Vui lòng nhập số điện thoại."
                );

                valid = false;

            } else if (!phoneRegex.test(phoneValue)) {

                showError(
                    "phone",
                    "Số điện thoại không hợp lệ."
                );

                valid = false;

            }


            // =====================================
            // ĐỊA CHỈ NHÀ (SỐ NHÀ, TÊN ĐƯỜNG)
            // =====================================

            const addressValue = address ? address.value.trim() : "";
            const cityValue = city ? city.value.trim() : "";
            const districtValue = district ? district.value.trim() : "";

            if (addressValue === "") {
                showError("address", "Vui lòng nhập địa chỉ nhà (Số nhà, Tên đường).");
                valid = false;
            } else if (addressValue.length < 3) {
                showError("address", "Địa chỉ nhà quá ngắn (tối thiểu 3 ký tự).");
                valid = false;
            }


            // =====================================
            // TỈNH / THÀNH PHỐ
            // =====================================

            if (cityValue === "") {
                showError("city", "Vui lòng chọn Tỉnh / Thành phố.");
                valid = false;
            }


            // =====================================
            // QUẬN / HUYỆN
            // =====================================

            if (districtValue === "") {
                showError("district", "Vui lòng chọn Quận / Huyện.");
                valid = false;
            }


            // =====================================
            // PASSWORD
            // =====================================

            if (passwordValue === "") {

                showError(
                    "password",
                    "Vui lòng nhập mật khẩu."
                );

                valid = false;

            } else if (passwordValue.length < 8) {

                showError(
                    "password",
                    "Mật khẩu phải có ít nhất 8 ký tự."
                );

                valid = false;

            }


            // =====================================
            // CONFIRM PASSWORD
            // =====================================

            if (confirmPasswordValue === "") {

                showError(
                    "confirmPassword",
                    "Vui lòng nhập lại mật khẩu."
                );

                valid = false;

            } else if (
                passwordValue !==
                confirmPasswordValue
            ) {

                showError(
                    "confirmPassword",
                    "Mật khẩu nhập lại không khớp."
                );

                valid = false;

            }


            // =====================================
            // TERMS
            // =====================================

            if (!terms.checked) {

                showError(
                    "terms",
                    "Bạn phải đồng ý với điều khoản."
                );

                valid = false;

            }


            // =====================================
            // SUCCESS -> GỌI BACKEND
            // =====================================

            if (valid) {

                submitRegister({
                    fullName: fullNameValue,
                    username: usernameValue,
                    email: emailValue,
                    phone: phoneValue,
                    address: addressValue,
                    city: cityValue,
                    district: districtValue,
                    password: passwordValue,
                    confirmPassword: confirmPasswordValue
                });

            }

        }
    );


    // ==========================================
    // GỌI API /register BẰNG FETCH
    // ==========================================

    function submitRegister(data) {

        if (registerButton) {
            registerButton.disabled = true;
        }

        const body = new URLSearchParams(data);

        fetch(
            window.contextPath + "/register",
            {
                method: "POST",
                headers: {
                    "Content-Type":
                        "application/x-www-form-urlencoded"
                },
                body: body
            }
        )
            .then(function (res) {
                return res.json();
            })
            .then(function (result) {

                if (result.success) {

                    window.location.href =
                        window.contextPath +
                        "/?registered=true";

                } else if (result.field) {

                    showError(
                        result.field,
                        result.message
                    );

                } else {

                    alert(
                        result.message ||
                        "Đăng ký thất bại! Vui lòng thử lại."
                    );

                }

            })
            .catch(function (err) {

                console.error(
                    "Lỗi khi gọi /register:",
                    err
                );

                alert(
                    "Có lỗi xảy ra, vui lòng thử lại sau."
                );

            })
            .finally(function () {

                if (registerButton) {
                    registerButton.disabled = false;
                }

            });

    }


    // ==========================================
    // SHOW ERROR
    // ==========================================

    function showError(fieldId, message) {

        const field =
            document.getElementById(fieldId);

        const error =
            document.getElementById(
                fieldId + "Error"
            );


        if (field) {

            field.classList.add(
                "input-error"
            );

        }


        if (error) {

            error.textContent =
                message;

        }

    }


    // ==========================================
    // CLEAR ERRORS
    // ==========================================

    function clearErrors() {

        const fields = [
            fullName,
            username,
            email,
            phone,
            address,
            city,
            district,
            password,
            confirmPassword,
            terms
        ];


        fields.forEach(function (field) {

            if (field) {

                field.classList.remove(
                    "input-error"
                );

            }

        });


        const errors = [
            "fullNameError",
            "usernameError",
            "emailError",
            "phoneError",
            "addressError",
            "cityError",
            "districtError",
            "passwordError",
            "confirmPasswordError",
            "termsError"
        ];


        errors.forEach(function (errorId) {

            const error =
                document.getElementById(errorId);


            if (error) {

                error.textContent = "";

            }

        });

    }

});