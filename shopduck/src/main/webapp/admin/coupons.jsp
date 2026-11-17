<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Quản lý Mã giảm giá - ShopDuck Admin</title>

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS Admin -->
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">

                    <style>
                        .coupon-code-badge {
                            font-family: 'Space Grotesk', 'Courier New', Courier, monospace;
                            font-size: 14px;
                            font-weight: 800;
                            letter-spacing: 1.2px;
                            padding: 8px 14px;
                            background: linear-gradient(135deg, #fffbeb 0%, #fef3c7 100%);
                            color: #92400e;
                            border: 1.5px dashed #f59e0b;
                            border-radius: 9px;
                            display: inline-flex;
                            align-items: center;
                            gap: 7px;
                            transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                        }

                        .coupon-code-badge:hover {
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                            color: #ffffff;
                            border-color: transparent;
                            transform: translateY(-2px) scale(1.03);
                            box-shadow: 0 8px 20px rgba(217, 119, 6, 0.35);
                        }

                        .coupon-code-badge:hover .bi-tag-fill {
                            color: #ffffff !important;
                        }

                        .badge-status-active {
                            background: #dcfce7;
                            color: #15803d;
                            border: 1px solid #86efac;
                            padding: 5px 12px;
                            border-radius: 99px;
                            font-size: 12px;
                            font-weight: 700;
                            display: inline-flex;
                            align-items: center;
                            gap: 5px;
                            transition: all 0.2s ease;
                        }

                        .badge-status-expired {
                            background: #fee2e2;
                            color: #b91c1c;
                            border: 1px solid #fca5a5;
                            padding: 5px 12px;
                            border-radius: 99px;
                            font-size: 12px;
                            font-weight: 700;
                            display: inline-flex;
                            align-items: center;
                            gap: 5px;
                        }

                        .badge-status-paused {
                            background: #f1f5f9;
                            color: #64748b;
                            border: 1px solid #cbd5e1;
                            padding: 5px 12px;
                            border-radius: 99px;
                            font-size: 12px;
                            font-weight: 700;
                            display: inline-flex;
                            align-items: center;
                            gap: 5px;
                            transition: all 0.2s ease;
                        }

                        button:hover .badge-status-paused {
                            background: #0f172a;
                            color: #ffffff;
                            border-color: #0f172a;
                        }

                        .voucher-preview-card {
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                            color: #fff;
                            border-radius: 12px;
                            padding: 16px 20px;
                            box-shadow: 0 4px 14px rgba(217, 119, 6, 0.25);
                            position: relative;
                            overflow: hidden;
                            display: flex;
                            justify-content: space-between;
                            align-items: center;
                            margin-bottom: 20px;
                        }

                        .voucher-preview-card::before {
                            content: '';
                            position: absolute;
                            left: -12px;
                            top: 50%;
                            transform: translateY(-50%);
                            width: 24px;
                            height: 24px;
                            background: #fff;
                            border-radius: 50%;
                        }

                        .voucher-preview-card::after {
                            content: '';
                            position: absolute;
                            right: -12px;
                            top: 50%;
                            transform: translateY(-50%);
                            width: 24px;
                            height: 24px;
                            background: #fff;
                            border-radius: 50%;
                        }

                        /* ===== HEADER TRANG ===== */
                        .page-head-row {
                            display: flex;
                            justify-content: space-between;
                            align-items: center;
                            flex-wrap: wrap;
                            gap: 14px;
                            margin-bottom: 26px;
                        }

                        .page-head-title {
                            margin: 0;
                            font-size: 24px;
                            font-weight: 800;
                            color: #0f172a;
                            letter-spacing: 0.2px;
                        }

                        .page-head-title i {
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                            -webkit-background-clip: text;
                            background-clip: text;
                            -webkit-text-fill-color: transparent;
                        }

                        .page-head-sub {
                            margin: 6px 0 0;
                            color: #64748b;
                            font-size: 13.5px;
                        }

                        .btn-add-coupon {
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                            color: #fff;
                            border: none;
                            padding: 12px 24px;
                            border-radius: 12px;
                            font-size: 14px;
                            font-weight: 700;
                            cursor: pointer;
                            display: inline-flex;
                            align-items: center;
                            gap: 9px;
                            box-shadow: 0 8px 20px rgba(217, 119, 6, 0.3);
                            transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                        }

                        .btn-add-coupon:hover {
                            transform: translateY(-2px);
                            box-shadow: 0 12px 26px rgba(217, 119, 6, 0.4);
                            filter: brightness(1.05);
                        }

                        /* ===== THẺ THỐNG KÊ ===== */
                        .stat-cards {
                            display: grid;
                            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
                            gap: 18px;
                            margin-bottom: 26px;
                        }

                        .stat-card {
                            background: #fff;
                            border: 1px solid #e2e8f0;
                            border-radius: 16px;
                            padding: 20px 22px;
                            display: flex;
                            align-items: center;
                            gap: 16px;
                            position: relative;
                            overflow: hidden;
                            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
                        }

                        .stat-card::before {
                            content: '';
                            position: absolute;
                            left: 0;
                            top: 0;
                            bottom: 0;
                            width: 4px;
                        }

                        .stat-card.stat-blue::before {
                            background: linear-gradient(180deg, #3b82f6, #2563eb);
                        }

                        .stat-card.stat-green::before {
                            background: linear-gradient(180deg, #22c55e, #16a34a);
                        }

                        .stat-card.stat-amber::before {
                            background: linear-gradient(180deg, #f59e0b, #d97706);
                        }

                        .stat-card:hover {
                            transform: translateY(-4px);
                            box-shadow: 0 12px 28px rgba(15, 23, 42, 0.08);
                            border-color: #cbd5e1;
                        }

                        .stat-icon {
                            width: 52px;
                            height: 52px;
                            border-radius: 14px;
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            font-size: 24px;
                            flex-shrink: 0;
                        }

                        .stat-blue .stat-icon {
                            background: #eff6ff;
                            color: #2563eb;
                        }

                        .stat-green .stat-icon {
                            background: #f0fdf4;
                            color: #16a34a;
                        }

                        .stat-amber .stat-icon {
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                            color: #fff;
                            box-shadow: 0 6px 14px rgba(217, 119, 6, 0.3);
                        }

                        .stat-label {
                            font-size: 12.5px;
                            color: #64748b;
                            font-weight: 600;
                        }

                        .stat-value {
                            font-size: 24px;
                            font-weight: 800;
                            color: #0f172a;
                            margin-top: 2px;
                        }

                        .stat-green .stat-value {
                            color: #16a34a;
                        }

                        .stat-amber .stat-value {
                            color: #d97706;
                        }

                        .stat-unit {
                            font-size: 13px;
                            font-weight: 600;
                            color: #94a3b8;
                        }

                        /* Modal styling */
                        .custom-modal-backdrop {
                            position: fixed;
                            top: 0;
                            left: 0;
                            width: 100%;
                            height: 100%;
                            background: rgba(15, 23, 42, 0.6);
                            backdrop-filter: blur(4px);
                            display: none;
                            justify-content: center;
                            align-items: center;
                            z-index: 1050;
                        }

                        .custom-modal-dialog {
                            background: #fff;
                            border-radius: 16px;
                            width: 100%;
                            max-width: 620px;
                            max-height: 90vh;
                            overflow-y: auto;
                            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
                            padding: 24px 28px;
                            position: relative;
                        }

                        .form-row {
                            display: grid;
                            grid-template-columns: 1fr 1fr;
                            gap: 16px;
                        }

                        @media (max-width: 600px) {
                            .form-row {
                                grid-template-columns: 1fr;
                            }
                        }

                        .form-group-custom {
                            margin-bottom: 14px;
                        }

                        .form-group-custom label {
                            display: block;
                            font-size: 13px;
                            font-weight: 600;
                            color: #334155;
                            margin-bottom: 6px;
                        }

                        .form-group-custom input,
                        .form-group-custom select,
                        .form-group-custom textarea {
                            width: 100%;
                            padding: 10px 12px;
                            border: 1px solid #cbd5e1;
                            border-radius: 8px;
                            font-size: 13.5px;
                            outline: none;
                            transition: border-color 0.2s;
                            box-sizing: border-box;
                        }

                        .form-group-custom input:focus,
                        .form-group-custom select:focus,
                        .form-group-custom textarea:focus {
                            border-color: #d97706;
                            box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.15);
                        }

                        /* ===== KHUNG BẢNG ===== */
                        .coupon-card-box {
                            background: #fff;
                            border-radius: 16px;
                            padding: 10px;
                            border: 1px solid #e2e8f0;
                            box-shadow: 0 2px 12px rgba(15, 23, 42, 0.04);
                        }

                        #couponTable thead th {
                            background: #f8fafc;
                            color: #475569;
                            text-transform: uppercase;
                            letter-spacing: 0.8px;
                            font-size: 11px;
                            padding: 14px 16px;
                            border-bottom: 2px solid #e2e8f0;
                        }

                        #couponTable tbody tr {
                            transition: background 0.2s ease, box-shadow 0.2s ease;
                        }

                        #couponTable tbody tr:hover {
                            background: #fffbeb;
                            box-shadow: inset 3px 0 0 #f59e0b;
                        }

                        .coupon-cell-title {
                            font-weight: 700;
                            color: #0f172a;
                            font-size: 14px;
                        }

                        .coupon-cell-desc {
                            font-size: 12px;
                            color: #64748b;
                            margin-top: 3px;
                            line-height: 1.5;
                        }

                        /* ===== PILL MỨC GIẢM ===== */
                        .discount-pill {
                            display: inline-flex;
                            align-items: center;
                            gap: 6px;
                            padding: 6px 12px;
                            border-radius: 9px;
                            font-weight: 800;
                            font-size: 13.5px;
                            white-space: nowrap;
                        }

                        .discount-pill.discount-percent {
                            background: #fff1f2;
                            color: #e11d48;
                            border: 1px solid #fecdd3;
                        }

                        .discount-pill.discount-fixed {
                            background: #ecfdf5;
                            color: #059669;
                            border: 1px solid #a7f3d0;
                        }

                        .discount-max-note {
                            font-size: 11.5px;
                            color: #64748b;
                            margin-top: 5px;
                        }

                        .min-order-value {
                            font-size: 13px;
                            font-weight: 700;
                            color: #334155;
                        }

                        .min-order-any {
                            color: #94a3b8;
                            font-size: 12.5px;
                            font-style: italic;
                        }

                        /* ===== HẠN DÙNG ===== */
                        .expiry-line {
                            font-size: 12.5px;
                            color: #1e293b;
                            font-weight: 600;
                            display: flex;
                            align-items: center;
                            gap: 6px;
                        }

                        .expiry-line i {
                            color: #d97706;
                        }

                        .expiry-badge-wrap {
                            margin-top: 7px;
                        }

                        /* ===== TIẾN TRÌNH SỬ DỤNG ===== */
                        .usage-num {
                            font-weight: 800;
                            color: #0f172a;
                            font-size: 14px;
                        }

                        .usage-limit {
                            color: #94a3b8;
                            font-size: 12px;
                        }

                        .usage-bar {
                            width: 88px;
                            height: 6px;
                            background: #e2e8f0;
                            border-radius: 99px;
                            margin: 7px auto 0;
                            overflow: hidden;
                        }

                        .usage-fill {
                            height: 100%;
                            border-radius: 99px;
                            background: linear-gradient(90deg, #f59e0b, #d97706);
                            transition: width 0.6s ease;
                        }

                        .usage-fill.usage-fill-unlimited {
                            background: linear-gradient(90deg, #94a3b8, #64748b);
                        }

                        /* ===== NÚT THAO TÁC ===== */
                        .icon-btn {
                            padding: 7px 11px;
                            border-radius: 8px;
                            font-size: 12.5px;
                            font-weight: 600;
                            cursor: pointer;
                            border: 1px solid transparent;
                            transition: all 0.2s ease;
                        }

                        .icon-btn-edit {
                            background: #f1f5f9;
                            color: #0f172a;
                            border-color: #cbd5e1;
                        }

                        .icon-btn-edit:hover {
                            background: #0f172a;
                            color: #fff;
                            border-color: #0f172a;
                            transform: translateY(-2px);
                        }

                        .icon-btn-delete {
                            background: #fee2e2;
                            color: #b91c1c;
                            border-color: #fecaca;
                            margin-left: 6px;
                        }

                        .icon-btn-delete:hover {
                            background: #dc2626;
                            color: #fff;
                            border-color: #dc2626;
                            transform: translateY(-2px);
                        }

                        /* ===== MODAL & PREVIEW ===== */
                        .custom-modal-backdrop {
                            animation: modalFade 0.25s ease;
                        }

                        .custom-modal-dialog {
                            animation: modalSlide 0.35s cubic-bezier(0.16, 1, 0.3, 1);
                        }

                        @keyframes modalFade {
                            from {
                                opacity: 0;
                            }
                            to {
                                opacity: 1;
                            }
                        }

                        @keyframes modalSlide {
                            from {
                                opacity: 0;
                                transform: translateY(24px) scale(0.98);
                            }
                            to {
                                opacity: 1;
                                transform: translateY(0) scale(1);
                            }
                        }

                        .voucher-preview-card {
                            background:
                                repeating-linear-gradient(-45deg, rgba(255, 255, 255, 0.09) 0 12px, transparent 12px 24px),
                                linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                        }

                        @media (max-width: 720px) {
                            .stat-cards {
                                grid-template-columns: 1fr 1fr;
                            }
                        }

                        @media (max-width: 480px) {
                            .stat-cards {
                                grid-template-columns: 1fr;
                            }
                        }
                    </style>
                </head>

                <body data-context-path="${pageContext.request.contextPath}">

                    <div class="admin-wrapper">

                        <!-- ================= SIDEBAR (RBAC) ================= -->
                        <jsp:include page="/admin/includes/sidebar.jsp">
                            <jsp:param name="active" value="coupons"/>
                        </jsp:include>

                        <!-- ================= MAIN ================= -->
                        <main class="admin-main">

                            <!-- HEADER -->
                            <header class="admin-header">
                                <div class="header-left">
                                    <button class="menu-toggle-btn" id="sidebarToggle">
                                        <i class="bi bi-list"></i>
                                    </button>
                                    <div class="header-search">
                                        <i class="bi bi-search"></i>
                                        <input type="text" id="couponSearchInput" placeholder="Tìm mã giảm giá..."
                                            oninput="filterCoupons()">
                                    </div>
                                </div>

                                <div class="header-right">
                                    <div class="notification-wrapper">
                                        <button type="button" class="notification-button" title="Thông báo" id="notificationButton">
                                            <i class="bi bi-bell"></i>
                                            <span class="notification-badge" id="adminNotificationBadge" style="display:none;">0</span>
                                        </button>
                                        <div class="notification-menu" id="notificationMenu"></div>
                                    </div>
                                    <div class="admin-user">
                                        <div class="admin-avatar">
                                            <%= session.getAttribute("adminFullName") != null ? session.getAttribute("adminFullName").toString().substring(0, 1).toUpperCase() : "A" %>
                                        </div>
                                        <div class="admin-info">
                                            <strong><%= session.getAttribute("adminFullName") != null ? session.getAttribute("adminFullName") : "Admin" %></strong>
                                            <span><%= session.getAttribute("adminRoleTitle") != null ? session.getAttribute("adminRoleTitle") : "Quản trị viên" %></span>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn" title="Đăng xuất khỏi hệ thống">
                                        <i class="bi bi-box-arrow-right"></i>
                                        <span>Đăng xuất</span>
                                    </a>
                                </div>
                            </header>

                            <!-- CONTENT -->
                            <section class="admin-content">

                                <!-- THÔNG BÁO FLASH MESSAGE -->
                                <c:if test="${not empty successMessage}">
                                    <div
                                        style="background:#dcfce7; border:1px solid #86efac; color:#166534; padding:12px 18px; border-radius:10px; margin-bottom:20px; font-weight:600; display:flex; align-items:center; gap:8px;">
                                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                                        <span>${successMessage}</span>
                                    </div>
                                </c:if>
                                <c:if test="${not empty errorMessage}">
                                    <div
                                        style="background:#fee2e2; border:1px solid #fca5a5; color:#991b1b; padding:12px 18px; border-radius:10px; margin-bottom:20px; font-weight:600; display:flex; align-items:center; gap:8px;">
                                        <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                        <span>${errorMessage}</span>
                                    </div>
                                </c:if>

                                <div class="page-head-row">
                                    <div>
                                        <h1 class="page-head-title">
                                            <i class="bi bi-ticket-perforated-fill"></i> Quản Lý
                                            Mã Giảm Giá (Vouchers)
                                        </h1>
                                        <p class="page-head-sub">
                                            Tạo và kiểm soát các chương trình khuyến mãi, thời hạn sử dụng và chiết khấu
                                            cho khách hàng.
                                        </p>
                                    </div>

                                    <button type="button" class="btn-add-coupon" onclick="openCreateCouponModal()">
                                        <i class="bi bi-plus-lg"></i> Thêm mã giảm giá mới
                                    </button>
                                </div>

                                <!-- CARDS THỐNG KÊ NHANH -->
                                <div class="stat-cards">
                                    <div class="stat-card stat-blue">
                                        <div class="stat-icon">
                                            <i class="bi bi-ticket-detailed"></i>
                                        </div>
                                        <div>
                                            <div class="stat-label">Tổng số mã</div>
                                            <div class="stat-value">${totalCount}</div>
                                        </div>
                                    </div>

                                    <div class="stat-card stat-green">
                                        <div class="stat-icon">
                                            <i class="bi bi-check2-circle"></i>
                                        </div>
                                        <div>
                                            <div class="stat-label">Đang có hiệu lực</div>
                                            <div class="stat-value">${activeCount}</div>
                                        </div>
                                    </div>

                                    <div class="stat-card stat-amber">
                                        <div class="stat-icon">
                                            <i class="bi bi-bag-check"></i>
                                        </div>
                                        <div>
                                            <div class="stat-label">Lượt đã sử dụng</div>
                                            <div class="stat-value">${totalUsed} <span class="stat-unit">lượt</span></div>
                                        </div>
                                    </div>
                                </div>

                                <!-- BẢNG DANH SÁCH MÃ GIẢM GIÁ -->
                                <div class="coupon-card-box">
                                    <div class="table-wrapper">
                                        <table class="order-table" id="couponTable">
                                            <thead>
                                                <tr>
                                                    <th>Mã Code</th>
                                                    <th>Chương trình & Mô tả</th>
                                                    <th>Mức giảm</th>
                                                    <th>Đơn tối thiểu</th>
                                                    <th>Thời hạn sử dụng</th>
                                                    <th style="text-align:center;">Đã dùng</th>
                                                    <th style="text-align:center;">Trạng thái</th>
                                                    <th style="text-align:right;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="c" items="${coupons}">
                                                    <tr class="coupon-row" data-code="${fn:toLowerCase(c.code)}"
                                                        data-title="${fn:toLowerCase(c.title)}">
                                                        <td>
                                                            <div class="coupon-code-badge" title="Bấm để sao chép"
                                                                onclick="copyCouponText('${c.code}', this)"
                                                                style="cursor:pointer;">
                                                                <i class="bi bi-tag-fill" style="color:#d97706;"></i>
                                                                <span>${c.code}</span>
                                                            </div>
                                                        </td>
                                                        <td>
                                                            <div class="coupon-cell-title">
                                                                <c:out value="${c.title}" />
                                                            </div>
                                                            <c:if test="${not empty c.description}">
                                                                <div class="coupon-cell-desc">
                                                                    <c:out value="${c.description}" />
                                                                </div>
                                                            </c:if>
                                                        </td>
                                                        <td>
                                                            <c:choose>
                                                                <c:when test="${c.discountType == 'PERCENT'}">
                                                                    <span class="discount-pill discount-percent">
                                                                        <i class="bi bi-percent"></i>
                                                                        Giảm
                                                                        <fmt:formatNumber value="${c.discountValue}"
                                                                            pattern="#" />%
                                                                    </span>
                                                                    <c:if test="${c.maxDiscountAmount > 0}">
                                                                        <div class="discount-max-note">
                                                                            Tối đa
                                                                            <fmt:formatNumber
                                                                                value="${c.maxDiscountAmount}"
                                                                                type="number" groupingUsed="true" />đ
                                                                        </div>
                                                                    </c:if>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="discount-pill discount-fixed">
                                                                        <i class="bi bi-cash-coin"></i>
                                                                        Giảm
                                                                        <fmt:formatNumber value="${c.discountValue}"
                                                                            type="number" groupingUsed="true" />đ
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td>
                                                            <c:choose>
                                                                <c:when test="${c.minOrderAmount > 0}">
                                                                    <span class="min-order-value">
                                                                        <fmt:formatNumber value="${c.minOrderAmount}"
                                                                            type="number" groupingUsed="true" />đ
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="min-order-any">Mọi
                                                                        đơn hàng</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td>
                                                            <div class="expiry-line">
                                                                <i class="bi bi-clock-history"></i> HSD:
                                                                ${c.formattedExpiry}
                                                            </div>
                                                            <div class="expiry-badge-wrap">
                                                                <c:choose>
                                                                    <c:when
                                                                        test="${c.remainingTimeText == 'Đã hết hạn'}">
                                                                        <span class="badge-status-expired"><i
                                                                                class="bi bi-x-circle-fill"></i> Đã hết
                                                                            hạn</span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="badge-status-active"><i
                                                                                class="bi bi-hourglass-split"></i>
                                                                            ${c.remainingTimeText}</span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                        </td>
                                                        <td style="text-align:center;">
                                                            <div>
                                                                <span class="usage-num">${c.usedCount}</span>
                                                                <c:choose>
                                                                    <c:when test="${c.usageLimit > 0}">
                                                                        <span class="usage-limit"> /
                                                                            ${c.usageLimit}</span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="usage-limit"> (vô
                                                                            hạn)</span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                            <c:choose>
                                                                <c:when test="${c.usageLimit > 0}">
                                                                    <div class="usage-bar">
                                                                        <div class="usage-fill"
                                                                            style="width:${(c.usedCount * 100) / c.usageLimit}%;"></div>
                                                                    </div>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <div class="usage-bar">
                                                                        <div class="usage-fill usage-fill-unlimited"
                                                                            style="width:100%;"></div>
                                                                    </div>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td style="text-align:center;">
                                                            <form
                                                                action="${pageContext.request.contextPath}/admin/coupons"
                                                                method="POST" style="display:inline;">
                                                                <input type="hidden" name="action" value="toggle">
                                                                <input type="hidden" name="id" value="${c.id}">
                                                                <button type="submit"
                                                                    style="background:none; border:none; cursor:pointer;"
                                                                    title="Bấm để bật/tắt">
                                                                    <c:choose>
                                                                        <c:when test="${c.active}">
                                                                            <span class="badge-status-active"><i
                                                                                    class="bi bi-toggle-on"
                                                                                    style="font-size:16px;"></i>
                                                                                Bật</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge-status-paused"><i
                                                                                    class="bi bi-toggle-off"
                                                                                    style="font-size:16px;"></i>
                                                                                Tắt</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </button>
                                                            </form>
                                                        </td>
                                                        <td style="text-align:right;">
                                                            <fmt:formatDate value="${c.startDate}"
                                                                pattern="yyyy-MM-dd'T'HH:mm" var="formattedStartDate" />
                                                            <fmt:formatDate value="${c.endDate}"
                                                                pattern="yyyy-MM-dd'T'HH:mm" var="formattedEndDate" />
                                                            <button type="button" class="btn-edit-coupon"
                                                                data-id="${c.id}" data-code="${fn:escapeXml(c.code)}"
                                                                data-title="${fn:escapeXml(c.title)}"
                                                                data-description="${fn:escapeXml(c.description)}"
                                                                data-discount-type="${c.discountType}"
                                                                data-discount-value="${c.discountValue}"
                                                                data-min-order-amount="${c.minOrderAmount}"
                                                                data-max-discount-amount="${c.maxDiscountAmount}"
                                                                data-usage-limit="${c.usageLimit}"
                                                                data-start-date="${formattedStartDate}"
                                                                data-end-date="${formattedEndDate}"
                                                                data-active="${c.active}"
                                                                onclick="openEditCouponModal(this)"
                                                                style="background:#f1f5f9; color:#0f172a; border:1px solid #cbd5e1; padding:6px 10px; border-radius:6px; font-size:12px; font-weight:600; cursor:pointer;"
                                                                title="Chỉnh sửa">
                                                                <i class="bi bi-pencil"></i>
                                                            </button>

                                                            <form
                                                                action="${pageContext.request.contextPath}/admin/coupons"
                                                                method="POST"
                                                                style="display:inline-block; margin-left:4px;"
                                                                onsubmit="return confirm('Bạn có chắc chắn muốn xóa mã giảm giá này?')">
                                                                <input type="hidden" name="action" value="delete">
                                                                <input type="hidden" name="id" value="${c.id}">
                                                                <button type="submit" class="icon-btn icon-btn-delete"
                                                                    title="Xóa mã">
                                                                    <i class="bi bi-trash"></i>
                                                                </button>
                                                            </form>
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

                    <!-- ================= MODAL THÊM / SỬA MÃ GIẢM GIÁ ================= -->
                    <div class="custom-modal-backdrop" id="couponModal">
                        <div class="custom-modal-dialog">
                            <div
                                style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
                                <h2 style="margin:0; font-size:18px; font-weight:800; color:#0f172a;" id="modalTitle">
                                    <i class="bi bi-ticket-perforated-fill" style="color:#f59e0b;"></i> Thêm mã giảm giá
                                    mới
                                </h2>
                                <button type="button" onclick="closeCouponModal()"
                                    style="background:none; border:none; font-size:22px; color:#64748b; cursor:pointer;">
                                    <i class="bi bi-x-lg"></i>
                                </button>
                            </div>

                            <!-- THẺ XEM TRƯỚC VOUCHER THỜI GIAN THỰC -->
                            <div class="voucher-preview-card" id="voucherPreviewBox">
                                <div>
                                    <span
                                        style="font-size:10.5px; text-transform:uppercase; letter-spacing:1px; opacity:0.9;">VOUCHER
                                        KHUYẾN MÃI</span>
                                    <div style="font-size:18px; font-weight:800; margin:2px 0;"
                                        id="previewDiscountText">Giảm 20.000đ</div>
                                    <div style="font-size:12px; opacity:0.95;" id="previewMinSpendText">Đơn tối thiểu
                                        100.000đ</div>
                                </div>
                                <div style="text-align:right;">
                                    <div style="background:#fff; color:#d97706; padding:4px 10px; border-radius:6px; font-weight:800; font-family:monospace; font-size:14px;"
                                        id="previewCodeText">
                                        DUCK20K
                                    </div>
                                    <div style="font-size:11px; margin-top:4px; opacity:0.9;" id="previewExpiryText">
                                        HSD: 30 ngày tới</div>
                                </div>
                            </div>

                            <form action="${pageContext.request.contextPath}/admin/coupons" method="POST"
                                id="couponForm">
                                <input type="hidden" name="action" id="formAction" value="add">
                                <input type="hidden" name="id" id="couponId" value="">

                                <div class="form-row">
                                    <div class="form-group-custom">
                                        <label for="inputCode"><i class="bi bi-tag"></i> Mã giảm giá (Viết liền, không
                                            dấu) <span style="color:#ef4444;">*</span></label>
                                        <input type="text" id="inputCode" name="code" placeholder="VD: DUCK20K, SALE50"
                                            required
                                            style="text-transform:uppercase; font-weight:700; letter-spacing:0.5px;"
                                            oninput="this.value = this.value.toUpperCase(); updateVoucherPreview();">
                                    </div>

                                    <div class="form-group-custom">
                                        <label for="inputTitle"><i class="bi bi-card-heading"></i> Tiêu đề khuyến mãi
                                            <span style="color:#ef4444;">*</span></label>
                                        <input type="text" id="inputTitle" name="title"
                                            placeholder="VD: Giảm 20.000đ cho khách hàng" required
                                            oninput="updateVoucherPreview();">
                                    </div>
                                </div>

                                <div class="form-group-custom">
                                    <label for="inputDescription"><i class="bi bi-text-paragraph"></i> Mô tả điều kiện
                                        áp dụng</label>
                                    <textarea id="inputDescription" name="description" rows="2"
                                        placeholder="VD: Áp dụng cho mọi đơn hàng từ 100.000đ, mỗi khách hàng dùng 1 lần"></textarea>
                                </div>

                                <div class="form-row">
                                    <div class="form-group-custom">
                                        <label for="selectDiscountType"><i class="bi bi-percent"></i> Loại giảm
                                            giá</label>
                                        <select id="selectDiscountType" name="discountType"
                                            onchange="handleDiscountTypeChange(); updateVoucherPreview();">
                                            <option value="FIXED">Số tiền cố định (VNĐ)</option>
                                            <option value="PERCENT">Theo phần trăm (%)</option>
                                        </select>
                                    </div>

                                    <div class="form-group-custom">
                                        <label for="inputDiscountValue" id="labelDiscountValue"><i
                                                class="bi bi-cash"></i> Mức giảm (VNĐ) <span
                                                style="color:#ef4444;">*</span></label>
                                        <input type="number" id="inputDiscountValue" name="discountValue"
                                            placeholder="VD: 20000" min="1" required oninput="updateVoucherPreview();">
                                    </div>
                                </div>

                                <div class="form-row">
                                    <div class="form-group-custom">
                                        <label for="inputMinOrderAmount"><i class="bi bi-cart"></i> Đơn hàng tối thiểu
                                            (VNĐ)</label>
                                        <input type="number" id="inputMinOrderAmount" name="minOrderAmount"
                                            placeholder="0 = Không yêu cầu" min="0" value="0"
                                            oninput="updateVoucherPreview();">
                                    </div>

                                    <div class="form-group-custom" id="groupMaxDiscount" style="display:none;">
                                        <label for="inputMaxDiscountAmount"><i class="bi bi-shield-slash"></i> Mức giảm
                                            tối đa (VNĐ)</label>
                                        <input type="number" id="inputMaxDiscountAmount" name="maxDiscountAmount"
                                            placeholder="0 = Không giới hạn" min="0" value="0">
                                    </div>

                                    <div class="form-group-custom" id="groupUsageLimit">
                                        <label for="inputUsageLimit"><i class="bi bi-people"></i> Giới hạn lượt sử
                                            dụng</label>
                                        <input type="number" id="inputUsageLimit" name="usageLimit"
                                            placeholder="0 = Vô hạn lượt" min="0" value="100">
                                    </div>
                                </div>

                                <div class="form-row">
                                    <div class="form-group-custom">
                                        <label for="inputStartDate"><i class="bi bi-calendar-event"></i> Thời gian bắt
                                            đầu</label>
                                        <input type="datetime-local" id="inputStartDate" name="startDate">
                                    </div>

                                    <div class="form-group-custom">
                                        <label for="inputEndDate"><i class="bi bi-calendar-x"></i> Thời gian hết hạn
                                            (Hạn dùng) <span style="color:#ef4444;">*</span></label>
                                        <input type="datetime-local" id="inputEndDate" name="endDate" required
                                            onchange="updateVoucherPreview();">
                                    </div>
                                </div>

                                <div style="margin:16px 0; display:flex; align-items:center; gap:8px;">
                                    <input type="checkbox" id="checkIsActive" name="isActive" checked
                                        style="width:18px; height:18px; cursor:pointer;">
                                    <label for="checkIsActive"
                                        style="font-size:13.5px; font-weight:600; color:#1e293b; cursor:pointer;">
                                        Kích hoạt hiển thị cho khách hàng áp dụng ngay
                                    </label>
                                </div>

                                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
                                    <button type="button" onclick="closeCouponModal()"
                                        style="background:#f1f5f9; color:#475569; border:none; padding:10px 18px; border-radius:8px; font-size:13.5px; font-weight:600; cursor:pointer;">
                                        Hủy bỏ
                                    </button>
                                    <button type="submit"
                                        style="background:#2563eb; color:#fff; border:none; padding:10px 22px; border-radius:8px; font-size:14px; font-weight:700; cursor:pointer; box-shadow:0 4px 12px rgba(37,99,235,0.25);">
                                        <i class="bi bi-save"></i> Lưu mã giảm giá
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- SCRIPTS -->
                    <script
                        src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script>
                        function filterCoupons() {
                            const query = document.getElementById('couponSearchInput').value.toLowerCase().trim();
                            const rows = document.querySelectorAll('.coupon-row');
                            rows.forEach(row => {
                                const code = row.dataset.code || '';
                                const title = row.dataset.title || '';
                                if (code.includes(query) || title.includes(query)) {
                                    row.style.display = '';
                                } else {
                                    row.style.display = 'none';
                                }
                            });
                        }

                        function copyCouponText(text, el) {
                            if (!text) return;
                            navigator.clipboard.writeText(text).then(() => {
                                const orig = el.innerHTML;
                                el.innerHTML = '<i class="bi bi-check2" style="color:#16a34a;"></i> <span>Đã chép!</span>';
                                setTimeout(() => { el.innerHTML = orig; }, 1500);
                            });
                        }

                        function handleDiscountTypeChange() {
                            const type = document.getElementById('selectDiscountType').value;
                            const label = document.getElementById('labelDiscountValue');
                            const maxDiscGroup = document.getElementById('groupMaxDiscount');
                            const valInput = document.getElementById('inputDiscountValue');

                            if (type === 'PERCENT') {
                                label.innerHTML = '<i class="bi bi-percent"></i> Mức giảm (%) <span style="color:#ef4444;">*</span>';
                                valInput.placeholder = 'VD: 10, 15, 20';
                                maxDiscGroup.style.display = 'block';
                            } else {
                                label.innerHTML = '<i class="bi bi-cash"></i> Mức giảm (VNĐ) <span style="color:#ef4444;">*</span>';
                                valInput.placeholder = 'VD: 20000, 50000';
                                maxDiscGroup.style.display = 'none';
                            }
                        }

                        function updateVoucherPreview() {
                            const code = document.getElementById('inputCode').value || 'DUCK20K';
                            const type = document.getElementById('selectDiscountType').value;
                            const val = parseFloat(document.getElementById('inputDiscountValue').value) || 0;
                            const minSpend = parseFloat(document.getElementById('inputMinOrderAmount').value) || 0;
                            const endDate = document.getElementById('inputEndDate').value;

                            document.getElementById('previewCodeText').textContent = code;

                            if (type === 'PERCENT') {
                                document.getElementById('previewDiscountText').textContent = 'Giảm ' + val + '%';
                            } else {
                                document.getElementById('previewDiscountText').textContent = 'Giảm ' + val.toLocaleString('vi-VN') + 'đ';
                            }

                            if (minSpend > 0) {
                                document.getElementById('previewMinSpendText').textContent = 'Đơn tối thiểu ' + minSpend.toLocaleString('vi-VN') + 'đ';
                            } else {
                                document.getElementById('previewMinSpendText').textContent = 'Mọi đơn hàng';
                            }

                            if (endDate) {
                                const d = new Date(endDate);
                                document.getElementById('previewExpiryText').textContent = 'HSD: ' + d.toLocaleDateString('vi-VN');
                            } else {
                                document.getElementById('previewExpiryText').textContent = 'HSD: 30 ngày tới';
                            }
                        }

                        function openCreateCouponModal() {
                            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-ticket-perforated-fill" style="color:#f59e0b;"></i> Thêm mã giảm giá mới';
                            document.getElementById('formAction').value = 'add';
                            document.getElementById('couponId').value = '';
                            document.getElementById('couponForm').reset();

                            // Mặc định ngày bắt đầu là hiện tại, kết thúc sau 30 ngày
                            const now = new Date();
                            const future = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);

                            const formatLocal = d => {
                                const pad = n => String(n).padStart(2, '0');
                                return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());
                            };

                            document.getElementById('inputStartDate').value = formatLocal(now);
                            document.getElementById('inputEndDate').value = formatLocal(future);

                            handleDiscountTypeChange();
                            updateVoucherPreview();
                            document.getElementById('couponModal').style.display = 'flex';
                        }

                        function openEditCouponModal(target) {
                            let coupon = target;
                            if (target && target.nodeType === 1) {
                                coupon = {
                                    id: target.getAttribute('data-id'),
                                    code: target.getAttribute('data-code'),
                                    title: target.getAttribute('data-title'),
                                    description: target.getAttribute('data-description') || '',
                                    discountType: target.getAttribute('data-discount-type'),
                                    discountValue: target.getAttribute('data-discount-value'),
                                    minOrderAmount: target.getAttribute('data-min-order-amount'),
                                    maxDiscountAmount: target.getAttribute('data-max-discount-amount'),
                                    usageLimit: target.getAttribute('data-usage-limit'),
                                    startDate: target.getAttribute('data-start-date') || '',
                                    endDate: target.getAttribute('data-end-date') || '',
                                    active: target.getAttribute('data-active') === 'true'
                                };
                            }

                            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil-square" style="color:#2563eb;"></i> Chỉnh sửa mã: ' + coupon.code;
                            document.getElementById('formAction').value = 'edit';
                            document.getElementById('couponId').value = coupon.id;

                            document.getElementById('inputCode').value = coupon.code;
                            document.getElementById('inputTitle').value = coupon.title;
                            document.getElementById('inputDescription').value = coupon.description || '';
                            document.getElementById('selectDiscountType').value = coupon.discountType;
                            document.getElementById('inputDiscountValue').value = coupon.discountValue;
                            document.getElementById('inputMinOrderAmount').value = coupon.minOrderAmount;
                            document.getElementById('inputMaxDiscountAmount').value = coupon.maxDiscountAmount;
                            document.getElementById('inputUsageLimit').value = coupon.usageLimit;
                            document.getElementById('inputStartDate').value = coupon.startDate;
                            document.getElementById('inputEndDate').value = coupon.endDate;
                            document.getElementById('checkIsActive').checked = (coupon.active === true || coupon.active === 'true');

                            handleDiscountTypeChange();
                            updateVoucherPreview();
                            document.getElementById('couponModal').style.display = 'flex';
                        }

                        function closeCouponModal() {
                            document.getElementById('couponModal').style.display = 'none';
                        }

                        // Đóng modal khi click ra ngoài backdrop
                        document.getElementById('couponModal').addEventListener('click', function (e) {
                            if (e.target === this) {
                                closeCouponModal();
                            }
                        });
                    </script>

                </body>

                </html>