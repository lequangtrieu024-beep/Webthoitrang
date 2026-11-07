<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Đơn hàng của tôi - ShopDuck Luxury</title>

                    <!-- Google Fonts -->
                    <link rel="preconnect" href="https://fonts.googleapis.com">
                    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                    <link
                        href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap"
                        rel="stylesheet">

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS -->
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/product.css?v=<%= System.currentTimeMillis() %>">
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/customer-orders.css?v=<%= System.currentTimeMillis() %>">
                    <!-- Invoice Export CSS -->
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/invoice-export.css?v=<%= System.currentTimeMillis() %>">
                    <!-- Leaflet CSS for Live Shipping Map -->
                    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
                </head>

                <body data-context-path="${pageContext.request.contextPath}">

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
                                BỘ SƯU TẬP MỚI <strong>THE NEXT LOOK</strong> ĐÃ CÓ MẶT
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
                            <a href="${pageContext.request.contextPath}/" class="logo">
                                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>"
                                    alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img"
                                    style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
                            </a>

                            <!-- MENU -->
                            <nav class="main-nav" id="mainNav">
                                <a href="${pageContext.request.contextPath}/">TRANG CHỦ</a>
                                <a href="${pageContext.request.contextPath}/products">SẢN PHẨM</a>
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

                    <!-- ==================================================
     MAIN CONTENT
