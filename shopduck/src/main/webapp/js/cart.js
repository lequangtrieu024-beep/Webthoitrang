// =====================================================
// SHOPDUCK CART JAVASCRIPT (Realtime AJAX, Selection & Modern UI)
// =====================================================

document.addEventListener("DOMContentLoaded", function () {
    const contextPath = document.body.dataset.contextPath || "";
    const cartBadge = document.getElementById("headerCartBadge");
    const titleCartCount = document.getElementById("titleCartCount");
    const cartContent = document.getElementById("cartContent");
    const emptyCart = document.getElementById("emptyCart");
    const subtotalEl = document.getElementById("subtotal");
    const shippingEl = document.getElementById("shipping");
    const grandTotalEl = document.getElementById("grandTotal");
    const freeshipBox = document.getElementById("freeshipBox");
    const selectAllCheckbox = document.getElementById("selectAllCheckbox");
    const checkoutButton = document.getElementById("checkoutButton");
    const selectedCountEl = document.getElementById("selectedCount");
    const totalItemsCountEl = document.getElementById("totalItemsCount");
    const btnSelectedCountEl = document.getElementById("btnSelectedCount");
    const summarySelectedCountEl = document.getElementById("summarySelectedCount");

    // Helper format tiền tệ VNĐ
    function formatMoney(num) {
        return Math.round(Number(num) || 0).toLocaleString("vi-VN") + "đ";
    }

    // Cập nhật số lượng Badge trên Header và Tiêu đề
    function updateBadge(count) {
        if (cartBadge) {
            cartBadge.textContent = count;
        }
        const allBadges = document.querySelectorAll(".cart-badge");
        allBadges.forEach(function (b) {
            b.textContent = count;
        });

        if (titleCartCount) {
            titleCartCount.textContent = count + " món";
        }
    }

    // Cập nhật thanh tiến trình Miễn phí vận chuyển (Freeship bar) theo số tiền các món ĐÃ CHỌN
    function updateFreeshipProgress(totalAmount) {
        if (!freeshipBox) return;
        const threshold = 500000;
        const remaining = threshold - totalAmount;

        if (totalAmount <= 0) {
            freeshipBox.className = "freeship-box";
            freeshipBox.innerHTML = `
                <div class="freeship-text">
                    <i class="bi bi-truck"></i> Mua từ <strong>${formatMoney(threshold)}</strong> để được <strong>FREESHIP</strong>!
                </div>
                <div class="freeship-progress-bar">
                    <div class="freeship-progress-fill" style="width: 0%;"></div>
                </div>
            `;
        } else if (remaining <= 0) {
            freeshipBox.className = "freeship-box freeship-achieved";
            freeshipBox.innerHTML = `
                <div class="freeship-icon">
                    <i class="bi bi-gift-fill"></i>
                </div>
                <div class="freeship-content">
                    <strong>Miễn phí vận chuyển!</strong>
                    <span>Đơn hàng của bạn đủ điều kiện Freeship toàn quốc 🎉</span>
                </div>
            `;
        } else {
            const pct = Math.min(100, Math.max(0, (totalAmount / threshold) * 100));
            freeshipBox.className = "freeship-box";
            freeshipBox.innerHTML = `
                <div class="freeship-text">
                    <i class="bi bi-truck"></i> Mua thêm <strong>${formatMoney(remaining)}</strong> để được <strong>FREESHIP</strong>!
                </div>
                <div class="freeship-progress-bar">
                    <div class="freeship-progress-fill" style="width: ${pct.toFixed(1)}%;"></div>
                </div>
            `;
        }
    }

    // Cập nhật phí vận chuyển với badge đẹp
    function updateShippingUI(fee, formattedFee) {
        if (!shippingEl) return;
        if (fee === 0 && formattedFee === "Miễn phí") {
            shippingEl.innerHTML = `<span class="badge-freeship"><i class="bi bi-check-circle-fill"></i> Miễn phí</span>`;
        } else {
            shippingEl.textContent = formattedFee;
        }
    }

    // =====================================================
    // HÀM TÍNH TOÁN LẠI TỔNG TIỀN DỰA TRÊN CÁC MÓN ĐÃ CHỌN
    // =====================================================
    function recalculateSelectedTotals() {
        const itemRows = document.querySelectorAll(".cart-item");
        const allCheckboxes = document.querySelectorAll(".cart-item-checkbox");
        const totalItems = allCheckboxes.length;
        let selectedCount = 0;
        let selectedSubtotal = 0;

        allCheckboxes.forEach(function (cb) {
            const row = cb.closest(".cart-item");
            if (cb.checked) {
                selectedCount++;
                if (row) {
                    row.classList.remove("item-unselected");
                    const subtotal = parseFloat(row.dataset.subtotal) || 0;
                    selectedSubtotal += subtotal;
                }
            } else {
                if (row) {
                    row.classList.add("item-unselected");
                }
            }
        });

        // 1. Cập nhật các nhãn số lượng đã chọn
        if (selectedCountEl) selectedCountEl.textContent = selectedCount;
        if (totalItemsCountEl) totalItemsCountEl.textContent = totalItems;
        if (btnSelectedCountEl) btnSelectedCountEl.textContent = selectedCount;
        if (summarySelectedCountEl) summarySelectedCountEl.textContent = selectedCount;

        // 2. Cập nhật trạng thái Master Checkbox
        if (selectAllCheckbox) {
            if (totalItems === 0) {
                selectAllCheckbox.checked = false;
                selectAllCheckbox.indeterminate = false;
            } else if (selectedCount === totalItems) {
                selectAllCheckbox.checked = true;
                selectAllCheckbox.indeterminate = false;
            } else if (selectedCount > 0) {
                selectAllCheckbox.checked = false;
                selectAllCheckbox.indeterminate = true;
            } else {
                selectAllCheckbox.checked = false;
                selectAllCheckbox.indeterminate = false;
            }
        }

        // 3. Tính phí vận chuyển theo số tiền sản phẩm được chọn
        let shippingFee = 0;
        let formattedShipping = "0đ";
        if (selectedCount === 0) {
            shippingFee = 0;
            formattedShipping = "0đ";
        } else if (selectedSubtotal >= 500000) {
            shippingFee = 0;
            formattedShipping = "Miễn phí";
        } else {
            shippingFee = 30000;
            formattedShipping = "30.000đ";
        }

        const grandTotal = selectedCount > 0 ? (selectedSubtotal + shippingFee) : 0;

        // 4. Cập nhật giao diện tóm tắt
        if (subtotalEl) subtotalEl.textContent = formatMoney(selectedSubtotal);
        updateShippingUI(shippingFee, formattedShipping);
        if (grandTotalEl) grandTotalEl.textContent = formatMoney(grandTotal);

        // 5. Cập nhật thanh tiến trình Freeship
        updateFreeshipProgress(selectedSubtotal);

        // 6. Cập nhật trạng thái nút thanh toán
        if (checkoutButton) {
            if (selectedCount === 0) {
                checkoutButton.classList.add("disabled");
                checkoutButton.title = "Vui lòng chọn ít nhất 1 sản phẩm để tiến hành thanh toán";
            } else {
                checkoutButton.classList.remove("disabled");
                checkoutButton.removeAttribute("title");
            }
        }
    }

    // =====================================================
    // SỰ KIỆN CHỌN TẤT CẢ (MASTER CHECKBOX)
    // =====================================================
    if (selectAllCheckbox) {
        selectAllCheckbox.addEventListener("change", function () {
            const isChecked = this.checked;
            const allCheckboxes = document.querySelectorAll(".cart-item-checkbox");
            allCheckboxes.forEach(function (cb) {
                cb.checked = isChecked;
            });
            recalculateSelectedTotals();
        });
    }

    // =====================================================
    // SỰ KIỆN CLICK NÚT TIẾN HÀNH THANH TOÁN
    // =====================================================
    if (checkoutButton) {
        checkoutButton.addEventListener("click", function (e) {
            e.preventDefault();
            const checkedBoxes = document.querySelectorAll(".cart-item-checkbox:checked");
            if (checkedBoxes.length === 0) {
                alert("Vui lòng tích chọn ít nhất 1 sản phẩm trong giỏ hàng để tiến hành thanh toán!");
                return;
            }

            const params = new URLSearchParams();
            checkedBoxes.forEach(function (cb) {
                params.append("selectedItem", cb.value);
            });

            // Chuyển hướng sang trang thanh toán kèm danh sách các sản phẩm đã chọn
            window.location.href = contextPath + "/checkout?" + params.toString();
        });
    }

    // =====================================================
    // XỬ LÝ SỰ KIỆN TRÊN DANH SÁCH GIỎ HÀNG (EVENT DELEGATION)
    // =====================================================
    const cartItemsList = document.getElementById("cartItemsList");
    if (cartItemsList) {
        // Thay đổi checkbox từng món
        cartItemsList.addEventListener("change", function (e) {
            if (e.target.classList.contains("cart-item-checkbox")) {
                recalculateSelectedTotals();
                return;
            }

            // Thay đổi ô input số lượng
            const input = e.target.closest("input[type='number']");
            if (input) {
                const itemKey = input.dataset.itemKey;
                const itemRow = input.closest(".cart-item");
                let qty = parseInt(input.value) || 1;
                let min = parseInt(input.min) || 1;
                let max = parseInt(input.max) || 99;

                if (qty < min) qty = min;
                if (qty > max) {
                    qty = max;
                    alert("Số lượng đã đạt giới hạn tồn kho hiện có (" + max + ").");
                }
                input.value = qty;
                updateCartQuantity(itemKey, qty, input, itemRow);
            }
        });

        // Click các nút tăng/giảm/xóa
        cartItemsList.addEventListener("click", function (e) {
            // 1. NÚT GIẢM SỐ LƯỢNG (-)
            const minusBtn = e.target.closest(".quantity-minus");
            if (minusBtn) {
                const itemKey = minusBtn.dataset.itemKey;
                const itemRow = minusBtn.closest(".cart-item");
                const input = itemRow.querySelector("input[type='number']");
                let qty = parseInt(input.value) || 1;

                if (qty > 1) {
                    updateCartQuantity(itemKey, qty - 1, input, itemRow);
                }
                return;
            }

            // 2. NÚT TĂNG SỐ LƯỢNG (+)
            const plusBtn = e.target.closest(".quantity-plus");
            if (plusBtn) {
                const itemKey = plusBtn.dataset.itemKey;
                const itemRow = plusBtn.closest(".cart-item");
                const input = itemRow.querySelector("input[type='number']");
                let qty = parseInt(input.value) || 1;
                let max = parseInt(input.max) || 99;

                if (qty < max) {
                    updateCartQuantity(itemKey, qty + 1, input, itemRow);
                } else {
                    alert("Số lượng đã đạt giới hạn tồn kho hiện có (" + max + ").");
                }
                return;
            }

            // 3. NÚT XÓA SẢN PHẨM
            const removeBtn = e.target.closest(".remove-product");
            if (removeBtn) {
                const itemKey = removeBtn.dataset.itemKey;
                const itemRow = removeBtn.closest(".cart-item");

                if (!confirm("Bạn có chắc chắn muốn xóa sản phẩm này khỏi giỏ hàng?")) {
                    return;
                }

                removeCartItem(itemKey, itemRow);
                return;
            }
        });

        cartItemsList.addEventListener("keydown", function (e) {
            if (e.key === "Enter") {
                const input = e.target.closest("input[type='number']");
                if (input) {
                    input.blur();
                }
            }
        });
    }

    // AJAX Cập nhật số lượng
    function updateCartQuantity(itemKey, newQty, inputEl, itemRow) {
        const formData = new URLSearchParams();
        formData.append("action", "update");
        formData.append("itemKey", itemKey);
        formData.append("quantity", newQty);

        fetch(contextPath + "/cart", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
            },
            body: formData.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (data.success) {
                inputEl.value = newQty;

                // Cập nhật thành tiền của món đó
                const totalItemEl = itemRow.querySelector(".cart-item-total");
                if (totalItemEl && data.formattedItemSubtotal) {
                    totalItemEl.textContent = data.formattedItemSubtotal;
                }

                // Cập nhật data-subtotal của dòng để tính toán chính xác
                if (typeof data.itemSubtotal !== "undefined") {
                    itemRow.dataset.subtotal = data.itemSubtotal;
                }

                // Tính toán lại tổng tiền theo các món được chọn
                recalculateSelectedTotals();

                updateBadge(data.cartCount);

                if (data.isEmpty) {
                    showEmptyCart();
                }
            } else {
                alert(data.message || "Không thể cập nhật số lượng!");
            }
        })
        .catch(function (err) {
            console.error("Lỗi cập nhật giỏ hàng:", err);
        });
    }

    // AJAX Xóa sản phẩm
    function removeCartItem(itemKey, itemRow) {
        const formData = new URLSearchParams();
        formData.append("action", "remove");
        formData.append("itemKey", itemKey);

        fetch(contextPath + "/cart", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
            },
            body: formData.toString()
        })
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (data.success) {
                // Hiệu ứng mờ dần rồi xóa
                itemRow.style.transition = "all 0.3s cubic-bezier(0.4, 0, 0.2, 1)";
                itemRow.style.opacity = "0";
                itemRow.style.transform = "translateX(20px)";
                setTimeout(function () {
                    itemRow.remove();

                    // Tính toán lại tổng tiền theo các món còn lại được chọn
                    recalculateSelectedTotals();

                    updateBadge(data.cartCount);

                    if (data.isEmpty) {
                        showEmptyCart();
                    }
                }, 300);
            } else {
                alert(data.message || "Không thể xóa sản phẩm!");
            }
        })
        .catch(function (err) {
            console.error("Lỗi xóa sản phẩm:", err);
        });
    }

    function showEmptyCart() {
        if (cartContent) cartContent.style.display = "none";
        if (emptyCart) emptyCart.style.display = "block";
    }

    // Khởi tạo tính toán ban đầu khi trang vừa tải
    recalculateSelectedTotals();
});