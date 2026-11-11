<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List" %>
        <%@ page import="java.util.Map" %>
            <%@ page import="java.text.NumberFormat" %>
                <%@ page import="java.util.Locale" %>
                    <%@ page import="java.text.SimpleDateFormat" %>
                        <%@ page import="java.util.Date" %>

                            <%
    NumberFormat moneyFormat = NumberFormat.getNumberInstance(new Locale("vi", "VN"));
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    SimpleDateFormat dateOnlyFormat = new SimpleDateFormat("dd/MM/yyyy");

    String fromDateValue = (String) request.getAttribute("fromDateValue");
    String toDateValue = (String) request.getAttribute("toDateValue");

    // Doanh thu & Đơn hàng
    double totalRevenue = request.getAttribute("totalRevenue") != null ? ((Number) request.getAttribute("totalRevenue")).doubleValue() : 0.0;
    double rangeRevenue = request.getAttribute("rangeRevenue") != null ? ((Number) request.getAttribute("rangeRevenue")).doubleValue() : 0.0;
    int totalOrders = request.getAttribute("totalOrders") != null ? ((Number) request.getAttribute("totalOrders")).intValue() : 0;
    int newOrders = request.getAttribute("newOrders") != null ? ((Number) request.getAttribute("newOrders")).intValue() : 0;
    int totalProducts = request.getAttribute("totalProducts") != null ? ((Number) request.getAttribute("totalProducts")).intValue() : 0;
    int totalCustomers = request.getAttribute("totalCustomers") != null ? ((Number) request.getAttribute("totalCustomers")).intValue() : 0;
    int newCustomers = request.getAttribute("newCustomers") != null ? ((Number) request.getAttribute("newCustomers")).intValue() : 0;
    int completedOrders = request.getAttribute("completedOrders") != null ? ((Number) request.getAttribute("completedOrders")).intValue() : 0;
    int shippingOrders = request.getAttribute("shippingOrders") != null ? ((Number) request.getAttribute("shippingOrders")).intValue() : 0;
    int pendingOrders = request.getAttribute("pendingOrders") != null ? ((Number) request.getAttribute("pendingOrders")).intValue() : 0;
    int processingOrders = request.getAttribute("processingOrders") != null ? ((Number) request.getAttribute("processingOrders")).intValue() : 0;
    int returningOrders = request.getAttribute("returningOrders") != null ? ((Number) request.getAttribute("returningOrders")).intValue() : 0;
    int returnedOrders = request.getAttribute("returnedOrders") != null ? ((Number) request.getAttribute("returnedOrders")).intValue() : 0;
    int cancelledOrders = request.getAttribute("cancelledOrders") != null ? ((Number) request.getAttribute("cancelledOrders")).intValue() : 0;
    int totalItemsSold = request.getAttribute("totalItemsSold") != null ? ((Number) request.getAttribute("totalItemsSold")).intValue() : 0;

    // Danh mục
    int totalCategories = request.getAttribute("totalCategories") != null ? ((Number) request.getAttribute("totalCategories")).intValue() : 0;
    int parentCategoriesCount = request.getAttribute("parentCategoriesCount") != null ? ((Number) request.getAttribute("parentCategoriesCount")).intValue() : 0;
    int childCategoriesCount = request.getAttribute("childCategoriesCount") != null ? ((Number) request.getAttribute("childCategoriesCount")).intValue() : 0;

    // Nhà cung cấp
    int totalSuppliers = request.getAttribute("totalSuppliers") != null ? ((Number) request.getAttribute("totalSuppliers")).intValue() : 0;
    int activeSuppliers = request.getAttribute("activeSuppliers") != null ? ((Number) request.getAttribute("activeSuppliers")).intValue() : 0;

    // Kho
    int lowStockCount = request.getAttribute("lowStockCount") != null ? ((Number) request.getAttribute("lowStockCount")).intValue() : 0;
    int outOfStockCount = request.getAttribute("outOfStockCount") != null ? ((Number) request.getAttribute("outOfStockCount")).intValue() : 0;
    List<Object[]> lowStockProducts = (List<Object[]>) request.getAttribute("lowStockProducts");

    // Đánh giá, Tin nhắn, Khuyến mãi, Tài khoản, Nhân sự
    int totalReviews = request.getAttribute("totalReviews") != null ? ((Number) request.getAttribute("totalReviews")).intValue() : 0;
    double avgRating = request.getAttribute("avgRating") != null ? ((Number) request.getAttribute("avgRating")).doubleValue() : 5.0;
    int totalMessages = request.getAttribute("totalMessages") != null ? ((Number) request.getAttribute("totalMessages")).intValue() : 0;
    int unreadMessages = request.getAttribute("unreadMessages") != null ? ((Number) request.getAttribute("unreadMessages")).intValue() : 0;
    int totalCoupons = request.getAttribute("totalCoupons") != null ? ((Number) request.getAttribute("totalCoupons")).intValue() : 0;
    int activeCoupons = request.getAttribute("activeCoupons") != null ? ((Number) request.getAttribute("activeCoupons")).intValue() : 0;
    int totalBankAccounts = request.getAttribute("totalBankAccounts") != null ? ((Number) request.getAttribute("totalBankAccounts")).intValue() : 0;
    int totalEmployees = request.getAttribute("totalEmployees") != null ? ((Number) request.getAttribute("totalEmployees")).intValue() : 0;

    // Doanh thu theo cổng thanh toán
    Map<String, Double> revenueByPayment = (Map<String, Double>) request.getAttribute("revenueByPayment");
    double revCod = (revenueByPayment != null && revenueByPayment.get("COD") != null) ? revenueByPayment.get("COD") : 0;
    double revBank = (revenueByPayment != null && revenueByPayment.get("BANK") != null) ? revenueByPayment.get("BANK") : 0;
    double revMomo = (revenueByPayment != null && revenueByPayment.get("MOMO") != null) ? revenueByPayment.get("MOMO") : 0;
    double revOther = (revenueByPayment != null && revenueByPayment.get("OTHER") != null) ? revenueByPayment.get("OTHER") : 0;

    double sumRevPayments = (revCod + revBank + revMomo + revOther);
    if (sumRevPayments == 0) sumRevPayments = 1;
    int pctCod = (int) Math.round((revCod / sumRevPayments) * 100);
    int pctBank = (int) Math.round((revBank / sumRevPayments) * 100);
    int pctMomo = (int) Math.round((revMomo / sumRevPayments) * 100);

    // Danh sách
    List<Object[]> recentOrders = (List<Object[]>) request.getAttribute("recentOrders");
    List<Object[]> topSellingProducts = (List<Object[]>) request.getAttribute("topSellingProducts");