================================================== -->
                    <main class="orders-wrapper">

                        <!-- BREADCRUMB -->
                        <nav class="orders-breadcrumb" aria-label="Breadcrumb">
                            <a href="${pageContext.request.contextPath}/"><i class="bi bi-house-door"></i> Trang chủ</a>
                            <i class="bi bi-chevron-right"></i>
                            <span>Đơn hàng của tôi</span>
                        </nav>

                        <!-- HERO STATS BANNER WITH COLOR ACCENTS -->
                        <div class="orders-hero-banner">
                            <div class="hero-header-content">
                                <div class="hero-badge-tag">
                                    <span class="pulse-indicator"></span>
                                    <i class="bi bi-patch-check-fill"></i> ShopDuck VIP Customer Center
                                </div>
                                <h1>Đơn hàng của tôi</h1>
                                <p>
                                    Xin chào <strong>
                                        <c:out
                                            value="${not empty sessionScope.fullName ? sessionScope.fullName : 'Quý khách'}" />
                                    </strong>! Theo dõi lộ trình giao hàng trực tiếp, quản lý trạng thái và chính sách
                                    bảo hành đổi trả tiện lợi.
                                </p>
                            </div>

                            <!-- 5 STATS KPI CARDS (Theo trình tự đơn hàng: Chờ xác nhận -> Chờ lấy hàng -> Chờ giao hàng -> Đánh giá) -->
                            <div class="hero-stats-grid">
                                <a href="${pageContext.request.contextPath}/customer/orders?status=all"
                                    class="stat-kpi-card stat-all ${currentStatus == 'all' ? 'is-active' : ''}"
                                    title="Xem tất cả đơn hàng">
                                    <div class="stat-icon-wrap"><i class="bi bi-grid-fill"></i></div>
                                    <div class="stat-kpi-info">
                                        <span class="stat-kpi-num">${totalCount}</span>
                                        <span class="stat-kpi-text">Tất cả đơn</span>
                                    </div>
                                </a>

                                <a href="${pageContext.request.contextPath}/customer/orders?status=pending"
                                    class="stat-kpi-card stat-pending ${currentStatus == 'pending' ? 'is-active' : ''}"
                                    title="Xem đơn chờ xác nhận">
                                    <div class="stat-icon-wrap"><i class="bi bi-hourglass-split"></i></div>
                                    <div class="stat-kpi-info">
                                        <span class="stat-kpi-num">${pendingCount}</span>
                                        <span class="stat-kpi-text">Chờ xác nhận</span>
                                    </div>
                                </a>

                                <a href="${pageContext.request.contextPath}/customer/orders?status=processing"
                                    class="stat-kpi-card stat-processing ${currentStatus == 'processing' ? 'is-active' : ''}"
                                    title="Xem đơn chờ lấy hàng">
                                    <div class="stat-icon-wrap"><i class="bi bi-box-seam-fill"></i></div>
                                    <div class="stat-kpi-info">
                                        <span class="stat-kpi-num">${processingCount}</span>
                                        <span class="stat-kpi-text">Chờ lấy hàng</span>
                                    </div>
                                </a>

                                <a href="${pageContext.request.contextPath}/customer/orders?status=shipping"
                                    class="stat-kpi-card stat-shipping ${currentStatus == 'shipping' ? 'is-active' : ''}"
                                    title="Xem đơn chờ giao hàng">
                                    <div class="stat-icon-wrap"><i class="bi bi-truck"></i></div>
                                    <div class="stat-kpi-info">
                                        <span class="stat-kpi-num">${shippingCount}</span>
                                        <span class="stat-kpi-text">Chờ giao hàng</span>
                                    </div>
                                </a>

                                <a href="${pageContext.request.contextPath}/customer/orders?status=completed"
                                    class="stat-kpi-card stat-completed ${currentStatus == 'completed' ? 'is-active' : ''}"
                                    title="Xem đơn đã hoàn thành / đánh giá">
                                    <div class="stat-icon-wrap"><i class="bi bi-star-fill"></i></div>
                                    <div class="stat-kpi-info">
                                        <span class="stat-kpi-num">${completedCount}</span>
                                        <span class="stat-kpi-text">Đánh giá</span>
                                    </div>
                                </a>
                            </div>
                        </div>

                        <!-- STATUS FILTER TABS - VIBRANT STYLED PILLS -->
                        <div class="orders-filter-tabs">
                            <a href="${pageContext.request.contextPath}/customer/orders?status=all"
                                class="order-tab-btn tab-all ${currentStatus == 'all' ? 'active' : ''}">
                                <i class="bi bi-grid-fill"></i> Tất cả <span class="badge-count">${totalCount}</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/customer/orders?status=pending"
                                class="order-tab-btn tab-pending ${currentStatus == 'pending' ? 'active' : ''}">
                                <i class="bi bi-hourglass-split"></i> Chờ xác nhận <span
                                    class="badge-count">${pendingCount}</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/customer/orders?status=processing"
                                class="order-tab-btn tab-processing ${currentStatus == 'processing' ? 'active' : ''}">
                                <i class="bi bi-box-seam-fill"></i> Chờ lấy hàng <span
                                    class="badge-count">${processingCount}</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/customer/orders?status=shipping"
                                class="order-tab-btn tab-shipping ${currentStatus == 'shipping' ? 'active' : ''}">
                                <i class="bi bi-truck"></i> Chờ giao hàng <span
                                    class="badge-count">${shippingCount}</span>
                            </a>
                            <a href="${pageContext.request.contextPath}/customer/orders?status=completed"
                                class="order-tab-btn tab-completed ${currentStatus == 'completed' ? 'active' : ''}">
                                <i class="bi bi-star-fill"></i> Đánh giá <span
                                    class="badge-count">${completedCount}</span>
                            </a>
                            <c:if test="${returningCount > 0}">
                                <a href="${pageContext.request.contextPath}/customer/orders?status=returning"
                                    class="order-tab-btn tab-returning ${currentStatus == 'returning' ? 'active' : ''}">
                                    <i class="bi bi-clock-history"></i> Chờ hoàn về <span
                                        class="badge-count">${returningCount}</span>
                                </a>
                            </c:if>
                            <c:if test="${returnedCount > 0}">
                                <a href="${pageContext.request.contextPath}/customer/orders?status=returned"
                                    class="order-tab-btn tab-returned ${currentStatus == 'returned' ? 'active' : ''}">
                                    <i class="bi bi-arrow-return-left"></i> Đã hoàn đơn <span
                                        class="badge-count">${returnedCount}</span>
                                </a>
                            </c:if>
                            <c:if test="${cancelledCount > 0}">
                                <a href="${pageContext.request.contextPath}/customer/orders?status=cancelled"
                                    class="order-tab-btn tab-cancelled ${currentStatus == 'cancelled' ? 'active' : ''}">
                                    <i class="bi bi-x-circle"></i> Đã hủy <span
                                        class="badge-count">${cancelledCount}</span>
                                </a>
                            </c:if>
                        </div>

                        <!-- ORDER LIST -->
                        <c:choose>
                            <c:when test="${not empty orders}">
                                <c:forEach var="order" items="${orders}">
                                    <div class="order-card status-${order.status}" id="order-card-${order.id}">
                                        <!-- CARD HEADER -->
                                        <div class="order-card-header">
                                            <div class="order-header-left">
                                                <span class="order-code" onclick="copyOrderCode('${order.code}')"
                                                    title="Nhấn để sao chép mã đơn hàng">
                                                    <i class="bi bi-hash"></i>${order.code}
                                                    <i class="bi bi-copy copy-icon"></i>
                                                </span>
                                                <span class="order-date">
                                                    <i class="bi bi-clock"></i>
                                                    <fmt:formatDate value="${order.createdAt}"
                                                        pattern="dd/MM/yyyy HH:mm" />
                                                </span>
                                            </div>

                                            <!-- STATUS BADGE -->
                                            <div>
                                                <c:choose>
                                                    <c:when test="${order.status == 'pending'}">
                                                        <span class="order-status-badge pending">
                                                            <i class="bi bi-hourglass-split"></i> Chờ xác nhận
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'processing'}">
                                                        <span class="order-status-badge processing"
                                                            style="background:#e0f2fe; color:#0369a1; border:1px solid #bae6fd;">
                                                            <i class="bi bi-box-seam-fill"></i> Chờ lấy hàng
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'shipping'}">
                                                        <span class="order-status-badge shipping">
                                                            <i class="bi bi-truck"></i> Chờ giao hàng
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'completed'}">
                                                        <span class="order-status-badge completed">
                                                            <i class="bi bi-star-fill"></i> Đánh giá
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'returning'}">
                                                        <span class="order-status-badge returning">
                                                            <i class="bi bi-clock-history"></i> Chờ đơn hoàn về
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'returned'}">
                                                        <span class="order-status-badge returned">
                                                            <i class="bi bi-arrow-return-left"></i> Đã hoàn đơn
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'cancelled'}">
                                                        <span class="order-status-badge cancelled">
                                                            <i class="bi bi-x-circle"></i> Đã hủy
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="order-status-badge">
                                                            ${order.status}
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>

                                        <!-- ORDER ITEMS -->
                                        <div class="order-items-list">
                                            <c:forEach var="item" items="${order.orderDetails}">
                                                <div class="order-item-row">
                                                    <!-- PRODUCT IMAGE -->
                                                    <c:choose>
                                                        <c:when test="${not empty item.productImage}">
                                                            <img src="${pageContext.request.contextPath}/images/${item.productImage}"
                                                                alt="<c:out value='${item.productName}' />"
                                                                class="order-item-img"
                                                                onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div class="order-item-placeholder">
                                                                <i class="bi bi-box-seam"></i>
                                                            </div>
                                                        </c:otherwise>
                                                    </c:choose>

                                                    <!-- PRODUCT INFO -->
                                                    <div class="order-item-info">
                                                        <a href="${pageContext.request.contextPath}/product-detail?id=${item.productId}"
                                                            class="order-item-name">
                                                            <c:out value="${item.productName}" />
                                                        </a>
                                                        <div class="order-item-meta"
                                                            style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-top: 4px;">
                                                            <span>Số lượng: <strong>x${item.quantity}</strong></span>
                                                            <c:if test="${not empty item.size}">
                                                                <span
                                                                    style="background: #eff6ff; color: #1d4ed8; padding: 2px 8px; border-radius: 10px; font-size: 12px; font-weight: 600; border: 1px solid #bfdbfe;">Size:
                                                                    ${item.size}</span>
                                                            </c:if>
                                                            <c:if test="${not empty item.color}">
                                                                <span
                                                                    style="background: #fef3c7; color: #b45309; padding: 2px 8px; border-radius: 10px; font-size: 12px; font-weight: 600; border: 1px solid #fde68a;">Màu:
                                                                    ${item.color}</span>
                                                            </c:if>
                                                        </div>
                                                        <c:if
                                                            test="${order.status == 'completed' || order.status == 'shipping' || order.status == 'returned'}">
                                                            <c:set var="itemRevKey"
                                                                value="${order.id}_${item.productId}" />
                                                            <c:set var="isReviewed"
                                                                value="${not empty reviewedKeys && reviewedKeys.contains(itemRevKey)}" />
                                                            <div class="order-item-review-wrap">
                                                                <c:choose>
                                                                    <c:when test="${isReviewed}">
                                                                        <span class="btn-item-reviewed"
                                                                            title="Bạn đã đánh giá sản phẩm này">
                                                                            <i class="bi bi-patch-check-fill"></i> Đã
                                                                            đánh giá
                                                                        </span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" class="btn-item-review"
                                                                            onclick="handleItemReviewClick(this, '${order.status}', ${order.id}, '${order.code}')"
                                                                            data-product-id="${item.productId}"
                                                                            data-product-name="<c:out value='${item.productName}' />"
                                                                            data-product-image="${item.productImage}"
                                                                            data-order-id="${order.id}"
                                                                            data-order-code="${order.code}">
                                                                            <i class="bi bi-star-fill"></i> Đánh giá sản
                                                                            phẩm
                                                                        </button>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                        </c:if>
                                                    </div>

                                                    <!-- PRICE / SUBTOTAL -->
                                                    <div class="order-item-price-calc">
                                                        <div class="order-item-unit-price">
                                                            <fmt:formatNumber value="${item.price}" pattern="#,##0" />đ
                                                        </div>
                                                        <div class="order-item-subtotal">
                                                            <fmt:formatNumber value="${item.subtotal}"
                                                                pattern="#,##0" />đ
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>

                                        <!-- CARD FOOTER -->
                                        <div class="order-card-footer">
                                            <div class="order-footer-details">
                                                <span class="footer-detail-pill address-pill">
                                                    <i class="bi bi-geo-alt-fill"></i>
                                                    <span>Giao đến: <strong id="order-addr-display-${order.id}">
                                                            <c:out
                                                                value="${not empty order.shippingAddress ? order.shippingAddress : 'Theo thông tin tài khoản'}" />
                                                        </strong></span>
                                                </span>
                                                <span class="footer-detail-pill payment-pill">
                                                    <i class="bi bi-credit-card-2-front-fill"></i>
                                                    <span>Phương thức: <strong id="order-payment-display-${order.id}">
                                                            <c:choose>
                                                                <c:when test="${order.paymentMethod == 'BANK'}">VietQR
                                                                    (Ngân hàng)</c:when>
                                                                <c:when test="${order.paymentMethod == 'MOMO'}">Ví MoMo
                                                                </c:when>
                                                                <c:when test="${order.paymentMethod == 'ZALOPAY'}">Ví
                                                                    ZaloPay</c:when>
                                                                <c:when test="${order.paymentMethod == 'VNPAY'}">VNPAY
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:out
                                                                        value="${not empty order.paymentMethod ? order.paymentMethod : 'COD'}" />
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </strong></span>
                                                </span>
                                            </div>

                                            <div class="order-footer-summary">
                                                <div class="order-total-block">
                                                    <span class="order-total-label">Tổng tiền đơn:</span>
                                                    <span class="order-total-amount">
                                                        <fmt:formatNumber value="${order.totalAmount}"
                                                            pattern="#,##0" />đ
                                                    </span>
                                                </div>

                                                <div class="order-card-actions">
                                                    <c:choose>
                                                        <c:when test="${order.status == 'processing'}">
                                                            <!-- ĐƠN CHỜ LẤY HÀNG: SHOP ĐANG ĐÓNG GÓI HÀNG -->
                                                            <span class="badge-processing-info"
                                                                style="display:inline-flex; align-items:center; gap:6px; font-size:12.5px; font-weight:700; color:#0369a1; background:#f0f9ff; padding:7px 14px; border-radius:8px; border:1px solid #bae6fd;">
                                                                <i class="bi bi-box-seam"></i> Shop đang chuẩn bị hàng
                                                                &bull; Chờ lấy hàng
                                                            </span>
                                                            <button type="button"
                                                                class="btn-order-action info btn-trigger-edit-info"
                                                                onclick="openEditInfoModal(this)" data-id="${order.id}"
                                                                data-code="${order.code}"
                                                                data-fullname="<c:out value='${order.customerName}'/>"
                                                                data-phone="<c:out value='${order.customerPhone}'/>"
                                                                data-address="<c:out value='${order.shippingAddress}'/>"
                                                                data-payment="${order.paymentMethod}">
                                                                <i class="bi bi-pencil-square"></i> Đổi địa chỉ nhận
                                                            </button>

                                                            <!-- NÚT HỦY ĐƠN (KHI CHỜ LẤY HÀNG / CHƯA VẬN CHUYỂN) -->
                                                            <button type="button"
                                                                class="btn-order-action danger btn-trigger-cancel"
                                                                onclick="openCancelOrderModal(this)"
                                                                data-id="${order.id}" data-code="${order.code}">
                                                                <i class="bi bi-x-circle"></i> Hủy đơn
                                                            </button>
                                                        </c:when>

                                                        <c:when test="${order.status == 'pending'}">
                                                            <!-- NÚT ĐỔI THÔNG TIN NHẬN HÀNG & THANH TOÁN (KHI CHỜ XÁC NHẬN) -->
                                                            <button type="button"
                                                                class="btn-order-action info btn-trigger-edit-info"
                                                                onclick="openEditInfoModal(this)" data-id="${order.id}"
                                                                data-code="${order.code}"
                                                                data-fullname="<c:out value='${order.customerName}'/>"
                                                                data-phone="<c:out value='${order.customerPhone}'/>"
                                                                data-address="<c:out value='${order.shippingAddress}'/>"
                                                                data-payment="${order.paymentMethod}">
                                                                <i class="bi bi-pencil-square"></i> Đổi thông tin
                                                            </button>

                                                            <!-- NÚT HỦY ĐƠN (KHI CHỜ XÁC NHẬN) -->
                                                            <button type="button"
                                                                class="btn-order-action danger btn-trigger-cancel"
                                                                onclick="openCancelOrderModal(this)"
                                                                data-id="${order.id}" data-code="${order.code}">
                                                                <i class="bi bi-x-circle"></i> Hủy đơn
                                                            </button>
                                                        </c:when>

                                                        <c:when test="${order.status == 'shipping'}">
                                                            <!-- NÚT XÁC NHẬN ĐÃ NHẬN ĐƯỢC HÀNG & MỞ ĐÁNH GIÁ -->
                                                            <button type="button"
                                                                class="btn-order-action success btn-confirm-received"
                                                                onclick="confirmReceivedOrder(${order.id}, '${order.code}', this)"
                                                                style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: #fff; border: 1px solid #059669; font-weight: 700; padding: 8px 16px; border-radius: 8px; display: inline-flex; align-items: center; gap: 6px; box-shadow: 0 2px 6px rgba(16,185,129,0.35); cursor: pointer;"
                                                                title="Nhấn khi bạn đã nhận được hàng để hoàn tất đơn và đánh giá">
                                                                <i class="bi bi-check2-circle"
                                                                    style="font-size: 16px;"></i> Đã nhận được hàng
                                                            </button>
                                                            <span class="badge-shipping-lock"
                                                                title="Đơn hàng đang trong quá trình vận chuyển giao hàng">
                                                                <i class="bi bi-truck"></i> Đang giao hàng
                                                            </span>
                                                        </c:when>

                                                        <c:when test="${order.status == 'completed'}">
                                                            <!-- NÚT ĐÁNH GIÁ ĐƠN HÀNG HOÀN THÀNH -->
                                                            <c:set var="hasUnreviewedItem" value="false" />
                                                            <c:forEach var="itemCheck" items="${order.orderDetails}">
                                                                <c:set var="checkKey"
                                                                    value="${order.id}_${itemCheck.productId}" />
                                                                <c:if
                                                                    test="${empty reviewedKeys || !reviewedKeys.contains(checkKey)}">
                                                                    <c:set var="hasUnreviewedItem" value="true" />
                                                                </c:if>
                                                            </c:forEach>

                                                            <c:choose>
                                                                <c:when test="${hasUnreviewedItem}">
                                                                    <c:forEach var="firstIt"
                                                                        items="${order.orderDetails}"
                                                                        varStatus="fStatus">
                                                                        <c:if test="${fStatus.first}">
                                                                            <button type="button"
                                                                                class="btn-order-action review btn-trigger-review"
                                                                                onclick="openReviewModal(this)"
                                                                                data-product-id="${firstIt.productId}"
                                                                                data-product-name="<c:out value='${firstIt.productName}' />"
                                                                                data-product-image="${firstIt.productImage}"
                                                                                data-order-id="${order.id}"
                                                                                data-order-code="${order.code}">
                                                                                <i class="bi bi-star-fill"></i> Đánh giá
                                                                            </button>
                                                                        </c:if>
                                                                    </c:forEach>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="btn-item-reviewed"
                                                                        style="padding: 8px 14px; font-size: 13px;"
                                                                        title="Tất cả sản phẩm trong đơn đã được đánh giá">
                                                                        <i class="bi bi-patch-check-fill"></i> Đã đánh
                                                                        giá
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>

                                                            <!-- QUY TẮC: KHI HOÀN THÀNH CÓ THỂ HOÀN ĐƠN HÀNG -->
                                                            <button type="button"
                                                                class="btn-order-action warning btn-trigger-return"
                                                                onclick="openReturnOrderModal(this)"
                                                                data-id="${order.id}" data-code="${order.code}"
                                                                data-total="<fmt:formatNumber value='${order.totalAmount}' pattern='#,##0'/>đ"
                                                                data-name="<c:out value='${order.customerName}'/>">
                                                                <i class="bi bi-arrow-counterclockwise"></i> Hoàn đơn /
                                                                Trả hàng
                                                            </button>
                                                        </c:when>

                                                        <c:when test="${order.status == 'returning'}">
                                                            <!-- CHỜ ĐƠN HOÀN VỀ SHOP -->
                                                            <span class="badge-returning-wait"
                                                                title="Đơn hàng đang trong quá trình chuyển hoàn về shop">
                                                                <i class="bi bi-clock-history"></i> Chờ đơn hoàn về
                                                            </span>
                                                        </c:when>

                                                        <c:when test="${order.status == 'returned'}">
                                                            <!-- ĐÃ HOÀN ĐƠN -->
                                                            <span class="badge-returned-done"
                                                                title="Đơn hàng đã hoàn trả thành công về shop">
                                                                <i class="bi bi-arrow-return-left"></i> Đã hoàn đơn
                                                            </span>
                                                            <!-- NÚT ĐÁNH GIÁ PHẢN HỒI CHO ĐƠN HOÀN -->
                                                            <c:forEach var="firstIt" items="${order.orderDetails}"
                                                                varStatus="fStatus">
                                                                <c:if test="${fStatus.first}">
                                                                    <c:set var="firstKey"
                                                                        value="${order.id}_${firstIt.productId}" />
                                                                    <c:choose>
                                                                        <c:when
                                                                            test="${not empty reviewedKeys && reviewedKeys.contains(firstKey)}">
                                                                            <span class="btn-item-reviewed"
                                                                                style="padding: 8px 14px; font-size: 13px;"
                                                                                title="Bạn đã gửi đánh giá cho sản phẩm này">
                                                                                <i class="bi bi-patch-check-fill"></i>
                                                                                Đã đánh giá
                                                                            </span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <button type="button"
                                                                                class="btn-order-action review btn-trigger-review"
                                                                                onclick="openReviewModal(this)"
                                                                                data-product-id="${firstIt.productId}"
                                                                                data-product-name="<c:out value='${firstIt.productName}' />"
                                                                                data-product-image="${firstIt.productImage}"
                                                                                data-order-id="${order.id}"
                                                                                data-order-code="${order.code}">
                                                                                <i class="bi bi-star-fill"></i> Đánh giá
                                                                                sản phẩm
                                                                            </button>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </c:if>
                                                            </c:forEach>
                                                        </c:when>
                                                        <c:when test="${order.status == 'cancelled'}">
                                                            <div
                                                                style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                                                <span
                                                                    style="display:inline-flex; align-items:center; gap:6px; font-size:12.5px; font-weight:700; color:#dc2626; background:#fef2f2; padding:7px 14px; border-radius:8px; border:1.5px solid #fecaca;">
                                                                    <i class="bi bi-x-octagon-fill"></i>
                                                                    <c:out
                                                                        value="${not empty order.returnReason ? order.returnReason : 'Đơn hàng đã được Quản trị viên hủy'}" />
                                                                </span>
                                                                <button type="button" class="btn-order-action info"
                                                                    onclick="window.openCustomerChat('Xin chào Shop, em muốn hỏi về đơn hàng #${order.code} vừa bị hủy: ')"
                                                                    style="background: #f0fdf4; border: 1.5px solid #86efac; color: #15803d; font-weight: 700; padding: 7px 14px; border-radius: 8px; display: inline-flex; align-items: center; gap: 6px; cursor: pointer;"
                                                                    title="Nhắn tin trực tiếp với Shop về đơn hàng đã bị hủy">
                                                                    <i class="bi bi-chat-dots-fill"></i> Nhắn tin hỏi
                                                                    Shop
                                                                </button>
                                                            </div>
                                                            <c:if
                                                                test="${not empty order.paymentMethod && order.paymentMethod != 'COD'}">
                                                                <c:choose>
                                                                    <c:when
                                                                        test="${fn:containsIgnoreCase(order.paymentMethod, 'momo') || fn:containsIgnoreCase(order.paymentMethod, 'wallet') || fn:containsIgnoreCase(order.paymentMethod, 'ví') || fn:containsIgnoreCase(order.paymentMethod, 'vi')}">
                                                                        <span class="badge-wallet-refund"
                                                                            style="background: #fdf2f8; border: 1.5px solid #fbcfe8; color: #a50064; font-weight: 700; padding: 7px 14px; border-radius: 8px; display: inline-flex; align-items: center; gap: 6px; font-size: 13px;"
                                                                            title="Số tiền đã được hoàn trực tiếp vào Ví MoMo của bạn">
                                                                            <i class="bi bi-wallet2"
                                                                                style="font-size: 15px;"></i> Đã hoàn
                                                                            vào Ví MoMo
                                                                        </span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button"
                                                                            class="btn-order-action warning"
                                                                            onclick="window.openCustomerChat('Dạ em gửi mã QR / STK nhận tiền hoàn đơn #${order.code}: ')"
                                                                            style="background: #fffbeb; border: 1.5px solid #fde047; color: #b45309; font-weight: 700; padding: 7px 14px; border-radius: 8px; display: inline-flex; align-items: center; gap: 6px;"
                                                                            title="Bấm để gửi hình ảnh mã QR hoặc STK cho Admin chuyển lại tiền">
                                                                            <i class="bi bi-qr-code-scan"></i> Gửi mã QR
                                                                            hoàn tiền
                                                                        </button>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </c:if>
                                                        </c:when>
                                                    </c:choose>

                                                    <c:if test="${not empty order.returnBank}">
                                                        <div
                                                            style="width: 100%; margin-top: 10px; margin-bottom: 6px; padding: 10px 14px; background: #fffbeb; border: 1.5px solid #fde68a; border-radius: 10px; font-size: 13px; color: #92400e; text-align: left;">
                                                            <div
                                                                style="font-weight: 700; display: flex; align-items: center; gap: 6px; margin-bottom: 3px;">
                                                                <i class="bi bi-bank2" style="color: #d97706;"></i> Tài
                                                                khoản nhận tiền hoàn:
                                                            </div>
                                                            <div>Ngân hàng: <strong>${order.returnBank}</strong> | STK:
                                                                <strong>${order.returnAccountNumber}</strong>
                                                                (${order.returnAccountName})
                                                            </div>
                                                            <div
                                                                style="margin-top: 3px; font-size: 12px; color: #b45309;">
                                                                <i class="bi bi-cash-coin"></i> Tiền hoàn (
                                                                <fmt:formatNumber value="${order.totalAmount}"
                                                                    pattern="#,##0" />đ) sẽ chuyển về số tài khoản này
                                                                khi shop xác nhận nhận hàng.
                                                            </div>
                                                        </div>
                                                    </c:if>

                                                    <!-- NÚT BẢN ĐỒ LỘ TRÌNH VẬN CHUYỂN TRỰC TIẾP -->
                                                    <button type="button"
                                                        class="btn-order-action map btn-trigger-track-map"
                                                        onclick="openOrderTrackingMapModal(this)" data-id="${order.id}"
                                                        data-code="${order.code}" data-status="${order.status}"
                                                        data-customer="<c:out value='${order.customerName}'/>"
                                                        data-phone="<c:out value='${order.customerPhone}'/>"
                                                        data-address="<c:out value='${order.shippingAddress}'/>"
                                                        data-payment="${order.paymentMethod}"
                                                        data-date="<fmt:formatDate value='${order.createdAt}' pattern='dd/MM/yyyy HH:mm'/>"
                                                        data-total="<fmt:formatNumber value='${order.totalAmount}' pattern='#,##0'/>đ"
                                                        title="Xem bản đồ lộ trình di chuyển của đơn hàng">
                                                        <i class="bi bi-geo-alt-fill"></i> Bản đồ lộ trình
                                                    </button>

                                                    <button type="button"
                                                                            class="btn-order-action invoice btn-customer-export-invoice"
                                                                            onclick="customerExportInvoice(this)"
                                                                            data-id="${order.id}"
                                                                            data-code="${order.code}"
                                                                            data-customer="<c:out value='${order.customerName}'/>"
                                                                            data-email="<c:out value='${order.customerEmail}'/>"
                                                                            data-phone="<c:out value='${order.customerPhone}'/>"
                                                                            data-address="<c:out value='${order.shippingAddress}'/>"
                                                                            data-payment="${order.paymentMethod}"
                                                                            data-total="<fmt:formatNumber value='${order.totalAmount}' pattern='#,##0'/>đ"
                                                                            data-raw-total="${order.totalAmount}"
                                                                            data-discount="<fmt:formatNumber value='${order.discountAmount}' pattern='#,##0'/>đ"
                                                                            data-date="<fmt:formatDate value='${order.createdAt}' pattern='dd/MM/yyyy HH:mm'/>"
                                                                            data-status="${order.status}"
                                                                            title="Xuất hóa đơn đơn hàng ra ảnh (PNG)">
                                                                            <i class="bi bi-file-earmark-image"></i>
                                                                            Xuất ảnh hóa đơn
                                                                        </button>

                                                                        <a href="${pageContext.request.contextPath}/products"
                                                                            class="btn-order-action secondary">
                                                                            <i class="bi bi-bag-plus-fill"></i> Mua tiếp
                                                                        </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </c:when>

                            <c:otherwise>
                                <!-- EMPTY STATE -->
                                <div class="orders-empty-state">
                                    <div class="empty-state-icon">
                                        <i class="bi bi-bag-x"></i>
                                    </div>
                                    <h3>Bạn chưa có đơn hàng nào</h3>
                                    <p>Khám phá ngay hàng ngàn sản phẩm thời trang chất lượng tại ShopDuck.</p>
                                    <a href="${pageContext.request.contextPath}/products" class="btn-start-shopping">
                                        <i class="bi bi-shop"></i> Khám phá sản phẩm ngay
                                    </a>
                                </div>
                            </c:otherwise>
                        </c:choose>

                    </main>

                    <!-- ==================================================
     MODAL 1: ĐỔI THÔNG TIN NHẬN HÀNG & PHƯƠNG THỨC THANH TOÁN
