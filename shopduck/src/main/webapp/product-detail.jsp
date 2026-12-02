<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:if test="${empty product}">
    <c:redirect url="/products"/>
</c:if>

<%-- Lấy ảnh đầu tiên làm ảnh mặc định ban đầu --%>
<c:set var="defaultImgUrl" value="${product.image}" />
<c:set var="defaultColorName" value="Mặc định" />
<c:if test="${not empty productImages}">
    <c:set var="defaultImgUrl" value="${productImages[0].imageUrl}" />
    <c:if test="${not empty productImages[0].colorName}">
        <c:set var="defaultColorName" value="${productImages[0].colorName}" />
    </c:if>
</c:if>

<%-- Phân loại kích thước (được tính trong ProductDetailServlet: shoes / pants / letter) --%>
<c:if test="${empty sizeType}">
    <c:set var="isShoes" value="${false}" />
    <c:set var="isPants" value="${false}" />
</c:if>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${product.name} - ShopDuck</title>

    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet"
        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS chính -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-detail.css?v=<%= System.currentTimeMillis() %>">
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
                    <a href="${pageContext.request.contextPath}/products" class="nav-link-products active">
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
                                    <a href="${pageContext.request.contextPath}/products?category=1&color=be" class="mega-item"><i class="bi bi-palette-fill" style="color:#d97706; font-size:12px;"></i> Áo màu Be</a>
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
                <a href="${pageContext.request.contextPath}/cart" class="cart-link" title="Giỏ hàng">
                    <i class="bi bi-bag"></i>
                    <span class="cart-badge" id="headerCartBadge">
                        ${sessionScope.cart != null ? sessionScope.cart.totalQuantity : 0}
                    </span>
                </a>

                <jsp:include page="/includes/header-user.jsp" />
            </div>
        </div>
    </header>

    <!-- ==================================================
         BREADCRUMB
    ================================================== -->
    <section class="detail-breadcrumb">
        <div class="container-shopduck">
            <div class="breadcrumb-inner">
                <a href="${pageContext.request.contextPath}/">
                    <i class="bi bi-house-door-fill"></i> Trang chủ
                </a>
                <i class="bi bi-chevron-right separator"></i>
                <a href="${pageContext.request.contextPath}/products">Sản phẩm</a>
                <c:if test="${not empty product.categoryName}">
                    <i class="bi bi-chevron-right separator"></i>
                    <a href="${pageContext.request.contextPath}/products?category=${product.categoryId}">
                        <c:out value="${product.categoryName}" />
                    </a>
                </c:if>
                <i class="bi bi-chevron-right separator"></i>
                <span class="current" title="${product.name}"><c:out value="${product.name}" /></span>
            </div>
        </div>
    </section>

    <!-- ==================================================
         PRODUCT DETAIL MAIN
    ================================================== -->
    <main class="product-detail-section">
        <div class="container-shopduck">

            <div class="product-detail-layout">

                <!-- ======================================
                     LEFT COLUMN - MULTI-IMAGE GALLERY (VERTICAL STYLE)
                ======================================= -->
                <div class="detail-gallery">

                    <!-- THUMBNAILS VERTICAL COLUMN (LEFT) -->
                    <div class="product-thumbnails-wrap" id="productThumbnailsWrap">
                        <div class="product-thumbnails" id="productThumbnails">
                            <c:choose>
                                <c:when test="${not empty productImages}">
                                    <c:forEach var="img" items="${productImages}" varStatus="status">
                                        <button type="button"
                                                class="thumbnail-item ${status.first ? 'active' : ''}"
                                                data-index="${status.index}"
                                                data-image="${pageContext.request.contextPath}/images/${img.imageUrl}"
                                                data-color="${img.colorName}"
                                                title="${not empty img.colorName ? img.colorName : 'Xem ảnh góc ' += (status.index + 1)}">
                                            <img src="${pageContext.request.contextPath}/images/${img.imageUrl}" alt="${product.name}" loading="lazy" onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                        </button>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <button type="button"
                                            class="thumbnail-item active"
                                            data-index="0"
                                            data-image="${pageContext.request.contextPath}/images/${product.image}"
                                            data-color="Mặc định"
                                            title="Ảnh chính">
                                        <img src="${pageContext.request.contextPath}/images/${product.image}" alt="${product.name}" onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                    </button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <!-- Thanh Indicator cuộn dọc phong cách Luxury -->
                        <div class="thumbnails-indicator-track" id="thumbnailsIndicatorTrack" title="Vị trí ảnh">
                            <div class="thumbnails-indicator-bar" id="thumbnailsIndicatorBar"></div>
                        </div>
                    </div>

                    <!-- MAIN LARGE IMAGE CONTAINER (RIGHT) -->
                    <div class="main-image-container" id="mainImageContainer">
                        <span class="gallery-badge-category">
                            <c:out value="${product.categoryName}" default="THỜI TRANG" />
                        </span>

                        <div class="gallery-top-controls">
                            <span class="gallery-counter-pill">
                                <i class="bi bi-images"></i>
                                <span id="galleryCounter">1 / ${fn:length(productImages) > 0 ? fn:length(productImages) : 1}</span>
                            </span>
                            <button type="button" class="gallery-zoom-btn" id="galleryZoomBtn" title="Xem toàn màn hình">
                                <i class="bi bi-arrows-fullscreen"></i>
                            </button>
                        </div>

                        <!-- Previous / Next Navigation Arrows (Minimalist Modern Chevron) -->
                        <c:if test="${fn:length(productImages) > 1}">
                            <button type="button" class="gallery-nav-arrow gallery-nav-prev" id="galleryPrevBtn" aria-label="Ảnh trước" title="Ảnh trước">
                                <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="15 18 9 12 15 6"></polyline>
                                </svg>
                            </button>
                            <button type="button" class="gallery-nav-arrow gallery-nav-next" id="galleryNextBtn" aria-label="Ảnh tiếp" title="Ảnh tiếp">
                                <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="9 18 15 12 9 6"></polyline>
                                </svg>
                            </button>
                        </c:if>

                        <!-- Main Image Stage & Zoom Lens -->
                        <div class="main-image-stage" id="mainImageStage">
                            <c:choose>
                                <c:when test="${not empty defaultImgUrl}">
                                    <img id="mainProductImage"
                                         src="${pageContext.request.contextPath}/images/${defaultImgUrl}"
                                         alt="${product.name}"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                </c:when>
                                <c:otherwise>
                                    <img id="mainProductImage"
                                         src="${pageContext.request.contextPath}/images/no-image.png"
                                         alt="${product.name}">
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Zoom Hint Pill -->
                        <div class="gallery-zoom-hint" id="galleryZoomHint">
                            <i class="bi bi-zoom-in"></i> Di chuột để soi chi tiết vải
                        </div>
                    </div>

                </div>

                <!-- ======================================
                     RIGHT COLUMN - PRODUCT INFORMATION
                ======================================= -->
                <div class="detail-info">

                    <span class="detail-category-tag">
                        <i class="bi bi-tag-fill"></i>
                        <c:out value="${product.categoryName}" default="Thời trang nam" />
                    </span>

                    <h1><c:out value="${product.name}" /></h1>

                    <!-- SKU & STOCK -->
                    <div class="detail-meta-row">
                        <span class="meta-sku">Mã: <strong><c:out value="${product.code}" /></strong></span>
                        <span class="meta-dot">•</span>
                        <c:choose>
                            <c:when test="${product.stock > 10}">
                                <span class="stock-indicator in-stock">
                                    <i class="bi bi-check-circle-fill"></i> Còn hàng (${product.stock})
                                </span>
                            </c:when>
                            <c:when test="${product.stock > 0}">
                                <span class="stock-indicator low-stock" style="color: #d97706; font-weight: 600;">
                                    <i class="bi bi-exclamation-triangle-fill"></i> Sắp hết hàng (chỉ còn ${product.stock} sản phẩm)
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="stock-indicator out-of-stock">
                                    <i class="bi bi-x-circle-fill"></i> Tạm hết hàng
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <!-- PRICE BOX -->
                    <div class="detail-price-box">
                        <div class="detail-price-main">
                            <fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/>₫
                        </div>
                        <c:if test="${product.price >= 500000}">
                            <span class="badge-freeship-hint">
                                <i class="bi bi-truck"></i> Freeship toàn quốc
                            </span>
                        </c:if>
                    </div>

                    <!-- DESCRIPTION -->
                    <div class="detail-description">
                        <c:out value="${not empty product.description ? product.description : 'Sản phẩm thời trang cao cấp từ ShopDuck, chất liệu thoáng mát, kiểu dáng hiện đại dễ dàng phối đồ hằng ngày.'}" />
                    </div>

                    <!-- ======================================
                         COLOR SELECTION (CHỈ HIỆN KHI CÓ NHIỀU PHÂN LOẠI MÀU THẬT)
                    ======================================= -->
                    <c:choose>
                        <c:when test="${not empty colorVariants && fn:length(colorVariants) > 1}">
                            <div class="detail-option color-option-group">
                                <div class="option-title">
                                    <span>Màu sắc:</span>
                                    <div class="option-title-value">
                                        <strong id="selectedColor">${colorVariants[0].colorName}</strong>
                                        <span id="selectedColorStock" class="selected-color-stock ${colorVariants[0].quantity <= 0 ? 'out-stock' : (colorVariants[0].quantity <= 5 ? 'low-stock' : '')}">
                                            <c:choose>
                                                <c:when test="${colorVariants[0].quantity > 0}">
                                                    (Còn ${colorVariants[0].quantity} sản phẩm)
                                                </c:when>
                                                <c:otherwise>
                                                    (Hết hàng)
                                                </c:otherwise>
                                            </c:choose>
                                        </span>
                                    </div>
                                </div>

                                <div class="color-options" id="colorOptions">
                                    <c:forEach var="img" items="${colorVariants}" varStatus="status">
                                        <button type="button"
                                                class="color-btn ${status.first ? 'active' : ''} ${img.quantity <= 0 ? 'out-of-stock' : ''}"
                                                data-color="${img.colorName}"
                                                data-stock="${img.quantity}"
                                                data-image="${pageContext.request.contextPath}/images/${img.imageUrl}"
                                                title="${img.colorName} - ${img.quantity > 0 ? 'Còn ' : 'Hết hàng'}${img.quantity > 0 ? img.quantity : ''}${img.quantity > 0 ? ' sp' : ''}">
                                            <span class="color-swatch-circle" style="background-color: ${not empty img.colorCode ? img.colorCode : '#334155'};"></span>
                                            <span class="color-btn-label">${img.colorName}</span>
                                            <span class="color-stock-count">${img.quantity > 0 ? ('(' += img.quantity += ')') : '(Hết)'}</span>
                                            <i class="bi bi-check2 check-icon"></i>
                                        </button>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:if test="${not empty colorVariants && fn:length(colorVariants) == 1 && colorVariants[0].colorName != 'Mặc định'}">
                                <div class="detail-option color-option-group">
                                    <div class="option-title">
                                        <span>Màu sắc:</span>
                                        <div class="option-title-value">
                                            <strong id="selectedColor"><c:out value="${colorVariants[0].colorName}" /></strong>
                                            <span id="selectedColorStock" class="selected-color-stock ${colorVariants[0].quantity <= 0 ? 'out-stock' : (colorVariants[0].quantity <= 5 ? 'low-stock' : '')}">
                                                <c:choose>
                                                    <c:when test="${colorVariants[0].quantity > 0}">
                                                        (Còn ${colorVariants[0].quantity} sản phẩm)
                                                    </c:when>
                                                    <c:otherwise>
                                                        (Hết hàng)
                                                    </c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                    </div>
                                    <div class="color-options" id="colorOptions">
                                        <button type="button"
                                                class="color-btn active ${colorVariants[0].quantity <= 0 ? 'out-of-stock' : ''}"
                                                data-color="${colorVariants[0].colorName}"
                                                data-stock="${colorVariants[0].quantity}"
                                                data-image="${pageContext.request.contextPath}/images/${colorVariants[0].imageUrl}"
                                                title="${colorVariants[0].colorName} - ${colorVariants[0].quantity > 0 ? 'Còn ' : 'Hết hàng'}${colorVariants[0].quantity > 0 ? colorVariants[0].quantity : ''}${colorVariants[0].quantity > 0 ? ' sp' : ''}">
                                            <span class="color-swatch-circle" style="background-color: ${not empty colorVariants[0].colorCode ? colorVariants[0].colorCode : '#334155'};"></span>
                                            <span class="color-btn-label">${colorVariants[0].colorName}</span>
                                            <span class="color-stock-count">${colorVariants[0].quantity > 0 ? ('(' += colorVariants[0].quantity += ')') : '(Hết)'}</span>
                                            <i class="bi bi-check2 check-icon"></i>
                                        </button>
                                    </div>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>

                    <!-- ======================================
                         SIZE SELECTION
                    ======================================= -->
                    <div class="detail-option size-option-group">
                        <div class="option-title">
                            <span>Kích thước:</span>
                            <button type="button" class="size-guide-btn" id="openSizeGuideBtn" title="Xem bảng size chuẩn & gợi ý theo số đo">
                                <i class="bi bi-rulers"></i> Hướng dẫn chọn size
                            </button>
                        </div>

                        <div class="size-options" id="sizeOptionsContainer">
                            <c:choose>
                                <c:when test="${isShoes}">
                                    <button type="button" class="size-btn">39</button>
                                    <button type="button" class="size-btn active">40</button>
                                    <button type="button" class="size-btn">41</button>
                                    <button type="button" class="size-btn">42</button>
                                    <button type="button" class="size-btn">43</button>
                                    <button type="button" class="size-btn">44</button>
                                </c:when>
                                <c:when test="${isPants}">
                                    <button type="button" class="size-btn">29</button>
                                    <button type="button" class="size-btn">30</button>
                                    <button type="button" class="size-btn active">31</button>
                                    <button type="button" class="size-btn">32</button>
                                    <button type="button" class="size-btn">33</button>
                                    <button type="button" class="size-btn">34</button>
                                </c:when>
                                <c:otherwise>
                                    <button type="button" class="size-btn">S</button>
                                    <button type="button" class="size-btn active">M</button>
                                    <button type="button" class="size-btn">L</button>
                                    <button type="button" class="size-btn">XL</button>
                                    <button type="button" class="size-btn">XXL</button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <c:set var="initialColorStock" value="${not empty colorVariants ? colorVariants[0].quantity : product.stock}" />
                    <!-- ======================================
                         QUANTITY STEPPER
                    ======================================= -->
                    <div class="detail-option">
                        <div class="option-title">
                            <span>Số lượng:</span>
                        </div>

                        <div class="quantity-control">
                            <button type="button" id="minusButton" aria-label="Giảm">
                                <i class="bi bi-dash"></i>
                            </button>

                            <input type="number"
                                   id="quantity"
                                   value="${initialColorStock > 0 ? 1 : 0}"
                                   min="1"
                                   max="${initialColorStock > 0 ? initialColorStock : 1}"
                                   inputmode="numeric"
                                   aria-label="Số lượng"
                                   ${initialColorStock <= 0 ? 'disabled' : ''}>

                            <button type="button" id="plusButton" aria-label="Tăng">
                                <i class="bi bi-plus"></i>
                            </button>
                        </div>
                    </div>

                    <!-- ======================================
                         ACTION BUTTONS
                    ======================================= -->
                    <div class="detail-buttons">
                        <button type="button"
                                class="add-to-cart-detail"
                                id="addToCartButton"
                                data-product-id="${product.id}"
                                ${product.stock <= 0 || initialColorStock <= 0 ? 'disabled' : ''}>
                            <i class="bi bi-bag-plus"></i>
                            <span>${initialColorStock <= 0 ? 'Màu này đã hết hàng' : 'Thêm vào giỏ hàng'}</span>
                        </button>

                        <button type="button"
                                class="buy-now-button"
                                id="buyNowButton"
                                data-product-id="${product.id}"
                                ${product.stock <= 0 || initialColorStock <= 0 ? 'disabled' : ''}>
                            <span>Mua ngay</span>
                            <i class="bi bi-arrow-right"></i>
                        </button>
                    </div>

                    <!-- ======================================
                         TRUST ASSURANCES
                    ======================================= -->
                    <div class="detail-extra">
                        <div class="extra-item">
                            <i class="bi bi-truck"></i>
                            <div>
                                <strong>Miễn phí vận chuyển toàn quốc</strong>
                                <span>Áp dụng cho mọi đơn hàng từ 500.000₫</span>
                            </div>
                        </div>

                        <div class="extra-item">
                            <i class="bi bi-arrow-repeat"></i>
                            <div>
                                <strong>Đổi trả dễ dàng trong 15 ngày</strong>
                                <span>Hỗ trợ đổi size và đổi mẫu tận nơi nhanh chóng</span>
                            </div>
                        </div>

                        <div class="extra-item">
                            <i class="bi bi-shield-check"></i>
                            <div>
                                <strong>Cam kết chính hãng 100%</strong>
                                <span>Bảo đảm chất lượng và độ bền sản phẩm chuẩn ShopDuck</span>
                            </div>
                        </div>
                    </div>

                </div>

            </div>

        </div>
    </main>

    <!-- ==================================================
         ĐÁNH GIÁ SẢN PHẨM TỪ KHÁCH HÀNG
    ================================================== -->
    <section class="reviews-section" id="reviewsSection">
        <div class="container-shopduck">

            <!-- Reviews Header -->
            <div class="reviews-header">
                <div class="reviews-title-group">
                    <h2 class="reviews-title">
                        <i class="bi bi-chat-square-heart-fill"></i>
                        Đánh giá từ khách hàng
                    </h2>
                    <span class="reviews-badge-real">
                        <i class="bi bi-patch-check-fill"></i> Chỉ khách hàng đã mua mới được đánh giá
                    </span>
                </div>
            </div>

            <c:choose>
                <c:when test="${reviewCount > 0}">
                    <div class="reviews-overview-grid">

                        <!-- Rating Overview Card -->
                        <div class="rating-overview-card">
                            <div class="rating-big-number">
                                <fmt:formatNumber value="${avgRating}" maxFractionDigits="1" />
                            </div>
                            <div class="rating-big-stars">
                                <c:forEach begin="1" end="5" var="s">
                                    <c:choose>
                                        <c:when test="${s <= avgRating}">
                                            <i class="bi bi-star-fill star-filled"></i>
                                        </c:when>
                                        <c:when test="${s - avgRating < 1 && s - avgRating > 0}">
                                            <i class="bi bi-star-half star-filled"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="bi bi-star star-empty"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                            </div>
                            <div class="rating-total-text">${reviewCount} đánh giá</div>
                        </div>

                        <!-- Rating Distribution Bars -->
                        <div class="rating-distribution">
                            <c:forEach begin="1" end="5" var="star">
                                <c:set var="idx" value="${5 - star}" />
                                <c:set var="starCount" value="${ratingDist[5 - star]}" />
                                <c:set var="pct" value="${reviewCount > 0 ? (starCount * 100 / reviewCount) : 0}" />
                                <fmt:formatNumber var="pctInt" value="${pct}" maxFractionDigits="0" />
                                <div class="dist-row">
                                    <span class="dist-label">${6 - star} <i class="bi bi-star-fill"></i></span>
                                    <div class="dist-bar-track">
                                        <div class="dist-bar-fill" style="width: ${pctInt}%;"></div>
                                    </div>
                                    <span class="dist-count">${starCount}</span>
                                </div>
                            </c:forEach>
                        </div>

                    </div>

                    <!-- BỘ LỌC ĐÁNH GIÁ (SAO & CÓ ẢNH) -->
                    <div class="reviews-filter-pills" id="reviewsFilterPills">
                        <button type="button" class="rev-filter-pill active" data-filter="all">
                            Tất cả (${reviewCount})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="5">
                            5 ⭐ (${ratingDist[4]})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="4">
                            4 ⭐ (${ratingDist[3]})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="3">
                            3 ⭐ (${ratingDist[2]})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="2">
                            2 ⭐ (${ratingDist[1]})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="1">
                            1 ⭐ (${ratingDist[0]})
                        </button>
                        <button type="button" class="rev-filter-pill" data-filter="image">
                            <i class="bi bi-camera-fill" style="color: #f59e0b;"></i> Có hình ảnh
                        </button>
                    </div>

                    <!-- Individual Review Cards -->
                    <div class="reviews-list" id="reviewsList">
                        <c:forEach var="review" items="${reviews}" varStatus="rs">
                            <div class="review-card ${rs.index >= 4 ? 'review-hidden' : ''}"
                                 data-review-index="${rs.index}"
                                 data-rating="${review.rating}"
                                 data-has-image="${not empty review.imageUrl ? 'true' : 'false'}">
                                <div class="review-card-header">
                                    <div class="review-avatar">
                                        <c:out value="${fn:substring(review.customerName, 0, 1)}" />
                                    </div>
                                    <div class="review-meta">
                                        <div class="review-author">
                                            <strong><c:out value="${review.customerName}" /></strong>
                                            <span class="review-verified-badge">
                                                <i class="bi bi-patch-check-fill"></i> Đã mua hàng
                                            </span>
                                        </div>
                                        <div class="review-stars">
                                            <c:forEach begin="1" end="5" var="s">
                                                <i class="bi ${s <= review.rating ? 'bi-star-fill star-filled' : 'bi-star star-empty'}"></i>
                                            </c:forEach>
                                            <span class="review-date">
                                                <fmt:formatDate value="${review.createdAt}" pattern="dd/MM/yyyy"/>
                                            </span>
                                        </div>
                                    </div>
                                </div>
                                <p class="review-text"><c:out value="${review.comment}" /></p>
                                <c:if test="${not empty review.imageUrl}">
                                    <div class="review-media-wrap"
                                         onclick="openReviewLightbox('${pageContext.request.contextPath}/uploads/images/${review.imageUrl}', '${pageContext.request.contextPath}/images/${review.imageUrl}')"
                                         title="Nhấn để phóng to xem ảnh"
                                         style="cursor: pointer;">
                                        <div style="position: relative; display: inline-block; border-radius: 10px; overflow: hidden; border: 2px solid #e2e8f0; line-height: 0;">
                                            <img src="${pageContext.request.contextPath}/uploads/images/${review.imageUrl}"
                                                 alt="Hình ảnh từ khách hàng"
                                                 class="review-user-img"
                                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/${review.imageUrl}';">
                                            <div class="review-img-hover-overlay" style="position: absolute; inset: 0; background: rgba(0,0,0,0.3); opacity: 0; transition: opacity 0.2s ease; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 22px;">
                                                <i class="bi bi-arrows-fullscreen"></i>
                                            </div>
                                        </div>
                                        <span class="review-media-badge" style="cursor: pointer;">
                                            <i class="bi bi-zoom-in" style="color: #f59e0b;"></i> Xem ảnh người mua
                                        </span>
                                    </div>
                                </c:if>

                                <!-- PHẢN HỒI CỦA SHOPDUCK -->
                                <c:if test="${not empty review.adminReply}">
                                    <div class="review-admin-reply" style="margin-top: 14px; padding: 12px 16px; background: #f0fdf4; border-left: 3.5px solid #10b981; border-radius: 4px 12px 12px 4px;">
                                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 4px;">
                                            <strong style="color: #047857; font-size: 13px; display: flex; align-items: center; gap: 6px;">
                                                <i class="bi bi-patch-check-fill" style="color: #10b981;"></i> Phản hồi từ ShopDuck
                                            </strong>
                                            <span style="font-size: 11.5px; color: #64748b;">
                                                <fmt:formatDate value="${review.replyAt}" pattern="dd/MM/yyyy"/>
                                            </span>
                                        </div>
                                        <p style="margin: 0; font-size: 13px; color: #1e293b; line-height: 1.5;"><c:out value="${review.adminReply}" /></p>
                                    </div>
                                </c:if>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- Show more reviews button -->
                    <c:if test="${reviewCount > 4}">
                        <div class="reviews-show-more-wrap">
                            <button type="button" class="reviews-show-more-btn" id="showMoreReviewsBtn">
                                <i class="bi bi-chevron-down"></i> Xem thêm ${reviewCount - 4} đánh giá
                            </button>
                        </div>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <div class="reviews-empty-state">
                        <i class="bi bi-chat-square-dots"></i>
                        <h3>Chưa có đánh giá nào</h3>
                        <p>Hãy là người đầu tiên đánh giá sản phẩm này! Chỉ cần mua hàng và bạn có thể viết đánh giá.</p>
                    </div>
                </c:otherwise>
            </c:choose>

            <!-- Review Form (Only for verified buyers) -->
            <c:if test="${canReview && !alreadyReviewed}">
                <div class="review-form-section" id="reviewFormSection">
                    <h3 class="review-form-title">
                        <i class="bi bi-pencil-square"></i> Viết đánh giá của bạn
                    </h3>
                    <form id="reviewForm" class="review-form" enctype="multipart/form-data">
                        <input type="hidden" name="productId" value="${product.id}" />

                        <div class="review-form-rating">
                            <label>Đánh giá sao:</label>
                            <div class="star-rating-input" id="starRatingInput">
                                <i class="bi bi-star" data-value="1"></i>
                                <i class="bi bi-star" data-value="2"></i>
                                <i class="bi bi-star" data-value="3"></i>
                                <i class="bi bi-star" data-value="4"></i>
                                <i class="bi bi-star" data-value="5"></i>
                            </div>
                            <input type="hidden" name="rating" id="ratingInput" value="0" />
                        </div>

                        <div class="review-form-comment">
                            <label for="reviewComment">Chia sẻ trải nghiệm của bạn:</label>
                            <textarea id="reviewComment" name="comment"
                                      placeholder="Chia sẻ cảm nhận của bạn về sản phẩm: chất liệu, form dáng, size vừa hay chật, giao hàng nhanh không... (tối thiểu 10 ký tự)"
                                      rows="4" minlength="10" required></textarea>
                        </div>

                        <!-- CHỌN ẢNH THỰC TẾ -->
                        <div class="review-form-image-upload" style="margin-bottom: 16px;">
                            <label style="display: block; font-size: 0.88rem; font-weight: 600; color: var(--pd-text-dark); margin-bottom: 6px;">
                                <i class="bi bi-camera-fill" style="color: #f59e0b;"></i> Thêm ảnh khi nhận hàng (tùy chọn):
                            </label>
                            <input type="file" id="reviewImageInput" name="reviewImage" accept="image/*" style="display: none;" onchange="previewDetailReviewImage(this)">
                            <button type="button" class="btn-choose-img" onclick="document.getElementById('reviewImageInput').click()"
                                    style="display: inline-flex; align-items: center; gap: 8px; padding: 8px 16px; border: 1.5px dashed #cbd5e1; border-radius: 8px; background: #f8fafc; color: #475569; font-size: 13px; font-weight: 600; cursor: pointer;">
                                <i class="bi bi-image"></i> Chọn ảnh từ thiết bị
                            </button>
                            <div id="detailReviewImgPreview" style="display: none; margin-top: 10px; position: relative; width: fit-content;">
                                <img id="detailPreviewImgTag" src="" alt="Xem trước ảnh" style="max-width: 120px; max-height: 120px; border-radius: 8px; border: 1px solid #cbd5e1; object-fit: cover;">
                                <button type="button" onclick="removeDetailReviewImage()" style="position: absolute; top: -6px; right: -6px; background: #ef4444; color: #fff; border: none; border-radius: 50%; width: 22px; height: 22px; font-size: 11px; cursor: pointer; display: flex; align-items: center; justify-content: center;">&times;</button>
                            </div>
                        </div>

                        <button type="submit" class="review-submit-btn" id="submitReviewBtn">
                            <i class="bi bi-send-fill"></i> Gửi đánh giá
                        </button>
                    </form>
                </div>
            </c:if>

            <c:if test="${alreadyReviewed}">
                <div class="review-already-done">
                    <i class="bi bi-check-circle-fill"></i>
                    Bạn đã đánh giá sản phẩm này. Cảm ơn bạn đã chia sẻ trải nghiệm! ❤️
                </div>
            </c:if>

            <c:if test="${!canReview && !alreadyReviewed}">
                <div class="review-guest-banner" style="margin-top: 32px; padding: 20px 24px; background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); border: 1.5px dashed #cbd5e1; border-radius: 16px; display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap;">
                    <div style="display: flex; align-items: center; gap: 14px;">
                        <div style="width: 44px; height: 44px; border-radius: 50%; background: #e0f2fe; color: #0284c7; display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0;">
                            <i class="bi bi-shield-check"></i>
                        </div>
                        <div>
                            <strong style="color: #0f172a; font-size: 15px; display: block; margin-bottom: 2px;">Chính sách đánh giá từ người mua</strong>
                            <span style="color: #64748b; font-size: 13px;">Chỉ khách hàng đã đặt mua và nhận sản phẩm này thành công mới có thể gửi đánh giá & hình ảnh.</span>
                        </div>
                    </div>
                    <c:choose>
                        <c:when test="${empty sessionScope.customerId}">
                            <a href="${pageContext.request.contextPath}/login" style="padding: 9px 18px; background: #0f172a; color: #fff; border-radius: 8px; font-size: 13px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 6px;">
                                <i class="bi bi-box-arrow-in-right"></i> Đăng nhập ngay
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/customer/orders" style="padding: 9px 18px; background: #2563eb; color: #fff; border-radius: 8px; font-size: 13px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 6px;">
                                <i class="bi bi-bag-check"></i> Xem đơn hàng của tôi
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </c:if>

        </div>
    </section>

    <!-- LIGHTBOX MODAL XEM ẢNH ĐÁNH GIÁ (NÂNG CẤP XEM ẢNH SẮC NÉT & ĐÓNG DỄ DÀNG) -->
    <div id="reviewLightboxModal" style="display: none; position: fixed; inset: 0; background: rgba(0, 0, 0, 0.88); z-index: 999999; align-items: center; justify-content: center; backdrop-filter: blur(6px); cursor: zoom-out;" onclick="closeReviewLightbox()">
        <div style="position: relative; max-width: 90vw; max-height: 90vh; text-align: center; cursor: default;" onclick="event.stopPropagation()">
            <button type="button" onclick="closeReviewLightbox()" style="position: absolute; top: -16px; right: -16px; width: 40px; height: 40px; border-radius: 50%; background: #ef4444; color: #fff; border: 2.5px solid #fff; font-size: 22px; font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 16px rgba(0,0,0,0.4); z-index: 10;">&times;</button>
            <img id="reviewLightboxImg" src="" alt="Ảnh đánh giá phóng to" style="max-width: 85vw; max-height: 80vh; border-radius: 12px; box-shadow: 0 12px 40px rgba(0,0,0,0.6); object-fit: contain; border: 2px solid rgba(255,255,255,0.2); background: #0f172a;">
            <div style="color: #f1f5f9; font-size: 14px; margin-top: 12px; font-weight: 600; display: flex; align-items: center; justify-content: center; gap: 6px;">
                <i class="bi bi-camera-fill" style="color: #f59e0b;"></i> Ảnh từ người mua
            </div>
        </div>
    </div>

    <!-- Lightbox functions defined in product-detail.js (loaded later) -->


    <!-- ==================================================
         MODAL TƯ VẤN & HƯỚNG DẪN CHỌN SIZE CAO CẤP
    ================================================== -->
    <div class="size-modal-backdrop" id="sizeGuideModal" aria-hidden="true" data-default-tab="${isShoes ? 'tab-giay' : (isPants ? 'tab-quan' : 'tab-ao')}">
        <div class="size-modal-dialog">
            <div class="size-modal-content">
                <!-- Header -->
                <div class="size-modal-header">
                    <div class="size-modal-header-info">
                        <div class="size-icon-badge">
                            <i class="bi bi-rulers"></i>
                        </div>
                        <div>
                            <h3 class="size-modal-title">Bảng Size Chuẩn & Gợi Ý Size Thông Minh</h3>
                            <p class="size-modal-subtitle">Chuẩn form dáng vóc người Việt Nam • Đổi size miễn phí 15 ngày tận nhà</p>
                        </div>
                    </div>
                    <button type="button" class="size-modal-close" id="closeSizeGuideBtn" aria-label="Đóng">
                        <i class="bi bi-x-lg"></i>
                    </button>
                </div>

                <!-- Tabs Navigation -->
                <div class="size-modal-tabs">
                    <button type="button" class="size-tab-btn ${(!isShoes && !isPants) ? 'active' : ''}" data-target="tab-ao">
                        <i class="bi bi-person-standing"></i> Size Chữ (Áo &amp; Quần Nỉ / Nữ / Short)
                    </button>
                    <button type="button" class="size-tab-btn ${isPants ? 'active' : ''}" data-target="tab-quan">
                        <i class="bi bi-columns-gap"></i> Quần Size Số (Jean, Tây, Kaki)
                    </button>
                    <button type="button" class="size-tab-btn ${isShoes ? 'active' : ''}" data-target="tab-giay">
                        <i class="bi bi-boot"></i> Giày &amp; Sneaker
                    </button>
                </div>

                <!-- Body with Tab Panels -->
                <div class="size-modal-body">
                    <!-- TAB 1: ÁO NAM -->
                    <div class="size-tab-pane ${(!isShoes && !isPants) ? 'active' : ''}" id="tab-ao">
                        <!-- Smart Estimator -->
                        <div class="size-calculator-box">
                            <div class="calc-header">
                                <span class="calc-tag"><i class="bi bi-magic"></i> Gợi ý size tức thì</span>
                                <span class="calc-desc">Nhập chiều cao & cân nặng để hệ thống đề xuất size vừa vặn nhất:</span>
                            </div>
                            <div class="calc-form-row">
                                <div class="calc-input-group">
                                    <label for="calcShirtHeight">Chiều cao (cm)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcShirtHeight" placeholder="VD: 172" min="140" max="210" value="170">
                                        <span class="calc-unit">cm</span>
                                    </div>
                                </div>
                                <div class="calc-input-group">
                                    <label for="calcShirtWeight">Cân nặng (kg)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcShirtWeight" placeholder="VD: 65" min="40" max="130" value="62">
                                        <span class="calc-unit">kg</span>
                                    </div>
                                </div>
                                <div class="calc-input-group">
                                    <label for="calcShirtFit">Thói quen mặc</label>
                                    <select id="calcShirtFit">
                                        <option value="fit">Vừa vặn (Regular Fit)</option>
                                        <option value="loose">Rộng rãi (Oversize / Thoải mái)</option>
                                    </select>
                                </div>
                                <div class="calc-btn-group">
                                    <button type="button" class="calc-submit-btn" id="btnCalculateShirt">
                                        <i class="bi bi-check2-circle"></i> Xem gợi ý size
                                    </button>
                                </div>
                            </div>
                            <!-- Result Card -->
                            <div class="calc-result-card" id="shirtResultCard" style="display: flex;">
                                <div class="calc-result-badge">
                                    <span>Gợi ý cho bạn</span>
                                    <strong id="shirtRecommendedSize">SIZE M</strong>
                                </div>
                                <div class="calc-result-text">
                                    <p id="shirtRecommendationNote">Form Regular vừa vặn, tôn dáng vai và ngực chuẩn nam tính.</p>
                                    <button type="button" class="apply-size-btn" data-apply-size="M" id="btnApplyShirtSize">
                                        <i class="bi bi-bag-check"></i> Áp dụng Size này ngay
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Detailed Table -->
                        <div class="size-table-wrapper">
                            <h4 class="table-section-title"><i class="bi bi-table"></i> Bảng thông số chi tiết (Size S – XXL)</h4>
                            <table class="size-guide-table">
                                <thead>
                                    <tr>
                                        <th>Kích thước</th>
                                        <th>Chiều cao (cm)</th>
                                        <th>Cân nặng (kg)</th>
                                        <th>Rộng vai (cm)</th>
                                        <th>Vòng ngực (cm)</th>
                                        <th>Dài áo (cm)</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td><strong class="size-badge-pill">S</strong></td>
                                        <td>155 – 164</td>
                                        <td>45 – 54</td>
                                        <td>42</td>
                                        <td>92 – 96</td>
                                        <td>66</td>
                                    </tr>
                                    <tr class="highlight-row">
                                        <td><strong class="size-badge-pill highlight">M</strong></td>
                                        <td>165 – 172</td>
                                        <td>55 – 65</td>
                                        <td>44</td>
                                        <td>96 – 100</td>
                                        <td>68</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">L</strong></td>
                                        <td>170 – 178</td>
                                        <td>66 – 75</td>
                                        <td>46</td>
                                        <td>100 – 106</td>
                                        <td>70</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">XL</strong></td>
                                        <td>175 – 184</td>
                                        <td>76 – 85</td>
                                        <td>48</td>
                                        <td>106 – 112</td>
                                        <td>72</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">XXL</strong></td>
                                        <td>180 – 190</td>
                                        <td>86 – 95</td>
                                        <td>50</td>
                                        <td>112 – 118</td>
                                        <td>74</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- TAB 2: QUẦN NAM -->
                    <div class="size-tab-pane ${isPants ? 'active' : ''}" id="tab-quan">
                        <!-- Smart Estimator -->
                        <div class="size-calculator-box">
                            <div class="calc-header">
                                <span class="calc-tag"><i class="bi bi-magic"></i> Gợi ý size quần</span>
                                <span class="calc-desc">Nhập số đo để tìm size quần tôn dáng chân và vòng bụng êm ái:</span>
                            </div>
                            <div class="calc-form-row">
                                <div class="calc-input-group">
                                    <label for="calcPantHeight">Chiều cao (cm)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcPantHeight" placeholder="VD: 172" min="140" max="210" value="172">
                                        <span class="calc-unit">cm</span>
                                    </div>
                                </div>
                                <div class="calc-input-group">
                                    <label for="calcPantWeight">Cân nặng (kg)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcPantWeight" placeholder="VD: 65" min="40" max="130" value="65">
                                        <span class="calc-unit">kg</span>
                                    </div>
                                </div>
                                <div class="calc-input-group">
                                    <label for="calcPantWaist">Vòng eo/bụng (cm - nếu biết)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcPantWaist" placeholder="VD: 78" min="60" max="120">
                                        <span class="calc-unit">cm</span>
                                    </div>
                                </div>
                                <div class="calc-btn-group">
                                    <button type="button" class="calc-submit-btn" id="btnCalculatePant">
                                        <i class="bi bi-check2-circle"></i> Xem gợi ý size
                                    </button>
                                </div>
                            </div>
                            <!-- Result Card -->
                            <div class="calc-result-card" id="pantResultCard" style="display: flex;">
                                <div class="calc-result-badge">
                                    <span>Gợi ý cho bạn</span>
                                    <strong id="pantRecommendedSize">SIZE 31</strong>
                                </div>
                                <div class="calc-result-text">
                                    <p id="pantRecommendationNote">Vừa vặn vòng lưng 76-79cm, chiều dài chạm mắt cá chân gọn gàng.</p>
                                    <button type="button" class="apply-size-btn" data-apply-size="31" id="btnApplyPantSize">
                                        <i class="bi bi-bag-check"></i> Áp dụng Size này ngay
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Detailed Table -->
                        <div class="size-table-wrapper">
                            <h4 class="table-section-title"><i class="bi bi-table"></i> Bảng thông số chi tiết quần nam</h4>
                            <table class="size-guide-table">
                                <thead>
                                    <tr>
                                        <th>Size Số</th>
                                        <th>Tương Đương</th>
                                        <th>Cân nặng (kg)</th>
                                        <th>Chiều cao (cm)</th>
                                        <th>Vòng eo/bụng (cm)</th>
                                        <th>Dài quần (cm)</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td><strong class="size-badge-pill">28 – 29</strong></td>
                                        <td>S</td>
                                        <td>45 – 54</td>
                                        <td>155 – 165</td>
                                        <td>70 – 74</td>
                                        <td>94 – 96</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">30</strong></td>
                                        <td>M</td>
                                        <td>55 – 60</td>
                                        <td>165 – 170</td>
                                        <td>74 – 77</td>
                                        <td>96 – 98</td>
                                    </tr>
                                    <tr class="highlight-row">
                                        <td><strong class="size-badge-pill highlight">31</strong></td>
                                        <td>M – L</td>
                                        <td>60 – 66</td>
                                        <td>168 – 174</td>
                                        <td>77 – 80</td>
                                        <td>98 – 100</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">32</strong></td>
                                        <td>L</td>
                                        <td>67 – 72</td>
                                        <td>170 – 176</td>
                                        <td>80 – 83</td>
                                        <td>100 – 102</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">33</strong></td>
                                        <td>L – XL</td>
                                        <td>72 – 77</td>
                                        <td>173 – 179</td>
                                        <td>83 – 86</td>
                                        <td>101 – 103</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">34 – 35</strong></td>
                                        <td>XL</td>
                                        <td>78 – 88</td>
                                        <td>175 – 185</td>
                                        <td>87 – 92</td>
                                        <td>103 – 105</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- TAB 3: GIÀY / SNEAKER NAM -->
                    <div class="size-tab-pane ${isShoes ? 'active' : ''}" id="tab-giay">
                        <!-- Smart Estimator -->
                        <div class="size-calculator-box">
                            <div class="calc-header">
                                <span class="calc-tag"><i class="bi bi-magic"></i> Gợi ý size giày chuẩn bàn chân</span>
                                <span class="calc-desc">Nhập chiều dài bàn chân để chọn size vừa vặn, không đau mũi chân:</span>
                            </div>
                            <div class="calc-form-row">
                                <div class="calc-input-group">
                                    <label for="calcShoeFootLength">Chiều dài bàn chân (cm)</label>
                                    <div class="calc-input-wrapper">
                                        <input type="number" id="calcShoeFootLength" placeholder="VD: 25.0" min="22" max="30" step="0.1" value="25.0">
                                        <span class="calc-unit">cm</span>
                                    </div>
                                </div>
                                <div class="calc-input-group">
                                    <label for="calcShoeShape">Dáng bàn chân</label>
                                    <select id="calcShoeShape">
                                        <option value="normal">Bình thường / Thon gọn</option>
                                        <option value="wide">Mu bàn chân dày / Bè ngang (+1 size)</option>
                                    </select>
                                </div>
                                <div class="calc-btn-group">
                                    <button type="button" class="calc-submit-btn" id="btnCalculateShoe">
                                        <i class="bi bi-check2-circle"></i> Xem gợi ý size giày
                                    </button>
                                </div>
                            </div>
                            <!-- Result Card -->
                            <div class="calc-result-card" id="shoeResultCard" style="display: flex;">
                                <div class="calc-result-badge">
                                    <span>Gợi ý cho bạn</span>
                                    <strong id="shoeRecommendedSize">SIZE 40</strong>
                                </div>
                                <div class="calc-result-text">
                                    <p id="shoeRecommendationNote">Chiều dài chân 25.0cm đi size 40 chuẩn êm ái, ôm gót chân chắc chắn.</p>
                                    <button type="button" class="apply-size-btn" data-apply-size="40" id="btnApplyShoeSize">
                                        <i class="bi bi-bag-check"></i> Áp dụng Size này ngay
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Detailed Table -->
                        <div class="size-table-wrapper">
                            <h4 class="table-section-title"><i class="bi bi-table"></i> Bảng quy đổi size giày nam (EU / VN / US)</h4>
                            <table class="size-guide-table">
                                <thead>
                                    <tr>
                                        <th>Size VN / EU</th>
                                        <th>Chiều dài bàn chân</th>
                                        <th>Chiều rộng bàn chân</th>
                                        <th>Size US</th>
                                        <th>Size UK</th>
                                        <th>Ghi chú form</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td><strong class="size-badge-pill">38</strong></td>
                                        <td>23.5 – 24.0 cm</td>
                                        <td>~9.0 cm</td>
                                        <td>6.0</td>
                                        <td>5.5</td>
                                        <td>Chân nhỏ gọn</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">39</strong></td>
                                        <td>24.0 – 24.5 cm</td>
                                        <td>~9.2 cm</td>
                                        <td>6.5</td>
                                        <td>6.0</td>
                                        <td>Chuẩn êm</td>
                                    </tr>
                                    <tr class="highlight-row">
                                        <td><strong class="size-badge-pill highlight">40</strong></td>
                                        <td>24.5 – 25.0 cm</td>
                                        <td>~9.5 cm</td>
                                        <td>7.0 – 7.5</td>
                                        <td>6.5 – 7.0</td>
                                        <td>Bán chạy nhất</td>
                                    </tr>
                                    <tr class="highlight-row">
                                        <td><strong class="size-badge-pill highlight">41</strong></td>
                                        <td>25.0 – 25.5 cm</td>
                                        <td>~9.8 cm</td>
                                        <td>8.0</td>
                                        <td>7.5</td>
                                        <td>Bán chạy nhất</td>
                                    </tr>
                                    <tr class="highlight-row">
                                        <td><strong class="size-badge-pill highlight">42</strong></td>
                                        <td>25.5 – 26.0 cm</td>
                                        <td>~10.0 cm</td>
                                        <td>8.5 – 9.0</td>
                                        <td>8.0</td>
                                        <td>Bán chạy nhất</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">43</strong></td>
                                        <td>26.0 – 26.5 cm</td>
                                        <td>~10.3 cm</td>
                                        <td>9.5</td>
                                        <td>9.0</td>
                                        <td>Chân to dài</td>
                                    </tr>
                                    <tr>
                                        <td><strong class="size-badge-pill">44</strong></td>
                                        <td>26.5 – 27.5 cm</td>
                                        <td>~10.6 cm</td>
                                        <td>10.0 – 10.5</td>
                                        <td>9.5 – 10.0</td>
                                        <td>Chân ngoại cỡ</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>

                        <!-- 3 Steps Measuring Guide -->
                        <div class="shoe-measure-steps">
                            <h5 class="steps-title"><i class="bi bi-info-circle-fill"></i> 3 Bước đo chiều dài bàn chân chính xác tại nhà:</h5>
                            <div class="steps-grid">
                                <div class="step-card">
                                    <div class="step-num">1</div>
                                    <p><strong>Đặt chân lên giấy:</strong> Đặt tờ giấy A4 phẳng dưới sàn, đặt bàn chân lên và tựa gót chân chạm nhẹ vào tường.</p>
                                </div>
                                <div class="step-card">
                                    <div class="step-num">2</div>
                                    <p><strong>Đánh dấu mũi chân:</strong> Dùng bút chì dựng thẳng đứng và gạch 1 đường tại điểm xa nhất của ngón chân dài nhất.</p>
                                </div>
                                <div class="step-card">
                                    <div class="step-num">3</div>
                                    <p><strong>Đo khoảng cách (cm):</strong> Dùng thước đo từ mép tường (gót chân) đến vạch bút vừa kẻ để biết chiều dài chuẩn.</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Footer Note & Quick Chat Action -->
                <div class="size-modal-footer">
                    <div class="footer-guarantee">
                        <i class="bi bi-shield-check"></i>
                        <span><strong>Cam kết đổi size 15 ngày tận nơi:</strong> Nếu sản phẩm nhận được mặc hay mang không vừa, ShopDuck sẽ gửi đổi tận nơi hoàn toàn miễn phí cho bạn.</span>
                    </div>
                    <button type="button" class="btn-ask-bot-size" id="btnAskBotSize">
                        <i class="bi bi-chat-dots-fill"></i> Chat với Chuyên viên tư vấn
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- ==================================================
         FULLSCREEN LIGHTBOX MODAL
    ================================================== -->
    <div class="lightbox-modal" id="lightboxModal">
        <button type="button" class="lightbox-close-btn" id="lightboxCloseBtn" title="Đóng">
            <i class="bi bi-x-lg"></i>
        </button>
        <button type="button" class="lightbox-nav-btn lightbox-nav-prev" id="lightboxPrevBtn" title="Ảnh trước">
            <i class="bi bi-chevron-left"></i>
        </button>
        <button type="button" class="lightbox-nav-btn lightbox-nav-next" id="lightboxNextBtn" title="Ảnh tiếp">
            <i class="bi bi-chevron-right"></i>
        </button>
        <div class="lightbox-content">
            <img id="lightboxImage" src="" alt="Phóng to ảnh sản phẩm">
        </div>
    </div>

    <!-- FOOTER -->
    <jsp:include page="/includes/footer.jsp" />

    <!-- JAVASCRIPT -->
    <script src="${pageContext.request.contextPath}/js/product-detail.js?v=<%= System.currentTimeMillis() %>"></script>
    <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

    <!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
    <jsp:include page="/includes/chat-widget.jsp" />

</body>

</html>
