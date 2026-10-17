<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<%--
    Guard: nếu truy cập trực tiếp /products.jsp (không qua ProductsServlet),
    attribute "dataLoaded" sẽ không tồn tại - lúc đó chuyển hướng sang
    /products để servlet chạy và nạp dữ liệu thật từ DB.
--%>
<c:if test="${empty requestScope.dataLoaded}">
    <c:redirect url="/products"/>
</c:if>

<%
    // Äáº£m báº£o luÃ´n cÃ³ danh sÃ¡ch danh má»¥c lá»›n (cha) Ä‘á»ƒ hiá»ƒn thá»‹ trÃªn bá»™ lá»c
    if (request.getAttribute("parentCategories") == null || ((java.util.List<?>) request.getAttribute("parentCategories")).isEmpty()) {
        try {
            request.setAttribute("parentCategories", new com.shopduck.dao.CategoryDAO().getParentCategories());
        } catch (Exception ignored) {}
    }
%>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sản phẩm - ShopDuck</title>
    <!-- Brand Favicon -->
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/logo/shopduck-icon.svg">

    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS chính & CSS sản phẩm -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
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
        <a href="${pageContext.request.contextPath}/" class="logo" title="ShopDuck - Thời Trang Nam Hiện Đại">
            <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
        </a>

        <!-- MENU -->
        <nav class="main-nav" id="mainNav">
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

            <!-- SEARCH -->
            <form class="header-search-form" id="headerSearchForm"
                action="${pageContext.request.contextPath}/products" method="get">
                <i class="bi bi-search search-icon"></i>
                <input type="text" name="search" id="headerSearchInput" class="header-search-input"
                    placeholder="Tìm sản phẩm..." value="${searchKeyword}">
                <button type="submit" class="search-submit-btn" title="Tìm kiếm">
                    <i class="bi bi-arrow-right-short"></i>
                </button>
            </form>

            <!-- ACCOUNT -->
            <jsp:include page="/includes/header-user.jsp" />

            <!-- CART -->
            <a href="${pageContext.request.contextPath}/cart" class="cart-link" title="Giỏ hàng">
                <i class="bi bi-bag"></i>
                <span class="cart-badge">
                    ${sessionScope.cart != null ? sessionScope.cart.totalQuantity : 0}
                </span>
            </a>

        </div>

    </div>
</header>

<!-- ==================================================
     MAIN
