<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Liên kết ví điện tử - ShopDuck</title>

    <!-- Bootstrap Icons -->
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">

    <style>
        .link-wallet-wrapper {
            min-height: calc(100vh - 120px);
            background: linear-gradient(135deg, #f8fafc 0%, #eef2f6 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 16px;
        }

        .link-card {
            background: #ffffff;
            border-radius: 20px;
            box-shadow: 0 20px 40px -15px rgba(0, 0, 0, 0.1);
            max-width: 520px;
            width: 100%;
            overflow: hidden;
            border: 1px solid #e2e8f0;
            animation: fadeIn 0.3s ease;
        }

        .link-card-header {
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
            color: #fff;
            padding: 28px 24px;
            text-align: center;
            position: relative;
        }

        .brand-connection {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 20px;
            margin-bottom: 16px;
        }

        .brand-node {
            width: 60px;
            height: 60px;
            border-radius: 16px;
            background: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 8px 16px rgba(0,0,0,0.15);
            font-size: 26px;
            font-weight: 800;
        }

        .brand-node.shopduck {
            color: #2563eb;
        }

        .brand-node.momo {
            background: #a50064;
            color: #fff;
        }

        .brand-node.zalopay {
            background: #0068ff;
            color: #fff;
        }

        .brand-node.vnpay {
            background: #ed1c24;
            color: #fff;
        }

        .connect-pulse-line {
            display: flex;
            align-items: center;
            gap: 6px;
            color: #38bdf8;
            font-size: 18px;
        }

        .link-card-body {
            padding: 28px 24px;
        }

        .form-group-custom {
            margin-bottom: 20px;
        }

        .form-group-custom label {
            display: block;
            font-size: 13.5px;
            font-weight: 600;
            color: #334155;
            margin-bottom: 8px;
        }

        .form-group-custom input,
        .form-group-custom select {
            width: 100%;
            padding: 12px 16px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            font-size: 14px;
            color: #0f172a;
            box-sizing: border-box;
            transition: all 0.2s;
            outline: none;
        }

        .form-group-custom input:focus,
        .form-group-custom select:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
        }

        .security-badge {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 12px;
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 24px;
            font-size: 12.5px;
            color: #475569;
        }

        .security-badge i {
            font-size: 20px;
            color: #10b981;
        }

        .btn-submit-link {
            width: 100%;
            padding: 14px;
            background: linear-gradient(135deg, #10b981, #059669);
            color: #fff;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 8px 16px rgba(16, 185, 129, 0.25);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-submit-link:hover {
            opacity: 0.95;
            transform: translateY(-1px);
        }

        .btn-back-checkout {
            display: block;
            text-align: center;
            margin-top: 16px;
            color: #64748b;
            font-size: 13.5px;
            text-decoration: none;
            font-weight: 600;
        }

        .btn-back-checkout:hover {
            color: #0f172a;
            text-decoration: underline;
        }

        /* Success Animation Overlay */
        .connecting-overlay {
            display: none;
            text-align: center;
            padding: 40px 20px;
        }

        .connecting-overlay .spinner-ring {
            width: 60px;
            height: 60px;
            border: 4px solid #10b981;
            border-top-color: transparent;
            border-radius: 50%;
            margin: 0 auto 20px auto;
            animation: spin 0.8s linear infinite;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>

    <!-- HEADER -->
    <header class="shop-header">
        <div class="header-container">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
            </a>
            <div style="font-size: 14px; font-weight: 600; color: #475569;">
                <i class="bi bi-shield-lock-fill"></i> Cổng liên kết ví bảo mật
            </div>
        </div>
    </header>

    <div class="link-wallet-wrapper">
        <div class="link-card">
            <div class="link-card-header">
                <div class="brand-connection">
                    <div class="brand-node shopduck" title="ShopDuck" style="padding: 4px; overflow: hidden; display: flex; align-items: center; justify-content: center; background: #0f172a;">
                        <img src="${pageContext.request.contextPath}/images/logo/shopduck-icon.svg" alt="ShopDuck" style="width: 42px; height: 42px; object-fit: contain;">
                    </div>
                    <div class="connect-pulse-line">
                        <i class="bi bi-arrow-left-right"></i>
                    </div>
                    <c:choose>
                        <c:when test="${walletType == 'zalopay'}">
                            <div class="brand-node zalopay" title="Ví ZaloPay" id="walletIconNode">
                                <i class="bi bi-wallet2"></i>
                            </div>
                        </c:when>
                        <c:when test="${walletType == 'vnpay'}">
                            <div class="brand-node vnpay" title="Ví VNPAY" id="walletIconNode">
                                <i class="bi bi-qr-code-scan"></i>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="brand-node momo" title="Ví MoMo" id="walletIconNode">
                                <i class="bi bi-wallet-fill"></i>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
                <h2 style="font-size: 19px; margin: 0 0 6px 0; font-weight: 700;">Liên kết Ví Điện Tử Thực Tế</h2>
                <p style="font-size: 13px; color: #94a3b8; margin: 0;">
                    Kết nối tài khoản ví thật để thanh toán đơn hàng ShopDuck tự động trừ tiền an toàn.
                </p>
            </div>

            <!-- NẾU ĐÃ CÓ VÍ LIÊN KẾT: HIỂN THỊ THÔNG TIN VÀ NÚT HỦY -->
            <c:if test="${not empty currentWallet}">
                <div style="margin: 16px 24px 0 24px; padding: 14px 16px; background: #f0fdf4; border: 1px solid #86efac; border-radius: 12px; display: flex; justify-content: space-between; align-items: center; gap: 10px; flex-wrap: wrap;">
                    <div style="font-size: 13px; color: #166534;">
                        <div><i class="bi bi-check-circle-fill" style="color: #16a34a;"></i> <strong>Tài khoản đang liên kết:</strong></div>
                        <div style="margin-top: 3px; font-weight: 600; color: #0f172a;">
                            ${currentWallet.type == 'zalopay' ? 'Ví ZaloPay' : (currentWallet.type == 'vnpay' ? 'Ví VNPAY' : 'Ví MoMo')} (${currentWallet.phone} - ${currentWallet.name})
                        </div>
                        <div style="font-size: 12px; color: #15803d; margin-top: 2px;">
                            Số dư khả dụng: <strong><fmt:formatNumber value="${currentBalance}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                    </div>
                    <form action="${pageContext.request.contextPath}/link-wallet" method="post" onsubmit="return confirm('Bạn có chắc chắn muốn hủy liên kết ví này?');" style="margin: 0;">
                        <input type="hidden" name="action" value="unlink">
                        <input type="hidden" name="redirect" value="${redirectUrl}">
                        <button type="submit" style="background: #fff; color: #ef4444; border: 1px solid #fca5a5; padding: 6px 12px; border-radius: 6px; font-size: 12px; font-weight: 600; cursor: pointer;">
                            <i class="bi bi-x-circle"></i> Hủy liên kết
                        </button>
                    </form>
                </div>
            </c:if>

            <!-- CONNECTING SPINNER STATE -->
            <div class="connecting-overlay" id="connectingState">
                <div class="spinner-ring"></div>
                <h3 style="font-size: 18px; color: #0f172a; margin: 0 0 8px 0; font-weight: 700;">Đang xác thực liên kết ví...</h3>
                <p style="font-size: 13.5px; color: #64748b; margin: 0;">
                    Hệ thống đang kết nối tài khoản an toàn với cổng thanh toán.
                </p>
            </div>

            <!-- FORM STATE -->
            <div class="link-card-body" id="formState">
                <form id="linkWalletForm" action="${pageContext.request.contextPath}/link-wallet" method="post">
                    <input type="hidden" name="redirect" value="${redirectUrl}">

                    <div class="form-group-custom">
                        <label for="walletType">Loại ví điện tử liên kết <span style="color:#ef4444">*</span></label>
                        <select id="walletType" name="walletType" onchange="updateWalletTheme(this.value)">
                            <option value="momo" ${walletType == 'momo' ? 'selected' : ''}>Ví MoMo</option>
                            <option value="zalopay" ${walletType == 'zalopay' ? 'selected' : ''}>Ví ZaloPay</option>
                            <option value="vnpay" ${walletType == 'vnpay' ? 'selected' : ''}>Ví VNPAY</option>
                        </select>
                    </div>

                    <div class="form-group-custom">
                        <label for="phone">Số điện thoại đăng ký ví <span style="color:#ef4444">*</span></label>
                        <input type="tel" id="phone" name="phone"
                               value="${not empty currentWallet ? currentWallet.phone : (not empty customer.phone ? customer.phone : (not empty sessionScope.phone ? sessionScope.phone : ''))}"
                               placeholder="Ví dụ: 0987654321" required>
                    </div>

                    <div class="form-group-custom">
                        <label for="accountName">Họ và tên chủ ví <span style="color:#ef4444">*</span></label>
                        <input type="text" id="accountName" name="accountName"
                               value="${not empty currentWallet ? currentWallet.name : (not empty customer.fullName ? customer.fullName : (not empty sessionScope.fullName ? sessionScope.fullName : ''))}"
                               placeholder="Tên chủ tài khoản ví (in hoa)" style="text-transform: uppercase;" required>
                    </div>

                    <div class="form-group-custom">
                        <label for="initialBalance">Số dư thực tế trong ví (VND) <span style="color:#ef4444">*</span></label>
                        <input type="number" id="initialBalance" name="initialBalance"
                               value="<fmt:formatNumber pattern="#" value="${currentBalance > 0 ? currentBalance : 2500000}" />"
                               min="10000" step="50000" placeholder="Nhập số dư thực tế trong ví" required>
                        <div style="display: flex; gap: 6px; margin-top: 8px; flex-wrap: wrap;">
                            <button type="button" class="btn-preset-balance" onclick="setBalance(500000)" style="font-size: 11.5px; padding: 4px 8px; border: 1px solid #cbd5e1; background: #f8fafc; border-radius: 6px; cursor: pointer;">500,000đ</button>
                            <button type="button" class="btn-preset-balance" onclick="setBalance(1000000)" style="font-size: 11.5px; padding: 4px 8px; border: 1px solid #cbd5e1; background: #f8fafc; border-radius: 6px; cursor: pointer;">1,000,000đ</button>
                            <button type="button" class="btn-preset-balance" onclick="setBalance(2000000)" style="font-size: 11.5px; padding: 4px 8px; border: 1px solid #cbd5e1; background: #f8fafc; border-radius: 6px; cursor: pointer;">2,000,000đ</button>
                            <button type="button" class="btn-preset-balance" onclick="setBalance(5000000)" style="font-size: 11.5px; padding: 4px 8px; border: 1px solid #cbd5e1; background: #f8fafc; border-radius: 6px; cursor: pointer;">5,000,000đ</button>
                        </div>
                    </div>

                    <div class="security-badge">
                        <i class="bi bi-shield-check"></i>
                        <div>
                            <strong>Bảo mật chuẩn PCI DSS</strong>
                            <p style="margin: 2px 0 0 0; font-size: 11.5px; color: #64748b;">
                                Thông tin tài khoản được mã hóa đầu cuối 256-bit, ShopDuck không lưu mã PIN hay mật khẩu của bạn.
                            </p>
                        </div>
                    </div>

                    <button type="submit" class="btn-submit-link" id="btnSubmitLink">
                        <i class="bi bi-link-45deg" style="font-size: 20px;"></i> Xác nhận liên kết ví ngay
                    </button>

                    <a href="${redirectUrl}" class="btn-back-checkout">
                        <i class="bi bi-arrow-left"></i> Quay lại trang thanh toán
                    </a>
                </form>
            </div>
        </div>
    </div>

    <!-- FOOTER -->
    <footer class="shop-footer" style="text-align: center; padding: 20px; font-size: 13px; color: #64748b;">
        &copy; 2026 ShopDuck. All rights reserved.
    </footer>

    <script>
        function updateWalletTheme(type) {
            var iconNode = document.getElementById("walletIconNode");
            if (!iconNode) return;
            iconNode.className = "brand-node " + type;
            if (type === 'zalopay') {
                iconNode.innerHTML = '<i class="bi bi-wallet2"></i>';
            } else if (type === 'vnpay') {
                iconNode.innerHTML = '<i class="bi bi-qr-code-scan"></i>';
            } else {
                iconNode.innerHTML = '<i class="bi bi-wallet-fill"></i>';
            }
        }

        function setBalance(val) {
            var inp = document.getElementById("initialBalance");
            if (inp) inp.value = val;
        }

        document.getElementById("linkWalletForm").addEventListener("submit", function(e) {
            var btn = document.getElementById("btnSubmitLink");
            var formState = document.getElementById("formState");
            var connectingState = document.getElementById("connectingState");

            btn.disabled = true;
            formState.style.display = "none";
            connectingState.style.display = "block";
        });
    </script>
</body>
</html>