================================================== -->
                    <div class="shopduck-modal-overlay" id="editInfoModal" style="display: none;"
                        onclick="if(event.target === this) closeAllModals()">
                        <div class="shopduck-modal-card">
                            <div class="shopduck-modal-header">
                                <h3><i class="bi bi-pencil-square"></i> Đổi thông tin thanh toán & nhận hàng</h3>
                                <button type="button" class="btn-close-modal"
                                    onclick="closeAllModals()">&times;</button>
                            </div>
                            <form id="editInfoForm">
                                <div class="shopduck-modal-body">
                                    <input type="hidden" id="editOrderId" name="orderId">

                                    <div class="modal-tip-box">
                                        <i class="bi bi-info-circle-fill"></i>
                                        <div>Đơn hàng đang <strong>Chờ xác nhận</strong>, bạn có thể thay đổi số điện
                                            thoại, địa chỉ nhận hàng và phương thức thanh toán.</div>
                                    </div>

                                    <div class="modal-form-group">
                                        <label>Mã đơn hàng</label>
                                        <input type="text" id="editOrderCode" readonly
                                            style="background:#f1f5f9; font-weight:700;">
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="editFullName">Họ và tên người nhận <span
                                                style="color:#ef4444">*</span></label>
                                        <input type="text" id="editFullName" name="fullName"
                                            placeholder="Ví dụ: Mai Thành Công" required>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="editPhone">Số điện thoại người nhận <span
                                                style="color:#ef4444">*</span></label>
                                        <input type="tel" id="editPhone" name="phone" placeholder="Ví dụ: 0987654321"
                                            required>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="editAddress">Địa chỉ giao hàng chi tiết <span
                                                style="color:#ef4444">*</span></label>
                                        <textarea id="editAddress" name="address" rows="3"
                                            placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/thành phố"
                                            required></textarea>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="editPaymentMethod">Phương thức thanh toán <span
                                                style="color:#ef4444">*</span></label>
                                        <select id="editPaymentMethod" name="paymentMethod" required>
                                            <option value="COD">Thanh toán khi nhận hàng (COD)</option>
                                            <option value="BANK">Chuyển khoản VietQR (Ngân hàng)</option>
                                            <option value="MOMO">Ví điện tử MoMo</option>
                                            <option value="ZALOPAY">Ví điện tử ZaloPay</option>
                                            <option value="VNPAY">Cổng VNPAY</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="shopduck-modal-footer">
                                    <button type="button" class="btn-modal-action btn-secondary"
                                        onclick="closeAllModals()">Đóng</button>
                                    <button type="submit" class="btn-modal-action btn-primary" id="btnSubmitEditInfo">
                                        <i class="bi bi-check2"></i> Lưu thay đổi
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- ==================================================
     MODAL 2: XÁC NHẬN HỦY ĐƠN HÀNG