%>

                                                            <!DOCTYPE html>
                                                            <html lang="vi">

                                                            <head>
                                                                <meta charset="UTF-8">
                                                                <meta name="viewport"
                                                                    content="width=device-width, initial-scale=1.0">
                                                                <title>Tổng quan hệ thống - ShopDuck Admin</title>

                                                                <!-- Bootstrap Icons -->
                                                                <link rel="stylesheet"
                                                                    href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
                                                                <!-- Admin CSS -->
                                                                <link rel="stylesheet"
                                                                    href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">

                                                                <style>
                                                                    /* DATE FILTER SECTION */
                                                                    .date-filter-section {
                                                                        background: #ffffff;
                                                                        border-radius: 16px;
                                                                        padding: 20px 24px;
                                                                        border: 1px solid #e2e8f0;
                                                                        box-shadow: 0 4px 16px rgba(15, 23, 42, 0.04);
                                                                        margin-bottom: 24px;
                                                                        position: relative;
                                                                        overflow: hidden;
                                                                    }

                                                                    .date-filter-section::before {
                                                                        content: '';
                                                                        position: absolute;
                                                                        top: 0;
                                                                        left: 0;
                                                                        right: 0;
                                                                        height: 3.5px;
                                                                        background: linear-gradient(90deg, #f59e0b 0%, #3b82f6 50%, #10b981 100%);
                                                                    }

                                                                    .date-filter-header h2 {
                                                                        font-size: 16px;
                                                                        font-weight: 700;
                                                                        color: #0f172a;
                                                                        margin: 0 0 4px 0;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 8px;
                                                                    }

                                                                    .date-filter-header span {
                                                                        font-size: 13px;
                                                                        color: #64748b;
                                                                    }

                                                                    .date-filter-form {
                                                                        display: flex;
                                                                        align-items: flex-end;
                                                                        flex-wrap: wrap;
                                                                        gap: 14px;
                                                                        margin-top: 16px;
                                                                        margin-bottom: 14px;
                                                                    }

                                                                    .date-filter-group {
                                                                        display: flex;
                                                                        flex-direction: column;
                                                                        gap: 6px;
                                                                    }

                                                                    .date-filter-group label {
                                                                        font-size: 12px;
                                                                        font-weight: 700;
                                                                        color: #475569;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 6px;
                                                                        text-transform: uppercase;
                                                                        letter-spacing: 0.5px;
                                                                    }

                                                                    .date-filter-group label i {
                                                                        color: #d97706;
                                                                    }

                                                                    .date-filter-group input[type="date"] {
                                                                        background: #f8fafc;
                                                                        border: 1.5px solid #cbd5e1;
                                                                        border-radius: 10px;
                                                                        padding: 9px 14px;
                                                                        font-size: 14px;
                                                                        color: #0f172a;
                                                                        font-family: inherit;
                                                                        font-weight: 600;
                                                                        outline: none;
                                                                        transition: all 0.2s ease;
                                                                    }

                                                                    .date-filter-group input[type="date"]:focus {
                                                                        background: #ffffff;
                                                                        border-color: #f59e0b;
                                                                        box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.18);
                                                                    }

                                                                    .date-filter-button {
                                                                        background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
                                                                        color: #ffffff;
                                                                        border: none;
                                                                        border-radius: 10px;
                                                                        padding: 10px 20px;
                                                                        font-size: 14px;
                                                                        font-weight: 700;
                                                                        cursor: pointer;
                                                                        display: inline-flex;
                                                                        align-items: center;
                                                                        gap: 8px;
                                                                        box-shadow: 0 4px 14px rgba(217, 119, 6, 0.3);
                                                                        transition: all 0.2s ease;
                                                                    }

                                                                    .date-filter-button:hover {
                                                                        transform: translateY(-2px);
                                                                        box-shadow: 0 6px 18px rgba(217, 119, 6, 0.45);
                                                                    }

                                                                    .date-reset-button {
                                                                        background: #f1f5f9;
                                                                        color: #334155;
                                                                        border: 1.5px solid #cbd5e1;
                                                                        border-radius: 10px;
                                                                        padding: 9px 16px;
                                                                        font-size: 14px;
                                                                        font-weight: 600;
                                                                        text-decoration: none;
                                                                        display: inline-flex;
                                                                        align-items: center;
                                                                        gap: 6px;
                                                                        transition: all 0.2s ease;
                                                                    }

                                                                    .date-reset-button:hover {
                                                                        background: #e2e8f0;
                                                                        color: #0f172a;
                                                                        border-color: #94a3b8;
                                                                        transform: translateY(-1px);
                                                                    }

                                                                    .date-range-shortcuts {
                                                                        display: flex;
                                                                        align-items: center;
                                                                        flex-wrap: wrap;
                                                                        gap: 8px;
                                                                        padding-top: 12px;
                                                                        border-top: 1px dashed #e2e8f0;
                                                                    }

                                                                    .date-range-shortcuts button {
                                                                        background: #f8fafc;
                                                                        border: 1px solid #cbd5e1;
                                                                        color: #475569;
                                                                        border-radius: 20px;
                                                                        padding: 6px 15px;
                                                                        font-size: 12.5px;
                                                                        font-weight: 600;
                                                                        cursor: pointer;
                                                                        transition: all 0.2s ease;
                                                                    }

                                                                    .date-range-shortcuts button:hover {
                                                                        background: #eff6ff;
                                                                        color: #2563eb;
                                                                        border-color: #93c5fd;
                                                                        transform: translateY(-1px);
                                                                        box-shadow: 0 2px 8px rgba(37, 99, 235, 0.15);
                                                                    }

                                                                    /* OVERVIEW KPI CARDS */
                                                                    .overview-kpi-grid {
                                                                        display: grid;
                                                                        grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
                                                                        gap: 16px;
                                                                        margin-bottom: 24px;
                                                                    }

                                                                    .overview-kpi-card {
                                                                        background: #ffffff;
                                                                        border-radius: 16px;
                                                                        padding: 20px 22px;
                                                                        border: 1px solid #e2e8f0;
                                                                        box-shadow: 0 2px 12px rgba(15, 23, 42, 0.05);
                                                                        display: flex;
                                                                        flex-direction: column;
                                                                        justify-content: space-between;
                                                                        transition: all 0.28s cubic-bezier(0.16, 1, 0.3, 1);
                                                                        position: relative;
                                                                        overflow: hidden;
                                                                    }

                                                                    .overview-kpi-card::before {
                                                                        content: '';
                                                                        position: absolute;
                                                                        top: 0;
                                                                        left: 0;
                                                                        right: 0;
                                                                        height: 4px;
                                                                        border-radius: 16px 16px 0 0;
                                                                    }

                                                                    .overview-kpi-card:hover {
                                                                        transform: translateY(-5px);
                                                                        box-shadow: 0 16px 32px -6px rgba(15, 23, 42, 0.12);
                                                                    }

                                                                    /* Card Color Accents — gradient bg + top bar */
                                                                    .kpi-revenue {
                                                                        border-top: 4px solid #10b981;
                                                                        background: linear-gradient(135deg, #f0fdf4 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-orders {
                                                                        border-top: 4px solid #3b82f6;
                                                                        background: linear-gradient(135deg, #eff6ff 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-inventory {
                                                                        border-top: 4px solid #8b5cf6;
                                                                        background: linear-gradient(135deg, #f5f3ff 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-categories {
                                                                        border-top: 4px solid #ec4899;
                                                                        background: linear-gradient(135deg, #fdf2f8 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-suppliers {
                                                                        border-top: 4px solid #06b6d4;
                                                                        background: linear-gradient(135deg, #ecfeff 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-customers {
                                                                        border-top: 4px solid #f97316;
                                                                        background: linear-gradient(135deg, #fff7ed 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-reviews {
                                                                        border-top: 4px solid #f59e0b;
                                                                        background: linear-gradient(135deg, #fffbeb 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-messages {
                                                                        border-top: 4px solid #14b8a6;
                                                                        background: linear-gradient(135deg, #f0fdfa 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-coupons {
                                                                        border-top: 4px solid #d946ef;
                                                                        background: linear-gradient(135deg, #fdf4ff 0%, #ffffff 60%);
                                                                    }

                                                                    .kpi-employees {
                                                                        border-top: 4px solid #6366f1;
                                                                        background: linear-gradient(135deg, #eef2ff 0%, #ffffff 60%);
                                                                    }

                                                                    /* Colored KPI values per card type */
                                                                    .kpi-revenue .kpi-val {
                                                                        color: #047857;
                                                                    }

                                                                    .kpi-orders .kpi-val {
                                                                        color: #1d4ed8;
                                                                    }

                                                                    .kpi-inventory .kpi-val {
                                                                        color: #6d28d9;
                                                                    }

                                                                    .kpi-categories .kpi-val {
                                                                        color: #be185d;
                                                                    }

                                                                    .kpi-suppliers .kpi-val {
                                                                        color: #0e7490;
                                                                    }

                                                                    .kpi-customers .kpi-val {
                                                                        color: #c2410c;
                                                                    }

                                                                    .kpi-reviews .kpi-val {
                                                                        color: #b45309;
                                                                    }

                                                                    .kpi-messages .kpi-val {
                                                                        color: #0f766e;
                                                                    }

                                                                    .kpi-coupons .kpi-val {
                                                                        color: #a21caf;
                                                                    }

                                                                    .kpi-employees .kpi-val {
                                                                        color: #4338ca;
                                                                    }

                                                                    .kpi-head {
                                                                        display: flex;
                                                                        align-items: center;
                                                                        justify-content: space-between;
                                                                        margin-bottom: 12px;
                                                                    }

                                                                    .kpi-title {
                                                                        font-size: 12.5px;
                                                                        font-weight: 700;
                                                                        color: #64748b;
                                                                        text-transform: uppercase;
                                                                        letter-spacing: 0.6px;
                                                                    }

                                                                    .kpi-icon {
                                                                        width: 46px;
                                                                        height: 46px;
                                                                        border-radius: 13px;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        justify-content: center;
                                                                        font-size: 22px;
                                                                        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
                                                                        transition: transform 0.25s ease;
                                                                        flex-shrink: 0;
                                                                    }

                                                                    .overview-kpi-card:hover .kpi-icon {
                                                                        transform: scale(1.18) rotate(-4deg);
                                                                    }

                                                                    .kpi-val {
                                                                        font-size: 26px;
                                                                        font-weight: 800;
                                                                        line-height: 1.2;
                                                                        margin-bottom: 6px;
                                                                        letter-spacing: -0.5px;
                                                                    }

                                                                    .kpi-sub {
                                                                        font-size: 12px;
                                                                        color: #64748b;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 4px;
                                                                    }

                                                                    .kpi-tag-success {
                                                                        color: #059669;
                                                                        font-weight: 700;
                                                                    }

                                                                    .kpi-tag-warn {
                                                                        color: #d97706;
                                                                        font-weight: 700;
                                                                    }

                                                                    .kpi-tag-danger {
                                                                        color: #dc2626;
                                                                        font-weight: 700;
                                                                    }

                                                                    /* 2 Cột Dashboard */
                                                                    .dashboard-split-grid {
                                                                        display: grid;
                                                                        grid-template-columns: 2fr 1fr;
                                                                        gap: 20px;
                                                                        margin-bottom: 24px;
                                                                    }

                                                                    @media (max-width: 1024px) {
                                                                        .dashboard-split-grid {
                                                                            grid-template-columns: 1fr;
                                                                        }
                                                                    }

                                                                    /* Payment Breakdown Card */
                                                                    .payment-progress-bar {
                                                                        height: 10px;
                                                                        border-radius: 999px;
                                                                        background: #e2e8f0;
                                                                        display: flex;
                                                                        overflow: hidden;
                                                                        margin: 14px 0;
                                                                    }

                                                                    .payment-progress-segment {
                                                                        height: 100%;
                                                                    }

                                                                    .payment-legend {
                                                                        display: grid;
                                                                        grid-template-columns: 1fr 1fr;
                                                                        gap: 12px;
                                                                        margin-top: 14px;
                                                                    }

                                                                    .payment-legend-item {
                                                                        display: flex;
                                                                        align-items: center;
                                                                        justify-content: space-between;
                                                                        padding: 8px 12px;
                                                                        border-radius: 8px;
                                                                        background: #f8fafc;
                                                                        border: 1px solid #f1f5f9;
                                                                        font-size: 12.5px;
                                                                    }

                                                                    .payment-legend-dot {
                                                                        width: 10px;
                                                                        height: 10px;
                                                                        border-radius: 50%;
                                                                        display: inline-block;
                                                                        margin-right: 6px;
                                                                    }

                                                                    /* Low stock & best selling tables */
                                                                    .dash-card {
                                                                        background: #ffffff;
                                                                        border-radius: 14px;
                                                                        border: 1px solid #e2e8f0;
                                                                        padding: 20px;
                                                                        box-shadow: 0 4px 14px rgba(15, 23, 42, 0.03);
                                                                        margin-bottom: 24px;
                                                                    }

                                                                    .dash-card-header {
                                                                        display: flex;
                                                                        align-items: center;
                                                                        justify-content: space-between;
                                                                        margin-bottom: 16px;
                                                                        border-bottom: 1px solid #f1f5f9;
                                                                        padding-bottom: 12px;
                                                                    }

                                                                    .dash-card-title {
                                                                        font-size: 16px;
                                                                        font-weight: 700;
                                                                        color: #0f172a;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 8px;
                                                                        margin: 0;
                                                                    }

                                                                    .dash-card-link {
                                                                        font-size: 12.5px;
                                                                        font-weight: 600;
                                                                        color: #2563eb;
                                                                        text-decoration: none;
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 4px;
                                                                    }

                                                                    .dash-card-link:hover {
                                                                        text-decoration: underline;
                                                                    }

                                                                    .mini-table {
                                                                        width: 100%;
                                                                        border-collapse: collapse;
                                                                        font-size: 13.5px;
                                                                    }

                                                                    .mini-table th {
                                                                        text-align: left;
                                                                        padding: 9px 12px;
                                                                        color: #64748b;
                                                                        font-weight: 600;
                                                                        font-size: 12px;
                                                                        text-transform: uppercase;
                                                                        border-bottom: 1px solid #e2e8f0;
                                                                        background: #f8fafc;
                                                                    }

                                                                    .mini-table td {
                                                                        padding: 10px 12px;
                                                                        border-bottom: 1px solid #f1f5f9;
                                                                        vertical-align: middle;
                                                                    }

                                                                    .mini-table tr:last-child td {
                                                                        border-bottom: none;
                                                                    }

                                                                    .prod-mini-cell {
                                                                        display: flex;
                                                                        align-items: center;
                                                                        gap: 10px;
                                                                    }

                                                                    .prod-mini-cell img {
                                                                        width: 38px;
                                                                        height: 38px;
                                                                        border-radius: 6px;
                                                                        object-fit: cover;
                                                                        border: 1px solid #e2e8f0;
                                                                    }
                                                                </style>
                                                            </head>

                                                            <body>
                                                                <div class="admin-wrapper">

                                                                    <!-- ================= SIDEBAR (RBAC) ================= -->
                                                                    <jsp:include page="/admin/includes/sidebar.jsp">
                                                                        <jsp:param name="active" value="index" />
                                                                    </jsp:include>

                                                                    <!-- ================= MAIN ================= -->
                                                                    <main class="admin-main">

                                                                        <!-- HEADER -->
                                                                        <header class="admin-header">
                                                                            <div class="header-left">
                                                                                <button type="button"
                                                                                    class="sidebar-toggle"
                                                                                    id="sidebarToggle"
                                                                                    title="Thu gọn menu">
                                                                                    <i class="bi bi-list"></i>
                                                                                </button>
                                                                                <div class="admin-search">
                                                                                    <i class="bi bi-search"></i>
                                                                                    <input type="text" id="adminSearch"
                                                                                        placeholder="Tìm kiếm nhanh trong ShopDuck...">
                                                                                </div>
                                                                            </div>

                                                                            <div class="header-right">
                                                                                <div class="admin-profile">
                                                                                    <div class="admin-avatar">
                                                                                        <%= session.getAttribute("adminFullName")
                                                                                            !=null ?
                                                                                            session.getAttribute("adminFullName").toString().substring(0,
                                                                                            1).toUpperCase() : "A" %>
                                                                                    </div>
                                                                                    <div class="admin-info">
                                                                                        <strong>
                                                                                            <%= session.getAttribute("adminFullName")
                                                                                                !=null ?
                                                                                                session.getAttribute("adminFullName")
                                                                                                : "Quản trị viên" %>
                                                                                        </strong>
                                                                                        <span>
                                                                                            <%= session.getAttribute("adminRoleTitle")
                                                                                                !=null ?
                                                                                                session.getAttribute("adminRoleTitle")
                                                                                                : "Quản trị cấp cao" %>
                                                                                        </span>
                                                                                    </div>
                                                                                </div>
                                                                                <a href="${pageContext.request.contextPath}/admin/logout"
                                                                                    class="admin-logout-btn"
                                                                                    title="Đăng xuất khỏi hệ thống">
                                                                                    <i
                                                                                        class="bi bi-box-arrow-right"></i>
                                                                                    <span>Đăng xuất</span>
                                                                                </a>
                                                                            </div>
                                                                        </header>

                                                                        <!-- CONTENT -->
                                                                        <div class="admin-content">

                                                                            <!-- PAGE HEADER -->
                                                                            <div class="page-header"
                                                                                style="margin-bottom: 20px;">
                                                                                <div>
                                                                                    <p class="page-subtitle">SHOPDUCK
                                                                                        MANAGEMENT PLATFORM</p>
                                                                                    <h1>Tổng quan toàn bộ hệ thống</h1>
                                                                                    <span>Báo cáo toàn diện tất cả các
                                                                                        phân hệ: Doanh thu, Đơn hàng,
                                                                                        Kho, Danh mục, NCC, Khách hàng,
                                                                                        Đánh giá, Tin nhắn, Khuyến mãi
                                                                                        &amp; Nhân sự.</span>
                                                                                </div>
                                                                                <div>
                                                                                    <span
                                                                                        style="font-size: 13px; color:#64748b; background:#f1f5f9; padding:6px 12px; border-radius:8px; border:1px solid #e2e8f0;">
                                                                                        <i
                                                                                            class="bi bi-clock-history"></i>
                                                                                        Cập nhật: <b>
                                                                                            <%= dateFormat.format(new
                                                                                                Date()) %>
                                                                                        </b>
                                                                                    </span>
                                                                                </div>
                                                                            </div>

                                                                            <!-- =========================================
                 1. BỘ LỌC KHOẢNG THỜI GIAN
            ========================================== -->
                                                                            <section class="date-filter-section"
                                                                                style="margin-bottom: 24px;">
                                                                                <div class="date-filter-header">
                                                                                    <div>
                                                                                        <h2>Lọc dữ liệu theo kỳ báo cáo
                                                                                        </h2>
                                                                                        <span>Xem số liệu thống kê đơn
                                                                                            hàng và doanh thu trong
                                                                                            khoảng ngày đã chọn</span>
                                                                                    </div>
                                                                                </div>

                                                                                <form method="get"
                                                                                    action="${pageContext.request.contextPath}/admin/index"
                                                                                    class="date-filter-form"
                                                                                    id="dateFilterForm">
                                                                                    <div class="date-filter-group">
                                                                                        <label for="fromDate"><i
                                                                                                class="bi bi-calendar-event"></i>
                                                                                            Từ ngày</label>
                                                                                        <input type="date" id="fromDate"
                                                                                            name="fromDate"
                                                                                            value="<%= fromDateValue %>"
                                                                                            required>
                                                                                    </div>

                                                                                    <div class="date-filter-group">
                                                                                        <label for="toDate"><i
                                                                                                class="bi bi-calendar-check"></i>
                                                                                            Đến ngày</label>
                                                                                        <input type="date" id="toDate"
                                                                                            name="toDate"
                                                                                            value="<%= toDateValue %>"
                                                                                            required>
                                                                                    </div>

                                                                                    <button type="submit"
                                                                                        class="date-filter-button">
                                                                                        <i class="bi bi-search"></i> Xem
                                                                                        báo cáo
                                                                                    </button>

                                                                                    <a href="${pageContext.request.contextPath}/admin/index"
                                                                                        class="date-reset-button">
                                                                                        <i
                                                                                            class="bi bi-arrow-counterclockwise"></i>
                                                                                        Tháng này
                                                                                    </a>
                                                                                </form>


                                                                            </section>

                                                                            <!-- =========================================
                 2. TOÀN BỘ CHỈ SỐ KPI TẤT CẢ MODULE
            ========================================== -->
                                                                            <div class="overview-kpi-grid">

                                                                                <!-- TỔNG DOANH THU HOÀN THÀNH -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-revenue">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Tổng
                                                                                            Doanh thu</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#ecfdf5; color:#10b981;">
                                                                                            <i
                                                                                                class="bi bi-cash-stack"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val"
                                                                                        style="color:#059669;">
                                                                                        <%= moneyFormat.format(totalRevenue)
                                                                                            %>đ
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span>Kỳ này: <b>
                                                                                                <%= moneyFormat.format(rangeRevenue)
                                                                                                    %>đ
                                                                                            </b></span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- TỔNG ĐƠN HÀNG -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-orders">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Đơn
                                                                                            hàng</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#eff6ff; color:#3b82f6;">
                                                                                            <i
                                                                                                class="bi bi-bag-check-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalOrders %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="kpi-tag-success"><i
                                                                                                class="bi bi-arrow-up-short"></i>+
                                                                                            <%= newOrders %> đơn</span>
                                                                                        <span>mới hôm nay</span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- SẢN PHẨM & TỒN KHO -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-inventory">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Sản phẩm
                                                                                            trong kho</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#f5f3ff; color:#8b5cf6;">
                                                                                            <i
                                                                                                class="bi bi-box-seam-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalProducts %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="kpi-tag-warn"><i
                                                                                                class="bi bi-exclamation-triangle-fill"></i>
                                                                                            <%= lowStockCount %> sắp hết
                                                                                        </span>
                                                                                        <span>| <%= outOfStockCount %>
                                                                                                hết hàng</span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- DANH MỤC LỚN & CON -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-categories">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Danh mục
                                                                                            sản phẩm</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#fdf4ff; color:#d946ef;">
                                                                                            <i
                                                                                                class="bi bi-tags-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalCategories %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span
                                                                                            style="color:#2563eb; font-weight:700;">
                                                                                            <%= parentCategoriesCount %>
                                                                                                lớn
                                                                                        </span>
                                                                                        <span>&amp;</span>
                                                                                        <span
                                                                                            style="color:#a21caf; font-weight:700;">
                                                                                            <%= childCategoriesCount %>
                                                                                                danh mục con
                                                                                        </span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- NHÀ CUNG CẤP -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-suppliers">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Nhà cung
                                                                                            cấp</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#e0f2fe; color:#0284c7;">
                                                                                            <i class="bi bi-truck"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalSuppliers %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="kpi-tag-success"><i
                                                                                                class="bi bi-check-circle-fill"></i>
                                                                                            <%= activeSuppliers %> đang
                                                                                                hợp tác
                                                                                        </span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- KHÁCH HÀNG -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-customers">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Khách
                                                                                            hàng</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#fff7ed; color:#f97316;">
                                                                                            <i
                                                                                                class="bi bi-people-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalCustomers %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="kpi-tag-success">+
                                                                                            <%= newCustomers %>
                                                                                                mới</span>
                                                                                        <span>hôm nay</span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- ĐÁNH GIÁ SẢN PHẨM -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-reviews">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Đánh giá
                                                                                            sản phẩm</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#fefce8; color:#ca8a04;">
                                                                                            <i
                                                                                                class="bi bi-star-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val"
                                                                                        style="color:#b45309;">
                                                                                        <%= avgRating %> ⭐
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span>Dựa trên <b>
                                                                                                <%= totalReviews %>
                                                                                            </b> lượt đánh giá</span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- TIN NHẮN TƯ VẤN -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-messages">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Tin nhắn
                                                                                            &amp; Phản hồi</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#f0fdfa; color:#0d9488;">
                                                                                            <i
                                                                                                class="bi bi-chat-left-dots-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalMessages %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="<%= (unreadMessages > 0) ? "kpi-tag-danger" : "kpi-tag-success" %>">
                                                                                            <i class="bi <%= (unreadMessages > 0) ? "bi-bell-fill" : "bi-check2-all" %>"></i>
                                                                                            <%= unreadMessages %> tin chưa đọc
                                                                                        </span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- MÃ GIẢM GIÁ -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-coupons">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Mã giảm
                                                                                            giá</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#fdf2f8; color:#db2777;">
                                                                                            <i
                                                                                                class="bi bi-ticket-perforated-fill"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalCoupons %>
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span class="kpi-tag-success">
                                                                                            <%= activeCoupons %> mã đang
                                                                                                có hiệu lực
                                                                                        </span>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- TÀI KHOẢN NGÂN HÀNG & NHÂN SỰ -->
                                                                                <div
                                                                                    class="overview-kpi-card kpi-employees">
                                                                                    <div class="kpi-head">
                                                                                        <span class="kpi-title">Tài
                                                                                            khoản &amp; Nhân sự</span>
                                                                                        <div class="kpi-icon"
                                                                                            style="background:#f1f5f9; color:#475569;">
                                                                                            <i
                                                                                                class="bi bi-shield-check"></i>
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="kpi-val">
                                                                                        <%= totalEmployees %> NV
                                                                                    </div>
                                                                                    <div class="kpi-sub">
                                                                                        <span><b>
                                                                                                <%= totalBankAccounts %>
                                                                                            </b> tài khoản VietQR nhận
                                                                                            tiền</span>
                                                                                    </div>
                                                                                </div>

                                                                            </div>

                                                                            <!-- =========================================
                 3. HÀNG 2 CỘT: CƠ CẤU THANH TOÁN & TRẠNG THÁI ĐƠN HÀNG
            ========================================== -->
                                                                            <div class="dashboard-split-grid">

                                                                                <!-- TRẠNG THÁI ĐƠN HÀNG TRONG KỲ -->
                                                                                <div class="dash-card">
                                                                                    <div class="dash-card-header">
                                                                                        <h3 class="dash-card-title">
                                                                                            <i class="bi bi-pie-chart-fill"
                                                                                                style="color:#2563eb;"></i>
                                                                                            Trạng thái đơn hàng trong kỳ
                                                                                            (<%= fromDateValue %> - <%=
                                                                                                    toDateValue %>)
                                                                                        </h3>
                                                                                        <a href="${pageContext.request.contextPath}/admin/orders"
                                                                                            class="dash-card-link">
                                                                                            Xem tất cả <i
                                                                                                class="bi bi-chevron-right"></i>
                                                                                        </a>
                                                                                    </div>

                                                                                    <div
                                                                                        style="display:grid; grid-template-columns: repeat(auto-fit, minmax(130px, 1fr)); gap:12px;">
                                                                                        <div
                                                                                            style="background:#ecfdf5; border:1px solid #d1fae5; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#065f46; font-weight:600;">Hoàn
                                                                                                thành</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#059669; margin:4px 0;">
                                                                                                <%= completedOrders %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#047857; font-size:11px;">Đã
                                                                                                giao thành công</small>
                                                                                        </div>

                                                                                        <div
                                                                                            style="background:#eff6ff; border:1px solid #dbeafe; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#1e40af; font-weight:600;">Đang
                                                                                                giao</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#2563eb; margin:4px 0;">
                                                                                                <%= shippingOrders %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#1d4ed8; font-size:11px;">Shipper
                                                                                                đang giao</small>
                                                                                        </div>

                                                                                        <div
                                                                                            style="background:#fffbeb; border:1px solid #fef3c7; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#92400e; font-weight:600;">Chờ
                                                                                                xác nhận</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#d97706; margin:4px 0;">
                                                                                                <%= pendingOrders %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#b45309; font-size:11px;">Chờ
                                                                                                duyệt</small>
                                                                                        </div>

                                                                                        <div
                                                                                            style="background:#f0f9ff; border:1px solid #e0f2fe; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#0369a1; font-weight:600;">Chờ
                                                                                                lấy hàng</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#0284c7; margin:4px 0;">
                                                                                                <%= processingOrders %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#0284c7; font-size:11px;">Kho
                                                                                                đang đóng</small>
                                                                                        </div>

                                                                                        <div
                                                                                            style="background:#fdf4ff; border:1px solid #fae8ff; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#86198f; font-weight:600;">Hoàn
                                                                                                đơn</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#a21caf; margin:4px 0;">
                                                                                                <%= (returningOrders +
                                                                                                    returnedOrders) %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#a21caf; font-size:11px;">Đang/Đã
                                                                                                hoàn</small>
                                                                                        </div>

                                                                                        <div
                                                                                            style="background:#fef2f2; border:1px solid #fee2e2; border-radius:10px; padding:12px; text-align:center;">
                                                                                            <span
                                                                                                style="font-size:12px; color:#991b1b; font-weight:600;">Đã
                                                                                                hủy</span>
                                                                                            <div
                                                                                                style="font-size:22px; font-weight:800; color:#dc2626; margin:4px 0;">
                                                                                                <%= cancelledOrders %>
                                                                                            </div>
                                                                                            <small
                                                                                                style="color:#b91c1c; font-size:11px;">Đơn
                                                                                                bị hủy</small>
                                                                                        </div>
                                                                                    </div>
                                                                                </div>

                                                                                <!-- CƠ CẤU THANH TOÁN (PAYMENT METHODS) -->
                                                                                <div class="dash-card">
                                                                                    <div class="dash-card-header">
                                                                                        <h3 class="dash-card-title">
                                                                                            <i class="bi bi-credit-card-2-front-fill"
                                                                                                style="color:#10b981;"></i>
                                                                                            Cơ cấu phương thức thanh
                                                                                            toán
                                                                                        </h3>
                                                                                    </div>

                                                                                    <div
                                                                                        style="font-size:13px; color:#64748b; margin-bottom:8px;">
                                                                                        Tỷ trọng doanh thu đơn hàng đã
                                                                                        hoàn tất:
                                                                                    </div>

                                                                                    <div class="payment-progress-bar">
                                                                                        <div class="payment-progress-segment"
                                                                                            style="width:<%= pctCod %>%; background:#10b981;"
                                                                                            title="COD: <%= pctCod %>%">
                                                                                        </div>
                                                                                        <div class="payment-progress-segment"
                                                                                            style="width:<%= pctBank %>%; background:#2563eb;"
                                                                                            title="VietQR: <%= pctBank %>%">
                                                                                        </div>
                                                                                        <div class="payment-progress-segment"
                                                                                            style="width:<%= pctMomo %>%; background:#d946ef;"
                                                                                            title="MoMo: <%= pctMomo %>%">
                                                                                        </div>
                                                                                    </div>

                                                                                    <div class="payment-legend">
                                                                                        <div
                                                                                            class="payment-legend-item">
                                                                                            <div><span
                                                                                                    class="payment-legend-dot"
                                                                                                    style="background:#10b981;"></span>COD
                                                                                                (Tiền mặt)</div>
                                                                                            <strong>
                                                                                                <%= moneyFormat.format(revCod)
                                                                                                    %>đ
                                                                                            </strong>
                                                                                        </div>
                                                                                        <div
                                                                                            class="payment-legend-item">
                                                                                            <div><span
                                                                                                    class="payment-legend-dot"
                                                                                                    style="background:#2563eb;"></span>VietQR
                                                                                                / Bank</div>
                                                                                            <strong>
                                                                                                <%= moneyFormat.format(revBank)
                                                                                                    %>đ
                                                                                            </strong>
                                                                                        </div>
                                                                                        <div
                                                                                            class="payment-legend-item">
                                                                                            <div><span
                                                                                                    class="payment-legend-dot"
                                                                                                    style="background:#d946ef;"></span>Ví
                                                                                                MoMo</div>
                                                                                            <strong>
                                                                                                <%= moneyFormat.format(revMomo)
                                                                                                    %>đ
                                                                                            </strong>
                                                                                        </div>
                                                                                        <div
                                                                                            class="payment-legend-item">
                                                                                            <div><span
                                                                                                    class="payment-legend-dot"
                                                                                                    style="background:#94a3b8;"></span>Khác
                                                                                            </div>
                                                                                            <strong>
                                                                                                <%= moneyFormat.format(revOther)
                                                                                                    %>đ
                                                                                            </strong>
                                                                                        </div>
                                                                                    </div>
                                                                                </div>

                                                                            </div>

                                                                            <!-- =========================================
                 4. HÀNG 2 BẢNG: CẢNH BÁO TỒN KHO & TOP BÁN CHẠY
            ========================================== -->
                                                                            <div class="dashboard-split-grid">

                                                                                <!-- CẢNH BÁO TỒN KHO THẤP -->
                                                                                <div class="dash-card">
                                                                                    <div class="dash-card-header">
                                                                                        <h3 class="dash-card-title">
                                                                                            <i class="bi bi-exclamation-octagon-fill"
                                                                                                style="color:#d97706;"></i>
                                                                                            Cảnh báo tồn kho thấp (&le;
                                                                                            10 sản phẩm - Cần nhập hàng
                                                                                            gấp)
                                                                                        </h3>
                                                                                        <a href="${pageContext.request.contextPath}/admin/inventory"
                                                                                            class="dash-card-link">
                                                                                            Vào quản lý kho <i
                                                                                                class="bi bi-chevron-right"></i>
                                                                                        </a>
                                                                                    </div>

                                                                                    <table class="mini-table">
                                                                                        <thead>
                                                                                            <tr>
                                                                                                <th>Sản phẩm</th>
                                                                                                <th>Mã SP</th>
                                                                                                <th>Danh mục</th>
                                                                                                <th>Tồn kho</th>
                                                                                                <th>Trạng thái</th>
                                                                                            </tr>
                                                                                        </thead>
                                                                                        <tbody>
                                                                                            <% if (lowStockProducts
                                                                                                !=null &&
                                                                                                !lowStockProducts.isEmpty())
                                                                                                { for (Object[] p :
                                                                                                lowStockProducts) {
                                                                                                String pCode=p[1] !=null
                                                                                                ? p[1].toString() : "" ;
                                                                                                String pName=p[2] !=null
                                                                                                ? p[2].toString() : "" ;
                                                                                                int pQty=p[3] !=null ?
                                                                                                ((Number)
                                                                                                p[3]).intValue() : 0;
                                                                                                String pImg=p[4] !=null
                                                                                                ? p[4].toString() : "" ;
                                                                                                String pCat=p[5] !=null
                                                                                                ? p[5].toString()
                                                                                                : "Chưa phân loại" ; %>
                                                                                                <tr>
                                                                                                    <td>
                                                                                                        <div
                                                                                                            class="prod-mini-cell">
                                                                                                            <% if (pImg
                                                                                                                !=null
                                                                                                                &&
                                                                                                                !pImg.isBlank())
                                                                                                                { %>
                                                                                                                <img src="${pageContext.request.contextPath}/images/<%= pImg %>"
                                                                                                                    alt="<%= pName %>">
                                                                                                                <% } else
                                                                                                                    { %>
                                                                                                                    <div
                                                                                                                        style="width:38px; height:38px; background:#f1f5f9; display:flex; align-items:center; justify-content:center; border-radius:6px; color:#94a3b8;">
                                                                                                                        <i
                                                                                                                            class="bi bi-image"></i>
                                                                                                                    </div>
                                                                                                                    <% }
                                                                                                                        %>
                                                                                                                        <strong>
                                                                                                                            <%= pName
                                                                                                                                %>
                                                                                                                        </strong>
                                                                                                        </div>
                                                                                                    </td>
                                                                                                    <td><span
                                                                                                            style="font-family:monospace; color:#b45309; font-weight:700;">
                                                                                                            <%= pCode %>
                                                                                                        </span></td>
                                                                                                    <td><span
                                                                                                            style="color:#64748b; font-size:12.5px;">
                                                                                                            <%= pCat %>
                                                                                                        </span></td>
                                                                                                    <td>
                                                                                                        <span style="font-weight:800; font-size:14px; color:<%= pQty <= 0 ? "#dc2626" : (pQty <= 10 ? "#d97706" : "#16a34a") %>;">
                                                                                                            <%= pQty %> cái
                                                                                                        </span>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <% if (pQty <=0)
                                                                                                            { %>
                                                                                                            <span
                                                                                                                style="background:#fee2e2; color:#dc2626; padding:3px 8px; border-radius:999px; font-size:11px; font-weight:700;">Hết
                                                                                                                hàng</span>
                                                                                                            <% } else if
                                                                                                                (pQty
                                                                                                                <=10) {
                                                                                                                %>
                                                                                                                <span
                                                                                                                    style="background:#fef3c7; color:#b45309; padding:3px 8px; border-radius:999px; font-size:11px; font-weight:700;">Sắp
                                                                                                                    hết</span>
                                                                                                                <% } else
                                                                                                                    { %>
                                                                                                                    <span
                                                                                                                        style="background:#dcfce7; color:#16a34a; padding:3px 8px; border-radius:999px; font-size:11px; font-weight:700;">Còn
                                                                                                                        hàng</span>
                                                                                                                    <% }
                                                                                                                        %>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <% } } else { %>
                                                                                                    <tr>
                                                                                                        <td colspan="5"
                                                                                                            style="text-align:center; padding:20px; color:#10b981;">
                                                                                                            <i class="bi bi-shield-check"
                                                                                                                style="font-size:24px;"></i>
                                                                                                            <p
                                                                                                                style="margin:4px 0 0; font-weight:600;">
                                                                                                                Kho hàng
                                                                                                                dồi dào,
                                                                                                                không có
                                                                                                                sản phẩm
                                                                                                                nào sắp
                                                                                                                hết
                                                                                                                hàng!
                                                                                                            </p>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                    <% } %>
                                                                                        </tbody>
                                                                                    </table>
                                                                                </div>

                                                                                <!-- TOP SẢN PHẨM BÁN CHẠY -->
                                                                                <div class="dash-card">
                                                                                    <div class="dash-card-header">
                                                                                        <h3 class="dash-card-title">
                                                                                            <i class="bi bi-trophy-fill"
                                                                                                style="color:#f59e0b;"></i>
                                                                                            Top sản phẩm bán chạy nhất
                                                                                        </h3>
                                                                                        <a href="${pageContext.request.contextPath}/admin/statistics"
                                                                                            class="dash-card-link">
                                                                                            Xem thống kê <i
                                                                                                class="bi bi-chevron-right"></i>
                                                                                        </a>
                                                                                    </div>

                                                                                    <table class="mini-table">
                                                                                        <thead>
                                                                                            <tr>
                                                                                                <th>Sản phẩm</th>
                                                                                                <th>Đã bán</th>
                                                                                                <th>Doanh thu</th>
                                                                                            </tr>
                                                                                        </thead>
                                                                                        <tbody>
                                                                                            <% if (topSellingProducts
                                                                                                !=null &&
                                                                                                !topSellingProducts.isEmpty())
                                                                                                { for (Object[] tp :
                                                                                                topSellingProducts) {
                                                                                                String tName=tp[2]
                                                                                                !=null ?
                                                                                                tp[2].toString() : "" ;
                                                                                                String tImg=tp[3] !=null
                                                                                                ? tp[3].toString() : ""
                                                                                                ; int tSold=tp[4] !=null
                                                                                                ? ((Number)
                                                                                                tp[4]).intValue() : 0;
                                                                                                double tRev=tp[5] !=null
                                                                                                ? ((Number)
                                                                                                tp[5]).doubleValue() :
                                                                                                0; %>
                                                                                                <tr>
                                                                                                    <td>
                                                                                                        <div
                                                                                                            class="prod-mini-cell">
                                                                                                            <% if (tImg
                                                                                                                !=null
                                                                                                                &&
                                                                                                                !tImg.isBlank())
                                                                                                                { %>
                                                                                                                <img src="${pageContext.request.contextPath}/images/<%= tImg %>"
                                                                                                                    alt="<%= tName %>">
                                                                                                                <% } else
                                                                                                                    { %>
                                                                                                                    <div
                                                                                                                        style="width:38px; height:38px; background:#f1f5f9; display:flex; align-items:center; justify-content:center; border-radius:6px; color:#94a3b8;">
                                                                                                                        <i
                                                                                                                            class="bi bi-image"></i>
                                                                                                                    </div>
                                                                                                                    <% }
                                                                                                                        %>
                                                                                                                        <div>
                                                                                                                            <strong
                                                                                                                                style="display:block; font-size:13px;">
                                                                                                                                <%= tName
                                                                                                                                    %>
                                                                                                                            </strong>
                                                                                                                        </div>
                                                                                                        </div>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <span
                                                                                                            style="font-weight:700; color:#2563eb;">
                                                                                                            <%= tSold %>
                                                                                                                cái
                                                                                                        </span>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <span
                                                                                                            style="font-weight:700; color:#059669;">
                                                                                                            <%= moneyFormat.format(tRev)
                                                                                                                %>đ
                                                                                                        </span>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <% } } else { %>
                                                                                                    <tr>
                                                                                                        <td colspan="3"
                                                                                                            style="text-align:center; padding:20px; color:#94a3b8;">
                                                                                                            Chưa có dữ
                                                                                                            liệu sản
                                                                                                            phẩm bán ra
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                    <% } %>
                                                                                        </tbody>
                                                                                    </table>
                                                                                </div>

                                                                            </div>

                                                                            <!-- =========================================
                 5. BẢNG ĐƠN HÀNG GẦN ĐÂY VỚI PHƯƠNG THỨC THANH TOÁN
            ========================================== -->
                                                                            <section class="dash-card">
                                                                                <div class="dash-card-header">
                                                                                    <h3 class="dash-card-title">
                                                                                        <i class="bi bi-clock-history"
                                                                                            style="color:#0284c7;"></i>
                                                                                        Đơn hàng gần đây
                                                                                    </h3>
                                                                                    <a href="${pageContext.request.contextPath}/admin/orders"
                                                                                        class="dash-card-link">
                                                                                        Xem tất cả đơn hàng <i
                                                                                            class="bi bi-arrow-right"></i>
                                                                                    </a>
                                                                                </div>

                                                                                <div class="orders-table-wrapper">
                                                                                    <table class="orders-table">
                                                                                        <thead>
                                                                                            <tr>
                                                                                                <th>Mã đơn</th>
                                                                                                <th>Khách hàng</th>
                                                                                                <th>Ngày đặt</th>
                                                                                                <th>Phương thức thanh
                                                                                                    toán</th>
                                                                                                <th>Tổng tiền</th>
                                                                                                <th>Trạng thái</th>
                                                                                                <th>Thao tác</th>
                                                                                            </tr>
                                                                                        </thead>
                                                                                        <tbody>
                                                                                            <% if (recentOrders !=null
                                                                                                &&
                                                                                                !recentOrders.isEmpty())
                                                                                                { for (Object[] order :
                                                                                                recentOrders) { String
                                                                                                orderCode=order[1]
                                                                                                !=null ?
                                                                                                order[1].toString() : ""
                                                                                                ; double
                                                                                                totalAmount=order[2]
                                                                                                !=null ? ((Number)
                                                                                                order[2]).doubleValue()
                                                                                                : 0; String
                                                                                                orderStatus=order[3]
                                                                                                !=null ?
                                                                                                order[3].toString() : ""
                                                                                                ; java.sql.Timestamp
                                                                                                createdAt=(java.sql.Timestamp)
                                                                                                order[4]; String
                                                                                                customerName=order[5]
                                                                                                !=null ?
                                                                                                order[5].toString()
                                                                                                : "Khách vãng lai" ;
                                                                                                String
                                                                                                paymentMethod=order.length>
                                                                                                6 && order[6] != null ?
                                                                                                order[6].toString() :
                                                                                                "COD";

                                                                                                String statusText = orderStatus;
                                                                                                String statusClass = "pending";
                                                                                                if ("completed".equalsIgnoreCase(orderStatus)) {
                                                                                                    statusText = "Hoàn thành";
                                                                                                    statusClass = "completed";
                                                                                                } else if ("shipping".equalsIgnoreCase(orderStatus)) {
                                                                                                    statusText = "Đang giao";
                                                                                                    statusClass = "shipping";
                                                                                                } else if ("processing".equalsIgnoreCase(orderStatus)) {
                                                                                                    statusText = "Đang xử lý";
                                                                                                    statusClass = "processing";
                                                                                                } else if ("pending".equalsIgnoreCase(orderStatus)) {
                                                                                                    statusText = "Chờ xử lý";
                                                                                                    statusClass = "pending";
                                                                                                } else if ("cancelled".equalsIgnoreCase(orderStatus)) {
                                                                                                    statusText = "Đã hủy";
                                                                                                    statusClass = "cancelled";
                                                                                                }
                                                                                                %>
                                                                                                <tr>
                                                                                                    <td>
                                                                                                        <strong
                                                                                                            style="color: #b45309; font-family: monospace; font-size:14px;">
                                                                                                            #<%= orderCode
                                                                                                                %>
                                                                                                        </strong>
                                                                                                    </td>
                                                                                                    <td><strong>
                                                                                                            <%= customerName
                                                                                                                %>
                                                                                                        </strong></td>
                                                                                                    <td>
                                                                                                        <%= createdAt
                                                                                                            !=null ?
                                                                                                            dateOnlyFormat.format(createdAt)
                                                                                                            : "" %>
                                                                                                    </td>
                                                                                                    <td>
                                                                                                        <% if
                                                                                                            ("BANK".equalsIgnoreCase(paymentMethod))
                                                                                                            { %>
                                                                                                            <span
                                                                                                                style="background:#eff6ff; color:#2563eb; font-weight:700; font-size:12px; padding:3px 9px; border-radius:6px; border:1px solid #bfdbfe;">
                                                                                                                <i
                                                                                                                    class="bi bi-bank"></i>
                                                                                                                VietQR
                                                                                                            </span>
                                                                                                            <% } else if
                                                                                                                ("MOMO".equalsIgnoreCase(paymentMethod))
                                                                                                                { %>
                                                                                                                <span
                                                                                                                    style="background:#fdf4ff; color:#a21caf; font-weight:700; font-size:12px; padding:3px 9px; border-radius:6px; border:1px solid #f5d0fe;">
                                                                                                                    <i
                                                                                                                        class="bi bi-wallet2"></i>
                                                                                                                    MoMo
                                                                                                                </span>
                                                                                                                <% } else
                                                                                                                    { %>
                                                                                                                    <span
                                                                                                                        style="background:#f1f5f9; color:#475569; font-weight:700; font-size:12px; padding:3px 9px; border-radius:6px; border:1px solid #e2e8f0;">
                                                                                                                        <i
                                                                                                                            class="bi bi-cash"></i>
                                                                                                                        COD
                                                                                                                    </span>
                                                                                                                    <% }
                                                                                                                        %>
                                                                                                    </td>
                                                                                                    <td><strong
                                                                                                            style="color:#0f172a;">
                                                                                                            <%= moneyFormat.format(totalAmount)
                                                                                                                %>đ
                                                                                                        </strong></td>
                                                                                                    <td><span
                                                                                                            class="status <%= statusClass %>">
                                                                                                            <%= statusText
                                                                                                                %>
                                                                                                        </span></td>
                                                                                                    <td>
                                                                                                        <a href="${pageContext.request.contextPath}/admin/orders"
                                                                                                            class="table-action view-order"
                                                                                                            style="display:inline-flex; align-items:center; gap:4px;">
                                                                                                            <i
                                                                                                                class="bi bi-eye"></i>
                                                                                                            Xem
                                                                                                        </a>
                                                                                                    </td>
                                                                                                </tr>
                                                                                                <% } } else { %>
                                                                                                    <tr>
                                                                                                        <td colspan="7"
                                                                                                            style="text-align:center; padding:30px; color:#94a3b8;">
                                                                                                            Chưa có đơn
                                                                                                            hàng nào
                                                                                                            trong hệ
                                                                                                            thống.
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                    <% } %>
                                                                                        </tbody>
                                                                                    </table>
                                                                                </div>
                                                                            </section>

                                                                            <!-- =========================================
                 6. TRUY CẬP NHANH TẤT CẢ CÁC PHÂN HỆ
            ========================================== -->
                                                                            <section class="quick-actions-section"
                                                                                style="margin-top: 10px;">
                                                                                <div class="section-heading">
                                                                                    <div>
                                                                                        <p>ĐIỀU HƯỚNG TOÀN DIỆN</p>
                                                                                        <h2>Các phân hệ quản lý trong
                                                                                            ShopDuck</h2>
                                                                                    </div>
                                                                                </div>

                                                                                <div class="quick-actions-grid"
                                                                                    style="grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));">
                                                                                    <a href="${pageContext.request.contextPath}/admin/products"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#eff6ff; color:#2563eb;">
                                                                                            <i
                                                                                                class="bi bi-box-seam"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Sản phẩm</h3>
                                                                                            <p>Danh mục lớn &amp; con
                                                                                            </p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/categories"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#fdf4ff; color:#a21caf;">
                                                                                            <i class="bi bi-tags"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Danh mục</h3>
                                                                                            <p>Phân cấp cha &amp; con
                                                                                            </p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/suppliers"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#e0f2fe; color:#0284c7;">
                                                                                            <i class="bi bi-truck"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Nhà cung cấp</h3>
                                                                                            <p>Đối tác nguồn hàng</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/orders"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#ecfdf5; color:#10b981;">
                                                                                            <i
                                                                                                class="bi bi-bag-check"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Đơn hàng</h3>
                                                                                            <p>Lọc theo thanh toán</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/inventory"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#fff7ed; color:#f97316;">
                                                                                            <i class="bi bi-boxes"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Quản lý kho</h3>
                                                                                            <p>Cảnh báo tồn kho</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/customers"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#fefce8; color:#ca8a04;">
                                                                                            <i class="bi bi-people"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Khách hàng</h3>
                                                                                            <p>Tài khoản &amp; địa chỉ
                                                                                            </p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/messages"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#f0fdfa; color:#0d9488;">
                                                                                            <i
                                                                                                class="bi bi-chat-left-text-fill"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Tin nhắn</h3>
                                                                                            <p>Tư vấn khách hàng</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/reviews"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#fef2f2; color:#ef4444;">
                                                                                            <i
                                                                                                class="bi bi-star-fill"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Đánh giá</h3>
                                                                                            <p>Phản hồi sản phẩm</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/coupons"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#fdf2f8; color:#db2777;">
                                                                                            <i
                                                                                                class="bi bi-ticket-perforated"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Mã giảm giá</h3>
                                                                                            <p>Khuyến mãi &amp; Voucher
                                                                                            </p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/bank-accounts"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#f1f5f9; color:#475569;">
                                                                                            <i class="bi bi-bank"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Tài khoản nhận tiền</h3>
                                                                                            <p>Cổng VietQR</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/employees"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#eff6ff; color:#1d4ed8;">
                                                                                            <i
                                                                                                class="bi bi-person-badge"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Nhân sự</h3>
                                                                                            <p>Phân quyền hệ thống</p>
                                                                                        </div>
                                                                                    </a>

                                                                                    <a href="${pageContext.request.contextPath}/admin/statistics"
                                                                                        class="quick-action-card">
                                                                                        <div class="quick-action-icon"
                                                                                            style="background:#f0fdf4; color:#15803d;">
                                                                                            <i
                                                                                                class="bi bi-bar-chart-line-fill"></i>
                                                                                        </div>
                                                                                        <div>
                                                                                            <h3>Thống kê</h3>
                                                                                            <p>Biểu đồ doanh thu</p>
                                                                                        </div>
                                                                                    </a>
                                                                                </div>
                                                                            </section>

                                                                        </div>
                                                                    </main>
                                                                </div>

                                                                <!-- DATE FILTER SCRIPT -->
                                                                <script>
                                                                    function formatDateInput(date) {
                                                                        const year = date.getFullYear();
                                                                        const month = String(date.getMonth() + 1).padStart(2, '0');
                                                                        const day = String(date.getDate()).padStart(2, '0');
                                                                        return `${year}-${month}-${day}`;
                                                                    }

                                                                    function setDateRange(days) {
                                                                        const to = new Date();
                                                                        const from = new Date();
                                                                        from.setDate(to.getDate() - days + 1);

                                                                        document.getElementById('fromDate').value = formatDateInput(from);
                                                                        document.getElementById('toDate').value = formatDateInput(to);
                                                                        document.getElementById('dateFilterForm').submit();
                                                                    }

                                                                    function setCurrentMonth() {
                                                                        const now = new Date();
                                                                        const from = new Date(now.getFullYear(), now.getMonth(), 1);
                                                                        const to = new Date();

                                                                        document.getElementById('fromDate').value = formatDateInput(from);
                                                                        document.getElementById('toDate').value = formatDateInput(to);
                                                                        document.getElementById('dateFilterForm').submit();
                                                                    }

                                                                    document.addEventListener('DOMContentLoaded', function () {
                                                                        const form = document.getElementById('dateFilterForm');
                                                                        if (form) {
                                                                            form.addEventListener('submit', function (event) {
                                                                                const from = document.getElementById('fromDate').value;
                                                                                const to = document.getElementById('toDate').value;
                                                                                if (!from || !to) {
                                                                                    event.preventDefault();
                                                                                    alert('Vui lòng chọn đầy đủ Từ ngày và Đến ngày.');
                                                                                    return;
                                                                                }
                                                                                if (from > to) {
                                                                                    event.preventDefault();
                                                                                    alert('Từ ngày không được lớn hơn Đến ngày.');
                                                                                }
                                                                            });
                                                                        }
                                                                    });
                                                                </script>

                                                                <script
                                                                    src="${pageContext.request.contextPath}/js/admin.js"></script>
                                                                <script
                                                                    src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>
                                                            </body>

                                                            </html>