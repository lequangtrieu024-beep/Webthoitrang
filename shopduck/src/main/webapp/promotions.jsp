<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
    <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khuyến mãi - ShopDuck</title>

    <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- Main CSS -->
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
            <a href="${pageContext.request.contextPath}/" class="logo">
                <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
            </a>

            <!-- MOBILE MENU -->
            <button class="mobile-menu-button" id="mobileMenuButton" aria-label="Menu">
                <i class="bi bi-list"></i>
            </button>

            <!-- MENU -->
            <nav class="main-nav" id="mainNav">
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
         PAGE HERO
    ===================================================== -->
    <section class="page-hero">
        <div class="container-shopduck">
            <div class="page-hero-breadcrumb">
                <a href="${pageContext.request.contextPath}/">Trang chủ</a>
                <i class="bi bi-chevron-right"></i>
                <span>Khuyến mãi</span>
            </div>
            <small>KHUYEN MAI</small>
            <h1>Ưu đãi đang diễn ra</h1>
            <p>
                Sưu tầm mã giảm giá hợp lệ của ShopDuck — nhập mã ở bước
                thanh toán để nhận ưu đãi cho đơn hàng của bạn.
            </p>
        </div>
    </section>

    <!-- =====================================================
         COUPON GRID
    ===================================================== -->
    <section class="section promo-section">
        <div class="container-shopduck">

            <div class="promo-grid">

                <c:choose>

                    <c:when test="${not empty activeCoupons}">

                        <c:forEach var="coupon" items="${activeCoupons}">

                            <div class="promo-card">

                                <div class="promo-badge">
                                    <c:choose>
                                        <c:when test="${coupon.discountType == 'PERCENT'}">
                                            Giảm <fmt:formatNumber value="${coupon.discountValue}" pattern="#"/>%
                                        </c:when>
                                        <c:otherwise>
                                            Giảm <fmt:formatNumber value="${coupon.discountValue}" groupingUsed="true"/>₫
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <h3 class="promo-title">${coupon.title}</h3>

                                <p class="promo-desc">${coupon.description}</p>

                                <ul class="promo-meta">
                                    <li>
                                        <i class="bi bi-basket"></i>
                                        <c:choose>
                                            <c:when test="${coupon.minOrderAmount gt 0}">
                                                Áp dụng đơn từ <fmt:formatNumber value="${coupon.minOrderAmount}" groupingUsed="true"/>₫
                                            </c:when>
                                            <c:otherwise>
                                                Áp dụng cho mọi đơn hàng
                                            </c:otherwise>
                                        </c:choose>
                                    </li>
                                    <c:if test="${coupon.discountType == 'PERCENT' and coupon.maxDiscountAmount gt 0}">
                                        <li>
                                            <i class="bi bi-shield-check"></i>
                                            Giảm tối đa <fmt:formatNumber value="${coupon.maxDiscountAmount}" groupingUsed="true"/>₫
                                        </li>
                                    </c:if>
                                    <li>
                                        <i class="bi bi-clock-history"></i>
                                        ${coupon.remainingTimeText} • HSD: ${coupon.formattedExpiry}
                                    </li>
                                </ul>

                                <div class="promo-code-row">
                                    <span class="promo-code" id="code-${coupon.id}">${coupon.code}</span>
                                    <button type="button" class="promo-copy-btn"
                                        data-code="${coupon.code}" title="Sao chép mã">
                                        <i class="bi bi-clipboard"></i>
                                        SAO CHÉP
                                    </button>
                                </div>

                            </div>

                        </c:forEach>

                    </c:when>

                    <c:otherwise>

                        <div class="promo-empty">
                            <i class="bi bi-emoji-frown"></i>
                            <p>Hiện chưa có mã khuyến mãi nào. Quay lại sau nhé!</p>
                        </div>

                    </c:otherwise>

                </c:choose>

            </div>


            <%-- PHÂN TRANG KHUYẾN MÃI: mỗi trang 6 mã --%>
            <c:if test="${totalPages gt 1}">

                <nav class="home-pagination" aria-label="Phân trang khuyến mãi">

                    <c:choose>
                        <c:when test="${currentPage gt 1}">
                            <a class="pagination-arrow" href="${pageContext.request.contextPath}/promotions?page=${currentPage - 1}" aria-label="Trang trước">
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
                                <a class="pagination-number" href="${pageContext.request.contextPath}/promotions?page=${i}">${i}</a>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>

                    <c:choose>
                        <c:when test="${currentPage lt totalPages}">
                            <a class="pagination-arrow" href="${pageContext.request.contextPath}/promotions?page=${currentPage + 1}" aria-label="Trang sau">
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
                    MUA SẮM NGAY →
                </a>
            </div>

        </div>
    </section>

    <!-- =====================================================
         FOOTER
    ===================================================== -->
    <jsp:include page="/includes/footer.jsp" />

    <!-- =====================================================
         JAVASCRIPT
    ===================================================== -->
    <script src="${pageContext.request.contextPath}/js/main.js"></script>
    <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

    <script>
        // SAO CHÉP MÃ GIẢM GIÁ
        document.querySelectorAll(".promo-copy-btn").forEach(function (btn) {
            btn.addEventListener("click", function () {
                const code = btn.dataset.code;

                const done = function () {
                    const old = btn.innerHTML;
                    btn.innerHTML = '<i class="bi bi-check2"></i> ĐÃ SAO CHÉP';
                    btn.classList.add("copied");
                    setTimeout(function () {
                        btn.innerHTML = old;
                        btn.classList.remove("copied");
                    }, 1800);
                };

                if (navigator.clipboard && navigator.clipboard.writeText) {
                    navigator.clipboard.writeText(code).then(done).catch(function () {
                        fallbackCopy(code);
                        done();
                    });
                } else {
                    fallbackCopy(code);
                    done();
                }
            });
        });

        function fallbackCopy(text) {
            const ta = document.createElement("textarea");
            ta.value = text;
            document.body.appendChild(ta);
            ta.select();
            try { document.execCommand("copy"); } catch (e) { }
            document.body.removeChild(ta);
        }
    </script>

    <!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
    <jsp:include page="/includes/chat-widget.jsp" />

</body>

</html>