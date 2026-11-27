<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
                <fmt:setLocale value="vi_VN" />

                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Thống kê & Báo cáo - ShopDuck Admin</title>

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS chung & CSS riêng Thống kê -->
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/admin-statistics.css?v=<%= System.currentTimeMillis() %>">

                    <!-- Chart.js 4.x -->
                    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
                </head>

                <body>

                    <div class="admin-wrapper">

                        <!-- ================= SIDEBAR (RBAC) ================= -->
                        <jsp:include page="/admin/includes/sidebar.jsp">
                            <jsp:param name="active" value="statistics" />
                        </jsp:include>

                        <!-- ================= MAIN ================= -->
                        <main class="admin-main">

                            <!-- HEADER -->
                            <header class="admin-header">
                                <div class="header-left">
                                    <button class="sidebar-toggle" id="sidebarToggle">
                                        <i class="bi bi-list"></i>
                                    </button>
                                    <div class="admin-search">
                                        <i class="bi bi-search"></i>
                                        <input type="text" placeholder="Tìm kiếm đơn hàng, khách hàng...">
                                    </div>
                                </div>

                <div class="header-right">
                    <div class="notification-wrapper">
                        <button type="button" class="notification-button" id="notificationButton" title="Thông báo">
                            <i class="bi bi-bell"></i>
                            <span class="notification-badge" style="display:none;">0</span>
                        </button>
                        <div class="notification-menu" id="notificationMenu">
                            <div class="notification-title">
                                <h4>Thông báo</h4>
                                <span>Đang tải...</span>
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
                                    session.getAttribute("adminFullName") : "Quản trị viên" %>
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

                            <!-- ================= CONTENT ================= -->
                            <section class="admin-content">

                                <!-- PAGE HEADER + TOOLBAR -->
                                <div class="statistics-page-header">
                                    <div>
                                        <p class="page-subtitle">SHOPDUCK ADMIN • BÁO CÁO THỜI GIAN THỰC</p>
                                        <h1>Thống kê & Báo cáo</h1>
                                        <span>Theo dõi toàn diện doanh thu, đơn hàng và hiệu suất kinh doanh
                                            ShopDuck.</span>
                                    </div>

                                    <div class="stats-header-actions">
                                        <!-- PERIOD FILTER -->
                                        <div class="statistics-filter">
                                            <button class="statistics-filter-btn${period eq 'today' ? ' active' : ''}"
                                                data-period="today">
                                                Hôm nay
                                            </button>
                                            <button class="statistics-filter-btn${period eq 'week' ? ' active' : ''}"
                                                data-period="week">
                                                7 ngày qua
                                            </button>
                                            <button
                                                class="statistics-filter-btn${period eq 'month' || empty period ? ' active' : ''}"
                                                data-period="month">
                                                Tháng này
                                            </button>
                                            <button class="statistics-filter-btn${period eq 'year' ? ' active' : ''}"
                                                data-period="year">
                                                Năm nay
                                            </button>
                                        </div>

                                        <!-- EXPORT TOOLS -->
                                        <button class="stats-btn-tool stats-btn-primary" onclick="window.print()"
                                            title="In hoặc lưu PDF">
                                            <i class="bi bi-printer"></i>
                                            <span>Xuất báo cáo</span>
                                        </button>
                                        <button class="stats-btn-tool" onclick="window.location.reload()"
                                            title="Làm mới dữ liệu">
                                            <i class="bi bi-arrow-clockwise"></i>
                                        </button>
                                    </div>
                                </div>

                                <!-- =====================================
                     4 THẺ KPI CHÍNH
                ====================================== -->
                                <div class="statistics-overview">

                                    <!-- DOANH THU -->
                                    <div class="statistics-card">
                                        <div class="statistics-card-top">
                                            <span>Tổng doanh thu</span>
                                            <div class="statistics-icon revenue">
                                                <i class="bi bi-cash-stack"></i>
                                            </div>
                                        </div>

                                        <h2 id="revenueValue">
                                            <fmt:formatNumber value="${statistics.totalRevenue}" pattern="#,##0" /> ₫
                                        </h2>

                                        <div
                                            class="statistics-growth ${statistics.revenueGrowth > 0 ? 'positive' : (statistics.revenueGrowth < 0 ? 'negative' : 'neutral')}">
                                            <i class="bi bi-arrow-${statistics.revenueGrowth >= 0 ? 'up' : 'down'}"></i>
                                            <strong>${statistics.revenueGrowthAbs}%</strong>
                                            <span>so với kỳ trước</span>
                                        </div>
                                    </div>

                                    <!-- TỔNG ĐƠN HÀNG -->
                                    <div class="statistics-card">
                                        <div class="statistics-card-top">
                                            <span>Tổng đơn hàng</span>
                                            <div class="statistics-icon orders">
                                                <i class="bi bi-bag-check"></i>
                                            </div>
                                        </div>

                                        <h2 id="ordersValue">${statistics.totalOrders}</h2>

                                        <div
                                            class="statistics-growth ${statistics.ordersGrowth > 0 ? 'positive' : (statistics.ordersGrowth < 0 ? 'negative' : 'neutral')}">
                                            <i class="bi bi-arrow-${statistics.ordersGrowth >= 0 ? 'up' : 'down'}"></i>
                                            <strong>${statistics.ordersGrowthAbs}%</strong>
                                            <span>so với kỳ trước</span>
                                        </div>
                                    </div>

                                    <!-- KHÁCH HÀNG MỚI -->
                                    <div class="statistics-card">
                                        <div class="statistics-card-top">
                                            <span>Khách hàng mới</span>
                                            <div class="statistics-icon customers">
                                                <i class="bi bi-people"></i>
                                            </div>
                                        </div>

                                        <h2 id="customersValue">${statistics.newCustomers}</h2>

                                        <div
                                            class="statistics-growth ${statistics.customersGrowth > 0 ? 'positive' : (statistics.customersGrowth < 0 ? 'negative' : 'neutral')}">
                                            <i
                                                class="bi bi-arrow-${statistics.customersGrowth >= 0 ? 'up' : 'down'}"></i>
                                            <strong>${statistics.customersGrowthAbs}%</strong>
                                            <span>so với kỳ trước</span>
                                        </div>
                                    </div>

                                    <!-- SẢN PHẨM ĐÃ BÁN -->
                                    <div class="statistics-card">
                                        <div class="statistics-card-top">
                                            <span>Sản phẩm đã bán</span>
                                            <div class="statistics-icon products">
                                                <i class="bi bi-box-seam"></i>
                                            </div>
                                        </div>

                                        <h2 id="productsValue">${statistics.totalProductsSold}</h2>

                                        <div
                                            class="statistics-growth ${statistics.productsGrowth > 0 ? 'positive' : (statistics.productsGrowth < 0 ? 'negative' : 'neutral')}">
                                            <i
                                                class="bi bi-arrow-${statistics.productsGrowth >= 0 ? 'up' : 'down'}"></i>
                                            <strong>${statistics.productsGrowthAbs}%</strong>
                                            <span>so với kỳ trước</span>
                                        </div>
                                    </div>

                                </div>

                                <!-- =====================================
                     4 CHỈ SỐ MỞ RỘNG (SECONDARY KPI)
                ====================================== -->
                                <div class="stats-secondary-grid">

                                    <!-- AOV (AVERAGE ORDER VALUE) -->
                                    <div class="stats-mini-card">
                                        <div class="stats-mini-info">
                                            <h4>Giá trị TB / Đơn (AOV)</h4>
                                            <div class="stats-mini-val">
                                                <fmt:formatNumber value="${statistics.averageOrderValue}"
                                                    pattern="#,##0" /> ₫
                                            </div>
                                            <p>Mức chi tiêu trung bình mỗi đơn</p>
                                        </div>
                                        <div class="stats-mini-icon" style="background:#eff6ff; color:#2563eb;">
                                            <i class="bi bi-receipt-cutoff"></i>
                                        </div>
                                    </div>

                                    <!-- COMPLETION RATE -->
                                    <div class="stats-mini-card">
                                        <div class="stats-mini-info">
                                            <h4>Tỷ lệ hoàn thành</h4>
                                            <div class="stats-mini-val" style="color: #10b981;">
                                                ${statistics.completionRate}%
                                            </div>
                                            <p>${statistics.completedInPeriod} / ${statistics.totalOrders} đơn giao
                                                thành công</p>
                                        </div>
                                        <div class="stats-mini-icon" style="background:#f0fdf4; color:#10b981;">
                                            <i class="bi bi-check2-circle"></i>
                                        </div>
                                    </div>

                                    <!-- ACTIVE IN TRANSIT -->
                                    <div class="stats-mini-card">
                                        <div class="stats-mini-info">
                                            <h4>Đang vận hành</h4>
                                            <div class="stats-mini-val" style="color: #0284c7;">
                                                ${statistics.pendingOrders + statistics.processingOrders +
                                                statistics.shippingOrders} đơn
                                            </div>
                                            <p>${statistics.pendingOrders} chờ duyệt • ${statistics.processingOrders}
                                                chờ lấy • ${statistics.shippingOrders} đang giao</p>
                                        </div>
                                        <div class="stats-mini-icon" style="background:#f0f9ff; color:#0284c7;">
                                            <i class="bi bi-truck"></i>
                                        </div>
                                    </div>

                                    <!-- CANCELLED RATE -->
                                    <div class="stats-mini-card">
                                        <div class="stats-mini-info">
                                            <h4>Tỷ lệ hoàn / hủy</h4>
                                            <div class="stats-mini-val" style="color: #e11d48;">
                                                <fmt:formatNumber value="${statistics.cancelReturnPercent}"
                                                    maxFractionDigits="1" />%
                                            </div>
                                            <p>${statistics.cancelledOrders} đã hủy • ${statistics.returningOrders +
                                                statistics.returnedOrders} hoàn đơn</p>
                                        </div>
                                        <div class="stats-mini-icon" style="background:#fff1f2; color:#e11d48;">
                                            <i class="bi bi-x-circle"></i>
                                        </div>
                                    </div>

                                </div>

                                <!-- =====================================
                     HÀNG 1: BIỂU ĐỒ DOANH THU 6 THÁNG + TRẠNG THÁI ĐƠN HÀNG
                ====================================== -->
                                <div class="statistics-chart-grid">

                                    <!-- BIỂU ĐỒ DOANH THU 6 THÁNG (COMBO BAR + LINE) -->
                                    <div class="statistics-panel revenue-panel">
                                        <div class="statistics-panel-header">
                                            <div>
                                                <h2>Doanh thu & Số lượng đơn hàng</h2>
                                                <p>Xu hướng tăng trưởng liên tục trong 6 tháng gần nhất</p>
                                            </div>
                                            <span class="chart-total">
                                                Tổng:
                                                <fmt:formatNumber value="${sixMonthTotal}" pattern="#,##0" /> ₫
                                                <small
                                                    style="font-size:12px; color:var(--text-muted); font-weight:normal;">(${sixMonthOrdersTotal}
                                                    đơn)</small>
                                            </span>
                                        </div>

                                        <div class="chart-container-rel">
                                            <canvas id="revenueOrdersChart" height="280"></canvas>
                                        </div>
                                    </div>

                                    <!-- TRẠNG THÁI ĐƠN HÀNG (DOUGHNUT CHART) -->
                                    <div class="statistics-panel order-status-panel">
                                        <div class="statistics-panel-header">
                                            <div>
                                                <h2>Trạng thái đơn hàng</h2>
                                                <p>Phân bổ toàn bộ đơn hàng hiện tại</p>
                                            </div>
                                        </div>

                                        <div class="chart-doughnut-wrap">
                                            <canvas id="orderStatusChart" width="220" height="220"></canvas>
                                            <div class="doughnut-center-text">
                                                <span>Tổng số đơn</span>
                                                <strong>${statistics.pendingOrders + statistics.processingOrders +
                                                    statistics.shippingOrders + statistics.completedOrders +
                                                    statistics.returningOrders + statistics.returnedOrders +
                                                    statistics.cancelledOrders}</strong>
                                            </div>
                                        </div>

                                        <!-- LEGEND DETAIL -->
                                        <div class="status-legend-grid">
                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#10b981;"></span>
                                                    <span>Hoàn thành</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#10b981;">
                                                    ${statistics.completedOrders} (
                                                    <fmt:formatNumber value="${statistics.completedPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>

                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#3b82f6;"></span>
                                                    <span>Đang giao</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#3b82f6;">
                                                    ${statistics.shippingOrders} (
                                                    <fmt:formatNumber value="${statistics.shippingPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>

                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#06b6d4;"></span>
                                                    <span>Chờ lấy hàng</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#06b6d4;">
                                                    ${statistics.processingOrders} (
                                                    <fmt:formatNumber value="${statistics.processingPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>

                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#f59e0b;"></span>
                                                    <span>Chờ duyệt</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#f59e0b;">
                                                    ${statistics.pendingOrders} (
                                                    <fmt:formatNumber value="${statistics.pendingPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>

                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#8b5cf6;"></span>
                                                    <span>Hoàn đơn</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#8b5cf6;">
                                                    ${statistics.returningOrders + statistics.returnedOrders} (
                                                    <fmt:formatNumber value="${statistics.returnedPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>

                                            <div class="status-legend-item">
                                                <div class="status-legend-left">
                                                    <span class="status-legend-dot" style="background:#ef4444;"></span>
                                                    <span>Đã hủy</span>
                                                </div>
                                                <span class="status-legend-val" style="color:#ef4444;">
                                                    ${statistics.cancelledOrders} (
                                                    <fmt:formatNumber value="${statistics.cancelledPercent}"
                                                        maxFractionDigits="1" />%)
                                                </span>
                                            </div>
                                        </div>
                                    </div>

                                </div>

                                <!-- =====================================
                     HÀNG 2: DOANH THU THEO DANH MỤC + PHƯƠNG THỨC THANH TOÁN
                ====================================== -->
                                <div class="statistics-chart-grid"
                                    style="grid-template-columns: 1.4fr 1fr; margin-bottom: 30px;">

                                    <!-- DANH MỤC NỔI BẬT -->
                                    <div class="statistics-panel">
                                        <div class="statistics-panel-header">
                                            <div>
                                                <h2>Doanh thu theo Danh mục sản phẩm</h2>
                                                <p>Tỷ trọng doanh thu và sản lượng theo 5 nhóm danh mục chính</p>
                                            </div>
                                            <span class="chart-total">
                                                <fmt:formatNumber value="${categoryRevenueTotal}" pattern="#,##0" /> ₫
                                            </span>
                                        </div>

                                        <div class="category-chart-list" style="padding-top: 6px;">
                                            <c:set var="catColors"
                                                value="${fn:split('#2563eb,#7c3aed,#ea580c,#059669,#db2777', ',')}" />
                                            <c:forEach var="catLabel" items="${categoryLabels}" varStatus="status">
                                                <c:set var="curSold" value="${categoryData[status.index]}" />
                                                <c:set var="curRev" value="${categoryRevenueData[status.index]}" />
                                                <c:set var="curPct"
                                                    value="${categoryTotal > 0 ? (curSold * 100.0 / categoryTotal) : 0}" />
                                                <c:set var="barColor"
                                                    value="${catColors[status.index % fn:length(catColors)]}" />

                                                <div class="category-stat-row">
                                                    <div class="category-stat-header">
                                                        <div style="display:flex; align-items:center; gap:8px;">
                                                            <span
                                                                style="display:inline-block; width:10px; height:10px; border-radius:50%; background:${barColor};"></span>
                                                            <strong>${catLabel}</strong>
                                                            <span
                                                                style="color:var(--text-muted); font-size:12px;">(${curSold}
                                                                đã bán)</span>
                                                        </div>
                                                        <div>
                                                            <strong style="color:var(--text); margin-right:8px;">
                                                                <fmt:formatNumber value="${curRev}" pattern="#,##0" /> ₫
                                                            </strong>
                                                            <span>
                                                                <fmt:formatNumber value="${curPct}"
                                                                    maxFractionDigits="1" />%
                                                            </span>
                                                        </div>
                                                    </div>
                                                    <div class="category-stat-bar">
                                                        <div style="width: ${curPct}%; background: ${barColor};"></div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </div>

                                    <!-- PHƯƠNG THỨC THANH TOÁN (PAYMENT METHODS) -->
                                    <div class="statistics-panel">
                                        <div class="statistics-panel-header">
                                            <div>
                                                <h2>Phương thức thanh toán</h2>
                                                <p>Tỷ trọng dòng tiền Online vs Tiền mặt</p>
                                            </div>
                                        </div>

                                        <div class="chart-doughnut-wrap" style="max-width: 220px;">
                                            <canvas id="paymentChart" width="200" height="200"></canvas>
                                        </div>

                                        <div style="display:flex; flex-direction:column; gap:8px; margin-top:16px;">
                                            <c:forEach var="payLabel" items="${paymentLabels}" varStatus="status">
                                                <div
                                                    style="display:flex; align-items:center; justify-content:space-between; padding:8px 12px; background:#f8fafc; border-radius:8px; font-size:12.5px;">
                                                    <span style="display:flex; align-items:center; gap:6px;">
                                                        <c:choose>
                                                            <c:when
                                                                test="${fn:contains(payLabel, 'VietQR') || fn:contains(payLabel, 'khoản')}">
                                                                <i class="bi bi-qr-code-scan"
                                                                    style="color:#6366f1;"></i>
                                                            </c:when>
                                                            <c:when test="${fn:contains(payLabel, 'MoMo')}">
                                                                <i class="bi bi-wallet2" style="color:#ec4899;"></i>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <i class="bi bi-cash" style="color:#14b8a6;"></i>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <strong>${payLabel}</strong>
                                                    </span>
                                                    <div>
                                                        <span
                                                            style="font-family:var(--font-mono); font-weight:700; color:var(--text);">
                                                            <fmt:formatNumber value="${paymentAmounts[status.index]}"
                                                                pattern="#,##0" /> ₫
                                                        </span>
                                                        <span
                                                            style="color:var(--text-muted); font-size:11.5px; margin-left:4px;">
                                                            (${paymentCounts[status.index]} đơn)
                                                        </span>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </div>

                                </div>

                                <!-- =====================================
                     HÀNG 3: TOP 5 SẢN PHẨM BÁN CHẠY NHẤT
                ====================================== -->
                                <div class="statistics-panel" style="margin-bottom: 30px;">
                                    <div class="statistics-panel-header">
                                        <div>
                                            <h2>Top 5 Sản phẩm Bán chạy nhất</h2>
                                            <p>Xếp hạng sản phẩm có số lượng bán và doanh thu cao nhất ShopDuck</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/products"
                                            class="stats-btn-tool" style="text-decoration:none;">
                                            <span>Xem tất cả sản phẩm</span>
                                            <i class="bi bi-arrow-right"></i>
                                        </a>
                                    </div>

                                    <div class="stats-table-wrapper">
                                        <table class="stats-table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 70px; text-align: center;">Hạng</th>
                                                    <th>Sản phẩm</th>
                                                    <th>Danh mục</th>
                                                    <th style="text-align: right;">Đơn giá</th>
                                                    <th style="text-align: center;">Đã bán</th>
                                                    <th style="text-align: right;">Doanh thu</th>
                                                    <th style="width: 140px; text-align: center;">Tỷ lệ đóng góp</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty topProducts}">
                                                        <c:forEach var="p" items="${topProducts}" varStatus="status">
                                                            <tr>
                                                                <td style="text-align: center;">
                                                                    <c:choose>
                                                                        <c:when test="${status.count eq 1}">
                                                                            <span class="rank-badge rank-1"
                                                                                title="Top 1">🥇</span>
                                                                        </c:when>
                                                                        <c:when test="${status.count eq 2}">
                                                                            <span class="rank-badge rank-2"
                                                                                title="Top 2">🥈</span>
                                                                        </c:when>
                                                                        <c:when test="${status.count eq 3}">
                                                                            <span class="rank-badge rank-3"
                                                                                title="Top 3">🥉</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span
                                                                                class="rank-badge rank-other">#${status.count}</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>

                                                                <td>
                                                                    <div class="product-cell-flex">
                                                                        <img src="${pageContext.request.contextPath}/images/${p.image}"
                                                                            alt="${p.productName}"
                                                                            class="product-thumb-img"
                                                                            onerror="this.src='${pageContext.request.contextPath}/images/logo/shopduck-icon.svg'">
                                                                        <div class="product-cell-meta">
                                                                            <strong>${p.productName}</strong>
                                                                            <span>Mã SP: SP${p.productId}</span>
                                                                        </div>
                                                                    </div>
                                                                </td>

                                                                <td>
                                                                    <span
                                                                        style="background:#f1f5f9; padding:4px 8px; border-radius:6px; font-size:12px; font-weight:600; color:#475569;">
                                                                        ${empty p.categoryName ? 'Thời trang' :
                                                                        p.categoryName}
                                                                    </span>
                                                                </td>

                                                                <td
                                                                    style="text-align: right; font-family:var(--font-mono); font-weight:600;">
                                                                    <fmt:formatNumber value="${p.price}"
                                                                        pattern="#,##0" /> ₫
                                                                </td>

                                                                <td style="text-align: center;">
                                                                    <span
                                                                        style="font-weight: 700; font-family: var(--font-mono); background:#eff6ff; color:#1d4ed8; padding:3px 10px; border-radius:12px; font-size:13px;">
                                                                        ${p.totalSold} cái
                                                                    </span>
                                                                </td>

                                                                <td
                                                                    style="text-align: right; font-family:var(--font-mono); font-weight:700; color:var(--text);">
                                                                    <fmt:formatNumber value="${p.totalRevenue}"
                                                                        pattern="#,##0" /> ₫
                                                                </td>

                                                                <td style="text-align: center;">
                                                                    <c:set var="contribPct"
                                                                        value="${sixMonthTotal > 0 ? (p.totalRevenue * 100.0 / sixMonthTotal) : 0}" />
                                                                    <div
                                                                        style="font-size:12px; font-weight:600; color:#b45309;">
                                                                        <fmt:formatNumber value="${contribPct}"
                                                                            maxFractionDigits="1" />%
                                                                    </div>
                                                                    <div class="contrib-bar-wrap"
                                                                        style="margin: 4px auto 0;">
                                                                        <div class="contrib-bar-fill"
                                                                            style="width: ${contribPct > 100 ? 100 : contribPct}%;">
                                                                        </div>
                                                                    </div>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="7"
                                                                style="text-align: center; padding: 30px; color: var(--text-muted);">
                                                                Chưa có dữ liệu sản phẩm bán chạy.
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <!-- =====================================
                     HÀNG 4: DANH SÁCH ĐƠN HÀNG GẦN ĐÂY
                ====================================== -->
                                <div class="statistics-panel">
                                    <div class="statistics-panel-header">
                                        <div>
                                            <h2>Đơn hàng mới nhất</h2>
                                            <p>Các giao dịch phát sinh gần đây nhất trong hệ thống</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/orders" class="stats-btn-tool"
                                            style="text-decoration:none;">
                                            <span>Xem tất cả đơn hàng</span>
                                            <i class="bi bi-arrow-right"></i>
                                        </a>
                                    </div>

                                    <div class="stats-table-wrapper">
                                        <table class="stats-table">
                                            <thead>
                                                <tr>
                                                    <th>Mã đơn</th>
                                                    <th>Khách hàng</th>
                                                    <th>Thời gian đặt</th>
                                                    <th>Thanh toán</th>
                                                    <th style="text-align: right;">Tổng tiền</th>
                                                    <th style="text-align: center;">Trạng thái</th>
                                                    <th style="text-align: center;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty recentOrders}">
                                                        <c:forEach var="ord" items="${recentOrders}">
                                                            <tr>
                                                                <td>
                                                                    <strong
                                                                        style="font-family:var(--font-mono); color:#d97706;">
                                                                        ${ord.code}
                                                                    </strong>
                                                                </td>

                                                                <td>
                                                                    <div style="font-weight:600; color:var(--text);">
                                                                        ${ord.customerName}</div>
                                                                </td>

                                                                <td style="color:var(--text-muted); font-size:12.5px;">
                                                                    <fmt:formatDate value="${ord.createdAt}"
                                                                        pattern="dd/MM/yyyy HH:mm" />
                                                                </td>

                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${ord.paymentMethod eq 'BANK'}">
                                                                            <span class="badge-pay vietqr"><i
                                                                                    class="bi bi-qr-code"></i>
                                                                                VietQR</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.paymentMethod eq 'MOMO'}">
                                                                            <span class="badge-pay momo"><i
                                                                                    class="bi bi-wallet2"></i>
                                                                                MoMo</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge-pay cod"><i
                                                                                    class="bi bi-cash"></i> COD</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>

                                                                <td
                                                                    style="text-align: right; font-family:var(--font-mono); font-weight:700; color:var(--text);">
                                                                    <fmt:formatNumber value="${ord.totalAmount}"
                                                                        pattern="#,##0" /> ₫
                                                                </td>

                                                                <td style="text-align: center;">
                                                                    <c:choose>
                                                                        <c:when test="${ord.status eq 'completed'}">
                                                                            <span class="badge-status completed"><i
                                                                                    class="bi bi-check-circle-fill"></i>
                                                                                Hoàn thành</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.status eq 'shipping'}">
                                                                            <span class="badge-status shipping"><i
                                                                                    class="bi bi-truck"></i> Đang
                                                                                giao</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.status eq 'processing'}">
                                                                            <span class="badge-status shipping"
                                                                                style="background:#e0f2fe; color:#0284c7;"><i
                                                                                    class="bi bi-box-seam"></i> Chờ lấy
                                                                                hàng</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.status eq 'pending'}">
                                                                            <span class="badge-status pending"><i
                                                                                    class="bi bi-clock-fill"></i> Chờ
                                                                                duyệt</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.status eq 'returning'}">
                                                                            <span class="badge-status pending"
                                                                                style="background:#f3e8ff; color:#7e22ce;"><i
                                                                                    class="bi bi-arrow-return-left"></i>
                                                                                Chờ hoàn về</span>
                                                                        </c:when>
                                                                        <c:when test="${ord.status eq 'returned'}">
                                                                            <span class="badge-status cancelled"
                                                                                style="background:#f3e8ff; color:#7e22ce;"><i
                                                                                    class="bi bi-arrow-return-left"></i>
                                                                                Đã hoàn đơn</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge-status cancelled"><i
                                                                                    class="bi bi-x-circle-fill"></i> Đã
                                                                                hủy</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>

                                                                <td style="text-align: center;">
                                                                    <a href="${pageContext.request.contextPath}/admin/orders?search=${ord.code}"
                                                                        class="stats-btn-tool"
                                                                        style="padding:5px 10px; font-size:12px; text-decoration:none;"
                                                                        title="Xem chi tiết đơn">
                                                                        <i class="bi bi-eye"></i>
                                                                    </a>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="7"
                                                                style="text-align:center; padding:30px; color:var(--text-muted);">
                                                                Chưa có đơn hàng nào phát sinh.
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                            </section>
                        </main>
                    </div>

                    <!-- =====================================
         SCRIPTS & CHART.JS INITIALIZATION
    ====================================== -->
                    <script src="${pageContext.request.contextPath}/js/admin.js"></script>

                    <script>
                        document.addEventListener("DOMContentLoaded", function () {

                            // =====================================
                            // FILTER BUTTONS
                            // =====================================
                            const filterButtons = document.querySelectorAll(".statistics-filter-btn");
                            filterButtons.forEach(function (button) {
                                button.addEventListener("click", function () {
                                    const p = this.dataset.period;
                                    const url = new URL(window.location.href);
                                    url.searchParams.set("period", p);
                                    window.location.href = url.toString();
                                });
                            });

                            // =====================================
                            // CHART 1: DOANH THU & ĐƠN HÀNG 6 THÁNG
                            // =====================================
                            const ctxRev = document.getElementById("revenueOrdersChart");
                            if (ctxRev) {
                                const revLabels = [
                                    <c:forEach var="l" items="${revenueLabels}" varStatus="st">
                                        "${l}"${st.last ? '' : ','}
                                    </c:forEach>
                                ];
                                const revValues = [
                                    <c:forEach var="v" items="${revenueData}" varStatus="st">
                                        ${v}${st.last ? '' : ','}
                                    </c:forEach>
                                ];
                                const ordValues = [
                                    <c:forEach var="o" items="${revenueOrdersData}" varStatus="st">
                                        ${o}${st.last ? '' : ','}
                                    </c:forEach>
                                ];

                                const gradientBar = ctxRev.getContext('2d').createLinearGradient(0, 0, 0, 300);
                                gradientBar.addColorStop(0, '#f59e0b');
                                gradientBar.addColorStop(1, '#d97706');

                                new Chart(ctxRev, {
                                    data: {
                                        labels: revLabels,
                                        datasets: [
                                            {
                                                type: 'bar',
                                                label: 'Doanh thu (₫)',
                                                data: revValues,
                                                backgroundColor: gradientBar,
                                                borderRadius: 8,
                                                barPercentage: 0.55,
                                                yAxisID: 'yRev'
                                            },
                                            {
                                                type: 'line',
                                                label: 'Số đơn hàng',
                                                data: ordValues,
                                                borderColor: '#2563eb',
                                                backgroundColor: 'rgba(37, 99, 235, 0.1)',
                                                borderWidth: 3,
                                                pointBackgroundColor: '#2563eb',
                                                pointBorderColor: '#ffffff',
                                                pointBorderWidth: 2,
                                                pointRadius: 5,
                                                pointHoverRadius: 7,
                                                tension: 0.35,
                                                fill: true,
                                                yAxisID: 'yOrd'
                                            }
                                        ]
                                    },
                                    options: {
                                        responsive: true,
                                        maintainAspectRatio: false,
                                        interaction: {
                                            mode: 'index',
                                            intersect: false
                                        },
                                        plugins: {
                                            legend: {
                                                position: 'top',
                                                labels: {
                                                    usePointStyle: true,
                                                    boxWidth: 8,
                                                    font: { family: "'Plus Jakarta Sans', sans-serif", weight: 600, size: 12.5 }
                                                }
                                            },
                                            tooltip: {
                                                backgroundColor: 'rgba(15, 23, 42, 0.95)',
                                                titleFont: { size: 13, weight: 'bold' },
                                                bodyFont: { size: 12.5 },
                                                padding: 12,
                                                cornerRadius: 8,
                                                callbacks: {
                                                    label: function (context) {
                                                        if (context.dataset.yAxisID === 'yRev') {
                                                            return ' Doanh thu: ' + new Intl.NumberFormat('vi-VN').format(context.raw) + ' ₫';
                                                        } else {
                                                            return ' Đơn hàng: ' + context.raw + ' đơn';
                                                        }
                                                    }
                                                }
                                            }
                                        },
                                        scales: {
                                            x: {
                                                grid: { display: false },
                                                ticks: { font: { family: "'Plus Jakarta Sans', sans-serif", weight: 600 } }
                                            },
                                            yRev: {
                                                type: 'linear',
                                                position: 'left',
                                                grid: { color: '#f1f5f9' },
                                                ticks: {
                                                    callback: function (val) {
                                                        return (val / 1000000).toFixed(1) + 'M';
                                                    }
                                                }
                                            },
                                            yOrd: {
                                                type: 'linear',
                                                position: 'right',
                                                grid: { display: false },
                                                ticks: {
                                                    stepSize: 5,
                                                    callback: function (val) {
                                                        return val + ' đơn';
                                                    }
                                                }
                                            }
                                        }
                                    }
                                });
                            }

                            // =====================================
                            // CHART 2: TRẠNG THÁI ĐƠN HÀNG (DOUGHNUT)
                            // =====================================
                            const ctxStatus = document.getElementById("orderStatusChart");
                            if (ctxStatus) {
                                new Chart(ctxStatus, {
                                    type: 'doughnut',
                                    data: {
                                        labels: ['Hoàn thành', 'Đang giao', 'Chờ lấy hàng', 'Chờ xác nhận', 'Hoàn đơn', 'Đã hủy'],
                                        datasets: [{
                                            data: [
                                                ${ statistics.completedOrders },
                                                ${ statistics.shippingOrders },
                                                ${ statistics.processingOrders },
                                                ${ statistics.pendingOrders },
                                                ${ statistics.returningOrders + statistics.returnedOrders },
                                                ${ statistics.cancelledOrders }
                                            ],
                                            backgroundColor: ['#10b981', '#3b82f6', '#06b6d4', '#f59e0b', '#8b5cf6', '#ef4444'],
                                            borderWidth: 3,
                                            borderColor: '#ffffff',
                                            hoverOffset: 6
                                        }]
                                    },
                                    options: {
                                        responsive: true,
                                        maintainAspectRatio: false,
                                        cutout: '72%',
                                        plugins: {
                                            legend: { display: false },
                                            tooltip: {
                                                backgroundColor: 'rgba(15, 23, 42, 0.95)',
                                                padding: 10,
                                                callbacks: {
                                                    label: function (context) {
                                                        const total = ${ statistics.pendingOrders + statistics.processingOrders + statistics.shippingOrders + statistics.completedOrders + statistics.returningOrders + statistics.returnedOrders + statistics.cancelledOrders
                                                };
                                                const pct = total > 0 ? ((context.raw / total) * 100).toFixed(1) : 0;
                                                return ' ' + context.label + ': ' + context.raw + ' đơn (' + pct + '%)';
                                            }
                                        }
                                    }
                                }
                }
                        });
        }

                        // =====================================
                        // CHART 3: PHƯƠNG THỨC THANH TOÁN (DOUGHNUT)
                        // =====================================
                        const ctxPay = document.getElementById("paymentChart");
                        if (ctxPay) {
                            const payLabels = [
                                <c:forEach var="pl" items="${paymentLabels}" varStatus="st">
                                    "${pl}"${st.last ? '' : ','}
                                </c:forEach>
                            ];
                            const payData = [
                                <c:forEach var="pa" items="${paymentAmounts}" varStatus="st">
                                    ${pa}${st.last ? '' : ','}
                                </c:forEach>
                            ];

                            new Chart(ctxPay, {
                                type: 'doughnut',
                                data: {
                                    labels: payLabels,
                                    datasets: [{
                                        data: payData,
                                        backgroundColor: ['#6366f1', '#ec4899', '#14b8a6'],
                                        borderWidth: 3,
                                        borderColor: '#ffffff',
                                        hoverOffset: 5
                                    }]
                                },
                                options: {
                                    responsive: true,
                                    maintainAspectRatio: false,
                                    cutout: '65%',
                                    plugins: {
                                        legend: { display: false },
                                        tooltip: {
                                            backgroundColor: 'rgba(15, 23, 42, 0.95)',
                                            padding: 10,
                                            callbacks: {
                                                label: function (context) {
                                                    return ' ' + context.label + ': ' + new Intl.NumberFormat('vi-VN').format(context.raw) + ' ₫';
                                                }
                                            }
                                        }
                                    }
                                }
                            });
                        }

    });
                    </script>

                </body>

                </html>