================================================== -->
<main>

    <!-- BREADCRUMB -->
    <section class="products-breadcrumb">
        <div class="products-container">
            <a href="${pageContext.request.contextPath}/"><i class="bi bi-house-door"></i> Trang chủ</a>
            <i class="bi bi-chevron-right breadcrumb-dot"></i>
            <span class="breadcrumb-current">Sản phẩm</span>
        </div>
    </section>

    <!-- ==================================================
         TITLE
    ================================================== -->
    <section class="products-heading">
        <div class="products-container">
            <div class="section-tag-badge">
                <i class="bi bi-stars"></i> SHOPDUCK COLLECTION
            </div>
            <h1>
                <c:choose>
                    <c:when test="${not empty searchKeyword}">
                        Kết quả tìm kiếm: "${searchKeyword}"
                    </c:when>
                    <c:otherwise>
                        Tất Cả Sản Phẩm
                    </c:otherwise>
                </c:choose>
            </h1>
            <p class="products-heading-sub">
                Khám phá những thiết kế thời trang hiện đại, nâng tầm phong cách cùng ShopDuck
            </p>
        </div>
    </section>



    <!-- ==================================================
         FILTER
    ================================================== -->

    <section class="products-section">

        <div class="products-container">


            <div class="products-toolbar">


                <!-- CATEGORY -->

                <div class="category-filter">


                    <button
                        class="category-btn active"
                        data-category="all">

                        Tất cả

                    </button>


                    <c:forEach var="cat" items="${parentCategories}">

                        <button
                            class="category-btn"
                            data-category="${cat.id}">

                            <c:out value="${cat.name}"/>

                        </button>

                    </c:forEach>


                </div>



                <!-- SEARCH -->

                <form
                    class="product-search-box"
                    action="${pageContext.request.contextPath}/products"
                    method="get">

                    <i class="bi bi-search"></i>


                    <input
                        type="text"
                        name="search"
                        id="productSearch"
                        placeholder="Tìm sản phẩm..."
                        value="${searchKeyword}">

                </form>


            </div>

            <!-- BỘ LỌC GIÁ & SẮP XẾP -->
            <div class="advanced-filter-panel">
                <!-- COLOR FILTER -->
                <div class="filter-group">
                    <span class="filter-label"><i class="bi bi-palette-fill"></i> Màu sắc:</span>
                    <div class="filter-options color-filter">
                        <button type="button" class="filter-pill ${empty selectedColor ? 'active' : ''}" data-color-val="all">Tất cả</button>
                        <button type="button" class="filter-pill ${selectedColor == 'be' ? 'active' : ''}" data-color-val="be"><span style="display:inline-block; width:10px; height:10px; border-radius:50%; background:#fef3c7; border:1px solid #d1d5db; margin-right:4px;"></span>Be</button>
                        <button type="button" class="filter-pill ${selectedColor == 'đen' || selectedColor == 'den' ? 'active' : ''}" data-color-val="đen"><span style="display:inline-block; width:10px; height:10px; border-radius:50%; background:#111827; margin-right:4px;"></span>Đen</button>
                        <button type="button" class="filter-pill ${selectedColor == 'trắng' || selectedColor == 'trang' ? 'active' : ''}" data-color-val="trắng"><span style="display:inline-block; width:10px; height:10px; border-radius:50%; background:#f8fafc; border:1px solid #d1d5db; margin-right:4px;"></span>Trắng</button>
                        <button type="button" class="filter-pill ${selectedColor == 'hồng' || selectedColor == 'hong' ? 'active' : ''}" data-color-val="hồng"><span style="display:inline-block; width:10px; height:10px; border-radius:50%; background:#f472b6; margin-right:4px;"></span>Hồng</button>
                        <button type="button" class="filter-pill ${selectedColor == 'xanh' ? 'active' : ''}" data-color-val="xanh"><span style="display:inline-block; width:10px; height:10px; border-radius:50%; background:#2563eb; margin-right:4px;"></span>Xanh</button>
                    </div>
                </div>

                <!-- PRICE FILTER -->
                <div class="filter-group">
                    <span class="filter-label"><i class="bi bi-tag-fill"></i> Mức giá:</span>
                    <div class="filter-options price-filter">
                        <button type="button" class="filter-pill active" data-price-range="all">Tất cả</button>
                        <button type="button" class="filter-pill" data-price-range="under200">&lt; 200k</button>
                        <button type="button" class="filter-pill" data-price-range="200to500">200k - 500k</button>
                        <button type="button" class="filter-pill" data-price-range="above500">&gt; 500k</button>
                    </div>
                </div>

                <!-- SORT & RESET -->
                <div class="filter-group filter-group-actions" style="margin-left: auto;">
                    <span class="filter-label"><i class="bi bi-sort-down"></i> Sắp xếp:</span>
                    <select id="productSort" class="filter-select">
                        <option value="newest">Mới nhất</option>
                        <option value="priceAsc">Giá: Thấp đến Cao</option>
                        <option value="priceDesc">Giá: Cao đến Thấp</option>
                        <option value="nameAsc">Tên: A - Z</option>
                    </select>
                    <button type="button" id="resetFilterBtn" class="btn-reset-filters" title="Đặt lại tất cả bộ lọc">
                        <i class="bi bi-arrow-counterclockwise"></i> Đặt lại
                    </button>
                </div>
            </div>

            <!-- ==================================================
                 PRODUCT GRID
            ================================================== -->

            <div
    class="product-grid"
    id="productGrid">


    <c:forEach var="product" items="${products}">

        <article
            class="product-card ${product.stock <= 0 ? 'out-of-stock-card' : ''}"
            data-category="${product.categoryId}"
            data-name="${fn:toLowerCase(product.name)}"
            data-code="${fn:toLowerCase(product.code)}"
            data-supplier="${fn:toLowerCase(product.supplierName)}"
            data-category-name="${fn:toLowerCase(product.categoryName)}"
            data-subcategory-name="${fn:toLowerCase(product.subCategoryName)}"
            data-price="${product.price}"
            data-id="${product.id}"
            data-stock="${product.stock}"
            data-colors="<c:forEach var='col' items='${productColorsMap[product.id]}'>${fn:toLowerCase(col)} </c:forEach>"
            data-description="${fn:toLowerCase(product.description)}">


            <div class="product-image">

                <a href="${pageContext.request.contextPath}/product-detail?id=${product.id}">

                    <c:choose>
                        <c:when test="${not empty product.image}">
                            <img
                                src="${pageContext.request.contextPath}/images/${product.image}"
                                alt="${product.name}"
                                loading="lazy"
                                onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                        </c:when>
                        <c:otherwise>
                            <img
                                src="${pageContext.request.contextPath}/images/no-image.png"
                                alt="${product.name}"
                                loading="lazy">
                        </c:otherwise>
                    </c:choose>

                </a>


                <c:if test="${product.stock gt 0 and product.stock le 10}">
                    <span class="product-label">
                        <i class="bi bi-fire"></i> SẮP HẾT
                    </span>
                </c:if>

                <button
                    class="product-cart"
                    type="button"
                    title="Thêm vào giỏ hàng"
                    data-product-id="${product.id}"
                    ${product.stock <= 0 ? 'disabled' : ''}>
                    <i class="bi bi-bag-plus"></i>
                </button>

            </div>

            <div class="product-info">
                <p class="product-category">
                    <c:out value="${product.categoryName}" default="Chưa phân loại"/>
                </p>

                <a href="${pageContext.request.contextPath}/product-detail?id=${product.id}">
                    <h3>${product.name}</h3>
                </a>

                <c:set var="rateData" value="${ratingMap[product.id]}" />
                <div class="product-rating-row" style="display: flex; align-items: center; gap: 6px; font-size: 12px; margin: 3px 0 6px;">
                    <c:choose>
                        <c:when test="${not empty rateData && rateData[1] > 0}">
                            <span style="color: #f59e0b; display: inline-flex; align-items: center; gap: 3px; font-weight: 700;">
                                <i class="bi bi-star-fill"></i> <fmt:formatNumber value="${rateData[0]}" maxFractionDigits="1" />
                            </span>
                            <span style="color: #94a3b8; font-size: 11.5px;">(<fmt:formatNumber value="${rateData[1]}" maxFractionDigits="0" />)</span>
                        </c:when>
                        <c:otherwise>
                            <span style="color: #cbd5e1; font-size: 11.5px; display: inline-flex; align-items: center; gap: 3px;">
                                <i class="bi bi-star"></i> Mới
                            </span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="product-bottom">
                    <strong>
                        <fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/>₫
                    </strong>

                    <a href="${pageContext.request.contextPath}/product-detail?id=${product.id}">
                        Chi tiết <i class="bi bi-arrow-right-short"></i>
                    </a>
                </div>

                <div class="product-stock">
                    <c:choose>
                        <c:when test="${product.stock gt 10}">
                            <span class="in-stock">
                                <i class="bi bi-check2-circle"></i> Còn hàng (${product.stock})
                            </span>
                        </c:when>
                        <c:when test="${product.stock gt 0}">
                            <span class="in-stock low-stock" style="color: #d97706; font-weight: 600;">
                                <i class="bi bi-exclamation-triangle-fill"></i> Sắp hết (${product.stock})
                            </span>
                        </c:when>
                        <c:otherwise>
                            <span class="out-of-stock">
                                <i class="bi bi-x-circle"></i> Hết hàng
                            </span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

        </article>

    </c:forEach>