================================================== -->
                    <div class="shopduck-modal-overlay" id="cancelOrderModal" style="display: none;"
                        onclick="if(event.target === this) closeAllModals()">
                        <div class="shopduck-modal-card">
                            <div class="shopduck-modal-header">
                                <h3 style="color:#dc2626;"><i class="bi bi-exclamation-triangle-fill"></i> Xác nhận hủy
                                    đơn hàng</h3>
                                <button type="button" class="btn-close-modal"
                                    onclick="closeAllModals()">&times;</button>
                            </div>
                            <form id="cancelOrderForm">
                                <div class="shopduck-modal-body">
                                    <input type="hidden" id="cancelOrderId" name="orderId">

                                    <p style="font-size:14px; color:#475569; margin-bottom:16px;">
                                        Bạn có chắc chắn muốn hủy đơn hàng <strong id="cancelOrderCodeText"
                                            style="color:#0f172a;"></strong> không?
                                    </p>

                                    <div class="modal-tip-box"
                                        style="background:#fee2e2; border-color:#fecaca; color:#b91c1c;">
                                        <i class="bi bi-shield-exclamation"></i>
                                        <div>Sau khi hủy đơn thành công, các sản phẩm trong đơn sẽ được tự động hoàn lại
                                            số lượng tồn kho.</div>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="cancelReason">Lý do hủy đơn</label>
                                        <select id="cancelReason" name="reason">
                                            <option value="Tôi muốn thay đổi địa chỉ hoặc số điện thoại">Tôi muốn thay
                                                đổi địa chỉ hoặc số điện thoại</option>
                                            <option value="Tôi muốn thay đổi sản phẩm / kích cỡ">Tôi muốn thay đổi sản
                                                phẩm / kích cỡ</option>
                                            <option value="Tôi tìm thấy sản phẩm giá tốt hơn ở nơi khác">Tôi tìm thấy
                                                sản phẩm giá tốt hơn ở nơi khác</option>
                                            <option value="Thời gian giao hàng lâu hơn dự kiến">Thời gian giao hàng lâu
                                                hơn dự kiến</option>
                                            <option value="Tôi đổi ý, không muốn mua nữa">Tôi đổi ý, không muốn mua nữa
                                            </option>
                                            <option value="Khác">Lý do khác</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="shopduck-modal-footer">
                                    <button type="button" class="btn-modal-action btn-secondary"
                                        onclick="closeAllModals()">Giữ lại đơn</button>
                                    <button type="submit" class="btn-modal-action btn-danger" id="btnSubmitCancel">
                                        <i class="bi bi-trash3"></i> Xác nhận hủy
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- ==================================================
     MODAL: THÔNG BÁO TỰ ĐỘNG TỪ ADMIN KHI HỦY ĐƠN MÃ QR
================================================== -->
                    <div class="shopduck-modal-overlay" id="adminAutoRefundNoticeModal"
                        style="display: none; z-index: 99999;"
                        onclick="if(event.target === this) closeAdminQrRefundModal()">
                        <div class="shopduck-modal-card"
                            style="max-width: 540px; border-radius: 20px; overflow: hidden; border: 2px solid #fde047; box-shadow: 0 25px 60px rgba(0,0,0,0.35);">
                            <div class="shopduck-modal-header"
                                style="background: linear-gradient(135deg, #14120f 0%, #292524 100%); color: #fef08a; padding: 18px 24px; border-bottom: 2px solid #eab308; display: flex; align-items: center; justify-content: space-between;">
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <div
                                        style="width: 44px; height: 44px; border-radius: 50%; background: #eab308; color: #14120f; display: flex; align-items: center; justify-content: center; font-size: 22px; font-weight: 800; position: relative; box-shadow: 0 4px 12px rgba(234, 179, 8, 0.4);">
                                        <i class="bi bi-headset"></i>
                                        <span
                                            style="position: absolute; bottom: 0; right: 0; width: 12px; height: 12px; background: #22c55e; border: 2px solid #14120f; border-radius: 50%;"></span>
                                    </div>
                                    <div>
                                        <h3
                                            style="margin: 0; font-size: 16.5px; font-weight: 800; color: #fef08a; display: flex; align-items: center; gap: 6px;">
                                            Thông Báo Tự Động Từ Admin <span
                                                style="font-size: 11px; background: rgba(234,179,8,0.2); border: 1px solid #eab308; color: #fde047; padding: 2px 7px; border-radius: 12px;">ShopDuck
                                                Support</span>
                                        </h3>
                                        <div style="font-size: 12px; color: #94a3b8; margin-top: 2px;">
                                            Yêu cầu hoàn tiền đơn hàng <strong id="adminNoticeOrderCode"
                                                style="color: #67e8f9; font-family: monospace;"></strong>
                                        </div>
                                    </div>
                                </div>
                                <button type="button" class="btn-close-modal" onclick="closeAdminQrRefundModal()"
                                    style="color: #cbd5e1; font-size: 24px; background: transparent; border: none; cursor: pointer;">&times;</button>
                            </div>

                            <div class="shopduck-modal-body" style="padding: 22px 24px; background: #fafaf9;">
                                <!-- Tin nhắn dạng Chat Bubble sang trọng từ Admin -->
                                <div
                                    style="background: #ffffff; border: 1.5px solid #e2e8f0; border-radius: 16px; padding: 18px 20px; box-shadow: 0 4px 15px rgba(0,0,0,0.04); position: relative;">
                                    <div
                                        style="display: flex; align-items: center; gap: 8px; margin-bottom: 12px; border-bottom: 1px dashed #e2e8f0; padding-bottom: 10px;">
                                        <span
                                            style="font-size: 13px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 6px;">
                                            <i class="bi bi-patch-check-fill" style="color: #0284c7;"></i> Quản trị viên
                                            ShopDuck
                                        </span>
                                        <span style="font-size: 11px; color: #64748b; margin-left: auto;">Vừa
                                            xong</span>
                                    </div>

                                    <div id="adminNoticeText"
                                        style="font-size: 14px; line-height: 1.65; color: #1e293b; font-weight: 500;">
                                        <!-- Nội dung tự động điền -->
                                    </div>
                                </div>

                                <!-- Box hướng dẫn thao tác nhanh -->
                                <div
                                    style="margin-top: 16px; background: #fffbeb; border: 1px solid #fde68a; border-radius: 12px; padding: 12px 16px; display: flex; align-items: flex-start; gap: 10px;">
                                    <i class="bi bi-qr-code"
                                        style="font-size: 26px; color: #d97706; flex-shrink: 0; margin-top: 2px;"></i>
                                    <div style="font-size: 12.5px; color: #92400e; line-height: 1.55;">
                                        <strong>Cách gửi thông tin hoàn tiền:</strong> Bấm nút <strong>"Gửi mã QR cho
                                            Admin ngay"</strong> bên dưới để mở khung chat trực tiếp với Admin, sau đó
                                        gửi ảnh chụp mã QR hoặc gõ Số tài khoản ngân hàng của bạn nhé!
                                    </div>
                                </div>
                            </div>

                            <div class="shopduck-modal-footer"
                                style="padding: 16px 24px; background: #ffffff; border-top: 1px solid #e7e5e4; display: flex; gap: 12px; justify-content: flex-end;">
                                <button type="button" class="btn-modal-action btn-secondary"
                                    onclick="closeAdminQrRefundModal()"
                                    style="font-size: 13.5px; padding: 10px 18px; border-radius: 10px;">
                                    Để sau / Đã hiểu
                                </button>
                                <button type="button" class="btn-modal-action" id="btnAdminModalSendQr"
                                    onclick="openChatToSendQr()"
                                    style="font-size: 13.5px; padding: 10px 22px; border-radius: 10px; background: linear-gradient(135deg, #14120f 0%, #292524 100%); color: #ffc93c; border: 1.5px solid #ffc93c; font-weight: 700; display: flex; align-items: center; gap: 8px; box-shadow: 0 4px 15px rgba(255, 201, 60, 0.25); cursor: pointer;">
                                    <i class="bi bi-chat-dots-fill"></i> Gửi mã QR cho Admin ngay
                                </button>
                            </div>
                        </div>
                    </div>

                    <!-- ==================================================
     MODAL 3: YÊU CẦU HOÀN ĐƠN / TRẢ HÀNG
================================================== -->
                    <div class="shopduck-modal-overlay" id="returnOrderModal" style="display: none;"
                        onclick="if(event.target === this) closeAllModals()">
                        <div class="shopduck-modal-card">
                            <div class="shopduck-modal-header">
                                <h3 style="color:#d97706;"><i class="bi bi-arrow-counterclockwise"></i> Yêu cầu hoàn đơn
                                    / Trả hàng</h3>
                                <button type="button" class="btn-close-modal"
                                    onclick="closeAllModals()">&times;</button>
                            </div>
                            <form id="returnOrderForm">
                                <div class="shopduck-modal-body">
                                    <input type="hidden" id="returnOrderId" name="orderId">

                                    <p style="font-size:14px; color:#475569; margin-bottom:16px;">
                                        Yêu cầu hoàn trả cho đơn hàng <strong id="returnOrderCodeText"
                                            style="color:#0f172a;"></strong> (Đã hoàn thành).
                                    </p>

                                    <div class="modal-tip-box"
                                        style="background:#fffbeb; border-color:#fde68a; color:#b45309;">
                                        <i class="bi bi-info-circle-fill"></i>
                                        <div>Sau khi gửi yêu cầu, đơn hàng chuyển sang trạng thái <strong>"Chờ đơn hoàn
                                                về"</strong>. Khi shop nhận được hàng hoàn về, tiền sẽ được tự động
                                            chuyển về số tài khoản ngân hàng bạn nhập dưới đây.</div>
                                    </div>

                                    <!-- KHỐI NHẬP THÔNG TIN NGÂN HÀNG ĐỂ TIỀN CHUYỂN VỀ -->
                                    <div
                                        style="background:#f8fafc; border:1.5px solid #cbd5e1; border-radius:10px; padding:16px; margin-bottom:16px; text-align:left;">
                                        <div
                                            style="font-weight:700; font-size:14px; color:#1e293b; margin-bottom:10px; display:flex; align-items:center; gap:8px;">
                                            <i class="bi bi-bank2" style="color:#2563eb;"></i> Thông tin tài khoản ngân
                                            hàng nhận tiền hoàn
                                        </div>

                                        <div
                                            style="font-size:13px; color:#1e3a8a; margin-bottom:12px; background:#eff6ff; padding:8px 12px; border-radius:6px; border:1px solid #bfdbfe;">
                                            Số tiền hoàn về tài khoản: <strong id="returnOrderAmountText"
                                                style="color:#ef4444; font-size:15px;"></strong>
                                        </div>

                                        <div class="modal-form-group" style="margin-bottom:12px;">
                                            <label for="returnBankName">Ngân hàng thụ hưởng <span
                                                    style="color:#ef4444">*</span></label>
                                            <select id="returnBankName" name="bankName" required
                                                style="width:100%; padding:10px; border-radius:8px; border:1px solid #cbd5e1; font-size:14px;">
                                                <option value="MB Bank (Ngân hàng Quân Đội)" selected>MB Bank (Ngân hàng
                                                    Quân Đội)</option>
                                                <option value="Vietcombank (VCB)">Vietcombank (VCB)</option>
                                                <option value="Techcombank (TCB)">Techcombank (TCB)</option>
                                                <option value="VietinBank (CTG)">VietinBank (CTG)</option>
                                                <option value="BIDV">BIDV (Đầu tư & Phát triển)</option>
                                                <option value="Agribank">Agribank (Nông nghiệp)</option>
                                                <option value="VPBank">VPBank (Việt Nam Thịnh Vượng)</option>
                                                <option value="ACB">ACB (Á Châu)</option>
                                                <option value="TPBank">TPBank (Tiên Phong)</option>
                                                <option value="Sacombank">Sacombank</option>
                                                <option value="VIB">VIB (Quốc tế)</option>
                                                <option value="HDBank">HDBank</option>
                                                <option value="MSB">MSB (Hàng Hải)</option>
                                                <option value="OCB">OCB (Phương Đông)</option>
                                                <option value="SHB">SHB (Sài Gòn - Hà Nội)</option>
                                                <option value="Cake by VPBank">Cake by VPBank</option>
                                                <option value="Timo">Timo</option>
                                                <option value="Khác">Ngân hàng khác</option>
                                            </select>
                                        </div>

                                        <div class="modal-form-group" style="margin-bottom:12px;">
                                            <label for="returnAccountNumber">Số tài khoản ngân hàng <span
                                                    style="color:#ef4444">*</span></label>
                                            <input type="text" id="returnAccountNumber" name="accountNumber"
                                                placeholder="Ví dụ: 40020720059999" required
                                                style="width:100%; padding:10px; border-radius:8px; border:1px solid #cbd5e1; font-size:14px; font-weight:600;">
                                        </div>

                                        <div class="modal-form-group" style="margin-bottom:0;">
                                            <label for="returnAccountName">Tên chủ tài khoản (In hoa không dấu) <span
                                                    style="color:#ef4444">*</span></label>
                                            <input type="text" id="returnAccountName" name="accountName"
                                                placeholder="Ví dụ: MAI THANH CONG" required
                                                style="width:100%; padding:10px; border-radius:8px; border:1px solid #cbd5e1; font-size:14px; font-weight:700; text-transform:uppercase;">
                                        </div>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="returnReasonSelect">Lý do hoàn đơn / trả hàng <span
                                                style="color:#ef4444">*</span></label>
                                        <select id="returnReasonSelect" name="reason" required>
                                            <option value="Sản phẩm bị lỗi kỹ thuật, rách, bung chỉ">Sản phẩm bị lỗi kỹ
                                                thuật, rách, bung chỉ</option>
                                            <option value="Giao sai mẫu mã, sai màu sắc hoặc sai size">Giao sai mẫu mã,
                                                sai màu sắc hoặc sai size</option>
                                            <option value="Sản phẩm không đúng như mô tả / hình ảnh">Sản phẩm không đúng
                                                như mô tả / hình ảnh</option>
                                            <option value="Giao thiếu số lượng / thiếu phụ kiện kèm theo">Giao thiếu số
                                                lượng / thiếu phụ kiện kèm theo</option>
                                            <option value="Mặc không vừa size, muốn đổi trả">Mặc không vừa size, muốn
                                                đổi trả</option>
                                            <option value="Khác">Lý do khác</option>
                                        </select>
                                    </div>

                                    <div class="modal-form-group">
                                        <label for="returnNote">Ghi chú chi tiết (nếu có)</label>
                                        <textarea id="returnNote" name="note" rows="2"
                                            placeholder="Mô tả cụ thể tình trạng sản phẩm..."></textarea>
                                    </div>
                                </div>
                                <div class="shopduck-modal-footer">
                                    <button type="button" class="btn-modal-action btn-secondary"
                                        onclick="closeAllModals()">Đóng</button>
                                    <button type="submit" class="btn-modal-action btn-warning" id="btnSubmitReturn">
                                        <i class="bi bi-arrow-return-left"></i> Gửi yêu cầu hoàn đơn
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- ==================================================
     MODAL ĐÁNH GIÁ SẢN PHẨM (KÈM CHỌN ẢNH THỰC TẾ)
