// SHOPDUCK MAIN JAVASCRIPT

document.addEventListener("DOMContentLoaded", function () {
    const contextPath = window.contextPath || document.body.dataset.contextPath || "";

    // =========================
    // TOAST NOTIFICATION
    // =========================
    function showToast(message, isSuccess = true) {
        let container = document.getElementById("shopduckToastContainer");
        if (!container) {
            container = document.createElement("div");
            container.id = "shopduckToastContainer";
            container.style.cssText = "position: fixed; bottom: 25px; right: 25px; z-index: 99999; display: flex; flex-direction: column; gap: 10px; pointer-events: none;";
            document.body.appendChild(container);
        }

        const toast = document.createElement("div");
        toast.style.cssText = "pointer-events: auto; background: #111; color: #fff; padding: 14px 20px; border-radius: 8px; font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 12px; box-shadow: 0 8px 30px rgba(0,0,0,0.25); transform: translateY(20px); opacity: 0; transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);";

        const icon = isSuccess ? '<i class="bi bi-bag-check-fill" style="color: #10b981; font-size: 18px;"></i>' : '<i class="bi bi-exclamation-circle-fill" style="color: #ef4444; font-size: 18px;"></i>';
        toast.innerHTML = icon + '<span>' + message + '</span>';

        container.appendChild(toast);

        setTimeout(function () {
            toast.style.transform = "translateY(0)";
            toast.style.opacity = "1";
        }, 10);

        setTimeout(function () {
            toast.style.transform = "translateY(20px)";
            toast.style.opacity = "0";
            setTimeout(function () {
                toast.remove();
            }, 300);
        }, 3000);
    }

    // =========================
    // MOBILE MENU
    // =========================
    const mobileMenuButton = document.getElementById("mobileMenuButton");
    const mainNav = document.getElementById("mainNav");

    if (mobileMenuButton && mainNav) {
        mobileMenuButton.addEventListener("click", function () {
            mainNav.classList.toggle("active");
        });
    }

    // =========================
    // ADD TO CART (INDEX PAGE)
    // =========================
    const cartButtons = document.querySelectorAll(".add-cart");

    cartButtons.forEach(function (button) {
        button.addEventListener("click", function (e) {
            e.preventDefault();
            e.stopPropagation();

            const productId = button.dataset.productId;
            if (!productId) return;

            const originalHtml = button.innerHTML;
            button.disabled = true;
            button.innerHTML = '<span class="spinner-border spinner-border-sm" style="width: 14px; height: 14px; border: 2px solid currentColor; border-top-color: transparent; border-radius: 50%; display: inline-block; animation: spin 0.6s linear infinite;"></span>';

            const formData = new URLSearchParams();
            formData.append("action", "add");
            formData.append("productId", productId);
            formData.append("quantity", "1");

            fetch(contextPath + "/cart", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: formData.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                button.disabled = false;
                button.innerHTML = originalHtml;

                if (data.success) {
                    document.querySelectorAll(".cart-badge").forEach(function (badge) {
                        badge.textContent = data.cartCount;
                        badge.style.transform = "scale(1.3)";
                        setTimeout(function () { badge.style.transform = "scale(1)"; }, 200);
                    });
                    showToast("Đã thêm \"" + (data.productName || "Sản phẩm") + "\" vào giỏ hàng!");
                } else if (data.requireLogin) {
                    showToast(data.message || "Vui lòng đăng nhập để thêm vào giỏ hàng!", false);
                    setTimeout(function () {
                        const currentUrl = window.location.pathname + window.location.search;
                        window.location.href = contextPath + "/login?redirect=" + encodeURIComponent(currentUrl) + "&msg=need_login";
                    }, 1200);
                } else {
                    showToast(data.message || "Không thể thêm vào giỏ hàng!", false);
                }
            })
            .catch(function (err) {
                console.error("Lỗi thêm vào giỏ hàng:", err);
                button.disabled = false;
                button.innerHTML = originalHtml;
                showToast("Lỗi kết nối máy chủ, vui lòng thử lại!", false);
            });
        });
    });

    // =========================
    // SEARCH FORM
    // =========================
    const headerSearchForm = document.getElementById("headerSearchForm");
    const headerSearchInput = document.getElementById("headerSearchInput");

    if (headerSearchForm && headerSearchInput) {
        headerSearchForm.addEventListener("submit", function (e) {
            if (!headerSearchInput.value.trim()) {
                e.preventDefault();
                headerSearchInput.focus();
            }
        });
    }

    // =====================================================
    // HERO BANNER SLIDER (CHUYỂN ĐỘNG QUA LẠI CHUẨN ATINO)
    // =====================================================
    const heroSwiperEl = document.getElementById("heroSwiper");
    if (heroSwiperEl && typeof Swiper !== "undefined") {
        const heroSwiper = new Swiper("#heroSwiper", {
            loop: true,
            speed: 850,
            autoplay: {
                delay: 3500,
                disableOnInteraction: false,
                pauseOnMouseEnter: true
            },
            navigation: {
                nextEl: ".hero-swiper-next",
                prevEl: ".hero-swiper-prev"
            },
            pagination: {
                el: ".hero-swiper-pagination",
                clickable: true
            },
            grabCursor: true,
            effect: "slide"
        });
    }
});