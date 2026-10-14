<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
    <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopDuck - Thời Trang Nam Hiện Đại</title>
    <!-- Brand Favicon -->
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/logo/shopduck-icon.svg">

    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- Main CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/swiper-bundle.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
</head>

<body data-context-path="${pageContext.request.contextPath}">

    <!-- =====================================================
         TOP BAR (ANNOUNCEMENT)
    ===================================================== -->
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

    <!-- =====================================================
         HEADER
    ===================================================== -->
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
                <a href="${pageContext.request.contextPath}/" class="active">TRANG CHỦ</a>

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
                        placeholder="Tìm sản phẩm...">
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

    <!-- =====================================================
         HERO BANNER SLIDER (CHUYỂN ĐỘNG QUA LẠI CHUẨN ATINO)
    ===================================================== -->
    <section class="hero-slider swiper" id="heroSwiper">
        <div class="swiper-wrapper">
            <!-- BANNER 1: JOY RIDE -->
            <div class="swiper-slide">
                <a href="${pageContext.request.contextPath}/products" class="hero-slide-link" title="Joy Ride - Mặc Đúng Vibe Mood Đúng Vui">
                    <img src="${pageContext.request.contextPath}/images/banner/banner-1.jpg?v=<%= System.currentTimeMillis() %>" alt="Joy Ride Collection" class="hero-slide-img" loading="eager">
                </a>
            </div>

            <!-- BANNER 2: THE NEXT LOOK (LIGHT) -->
            <div class="swiper-slide">
                <a href="${pageContext.request.contextPath}/products" class="hero-slide-link" title="The Next Look Collection">
                    <img src="${pageContext.request.contextPath}/images/banner/banner-2.jpg?v=<%= System.currentTimeMillis() %>" alt="The Next Look Collection" class="hero-slide-img" loading="lazy">
                </a>
            </div>

            <!-- BANNER 3: THE NEXT LOOK (DARK) -->
            <div class="swiper-slide">
                <a href="${pageContext.request.contextPath}/products" class="hero-slide-link" title="Made For The New Season">
                    <img src="${pageContext.request.contextPath}/images/banner/banner-3.jpg?v=<%= System.currentTimeMillis() %>" alt="New Season Lookbook" class="hero-slide-img" loading="lazy">
                </a>
            </div>
        </div>

        <!-- NÚT CHUYỂN QUA LẠI (PREV / NEXT) -->
        <div class="swiper-button-prev hero-swiper-btn hero-swiper-prev" aria-label="Banner trước" title="Banner trước">
            <i class="bi bi-chevron-left"></i>
        </div>
        <div class="swiper-button-next hero-swiper-btn hero-swiper-next" aria-label="Banner tiếp theo" title="Banner tiếp theo">
            <i class="bi bi-chevron-right"></i>
        </div>

        <!-- CHẤM ĐIỀU HƯỚNG (DOTS) -->
        <div class="swiper-pagination hero-swiper-pagination"></div>
    </section>

    <!-- =====================================================
         BRAND FEATURES BAR (CHÍNH SÁCH DỊCH VỤ CHUẨN CAO CẤP)
    ===================================================== -->
    <section class="features-bar">
        <div class="container-shopduck">
            <div class="features-grid">
                <div class="feature-item">
                    <div class="feature-icon-box">
                        <i class="bi bi-truck"></i>
                    </div>
                    <div class="feature-text">
                        <h4>Giao Hàng Miễn Phí</h4>
                        <p>Cho đơn hàng từ 50.000₫ toàn quốc</p>
                    </div>
                </div>
                <div class="feature-item">
                    <div class="feature-icon-box">
                        <i class="bi bi-arrow-repeat"></i>
                    </div>
                    <div class="feature-text">
                        <h4>Đổi Trả 15 Ngày</h4>
                        <p>Đổi mẫu dễ dàng miễn phí tận nơi</p>
                    </div>
                </div>
                <div class="feature-item">
                    <div class="feature-icon-box">
                        <i class="bi bi-shield-check"></i>
                    </div>
                    <div class="feature-text">
                        <h4>Chính Hãng 100%</h4>
                        <p>Cam kết chất lượng vải & đường may</p>
                    </div>
                </div>
                <div class="feature-item">
                    <div class="feature-icon-box">
                        <i class="bi bi-headset"></i>
                    </div>
                    <div class="feature-text">
                        <h4>Tư Vấn Tận Tâm</h4>
                        <p>Hỗ trợ chọn size chuẩn 24/7</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- =====================================================
         PRODUCTS
    ===================================================== -->
    <section class="section" id="products">
        <div class="container-shopduck">

            <div class="section-heading">
                <div class="section-tag-badge">
                    <i class="bi bi-stars"></i> BỘ SƯU TẬP MỚI
                </div>
                <h2>Sản Phẩm Nổi Bật</h2>
                <p>
                    Khám phá những thiết kế thời trang hiện đại, nâng tầm phong cách cùng ShopDuck
                </p>
            </div>


                        <div class="product-grid">

                            <c:choose>

                                <c:when test="${not empty featuredProducts}">

                                    <c:forEach var="product" items="${featuredProducts}">

                                        <div class="product-card">

                                            <div class="product-image">

                                                <a
                                                    href="${pageContext.request.contextPath}/product-detail?id=${product.id}">
                                                    <c:choose>
                                                        <c:when test="${not empty product.image}">
                                                            <img src="${pageContext.request.contextPath}/images/${product.image}"
                                                                alt="${product.name}"
                                                                loading="lazy"
                                                                onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/images/no-image.png';">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="${pageContext.request.contextPath}/images/no-image.png"
                                                                alt="${product.name}"
                                                                loading="lazy">
                                                        </c:otherwise>
                                                    </c:choose>
                                                </a>

                                                <c:if test="${product.stock gt 0 and product.stock le 10}">
                                                    <span class="product-label" style="position: absolute; top: 12px; left: 12px; background: #ea580c; color: #fff; font-size: 11px; font-weight: 700; padding: 4px 9px; border-radius: 6px; box-shadow: 0 2px 6px rgba(0,0,0,0.15); z-index: 2;">
                                                        <i class="bi bi-fire"></i> SẮP HẾT
                                                    </span>
                                                </c:if>

                                                <div class="product-actions">

                                                    <button class="product-action-button" title="Yêu thích">

                                                        <i class="bi bi-heart"></i>

                                                    </button>

                                                    <c:if test="${product.stock gt 0}">
                                                        <button class="product-action-button add-cart"
                                                            title="Thêm vào giỏ" data-product-id="${product.id}">

                                                            <i class="bi bi-bag-plus"></i>

                                                        </button>
                                                    </c:if>

                                                </div>

                                            </div>

                                            <div class="product-info">

                                                <p class="product-category">
                                                    <c:out value="${product.categoryName}" default="Chưa phân loại" />
                                                </p>

                                                <a
                                                    href="${pageContext.request.contextPath}/product-detail?id=${product.id}">
                                                    <h3 class="product-name">
                                                        ${product.name}
                                                    </h3>
                                                </a>

                                                <c:set var="rateData" value="${ratingMap[product.id]}" />
                                                <div class="product-rating-row" style="display: flex; align-items: center; gap: 6px; font-size: 12px; margin: 2px 0 6px;">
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

                                                <div class="product-price">
                                                    <fmt:formatNumber value="${product.price}" type="number"
                                                        groupingUsed="true" />₫
                                                </div>

                                                <div class="product-stock">
                                                    <c:choose>
                                                        <c:when test="${product.stock gt 10}">
                                                            <span class="in-stock">
                                                                Còn lại: ${product.stock} sản phẩm
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${product.stock gt 0}">
                                                            <span class="in-stock low-stock" style="color: #d97706; font-weight: 600;">
                                                                <i class="bi bi-exclamation-triangle-fill"></i> Sắp hết (${product.stock} sản phẩm)
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="out-of-stock">
                                                                Hết hàng
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>

                                            </div>

                                        </div>

                                    </c:forEach>

                                </c:when>

                                <c:otherwise>

                                    <p style="text-align: center; padding: 30px; width: 100%;">
                                        Chưa có sản phẩm nào.
                                    </p>

                                </c:otherwise>

                            </c:choose>

                        </div>


                        <%-- PHÂN TRANG TRANG CHỦ: mỗi trang 8 sản phẩm --%>
                        <c:if test="${totalPages gt 1}">

                            <nav class="home-pagination" aria-label="Phân trang sản phẩm nổi bật">

                                <c:choose>
                                    <c:when test="${currentPage gt 1}">
                                        <a class="pagination-arrow" href="${pageContext.request.contextPath}/?page=${currentPage - 1}#products" aria-label="Trang trước">
                                            <i class="bi bi-chevron-left"></i>
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="pagination-arrow is-disabled"><i class="bi bi-chevron-left"></i></span>
                                    </c:otherwise>
                                </c:choose>

                                <c:forEach var="i" begin="1" end="${totalPages}">
                                    <c:choose>
                                        <c:when test="${i eq currentPage}">
                                            <span class="pagination-number active">${i}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <a class="pagination-number" href="${pageContext.request.contextPath}/?page=${i}#products">${i}</a>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>

                                <c:choose>
                                    <c:when test="${currentPage lt totalPages}">
                                        <a class="pagination-arrow" href="${pageContext.request.contextPath}/?page=${currentPage + 1}#products" aria-label="Trang sau">
                                            <i class="bi bi-chevron-right"></i>
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="pagination-arrow is-disabled"><i class="bi bi-chevron-right"></i></span>
                                    </c:otherwise>
                                </c:choose>

                            </nav>

                        </c:if>


                        <div class="view-all">

                            <a href="${pageContext.request.contextPath}/products">

                                XEM TẤT CẢ SẢN PHẨM →

                            </a>

                        </div>


                    </div>


                </section>


                <!-- =====================================================
     BRAND STORY & VALUES (THỜI TRANG CHO PHONG CÁCH RIÊNG)
