<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.shopduck.model.ProductReview" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    String currentRole = (String) session.getAttribute("adminRole");
    if (currentRole == null) currentRole = "admin";
    String currentRoleTitle = (String) session.getAttribute("adminRoleTitle");
    if (currentRoleTitle == null) currentRoleTitle = "Quản trị viên";
    String currentFullName = (String) session.getAttribute("adminFullName");
    if (currentFullName == null) currentFullName = "Quản trị viên";

    @SuppressWarnings("unchecked")
    List<ProductReview> reviews = (List<ProductReview>) request.getAttribute("reviews");
    Integer totalCount = (Integer) request.getAttribute("totalCount");
    if (totalCount == null) totalCount = 0;
    Integer currentPage = (Integer) request.getAttribute("currentPage");
    if (currentPage == null) currentPage = 1;
    Integer totalPages = (Integer) request.getAttribute("totalPages");
    if (totalPages == null) totalPages = 1;

    String statusFilter = (String) request.getAttribute("statusFilter");
    if (statusFilter == null) statusFilter = "all";
    Integer ratingFilter = (Integer) request.getAttribute("ratingFilter");
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";

    @SuppressWarnings("unchecked")
    Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
    int statTotal = stats != null && stats.get("total") != null ? (Integer) stats.get("total") : 0;
    int statApproved = stats != null && stats.get("approved") != null ? (Integer) stats.get("approved") : 0;
    int statHidden = stats != null && stats.get("hidden") != null ? (Integer) stats.get("hidden") : 0;
    double statAvgRating = stats != null && stats.get("avgRating") != null ? (Double) stats.get("avgRating") : 0.0;
    int[] statStars = stats != null && stats.get("stars") != null ? (int[]) stats.get("stars") : new int[5];

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý đánh giá sản phẩm - ShopDuck Admin</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">
    <style>
        .page-title {
            font-size: 24px;
            font-weight: 700;
            color: #0f172a;
            margin: 0 0 6px 0;
            letter-spacing: -0.01em;
        }
        .page-desc {
            color: #64748b;
            margin: 0;
            font-size: 14px;
        }

        /* STATS CARDS */
        .rev-stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .rev-stat-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 16px;
            padding: 18px 20px;
            display: flex;
            align-items: center;
            gap: 16px;
            transition: transform 0.25s, box-shadow 0.25s;
            position: relative;
            overflow: hidden;
        }
        .rev-stat-card:nth-child(1) { border-top: 4px solid #3b82f6; background: linear-gradient(135deg, #eff6ff 0%, #ffffff 60%); }
        .rev-stat-card:nth-child(2) { border-top: 4px solid #f59e0b; background: linear-gradient(135deg, #fffbeb 0%, #ffffff 60%); }
        .rev-stat-card:nth-child(3) { border-top: 4px solid #10b981; background: linear-gradient(135deg, #f0fdf4 0%, #ffffff 60%); }
        .rev-stat-card:nth-child(4) { border-top: 4px solid #ef4444; background: linear-gradient(135deg, #fef2f2 0%, #ffffff 60%); }
        .rev-stat-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 28px -4px rgba(15, 23, 42, 0.1);
        }
        .rev-stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 13px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        }
        .rev-stat-val {
            font-size: 26px;
            font-weight: 800;
            color: #0f172a;
            line-height: 1.2;
        }
        .rev-stat-card:nth-child(1) .rev-stat-val { color: #1d4ed8; }
        .rev-stat-card:nth-child(2) .rev-stat-val { color: #b45309; }
        .rev-stat-card:nth-child(3) .rev-stat-val { color: #047857; }
        .rev-stat-card:nth-child(4) .rev-stat-val { color: #dc2626; }
        .rev-stat-lbl {
            font-size: 13px;
            color: #64748b;
            margin-top: 3px;
            font-weight: 500;
        }

        /* FILTER BAR */
        .rev-filter-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 16px 20px;
            margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
        }
        .rev-filter-form {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
        }
        .rev-search-box {
            position: relative;
            flex: 1;
            min-width: 240px;
        }
        .rev-search-box i {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
        }
        .rev-search-box input {
            width: 100%;
            padding: 9px 14px 9px 38px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            color: #0f172a;
            font-size: 13.5px;
            outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .rev-search-box input:focus {
            border-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59,130,246,0.1);
        }
        .rev-select {
            padding: 9px 14px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            color: #0f172a;
            font-size: 13.5px;
            outline: none;
            cursor: pointer;
        }
        .btn-rev-filter {
            padding: 9px 18px;
            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
            color: #ffffff;
            border: none;
            border-radius: 8px;
            font-size: 13.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s;
            box-shadow: 0 2px 8px rgba(217,119,6,0.25);
        }
        .btn-rev-filter:hover {
            background: linear-gradient(135deg, #d97706 0%, #b45309 100%);
            transform: translateY(-1px);
        }
        .btn-rev-reset {
            padding: 9px 16px;
            background: #f1f5f9;
            color: #475569;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-size: 13.5px;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .btn-rev-reset:hover {
            background: #e2e8f0;
            color: #0f172a;
        }

        /* TABLE */
        .rev-table-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 2px 12px rgba(15, 23, 42, 0.05);
        }
        .rev-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13.5px;
        }
        .rev-table th {
            background: #f8fafc;
            color: #64748b;
            text-transform: uppercase;
            font-size: 11.5px;
            letter-spacing: 0.6px;
            font-weight: 700;
            padding: 14px 16px;
            text-align: left;
            border-bottom: 1px solid #e2e8f0;
        }
        .rev-table td {
            padding: 16px;
            border-bottom: 1px solid #f1f5f9;
            vertical-align: top;
            color: #334155;
        }
        .rev-table tr:hover td {
            background: #f8fafc;
        }

        /* PROD INFO */
        .rev-prod-cell {
            display: flex;
            gap: 12px;
            align-items: center;
            max-width: 240px;
        }
        .rev-prod-img {
            width: 48px;
            height: 48px;
            border-radius: 8px;
            object-fit: cover;
            border: 1px solid #e2e8f0;
            flex-shrink: 0;
            background: #f8fafc;
        }
        .rev-prod-title {
            font-weight: 600;
            color: #0f172a;
            line-height: 1.3;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        .rev-order-tag {
            display: inline-block;
            font-size: 11px;
            font-family: monospace;
            background: #eff6ff;
            color: #2563eb;
            padding: 2px 6px;
            border-radius: 4px;
            margin-top: 4px;
            border: 1px solid #bfdbfe;
        }

        /* CUSTOMER INFO */
        .rev-cust-cell {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .rev-cust-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: linear-gradient(135deg, #3b82f6 0%, #8b5cf6 100%);
            color: #ffffff;
            font-weight: 700;
            font-size: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            text-transform: uppercase;
        }

        /* STARS */
        .rev-stars {
            color: #f59e0b;
            font-size: 13px;
            display: flex;
            gap: 2px;
            margin-bottom: 6px;
        }
        .rev-stars .bi-star-fill {
            color: #f59e0b;
        }
        .rev-stars .bi-star {
            color: #d1d5db;
        }

        /* COMMENT */
        .rev-comment-box {
            max-width: 380px;
            line-height: 1.5;
            color: #334155;
        }
        .rev-image-thumb-wrap {
            margin-top: 8px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #fffbeb;
            border: 1px solid #fde68a;
            border-radius: 8px;
            padding: 4px 8px;
            cursor: pointer;
            transition: background 0.2s;
        }
        .rev-image-thumb-wrap:hover {
            background: #fef3c7;
        }
        .rev-image-thumb {
            width: 36px;
            height: 36px;
            border-radius: 6px;
            object-fit: cover;
        }
        .rev-image-thumb-lbl {
            font-size: 11.5px;
            color: #b45309;
            font-weight: 600;
        }

        /* ADMIN REPLY BOX */
        .rev-reply-bubble {
            margin-top: 10px;
            padding: 8px 12px;
            background: #eff6ff;
            border-left: 3px solid #3b82f6;
            border-radius: 4px 8px 8px 4px;
            font-size: 12.5px;
            color: #1e40af;
        }
        .rev-reply-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 3px;
            font-weight: 700;
            color: #2563eb;
            font-size: 11.5px;
        }

        /* STATUS BADGE */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        .status-badge.approved {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
        }
        .status-badge.hidden {
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecdd3;
        }

        /* ACTIONS */
        .rev-actions {
            display: flex;
            gap: 6px;
            align-items: center;
            justify-content: flex-end;
        }
        .btn-action-icon {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #e2e8f0;
            background: #f8fafc;
            color: #64748b;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-action-icon:hover {
            transform: translateY(-1px);
        }
        .btn-action-icon.reply:hover {
            background: #2563eb;
            color: #ffffff;
            border-color: #2563eb;
        }
        .btn-action-icon.hide:hover {
            background: #f59e0b;
            color: #ffffff;
            border-color: #f59e0b;
        }
        .btn-action-icon.show:hover {
            background: #10b981;
            color: #ffffff;
            border-color: #10b981;
        }
        .btn-action-icon.delete:hover {
            background: #ef4444;
            color: #ffffff;
            border-color: #ef4444;
        }

        /* PAGINATION */
        .rev-pagination {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 16px 20px;
            background: #f8fafc;
            border-top: 1px solid #e2e8f0;
            font-size: 13.5px;
            color: #64748b;
        }
        .rev-pages {
            display: flex;
            gap: 6px;
        }
        .page-link-btn {
            padding: 6px 12px;
            border-radius: 6px;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            color: #475569;
            text-decoration: none;
            font-weight: 600;
            font-size: 13px;
        }
        .page-link-btn.active {
            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
            color: #ffffff;
            border-color: transparent;
            box-shadow: 0 2px 8px rgba(217,119,6,0.3);
        }
        .page-link-btn:hover:not(.active) {
            background: #f1f5f9;
            color: #0f172a;
        }

        /* MODAL */
        .admin-modal-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.4);
            backdrop-filter: blur(6px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 9999;
            padding: 20px;
        }
        .admin-modal-backdrop.active {
            display: flex;
        }
        .admin-modal-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 16px;
            width: 100%;
            max-width: 520px;
            overflow: hidden;
            box-shadow: 0 20px 50px rgba(15, 23, 42, 0.18);
            animation: modalFadeIn 0.2s ease-out;
        }
        @keyframes modalFadeIn {
            from { opacity: 0; transform: scale(0.95); }
            to { opacity: 1; transform: scale(1); }
        }
        .admin-modal-header {
            padding: 16px 20px;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .admin-modal-header h3 {
            margin: 0;
            font-size: 17px;
            color: #0f172a;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .admin-modal-body {
            padding: 20px;
        }
        .admin-modal-footer {
            padding: 14px 20px;
            background: #f8fafc;
            border-top: 1px solid #e2e8f0;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        .admin-textarea {
            width: 100%;
            padding: 12px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            color: #0f172a;
            font-size: 14px;
            outline: none;
            resize: vertical;
            min-height: 110px;
            box-sizing: border-box;
        }
        .admin-textarea:focus {
            border-color: #3b82f6;
            box-shadow: 0 0 0 3px rgba(59,130,246,0.1);
        }
    </style>
</head>
<body>
    <div class="admin-wrapper">
        <!-- SIDEBAR -->
        <jsp:include page="/admin/includes/sidebar.jsp">
            <jsp:param name="active" value="reviews"/>
        </jsp:include>

        <!-- MAIN -->
        <main class="admin-main">
            <!-- HEADER -->
            <header class="admin-header">
                <div class="header-left">
                    <button type="button" class="sidebar-toggle" id="sidebarToggle" title="Menu">
                        <i class="bi bi-list"></i>
                    </button>
                    <div class="admin-breadcrumb" style="font-size: 14px; color: #64748b;">
                        <i class="bi bi-star-half" style="color: #f59e0b; margin-right: 6px;"></i> Quản lý đánh giá sản phẩm
                    </div>
                </div>
                <div class="header-right">
                    <div class="admin-profile" style="display: flex; align-items: center; gap: 10px;">
                        <span class="role-badge role-<%= currentRole %>"><%= currentRoleTitle %></span>
                        <strong><%= currentFullName %></strong>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn" title="Đăng xuất khỏi hệ thống">
                        <i class="bi bi-box-arrow-right"></i>
                        <span>Đăng xuất</span>
                    </a>
                </div>
            </header>

            <!-- CONTENT -->
            <div class="admin-content" style="padding: 24px;">
                <div class="page-header" style="margin-bottom: 24px;">
                    <h1 class="page-title">
                        Quản lý đánh giá sản phẩm
                    </h1>
                    <p class="page-desc">
                        Theo dõi phản hồi của khách hàng thật, kiểm duyệt đánh giá và gửi câu trả lời từ ShopDuck.
                    </p>
                </div>

                <!-- STATS CARDS -->
                <div class="rev-stats-grid">
                    <div class="rev-stat-card">
                        <div class="rev-stat-icon" style="background: #eff6ff; color: #2563eb;">
                            <i class="bi bi-chat-heart-fill"></i>
                        </div>
                        <div>
                            <div class="rev-stat-val"><%= statTotal %></div>
                            <div class="rev-stat-lbl">Tổng số đánh giá</div>
                        </div>
                    </div>
                    <div class="rev-stat-card">
                        <div class="rev-stat-icon" style="background: #fffbeb; color: #d97706;">
                            <i class="bi bi-star-fill"></i>
                        </div>
                        <div>
                            <div class="rev-stat-val"><%= statAvgRating %> / 5.0</div>
                            <div class="rev-stat-lbl">Điểm sao trung bình</div>
                        </div>
                    </div>
                    <div class="rev-stat-card">
                        <div class="rev-stat-icon" style="background: #ecfdf5; color: #047857;">
                            <i class="bi bi-check2-circle"></i>
                        </div>
                        <div>
                            <div class="rev-stat-val"><%= statApproved %></div>
                            <div class="rev-stat-lbl">Đang hiển thị công khai</div>
                        </div>
                    </div>
                    <div class="rev-stat-card">
                        <div class="rev-stat-icon" style="background: #fef2f2; color: #dc2626;">
                            <i class="bi bi-eye-slash-fill"></i>
                        </div>
                        <div>
                            <div class="rev-stat-val"><%= statHidden %></div>
                            <div class="rev-stat-lbl">Đang bị ẩn kiểm duyệt</div>
                        </div>
                    </div>
                </div>

                <!-- FILTER BAR -->
                <div class="rev-filter-card">
                    <form class="rev-filter-form" action="${pageContext.request.contextPath}/admin/reviews" method="GET">
                        <div class="rev-search-box">
                            <i class="bi bi-search"></i>
                            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Tìm theo tên khách, sản phẩm, mã đơn hoặc nội dung...">
                        </div>

                        <select name="rating" class="rev-select">
                            <option value="all" ${empty ratingFilter ? 'selected' : ''}>-- Tất cả mức sao --</option>
                            <option value="5" ${ratingFilter == 5 ? 'selected' : ''}>⭐⭐⭐⭐⭐ (5 sao)</option>
                            <option value="4" ${ratingFilter == 4 ? 'selected' : ''}>⭐⭐⭐⭐ (4 sao)</option>
                            <option value="3" ${ratingFilter == 3 ? 'selected' : ''}>⭐⭐⭐ (3 sao)</option>
                            <option value="2" ${ratingFilter == 2 ? 'selected' : ''}>⭐⭐ (2 sao)</option>
                            <option value="1" ${ratingFilter == 1 ? 'selected' : ''}>⭐ (1 sao)</option>
                        </select>

                        <select name="status" class="rev-select">
                            <option value="all" ${statusFilter == 'all' ? 'selected' : ''}>-- Tất cả trạng thái --</option>
                            <option value="approved" ${statusFilter == 'approved' ? 'selected' : ''}>Đang hiển thị (Approved)</option>
                            <option value="hidden" ${statusFilter == 'hidden' ? 'selected' : ''}>Đang bị ẩn (Hidden)</option>
                        </select>

                        <button type="submit" class="btn-rev-filter">
                            <i class="bi bi-funnel-fill"></i> Lọc đánh giá
                        </button>

                        <c:if test="${not empty keyword || not empty ratingFilter || (statusFilter != 'all')}">
                            <a href="${pageContext.request.contextPath}/admin/reviews" class="btn-rev-reset">
                                <i class="bi bi-arrow-counterclockwise"></i> Đặt lại
                            </a>
                        </c:if>
                    </form>
                </div>

                <!-- REVIEWS TABLE -->
                <div class="rev-table-card">
                    <c:choose>
                        <c:when test="${not empty reviews}">
                            <div style="overflow-x: auto;">
                                <table class="rev-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 220px;">Sản phẩm</th>
                                            <th style="width: 180px;">Khách hàng</th>
                                            <th>Nội dung đánh giá</th>
                                            <th style="width: 120px;">Trạng thái</th>
                                            <th style="width: 140px; text-align: right;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="r" items="${reviews}">
                                            <tr id="revRow_${r.id}">
                                                <!-- SẢN PHẨM -->
                                                <td>
                                                    <div class="rev-prod-cell">
                                                        <c:choose>
                                                            <c:when test="${not empty r.productImage}">
                                                                <img src="${pageContext.request.contextPath}/images/${r.productImage}"
                                                                     alt="${r.productName}" class="rev-prod-img"
                                                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <img src="${pageContext.request.contextPath}/images/no-image.png"
                                                                     alt="${r.productName}" class="rev-prod-img">
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <div>
                                                            <a href="${pageContext.request.contextPath}/product-detail?id=${r.productId}"
                                                               target="_blank" class="rev-prod-title" style="text-decoration:none;" title="Xem trang sản phẩm">
                                                                <c:out value="${r.productName}"/>
                                                            </a>
                                                            <c:if test="${not empty r.orderCode}">
                                                                <div class="rev-order-tag"><i class="bi bi-receipt"></i> ${r.orderCode}</div>
                                                            </c:if>
                                                        </div>
                                                    </div>
                                                </td>

                                                <!-- KHÁCH HÀNG -->
                                                <td>
                                                    <div class="rev-cust-cell">
                                                        <div class="rev-cust-avatar">
                                                            ${fn:substring(r.customerName, 0, 1)}
                                                        </div>
                                                        <div>
                                                            <strong style="color: #0f172a;"><c:out value="${r.customerName}"/></strong>
                                                            <div style="font-size: 11.5px; color: #64748b; margin-top: 2px;">
                                                                <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                                            </div>
                                                            <c:if test="${not empty r.customerPhone}">
                                                                <div style="font-size: 11.5px; color: #64748b;"><i class="bi bi-telephone"></i> ${r.customerPhone}</div>
                                                            </c:if>
                                                        </div>
                                                    </div>
                                                </td>

                                                <!-- NỘI DUNG & SAO -->
                                                <td>
                                                    <div class="rev-stars">
                                                        <c:forEach begin="1" end="5" var="s">
                                                            <i class="bi ${s <= r.rating ? 'bi-star-fill' : 'bi-star'}"></i>
                                                        </c:forEach>
                                                        <span style="font-weight: 700; color: #fbbf24; margin-left: 4px;">${r.rating}.0</span>
                                                    </div>

                                                    <div class="rev-comment-box">
                                                        <c:out value="${r.comment}"/>
                                                    </div>

                                                    <!-- ẢNH THỰC TẾ (NẾU CÓ) -->
                                                    <c:if test="${not empty r.imageUrl}">
                                                        <div class="rev-image-thumb-wrap" onclick="viewFullImage('${pageContext.request.contextPath}/uploads/images/${r.imageUrl}', '${pageContext.request.contextPath}/images/${r.imageUrl}')">
                                                            <img src="${pageContext.request.contextPath}/images/${r.imageUrl}"
                                                                 class="rev-image-thumb"
                                                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/uploads/images/${r.imageUrl}';">
                                                            <span class="rev-image-thumb-lbl"><i class="bi bi-camera-fill"></i> Xem ảnh khách chụp</span>
                                                        </div>
                                                    </c:if>

                                                    <!-- PHẢN HỒI CỦA SHOP -->
                                                    <div id="replyBox_${r.id}">
                                                        <c:if test="${not empty r.adminReply}">
                                                            <div class="rev-reply-bubble">
                                                                <div class="rev-reply-header">
                                                                    <span><i class="bi bi-reply-fill"></i> Phản hồi từ ShopDuck</span>
                                                                    <span style="font-weight: normal; color: #64748b;">
                                                                        <fmt:formatDate value="${r.replyAt}" pattern="dd/MM/yyyy HH:mm"/>
                                                                    </span>
                                                                </div>
                                                                <div id="replyText_${r.id}"><c:out value="${r.adminReply}"/></div>
                                                            </div>
                                                        </c:if>
                                                    </div>
                                                </td>

                                                <!-- TRẠNG THÁI -->
                                                <td>
                                                    <div id="statusBadge_${r.id}">
                                                        <c:choose>
                                                            <c:when test="${r.status == 'approved'}">
                                                                <span class="status-badge approved">
                                                                    <i class="bi bi-check-circle-fill"></i> Hiển thị
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="status-badge hidden">
                                                                    <i class="bi bi-eye-slash-fill"></i> Đã ẩn
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>

                                                <!-- THAO TÁC -->
                                                <td>
                                                    <div class="rev-actions">
                                                        <!-- NÚT TRẢ LỜI -->
                                                        <button type="button" class="btn-action-icon reply"
                                                                title="Phản hồi đánh giá này"
                                                                onclick="openReplyModal(${r.id}, '<c:out value="${fn:escapeXml(r.customerName)}"/>', '<c:out value="${fn:escapeXml(r.adminReply != null ? r.adminReply : '')}"/>')">
                                                            <i class="bi bi-chat-dots-fill"></i>
                                                        </button>

                                                        <!-- NÚT ẨN / HIỆN -->
                                                        <button type="button" class="btn-action-icon ${r.status == 'approved' ? 'hide' : 'show'}"
                                                                id="toggleBtn_${r.id}"
                                                                title="${r.status == 'approved' ? 'Ẩn đánh giá' : 'Hiển thị đánh giá'}"
                                                                onclick="toggleReviewStatus(${r.id}, '${r.status}')">
                                                            <i class="bi ${r.status == 'approved' ? 'bi-eye-slash-fill' : 'bi-eye-fill'}"></i>
                                                        </button>

                                                        <!-- NÚT XÓA -->
                                                        <button type="button" class="btn-action-icon delete"
                                                                title="Xóa đánh giá vĩnh viễn"
                                                                onclick="confirmDeleteReview(${r.id})">
                                                            <i class="bi bi-trash3-fill"></i>
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <!-- PHÂN TRANG -->
                            <div class="rev-pagination">
                                <div>
                                    Hiển thị trang <strong>${currentPage}</strong> / <strong>${totalPages}</strong> (Tổng cộng <strong>${totalCount}</strong> đánh giá)
                                </div>
                                <div class="rev-pages">
                                    <c:if test="${currentPage > 1}">
                                        <a href="${pageContext.request.contextPath}/admin/reviews?page=${currentPage - 1}&status=${statusFilter}&rating=${ratingFilter}&keyword=${keyword}" class="page-link-btn">
                                            <i class="bi bi-chevron-left"></i> Trước
                                        </a>
                                    </c:if>

                                    <c:forEach begin="1" end="${totalPages}" var="p">
                                        <c:if test="${p == 1 || p == totalPages || (p >= currentPage - 2 && p <= currentPage + 2)}">
                                            <a href="${pageContext.request.contextPath}/admin/reviews?page=${p}&status=${statusFilter}&rating=${ratingFilter}&keyword=${keyword}"
                                               class="page-link-btn ${p == currentPage ? 'active' : ''}">
                                                ${p}
                                            </a>
                                        </c:if>
                                    </c:forEach>

                                    <c:if test="${currentPage < totalPages}">
                                        <a href="${pageContext.request.contextPath}/admin/reviews?page=${currentPage + 1}&status=${statusFilter}&rating=${ratingFilter}&keyword=${keyword}" class="page-link-btn">
                                            Sau <i class="bi bi-chevron-right"></i>
                                        </a>
                                    </c:if>
                                </div>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <div style="text-align: center; padding: 60px 20px; color: #64748b;">
                                <i class="bi bi-chat-square-quote" style="font-size: 48px; opacity: 0.4; margin-bottom: 12px; display: inline-block;"></i>
                                <h3 style="color: #0f172a; margin-bottom: 6px;">Không tìm thấy đánh giá nào</h3>
                                <p style="margin: 0; font-size: 14px;">Thử thay đổi bộ lọc tìm kiếm hoặc quay lại sau khi có khách hàng đánh giá mới.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </main>
    </div>

    <!-- MODAL XEM ẢNH PHÓNG TO -->
    <div class="admin-modal-backdrop" id="imageModal" onclick="if(event.target === this) closeImageModal()">
        <div class="admin-modal-card" style="max-width: 650px;">
            <div class="admin-modal-header">
                <h3><i class="bi bi-image" style="color: #fbbf24;"></i> Ảnh thực tế từ người mua</h3>
                <button type="button" onclick="closeImageModal()" style="background: none; border: none; color: #64748b; font-size: 20px; cursor: pointer;">&times;</button>
            </div>
            <div class="admin-modal-body" style="text-align: center; padding: 14px;">
                <img id="fullImageTag" src="" alt="Ảnh đánh giá phóng to" style="max-width: 100%; max-height: 500px; border-radius: 10px; object-fit: contain;">
            </div>
        </div>
    </div>

    <!-- MODAL TRẢ LỜI ĐÁNH GIÁ -->
    <div class="admin-modal-backdrop" id="replyModal" onclick="if(event.target === this) closeReplyModal()">
        <div class="admin-modal-card">
            <div class="admin-modal-header">
                <h3><i class="bi bi-chat-dots-fill" style="color: #3b82f6;"></i> Phản hồi đánh giá</h3>
                <button type="button" onclick="closeReplyModal()" style="background: none; border: none; color: #64748b; font-size: 20px; cursor: pointer;">&times;</button>
            </div>
            <form id="replyForm" onsubmit="submitReply(event)">
                <div class="admin-modal-body">
                    <input type="hidden" id="replyReviewId" name="reviewId">
                    <p style="color: #64748b; font-size: 13.5px; margin: 0 0 12px;">
                        Gửi lời cảm ơn hoặc giải đáp thắc mắc đến khách hàng <strong id="replyCustomerName" style="color: #0f172a;"></strong>:
                    </p>
                    <textarea id="replyContent" name="reply" class="admin-textarea" required
                              placeholder="Ví dụ: Dạ ShopDuck chân thành cảm ơn bạn đã tin tưởng và ủng hộ sản phẩm của shop ạ! Chúc bạn luôn thật vui vẻ và có trải nghiệm tuyệt vời ❤️"></textarea>
                </div>
                <div class="admin-modal-footer">
                    <button type="button" class="btn-rev-reset" onclick="closeReplyModal()">Hủy bỏ</button>
                    <button type="submit" class="btn-rev-filter" id="btnSubmitReply">
                        <i class="bi bi-send-fill"></i> Gửi phản hồi
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        const contextPath = "${pageContext.request.contextPath}";

        // Sidebar toggle
        const sidebarToggle = document.getElementById("sidebarToggle");
        const adminSidebar = document.getElementById("adminSidebar");
        if (sidebarToggle && adminSidebar) {
            sidebarToggle.addEventListener("click", () => adminSidebar.classList.toggle("collapsed"));
        }

        // Xem ảnh phóng to
        function viewFullImage(primarySrc, fallbackSrc) {
            const img = document.getElementById("fullImageTag");
            img.onerror = () => { img.src = fallbackSrc; };
            img.src = primarySrc;
            document.getElementById("imageModal").classList.add("active");
        }
        function closeImageModal() {
            document.getElementById("imageModal").classList.remove("active");
        }

        // Modal trả lời
        function openReplyModal(reviewId, customerName, existingReply) {
            document.getElementById("replyReviewId").value = reviewId;
            document.getElementById("replyCustomerName").textContent = customerName;
            document.getElementById("replyContent").value = existingReply || "";
            document.getElementById("replyModal").classList.add("active");
            document.getElementById("replyContent").focus();
        }
        function closeReplyModal() {
            document.getElementById("replyModal").classList.remove("active");
        }

        // Gửi phản hồi
        function submitReply(e) {
            e.preventDefault();
            const reviewId = document.getElementById("replyReviewId").value;
            const reply = document.getElementById("replyContent").value.trim();
            const btn = document.getElementById("btnSubmitReply");

            if (!reply) {
                alert("Vui lòng nhập nội dung phản hồi!");
                return;
            }

            btn.disabled = true;
            btn.innerHTML = '<i class="bi bi-hourglass-split"></i> Đang gửi...';

            const params = new URLSearchParams();
            params.append("action", "reply");
            params.append("reviewId", reviewId);
            params.append("reply", reply);

            fetch(contextPath + "/admin/reviews", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                body: params.toString()
            })
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    alert(data.message);
                    closeReplyModal();
                    // Cập nhật giao diện tại chỗ
                    const box = document.getElementById("replyBox_" + reviewId);
                    if (box) {
                        box.innerHTML = 
                            '<div class="rev-reply-bubble">' +
                            '  <div class="rev-reply-header">' +
                            '    <span><i class="bi bi-reply-fill"></i> Phản hồi từ ShopDuck</span>' +
                            '    <span style="font-weight: normal; color: #94a3b8;">Vừa xong</span>' +
                            '  </div>' +
                            '  <div>' + escapeHtml(reply) + '</div>' +
                            '</div>';
                    }
                } else {
                    alert(data.message || "Không thể gửi phản hồi!");
                }
            })
            .catch(err => {
                console.error(err);
                alert("Lỗi kết nối máy chủ!");
            })
            .finally(() => {
                btn.disabled = false;
                btn.innerHTML = '<i class="bi bi-send-fill"></i> Gửi phản hồi';
            });
        }

        // Ẩn / Hiện đánh giá
        function toggleReviewStatus(reviewId, currentStatus) {
            const newStatus = (currentStatus === 'approved') ? 'hidden' : 'approved';
            const actionText = (newStatus === 'hidden') ? 'ẨN' : 'HIỂN THỊ';
            if (!confirm("Bạn có chắc chắn muốn " + actionText + " đánh giá này trên website?")) {
                return;
            }

            const params = new URLSearchParams();
            params.append("action", "update_status");
            params.append("reviewId", reviewId);
            params.append("status", newStatus);

            fetch(contextPath + "/admin/reviews", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                body: params.toString()
            })
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    // Update UI badge & button
                    const badge = document.getElementById("statusBadge_" + reviewId);
                    const btn = document.getElementById("toggleBtn_" + reviewId);
                    if (newStatus === 'approved') {
                        badge.innerHTML = '<span class="status-badge approved"><i class="bi bi-check-circle-fill"></i> Hiển thị</span>';
                        btn.className = 'btn-action-icon hide';
                        btn.title = 'Ẩn đánh giá';
                        btn.innerHTML = '<i class="bi bi-eye-slash-fill"></i>';
                        btn.setAttribute('onclick', "toggleReviewStatus(" + reviewId + ", 'approved')");
                    } else {
                        badge.innerHTML = '<span class="status-badge hidden"><i class="bi bi-eye-slash-fill"></i> Đã ẩn</span>';
                        btn.className = 'btn-action-icon show';
                        btn.title = 'Hiển thị đánh giá';
                        btn.innerHTML = '<i class="bi bi-eye-fill"></i>';
                        btn.setAttribute('onclick', "toggleReviewStatus(" + reviewId + ", 'hidden')");
                    }
                } else {
                    alert(data.message || "Cập nhật trạng thái thất bại!");
                }
            })
            .catch(err => {
                console.error(err);
                alert("Lỗi kết nối máy chủ!");
            });
        }

        // Xóa đánh giá
        function confirmDeleteReview(reviewId) {
            if (!confirm("CẢNH BÁO: Đánh giá này sẽ bị XÓA VĨNH VIỄN khỏi hệ thống. Bạn có chắc chắn muốn xóa?")) {
                return;
            }

            const params = new URLSearchParams();
            params.append("action", "delete");
            params.append("reviewId", reviewId);

            fetch(contextPath + "/admin/reviews", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                body: params.toString()
            })
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    const row = document.getElementById("revRow_" + reviewId);
                    if (row) {
                        row.style.transition = 'opacity 0.3s, transform 0.3s';
                        row.style.opacity = '0';
                        row.style.transform = 'scale(0.95)';
                        setTimeout(() => row.remove(), 300);
                    }
                } else {
                    alert(data.message || "Xóa đánh giá thất bại!");
                }
            })
            .catch(err => {
                console.error(err);
                alert("Lỗi kết nối máy chủ!");
            });
        }

        function escapeHtml(text) {
            const div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }
    </script>
</body>
</html>
