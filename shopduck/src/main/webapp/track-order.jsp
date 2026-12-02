<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tra cứu & Theo dõi đơn hàng - ShopDuck</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
    <!-- Leaflet CSS for Live Tracking Map -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />

    <style>
        /* Custom Map Pin Styles */
        .custom-map-pin {
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            color: #ffffff;
            box-shadow: 0 3px 10px rgba(0,0,0,0.3);
            font-size: 16px;
        }
        .custom-map-pin.warehouse { background: #0f172a; border: 2px solid #38bdf8; }
        .custom-map-pin.hub { background: #6366f1; border: 2px solid #c7d2fe; }
        .custom-map-pin.dest { background: #ef4444; border: 2px solid #ffffff; }
        .custom-map-pin.courier {
            background: #10b981;
            border: 3px solid #ffffff;
            position: relative;
            font-size: 18px;
        }
        .custom-map-pin.courier::after {
            content: '';
            position: absolute;
            width: 100%;
            height: 100%;
            border-radius: 50%;
            background: rgba(16, 185, 129, 0.45);
            animation: courierPulse 1.6s infinite ease-out;
            z-index: -1;
        }
        @keyframes courierPulse {
            0% { transform: scale(1); opacity: 1; }
            100% { transform: scale(2.4); opacity: 0; }
        }

        .track-section {
            padding: 50px 0 80px;
            background: #f8fafc;
            min-height: 80vh;
        }
        .track-container {
            width: 92%;
            max-width: 1000px;
            margin: 0 auto;
        }
        .track-search-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 4px 20px rgba(15, 23, 42, 0.05);
            border: 1px solid #e2e8f0;
            margin-bottom: 35px;
            text-align: center;
        }
        .track-search-form {
            display: flex;
            gap: 12px;
            max-width: 650px;
            margin: 20px auto 0;
            flex-wrap: wrap;
        }
        .track-search-input {
            flex: 1;
            min-width: 220px;
            padding: 12px 18px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 500;
            outline: none;
            transition: all 0.2s;
        }
        .track-search-input:focus {
            border-color: #0f172a;
            box-shadow: 0 0 0 3px rgba(15, 23, 42, 0.1);
        }
        .btn-track {
            background: #0f172a;
            color: #ffffff;
            border: none;
            padding: 12px 28px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-track:hover {
            background: #1e293b;
            transform: translateY(-1px);
        }

        /* TIMELINE STEPPER */
        .order-progress-stepper {
            display: flex;
            justify-content: space-between;
            position: relative;
            margin: 35px 0 40px;
            padding: 0 20px;
        }
        .order-progress-stepper::before {
            content: '';
            position: absolute;
            top: 24px;
            left: 50px;
            right: 50px;
            height: 4px;
            background: #e2e8f0;
            z-index: 1;
        }
        .step-item {
            position: relative;
            z-index: 2;
            text-align: center;
            flex: 1;
        }
        .step-icon {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: #ffffff;
            border: 3px solid #cbd5e1;
            color: #94a3b8;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            margin: 0 auto 10px;
            transition: all 0.3s;
        }
        .step-title {
            font-size: 13px;
            font-weight: 700;
            color: #64748b;
        }
        .step-time {
            font-size: 11px;
            color: #94a3b8;
            margin-top: 2px;
        }
        .step-item.completed .step-icon {
            background: #10b981;
            border-color: #10b981;
            color: #ffffff;
        }
        .step-item.completed .step-title {
            color: #0f172a;
        }
        .step-item.active .step-icon {
            background: #0f172a;
            border-color: #0f172a;
            color: #ffffff;
            box-shadow: 0 0 0 6px rgba(15, 23, 42, 0.15);
            animation: pulseStep 1.8s infinite;
        }
        .step-item.active .step-title {
            color: #0f172a;
            font-weight: 800;
        }
        @keyframes pulseStep {
            0% { box-shadow: 0 0 0 0 rgba(15, 23, 42, 0.3); }
            70% { box-shadow: 0 0 0 10px rgba(15, 23, 42, 0); }
            100% { box-shadow: 0 0 0 0 rgba(15, 23, 42, 0); }
        }

        /* RESULT CARD */
        .order-result-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 4px 25px rgba(15, 23, 42, 0.06);
            border: 1px solid #e2e8f0;
        }
        .order-header-flex {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            padding-bottom: 20px;
            border-bottom: 1px solid #f1f5f9;
        }
        .order-code-badge {
            font-family: monospace;
            font-size: 20px;
            font-weight: 800;
            color: #d97706;
            background: #fef3c7;
            padding: 4px 14px;
            border-radius: 8px;
            border: 1px solid #fde68a;
        }
        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 700;
        }
        .status-pill.pending { background: #fef3c7; color: #b45309; }
        .status-pill.processing { background: #e0f2fe; color: #0369a1; }
        .status-pill.shipping { background: #f3e8ff; color: #7e22ce; }
        .status-pill.completed { background: #dcfce7; color: #15803d; }
        .status-pill.cancelled { background: #fee2e2; color: #b91c1c; }

        .order-grid-2col {
            display: grid;
            grid-template-columns: 3fr 2fr;
            gap: 30px;
            margin-top: 25px;
        }
        @media (max-width: 768px) {
            .order-grid-2col { grid-template-columns: 1fr; }
            .order-progress-stepper { flex-direction: column; gap: 20px; }
            .order-progress-stepper::before { display: none; }
            .step-item { display: flex; align-items: center; gap: 15px; text-align: left; }
            .step-icon { margin: 0; }
        }

        .order-item-row {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 12px 0;
            border-bottom: 1px solid #f1f5f9;
        }
        .order-item-img {
            width: 56px;
            height: 56px;
            border-radius: 8px;
            object-fit: cover;
            border: 1px solid #e2e8f0;
        }
        .info-box {
            background: #f8fafc;
            border-radius: 12px;
            padding: 18px;
            border: 1px solid #e2e8f0;
            margin-bottom: 16px;
        }
        .info-box h4 {
            margin: 0 0 10px 0;
            font-size: 14px;
            color: #0f172a;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .info-box p {
            margin: 4px 0;
            font-size: 13px;
            color: #475569;
        }
    </style>
</head>
<body>

    <!-- ==================================================
         TOP BAR (ANNOUNCEMENT)
    ================================================== -->
    <div class="top-bar">
        <div class="container-shopduck top-bar-inner">
            <span class="top-bar-item">
                <i class="bi bi-truck top-bar-icon"></i>
                MIỄN PHÍ VẬN CHUYỂN TOÀN QUỐC ĐƠN TỪ <strong>50.000₫</strong>
            </span>
            <span class="top-bar-dot">•</span>
            <span class="top-bar-item top-bar-highlight">
                <i class="bi bi-stars"></i>
                HỆ THỐNG THEO DÕI ĐƠN HÀNG <strong>THỜI GIAN THỰC</strong>
            </span>
            <span class="top-bar-dot">•</span>
            <span class="top-bar-item">
                <i class="bi bi-arrow-repeat top-bar-icon"></i>
                ĐỔI TRẢ <strong>15 NGÀY</strong> TẬN TAY
            </span>
        </div>
    </div>

    <!-- ==================================================
         HEADER
    ================================================== -->
    <header class="main-header">
        <div class="container-shopduck header-container">
            <!-- LOGO -->
            <a href="${pageContext.request.contextPath}/" class="logo" title="ShopDuck - Thời Trang Nam Hiện Đại">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
            </a>

            <!-- MOBILE MENU -->
            <button class="mobile-menu-button" id="mobileMenuButton" aria-label="Menu">
                <i class="bi bi-list"></i>
            </button>

            <!-- MENU -->
            <nav class="main-nav" id="mainNav">
                <a href="${pageContext.request.contextPath}/">TRANG CHỦ</a>
                <a href="${pageContext.request.contextPath}/products">SẢN PHẨM</a>
                <a href="${pageContext.request.contextPath}/track-order" class="active" style="color: #d97706; font-weight: 700;">TRA CỨU ĐƠN</a>
                <a href="${pageContext.request.contextPath}/about">GIỚI THIỆU</a>
                <a href="${pageContext.request.contextPath}/contact">LIÊN HỆ</a>
            </nav>

            <!-- ACTIONS -->
            <div class="header-actions">
                <!-- SEARCH -->
                <form class="header-search-form" id="headerSearchForm"
                    action="${pageContext.request.contextPath}/products" method="get">
                    <i class="bi bi-search search-icon"></i>
                    <input type="text" name="search" id="headerSearchInput" class="header-search-input"
                        placeholder="Tìm sản phẩm..." value="">
                    <button type="submit" class="search-submit-btn" title="Tìm kiếm">
                        <i class="bi bi-arrow-right-short"></i>
                    </button>
                </form>

                <!-- CART -->
                <a href="${pageContext.request.contextPath}/cart" class="cart-link" title="Giỏ hàng">
                    <i class="bi bi-bag"></i>
                    <span class="cart-badge">
                        ${sessionScope.cart != null ? sessionScope.cart.totalQuantity : 0}
                    </span>
                </a>

                <!-- USER ACCOUNT -->
                <jsp:include page="/includes/header-user.jsp" />
            </div>
        </div>
    </header>

    <main class="track-section">
        <div class="track-container">

            <!-- SEARCH CARD -->
            <div class="track-search-card">
                <div style="display: inline-block; background: #e0f2fe; color: #0284c7; padding: 6px 14px; border-radius: 20px; font-size: 12px; font-weight: 700; margin-bottom: 8px;">
                    <i class="bi bi-shield-check"></i> HỆ THỐNG THEO DÕI ĐƠN HÀNG TRỰC TUYẾN
                </div>
                <h1 style="font-size: 26px; font-weight: 800; color: #0f172a; margin: 0 0 8px 0;">
                    Tra Cứu Trạng Thái Đơn Hàng
                </h1>
                <p style="color: #64748b; font-size: 14px; margin: 0 auto; max-width: 550px;">
                    Nhập mã đơn hàng và số điện thoại nhận hàng của bạn để kiểm tra lộ trình vận chuyển và tình trạng xử lý đơn hàng theo thời gian thực.
                </p>

                <form action="${pageContext.request.contextPath}/track-order" method="get" class="track-search-form">
                    <input type="text" name="orderCode" value="<c:out value='${searchOrderCode}'/>" class="track-search-input" placeholder="Mã đơn hàng (ví dụ: DH001, DH123456)..." required>
                    <input type="tel" name="phone" value="<c:out value='${searchPhone}'/>" class="track-search-input" placeholder="Số điện thoại đặt hàng (10 số)..." required>
                    <button type="submit" class="btn-track">
                        <i class="bi bi-search"></i> Tra cứu ngay
                    </button>
                </form>
            </div>

            <!-- ERROR MESSAGE IF ANY -->
            <c:if test="${not empty errorMessage}">
                <div style="background: #fee2e2; border: 1px solid #fca5a5; color: #b91c1c; padding: 16px 20px; border-radius: 12px; margin-bottom: 25px; display: flex; align-items: center; gap: 12px;">
                    <i class="bi bi-exclamation-triangle-fill" style="font-size: 20px;"></i>
                    <span><c:out value="${errorMessage}" /></span>
                </div>
            </c:if>

            <!-- ORDER RESULT -->
            <c:if test="${not empty order}">
                <div class="order-result-card">
                    <!-- HEADER -->
                    <div class="order-header-flex">
                        <div>
                            <span style="font-size: 13px; color: #64748b;">Mã đơn hàng:</span>
                            <div class="order-code-badge">${order.code}</div>
                        </div>
                        <div>
                            <span style="font-size: 13px; color: #64748b; display: block; margin-bottom: 4px;">Tình trạng hiện tại:</span>
                            <c:choose>
                                <c:when test="${order.status == 'pending'}">
                                    <span class="status-pill pending"><i class="bi bi-hourglass-split"></i> Chờ xác nhận / Đã tiếp nhận</span>
                                </c:when>
                                <c:when test="${order.status == 'processing'}">
                                    <span class="status-pill processing"><i class="bi bi-box-seam"></i> Chờ lấy hàng / Đang đóng gói</span>
                                </c:when>
                                <c:when test="${order.status == 'shipping'}">
                                    <span class="status-pill shipping"><i class="bi bi-truck"></i> Chờ giao hàng / Đang vận chuyển</span>
                                </c:when>
                                <c:when test="${order.status == 'completed'}">
                                    <span class="status-pill completed"><i class="bi bi-star-fill"></i> Đã giao / Đánh giá</span>
                                </c:when>
                                <c:when test="${order.status == 'cancelled'}">
                                    <span class="status-pill cancelled"><i class="bi bi-x-circle-fill"></i> Đã hủy</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-pill">${order.status}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <!-- 4-STEP VISUAL PROGRESS STEPPER -->
                    <c:set var="st" value="${order.status}" />
                    <div class="order-progress-stepper">
                        <!-- Step 1: Đặt hàng -->
                        <div class="step-item completed">
                            <div class="step-icon"><i class="bi bi-check2"></i></div>
                            <div class="step-title">Đặt hàng thành công</div>
                            <div class="step-time"><fmt:formatDate value="${order.createdAt}" pattern="dd/MM/yyyy HH:mm" /></div>
                        </div>

                        <!-- Step 2: Chuẩn bị hàng -->
                        <div class="step-item ${st == 'processing' ? 'active' : (st == 'shipping' || st == 'completed' ? 'completed' : '')}">
                            <div class="step-icon">
                                <c:choose>
                                    <c:when test="${st == 'shipping' || st == 'completed'}"><i class="bi bi-check2"></i></c:when>
                                    <c:otherwise><i class="bi bi-box-seam"></i></c:otherwise>
                                </c:choose>
                            </div>
                            <div class="step-title">Shop đang đóng gói</div>
                            <div class="step-time">${st == 'processing' || st == 'shipping' || st == 'completed' ? 'Đã kiểm tra kho' : 'Chờ xác nhận'}</div>
                        </div>

                        <!-- Step 3: Đang giao -->
                        <div class="step-item ${st == 'shipping' ? 'active' : (st == 'completed' ? 'completed' : '')}">
                            <div class="step-icon">
                                <c:choose>
                                    <c:when test="${st == 'completed'}"><i class="bi bi-check2"></i></c:when>
                                    <c:otherwise><i class="bi bi-truck"></i></c:otherwise>
                                </c:choose>
                            </div>
                            <div class="step-title">Đang vận chuyển</div>
                            <div class="step-time">${st == 'shipping' ? 'Bàn giao Shipper' : (st == 'completed' ? 'Đã giao' : 'Chờ lấy hàng')}</div>
                        </div>

                        <!-- Step 4: Giao thành công -->
                        <div class="step-item ${st == 'completed' ? 'completed' : ''}">
                            <div class="step-icon"><i class="bi bi-house-check"></i></div>
                            <div class="step-title">Nhận hàng thành công</div>
                            <div class="step-time">${st == 'completed' ? 'Hoàn tất' : 'Dự kiến 2-3 ngày'}</div>
                        </div>
                    </div>

                    <!-- LIVE DELIVERY ROUTE MAP (BẢN ĐỒ DI CHUYỂN ĐƠN HÀNG ĐẾN ĐÂU) -->
                    <div style="margin-top: 35px; margin-bottom: 25px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; flex-wrap: wrap; gap: 10px;">
                            <div style="display: flex; align-items: center; gap: 10px;">
                                <span style="display: inline-flex; width: 36px; height: 36px; border-radius: 50%; background: #0284c7; color: #fff; align-items: center; justify-content: center; font-size: 18px; box-shadow: 0 4px 10px rgba(2, 132, 199, 0.3);">
                                    <i class="bi bi-geo-alt-fill"></i>
                                </span>
                                <div>
                                    <h3 style="margin: 0; font-size: 16.5px; font-weight: 800; color: #0f172a;">
                                        Bản Đồ Di Chuyển Đơn Hàng Đến Đâu
                                    </h3>
                                    <span style="font-size: 12.5px; color: #64748b;">
                                        Định vị thời gian thực hành trình kiện hàng từ Kho ShopDuck đến địa chỉ của bạn
                                    </span>
                                </div>
                            </div>
                            <span style="background: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; font-size: 12px; font-weight: 700; padding: 6px 14px; border-radius: 20px; display: inline-flex; align-items: center; gap: 8px;">
                                <span style="width: 8px; height: 8px; border-radius: 50%; background: #0284c7; display:inline-block;"></span>
                                ShopDuck Express Live Tracking
                            </span>
                        </div>

                        <!-- MAP CANVAS CONTAINER -->
                        <div style="position: relative; border-radius: 16px; overflow: hidden; border: 2px solid #e2e8f0; box-shadow: 0 4px 20px rgba(15, 23, 42, 0.08);">
                            <div id="trackOrderLiveMap" style="width: 100%; height: 380px; background: #e2e8f0;"></div>
                        </div>

                        <!-- ROUTE SUMMARY TILES -->
                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 12px; margin-top: 14px;">
                            <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 14px; display: flex; align-items: center; gap: 10px;">
                                <i class="bi bi-buildings-fill" style="color: #0284c7; font-size: 22px;"></i>
                                <div style="font-size: 12.5px;">
                                    <div style="color: #64748b; font-size: 11px; font-weight: 700;">KHO XUẤT HÀNG</div>
                                    <strong style="color: #0f172a;">Kho ShopDuck (68 Cầu Giấy, HN)</strong>
                                </div>
                            </div>
                            <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 14px; display: flex; align-items: center; gap: 10px;">
                                <i class="bi bi-geo-alt-fill" style="color: #ef4444; font-size: 22px;"></i>
                                <div style="font-size: 12.5px;">
                                    <div style="color: #64748b; font-size: 11px; font-weight: 700;">ĐỊA CHỈ NHẬN HÀNG</div>
                                    <strong style="color: #0f172a;"><c:out value="${order.shippingAddress}" /></strong>
                                </div>
                            </div>
                            <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 14px; display: flex; align-items: center; gap: 10px;">
                                <i class="bi bi-bicycle" style="color: #10b981; font-size: 22px;"></i>
                                <div style="font-size: 12.5px;">
                                    <div style="color: #64748b; font-size: 11px; font-weight: 700;">BƯU TÁ / TÀI XẾ</div>
                                    <strong style="color: #0f172a;">Nguyễn Văn Dũng (0982.113.668)</strong>
                                </div>
                            </div>
                            <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 14px; display: flex; align-items: center; gap: 10px;">
                                <i class="bi bi-clock-history" style="color: #f59e0b; font-size: 22px;"></i>
                                <div style="font-size: 12.5px;">
                                    <div style="color: #64748b; font-size: 11px; font-weight: 700;">KHOẢNG CÁCH & DỰ KIẾN</div>
                                    <strong style="color: #0f172a;" id="trackSummaryDistEta">Đang tính toán...</strong>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 2 COLUMNS DETAILS -->
                    <div class="order-grid-2col">
                        <!-- LEFT: PRODUCTS LIST -->
                        <div>
                            <h3 style="font-size: 16px; font-weight: 700; color: #0f172a; margin: 0 0 14px 0;">
                                Danh sách sản phẩm (${fn:length(order.orderDetails)} món)
                            </h3>
                            <div style="border-top: 1px solid #f1f5f9;">
                                <c:forEach var="item" items="${order.orderDetails}">
                                    <div class="order-item-row">
                                        <c:choose>
                                            <c:when test="${not empty item.productImage}">
                                                <img src="${pageContext.request.contextPath}/images/${item.productImage}" class="order-item-img" alt="${item.productName}" onerror="this.src='${pageContext.request.contextPath}/images/no-image.png'">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="${pageContext.request.contextPath}/images/no-image.png" class="order-item-img" alt="${item.productName}">
                                            </c:otherwise>
                                        </c:choose>
                                        <div style="flex: 1;">
                                            <div style="font-weight: 700; font-size: 14px; color: #0f172a;">${item.productName}</div>
                                            <div style="display: flex; gap: 8px; margin-top: 4px; font-size: 12px;">
                                                <span style="background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; padding: 2px 6px; border-radius: 6px; font-weight: 600;">Size: ${not empty item.size ? item.size : 'M'}</span>
                                                <span style="background: #fef3c7; color: #b45309; border: 1px solid #fde68a; padding: 2px 6px; border-radius: 6px; font-weight: 600;">Màu: ${not empty item.color ? item.color : 'Mặc định'}</span>
                                            </div>
                                            <small style="color: #64748b;">Số lượng: <strong>x${item.quantity}</strong> &times; <fmt:formatNumber value="${item.price}" pattern="#,##0" />đ</small>
                                        </div>
                                        <div style="font-weight: 700; font-size: 14px; color: #0f172a;">
                                            <fmt:formatNumber value="${item.subtotal}" pattern="#,##0" />đ
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>

                        <!-- RIGHT: RECIPIENT & PAYMENT INFO -->
                        <div>
                            <div class="info-box">
                                <h4><i class="bi bi-geo-alt-fill" style="color: #d97706;"></i> Thông tin nhận hàng</h4>
                                <p><strong>Người nhận:</strong> ${order.customerName}</p>
                                <p><strong>Số điện thoại:</strong> ${order.customerPhone}</p>
                                <c:if test="${not empty order.customerEmail}">
                                    <p><strong>Email:</strong> ${order.customerEmail}</p>
                                </c:if>
                                <p><strong>Địa chỉ giao:</strong> ${order.shippingAddress}</p>
                            </div>

                            <div class="info-box">
                                <h4><i class="bi bi-credit-card-fill" style="color: #0284c7;"></i> Thanh toán</h4>
                                <p><strong>Phương thức:</strong> 
                                    <c:choose>
                                        <c:when test="${order.paymentMethod == 'COD'}">Thanh toán tiền mặt khi nhận hàng (COD)</c:when>
                                        <c:when test="${order.paymentMethod == 'BANK'}">Chuyển khoản ngân hàng (VietQR)</c:when>
                                        <c:when test="${order.paymentMethod == 'MOMO'}">Ví điện tử MoMo</c:when>
                                        <c:otherwise>${order.paymentMethod}</c:otherwise>
                                    </c:choose>
                                </p>
                                <c:if test="${not empty order.couponCode}">
                                    <p><strong>Mã giảm giá:</strong> <span style="background: #dcfce7; color: #16a34a; font-weight: 700; padding: 2px 6px; border-radius: 4px;">${order.couponCode}</span></p>
                                </c:if>
                                <div style="border-top: 1px dashed #cbd5e1; margin-top: 10px; padding-top: 10px;">
                                    <div style="display: flex; justify-content: space-between; font-size: 15px; font-weight: 800; color: #0f172a;">
                                        <span>Tổng tiền đơn hàng:</span>
                                        <span style="color: #d97706;"><fmt:formatNumber value="${order.totalAmount}" pattern="#,##0" />đ</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:if>

            <c:if test="${empty order && empty errorMessage}">
                <div style="background: #ffffff; border-radius: 16px; padding: 30px; text-align: center; border: 1px dashed #cbd5e1;">
                    <i class="bi bi-box-seam" style="font-size: 48px; color: #94a3b8; display: block; margin-bottom: 12px;"></i>
                    <h3 style="font-size: 18px; font-weight: 700; color: #0f172a; margin: 0 0 6px 0;">Bạn chưa nhập mã đơn hàng</h3>
                    <p style="color: #64748b; font-size: 14px; margin: 0 auto; max-width: 480px;">
                        Mã đơn hàng được gửi vào tin nhắn hoặc email sau khi bạn đặt hàng thành công (dạng DHxxxxxx). Nếu bạn đã có tài khoản, bạn cũng có thể xem tại mục <a href="${pageContext.request.contextPath}/customer/orders" style="color: #d97706; font-weight: 600;">Lịch sử đơn hàng</a>.
                    </p>
                </div>
            </c:if>

        </div>
    </main>

    <!-- FOOTER -->
    <jsp:include page="/includes/footer.jsp" />

    <!-- Leaflet JS for Live Shipping Map -->
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

    <c:if test="${not empty order}">
    <script>
        (function() {
            var orderCode = "${order.code}";
            var orderStatus = "${order.status}".toLowerCase();
            var shippingAddress = "${order.shippingAddress}";

            function getCoords(address) {
                if (!address) return [21.0185, 105.7065];
                var addr = address.toLowerCase();

                if (addr.includes("hoài đức") || addr.includes("hoai duc")) return [21.0185, 105.7065];
                if (addr.includes("cầu giấy") || addr.includes("cau giay")) return [21.0360, 105.7905];
                if (addr.includes("đống đa") || addr.includes("dong da")) return [21.0180, 105.8290];
                if (addr.includes("ba đình") || addr.includes("ba dinh")) return [21.0340, 105.8200];
                if (addr.includes("hoàn kiếm") || addr.includes("hoan kiem")) return [21.0285, 105.8542];
                if (addr.includes("hai bà trưng") || addr.includes("hai ba trung")) return [21.0080, 105.8520];
                if (addr.includes("hoàng mai") || addr.includes("hoang mai")) return [20.9700, 105.8500];
                if (addr.includes("thanh xuân") || addr.includes("thanh xuan")) return [20.9980, 105.8120];
                if (addr.includes("nam từ liêm") || addr.includes("nam tu liem")) return [21.0120, 105.7650];
                if (addr.includes("bắc từ liêm") || addr.includes("bac tu liem")) return [21.0600, 105.7600];
                if (addr.includes("hà đông") || addr.includes("ha dong")) return [20.9720, 105.7760];
                if (addr.includes("hà nội") || addr.includes("ha noi")) return [21.0285, 105.8542];

                if (addr.includes("hồ chí minh") || addr.includes("hcm") || addr.includes("sài gòn")) return [10.7769, 106.7009];
                if (addr.includes("đà nẵng") || addr.includes("da nang")) return [16.0544, 108.2022];
                if (addr.includes("hải phòng") || addr.includes("hai phong")) return [20.8449, 106.6881];

                var hash = 0;
                for (var i = 0; i < address.length; i++) {
                    hash = ((hash << 5) - hash) + address.charCodeAt(i);
                    hash |= 0;
                }
                var latOffset = ((Math.abs(hash) % 70) - 35) / 1000.0;
                var lngOffset = (((Math.abs(hash >> 3)) % 70) - 35) / 1000.0;
                return [21.0285 + latOffset, 105.8042 + lngOffset];
            }

            function getDistKm(lat1, lon1, lat2, lon2) {
                var R = 6371;
                var dLat = (lat2 - lat1) * Math.PI / 180;
                var dLon = (lon2 - lon1) * Math.PI / 180;
                var a = Math.sin(dLat/2) * Math.sin(dLat/2) +
                        Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
                        Math.sin(dLon/2) * Math.sin(dLon/2);
                var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
                var d = R * c;
                return d > 30 ? (d.toFixed(0) + " km") : (d.toFixed(1) + " km");
            }

            var warehouseCoords = [21.0313, 105.7836];
            var destCoords = getCoords(shippingAddress);
            var distText = getDistKm(warehouseCoords[0], warehouseCoords[1], destCoords[0], destCoords[1]);

            var etaEl = document.getElementById("trackSummaryDistEta");
            if (etaEl) {
                var etaLabel = (orderStatus === 'shipping') ? " (30-45 phút)" : (orderStatus === 'completed' ? " (Đã giao)" : " (1-2 ngày)");
                etaEl.textContent = "~ " + distText + etaLabel;
            }

            var hubCoords = [
                warehouseCoords[0] + (destCoords[0] - warehouseCoords[0]) * 0.35,
                warehouseCoords[1] + (destCoords[1] - warehouseCoords[1]) * 0.35
            ];

            var currentCoords = warehouseCoords;
            var liveDesc = "";
            if (orderStatus === 'pending') {
                currentCoords = warehouseCoords;
                liveDesc = "Đơn hàng đã tiếp nhận, đang chờ duyệt xuất kho ShopDuck";
            } else if (orderStatus === 'processing') {
                currentCoords = hubCoords;
                liveDesc = "Kiện hàng đang đóng gói & phân loại tại Hub Cầu Giấy";
            } else if (orderStatus === 'shipping') {
                currentCoords = [
                    warehouseCoords[0] + (destCoords[0] - warehouseCoords[0]) * 0.72,
                    warehouseCoords[1] + (destCoords[1] - warehouseCoords[1]) * 0.72
                ];
                liveDesc = "Shipper đang di chuyển trên đường giao hàng tới địa chỉ của bạn!";
            } else if (orderStatus === 'completed') {
                currentCoords = destCoords;
                liveDesc = "Đơn hàng đã được giao thành công tới người nhận!";
            } else if (orderStatus === 'cancelled') {
                currentCoords = warehouseCoords;
                liveDesc = "Đơn hàng đã hủy - Lưu kho ShopDuck";
            }

            var map = L.map('trackOrderLiveMap', {
                zoomControl: true,
                attributionControl: false
            }).setView(currentCoords, 13);

            L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                maxZoom: 19
            }).addTo(map);

            var warehouseIcon = L.divIcon({
                className: 'custom-map-pin warehouse',
                html: '<i class="bi bi-buildings-fill"></i>',
                iconSize: [36, 36],
                iconAnchor: [18, 18]
            });
            var mWarehouse = L.marker(warehouseCoords, { icon: warehouseIcon }).addTo(map);
            mWarehouse.bindPopup("<b>Tổng kho ShopDuck Logistics</b><br><small>68 Cầu Giấy, P. Quan Hoa, Q. Cầu Giấy, Hà Nội</small>");

            var hubIcon = L.divIcon({
                className: 'custom-map-pin hub',
                html: '<i class="bi bi-box-seam-fill"></i>',
                iconSize: [32, 32],
                iconAnchor: [16, 16]
            });
            var mHub = L.marker(hubCoords, { icon: hubIcon }).addTo(map);
            mHub.bindPopup("<b>Trung tâm phân loại hàng hóa ShopDuck Hub</b><br><small>Bưu cục chia chọn & điều phối bưu tá</small>");

            var destIcon = L.divIcon({
                className: 'custom-map-pin dest',
                html: '<i class="bi bi-geo-alt-fill"></i>',
                iconSize: [36, 36],
                iconAnchor: [18, 18]
            });
            var mDest = L.marker(destCoords, { icon: destIcon }).addTo(map);
            mDest.bindPopup("<b>Điểm nhận hàng của bạn</b><br><small>" + shippingAddress + "</small>");

            var courierHtml = (orderStatus === 'shipping') ? '<i class="bi bi-bicycle"></i>' : (orderStatus === 'completed' ? '<i class="bi bi-check2-circle"></i>' : '<i class="bi bi-box-seam"></i>');
            var courierIcon = L.divIcon({
                className: 'custom-map-pin courier',
                html: courierHtml,
                iconSize: [40, 40],
                iconAnchor: [20, 20]
            });
            var mCourier = L.marker(currentCoords, { icon: courierIcon }).addTo(map);
            mCourier.bindPopup("<b>Vị trí hiện tại của đơn hàng #" + orderCode + "</b><br>" + liveDesc).openPopup();

            var passedPoints = [warehouseCoords, hubCoords];
            if (orderStatus === 'shipping' || orderStatus === 'completed') {
                passedPoints.push(currentCoords);
            }
            L.polyline(passedPoints, {
                color: '#0284c7',
                weight: 5,
                opacity: 0.85
            }).addTo(map);

            if (orderStatus !== 'completed') {
                L.polyline([currentCoords, destCoords], {
                    color: '#94a3b8',
                    weight: 4,
                    dashArray: '8, 8',
                    opacity: 0.75
                }).addTo(map);
            }

            var group = L.featureGroup([mWarehouse, mHub, mDest, mCourier]);
            map.fitBounds(group.getBounds().pad(0.25));

            setTimeout(function() {
                map.invalidateSize();
            }, 300);
        })();
    </script>
    </c:if>

</body>
</html>