===================================================== -->

                <section class="home-about-section" id="about">
                    <div class="container-shopduck">
                        <div class="home-about-header">
                            <span class="home-brand-tag">
                                <i class="bi bi-stars"></i> SHOPDUCK IDENTITY
                            </span>
                            <h2 class="home-about-title">
                                Thời trang cho <span class="text-gradient-gold">phong cách riêng</span>
                            </h2>
                            <p class="home-about-subtitle">
                                ShopDuck hướng đến những sản phẩm thời trang nam hiện đại, tinh gọn và dễ phối — đồng hành cùng phái mạnh tự tin khẳng định bản sắc trong mọi khoảnh khắc.
                            </p>
                        </div>

                        <!-- 4 GIÁ TRỊ CỐT LÕI -->
                        <div class="home-values-grid">
                            <div class="home-value-card">
                                <div class="home-value-icon-wrap icon-gold">
                                    <i class="bi bi-gem"></i>
                                </div>
                                <h3 class="home-value-title">Chất Liệu Tuyển Chọn</h3>
                                <p class="home-value-desc">
                                    Ứng dụng sợi Cotton Compact, Bamboo & Spandex co giãn 4 chiều, mang lại cảm giác thoáng mát, bền màu vượt trội.
                                </p>
                                <span class="home-value-tag">Thoáng mát • Bền màu</span>
                            </div>

                            <div class="home-value-card">
                                <div class="home-value-icon-wrap icon-blue">
                                    <i class="bi bi-rulers"></i>
                                </div>
                                <h3 class="home-value-title">Form Dáng Chuẩn Fit</h3>
                                <p class="home-value-desc">
                                    Thiết kế tinh chỉnh tỉ mỉ theo vóc dáng nam giới Việt, tôn lên vẻ ngoài nam tính, đĩnh đạc và trẻ trung.
                                </p>
                                <span class="home-value-tag">Tôn dáng • Lịch lãm</span>
                            </div>

                            <div class="home-value-card">
                                <div class="home-value-icon-wrap icon-green">
                                    <i class="bi bi-truck"></i>
                                </div>
                                <h3 class="home-value-title">Giao Nhanh & Đồng Kiểm</h3>
                                <p class="home-value-desc">
                                    Đóng gói hộp quà cao cấp, miễn phí vận chuyển toàn quốc cho đơn từ 200.000₫. Khách hàng được kiểm tra trước khi nhận.
                                </p>
                                <span class="home-value-tag">Kiểm tra khi nhận</span>
                            </div>

                            <div class="home-value-card">
                                <div class="home-value-icon-wrap icon-purple">
                                    <i class="bi bi-arrow-repeat"></i>
                                </div>
                                <h3 class="home-value-title">Đổi Trả 15 Ngày Tận Nơi</h3>
                                <p class="home-value-desc">
                                    Đổi size, đổi mẫu tận nhà miễn phí trong 15 ngày. Đội ngũ chăm sóc khách hàng ShopDuck tận tâm đồng hành 24/7.
                                </p>
                                <span class="home-value-tag">Đổi tận nhà miễn phí</span>
                            </div>
                        </div>

                        <!-- THỐNG KÊ & CAM KẾT -->
                        <div class="home-stats-strip">
                            <div class="home-stat-item">
                                <div class="home-stat-num">50.000+</div>
                                <div class="home-stat-lbl">Khách hàng tin chọn</div>
                            </div>
                            <div class="home-stat-divider"></div>
                            <div class="home-stat-item">
                                <div class="home-stat-num">99.2%</div>
                                <div class="home-stat-lbl">Hài lòng & đánh giá 5 sao</div>
                            </div>
                            <div class="home-stat-divider"></div>
                            <div class="home-stat-item">
                                <div class="home-stat-num">15 Ngày</div>
                                <div class="home-stat-lbl">Đổi trả linh hoạt tận nơi</div>
                            </div>
                            <div class="home-stat-divider"></div>
                            <div class="home-stat-item">
                                <div class="home-stat-num">100%</div>
                                <div class="home-stat-lbl">Cam kết chính hãng</div>
                            </div>
                        </div>
                    </div>
                </section>


                <!-- =====================================================
                     NEWSLETTER & VIP VOUCHER
                ===================================================== -->
                <section class="home-newsletter-section">
                    <div class="container-shopduck">
                        <div class="newsletter-card">
                            <div class="newsletter-content">
                                <span class="newsletter-badge">
                                    <i class="bi bi-gift-fill"></i> ĐẶC QUYỀN THÀNH VIÊN
                                </span>
                                <h3 class="newsletter-title">Nhận Ngay Voucher Giảm 10% Đơn Hàng Đầu Tiên</h3>
                                <p class="newsletter-desc">
                                    Đăng ký email để nhận mã giảm giá độc quyền và cập nhật sớm nhất các bộ sưu tập thời trang giới hạn từ ShopDuck.
                                </p>
                            </div>
                            <div class="newsletter-action">
                                <form class="newsletter-form" onsubmit="event.preventDefault(); alert('Cảm ơn bạn đã đăng ký! Mã voucher SHOPDUCK10 đã được lưu vào hệ thống.');">
                                    <div class="newsletter-input-wrap">
                                        <i class="bi bi-envelope"></i>
                                        <input type="email" placeholder="Nhập địa chỉ email của bạn..." required>
                                    </div>
                                    <button type="submit" class="newsletter-btn">
                                        <span>Đăng Ký</span>
                                        <i class="bi bi-arrow-right"></i>
                                    </button>
                                </form>
                                <span class="newsletter-note">
                                    <i class="bi bi-shield-check"></i> Cam kết bảo mật thông tin 100% • Không spam
                                </span>
                            </div>
                        </div>
                    </div>
                </section>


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


                <!-- =====================================================
     JAVASCRIPT
