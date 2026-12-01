<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Tài khoản nhận tiền - ShopDuck Admin</title>

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS Admin -->
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">

                    <style>
                        .bank-grid {
                            display: grid;
                            grid-template-columns: 1fr 1.2fr;
                            gap: 24px;
                            margin-bottom: 28px;
                        }

                        @media (max-width: 992px) {
                            .bank-grid {
                                grid-template-columns: 1fr;
                            }
                        }

                        .bank-card-visual {
                            background: linear-gradient(135deg, #1e3a8a 0%, #3b82f6 50%, #1d4ed8 100%);
                            color: #fff;
                            border-radius: 16px;
                            padding: 24px 28px;
                            box-shadow: 0 10px 25px rgba(37, 99, 235, 0.3);
                            position: relative;
                            overflow: hidden;
                            min-height: 200px;
                            display: flex;
                            flex-direction: column;
                            justify-content: space-between;
                        }

                        .bank-card-visual::after {
                            content: '';
                            position: absolute;
                            top: -40px;
                            right: -40px;
                            width: 150px;
                            height: 150px;
                            background: rgba(255, 255, 255, 0.1);
                            border-radius: 50%;
                        }

                        .bank-card-chip {
                            width: 42px;
                            height: 32px;
                            background: linear-gradient(135deg, #fcd34d, #f59e0b);
                            border-radius: 6px;
                            box-shadow: inset 0 0 0 1px rgba(0, 0, 0, 0.2);
                            position: relative;
                        }

                        .bank-card-number {
                            font-family: 'Courier New', Courier, monospace;
                            font-size: 22px;
                            letter-spacing: 2px;
                            font-weight: 700;
                            margin: 18px 0 10px;
                            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
                        }

                        .bank-card-holder {
                            font-size: 13px;
                            text-transform: uppercase;
                            letter-spacing: 1.5px;
                            font-weight: 600;
                            opacity: 0.95;
                        }

                        .form-group-custom {
                            margin-bottom: 16px;
                        }

                        .form-group-custom label {
                            display: block;
                            font-size: 13.5px;
                            font-weight: 600;
                            color: #334155;
                            margin-bottom: 6px;
                        }

                        .form-group-custom input,
                        .form-group-custom select {
                            width: 100%;
                            padding: 10px 14px;
                            border: 1px solid #cbd5e1;
                            border-radius: 8px;
                            font-size: 14px;
                            transition: all 0.2s;
                            box-sizing: border-box;
                        }

                        .form-group-custom input:focus,
                        .form-group-custom select:focus {
                            outline: none;
                            border-color: #2563eb;
                            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
                        }

                        .bank-badge-active {
                            background: #dcfce7;
                            color: #166534;
                            padding: 4px 10px;
                            border-radius: 20px;
                            font-size: 12px;
                            font-weight: 700;
                            display: inline-flex;
                            align-items: center;
                            gap: 5px;
                        }
                    </style>
                </head>

                <body data-context-path="${pageContext.request.contextPath}">

                    <div class="admin-wrapper">

                        <!-- ================= SIDEBAR (RBAC) ================= -->
                        <jsp:include page="/admin/includes/sidebar.jsp">
                            <jsp:param name="active" value="bank-accounts" />
                        </jsp:include>

                        <!-- ================= MAIN ================= -->
                        <main class="admin-main">

                            <!-- HEADER -->
                            <header class="admin-header">
                                <div class="header-left">
                                    <button class="sidebar-toggle" id="sidebarToggle" title="Menu">
                                        <i class="bi bi-list"></i>
                                    </button>

                                    <div class="admin-search">
                                        <i class="bi bi-search"></i>
                                        <input type="text" placeholder="Tìm kiếm tài khoản...">
                                    </div>
                                </div>

                                <div class="header-right">
                                    <div class="notification-wrapper">
                                        <button class="notification-button" id="notificationButton" title="Thông báo">
                                            <i class="bi bi-bell"></i>
                                            <span class="notification-badge">0</span>
                                        </button>
                                        <div class="notification-menu" id="notificationMenu">
                                            <div class="notification-title">
                                                <h4>Thông báo</h4>
                                            </div>
                                            <div class="notification-item">
                                                <div class="notification-icon">
                                                    <i class="bi bi-info-circle"></i>
                                                </div>
                                                <div class="notification-content">
                                                    <strong>Hệ thống sẵn sàng</strong>
                                                    <span>Chưa có thông báo mới</span>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="admin-profile">
                                        <div class="admin-avatar">
                                            <%= session.getAttribute("adminFullName") !=null ?
                                                session.getAttribute("adminFullName").toString().substring(0,
                                                1).toUpperCase() : "A" %>
                                        </div>
                                        <div class="admin-info">
                                            <strong>
                                                <%= session.getAttribute("adminFullName") !=null ?
                                                    session.getAttribute("adminFullName") : "Admin" %>
                                            </strong>
                                            <span>
                                                <%= session.getAttribute("adminRoleTitle") !=null ?
                                                    session.getAttribute("adminRoleTitle") : "Quản trị viên" %>
                                            </span>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn"
                                        title="Đăng xuất khỏi hệ thống">
                                        <i class="bi bi-box-arrow-right"></i>
                                        <span>Đăng xuất</span>
                                    </a>
                                </div>
                            </header>

                            <!-- CONTENT -->
                            <section class="admin-content">

                                <div class="page-header"
                                    style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:16px;">
                                    <div>
                                        <p class="page-subtitle">SHOPDUCK ADMIN</p>
                                        <h1 class="page-title">Quản lý Tài khoản nhận tiền</h1>
                                        <p style="color:#64748b; font-size:13.5px; margin:4px 0 0;">
                                            Cấu hình tài khoản ngân hàng nhận tiền chuyển khoản VietQR và nhận thông báo
                                            biến động số dư tức thì khi khách thanh toán.
                                        </p>
                                    </div>

                                    <div style="display:flex; gap:10px;">
                                        <button type="button"
                                            onclick="window.simulatePaymentNotification('DH' + Math.floor(100000 + Math.random() * 900000))"
                                            style="background:#10b981; color:#fff; border:none; padding:10px 18px; border-radius:8px; font-weight:700; font-size:13px; cursor:pointer; display:inline-flex; align-items:center; gap:8px; box-shadow:0 4px 12px rgba(16,185,129,0.35);">
                                            <i class="bi bi-lightning-charge-fill"></i> Test mô phỏng nhận tiền (App
                                            chuông kêu)
                                        </button>
                                    </div>
                                </div>

                                <c:if test="${not empty successMessage}">
                                    <div
                                        style="background:#ecfdf5; border:1px solid #86efac; color:#15803d; padding:12px 18px; border-radius:8px; margin-bottom:20px; font-size:14px; display:flex; align-items:center; gap:8px;">
                                        <i class="bi bi-check-circle-fill"></i> ${successMessage}
                                    </div>
                                </c:if>

                                <!-- GRID: TÀI KHOẢN HIỆN TẠI + FORM THÊM MỚI -->
                                <div class="bank-grid">

                                    <!-- CỘT 1: THẺ ATM ẢO & MÃ VIETQR ĐANG KÍCH HOẠT -->
                                    <div>
                                        <div
                                            style="background:#fff; border-radius:14px; padding:22px; border:1px solid #e2e8f0; box-shadow:0 2px 10px rgba(0,0,0,0.03);">
                                            <div
                                                style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px;">
                                                <h3 style="margin:0; font-size:16px; font-weight:700; color:#0f172a;">
                                                    <i class="bi bi-check-circle-fill" style="color:#10b981;"></i> Tài
                                                    khoản đang nhận tiền
                                                </h3>
                                                <span class="bank-badge-active">
                                                    <i class="bi bi-broadcast"></i> ĐANG KÍCH HOẠT
                                                </span>
                                            </div>

                                            <!-- THẺ ATM ẢO -->
                                            <div class="bank-card-visual" id="activeCardVisual">
                                                <div
                                                    style="display:flex; justify-content:space-between; align-items:center;">
                                                    <strong style="font-size:16px; letter-spacing:0.5px;"
                                                        id="cardBankName">
                                                        <c:out value="${activeAccount.bankName}" />
                                                    </strong>
                                                    <span style="font-weight:800; font-size:16px; opacity:0.9;">VietQR
                                                        24/7</span>
                                                </div>

                                                <div class="bank-card-chip"></div>

                                                <div class="bank-card-number" id="cardAccountNumber">
                                                    <c:out value="${activeAccount.accountNumber}" />
                                                </div>

                                                <div
                                                    style="display:flex; justify-content:space-between; align-items:flex-end;">
                                                    <div>
                                                        <div
                                                            style="font-size:10px; opacity:0.8; text-transform:uppercase;">
                                                            Chủ tài khoản</div>
                                                        <div class="bank-card-holder" id="cardAccountName">
                                                            <c:out value="${activeAccount.accountName}" />
                                                        </div>
                                                    </div>
                                                    <div style="font-size:11px; opacity:0.9;">NAPAS 247</div>
                                                </div>
                                            </div>

                                            <!-- MÃ QR XEM TRƯỚC -->
                                            <div
                                                style="margin-top:20px; padding:16px; background:#f8fafc; border:1px dashed #cbd5e1; border-radius:12px; text-align:center;">
                                                <div
                                                    style="font-size:12.5px; font-weight:600; color:#475569; margin-bottom:10px;">
                                                    <i class="bi bi-qr-code"></i> Mã VietQR sẽ hiển thị khi khách thanh
                                                    toán
                                                </div>
                                                <img id="qrPreviewImg"
                                                    src="https://img.vietqr.io/image/${activeAccount.bankCode}-${activeAccount.accountNumber}-compact2.png?amount=50000&accountName=${activeAccount.accountName}&addInfo=SHOPDUCK"
                                                    alt="VietQR Preview"
                                                    style="max-width:220px; height:auto; border-radius:10px; box-shadow:0 4px 12px rgba(0,0,0,0.08);">
                                                <div style="font-size:12px; color:#64748b; margin-top:8px;">
                                                    Quét bằng bất kỳ App Ngân hàng nào tại Việt Nam
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- CỘT 2: FORM THÊM / CẬP NHẬT TÀI KHOẢN -->
                                    <div>
                                        <div
                                            style="background:#fff; border-radius:14px; padding:22px; border:1px solid #e2e8f0; box-shadow:0 2px 10px rgba(0,0,0,0.03);">
                                            <h3
                                                style="margin:0 0 16px 0; font-size:16px; font-weight:700; color:#0f172a;">
                                                <i class="bi bi-gear-wide-connected" style="color:#2563eb;"></i> Cấu
                                                hình tài khoản nhận tiền & SePay
                                            </h3>

                                            <!-- HƯỚNG DẪN NHANH SEPAY -->
                                            <div
                                                style="background:#eff6ff; border:1px solid #bfdbfe; border-radius:10px; padding:14px; margin-bottom:16px;">
                                                <div
                                                    style="font-weight:700; color:#1e40af; font-size:13.5px; margin-bottom:8px; display:flex; align-items:center; gap:6px;">
                                                    <i class="bi bi-lightning-charge-fill" style="color:#f59e0b;"></i>
                                                    KẾT NỐI SEPAY ĐỂ TỰ ĐỘNG BÁO TIỀN VỀ (1 GIÂY):
                                                </div>
                                                <ol
                                                    style="margin:0; padding-left:20px; font-size:12.5px; color:#334155; line-height:1.6;">
                                                    <li>Mở tab <strong style="color:#2563eb;">my.sepay</strong> đang có
                                                        sẵn trên trình duyệt (hoặc <a
                                                            href="https://my.sepay.vn/integrations/api-tokens"
                                                            target="_blank"
                                                            style="color:#2563eb; font-weight:600; text-decoration:underline;">nhấp
                                                            vào đây</a>).</li>
                                                    <li>Vào mục <strong>Tích hợp / Cấu hình API</strong> &rarr; Sao chép
                                                        mã <strong>API Token</strong>.</li>
                                                    <li>Dán mã Token vào ô <strong>SePay API Token</strong> bên dưới rồi
                                                        bấm <strong>Lưu & Kích hoạt</strong>.</li>
                                                </ol>
                                            </div>

                                            <form action="${pageContext.request.contextPath}/admin/bank-accounts"
                                                method="POST" id="bankForm">
                                                <input type="hidden" name="action" value="save">

                                                <div class="form-group-custom">
                                                    <label for="bankSelect"><i class="bi bi-bank"></i> Ngân hàng thụ
                                                        hưởng</label>
                                                    <select id="bankSelect" name="bankCode" required
                                                        onchange="handleBankChange(this)">
                                                        <option value="MB" data-name="MB Bank (Ngân hàng TMCP Quân Đội)"
                                                            ${activeAccount.bankCode=='MB' ? 'selected' : '' }>MB Bank
                                                            (Ngân Hàng Quân Đội)</option>
                                                        <option value="VCB"
                                                            data-name="Vietcombank (Ngân hàng TMCP Ngoại Thương)"
                                                            ${activeAccount.bankCode=='VCB' ? 'selected' : '' }>
                                                            Vietcombank</option>
                                                        <option value="TCB"
                                                            data-name="Techcombank (Ngân hàng TMCP Kỹ Thương)"
                                                            ${activeAccount.bankCode=='TCB' ? 'selected' : '' }>
                                                            Techcombank</option>
                                                        <option value="ACB" data-name="ACB (Ngân hàng TMCP Á Châu)"
                                                            ${activeAccount.bankCode=='ACB' ? 'selected' : '' }>ACB
                                                        </option>
                                                        <option value="VPB"
                                                            data-name="VPBank (Ngân hàng TMCP Việt Nam Thịnh Vượng)"
                                                            ${activeAccount.bankCode=='VPB' ? 'selected' : '' }>VPBank
                                                        </option>
                                                        <option value="BIDV"
                                                            data-name="BIDV (Ngân hàng TMCP Đầu tư và Phát triển)"
                                                            ${activeAccount.bankCode=='BIDV' ? 'selected' : '' }>BIDV
                                                        </option>
                                                        <option value="CTG"
                                                            data-name="VietinBank (Ngân hàng TMCP Công Thương)"
                                                            ${activeAccount.bankCode=='CTG' ? 'selected' : '' }>
                                                            VietinBank</option>
                                                        <option value="TPB"
                                                            data-name="TPBank (Ngân hàng TMCP Tiên Phong)"
                                                            ${activeAccount.bankCode=='TPB' ? 'selected' : '' }>TPBank
                                                        </option>
                                                        <option value="VBA" data-name="Agribank (Ngân hàng Nông nghiệp)"
                                                            ${activeAccount.bankCode=='VBA' ? 'selected' : '' }>Agribank
                                                        </option>
                                                        <option value="STB"
                                                            data-name="Sacombank (Ngân hàng TMCP Sài Gòn Thương Tín)"
                                                            ${activeAccount.bankCode=='STB' ? 'selected' : '' }>
                                                            Sacombank</option>
                                                        <option value="VIB"
                                                            data-name="VIB (Ngân hàng TMCP Quốc Tế Việt Nam)"
                                                            ${activeAccount.bankCode=='VIB' ? 'selected' : '' }>VIB
                                                        </option>
                                                    </select>
                                                    <input type="hidden" id="bankNameInput" name="bankName"
                                                        value="${not empty activeAccount.bankName ? activeAccount.bankName : 'MB Bank (Ngân hàng TMCP Quân Đội)'}">
                                                </div>

                                                <div class="form-group-custom">
                                                    <label for="accountNumberInput"><i class="bi bi-credit-card"></i> Số
                                                        tài khoản ngân hàng</label>
                                                    <input type="text" id="accountNumberInput" name="accountNumber"
                                                        value="${not empty activeAccount.accountNumber ? activeAccount.accountNumber : '40020720059999'}"
                                                        placeholder="Ví dụ: 40020720059999" required
                                                        oninput="updateLivePreview()">
                                                </div>

                                                <div class="form-group-custom">
                                                    <label for="accountNameInput"><i class="bi bi-person"></i> Tên chủ
                                                        tài khoản (Viết hoa không dấu)</label>
                                                    <input type="text" id="accountNameInput" name="accountName"
                                                        value="${not empty activeAccount.accountName ? activeAccount.accountName : 'MAI THANH CONG'}"
                                                        placeholder="Ví dụ: MAI THANH CONG" required
                                                        style="text-transform:uppercase;"
                                                        oninput="this.value = this.value.toUpperCase(); updateLivePreview();">
                                                </div>

                                                <div class="form-group-custom">
                                                    <label for="sepayTokenInput">
                                                        <i class="bi bi-key-fill" style="color:#2563eb;"></i> SePay API
                                                        Token (Tự động nhận thông báo tiền về từ App MB)
                                                    </label>
                                                    <input type="text" id="sepayTokenInput" name="sepayToken"
                                                        value="${activeAccount.sepayToken}"
                                                        placeholder="Dán mã Token từ https://my.sepay.vn vào đây">

                                                    <div
                                                        style="display:flex; gap:10px; margin-top:8px; flex-wrap:wrap;">
                                                        <button type="button" id="btnTestSepay"
                                                            onclick="testSepayConnectionLive()"
                                                            style="background:#f1f5f9; color:#1e293b; border:1px solid #cbd5e1; padding:8px 14px; border-radius:6px; font-size:12.5px; font-weight:600; cursor:pointer; display:inline-flex; align-items:center; gap:6px;">
                                                            <i class="bi bi-shield-check" style="color:#2563eb;"></i>
                                                            Kiểm tra kết nối SePay ngay
                                                        </button>
                                                        <a href="https://my.sepay.vn/integrations/api-tokens"
                                                            target="_blank"
                                                            style="background:#f8fafc; color:#2563eb; border:1px solid #e2e8f0; padding:8px 12px; border-radius:6px; font-size:12.5px; font-weight:600; text-decoration:none; display:inline-flex; align-items:center; gap:6px;">
                                                            <i class="bi bi-box-arrow-up-right"></i> Lấy Token trên
                                                            SePay
                                                        </a>
                                                    </div>
                                                    <div id="sepayTestAlert"
                                                        style="display:none; margin-top:10px; padding:10px 14px; border-radius:8px; font-size:13px; font-weight:600;">
                                                    </div>
                                                </div>

                                                <div style="margin:18px 0; display:flex; align-items:center; gap:8px;">
                                                    <input type="checkbox" id="isActiveCheck" name="isActive" checked
                                                        style="width:18px; height:18px; cursor:pointer;">
                                                    <label for="isActiveCheck"
                                                        style="font-size:13.5px; font-weight:600; color:#1e293b; cursor:pointer;">
                                                        Kích hoạt làm tài khoản nhận tiền chính của ShopDuck ngay bây
                                                        giờ
                                                    </label>
                                                </div>

                                                <button type="submit"
                                                    style="width:100%; background:#2563eb; color:#fff; border:none; padding:12px; border-radius:8px; font-size:14.5px; font-weight:700; cursor:pointer; box-shadow:0 4px 12px rgba(37,99,235,0.3);">
                                                    <i class="bi bi-save"></i> Lưu & Kích hoạt tài khoản nhận tiền
                                                </button>
                                            </form>
                                        </div>
                                    </div>

                                </div>

                                <!-- DANH SÁCH TÀI KHOẢN NGÂN HÀNG ĐÃ LƯU -->
                                <div
                                    style="background:#fff; border-radius:14px; padding:22px; border:1px solid #e2e8f0; box-shadow:0 2px 10px rgba(0,0,0,0.03);">
                                    <h3 style="margin:0 0 16px 0; font-size:16px; font-weight:700; color:#0f172a;">
                                        <i class="bi bi-list-columns-reverse"></i> Danh sách tài khoản nhận tiền đã cấu
                                        hình
                                    </h3>

                                    <div class="table-wrapper">
                                        <table class="order-table">
                                            <thead>
                                                <tr>
                                                    <th>STT</th>
                                                    <th>Ngân hàng</th>
                                                    <th>Số tài khoản</th>
                                                    <th>Chủ tài khoản</th>
                                                    <th>Cổng tự động (SePay)</th>
                                                    <th>Trạng thái</th>
                                                    <th>Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="acc" items="${bankAccounts}" varStatus="status">
                                                    <tr>
                                                        <td>${status.index + 1}</td>
                                                        <td>
                                                            <strong>
                                                                <c:out value="${acc.bankName}" />
                                                            </strong>
                                                            <span
                                                                style="font-size:12px; color:#64748b; display:block;">Mã:
                                                                ${acc.bankCode}</span>
                                                        </td>
                                                        <td>
                                                            <strong
                                                                style="font-family:monospace; font-size:15px; color:#1e40af;">
                                                                <c:out value="${acc.accountNumber}" />
                                                            </strong>
                                                        </td>
                                                        <td>
                                                            <strong style="text-transform:uppercase;">
                                                                <c:out value="${acc.accountName}" />
                                                            </strong>
                                                        </td>
                                                        <td>
                                                            <c:choose>
                                                                <c:when test="${not empty acc.sepayToken}">
                                                                    <span
                                                                        style="color:#16a34a; font-size:12.5px; font-weight:600;">
                                                                        <i class="bi bi-check-circle-fill"></i> Đã kết
                                                                        nối SePay API
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span style="color:#94a3b8; font-size:12.5px;">Chưa
                                                                        cấu hình token</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td>
                                                            <c:choose>
                                                                <c:when test="${acc.active}">
                                                                    <span class="bank-badge-active">
                                                                        <i class="bi bi-check2-circle"></i> Đang nhận
                                                                        tiền
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span style="color:#64748b; font-size:12.5px;">Chờ
                                                                        kích hoạt</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td>
                                                            <c:if test="${not acc.active}">
                                                                <form
                                                                    action="${pageContext.request.contextPath}/admin/bank-accounts"
                                                                    method="POST" style="display:inline-block;">
                                                                    <input type="hidden" name="action"
                                                                        value="set-active">
                                                                    <input type="hidden" name="id" value="${acc.id}">
                                                                    <button type="submit"
                                                                        style="background:#16a34a; color:#fff; border:none; padding:6px 12px; border-radius:6px; font-size:12px; font-weight:600; cursor:pointer;">
                                                                        <i class="bi bi-check-lg"></i> Kích hoạt
                                                                    </button>
                                                                </form>
                                                                <form
                                                                    action="${pageContext.request.contextPath}/admin/bank-accounts"
                                                                    method="POST"
                                                                    style="display:inline-block; margin-left:6px;"
                                                                    onsubmit="return confirm('Bạn có chắc muốn xóa tài khoản này?')">
                                                                    <input type="hidden" name="action" value="delete">
                                                                    <input type="hidden" name="id" value="${acc.id}">
                                                                    <button type="submit"
                                                                        style="background:#ef4444; color:#fff; border:none; padding:6px 10px; border-radius:6px; font-size:12px; font-weight:600; cursor:pointer;">
                                                                        <i class="bi bi-trash"></i>
                                                                    </button>
                                                                </form>
                                                            </c:if>
                                                            <c:if test="${acc.active}">
                                                                <span
                                                                    style="color:#059669; font-size:12px; font-weight:700;"><i
                                                                        class="bi bi-shield-check"></i> Đang hoạt
                                                                    động</span>
                                                            </c:if>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                            </section>

                        </main>

                    </div>

                    <!-- Scripts -->
                    <script
                        src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script>
                        function handleBankChange(select) {
                            const option = select.options[select.selectedIndex];
                            const bankName = option.dataset.name || option.text;
                            document.getElementById('bankNameInput').value = bankName;
                            updateLivePreview();
                        }

                        function updateLivePreview() {
                            const select = document.getElementById('bankSelect');
                            const bankCode = select.value;
                            const bankName = document.getElementById('bankNameInput').value;
                            const accNum = document.getElementById('accountNumberInput').value || '${activeAccount.accountNumber}';
                            const accName = document.getElementById('accountNameInput').value || '${activeAccount.accountName}';

                            // Cập nhật thẻ trực quan
                            document.getElementById('cardBankName').textContent = bankName;
                            document.getElementById('cardAccountNumber').textContent = accNum;
                            document.getElementById('cardAccountName').textContent = accName;

                            // Cập nhật QR xem trước
                            const qr = document.getElementById('qrPreviewImg');
                            if (qr && accNum) {
                                qr.src = 'https://img.vietqr.io/image/' + bankCode + '-' + encodeURIComponent(accNum) + '-compact2.png?amount=50000&accountName=' + encodeURIComponent(accName) + '&addInfo=SHOPDUCK';
                            }
                        }

                        function testSepayConnectionLive() {
                            const tokenInput = document.getElementById('sepayTokenInput');
                            const alertBox = document.getElementById('sepayTestAlert');
                            const btn = document.getElementById('btnTestSepay');
                            const token = tokenInput ? tokenInput.value.trim() : '';

                            if (!token) {
                                alertBox.style.display = 'block';
                                alertBox.style.background = '#fef2f2';
                                alertBox.style.border = '1px solid #fecaca';
                                alertBox.style.color = '#b91c1c';
                                alertBox.innerHTML = '<i class="bi bi-exclamation-triangle-fill"></i> Vui lòng dán SePay API Token vào ô trước khi kiểm tra!';
                                return;
                            }

                            btn.disabled = true;
                            const oldText = btn.innerHTML;
                            btn.innerHTML = '<span style="display:inline-block; animation:spin 1s linear infinite;">⏳</span> Đang kiểm tra SePay...';

                            fetch('${pageContext.request.contextPath}/admin/bank-accounts', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                                body: 'action=test-sepay&token=' + encodeURIComponent(token)
                            })
                                .then(res => res.json())
                                .then(data => {
                                    btn.disabled = false;
                                    btn.innerHTML = oldText;
                                    alertBox.style.display = 'block';
                                    if (data && data.success) {
                                        alertBox.style.background = '#f0fdf4';
                                        alertBox.style.border = '1px solid #bbf7d0';
                                        alertBox.style.color = '#15803d';
                                        alertBox.innerHTML = '<i class="bi bi-check-circle-fill"></i> ' + (data.message || 'Kết nối SePay thành công!');
                                    } else {
                                        alertBox.style.background = '#fef2f2';
                                        alertBox.style.border = '1px solid #fecaca';
                                        alertBox.style.color = '#b91c1c';
                                        alertBox.innerHTML = '<i class="bi bi-x-circle-fill"></i> ' + (data.message || 'Kết nối SePay thất bại, vui lòng kiểm tra lại token!');
                                    }
                                })
                                .catch(err => {
                                    btn.disabled = false;
                                    btn.innerHTML = oldText;
                                    alertBox.style.display = 'block';
                                    alertBox.style.background = '#fef2f2';
                                    alertBox.style.border = '1px solid #fecaca';
                                    alertBox.style.color = '#b91c1c';
                                    alertBox.innerHTML = '<i class="bi bi-exclamation-triangle-fill"></i> Lỗi gửi yêu cầu kiểm tra: ' + err;
                                });
                        }
                    </script>

                </body>

                </html>