================================================== -->
                    <div class="shopduck-modal-overlay" id="reviewOrderModal" style="display: none;"
                        onclick="if(event.target === this) closeAllModals()">
                        <div class="shopduck-modal-card" style="max-width: 520px;">
                            <div class="shopduck-modal-header">
                                <h3 style="color:#d97706;"><i class="bi bi-star-fill"></i> Đánh giá sản phẩm</h3>
                                <button type="button" class="btn-close-modal"
                                    onclick="closeAllModals()">&times;</button>
                            </div>
                            <form id="reviewOrderForm" enctype="multipart/form-data">
                                <div class="shopduck-modal-body">
                                    <input type="hidden" id="modalReviewProductId" name="productId">
                                    <input type="hidden" id="modalReviewOrderId" name="orderId">
                                    <input type="hidden" id="modalReviewRating" name="rating" value="5">

                                    <!-- THÔNG TIN SẢN PHẨM -->
                                    <div class="review-modal-prod-info">
                                        <img id="modalReviewProductImg" src="" alt="Sản phẩm"
                                            class="review-modal-prod-img"
                                            onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                        <div class="review-modal-prod-details">
                                            <div id="modalReviewProductName" class="review-modal-prod-name"></div>
                                            <span id="modalReviewOrderCodeTag" class="review-modal-order-tag"></span>
                                        </div>
                                    </div>

                                    <!-- CHỌN SỐ SAO -->
                                    <div class="review-star-rating-box">
                                        <div style="font-size: 13px; font-weight: 700; color: #475569;">Chất lượng sản
                                            phẩm:</div>
                                        <div class="review-star-stars" id="modalReviewStars">
                                            <i class="bi bi-star-fill review-star-item active" data-rating="1"></i>
                                            <i class="bi bi-star-fill review-star-item active" data-rating="2"></i>
                                            <i class="bi bi-star-fill review-star-item active" data-rating="3"></i>
                                            <i class="bi bi-star-fill review-star-item active" data-rating="4"></i>
                                            <i class="bi bi-star-fill review-star-item active" data-rating="5"></i>
                                        </div>
                                        <div class="review-sentiment-label" id="modalReviewSentiment">Tuyệt vời - Rất
                                            hài lòng! 🤩</div>
                                    </div>

                                    <!-- BÌNH LUẬN / NHẬN XÉT -->
                                    <div class="modal-form-group" style="margin-bottom: 16px;">
                                        <label for="modalReviewComment">Chia sẻ trải nghiệm nhận hàng & sử dụng: <span
                                                style="color:#ef4444">*</span></label>
                                        <textarea id="modalReviewComment" name="comment" rows="4" required
                                            placeholder="Hãy chia sẻ cảm nhận thực tế: chất liệu vải, độ vừa vặn theo size, đóng gói và thời gian giao hàng... (tối thiểu 5 ký tự)"></textarea>
                                    </div>

                                    <!-- CHỌN ẢNH TẢI LÊN -->
                                    <div class="modal-form-group" style="margin-bottom: 0;">
                                        <label style="display:flex; justify-content:space-between; align-items:center;">
                                            <span><i class="bi bi-camera-fill" style="color: #f59e0b;"></i> Thêm ảnh
                                                thực tế khi nhận hàng:</span>
                                            <span style="font-size: 11.5px; color: #64748b; font-weight: normal;">(Tùy
                                                chọn)</span>
                                        </label>
                                        <input type="file" id="modalReviewImageInput" name="reviewImage"
                                            accept="image/*" style="display: none;"
                                            onchange="handleModalReviewImageChange(this)">

                                        <div class="review-image-upload-zone" id="modalReviewUploadZone"
                                            onclick="document.getElementById('modalReviewImageInput').click()">
                                            <i class="bi bi-cloud-arrow-up-fill review-upload-icon"></i>
                                            <div class="review-upload-text">Nhấn để tải ảnh hoặc chụp ảnh sản phẩm thực
                                                tế</div>
                                            <div class="review-upload-subtext">Hỗ trợ JPG, PNG, WEBP (Tối đa 10MB)</div>
                                        </div>

                                        <div id="modalReviewImagePreviewBox" style="display: none; text-align: center;">
                                            <div class="review-image-preview-card">
                                                <img id="modalReviewPreviewImg" src="" alt="Ảnh đánh giá">
                                                <button type="button" class="btn-remove-review-img"
                                                    onclick="removeModalReviewImage()"
                                                    title="Xóa ảnh này">&times;</button>
                                            </div>
                                            <div
                                                style="font-size: 12px; color: #059669; font-weight: 600; margin-top: 5px;">
                                                <i class="bi bi-check-circle-fill"></i> Đã chọn ảnh thực tế
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="shopduck-modal-footer">
                                    <button type="button" class="btn-modal-action btn-secondary"
                                        onclick="closeAllModals()">Hủy bỏ</button>
                                    <button type="submit" class="btn-modal-action btn-warning" id="btnSubmitReview"
                                        style="background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%); border-color: #d97706; color: #fff;">
                                        <i class="bi bi-send-fill"></i> Gửi đánh giá
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- ==================================================
     MODAL 5: BẢN ĐỒ LỘ TRÌNH VẬN CHUYỂN TRỰC TIẾP (LEAFLET MAP)
================================================== -->
                    <div class="shopduck-modal-overlay" id="orderTrackingMapModal" style="display: none;"
                        onclick="if(event.target === this) closeAllModals()">
                        <div class="track-map-modal-card">
                            <div class="track-map-header">
                                <h3>
                                    <i class="bi bi-geo-alt-fill" style="color:#38bdf8;"></i>
                                    Bản Đồ Lộ Trình Vận Chuyển Đơn Hàng <span id="mapModalOrderCodeTag"
                                        style="color:#fbbf24; font-family:monospace; margin-left:6px;"></span>
                                </h3>
                                <button type="button" class="btn-close-map-modal"
                                    onclick="closeAllModals()">&times;</button>
                            </div>

                            <div class="track-map-body">
                                <!-- INFO RIBBON -->
                                <div class="track-info-ribbon">
                                    <div class="track-ribbon-card">
                                        <div class="track-ribbon-icon blue"><i class="bi bi-truck"></i></div>
                                        <div class="track-ribbon-meta">
                                            <span>Đơn vị giao vận</span>
                                            <strong id="mapModalCarrier">ShopDuck Express (24h)</strong>
                                        </div>
                                    </div>
                                    <div class="track-ribbon-card">
                                        <div class="track-ribbon-icon green"><i class="bi bi-person-badge-fill"></i>
                                        </div>
                                        <div class="track-ribbon-meta">
                                            <span>Bưu tá phụ trách</span>
                                            <strong id="mapModalShipperName">Nguyễn Văn Dũng</strong>
                                        </div>
                                    </div>
                                    <div class="track-ribbon-card">
                                        <div class="track-ribbon-icon amber"><i class="bi bi-clock-history"></i></div>
                                        <div class="track-ribbon-meta">
                                            <span>Dự kiến giao (ETA)</span>
                                            <strong id="mapModalETA">Hôm nay (30 - 45 phút)</strong>
                                        </div>
                                    </div>
                                    <div class="track-ribbon-card">
                                        <div class="track-ribbon-icon purple"><i class="bi bi-signpost-split-fill"></i>
                                        </div>
                                        <div class="track-ribbon-meta">
                                            <span>Khoảng cách di chuyển</span>
                                            <strong id="mapModalDistance">~ 8.5 km</strong>
                                        </div>
                                    </div>
                                </div>

                                <!-- LIVE MAP CANVAS CONTAINER -->
                                <div class="track-map-canvas-wrap">
                                    <div class="map-live-tag">
                                        <span class="live-dot"></span>
                                        <span id="mapModalLiveStatusText">Đang định vị bưu kiện theo thời gian
                                            thực...</span>
                                    </div>
                                    <div id="orderLiveMap"></div>
                                </div>

                                <!-- TIMELINE PROGRESS -->
                                <div class="track-mini-timeline" id="mapModalTimeline">
                                    <div class="mini-step" id="mapStep1">
                                        <div class="mini-step-dot"><i class="bi bi-check2"></i></div>
                                        <div class="mini-step-label">Đã duyệt đơn</div>
                                    </div>
                                    <div class="mini-step" id="mapStep2">
                                        <div class="mini-step-dot"><i class="bi bi-box-seam"></i></div>
                                        <div class="mini-step-label">Đóng gói & Phân loại</div>
                                    </div>
                                    <div class="mini-step" id="mapStep3">
                                        <div class="mini-step-dot"><i class="bi bi-truck"></i></div>
                                        <div class="mini-step-label">Shipper đang giao</div>
                                    </div>
                                    <div class="mini-step" id="mapStep4">
                                        <div class="mini-step-dot"><i class="bi bi-house-check"></i></div>
                                        <div class="mini-step-label">Giao thành công</div>
                                    </div>
                                </div>

                                <!-- FOOTER INFO BOX -->
                                <div
                                    style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 14px 18px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px;">
                                    <div style="font-size: 13px; color: #475569;">
                                        <i class="bi bi-geo-alt-fill" style="color: #ef4444;"></i> Địa chỉ nhận: <strong
                                            id="mapModalDestAddr" style="color:#0f172a;"></strong>
                                    </div>
                                    <div style="display: flex; gap: 10px; align-items: center;">
                                        <a href="tel:0982113668" class="btn-order-action secondary"
                                            style="font-size:12px; padding:6px 12px; text-decoration:none;">
                                            <i class="bi bi-telephone-fill" style="color:#10b981;"></i> Bưu tá:
                                            0982.113.668
                                        </a>
                                        <button type="button" class="btn-order-action secondary"
                                            onclick="closeAllModals()" style="font-size:12px; padding:6px 14px;">
                                            Đóng bản đồ
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- ==================================================
     FOOTER