===================================================== -->

                <script src="${pageContext.request.contextPath}/js/swiper-bundle.min.js"></script>
                <script src="${pageContext.request.contextPath}/js/main.js"></script>
                <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

                <!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
                <jsp:include page="/includes/chat-widget.jsp" />

                <!-- THÔNG BÁO CHÀO MỪNG SAU KHI ĐĂNG KÝ / ĐĂNG NHẬP THÀNH CÔNG -->
                <script>
                (function() {
                    const params = new URLSearchParams(window.location.search);
                    const isWelcome = params.get('welcome') === 'true' || params.get('registered') === 'true';
                    const isLogin = params.get('loginSuccess') === 'true';

                    if (isWelcome || isLogin) {
                        const toast = document.createElement('div');
                        toast.style.position = 'fixed';
                        toast.style.bottom = '28px';
                        toast.style.right = '28px';
                        toast.style.zIndex = '999999';
                        toast.style.background = '#0f172a';
                        toast.style.color = '#ffffff';
                        toast.style.padding = '16px 22px';
                        toast.style.borderRadius = '16px';
                        toast.style.boxShadow = '0 12px 35px rgba(0, 0, 0, 0.25)';
                        toast.style.display = 'flex';
                        toast.style.alignItems = 'center';
                        toast.style.gap = '14px';
                        toast.style.fontSize = '14.5px';
                        toast.style.fontWeight = '600';
                        toast.style.border = '1px solid rgba(255, 255, 255, 0.12)';
                        toast.style.transform = 'translateY(50px)';
                        toast.style.opacity = '0';
                        toast.style.transition = 'all 0.35s cubic-bezier(0.16, 1, 0.3, 1)';

                        const iconBg = isWelcome ? '#10b981' : '#3b82f6';
                        const iconHtml = isWelcome 
                            ? '<span style="width:36px;height:36px;border-radius:50%;background:' + iconBg + ';display:flex;align-items:center;justify-content:center;color:#fff;font-size:18px;">✓</span>'
                            : '<span style="width:36px;height:36px;border-radius:50%;background:' + iconBg + ';display:flex;align-items:center;justify-content:center;color:#fff;font-size:18px;"><i class="bi bi-person-check-fill"></i></span>';

                        const titleText = isWelcome ? 'Đăng ký thành công!' : 'Đăng nhập thành công!';
                        const descText = isWelcome ? 'Chào mừng bạn đến với ShopDuck. Chúc bạn mua sắm vui vẻ!' : 'Chào mừng bạn đã quay trở lại mua sắm cùng ShopDuck!';

                        toast.innerHTML = iconHtml + 
                            '<div>' +
                            '  <div style="font-weight:700;font-size:14.5px;color:#fff;margin-bottom:2px;">' + titleText + '</div>' +
                            '  <div style="font-size:12.5px;color:#94a3b8;font-weight:400;">' + descText + '</div>' +
                            '</div>' +
                            '<button onclick="this.parentElement.remove()" style="background:none;border:none;color:#94a3b8;font-size:18px;cursor:pointer;margin-left:8px;padding:0;">&times;</button>';

                        document.body.appendChild(toast);

                        requestAnimationFrame(() => {
                            toast.style.transform = 'translateY(0)';
                            toast.style.opacity = '1';
                        });

                        setTimeout(() => {
                            toast.style.transform = 'translateY(30px)';
                            toast.style.opacity = '0';
                            setTimeout(() => toast.remove(), 400);
                        }, 5500);

                        // Xóa query param trên thanh URL cho sạch sẽ
                        try {
                            const newUrl = window.location.pathname;
                            window.history.replaceState({}, document.title, newUrl);
                        } catch(e) {}
                    }
                })();
                </script>

            </body>

            </html>