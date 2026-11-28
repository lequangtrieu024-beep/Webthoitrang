// ==========================================
// SHOPDUCK CHECKOUT JAVASCRIPT
// ==========================================

document.addEventListener("DOMContentLoaded", function () {
    const contextPath = document.body.dataset.contextPath || "";

    // ==========================================
    // 1. PAYMENT METHOD TOGGLE & WALLET SELECTOR
    // ==========================================
    const paymentItems = document.querySelectorAll(".payment-item");
    const paymentPanels = document.querySelectorAll(".payment-detail-card");
    const walletRadioInput = document.getElementById("walletRadioInput");
    const walletTypeInput = document.getElementById("walletTypeInput");
    const walletTabButtons = document.querySelectorAll(".wallet-tab-btn");
    const walletSubpanels = document.querySelectorAll(".wallet-subpanel");

    let currentSelectedWallet = (document.body.dataset.linkedWalletType && document.body.dataset.linkedWalletType.trim() !== "") 
                                ? document.body.dataset.linkedWalletType.trim().toLowerCase() 
                                : "momo";

    function selectWalletTab(walletName) {
        currentSelectedWallet = walletName;
        if (walletTypeInput) walletTypeInput.value = walletName;
        if (walletRadioInput) walletRadioInput.value = walletName;

        walletTabButtons.forEach(function (btn) {
            if (btn.dataset.wallet === walletName) {
                btn.classList.add("active");
            } else {
                btn.classList.remove("active");
            }
        });

        walletSubpanels.forEach(function (subpanel) {
            subpanel.classList.remove("active");
        });

        const targetSub = document.getElementById("subpanel-" + walletName);
        if (targetSub) {
            targetSub.classList.add("active");
        }
    }

    // Xử lý click chọn từng tab ví điện tử MoMo / ZaloPay / VNPAY
    walletTabButtons.forEach(function (btn) {
        btn.addEventListener("click", function (e) {
            e.stopPropagation();
            const wallet = btn.dataset.wallet;
            selectWalletTab(wallet);
            selectPaymentMethod("wallet");
        });
    });

    function selectPaymentMethod(method) {
        // Active radio & card
        paymentItems.forEach(function (item) {
            const input = item.querySelector('input[name="payment"]');
            if (item.dataset.method === method) {
                item.classList.add("active");
                if (input) {
                    input.checked = true;
                }
            } else {
                item.classList.remove("active");
            }
        });

        // Show panel
        paymentPanels.forEach(function (panel) {
            panel.classList.remove("active");
        });

        const targetPanel = document.getElementById("panel-" + method);
        if (targetPanel) {
            targetPanel.classList.add("active");
        }

        const placeBtn = document.getElementById("placeOrderButton");
        if (placeBtn) {
            if (method === "wallet") {
                placeBtn.innerHTML = '<span>THANH TOÁN BẰNG VÍ MOMO</span> <i class="bi bi-shield-check"></i>';
                placeBtn.style.background = "linear-gradient(135deg, #a50064 0%, #be185d 100%)";
                placeBtn.style.borderColor = "#831843";
            } else if (method === "momo") {
                placeBtn.innerHTML = '<span>TẠO ĐƠN &amp; QUÉT MÃ MOMO</span> <i class="bi bi-qr-code"></i>';
                placeBtn.style.background = "#a50064";
                placeBtn.style.borderColor = "#831843";
            } else if (method === "bank") {
                placeBtn.innerHTML = '<span>TẠO ĐƠN &amp; QUÉT MÃ QR</span> <i class="bi bi-arrow-right"></i>';
                placeBtn.style.background = "#0f172a";
                placeBtn.style.borderColor = "#0f172a";
            } else {
                placeBtn.innerHTML = '<span>ĐẶT HÀNG (COD)</span> <i class="bi bi-arrow-right"></i>';
                placeBtn.style.background = "#0f172a";
                placeBtn.style.borderColor = "#0f172a";
            }
        }
    }

    paymentItems.forEach(function (item) {
        item.addEventListener("click", function () {
            const method = item.dataset.method || "cod";
            selectPaymentMethod(method);
        });
    });

    // Khởi tạo phương thức thanh toán ban đầu theo radio đã check
    const initialPaymentRadio = document.querySelector('input[name="payment"]:checked');
    if (initialPaymentRadio) {
        selectPaymentMethod(initialPaymentRadio.value);
    } else {
        selectPaymentMethod("cod");
    }

    // ==========================================
    // 1.1 COPY TO CLIPBOARD
    // ==========================================
    document.addEventListener("click", function (e) {
        const copyBtn = e.target.closest(".btn-copy-code");
        if (!copyBtn) return;

        const textToCopy = copyBtn.getAttribute("data-copy");
        if (!textToCopy) return;

        navigator.clipboard.writeText(textToCopy).then(function () {
            const originalHtml = copyBtn.innerHTML;
            copyBtn.classList.add("copied");
            copyBtn.innerHTML = '<i class="bi bi-check2"></i> Đã sao chép!';

            setTimeout(function () {
                copyBtn.classList.remove("copied");
                copyBtn.innerHTML = originalHtml;
            }, 2000);
        }).catch(function (err) {
            console.error("Lỗi khi sao chép:", err);
        });
    });

    // ==========================================
    // 2. COUPON CODE (AJAX)
    // ==========================================
    const couponInput = document.getElementById("coupon");
    const applyCouponBtn = document.getElementById("applyCoupon");
    const couponMsg = document.getElementById("couponMessage");
    const discountRow = document.getElementById("discountRow");
    const discountValue = document.getElementById("discountValue");
    const grandTotalValue = document.getElementById("grandTotalValue");

    function updateQrCodesAmount(amountNumber, formattedTotal) {
        // Cập nhật text số tiền
        ["qrBankAmount", "qrMomoAmount", "qrZalopayAmount", "qrVnpayAmount"].forEach(function (id) {
            const el = document.getElementById(id);
            if (el) el.textContent = formattedTotal + "đ";
        });

        // Cập nhật ảnh VietQR MB Bank
        const vietqrImg = document.getElementById("vietqrImage");
        if (vietqrImg) {
            vietqrImg.src = "https://img.vietqr.io/image/MB-40020720059999-compact2.png?amount=" + amountNumber + "&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK";
        }

        // Cập nhật MoMo QR
        const momoImg = document.getElementById("momoQrImage");
        if (momoImg) {
            momoImg.src = "https://img.vietqr.io/image/971025-0774329190-compact2.png?amount=" + amountNumber + "&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK";
        }

        // Cập nhật ZaloPay QR
        const zalopayImg = document.getElementById("zalopayQrImage");
        if (zalopayImg) {
            zalopayImg.src = "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" + encodeURIComponent("zalopay://transfer?phone=0987654321&amount=" + amountNumber);
        }

        // Cập nhật VNPAY QR
        const vnpayImg = document.getElementById("vnpayQrImage");
        if (vnpayImg) {
            vnpayImg.src = "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" + encodeURIComponent("https://vnpay.vn/pay?merchant=SHOPDUCK&amount=" + amountNumber);
        }
    }

    if (applyCouponBtn && couponInput) {
        applyCouponBtn.addEventListener("click", function () {
            const code = couponInput.value.trim();

            if (!code) {
                if (couponMsg) {
                    couponMsg.style.display = "block";
                    couponMsg.style.color = "#ef4444";
                    couponMsg.textContent = "Vui lòng nhập mã giảm giá.";
                }
                return;
            }

            const formData = new URLSearchParams();
            formData.append("action", "coupon");
            formData.append("code", code);

            fetch(contextPath + "/cart", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: formData.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (couponMsg) {
                    couponMsg.style.display = "block";
                }

                if (data.success) {
                    couponMsg.style.color = "#10b981";
                    couponMsg.textContent = data.message;

                    if (discountRow) discountRow.style.display = "flex";
                    if (discountValue) discountValue.textContent = data.formattedDiscount;
                    if (grandTotalValue) grandTotalValue.textContent = data.formattedGrandTotal;

                    // Cập nhật các mã QR với số tiền mới
                    if (data.grandTotal) {
                        const rawAmount = Math.round(data.grandTotal);
                        updateQrCodesAmount(rawAmount, data.formattedGrandTotal);
                    }
                } else {
                    couponMsg.style.color = "#ef4444";
                    couponMsg.textContent = data.message;

                    if (discountRow) discountRow.style.display = "none";
                }
            })
            .catch(function (err) {
                console.error("Lỗi áp dụng mã giảm giá:", err);
            });
        });
    }

    // ==========================================
    // 3. FORM VALIDATION & DIRECT SUBMIT
    // ==========================================
    const checkoutForm = document.getElementById("checkoutForm");
    const placeOrderButton = document.getElementById("placeOrderButton");
    let isSubmitting = false;

    function handleCheckoutProcess(e) {
        if (e) {
            e.preventDefault();
        }
        if (isSubmitting) return;

        // Xóa lỗi cũ
        document.querySelectorAll(".form-group small").forEach(function (el) {
            el.textContent = "";
        });

        let valid = true;
        let firstInvalidInput = null;

        // 1. Họ và tên
        const fullname = document.getElementById("fullname");
        const fullnameError = document.getElementById("fullnameError");
        if (!fullname || fullname.value.trim() === "") {
            if (fullnameError) fullnameError.textContent = "Vui lòng nhập họ và tên.";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = fullname;
        }

        // 2. Số điện thoại
        const phone = document.getElementById("phone");
        const phoneError = document.getElementById("phoneError");
        if (!phone || phone.value.trim() === "") {
            if (phoneError) phoneError.textContent = "Vui lòng nhập số điện thoại.";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = phone;
        } else if (!/^[0-9]{10,11}$/.test(phone.value.trim())) {
            if (phoneError) phoneError.textContent = "Số điện thoại không hợp lệ (10-11 số).";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = phone;
        }

        // 3. Email
        const email = document.getElementById("email");
        const emailError = document.getElementById("emailError");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!email || email.value.trim() === "") {
            if (emailError) emailError.textContent = "Vui lòng nhập email.";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = email;
        } else if (!emailRegex.test(email.value.trim())) {
            if (emailError) emailError.textContent = "Địa chỉ email không hợp lệ.";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = email;
        }

        // 4. Địa chỉ
        const address = document.getElementById("address");
        const addressError = document.getElementById("addressError");
        if (!address || address.value.trim() === "") {
            if (addressError) addressError.textContent = "Vui lòng nhập địa chỉ nhận hàng.";
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = address;
        }

        // 5. Tỉnh/Thành phố
        const city = document.getElementById("city");
        if (!city || city.value.trim() === "") {
            alert("Vui lòng chọn Tỉnh / Thành phố.");
            valid = false;
            if (!firstInvalidInput) firstInvalidInput = city;
        }

        if (!valid) {
            if (firstInvalidInput) {
                firstInvalidInput.focus();
                firstInvalidInput.scrollIntoView({ behavior: "smooth", block: "center" });
            }
            return false;
        }

        // Kiểm tra phương thức thanh toán đã chọn
        const selectedPaymentRadio = document.querySelector('input[name="payment"]:checked');
        const selectedPayment = selectedPaymentRadio ? selectedPaymentRadio.value.toLowerCase() : "cod";

        isSubmitting = true;

        if (placeOrderButton) {
            placeOrderButton.disabled = true;
            placeOrderButton.style.opacity = "0.85";
            placeOrderButton.style.cursor = "not-allowed";

            if (selectedPayment === "momo" || selectedPayment === "momo_gateway" || selectedPayment === "wallet") {
                const hasLinkedWallet = document.body.dataset.linkedWallet === "true";
                if (hasLinkedWallet) {
                    placeOrderButton.innerHTML = `
                        <span>ĐANG TRỪ TIỀN VÍ MOMO...</span>
                        <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;animation:qrSpin 0.8s linear infinite;display:inline-block;margin-left:8px;"></span>
                    `;
                } else {
                    placeOrderButton.innerHTML = `
                        <span>ĐANG KẾT NỐI CỔNG MOMO...</span>
                        <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;animation:qrSpin 0.8s linear infinite;display:inline-block;margin-left:8px;"></span>
                    `;
                }
            } else if (selectedPayment === "bank") {
                placeOrderButton.innerHTML = `
                    <span>ĐANG TẠO ĐƠN & TẢI MÃ QR...</span>
                    <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;animation:qrSpin 0.8s linear infinite;display:inline-block;margin-left:8px;"></span>
                `;
            } else {
                placeOrderButton.innerHTML = `
                    <span>ĐANG ĐẶT HÀNG...</span>
                    <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;animation:qrSpin 0.8s linear infinite;display:inline-block;margin-left:8px;"></span>
                `;
            }
        }

        if (checkoutForm) {
            checkoutForm.submit();
        }
    }

    if (placeOrderButton) {
        placeOrderButton.addEventListener("click", handleCheckoutProcess);
    }

    if (checkoutForm) {
        checkoutForm.addEventListener("submit", handleCheckoutProcess);
    }

    window.addEventListener("pageshow", function () {
        isSubmitting = false;
        if (placeOrderButton) {
            placeOrderButton.disabled = false;
            placeOrderButton.style.opacity = "1";
            placeOrderButton.style.cursor = "pointer";
            const currentSelected = document.querySelector('input[name="payment"]:checked');
            if (currentSelected) {
                selectPaymentMethod(currentSelected.value);
            }
        }
    });

    // ==========================================
    // 4. QR PAYMENT MODAL CONTROLLER
    // ==========================================
    window.isQrPaidConfirmed = false;
    let isSuccessTriggered = false;

    function playSuccessChime() {
        try {
            const AudioContext = window.AudioContext || window.webkitAudioContext;
            if (!AudioContext) return;
            const ctx = new AudioContext();
            const osc = ctx.createOscillator();
            const gain = ctx.createGain();
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.type = 'sine';
            osc.frequency.setValueAtTime(659.25, ctx.currentTime); // E5
            osc.frequency.exponentialRampToValueAtTime(1318.51, ctx.currentTime + 0.15); // E6
            gain.gain.setValueAtTime(0.25, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.7);
            osc.start();
            osc.stop(ctx.currentTime + 0.7);
        } catch (e) {
            console.log("Audio:", e);
        }
    }

    function triggerPaymentSuccess() {
        if (isSuccessTriggered) return;
        isSuccessTriggered = true;

        playSuccessChime();

        const modalBody = document.querySelector("#qrPaymentModal .shopduck-modal-body");
        const modalFooter = document.getElementById("qrModalFooter");
        const successOverlay = document.getElementById("qrSuccessOverlay");

        if (modalBody) modalBody.style.display = "none";
        if (modalFooter) modalFooter.style.display = "none";
        if (successOverlay) successOverlay.style.display = "block";

        window.isQrPaidConfirmed = true;

        if (placeOrderButton) {
            placeOrderButton.disabled = true;
            placeOrderButton.innerHTML = `
                <span>ĐANG GỬI ĐƠN HÀNG...</span>
                <span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span>
            `;
        }

        // Tự động submit form sau 1.2s
        setTimeout(function () {
            if (checkoutForm) {
                checkoutForm.submit();
            }
        }, 1200);
    }

    window.openQrPaymentModal = function () {
        const modal = document.getElementById("qrPaymentModal");
        if (!modal) return;

        isSuccessTriggered = false;

        // Reset hiển thị ban đầu
        const modalBody = document.querySelector("#qrPaymentModal .shopduck-modal-body");
        const modalFooter = document.getElementById("qrModalFooter");
        const successOverlay = document.getElementById("qrSuccessOverlay");

        if (modalBody) modalBody.style.display = "block";
        if (modalFooter) modalFooter.style.display = "flex";
        if (successOverlay) successOverlay.style.display = "none";

        const grandTotalEl = document.getElementById("grandTotalValue");
        const modalAmtEl = document.getElementById("modalQrAmountText");
        const modalMemoEl = document.getElementById("modalQrMemoText");
        const phoneInput = document.getElementById("phone");

        if (grandTotalEl && modalAmtEl) {
            modalAmtEl.textContent = grandTotalEl.textContent;
        }

        const phoneVal = phoneInput ? phoneInput.value.trim() : "";
        if (modalMemoEl) {
            modalMemoEl.textContent = "SHOPDUCK " + (phoneVal ? phoneVal.slice(-6) : "");
        }

        const totalNum = parseInt((grandTotalEl ? grandTotalEl.textContent : "").replace(/\D/g, "")) || 0;
        const modalQrImg = document.getElementById("modalQrCodeImg");
        if (modalQrImg && totalNum > 0) {
            modalQrImg.src = "https://img.vietqr.io/image/MB-40020720059999-compact2.png?amount=" + totalNum + "&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK" + (phoneVal ? phoneVal.slice(-4) : "");
        }

        modal.style.display = "flex";
    };

    window.closeQrPaymentModal = function () {
        const modal = document.getElementById("qrPaymentModal");
        if (modal) modal.style.display = "none";
    };

    let showingDuckQr = false;
    window.toggleDuckQrView = function () {
        const qrStandard = document.getElementById("modalQrCodeImg");
        const qrDuck = document.getElementById("modalOriginalDuckQrImg");
        const btnText = document.getElementById("toggleQrBtnText");
        if (!qrStandard || !qrDuck) return;

        showingDuckQr = !showingDuckQr;
        if (showingDuckQr) {
            qrStandard.style.display = "none";
            qrDuck.style.display = "block";
            if (btnText) btnText.textContent = "Xem mã VietQR số tiền chính xác";
        } else {
            qrStandard.style.display = "block";
            qrDuck.style.display = "none";
            if (btnText) btnText.textContent = "Xem ảnh QR gốc chú vịt ShopDuck";
        }
    };

    const btnConfirmQrPaid = document.getElementById("btnConfirmQrPaid");
    if (btnConfirmQrPaid) {
        btnConfirmQrPaid.addEventListener("click", function () {
            btnConfirmQrPaid.disabled = true;
            btnConfirmQrPaid.innerHTML = '<span class="spinner-border spinner-border-sm" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;animation:qrSpin 0.8s linear infinite;display:inline-block;"></span> Đang xác nhận...';
            triggerPaymentSuccess();
        });
    }

    // ==========================================
    // 5. UNLINK & LINK REAL WALLET CONTROLLER
    // ==========================================
    window.unlinkWallet = function () {
        if (!confirm("Bạn có chắc chắn muốn hủy liên kết Ví MoMo này không?")) return;
        const formData = new URLSearchParams();
        formData.append("action", "unlink");
        formData.append("ajax", "1");

        fetch(contextPath + "/link-wallet", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: formData.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (data.success) {
                window.location.reload();
            } else {
                alert(data.message || "Lỗi khi hủy liên kết!");
            }
        })
        .catch(function (err) {
            console.error(err);
            window.location.reload();
        });
    };

    window.submitLinkWallet = function () {
        const phoneInput = document.getElementById("linkWalletPhone");
        const nameInput = document.getElementById("linkWalletName");
        const balanceSelect = document.getElementById("linkWalletBalance");

        const phone = phoneInput ? phoneInput.value.trim() : "";
        const name = nameInput ? nameInput.value.trim() : "";
        const balance = balanceSelect ? balanceSelect.value : "2500000";

        if (!phone) {
            alert("Vui lòng nhập số điện thoại Ví MoMo!");
            if (phoneInput) phoneInput.focus();
            return;
        }
        if (!name) {
            alert("Vui lòng nhập tên chủ Ví MoMo!");
            if (nameInput) nameInput.focus();
            return;
        }

        const formData = new URLSearchParams();
        formData.append("walletType", "momo");
        formData.append("phone", phone);
        formData.append("accountName", name);
        formData.append("initialBalance", balance);
        formData.append("ajax", "1");

        fetch(contextPath + "/link-wallet", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: formData.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (data.success) {
                window.location.reload();
            } else {
                alert(data.message || "Lỗi khi liên kết ví!");
            }
        })
        .catch(function (err) {
            console.error(err);
            window.location.reload();
        });
    };

    // ==========================================
    // 5. COUPON & VOUCHER SYSTEM
    // ==========================================
    window.applyVoucherCode = function (code) {
        const input = document.getElementById("coupon");
        if (input) {
            input.value = code;
        }
        window.submitApplyCoupon();
    };

    window.submitApplyCoupon = function () {
        const input = document.getElementById("coupon");
        const msg = document.getElementById("couponMessage");
        const btn = document.getElementById("applyCoupon");
        const subtotalEl = document.getElementById("subtotalValue");
        const discountRow = document.getElementById("discountRow");
        const discountValue = document.getElementById("discountValue");
        const grandTotalValue = document.getElementById("grandTotalValue");
        const badge = document.getElementById("appliedCouponBadge");
        const badgeCode = document.getElementById("appliedCodeText");

        const code = input ? input.value.trim().toUpperCase() : "";
        const subtotal = subtotalEl && subtotalEl.dataset.subtotal ? subtotalEl.dataset.subtotal : "";

        if (!code) {
            if (msg) {
                msg.style.display = "block";
                msg.style.color = "#dc2626";
                msg.innerHTML = '<i class="bi bi-exclamation-circle-fill"></i> Vui lòng nhập mã giảm giá!';
            }
            return;
        }

        if (btn) {
            btn.disabled = true;
            btn.innerHTML = 'Đang kiểm tra...';
        }

        const params = new URLSearchParams();
        params.append("action", "apply");
        params.append("code", code);
        params.append("subtotal", subtotal);

        fetch(contextPath + "/api/coupon", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: params.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (btn) {
                btn.disabled = false;
                btn.innerHTML = 'Áp dụng';
            }

            if (data.success) {
                if (msg) {
                    msg.style.display = "block";
                    msg.style.color = "#16a34a";
                    msg.innerHTML = '<i class="bi bi-check-circle-fill"></i> ' + data.message;
                }

                if (discountRow) discountRow.style.display = "flex";
                if (discountValue) discountValue.textContent = data.discountFormatted;
                if (grandTotalValue) grandTotalValue.textContent = data.grandTotalFormatted;

                if (badge && badgeCode) {
                    badgeCode.textContent = data.code;
                    badge.style.display = "flex";
                }

                // Cập nhật trạng thái các nút thẻ voucher
                document.querySelectorAll(".btn-apply-voucher").forEach(function (b) {
                    if (b.dataset.code === data.code) {
                        b.innerHTML = '<i class="bi bi-check2"></i> Đang dùng';
                        b.style.background = "#dcfce7";
                        b.style.color = "#15803d";
                        b.style.borderColor = "#86efac";
                    } else {
                        b.innerHTML = 'Áp dụng';
                        b.style.background = "#f8fafc";
                        b.style.color = "#0f172a";
                        b.style.borderColor = "#cbd5e1";
                    }
                });
            } else {
                if (msg) {
                    msg.style.display = "block";
                    msg.style.color = "#dc2626";
                    msg.innerHTML = '<i class="bi bi-exclamation-circle-fill"></i> ' + data.message;
                }
            }
        })
        .catch(function (err) {
            if (btn) {
                btn.disabled = false;
                btn.innerHTML = 'Áp dụng';
            }
            if (msg) {
                msg.style.display = "block";
                msg.style.color = "#dc2626";
                msg.innerHTML = '<i class="bi bi-exclamation-circle-fill"></i> Lỗi kết nối kiểm tra mã: ' + err;
            }
        });
    };

    window.removeCoupon = function () {
        const input = document.getElementById("coupon");
        const msg = document.getElementById("couponMessage");
        const discountRow = document.getElementById("discountRow");
        const grandTotalValue = document.getElementById("grandTotalValue");
        const badge = document.getElementById("appliedCouponBadge");

        const params = new URLSearchParams();
        params.append("action", "remove");

        fetch(contextPath + "/api/coupon", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: params.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (input) input.value = "";
            if (msg) {
                msg.style.display = "block";
                msg.style.color = "#64748b";
                msg.innerHTML = '<i class="bi bi-info-circle"></i> ' + (data.message || 'Đã gỡ mã giảm giá');
                setTimeout(function () { msg.style.display = "none"; }, 2500);
            }
            if (discountRow) discountRow.style.display = "none";
            if (grandTotalValue && data.grandTotalFormatted) {
                grandTotalValue.textContent = data.grandTotalFormatted;
            }
            if (badge) badge.style.display = "none";

            document.querySelectorAll(".btn-apply-voucher").forEach(function (b) {
                b.innerHTML = 'Áp dụng';
                b.style.background = "#f8fafc";
                b.style.color = "#0f172a";
                b.style.borderColor = "#cbd5e1";
            });
        })
        .catch(function (err) {
            console.error(err);
        });
    };

    // ==========================================
    // DYNAMIC DISTRICT SELECTOR FOR CHECKOUT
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

    const checkoutCity = document.getElementById("city");
    const checkoutDistrict = document.getElementById("district");
    if (checkoutCity && checkoutDistrict) {
        checkoutCity.addEventListener("change", function () {
            const selectedCity = checkoutCity.value;
            checkoutDistrict.innerHTML = "";
            const list = DISTRICT_MAP[selectedCity] || [
                "Quận / Huyện trung tâm", "Quận / Huyện ngoại thành", "Khu vực khác"
            ];
            list.forEach(function (d) {
                const opt = document.createElement("option");
                opt.value = d;
                opt.textContent = d;
                checkoutDistrict.appendChild(opt);
            });
        });
    }
});