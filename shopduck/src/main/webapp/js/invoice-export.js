/**
 * SHOPDUCK LUXURY — INVOICE EXPORT & IMAGE GENERATION ENGINE
 * Xuất hóa đơn / phiếu bán hàng ra file ảnh PNG chất lượng cao (HD - 2x Retina)
 */

(function (window) {
    "use strict";

    // =========================================================
    // 1. CHUYỂN ĐỔI SỐ TIỀN THÀNH CHỮ TIẾNG VIỆT
    // =========================================================
    const UNITS = ["", "nghìn", "triệu", "tỷ", "nghìn tỷ", "triệu tỷ"];
    const DIGITS = ["không", "một", "hai", "ba", "bốn", "năm", "sáu", "bảy", "tám", "chín"];

    function readGroup(group, showZeroHundred) {
        group = Math.floor(Math.abs(Number(group) || 0)) % 1000;
        let h = Math.floor(group / 100);
        let t = Math.floor((group % 100) / 10);
        let u = group % 10;
        let res = "";

        if (h > 0 || showZeroHundred) {
            res += DIGITS[h] + " trăm ";
        }

        if (t === 0) {
            if ((h > 0 || showZeroHundred) && u > 0) {
                res += "lẻ ";
            }
        } else if (t === 1) {
            res += "mười ";
        } else {
            res += DIGITS[t] + " mươi ";
        }

        if (u === 1) {
            if (t > 1) {
                res += "mốt ";
            } else {
                res += "một ";
            }
        } else if (u === 5) {
            if (t > 0) {
                res += "lăm ";
            } else {
                res += "năm ";
            }
        } else if (u > 0) {
            res += DIGITS[u] + " ";
        }

        return res.trim();
    }

    function readMoneyVietnamese(num) {
        if (num === null || num === undefined) return "Không đồng";
        if (typeof num === "string") {
            // Xóa bỏ toàn bộ ký tự không phải chữ số để tránh lỗi parseInt("1,520,000") trả về 1
            num = num.replace(/\D/g, "");
        }
        num = parseInt(num, 10);
        if (isNaN(num) || num === 0) return "Không đồng";

        let str = "";
        let groups = [];
        let temp = Math.abs(num);

        while (temp > 0) {
            groups.push(temp % 1000);
            temp = Math.floor(temp / 1000);
        }

        for (let i = groups.length - 1; i >= 0; i--) {
            let grp = groups[i];
            if (grp > 0) {
                let showZeroHundred = (i < groups.length - 1);
                let grpStr = readGroup(grp, showZeroHundred);
                str += grpStr + " " + UNITS[i] + " ";
            }
        }

        str = str.trim() + " đồng chẵn";
        // Viết hoa chữ cái đầu tiên
        str = str.charAt(0).toUpperCase() + str.slice(1);
        return str.replace(/\s+/g, " ");
    }


    // =========================================================
    // 2. HELPER ĐỊNH DẠNG
    // =========================================================
    function formatMoney(amount) {
        if (!amount && amount !== 0) return "0đ";
        const clean = String(amount).replace(/\D/g, "");
        const num = parseInt(clean, 10) || 0;
        return num.toLocaleString("vi-VN") + "đ";
    }

    function getPaymentText(method) {
        if (!method) return "COD (Thanh toán khi nhận hàng)";
        const m = String(method).toUpperCase();
        if (m === "BANK") return "Chuyển khoản VietQR (Ngân hàng)";
        if (m === "MOMO") return "Ví điện tử MoMo";
        if (m === "ZALOPAY") return "Ví điện tử ZaloPay";
        if (m === "VNPAY") return "Cổng thanh toán VNPAY";
        if (m === "COD") return "COD (Thanh toán khi nhận hàng)";
        return method;
    }

    function getStatusBadge(status) {
        const map = {
            pending: { label: "Chờ xác nhận", cls: "pending" },
            processing: { label: "Chờ lấy hàng & đóng gói", cls: "processing" },
            shipping: { label: "Chờ giao hàng", cls: "shipping" },
            completed: { label: "Đã giao / Đánh giá", cls: "completed" },
            cancelled: { label: "Đã hủy đơn", cls: "cancelled" },
            returning: { label: "Chờ đơn hoàn về", cls: "returning" },
            returned: { label: "Đã hoàn đơn", cls: "returned" }
        };
        const st = (status || "").toLowerCase();
        return map[st] || { label: status || "Mới tạo", cls: "pending" };
    }


    // =========================================================
    // 3. TOAST THÔNG BÁO TIỆN DỤNG
    // =========================================================
    function showToast(message, isSuccess = true) {
        let container = document.getElementById("shopduckToastContainer");
        if (!container) {
            container = document.createElement("div");
            container.id = "shopduckToastContainer";
            container.style.cssText =
                "position: fixed; bottom: 24px; right: 24px; z-index: 100000; display: flex; flex-direction: column; gap: 10px; pointer-events: none;";
            document.body.appendChild(container);
        }

        const toast = document.createElement("div");
        toast.style.cssText =
            "pointer-events: auto; background: " + (isSuccess ? "#0f172a" : "#991b1b") + "; color: #fff; padding: 12px 20px; border-radius: 10px; font-size: 13.5px; font-weight: 600; display: flex; align-items: center; gap: 10px; box-shadow: 0 10px 25px rgba(0,0,0,0.25); border: 1px solid rgba(255,255,255,0.15); transform: translateY(15px); opacity: 0; transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);";

        const iconSvg = isSuccess
            ? '<svg width="18" height="18" viewBox="0 0 16 16" fill="#10b981"><path d="M16 8A8 8 0 1 1 0 8a8 8 0 0 1 16 0m-3.97-3.03a.75.75 0 0 0-1.08.022L7.477 9.417 5.384 7.323a.75.75 0 0 0-1.06 1.06L6.97 11.03a.75.75 0 0 0 1.079-.02l3.992-4.99a.75.75 0 0 0-.01-1.05z"/></svg>'
            : '<svg width="18" height="18" viewBox="0 0 16 16" fill="#f87171"><path d="M7.938 2.016A.13.13 0 0 1 8.002 2a.13.13 0 0 1 .063.016.15.15 0 0 1 .054.057l6.857 11.667c.036.06.035.124.002.183a.2.2 0 0 1-.054.06.1.1 0 0 1-.066.017H1.146a.1.1 0 0 1-.066-.017.2.2 0 0 1-.054-.06.18.18 0 0 1 .002-.183L7.884 2.073a.15.15 0 0 1 .054-.057m1.044-.45a1.13 1.13 0 0 0-1.96 0L.165 13.233c-.457.778.091 1.767.98 1.767h13.713c.889 0 1.438-.99.98-1.767z"/><path d="M7.002 12a1 1 0 1 1 2 0 1 1 0 0 1-2 0M7.1 5.995a.905.905 0 1 1 1.8 0l-.35 3.507a.552.552 0 0 1-1.1 0z"/></svg>';

        toast.innerHTML = iconSvg + "<span>" + message + "</span>";
        container.appendChild(toast);

        requestAnimationFrame(() => {
            toast.style.transform = "translateY(0)";
            toast.style.opacity = "1";
        });

        setTimeout(() => {
            toast.style.transform = "translateY(15px)";
            toast.style.opacity = "0";
            setTimeout(() => toast.remove(), 250);
        }, 3200);
    }


    // =========================================================
    // 4. TẠO PHẦN TỬ HÓA ĐƠN HTML (SHOPDUCK INVOICE)
    // =========================================================
    function buildInvoiceElement(orderData, orderDetails) {
        orderData = orderData || {};
        orderDetails = orderDetails || [];

        const orderCode = orderData.code || ("#" + (orderData.id || "0"));
        const statusObj = getStatusBadge(orderData.status);

        // Xử lý tính toán tiền
        let total = parseInt(String(orderData.total || orderData.rawTotal || 0).replace(/\D/g, ""), 10) || 0;
        let discount = parseInt(String(orderData.discount || 0).replace(/\D/g, ""), 10) || 0;
        let subtotal = total + discount;

        // Nếu có danh sách sản phẩm, tính tổng tiền hàng theo chi tiết sản phẩm
        let calculatedItemsSum = 0;
        let hasItemSubtotals = false;

        // Tạo chuỗi hàng sản phẩm
        let rowsHtml = "";
        if (Array.isArray(orderDetails) && orderDetails.length > 0) {
            orderDetails.forEach((item, idx) => {
                const itemPrice = parseInt(String(item.price || 0).replace(/\D/g, ""), 10) || 0;
                const itemQty = parseInt(item.quantity, 10) || 1;
                const itemSub = parseInt(String(item.subtotal || (itemPrice * itemQty)).replace(/\D/g, ""), 10) || (itemPrice * itemQty);
                calculatedItemsSum += itemSub;
                hasItemSubtotals = true;

                const sizeBadge = item.size
                    ? `<span class="inv-badge-variant size">Size: ${item.size}</span>`
                    : '<span class="inv-badge-variant size">Size: M</span>';
                const colorBadge = item.color
                    ? `<span class="inv-badge-variant color">Màu: ${item.color}</span>`
                    : '<span class="inv-badge-variant color">Màu: Chuẩn</span>';

                rowsHtml += `
                    <tr>
                        <td class="col-stt">${idx + 1}</td>
                        <td class="col-prod">
                            <div class="inv-prod-title">${item.productName || ("Sản phẩm #" + (item.productId || (idx + 1)))}</div>
                            <div class="inv-prod-variants">
                                ${sizeBadge}
                                ${colorBadge}
                            </div>
                        </td>
                        <td class="col-price">${formatMoney(itemPrice)}</td>
                        <td class="col-qty">${itemQty}</td>
                        <td class="col-total">${formatMoney(itemSub)}</td>
                    </tr>
                `;
            });

            if (hasItemSubtotals && calculatedItemsSum > 0) {
                subtotal = calculatedItemsSum;
                if (discount === 0 && subtotal > total && total > 0) {
                    discount = subtotal - total;
                }
            }
        } else {
            rowsHtml = `
                <tr>
                    <td class="col-stt">1</td>
                    <td class="col-prod">
                        <div class="inv-prod-title">Đơn hàng thời trang ShopDuck</div>
                        <div class="inv-prod-variants">
                            <span class="inv-badge-variant size">Bộ sản phẩm</span>
                        </div>
                    </td>
                    <td class="col-price">${formatMoney(total)}</td>
                    <td class="col-qty">1</td>
                    <td class="col-total">${formatMoney(total)}</td>
                </tr>
            `;
        }

        const now = new Date();
        const printDateStr = now.toLocaleDateString("vi-VN") + " " + now.toLocaleTimeString("vi-VN", { hour: "2-digit", minute: "2-digit" });
        const orderDateStr = orderData.date || printDateStr;
        const wordsMoney = readMoneyVietnamese(total);

        // Vector SVG Icons nội bộ (Đảm bảo 100% offline, không phụ thuộc font CDN, tránh lỗi CORS / Tainted Canvas)
        const duckSvg = `
            <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#d97706" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="display:inline-block;vertical-align:middle;">
                <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
                <rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
                <path d="m9 14 2 2 4-4"></path>
            </svg>
        `;

        const qrSvg = `
            <svg width="70" height="70" viewBox="0 0 24 24" fill="#0f172a">
                <path d="M3 3h8v8H3V3zm2 2v4h4V5H5zm8-2h8v8h-8V3zm2 2v4h4V5h-4zM3 13h8v8H3v-8zm2 2v4h4v-4H5zm13-2h3v2h-3v-2zm-3 2h2v3h-2v-3zm3 3h3v3h-3v-3zm-5 2h2v2h-2v-2zm4-7h2v2h-2v-2zm-2 2h2v2h-2v-2z"/>
            </svg>
        `;

        const geoSvg = `<svg width="13" height="13" viewBox="0 0 16 16" fill="#d97706" style="flex-shrink:0;vertical-align:-1px;margin-right:6px;"><path d="M8 16s6-5.686 6-10A6 6 0 0 0 2 6c0 4.314 6 10 6 10m0-7a3 3 0 1 1 0-6 3 3 0 0 1 0 6"/></svg>`;
        const phoneSvg = `<svg width="13" height="13" viewBox="0 0 16 16" fill="#d97706" style="flex-shrink:0;vertical-align:-1px;margin-right:6px;"><path fill-rule="evenodd" d="M1.885.511a1.745 1.745 0 0 1 2.61.163L6.29 2.98c.329.423.445.974.315 1.494l-.547 2.19a.68.68 0 0 0 .178.643l2.457 2.457a.68.68 0 0 0 .644.178l2.189-.547a1.75 1.75 0 0 1 1.494.315l2.306 1.794c.829.645.905 1.87.163 2.611l-1.034 1.034c-.74.74-1.846 1.065-2.877.702a18.6 18.6 0 0 1-7.01-4.42 18.6 18.6 0 0 1-4.42-7.009c-.362-1.03-.037-2.137.703-2.877z"/></svg>`;
        const globeSvg = `<svg width="13" height="13" viewBox="0 0 16 16" fill="#d97706" style="flex-shrink:0;vertical-align:-1px;margin-right:6px;"><path d="M0 8a8 8 0 1 1 16 0A8 8 0 0 1 0 8m7.5-6.923c-.67.204-1.335.82-1.887 1.855A8 8 0 0 0 5.145 4H7.5zM4.09 4a9.3 9.3 0 0 1 .64-1.539 7 7 0 0 1 .597-.933A7.03 7.03 0 0 0 2.255 4zm-.582 3.5c.03-.877.138-1.718.312-2.5H1.674a7 7 0 0 0-.656 2.5zM4.847 5a12.5 12.5 0 0 0-.338 2.5H7.5V5zM8.5 5v2.5h2.99a12.5 12.5 0 0 0-.337-2.5zM4.51 8.5c.035.881.152 1.733.337 2.5H7.5V8.5zm3.99 0V11h2.653c.185-.767.302-1.619.337-2.5z"/></svg>`;
        const userSvg = `<svg width="15" height="15" viewBox="0 0 16 16" fill="#b45309" style="vertical-align:-2px;margin-right:7px;"><path d="M11 6a3 3 0 1 1-6 0 3 3 0 0 1 6 0"/><path fill-rule="evenodd" d="M0 8a8 8 0 1 1 16 0A8 8 0 0 1 0 8m8-7a7 7 0 0 0-5.468 11.37C3.242 11.226 4.805 10 8 10s4.757 1.225 5.468 2.37A7 7 0 0 0 8 1"/></svg>`;
        const cardSvg = `<svg width="15" height="15" viewBox="0 0 16 16" fill="#b45309" style="vertical-align:-2px;margin-right:7px;"><path d="M0 4a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2zm2-1a1 1 0 0 0-1 1v1h14V4a1 1 0 0 0-1-1zm13 4H1v5a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1z"/><path d="M2 10a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1z"/></svg>`;
        const dotSvg = `<svg width="8" height="8" viewBox="0 0 8 8" fill="currentColor" style="display:inline-block;vertical-align:middle;margin-right:5px;"><circle cx="4" cy="4" r="3.5"/></svg>`;

        // Wrapper
        const paper = document.createElement("div");
        paper.className = "shopduck-invoice-paper";
        paper.innerHTML = `
            <!-- HEADER -->
            <div class="inv-header">
                <div class="inv-brand-col">
                    <div class="inv-brand-logo">
                        ${duckSvg}
                        SHOP<span class="duck">DUCK</span>
                    </div>
                    <div class="inv-brand-tagline">THỜI TRANG CAO CẤP &amp; PHONG CÁCH BỀN VỮNG</div>
                    <div class="inv-store-info">
                        <div>${geoSvg} 123 Cầu Giấy, Q. Cầu Giấy, TP. Hà Nội</div>
                        <div>${phoneSvg} Hotline CSKH: 1900 6868 &bull; 0988.123.456</div>
                        <div>${globeSvg} Website: shopduck.vn &bull; Email: cskh@shopduck.vn</div>
                    </div>
                </div>

                <div class="inv-title-col">
                    <h1 class="inv-main-title">HÓA ĐƠN BÁN HÀNG</h1>
                    <div class="inv-sub-title">PHIẾU XUẤT KHO &amp; GIAO HÀNG</div>
                    <div class="inv-meta-badge">
                        Mã đơn: <span class="inv-code-text">${orderCode}</span>
                    </div>
                    <div class="inv-date-row">Ngày đặt: <strong>${orderDateStr}</strong></div>
                    <div class="inv-date-row">Ngày in phiếu: <strong>${printDateStr}</strong></div>
                    <div>
                        <span class="inv-status-pill ${statusObj.cls}">
                            ${dotSvg}${statusObj.label}
                        </span>
                    </div>
                </div>
            </div>

            <!-- CUSTOMER & SHIPPING CARDS -->
            <div class="inv-info-grid">
                <div class="inv-info-card">
                    <div class="inv-card-title">
                        ${userSvg}THÔNG TIN KHÁCH HÀNG &amp; NHẬN HÀNG
                    </div>
                    <div class="inv-info-line">Khách hàng: <strong>${orderData.customer || "Khách hàng vãng lai"}</strong></div>
                    <div class="inv-info-line">Số điện thoại: <strong>${orderData.phone || "Chưa cập nhật"}</strong></div>
                    <div class="inv-info-line">Email: <strong>${orderData.email || "cskh@shopduck.vn"}</strong></div>
                    <div class="inv-info-line">Địa chỉ nhận hàng: <strong>${orderData.address || "Nhận tại cửa hàng"}</strong></div>
                </div>

                <div class="inv-info-card">
                    <div class="inv-card-title">
                        ${cardSvg}THANH TOÁN &amp; VẬN CHUYỂN
                    </div>
                    <div class="inv-info-line">Phương thức: <strong>${getPaymentText(orderData.payment)}</strong></div>
                    <div class="inv-info-line">Đơn vị vận chuyển: <strong>ShopDuck Express (Hỏa tốc)</strong></div>
                    <div class="inv-info-line">Ghi chú giao hàng: <em>Cho xem hàng trước khi nhận, không bóc tem mác.</em></div>
                </div>
            </div>

            <!-- TABLE OF PRODUCTS -->
            <div class="inv-table-wrap">
                <table class="inv-table">
                    <thead>
                        <tr>
                            <th class="col-stt">STT</th>
                            <th class="col-prod">Tên sản phẩm &amp; Phân loại</th>
                            <th class="col-price">Đơn giá</th>
                            <th class="col-qty">Số lượng</th>
                            <th class="col-total">Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${rowsHtml}
                    </tbody>
                </table>
            </div>

            <!-- CALCULATION & SUMMARY -->
            <div class="inv-summary-section">
                <div class="inv-qr-box">
                    <div class="inv-qr-img">${qrSvg}</div>
                    <div class="inv-qr-desc">
                        <strong>Tra cứu &amp; Bảo hành điện tử</strong>
                        Quét mã QR để kiểm tra nguồn gốc chính hãng và chính sách bảo hành 15 ngày tại hệ thống ShopDuck.
                    </div>
                </div>

                <div class="inv-calc-box">
                    <div class="inv-calc-row">
                        <span>Tạm tính tiền hàng:</span>
                        <strong>${formatMoney(subtotal)}</strong>
                    </div>
                    <div class="inv-calc-row">
                        <span>Phí giao hàng:</span>
                        <strong style="color:#059669;">Miễn phí</strong>
                    </div>
                    ${discount > 0 ? `
                        <div class="inv-calc-row discount">
                            <span>Giảm giá Voucher:</span>
                            <strong>-${formatMoney(discount)}</strong>
                        </div>
                    ` : ""}
                    <div class="inv-calc-divider"></div>
                    <div class="inv-calc-row grand-total">
                        <span>TỔNG THANH TOÁN:</span>
                        <span class="amount">${formatMoney(total)}</span>
                    </div>
                    <div class="inv-words-amount">
                        (Bằng chữ: ${wordsMoney})
                    </div>
                </div>
            </div>

            <!-- FOOTER & SIGNATURES -->
            <div class="inv-footer-section">
                <div class="inv-signatures-row">
                    <div class="inv-sig-box">
                        <div class="inv-sig-title">Người lập phiếu</div>
                        <div class="inv-sig-hint">(Ký &amp; ghi rõ họ tên)</div>
                        <div class="inv-sig-name">ShopDuck Staff</div>
                    </div>
                    <div class="inv-sig-box">
                        <div class="inv-sig-title">Nhân viên giao hàng</div>
                        <div class="inv-sig-hint">(Ký &amp; ghi rõ họ tên)</div>
                        <div class="inv-sig-name">ShopDuck Express</div>
                    </div>
                    <div class="inv-sig-box">
                        <div class="inv-sig-title">Khách hàng nhận hàng</div>
                        <div class="inv-sig-hint">(Ký &amp; ghi rõ họ tên)</div>
                        <div class="inv-sig-name">${orderData.customer || "Khách hàng"}</div>
                    </div>
                </div>

                <!-- CON DẤU TRÒN ĐỎ CHỨNG THỰC CỦA SHOP -->
                <div class="inv-official-stamp">
                    <div class="inv-stamp-sub">SHOPDUCK LUXURY</div>
                    <div class="inv-stamp-main">ĐÃ XÁC NHẬN</div>
                    <div class="inv-stamp-star">&starf; &starf; &starf;</div>
                    <div class="inv-stamp-sub">CHÍNH HÃNG 100%</div>
                </div>

                <!-- LƯU Ý & CHÍNH SÁCH -->
                <div class="inv-policy-note">
                    <strong>Lưu ý:</strong> Quý khách vui lòng kiểm tra kỹ số lượng, mẫu mã khi nhận hàng.
                    ShopDuck hỗ trợ đổi size, đổi mẫu trong vòng <strong>15 ngày</strong> kể từ ngày nhận hàng với sản phẩm còn nguyên tem mác.<br>
                    <em>Cảm ơn Quý khách đã tin tưởng và đồng hành cùng thương hiệu thời trang ShopDuck!</em>
                </div>
            </div>
        `;

        return paper;
    }


    // =========================================================
    // 5. CORE RENDER HTML -> CANVAS
    // =========================================================
    function renderInvoiceToCanvas(orderData, orderDetails) {
        return new Promise((resolve, reject) => {
            if (typeof window.html2canvas !== "function") {
                reject(new Error("Thư viện html2canvas chưa được tải!"));
                return;
            }

            orderData = orderData || {};
            orderDetails = orderDetails || [];

            // Tạo container off-screen an toàn, không dùng tọa độ âm tránh lỗi crop canvas trong html2canvas
            const offscreen = document.createElement("div");
            offscreen.style.position = "fixed";
            offscreen.style.left = "0";
            offscreen.style.top = "0";
            offscreen.style.width = "840px";
            offscreen.style.zIndex = "-99999";
            offscreen.style.pointerEvents = "none";
            offscreen.style.background = "#ffffff";
            offscreen.style.padding = "10px";
            document.body.appendChild(offscreen);

            const paper = buildInvoiceElement(orderData, orderDetails);
            offscreen.appendChild(paper);

            // Chờ font và layout ổn định trước khi render
            setTimeout(() => {
                window.html2canvas(paper, {
                    scale: 2, // 2x Retina resolution
                    useCORS: true,
                    allowTaint: false, // TUYỆT ĐỐI dùng false để tránh SecurityError khi toDataURL / toBlob
                    backgroundColor: "#ffffff",
                    logging: false,
                    scrollX: 0,
                    scrollY: 0,
                    windowWidth: 840
                }).then(canvas => {
                    try {
                        offscreen.remove();
                    } catch (e) {}
                    resolve(canvas);
                }).catch(err => {
                    try {
                        offscreen.remove();
                    } catch (e) {}
                    reject(err);
                });
            }, 120);
        });
    }


    // =========================================================
    // 6. XUẤT RA FILE ẢNH PNG (DOWNLOAD)
    // =========================================================
    function exportInvoiceImage(orderData, orderDetails, onStart, onComplete) {
        if (typeof onStart === "function") onStart();

        orderData = orderData || {};
        const orderCode = orderData.code || ("#" + (orderData.id || "0"));
        const fileName = "HoaDon_ShopDuck_" + String(orderCode).replace("#", "").replace(/\s+/g, "_") + ".png";

        renderInvoiceToCanvas(orderData, orderDetails)
            .then(canvas => {
                const dataUrl = canvas.toDataURL("image/png");
                const link = document.createElement("a");
                link.download = fileName;
                link.href = dataUrl;
                document.body.appendChild(link);
                link.click();
                link.remove();

                showToast("Đã tải xuống ảnh hóa đơn: " + fileName, true);
                if (typeof onComplete === "function") onComplete(null, canvas);
            })
            .catch(err => {
                console.error("Lỗi xuất ảnh hóa đơn:", err);
                showToast("Lỗi khi xuất ảnh hóa đơn: " + (err.message || err), false);
                if (typeof onComplete === "function") onComplete(err);
            });
    }


    // =========================================================
    // 7. SAO CHÉP ẢNH VÀO CLIPBOARD (CHO ZALO / MESSENGER)
    // =========================================================
    function copyInvoiceImage(orderData, orderDetails, onStart, onComplete) {
        if (typeof onStart === "function") onStart();

        renderInvoiceToCanvas(orderData, orderDetails)
            .then(canvas => {
                canvas.toBlob(blob => {
                    if (!blob) {
                        throw new Error("Không thể tạo dữ liệu ảnh!");
                    }

                    if (navigator.clipboard && window.ClipboardItem) {
                        const item = new ClipboardItem({ "image/png": blob });
                        navigator.clipboard.write([item])
                            .then(() => {
                                showToast("Đã sao chép ảnh hóa đơn! Bạn có thể dán (Ctrl+V) vào Zalo / Messenger.", true);
                                if (typeof onComplete === "function") onComplete(null);
                            })
                            .catch(err => {
                                // Fallback download nếu trình duyệt chặn quyền clipboard
                                console.warn("Clipboard write failed, falling back to download:", err);
                                exportInvoiceImage(orderData, orderDetails, null, onComplete);
                            });
                    } else {
                        // Fallback tải xuống
                        exportInvoiceImage(orderData, orderDetails, null, onComplete);
                    }
                }, "image/png");
            })
            .catch(err => {
                console.error("Lỗi sao chép ảnh:", err);
                showToast("Không thể sao chép ảnh: " + (err.message || err), false);
                if (typeof onComplete === "function") onComplete(err);
            });
    }


    // =========================================================
    // 8. IN HÓA ĐƠN (PRINT PREVIEW)
    // =========================================================
    function printInvoice(orderData, orderDetails) {
        orderData = orderData || {};
        orderDetails = orderDetails || [];
        const paper = buildInvoiceElement(orderData, orderDetails);
        const printWindow = window.open("", "_blank", "width=880,height=900");
        if (!printWindow) {
            alert("Trình duyệt đang chặn cửa sổ pop-up. Vui lòng cho phép để in hóa đơn!");
            return;
        }

        let cssHref = "css/invoice-export.css";
        const existingLink = document.querySelector('link[href*="invoice-export.css"]');
        if (existingLink && existingLink.href) {
            cssHref = existingLink.href;
        } else if (document.body && document.body.dataset && document.body.dataset.contextPath) {
            cssHref = document.body.dataset.contextPath + "/css/invoice-export.css";
        }

        printWindow.document.write(`
            <!DOCTYPE html>
            <html lang="vi">
            <head>
                <meta charset="UTF-8">
                <title>In hóa đơn - ${orderData.code || orderData.id || "ShopDuck"}</title>
                <link rel="stylesheet" href="${cssHref}">
                <style>
                    body { margin: 0; padding: 20px; background: #fff; display: flex; justify-content: center; }
                    @media print {
                        body { padding: 0; }
                        @page { margin: 10mm; size: auto; }
                    }
                </style>
            </head>
            <body>
                ${paper.outerHTML}
                <script>
                    window.onload = function() {
                        setTimeout(function() {
                            window.print();
                        }, 300);
                    };
                <\/script>
            </body>
            </html>
        `);
        printWindow.document.close();
    }


    // =========================================================
    // 9. MODAL XEM TRƯỚC HÓA ĐƠN & THAO TÁC XUẤT ẢNH
    // =========================================================
    function openPreviewModal(orderData, orderDetails) {
        let overlay = document.getElementById("shopduckInvoiceModalOverlay");
        if (!overlay) {
            overlay = document.createElement("div");
            overlay.id = "shopduckInvoiceModalOverlay";
            overlay.className = "invoice-modal-overlay";
            overlay.innerHTML = `
                <div class="invoice-modal-container">
                    <div class="invoice-modal-header">
                        <div class="invoice-modal-title">
                            <svg width="20" height="20" viewBox="0 0 16 16" fill="#fbbf24" style="margin-right:6px;"><path d="M6.002 5.5a1.5 1.5 0 1 1-3 0 1.5 1.5 0 0 1 3 0"/><path d="M2.002 1a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V3a2 2 0 0 0-2-2zm12 1a1 1 0 0 1 1 1v6.5l-3.777-1.947a.5.5 0 0 0-.577.093l-3.71 3.71-2.66-1.772a.5.5 0 0 0-.63.062L1.002 12V3a1 1 0 0 1 1-1z"/></svg>
                            <span>Xem trước Hóa đơn &amp; Xuất ảnh</span>
                        </div>
                        <div class="invoice-modal-tools">
                            <button type="button" class="btn-inv-tool primary" id="btnModalDownloadPng">
                                <svg width="15" height="15" viewBox="0 0 16 16" fill="currentColor"><path d="M.5 9.9a.5.5 0 0 1 .5.5v2.5a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-2.5a.5.5 0 0 1 1 0v2.5a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2v-2.5a.5.5 0 0 1 .5-.5"/><path d="M7.646 11.854a.5.5 0 0 0 .708 0l3-3a.5.5 0 0 0-.708-.708L8.5 10.293V1.5a.5.5 0 0 0-1 0v8.793L5.354 8.146a.5.5 0 1 0-.708.708z"/></svg>
                                <span>Tải ảnh PNG (HD)</span>
                            </button>
                            <button type="button" class="btn-inv-tool secondary" id="btnModalCopyPng">
                                <svg width="15" height="15" viewBox="0 0 16 16" fill="currentColor"><path d="M9.5 0a.5.5 0 0 1 .5.5.5.5 0 0 0 .5.5.5.5 0 0 1 .5.5V2a.5.5 0 0 1-.5.5h-5A.5.5 0 0 1 5 2v-.5a.5.5 0 0 1 .5-.5.5.5 0 0 0 .5-.5.5.5 0 0 1 .5-.5z"/><path d="M3 2.5a.5.5 0 0 1 .5-.5H4a1.5 1.5 0 0 0 1.48-1.25.5.5 0 0 1 .49-.417h4.06a.5.5 0 0 1 .49.417A1.5 1.5 0 0 0 12 2h.5a.5.5 0 0 1 .5.5v12a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 1 14.5v-12A.5.5 0 0 1 1.5 2H2a1.5 1.5 0 0 0 1.48-1.25.5.5 0 0 1 .49-.417h.06z"/></svg>
                                <span>Sao chép ảnh</span>
                            </button>
                            <button type="button" class="btn-inv-tool secondary" id="btnModalPrint">
                                <svg width="15" height="15" viewBox="0 0 16 16" fill="currentColor"><path d="M2.5 8a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1"/><path d="M5 1a2 2 0 0 0-2 2v2H2a2 2 0 0 0-2 2v3a2 2 0 0 0 2 2h1v1a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2v-1h1a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-1V3a2 2 0 0 0-2-2zM4 3a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2H4zm1 5a2 2 0 0 0-2 2v1H2a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-1v-1a2 2 0 0 0-2-2zm7 2v3a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1"/></svg>
                                <span>In hóa đơn</span>
                            </button>
                            <button type="button" class="btn-inv-tool close-btn" id="btnModalClose" title="Đóng">
                                &times;
                            </button>
                        </div>
                    </div>
                    <div class="invoice-modal-body" id="invoiceModalBody"></div>
                </div>
            `;
            document.body.appendChild(overlay);

            // Đóng khi click ngoài
            overlay.addEventListener("click", function (e) {
                if (e.target === overlay) {
                    overlay.classList.remove("active");
                }
            });

            document.getElementById("btnModalClose").addEventListener("click", function () {
                overlay.classList.remove("active");
            });
        }

        const modalBody = document.getElementById("invoiceModalBody");
        modalBody.innerHTML = "";
        const paper = buildInvoiceElement(orderData, orderDetails);
        modalBody.appendChild(paper);

        // Gắn sự kiện cho các nút trong toolbar modal
        const btnDownload = document.getElementById("btnModalDownloadPng");
        const btnCopy = document.getElementById("btnModalCopyPng");
        const btnPrint = document.getElementById("btnModalPrint");

        btnDownload.onclick = function () {
            btnDownload.disabled = true;
            btnDownload.querySelector("span").textContent = "Đang xuất...";
            exportInvoiceImage(orderData, orderDetails, null, () => {
                btnDownload.disabled = false;
                btnDownload.querySelector("span").textContent = "Tải ảnh PNG (HD)";
            });
        };

        btnCopy.onclick = function () {
            btnCopy.disabled = true;
            btnCopy.querySelector("span").textContent = "Đang sao chép...";
            copyInvoiceImage(orderData, orderDetails, null, () => {
                btnCopy.disabled = false;
                btnCopy.querySelector("span").textContent = "Sao chép ảnh";
            });
        };

        btnPrint.onclick = function () {
            printInvoice(orderData, orderDetails);
        };

        overlay.classList.add("active");
    }


    // =========================================================
    // 10. QUICK EXPORT TỪ NÚT TRÊN DANH SÁCH BẢNG
    // =========================================================
    function quickExport(orderData, contextPath, btnElement) {
        orderData = orderData || {};
        const orderId = orderData.id;
        const oldHtml = btnElement ? btnElement.innerHTML : "";

        if (btnElement) {
            btnElement.disabled = true;
            btnElement.innerHTML = '<span class="spin-icon">&#8635;</span>';
        }

        showToast("Đang chuẩn bị xuất ảnh hóa đơn #" + (orderData.code || orderId) + "...", true);

        // Tải chi tiết đơn hàng nếu chưa có
        fetch((contextPath || "") + "/admin/order-details?orderId=" + orderId)
            .then(res => {
                if (!res.ok) throw new Error("HTTP " + res.status);
                return res.json();
            })
            .then(details => {
                exportInvoiceImage(orderData, details, null, () => {
                    if (btnElement) {
                        btnElement.disabled = false;
                        btnElement.innerHTML = oldHtml;
                    }
                });
            })
            .catch(err => {
                console.error("Lỗi tải chi tiết đơn để xuất ảnh:", err);
                // Vẫn xuất với dữ liệu tóm tắt
                exportInvoiceImage(orderData, [], null, () => {
                    if (btnElement) {
                        btnElement.disabled = false;
                        btnElement.innerHTML = oldHtml;
                    }
                });
            });
    }


    // EXPORT TO WINDOW GLOBAL
    window.ShopDuckInvoice = {
        readMoneyVietnamese: readMoneyVietnamese,
        formatMoney: formatMoney,
        buildInvoiceElement: buildInvoiceElement,
        renderInvoiceToCanvas: renderInvoiceToCanvas,
        exportInvoiceImage: exportInvoiceImage,
        copyInvoiceImage: copyInvoiceImage,
        printInvoice: printInvoice,
        openPreviewModal: openPreviewModal,
        quickExport: quickExport,
        showToast: showToast
    };

})(window);