================================================== -->
                    <jsp:include page="/includes/footer.jsp" />

                    <script src="${pageContext.request.contextPath}/js/header-user.js"></script>
                    <!-- Leaflet JS for Live Shipping Map -->
                    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

                    <!-- SCRIPT XỬ LÝ CÁC THAO TÁC ĐƠN HÀNG TOÀN CỤC -->
                    <script>
                        var globalContextPath = "${pageContext.request.contextPath}";

                        // ĐÓNG TOÀN BỘ MODAL
                        window.closeAllModals = function () {
                            ['editInfoModal', 'cancelOrderModal', 'returnOrderModal', 'reviewOrderModal', 'orderTrackingMapModal', 'adminAutoRefundNoticeModal'].forEach(function (id) {
                                var m = document.getElementById(id);
                                if (m) {
                                    m.style.display = 'none';
                                    m.classList.remove('active');
                                }
                            });
                        };

                        var currentRefundOrderCode = "";
                        window.showAdminQrRefundModal = function (data) {
                            currentRefundOrderCode = data.orderCode || "";
                            var modal = document.getElementById("adminAutoRefundNoticeModal");
                            if (!modal) {
                                alert(data.adminMessage || data.message);
                                window.location.reload();
                                return;
                            }
                            var codeEl = document.getElementById("adminNoticeOrderCode");
                            if (codeEl) codeEl.textContent = "#" + currentRefundOrderCode;

                            var textEl = document.getElementById("adminNoticeText");
                            if (textEl) {
                                textEl.innerHTML = (data.adminMessage || "").replace(/\n/g, "<br>");
                            }

                            modal.style.display = "flex";
                            modal.classList.add("active");
                        };

                        window.closeAdminQrRefundModal = function () {
                            var modal = document.getElementById("adminAutoRefundNoticeModal");
                            if (modal) {
                                modal.style.display = "none";
                                modal.classList.remove("active");
                            }
                            window.location.reload();
                        };

                        window.openChatToSendQr = function () {
                            var modal = document.getElementById("adminAutoRefundNoticeModal");
                            if (modal) {
                                modal.style.display = "none";
                                modal.classList.remove("active");
                            }
                            var promptText = "Dạ em gửi mã QR / STK nhận tiền hoàn đơn #" + currentRefundOrderCode + ": ";
                            if (window.openCustomerChat) {
                                window.openCustomerChat(promptText);
                            } else {
                                var launcher = document.getElementById("chatLauncher");
                                if (launcher) launcher.click();
                            }
                        };

                        // 1. MỞ MODAL ĐỔI THÔNG TIN
                        window.openEditInfoModal = function (btn) {
                            var id = btn.getAttribute("data-id");
                            var code = btn.getAttribute("data-code");
                            var fullname = btn.getAttribute("data-fullname") || "";
                            var phone = btn.getAttribute("data-phone") || "";
                            var address = btn.getAttribute("data-address") || "";
                            var payment = btn.getAttribute("data-payment") || "COD";

                            document.getElementById("editOrderId").value = id;
                            document.getElementById("editOrderCode").value = "#" + code;
                            document.getElementById("editFullName").value = fullname;
                            document.getElementById("editPhone").value = phone;
                            document.getElementById("editAddress").value = address;
                            document.getElementById("editPaymentMethod").value = payment;

                            var modal = document.getElementById("editInfoModal");
                            if (modal) {
                                modal.style.display = "flex";
                                modal.classList.add("active");
                            }
                        };

                        // 2. MỞ MODAL HỦY ĐƠN
                        window.openCancelOrderModal = function (btn) {
                            var id = btn.getAttribute("data-id");
                            var code = btn.getAttribute("data-code");

                            document.getElementById("cancelOrderId").value = id;
                            document.getElementById("cancelOrderCodeText").textContent = "#" + code;

                            var modal = document.getElementById("cancelOrderModal");
                            if (modal) {
                                modal.style.display = "flex";
                                modal.classList.add("active");
                            }
                        };

                        // 3. MỞ MODAL HOÀN ĐƠN
                        window.openReturnOrderModal = function (btn) {
                            var id = btn.getAttribute("data-id");
                            var code = btn.getAttribute("data-code");
                            var total = btn.getAttribute("data-total") || "";
                            var name = btn.getAttribute("data-name") || "";

                            document.getElementById("returnOrderId").value = id;
                            document.getElementById("returnOrderCodeText").textContent = "#" + code;
                            var amtEl = document.getElementById("returnOrderAmountText");
                            if (amtEl) amtEl.textContent = total;
                            var nameEl = document.getElementById("returnAccountName");
                            if (nameEl && !nameEl.value) nameEl.value = name.toUpperCase();

                            var modal = document.getElementById("returnOrderModal");
                            if (modal) {
                                modal.style.display = "flex";
                                modal.classList.add("active");
                            }
                        };

                        // 3.5. XỬ LÝ CLICK ĐÁNH GIÁ SẢN PHẨM TRỰC TIẾP
                        window.handleItemReviewClick = function (btn, orderStatus, orderId, orderCode) {
                            if (orderStatus === 'shipping') {
                                var cleanCode = (orderCode || "").replace(/^#/, '');
                                if (confirm("Đơn hàng #" + cleanCode + " đang được vận chuyển. Bạn xác nhận ĐÃ NHẬN ĐƯỢC HÀNG để tiến hành đánh giá sản phẩm nhé?")) {
                                    var params = new URLSearchParams();
                                    params.append("action", "confirm_received");
                                    params.append("orderId", orderId);

                                    fetch(globalContextPath + "/customer/orders", {
                                        method: "POST",
                                        headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                                        body: params.toString()
                                    })
                                        .then(function (res) { return res.json(); })
                                        .then(function (data) {
                                            openReviewModal(btn);
                                        })
                                        .catch(function () {
                                            openReviewModal(btn);
                                        });
                                    return;
                                } else {
                                    return;
                                }
                            }
                            openReviewModal(btn);
                        };

                        // 3.6. XÁC NHẬN ĐÃ NHẬN ĐƯỢC HÀNG
                        window.confirmReceivedOrder = function (orderId, orderCode, btn) {
                            var cleanCode = (orderCode || "").replace(/^#/, '');
                            if (!confirm("Bạn xác nhận đã nhận được kiện hàng cho đơn #" + cleanCode + " và hài lòng với sản phẩm?")) {
                                return;
                            }

                            if (btn) {
                                btn.disabled = true;
                                btn.innerHTML = '<i class="bi bi-hourglass-split"></i> Đang xác nhận...';
                            }

                            var params = new URLSearchParams();
                            params.append("action", "confirm_received");
                            params.append("orderId", orderId);

                            fetch(globalContextPath + "/customer/orders", {
                                method: "POST",
                                headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                                body: params.toString()
                            })
                                .then(function (res) { return res.json(); })
                                .then(function (data) {
                                    if (data.success) {
                                        alert(data.message);
                                        window.location.reload();
                                    } else {
                                        alert(data.message || "Không thể xác nhận nhận hàng!");
                                        if (btn) {
                                            btn.disabled = false;
                                            btn.innerHTML = '<i class="bi bi-check2-circle"></i> Đã nhận được hàng';
                                        }
                                    }
                                })
                                .catch(function (err) {
                                    console.error(err);
                                    alert("Lỗi kết nối máy chủ!");
                                    if (btn) {
                                        btn.disabled = false;
                                        btn.innerHTML = '<i class="bi bi-check2-circle"></i> Đã nhận được hàng';
                                    }
                                });
                        };

                        // 4. MỞ MODAL ĐÁNH GIÁ SẢN PHẨM
                        window.openReviewModal = function (btn) {
                            var productId = btn.getAttribute("data-product-id");
                            var productName = btn.getAttribute("data-product-name") || "Sản phẩm";
                            var productImage = btn.getAttribute("data-product-image") || "";
                            var orderId = btn.getAttribute("data-order-id") || "";
                            var orderCode = btn.getAttribute("data-order-code") || "";

                            document.getElementById("modalReviewProductId").value = productId;
                            document.getElementById("modalReviewOrderId").value = orderId;
                            document.getElementById("modalReviewProductName").textContent = productName;
                            document.getElementById("modalReviewOrderCodeTag").textContent = "Đơn hàng #" + orderCode.replace(/^#/, '');

                            var imgEl = document.getElementById("modalReviewProductImg");
                            if (productImage) {
                                imgEl.src = globalContextPath + "/images/" + productImage;
                            } else {
                                imgEl.src = globalContextPath + "/images/no-image.png";
                            }

                            // Mặc định chọn 5 sao
                            setModalRating(5);

                            // Xóa nội dung cũ
                            document.getElementById("modalReviewComment").value = "";

                            // Reset ảnh đã chọn nếu có
                            removeModalReviewImage();

                            var modal = document.getElementById("reviewOrderModal");
                            if (modal) {
                                modal.style.display = "flex";
                                modal.classList.add("active");
                            }
                        };

                        var reviewSentiments = {
                            1: "Rất không hài lòng 😞",
                            2: "Chưa hài lòng 🙁",
                            3: "Bình thường 😐",
                            4: "Hài lòng 😊",
                            5: "Tuyệt vời - Rất hài lòng! 🤩"
                        };

                        window.setModalRating = function (val) {
                            val = parseInt(val) || 5;
                            document.getElementById("modalReviewRating").value = val;
                            var stars = document.querySelectorAll("#modalReviewStars .review-star-item");
                            stars.forEach(function (star) {
                                var r = parseInt(star.getAttribute("data-rating"));
                                if (r <= val) {
                                    star.className = "bi bi-star-fill review-star-item active";
                                } else {
                                    star.className = "bi bi-star review-star-item";
                                }
                            });
                            var labelEl = document.getElementById("modalReviewSentiment");
                            if (labelEl) {
                                labelEl.textContent = reviewSentiments[val] || (val + " sao");
                            }
                        };

                        // Khởi tạo hover & click cho các ngôi sao đánh giá
                        document.addEventListener("DOMContentLoaded", function () {
                            var stars = document.querySelectorAll("#modalReviewStars .review-star-item");
                            stars.forEach(function (star) {
                                star.addEventListener("mouseenter", function () {
                                    var r = parseInt(this.getAttribute("data-rating"));
                                    stars.forEach(function (s) {
                                        var sr = parseInt(s.getAttribute("data-rating"));
                                        if (sr <= r) {
                                            s.classList.add("hovered");
                                        } else {
                                            s.classList.remove("hovered");
                                        }
                                    });
                                });
                                star.addEventListener("mouseleave", function () {
                                    stars.forEach(function (s) { s.classList.remove("hovered"); });
                                });
                                star.addEventListener("click", function () {
                                    var r = parseInt(this.getAttribute("data-rating"));
                                    setModalRating(r);
                                });
                            });
                        });

                        // Xử lý chọn ảnh thực tế
                        window.handleModalReviewImageChange = function (input) {
                            if (input.files && input.files[0]) {
                                var file = input.files[0];
                                if (file.size > 10 * 1024 * 1024) {
                                    alert("File ảnh quá lớn! Vui lòng chọn ảnh có dung lượng dưới 10MB.");
                                    input.value = "";
                                    return;
                                }
                                var reader = new FileReader();
                                reader.onload = function (e) {
                                    document.getElementById("modalReviewPreviewImg").src = e.target.result;
                                    document.getElementById("modalReviewUploadZone").style.display = "none";
                                    document.getElementById("modalReviewImagePreviewBox").style.display = "block";
                                };
                                reader.readAsDataURL(file);
                            }
                        };

                        // Xóa ảnh đã chọn
                        window.removeModalReviewImage = function () {
                            var input = document.getElementById("modalReviewImageInput");
                            if (input) input.value = "";
                            var previewImg = document.getElementById("modalReviewPreviewImg");
                            if (previewImg) previewImg.src = "";
                            var previewBox = document.getElementById("modalReviewImagePreviewBox");
                            if (previewBox) previewBox.style.display = "none";
                            var uploadZone = document.getElementById("modalReviewUploadZone");
                            if (uploadZone) uploadZone.style.display = "block";
                        };

                        // BIND CÁC FORM SUBMIT
                        function setupFormSubmits() {
                            // FORM ĐỔI THÔNG TIN
                            var editForm = document.getElementById("editInfoForm");
                            if (editForm) {
                                editForm.addEventListener("submit", function (e) {
                                    e.preventDefault();
                                    var orderId = document.getElementById("editOrderId").value;
                                    var fullName = document.getElementById("editFullName").value.trim();
                                    var phone = document.getElementById("editPhone").value.trim();
                                    var address = document.getElementById("editAddress").value.trim();
                                    var paymentMethod = document.getElementById("editPaymentMethod").value;

                                    var btn = document.getElementById("btnSubmitEditInfo");
                                    btn.disabled = true;
                                    btn.textContent = "Đang lưu...";

                                    var params = new URLSearchParams();
                                    params.append("action", "update_info");
                                    params.append("orderId", orderId);
                                    params.append("fullName", fullName);
                                    params.append("phone", phone);
                                    params.append("address", address);
                                    params.append("paymentMethod", paymentMethod);

                                    fetch(globalContextPath + "/customer/orders", {
                                        method: "POST",
                                        headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                                        body: params.toString()
                                    })
                                        .then(function (res) { return res.json(); })
                                        .then(function (data) {
                                            if (data.success) {
                                                alert(data.message);
                                                closeAllModals();
                                                window.location.reload();
                                            } else {
                                                alert(data.message || "Không thể cập nhật thông tin!");
                                            }
                                        })
                                        .catch(function (err) {
                                            console.error(err);
                                            alert("Lỗi kết nối máy chủ!");
                                        })
                                        .finally(function () {
                                            btn.disabled = false;
                                            btn.innerHTML = '<i class="bi bi-check2"></i> Lưu thay đổi';
                                        });
                                });
                            }

                            // FORM HỦY ĐƠN
                            var cancelForm = document.getElementById("cancelOrderForm");
                            if (cancelForm) {
                                cancelForm.addEventListener("submit", function (e) {
                                    e.preventDefault();
                                    var orderId = document.getElementById("cancelOrderId").value;
                                    var reasonElem = document.getElementById("cancelReason");
                                    var reason = reasonElem ? reasonElem.value : "";
                                    var btn = document.getElementById("btnSubmitCancel");
                                    btn.disabled = true;
                                    btn.textContent = "Đang hủy...";

                                    var params = new URLSearchParams();
                                    params.append("action", "cancel");
                                    params.append("orderId", orderId);
                                    params.append("reason", reason);

                                    fetch(globalContextPath + "/customer/orders", {
                                        method: "POST",
                                        headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                                        body: params.toString()
                                    })
                                        .then(function (res) { return res.json(); })
                                        .then(function (data) {
                                            if (data.success) {
                                                closeAllModals();
                                                if (data.isQrRefund) {
                                                    // HIỆN THÔNG BÁO TỰ ĐỘNG TỪ ADMIN YÊU CẦU MÃ QR HOÀN TIỀN
                                                    showAdminQrRefundModal(data);
                                                } else {
                                                    alert(data.message || "Hủy đơn hàng thành công!");
                                                    window.location.reload();
                                                }
                                            } else {
                                                alert(data.message || "Không thể hủy đơn hàng!");
                                            }
                                        })
                                        .catch(function (err) {
                                            console.error(err);
                                            alert("Lỗi kết nối máy chủ!");
                                        })
                                        .finally(function () {
                                            btn.disabled = false;
                                            btn.innerHTML = '<i class="bi bi-trash3"></i> Xác nhận hủy';
                                        });
                                });
                            }

                            // FORM HOÀN ĐƠN
                            var returnForm = document.getElementById("returnOrderForm");
                            if (returnForm) {
                                returnForm.addEventListener("submit", function (e) {
                                    e.preventDefault();
                                    var orderId = document.getElementById("returnOrderId").value;
                                    var bankName = document.getElementById("returnBankName").value;
                                    var accountNumber = document.getElementById("returnAccountNumber").value.trim();
                                    var accountName = document.getElementById("returnAccountName").value.trim();
                                    var reason = document.getElementById("returnReasonSelect").value;
                                    var note = document.getElementById("returnNote").value.trim();

                                    if (!accountNumber || !accountName) {
                                        alert("Vui lòng nhập số tài khoản và tên chủ tài khoản ngân hàng để nhận tiền hoàn!");
                                        return;
                                    }

                                    var btn = document.getElementById("btnSubmitReturn");
                                    btn.disabled = true;
                                    btn.textContent = "Đang gửi yêu cầu...";

                                    var fullReason = note ? (reason + " (" + note + ")") : reason;

                                    var params = new URLSearchParams();
                                    params.append("action", "return");
                                    params.append("orderId", orderId);
                                    params.append("bankName", bankName);
                                    params.append("accountNumber", accountNumber);
                                    params.append("accountName", accountName);
                                    params.append("reason", fullReason);

                                    fetch(globalContextPath + "/customer/orders", {
                                        method: "POST",
                                        headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
                                        body: params.toString()
                                    })
                                        .then(function (res) { return res.json(); })
                                        .then(function (data) {
                                            if (data.success) {
                                                alert(data.message);
                                                closeAllModals();
                                                window.location.reload();
                                            } else {
                                                alert(data.message || "Không thể gửi yêu cầu hoàn đơn!");
                                            }
                                        })
                                        .catch(function (err) {
                                            console.error(err);
                                            alert("Lỗi kết nối máy chủ!");
                                        })
                                        .finally(function () {
                                            btn.disabled = false;
                                            btn.innerHTML = '<i class="bi bi-arrow-return-left"></i> Gửi yêu cầu hoàn đơn';
                                        });
                                });
                            }

                            // FORM ĐÁNH GIÁ SẢN PHẨM (KÈM ẢNH)
                            var reviewForm = document.getElementById("reviewOrderForm");
                            if (reviewForm) {
                                reviewForm.addEventListener("submit", function (e) {
                                    e.preventDefault();
                                    var productId = document.getElementById("modalReviewProductId").value;
                                    var orderId = document.getElementById("modalReviewOrderId").value;
                                    var rating = document.getElementById("modalReviewRating").value;
                                    var comment = document.getElementById("modalReviewComment").value.trim();

                                    if (!rating || rating < 1 || rating > 5) {
                                        alert("Vui lòng chọn số sao đánh giá!");
                                        return;
                                    }

                                    if (comment.length < 5) {
                                        alert("Vui lòng nhập tối thiểu 5 ký tự chia sẻ trải nghiệm sản phẩm!");
                                        return;
                                    }

                                    var btn = document.getElementById("btnSubmitReview");
                                    btn.disabled = true;
                                    btn.innerHTML = '<i class="bi bi-hourglass-split"></i> Đang gửi đánh giá...';

                                    var formData = new FormData();
                                    formData.append("productId", productId);
                                    if (orderId) formData.append("orderId", orderId);
                                    formData.append("rating", rating);
                                    formData.append("comment", comment);

                                    var imgInput = document.getElementById("modalReviewImageInput");
                                    if (imgInput && imgInput.files && imgInput.files[0]) {
                                        formData.append("reviewImage", imgInput.files[0]);
                                    }

                                    fetch(globalContextPath + "/review", {
                                        method: "POST",
                                        body: formData
                                    })
                                        .then(function (res) { return res.json(); })
                                        .then(function (data) {
                                            if (data.success) {
                                                alert(data.message || "Đánh giá sản phẩm thành công!");
                                                closeAllModals();
                                                window.location.reload();
                                            } else {
                                                alert(data.message || "Không thể gửi đánh giá!");
                                            }
                                        })
                                        .catch(function (err) {
                                            console.error(err);
                                            alert("Lỗi kết nối máy chủ khi gửi đánh giá!");
                                        })
                                        .finally(function () {
                                            btn.disabled = false;
                                            btn.innerHTML = '<i class="bi bi-send-fill"></i> Gửi đánh giá';
                                        });
                                });
                            }
                        }

                        if (document.readyState === "loading") {
                            document.addEventListener("DOMContentLoaded", setupFormSubmits);
                        } else {
                            setupFormSubmits();
                        }

                        // SAO CHÉP MÃ ĐƠN HÀNG VỚI TOAST THÔNG BÁO
                        window.copyOrderCode = function (code) {
                            if (!code) return;
                            var cleanCode = code.replace(/^#/, '');
                            if (navigator.clipboard && navigator.clipboard.writeText) {
                                navigator.clipboard.writeText(cleanCode).then(showToast).catch(fallbackCopy);
                            } else {
                                fallbackCopy();
                            }

                            function showToast() {
                                var toast = document.getElementById("orderCopyToast");
                                if (toast) {
                                    toast.classList.add("active");
                                    setTimeout(function () {
                                        toast.classList.remove("active");
                                    }, 2400);
                                }
                            }

                            function fallbackCopy() {
                                var temp = document.createElement("input");
                                temp.value = cleanCode;
                                document.body.appendChild(temp);
                                temp.select();
                                try {
                                    document.execCommand("copy");
                                    showToast();
                                } catch (e) {
                                    prompt("Mã đơn hàng:", cleanCode);
                                }
                                document.body.removeChild(temp);
                            }
                        };
                    </script>

                    <!-- TOAST THÔNG BÁO SAO CHÉP -->
                    <div class="orders-toast" id="orderCopyToast">
                        <i class="bi bi-check-circle-fill" style="color: #fbbf24; font-size: 18px;"></i>
                        <span>Đã sao chép mã đơn hàng vào clipboard!</span>
                    </div>

                    <!-- INVOICE EXPORT LIBS & HANDLER -->
                    <script
                        src="${pageContext.request.contextPath}/js/html2canvas.min.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script
                        src="${pageContext.request.contextPath}/js/invoice-export.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script>
                        function customerExportInvoice(btn) {
                            if (!window.ShopDuckInvoice) return;

                            var orderData = {
                                id: btn.dataset.id,
                                code: btn.dataset.code,
                                customer: btn.dataset.customer,
                                email: btn.dataset.email,
                                phone: btn.dataset.phone,
                                address: btn.dataset.address,
                                payment: btn.dataset.payment,
                                date: btn.dataset.date,
                                total: btn.dataset.total,
                                rawTotal: btn.dataset.rawTotal,
                                discount: btn.dataset.discount,
                                status: btn.dataset.status
                            };

                            // Trích xuất chi tiết sản phẩm từ card HTML
                            var card = btn.closest(".order-card");
                            var details = [];
                            if (card) {
                                var itemRows = card.querySelectorAll(".order-item-row");
                                itemRows.forEach(function (row) {
                                    var nameEl = row.querySelector(".order-item-name");
                                    var name = nameEl ? nameEl.textContent.trim() : "Sản phẩm ShopDuck";

                                    var metaEl = row.querySelector(".order-item-meta");
                                    var qty = 1;
                                    var size = "M";
                                    var color = "Chuẩn";

                                    if (metaEl) {
                                        var metaText = metaEl.textContent || "";
                                        var qtyMatch = metaText.match(/x(\d+)/);
                                        if (qtyMatch) qty = parseInt(qtyMatch[1], 10);

                                        var sizeSpans = metaEl.querySelectorAll("span");
                                        sizeSpans.forEach(function (s) {
                                            var txt = s.textContent.trim();
                                            if (txt.indexOf("Size:") !== -1) {
                                                size = txt.replace("Size:", "").trim();
                                            } else if (txt.indexOf("Màu:") !== -1) {
                                                color = txt.replace("Màu:", "").trim();
                                            }
                                        });
                                    }

                                    var priceEl = row.querySelector(".order-item-unit-price");
                                    var subEl = row.querySelector(".order-item-subtotal");

                                    var price = priceEl ? (parseInt(priceEl.textContent.replace(/\D/g, ""), 10) || 0) : 0;
                                    var subtotal = subEl ? (parseInt(subEl.textContent.replace(/\D/g, ""), 10) || (price * qty)) : (price * qty);

                                    details.push({
                                        productName: name,
                                        size: size,
                                        color: color,
                                        quantity: qty,
                                        price: price,
                                        subtotal: subtotal
                                    });
                                });
                            }

                            // Mở modal xem trước và xuất ảnh
                            window.ShopDuckInvoice.openPreviewModal(orderData, details);
                        }

                        // ==================================================
                        // 5. MỞ MODAL BẢN ĐỒ LỘ TRÌNH VẬN CHUYỂN (LIVE SHIPPING MAP)
                        // ==================================================
                        var liveLeafletMapInstance = null;

                        function getCoordsFromAddress(address) {
                            if (!address) return [21.0185, 105.7065]; // Mặc định Hoài Đức, Cầu Giấy
                            var addr = address.toLowerCase();

                            // Khu vực Hà Nội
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
                            if (addr.includes("long biên") || addr.includes("long bien")) return [21.0360, 105.8900];
                            if (addr.includes("gia lâm") || addr.includes("gia lam")) return [21.0100, 105.9400];
                            if (addr.includes("đông anh") || addr.includes("dong anh")) return [21.1400, 105.8450];
                            if (addr.includes("thường tín") || addr.includes("thanh trì")) return [20.9300, 105.8400];
                            if (addr.includes("hà nội") || addr.includes("ha noi")) return [21.0285, 105.8542];

                            // Các tỉnh thành khác
                            if (addr.includes("hồ chí minh") || addr.includes("hcm") || addr.includes("sài gòn") || addr.includes("sai gon")) return [10.7769, 106.7009];
                            if (addr.includes("đà nẵng") || addr.includes("da nang")) return [16.0544, 108.2022];
                            if (addr.includes("hải phòng") || addr.includes("hai phong")) return [20.8449, 106.6881];
                            if (addr.includes("cần thơ") || addr.includes("can tho")) return [10.0452, 105.7469];
                            if (addr.includes("bắc ninh") || addr.includes("bac ninh")) return [21.1861, 106.0763];
                            if (addr.includes("quảng ninh") || addr.includes("hạ long")) return [20.9505, 107.0734];
                            if (addr.includes("nghệ an") || addr.includes("vinh")) return [18.6796, 105.6813];
                            if (addr.includes("huế") || addr.includes("thừa thiên")) return [16.4637, 107.5909];

                            // Offset băm nhẹ quanh Hà Nội cho các địa chỉ khác
                            var hash = 0;
                            for (var i = 0; i < address.length; i++) {
                                hash = ((hash << 5) - hash) + address.charCodeAt(i);
                                hash |= 0;
                            }
                            var latOffset = ((Math.abs(hash) % 70) - 35) / 1000.0;
                            var lngOffset = (((Math.abs(hash >> 3)) % 70) - 35) / 1000.0;
                            return [21.0285 + latOffset, 105.8042 + lngOffset];
                        }

                        function calculateDistanceKm(lat1, lon1, lat2, lon2) {
                            var R = 6371;
                            var dLat = (lat2 - lat1) * Math.PI / 180;
                            var dLon = (lon2 - lon1) * Math.PI / 180;
                            var a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                                Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
                                Math.sin(dLon / 2) * Math.sin(dLon / 2);
                            var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
                            var d = R * c;
                            return d > 30 ? (d.toFixed(0) + " km") : (d.toFixed(1) + " km");
                        }

                        window.openOrderTrackingMapModal = function (btn) {
                            var id = btn.getAttribute("data-id");
                            var code = btn.getAttribute("data-code");
                            var status = (btn.getAttribute("data-status") || "pending").toLowerCase();
                            var customer = btn.getAttribute("data-customer") || "Khách hàng";
                            var phone = btn.getAttribute("data-phone") || "";
                            var address = btn.getAttribute("data-address") || "Hà Nội";

                            // Cập nhật text trong modal
                            document.getElementById("mapModalOrderCodeTag").textContent = "#" + code;
                            document.getElementById("mapModalDestAddr").textContent = address + (phone ? " (" + phone + ")" : "");

                            var modal = document.getElementById("orderTrackingMapModal");
                            if (modal) {
                                modal.style.display = "flex";
                                modal.classList.add("active");
                            }

                            // Tọa độ kho hàng ShopDuck
                            var warehouseCoords = [21.0313, 105.7836]; // 68 Cầu Giấy, Hà Nội
                            // Tọa độ địa chỉ nhận hàng
                            var destCoords = getCoordsFromAddress(address);

                            // Khoảng cách
                            var distText = calculateDistanceKm(warehouseCoords[0], warehouseCoords[1], destCoords[0], destCoords[1]);
                            document.getElementById("mapModalDistance").textContent = "~ " + distText;

                            // Trạm trung chuyển Hub (~35% đoạn đường)
                            var hubCoords = [
                                warehouseCoords[0] + (destCoords[0] - warehouseCoords[0]) * 0.35,
                                warehouseCoords[1] + (destCoords[1] - warehouseCoords[1]) * 0.35
                            ];

                            // Vị trí hiện tại bưu kiện / shipper tùy theo status
                            var currentCoords = warehouseCoords;
                            var statusText = "";
                            var etaText = "";
                            var shipperName = "Nguyễn Văn Dũng";

                            // Reset timeline steps
                            var s1 = document.getElementById("mapStep1");
                            var s2 = document.getElementById("mapStep2");
                            var s3 = document.getElementById("mapStep3");
                            var s4 = document.getElementById("mapStep4");
                            [s1, s2, s3, s4].forEach(function (el) {
                                if (el) el.className = "mini-step";
                            });

                            if (status === 'pending') {
                                currentCoords = warehouseCoords;
                                statusText = "Đơn hàng đã tiếp nhận, đang chờ duyệt xuất kho ShopDuck";
                                etaText = "Dự kiến 1 - 2 ngày";
                                if (s1) s1.className = "mini-step active";
                            } else if (status === 'processing') {
                                currentCoords = hubCoords;
                                statusText = "Kiện hàng đang đóng gói & phân loại tại Hub trung chuyển Cầu Giấy";
                                etaText = "Dự kiến bàn giao bưu tá hôm nay";
                                if (s1) s1.className = "mini-step done";
                                if (s2) s2.className = "mini-step active";
                            } else if (status === 'shipping') {
                                // Shipper đang di chuyển (~72% chặng đường)
                                currentCoords = [
                                    warehouseCoords[0] + (destCoords[0] - warehouseCoords[0]) * 0.72,
                                    warehouseCoords[1] + (destCoords[1] - warehouseCoords[1]) * 0.72
                                ];
                                statusText = "Shipper đang di chuyển trên đường giao hàng tới địa chỉ của bạn!";
                                etaText = "Hôm nay (30 - 45 phút)";
                                if (s1) s1.className = "mini-step done";
                                if (s2) s2.className = "mini-step done";
                                if (s3) s3.className = "mini-step active";
                            } else if (status === 'completed') {
                                currentCoords = destCoords;
                                statusText = "Đơn hàng đã được giao thành công tới tay người nhận!";
                                etaText = "Đã giao hàng thành công";
                                if (s1) s1.className = "mini-step done";
                                if (s2) s2.className = "mini-step done";
                                if (s3) s3.className = "mini-step done";
                                if (s4) s4.className = "mini-step done";
                            } else if (status === 'cancelled') {
                                currentCoords = warehouseCoords;
                                statusText = "Đơn hàng đã hủy - Kiện hàng đã được hoàn lưu kho ShopDuck";
                                etaText = "Đã hủy đơn";
                            } else {
                                currentCoords = hubCoords;
                                statusText = "Đang xử lý kiện hàng (" + status + ")";
                                etaText = "Đang cập nhật";
                            }

                            document.getElementById("mapModalLiveStatusText").textContent = statusText;
                            document.getElementById("mapModalETA").textContent = etaText;
                            document.getElementById("mapModalShipperName").textContent = shipperName;

                            // Khởi tạo hoặc vẽ lại Leaflet Map
                            setTimeout(function () {
                                if (liveLeafletMapInstance) {
                                    liveLeafletMapInstance.remove();
                                    liveLeafletMapInstance = null;
                                }

                                var mapContainer = document.getElementById("orderLiveMap");
                                if (!mapContainer) return;

                                liveLeafletMapInstance = L.map("orderLiveMap", {
                                    zoomControl: true,
                                    attributionControl: false
                                }).setView(currentCoords, 13);

                                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                                    maxZoom: 19
                                }).addTo(liveLeafletMapInstance);

                                // Icon kho hàng ShopDuck
                                var warehouseIcon = L.divIcon({
                                    className: 'custom-map-pin warehouse',
                                    html: '<i class="bi bi-buildings-fill" title="Kho ShopDuck"></i>',
                                    iconSize: [36, 36],
                                    iconAnchor: [18, 18]
                                });
                                var mWarehouse = L.marker(warehouseCoords, { icon: warehouseIcon }).addTo(liveLeafletMapInstance);
                                mWarehouse.bindPopup("<b>Tổng kho ShopDuck Logistics</b><br><small>68 Cầu Giấy, P. Quan Hoa, Q. Cầu Giấy, Hà Nội</small>");

                                // Icon Bưu cục Hub
                                var hubIcon = L.divIcon({
                                    className: 'custom-map-pin hub',
                                    html: '<i class="bi bi-box-seam-fill" title="Trạm trung chuyển"></i>',
                                    iconSize: [32, 32],
                                    iconAnchor: [16, 16]
                                });
                                var mHub = L.marker(hubCoords, { icon: hubIcon }).addTo(liveLeafletMapInstance);
                                mHub.bindPopup("<b>Trung tâm phân loại hàng hóa ShopDuck Express Hub</b><br><small>Bưu cục chia chọn & điều phối bưu tá</small>");

                                // Icon Điểm nhận hàng của khách
                                var destIcon = L.divIcon({
                                    className: 'custom-map-pin dest',
                                    html: '<i class="bi bi-geo-alt-fill" title="Điểm nhận của bạn"></i>',
                                    iconSize: [36, 36],
                                    iconAnchor: [18, 18]
                                });
                                var mDest = L.marker(destCoords, { icon: destIcon }).addTo(liveLeafletMapInstance);
                                mDest.bindPopup("<b>Điểm nhận hàng của bạn</b><br><small>" + address + "</small>");

                                // Icon Vị trí kiện hàng / Shipper hiện tại
                                var courierHtml = (status === 'shipping') ? '<i class="bi bi-bicycle"></i>' : (status === 'completed' ? '<i class="bi bi-check2-circle"></i>' : '<i class="bi bi-box-seam"></i>');
                                var courierIcon = L.divIcon({
                                    className: 'custom-map-pin courier',
                                    html: courierHtml,
                                    iconSize: [40, 40],
                                    iconAnchor: [20, 20]
                                });
                                var mCourier = L.marker(currentCoords, { icon: courierIcon }).addTo(liveLeafletMapInstance);
                                mCourier.bindPopup("<b>Vị trí hiện tại của đơn hàng #" + code + "</b><br>" + statusText).openPopup();

                                // Đường đi đã qua (Xanh đậm)
                                var passedPoints = [warehouseCoords, hubCoords];
                                if (status === 'shipping' || status === 'completed') {
                                    passedPoints.push(currentCoords);
                                }
                                L.polyline(passedPoints, {
                                    color: '#0284c7',
                                    weight: 5,
                                    opacity: 0.85
                                }).addTo(liveLeafletMapInstance);

                                // Đường đi còn lại đến điểm nhận (Nét đứt)
                                if (status !== 'completed') {
                                    L.polyline([currentCoords, destCoords], {
                                        color: '#94a3b8',
                                        weight: 4,
                                        dashArray: '8, 8',
                                        opacity: 0.75
                                    }).addTo(liveLeafletMapInstance);
                                }

                                // Fit bản đồ
                                var featureGroup = L.featureGroup([mWarehouse, mHub, mDest, mCourier]);
                                liveLeafletMapInstance.fitBounds(featureGroup.getBounds().pad(0.25));

                                liveLeafletMapInstance.invalidateSize();
                            }, 220);
                        };
                    </script>

                    <jsp:include page="/includes/chat-widget.jsp" />

                </body>

                </html>