</div>

            <!-- NO PRODUCT IN DB -->
            <c:if test="${empty products}">
                <div class="no-product" style="display:flex;">
                    <i class="bi bi-search"></i>
                    <h3>Chưa có sản phẩm nào</h3>
                </div>
            </c:if>

            <!-- NO RESULT (khi tìm kiếm/lọc không khớp - JS điều khiển hiện/ẩn) -->
            <div class="no-product" id="noProduct">
                <i class="bi bi-search"></i>
                <h3>Không tìm thấy sản phẩm</h3>
                <p>Hãy thử từ khóa hoặc danh mục khác.</p>
            </div>

        </div>

    </section>

</main>

<!-- =====================================================
     FOOTER (LUXURY MODERN BRAND FOOTER)
===================================================== -->
<footer class="main-footer" id="contact">
    <div class="container-shopduck">
        <div class="footer-grid">

            <!-- ABOUT & BRAND -->
            <div class="footer-column footer-col-brand">
                <a href="${pageContext.request.contextPath}/" class="footer-brand-logo" title="ShopDuck - Thời Trang Nam Hiện Đại">
                    <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo-white.svg" alt="ShopDuck" class="footer-logo-img" onerror="this.onerror=null;this.parentElement.innerHTML='<span class=\'footer-logo-fallback\'>SHOP<span class=\'logo-duck\'>DUCK</span></span>';">
                </a>

                <p class="footer-description">
                    ShopDuck mang đến những sản phẩm thời trang hiện đại dành cho phong cách riêng của bạn. Đẳng cấp, tự tin và lịch lãm.
                </p>

                <div class="footer-contact-mini">
                    <div class="contact-mini-item">
                        <i class="bi bi-geo-alt-fill"></i>
                        <span>Cầu Giấy, Hà Nội & Quận 1, TP. Hồ Chí Minh</span>
                    </div>
                    <div class="contact-mini-item">
                        <i class="bi bi-clock-fill"></i>
                        <span>08:30 - 22:00 (Tất cả các ngày trong tuần)</span>
                    </div>
                </div>

                <!-- SOCIAL MEDIA -->
                <div class="footer-social-wrap">
                    <a href="https://web.facebook.com/mthnh.cong?_rdc=1&_rdr#" target="_blank" rel="noopener noreferrer" class="social-icon-btn facebook" title="Facebook ShopDuck">
                        <i class="bi bi-facebook"></i>
                    </a>
                    <a href="https://zalo.me/0774329190/" target="_blank" rel="noopener noreferrer" class="social-icon-btn zalo" title="Zalo Official">
                        <i class="bi bi-chat-dots-fill"></i>
                    </a>
                    <a href="tel:0774329190" class="social-icon-btn hotline" title="Hotline tư vấn">
                        <i class="bi bi-telephone-fill"></i>
                    </a>
                    <a href="mailto:support@shopduck.com" class="social-icon-btn email" title="Email liên hệ">
                        <i class="bi bi-envelope-fill"></i>
                    </a>
                </div>
            </div>

            <!-- SHOPPING -->
            <div class="footer-column">
                <h4 class="footer-heading">MUA SẮM</h4>
                <ul class="footer-links-list">
                    <li><a href="${pageContext.request.contextPath}/products"><i class="bi bi-chevron-right"></i> Tất cả sản phẩm</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?category=ao"><i class="bi bi-chevron-right"></i> Áo thun & Polo</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?category=quan"><i class="bi bi-chevron-right"></i> Quần short & Kaki</a></li>
                    <li><a href="${pageContext.request.contextPath}/promotions"><i class="bi bi-chevron-right"></i> Ưu đãi & Giảm giá <span class="footer-badge-hot">HOT</span></a></li>
                    <li><a href="${pageContext.request.contextPath}/about"><i class="bi bi-chevron-right"></i> Về thương hiệu</a></li>
                </ul>
            </div>

            <!-- SUPPORT & POLICY -->
            <div class="footer-column">
                <h4 class="footer-heading">HỖ TRỢ</h4>
                <ul class="footer-links-list">
                    <li><a href="${pageContext.request.contextPath}/policy?topic=shipping"><i class="bi bi-chevron-right"></i> Chính sách vận chuyển</a></li>
                    <li><a href="${pageContext.request.contextPath}/policy?topic=returns"><i class="bi bi-chevron-right"></i> Chính sách đổi trả 15 ngày</a></li>
                    <li><a href="${pageContext.request.contextPath}/policy?topic=faq"><i class="bi bi-chevron-right"></i> Câu hỏi thường gặp (FAQ)</a></li>
                    <li><a href="${pageContext.request.contextPath}/contact"><i class="bi bi-chevron-right"></i> Hướng dẫn chọn size</a></li>
                    <li><a href="${pageContext.request.contextPath}/customer/orders"><i class="bi bi-chevron-right"></i> Tra cứu đơn hàng</a></li>
                </ul>
            </div>

            <!-- CONTACT & DIRECT SUPPORT -->
            <div class="footer-column footer-col-contact">
                <h4 class="footer-heading">LIÊN HỆ & TƯ VẤN</h4>
                <div class="footer-hotline-card">
                    <div class="hotline-icon">
                        <i class="bi bi-headset"></i>
                    </div>
                    <div class="hotline-info">
                        <span class="hotline-label">Tổng Đài Chăm Sóc Khách Hàng</span>
                        <a href="tel:0774329190" class="hotline-phone">0774 329 190</a>
                        <span class="hotline-sub">Hỗ trợ 24/7 (Cước phí 0đ)</span>
                    </div>
                </div>

                <ul class="footer-links-list contact-list-direct">
                    <li>
                        <a href="https://zalo.me/0774329190/" target="_blank" rel="noopener noreferrer">
                            <i class="bi bi-chat-text-fill"></i>
                            <span>Zalo: <strong>Mai Thành Công</strong></span>
                        </a>
                    </li>
                    <li>
                        <a href="mailto:support@shopduck.com">
                            <i class="bi bi-envelope-check-fill"></i>
                            <span>Email: <strong>support@shopduck.com</strong></span>
                        </a>
                    </li>
                    <li>
                        <a href="https://web.facebook.com/mthnh.cong?_rdc=1&_rdr#" target="_blank" rel="noopener noreferrer">
                            <i class="bi bi-facebook"></i>
                            <span>Facebook: <strong>ShopDuck Official</strong></span>
                        </a>
                    </li>
                </ul>
            </div>

        </div>

        <!-- FOOTER BOTTOM & PAYMENTS -->
        <div class="footer-bottom-pro">
            <div class="footer-copyright">
                <p>© 2026 <strong>ShopDuck</strong>. All rights reserved. Đẳng cấp thời trang phái mạnh.</p>
            </div>
            <div class="footer-payments">
                <span class="payments-title">Phương thức thanh toán:</span>
                <div class="payments-icons">
                    <span class="pay-badge" title="Chuyển khoản VietQR 24/7"><i class="bi bi-qr-code-scan"></i> VietQR</span>
                    <span class="pay-badge" title="Ví điện tử MoMo"><i class="bi bi-wallet2"></i> MoMo</span>
                    <span class="pay-badge" title="Ví ZaloPay"><i class="bi bi-lightning-charge"></i> ZaloPay</span>
                    <span class="pay-badge" title="Thẻ ATM nội địa NAPAS"><i class="bi bi-credit-card"></i> NAPAS</span>
                    <span class="pay-badge" title="Thanh toán khi nhận hàng"><i class="bi bi-cash-stack"></i> COD</span>
                </div>
            </div>
        </div>

    </div>
</footer>



<!-- JS -->
<script src="${pageContext.request.contextPath}/js/product.js?v=<%= System.currentTimeMillis() %>"></script>
<script src="${pageContext.request.contextPath}/js/header-user.js"></script>

<!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
<jsp:include page="/includes/chat-widget.jsp" />

</body>

</html>
