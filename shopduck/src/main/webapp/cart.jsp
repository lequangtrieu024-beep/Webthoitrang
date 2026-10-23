<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:if test="${empty cart}">
    <c:redirect url="/cart" />
</c:if>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng - ShopDuck</title>

    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet"
        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/cart.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
</head>

<body data-context-path="${pageContext.request.contextPath}">

    <!-- ==================================================
         TOP BAR ANNOUNCEMENT
    ================================================== -->
    <div class="top-bar">
        <div class="container-shopduck top-bar-inner">
            <span class="top-bar-item">
                <i class="bi bi-truck top-bar-icon"></i>
                MIỄN PHÍ VẬN CHUYỂN ĐƠN HÀNG TỪ <strong>500.000₫</strong>
            </span>
            <span class="top-bar-dot">•</span>
            <span class="top-bar-item top-bar-highlight">
                <i class="bi bi-stars"></i>
                ƯU ĐÃI ĐẶC QUYỀN - ĐỔI TRẢ TRONG 15 NGÀY
            </span>
            <span class="top-bar-dot">•</span>
            <span class="top-bar-item">
                <i class="bi bi-shield-check top-bar-icon"></i>
                CAM KẾT 100% CHÍNH HÃNG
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
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
            </a>

            <!-- MENU -->
            <nav class="main-nav">
                <a href="${pageContext.request.contextPath}/">TRANG CHỦ</a>

                <!-- DROPDOWN SẢN PHẨM (MEGA MENU) -->
                <div class="nav-item-dropdown">
                    <a href="${pageContext.request.contextPath}/products" class="nav-link-products">
                        SẢN PHẨM <i class="bi bi-chevron-down nav-arrow"></i>
                    </a>
                    <div class="mega-dropdown">
                        <div class="mega-dropdown-grid">
                            <!-- ÁO -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=1" class="mega-col-title">
                                    <i class="bi bi-tag-fill" style="color:#2563eb;"></i> Áo
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=1" class="mega-item">Tất cả áo</a>
                                    <a href="${pageContext.request.contextPath}/products?search=thun" class="mega-item">Áo thun nam/nữ</a>
                                    <a href="${pageContext.request.contextPath}/products?search=polo" class="mega-item">Áo polo</a>
                                    <a href="${pageContext.request.contextPath}/products?search=khoác" class="mega-item">Áo khoác</a>
                                    <a href="${pageContext.request.contextPath}/products?search=hoodie" class="mega-item">Áo hoodie</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB" class="mega-item">Áo MLB thời trang</a>
                                </div>
                            </div>

                            <!-- QUẦN -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=2" class="mega-col-title">
                                    <i class="bi bi-tag-fill" style="color:#7c3aed;"></i> Quần
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=2" class="mega-item">Tất cả quần</a>
                                    <a href="${pageContext.request.contextPath}/products?search=jeans" class="mega-item">Quần jeans</a>
                                    <a href="${pageContext.request.contextPath}/products?search=short" class="mega-item">Quần short</a>
                                    <a href="${pageContext.request.contextPath}/products?search=tây" class="mega-item">Quần âu / tây</a>
                                </div>
                            </div>

                            <!-- GIÀY -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=6" class="mega-col-title">
                                    <i class="bi bi-tag-fill" style="color:#ea580c;"></i> Giày
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=6" class="mega-item">Tất cả giày</a>
                                    <a href="${pageContext.request.contextPath}/products?search=New+Balance" class="mega-item">Giày New Balance</a>
                                    <a href="${pageContext.request.contextPath}/products?search=Jeep" class="mega-item">Giày Jeep Outdoor</a>
                                    <a href="${pageContext.request.contextPath}/products?search=thể+thao" class="mega-item">Giày thể thao</a>
                                </div>
                            </div>

                            <!-- DÉP -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=7" class="mega-col-title">
                                    <i class="bi bi-tag-fill" style="color:#059669;"></i> Dép
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=7" class="mega-item">Tất cả dép</a>
                                    <a href="${pageContext.request.contextPath}/products?search=dép+da" class="mega-item">Dép da nam</a>
                                    <a href="${pageContext.request.contextPath}/products?search=quai+ngang" class="mega-item">Dép quai ngang</a>
                                </div>
                            </div>

                            <!-- PHỤ KIỆN -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=4" class="mega-col-title">
                                    <i class="bi bi-tag-fill" style="color:#db2777;"></i> Phụ kiện
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=4" class="mega-item">Tất cả phụ kiện</a>
                                    <a href="${pageContext.request.contextPath}/products?search=nón" class="mega-item">Nón / Mũ thời trang</a>
                                    <a href="${pageContext.request.contextPath}/products?search=thắt+lưng" class="mega-item">Thắt lưng da</a>
                                    <a href="${pageContext.request.contextPath}/products?search=balo" class="mega-item">Balo & Túi xách</a>
                                </div>
                            </div>

                            <!-- MLB KOREA -->
                            <div class="mega-col">
                                <a href="${pageContext.request.contextPath}/products?category=44" class="mega-col-title">
                                    <i class="bi bi-fire" style="color:#ef4444;"></i> MLB Korea
                                </a>
                                <div class="mega-list">
                                    <a href="${pageContext.request.contextPath}/products?category=44" class="mega-item">Tất cả MLB</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB+áo" class="mega-item">Áo khoác & Hoodie</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB+sweatshirt" class="mega-item">Áo Sweatshirt</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB+quần" class="mega-item">Quần thể thao</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB+giày" class="mega-item">Giày Sneakers</a>
                                    <a href="${pageContext.request.contextPath}/products?search=MLB+nón" class="mega-item">Nón bóng chày</a>
                                </div>
                            </div>
                        </div>

                        <!-- MEGA FOOTER -->
                        <div class="mega-footer">
                            <div class="mega-footer-banner">
                                <i class="bi bi-stars" style="color:#f59e0b; font-size:16px;"></i>
                                <span>Khám phá toàn bộ bộ sưu tập thời trang ShopDuck 2026</span>
                            </div>
                            <a href="${pageContext.request.contextPath}/products" class="mega-footer-link">
                                Xem tất cả sản phẩm <i class="bi bi-arrow-right"></i>
                            </a>
                        </div>
                    </div>
                </div>

                <a href="${pageContext.request.contextPath}/about">GIỚI THIỆU</a>
                <a href="${pageContext.request.contextPath}/contact">LIÊN HỆ</a>
            </nav>

            <!-- ACTIONS -->
            <div class="header-actions">
                <a href="${pageContext.request.contextPath}/cart" class="cart-link active-cart" title="Giỏ hàng">
                    <i class="bi bi-bag"></i>
                    <span class="cart-badge" id="headerCartBadge">
                        ${cart.totalQuantity}
                    </span>
                </a>

                <jsp:include page="/includes/header-user.jsp" />
            </div>
        </div>
    </header>

    <!-- ==================================================
         BREADCRUMB
    ================================================== -->
    <section class="cart-breadcrumb">
        <div class="container-shopduck">
            <div class="breadcrumb-inner">
                <a href="${pageContext.request.contextPath}/">
                    <i class="bi bi-house-door-fill"></i> Trang chủ
                </a>
                <i class="bi bi-chevron-right separator"></i>
                <span class="current">Giỏ hàng</span>
            </div>
        </div>
    </section>

    <!-- ==================================================
         CART HEADING
    ================================================== -->
    <section class="cart-heading">
        <div class="container-shopduck">
            <div class="heading-badge">
                <span class="badge-icon"><i class="bi bi-bag-heart-fill"></i></span>
                SHOPPING CART
            </div>
            <h1>
                Giỏ hàng của bạn
                <span class="cart-count-badge" id="titleCartCount">${cart.totalQuantity} món</span>
            </h1>
            <p class="heading-desc">
                <i class="bi bi-shield-check"></i> Kiểm tra sản phẩm và số lượng trước khi chuyển sang bước thanh toán an toàn
            </p>
        </div>
    </section>

    <!-- ==================================================
         CART MAIN CONTENT
    ================================================== -->
    <main class="cart-section">
        <div class="container-shopduck">

            <!-- CART CÓ SẢN PHẨM -->
            <div class="cart-content" id="cartContent"
                style="${empty cart.items ? 'display: none;' : 'display: grid;'}">

                <!-- DANH SÁCH SẢN PHẨM -->
                <div class="cart-products">
                    <div class="cart-products-header">
                        <div class="col-check">
                            <label class="custom-checkbox-wrapper" title="Chọn hoặc bỏ chọn tất cả">
                                <input type="checkbox" id="selectAllCheckbox" class="shopduck-checkbox" checked>
                                <span class="custom-checkbox-mark"><i class="bi bi-check-lg"></i></span>
                            </label>
                        </div>
                        <div class="col-product">
                            <span><i class="bi bi-box-seam"></i> Sản phẩm</span>
                            <span class="header-select-status">
                                (Đã chọn <strong id="selectedCount">${cart.itemCount}</strong>/<span id="totalItemsCount">${cart.itemCount}</span>)
                            </span>
                        </div>
                        <span class="col-price"><i class="bi bi-tag"></i> Đơn giá</span>
                        <span class="col-qty"><i class="bi bi-calculator"></i> Số lượng</span>
                        <span class="col-total"><i class="bi bi-cash-stack"></i> Thành tiền</span>
                    </div>

                    <div id="cartItemsList">
                        <c:forEach var="item" items="${cart.items}">
                            <div class="cart-item" data-item-key="${item.itemKey}" data-subtotal="${item.subtotal}">
                                <!-- CHECKBOX CHỌN MÓN -->
                                <div class="cart-item-check">
                                    <label class="custom-checkbox-wrapper" title="Chọn sản phẩm này">
                                        <input type="checkbox" name="selectedItem" value="${item.itemKey}"
                                            class="cart-item-checkbox shopduck-checkbox"
                                            data-item-key="${item.itemKey}" checked>
                                        <span class="custom-checkbox-mark"><i class="bi bi-check-lg"></i></span>
                                    </label>
                                </div>

                                <!-- PRODUCT INFO -->
                                <div class="cart-product-info">
                                    <div class="cart-product-image">
                                        <c:choose>
                                            <c:when test="${not empty item.product.image}">
                                                <img src="${pageContext.request.contextPath}/images/${item.product.image}"
                                                    alt="${item.product.name}" loading="lazy">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="${pageContext.request.contextPath}/images/no-image.png"
                                                    alt="${item.product.name}" loading="lazy">
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="cart-product-name">
                                        <span class="cart-item-category">
                                            <c:out value="${item.product.categoryName}" default="THỜI TRANG" />
                                        </span>
                                        <h3>
                                            <a href="${pageContext.request.contextPath}/product-detail?id=${item.product.id}">
                                                <c:out value="${item.product.name}" />
                                            </a>
                                        </h3>
                                        <div class="cart-item-specs">
                                            <span class="spec-tag">
                                                <i class="bi bi-palette"></i> Màu: <c:out value="${item.color}" />
                                            </span>
                                            <span class="spec-tag">
                                                <i class="bi bi-aspect-ratio"></i> Size: <c:out value="${item.size}" />
                                            </span>
                                        </div>

                                        <button type="button" class="remove-product"
                                            data-item-key="${item.itemKey}" title="Xóa khỏi giỏ hàng">
                                            <i class="bi bi-trash3"></i> Xóa
                                        </button>
                                    </div>
                                </div>

                                <!-- UNIT PRICE -->
                                <div class="cart-price">
                                    <fmt:formatNumber value="${item.product.price}" type="number" groupingUsed="true" />đ
                                </div>

                                <!-- QUANTITY STEPPER -->
                                <div class="cart-quantity">
                                    <button type="button" class="quantity-minus"
                                        data-item-key="${item.itemKey}" aria-label="Giảm số lượng">
                                        <i class="bi bi-dash"></i>
                                    </button>

                                    <input type="number" class="cart-qty-input" value="${item.quantity}"
                                        min="1" max="${item.product.stock > 0 ? item.product.stock : 99}"
                                        data-item-key="${item.itemKey}" autocomplete="off" aria-label="Số lượng">

                                    <button type="button" class="quantity-plus"
                                        data-item-key="${item.itemKey}" aria-label="Tăng số lượng">
                                        <i class="bi bi-plus"></i>
                                    </button>
                                </div>

                                <!-- SUBTOTAL -->
                                <div class="cart-item-total" id="total-${item.itemKey}">
                                    <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true" />đ
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>

                <!-- ORDER SUMMARY -->
                <aside class="cart-summary">
                    <div class="summary-header">
                        <i class="bi bi-receipt-cutoff"></i>
                        <h2>Tổng đơn hàng</h2>
                    </div>

                    <!-- FREESHIP PROGRESS -->
                    <c:set var="threshold" value="500000" />
                    <c:set var="remaining" value="${threshold - cart.totalAmount}" />
                    <c:set var="pct" value="${(cart.totalAmount / threshold) * 100}" />
                    <c:if test="${pct > 100}"><c:set var="pct" value="100" /></c:if>

                    <c:choose>
                        <c:when test="${remaining <= 0}">
                            <div class="freeship-box freeship-achieved" id="freeshipBox">
                                <div class="freeship-icon">
                                    <i class="bi bi-gift-fill"></i>
                                </div>
                                <div class="freeship-content">
                                    <strong>Miễn phí vận chuyển!</strong>
                                    <span>Đơn hàng của bạn đủ điều kiện Freeship toàn quốc 🎉</span>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="freeship-box" id="freeshipBox">
                                <div class="freeship-text">
                                    <i class="bi bi-truck"></i> Mua thêm 
                                    <strong>
                                        <fmt:formatNumber value="${remaining}" type="number" groupingUsed="true" />đ
                                    </strong> để được <strong>FREESHIP</strong>!
                                </div>
                                <div class="freeship-progress-bar">
                                    <div class="freeship-progress-fill" id="freeshipProgressFill"
                                        style="width: ${pct}%;"></div>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <div class="summary-rows">
                        <div class="summary-row">
                            <span>Tạm tính (<span id="summarySelectedCount">${cart.itemCount}</span> món)</span>
                            <strong id="subtotal">
                                <fmt:formatNumber value="${cart.totalAmount}" type="number" groupingUsed="true" />đ
                            </strong>
                        </div>

                        <div class="summary-row">
                            <span>Phí vận chuyển</span>
                            <strong id="shipping">
                                <c:choose>
                                    <c:when test="${cart.shippingFee == 0}">
                                        <span class="badge-freeship">
                                            <i class="bi bi-check-circle-fill"></i> Miễn phí
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <fmt:formatNumber value="${cart.shippingFee}" type="number" groupingUsed="true" />đ
                                    </c:otherwise>
                                </c:choose>
                            </strong>
                        </div>
                    </div>

                    <div class="summary-line"></div>

                    <div class="summary-total">
                        <div class="total-label-wrap">
                            <span class="total-title">Tổng thanh toán</span>
                            <span class="vat-notice">(Đã bao gồm VAT & phí dịch vụ)</span>
                        </div>
                        <strong id="grandTotal" class="grand-total-amount">
                            <fmt:formatNumber value="${cart.grandTotal}" type="number" groupingUsed="true" />đ
                        </strong>
                    </div>

                    <button type="button" class="checkout-button" id="checkoutButton" style="cursor: pointer; border: none; width: 100%;">
                        <span>Tiến hành thanh toán (<span id="btnSelectedCount">${cart.itemCount}</span>)</span>
                        <i class="bi bi-arrow-right"></i>
                    </button>

                    <a href="${pageContext.request.contextPath}/products" class="continue-shopping">
                        <i class="bi bi-arrow-left"></i> Tiếp tục mua sắm
                    </a>

                    <div class="cart-trust-badges">
                        <div class="trust-badge-item">
                            <i class="bi bi-shield-check"></i>
                            <span>Bảo mật thanh toán chuẩn SSL 100%</span>
                        </div>
                        <div class="trust-badge-item">
                            <i class="bi bi-truck"></i>
                            <span>Giao hàng tận nơi toàn quốc 2-4 ngày</span>
                        </div>
                        <div class="trust-badge-item">
                            <i class="bi bi-arrow-repeat"></i>
                            <span>Đổi trả thuận tiện trong vòng 15 ngày</span>
                        </div>
                    </div>
                </aside>

            </div>

            <!-- EMPTY CART -->
            <div class="empty-cart" id="emptyCart"
                style="${empty cart.items ? 'display: block;' : 'display: none;'}">
                <div class="empty-cart-icon-wrap">
                    <i class="bi bi-bag-x-fill"></i>
                </div>
                <h2>Giỏ hàng của bạn đang trống</h2>
                <p>Bạn chưa thêm sản phẩm nào vào giỏ hàng. Hãy khám phá ngay bộ sưu tập thời trang cao cấp của ShopDuck với nhiều ưu đãi hấp dẫn!</p>
                <a href="${pageContext.request.contextPath}/products" class="empty-cart-button">
                    <span>Khám phá sản phẩm ngay</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>

        </div>
    </main>

    <!-- FOOTER -->
    <jsp:include page="/includes/footer.jsp" />

    <!-- JS -->
    <script src="${pageContext.request.contextPath}/js/cart.js?v=<%= System.currentTimeMillis() %>"></script>
    <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

</body>

</html>