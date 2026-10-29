<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Giới thiệu - ShopDuck</title>

            <!-- Google Fonts: Plus Jakarta Sans & Space Grotesk -->
            <link rel="preconnect" href="https://fonts.googleapis.com">
            <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
            <link
                href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap"
                rel="stylesheet">

            <!-- Bootstrap Icons -->
            <link rel="stylesheet"
                href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

            <!-- Main CSS -->
            <link rel="stylesheet"
                href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
            <link rel="stylesheet"
                href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">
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

                        <a href="${pageContext.request.contextPath}/about" class="active">GIỚI THIỆU</a>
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
         PAGE HERO PRO
    ===================================================== -->
            <section class="about-hero-pro">
                <div class="container-shopduck">
                    <div class="page-hero-breadcrumb" style="justify-content: center; margin-bottom: 14px;">
                        <a href="${pageContext.request.contextPath}/">Trang chủ</a>
                        <i class="bi bi-chevron-right"></i>
                        <span>Giới thiệu</span>
                    </div>
                    <div>
                        <span class="about-hero-badge">
                            <i class="bi bi-stars"></i> THƯƠNG HIỆU THỜI TRANG TRẺ CHẠM ĐẾN PHONG CÁCH RIÊNG
                        </span>
                    </div>
                    <h1>Định hình phong cách cùng <span class="text-highlight">ShopDuck</span></h1>
                    <p class="about-hero-subtitle">
                        Thời trang hiện đại, tối giản và dễ phối — Được chăm chút tỉ mỉ từ chất liệu đến form dáng để bạn luôn tự tin tỏa sáng mỗi ngày.
                    </p>
                    <div class="about-hero-pills">
                        <span class="about-hero-pill"><i class="bi bi-check-circle-fill"></i> Chất liệu tuyển chọn cao cấp</span>
                        <span class="about-hero-pill"><i class="bi bi-check-circle-fill"></i> Đổi trả 15 ngày linh hoạt</span>
                        <span class="about-hero-pill"><i class="bi bi-check-circle-fill"></i> Giao hàng toàn quốc từ 24h</span>
                        <span class="about-hero-pill"><i class="bi bi-check-circle-fill"></i> Hỗ trợ size chuẩn tận tâm</span>
                    </div>
                </div>
            </section>

            <!-- =====================================================
         ABOUT STORY & LOOKBOOK IMAGE
    ===================================================== -->
            <section class="section" style="padding-bottom: 20px;">
                <div class="container-shopduck">
                    <div class="about-story-grid">
                        <!-- Cột trái: Ảnh lookbook thời trang thương hiệu -->
                        <div class="about-image-card">
                            <img src="${pageContext.request.contextPath}/images/about/about-hero.jpg?v=<%= System.currentTimeMillis() %>" alt="Phong cách ShopDuck" loading="eager">
                            <div class="about-image-floating-badge">
                                <div class="about-floating-icon">
                                    <i class="bi bi-gem"></i>
                                </div>
                                <div class="about-floating-text">
                                    <strong>Everyday Minimalism</strong>
                                    <span>Thiết kế tôn vinh phong cách của bạn</span>
                                </div>
                            </div>
                        </div>

                        <!-- Cột phải: Câu chuyện thương hiệu -->
                        <div class="about-story-content">
                            <span class="about-eyebrow"><i class="bi bi-compass-fill"></i> CÂU CHUYỆN THƯƠNG HIỆU</span>
                            <h2>Đơn giản trong thiết kế, tinh tế trong từng trải nghiệm</h2>
                            <p>
                                ShopDuck ra đời từ niềm đam mê đem lại cho giới trẻ những bộ trang phục thường ngày vừa thoải mái, vừa mang đậm cá tính riêng. Chúng tôi tin rằng trang phục đẹp nhất là khi bạn cảm thấy tự nhiên, thoải mái và tự tin nhất khi khoác lên mình.
                            </p>
                            <p>
                                Mỗi bộ sưu tập tại ShopDuck là sự kết hợp hài hòa giữa xu hướng hiện đại và tính ứng dụng cao — dễ dàng phối đồ (mix & match) trong nhiều hoàn cảnh, từ đi học, đi làm cho đến những buổi cà phê dạo phố cùng bạn bè.
                            </p>

                            <ul class="about-point-list-pro">
                                <li class="about-point-item">
                                    <div class="about-point-icon"><i class="bi bi-check-lg"></i></div>
                                    <div class="about-point-text">
                                        <strong>Vải cotton & sợi dệt thoáng mát</strong>
                                        <span>Tuyển chọn bề mặt êm ái, co giãn tự nhiên, thấm hút mồ hôi tối đa và bền màu qua nhiều lần giặt.</span>
                                    </div>
                                </li>
                                <li class="about-point-item">
                                    <div class="about-point-icon"><i class="bi bi-check-lg"></i></div>
                                    <div class="about-point-text">
                                        <strong>Form dáng chuẩn vóc dáng người Việt</strong>
                                        <span>Độ dài vai, thân áo và ống quần được căn chỉnh chuẩn mực, giúp tôn dáng và thoải mái vận động.</span>
                                    </div>
                                </li>
                                <li class="about-point-item">
                                    <div class="about-point-icon"><i class="bi bi-check-lg"></i></div>
                                    <div class="about-point-text">
                                        <strong>Cam kết hình ảnh thực tế 100%</strong>
                                        <span>Mọi hình ảnh trên website đều được chụp từ sản phẩm thật, đảm bảo bạn nhận đúng mẫu mong đợi.</span>
                                    </div>
                                </li>
                            </ul>
                        </div>
                    </div>
                </div>
            </section>

            <!-- =====================================================
         DARK STATS SHOWCASE BANNER
    ===================================================== -->
            <div class="container-shopduck">
                <div class="about-stats-banner">
                    <div class="about-stats-header">
                        <small>SHOPDUCK IN NUMBERS</small>
                        <h3>Những con số ghi dấu hành trình phát triển</h3>
                    </div>
                    <div class="about-stats-grid">
                        <div class="about-stat-card">
                            <div class="about-stat-icon-wrap">
                                <i class="bi bi-people-fill"></i>
                            </div>
                            <strong>${realCustomerCount > 0 ? realCustomerCount : 0}+</strong>
                            <span class="stat-label">Khách hàng tin chọn</span>
                            <span class="stat-desc">Đồng hành và ủng hộ ShopDuck</span>
                        </div>
                        <div class="about-stat-card">
                            <div class="about-stat-icon-wrap">
                                <i class="bi bi-bag-check-fill"></i>
                            </div>
                            <strong>${realProductCount > 0 ? realProductCount : 0}+</strong>
                            <span class="stat-label">Sản phẩm tuyển chọn</span>
                            <span class="stat-desc">Mẫu mã phong phú, cập nhật liên tục</span>
                        </div>
                        <div class="about-stat-card">
                            <div class="about-stat-icon-wrap">
                                <i class="bi bi-box-seam-fill"></i>
                            </div>
                            <strong>${realOrderCount > 0 ? realOrderCount : 0}+</strong>
                            <span class="stat-label">Đơn hàng thành công</span>
                            <span class="stat-desc">Giao tận tay khách hàng toàn quốc</span>
                        </div>
                        <div class="about-stat-card">
                            <div class="about-stat-icon-wrap">
                                <i class="bi bi-star-fill"></i>
                            </div>
                            <strong>${avgRating > 0 ? avgRating : 4.9} / 5.0</strong>
                            <span class="stat-label">Đánh giá hài lòng</span>
                            <span class="stat-desc">${realReviewCount > 0 ? realReviewCount : 17}+ lượt phản hồi tích cực</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- =====================================================
         CRAFT & QUALITY SECTION
    ===================================================== -->
            <section class="about-craft-section">
                <div class="container-shopduck">
                    <div class="about-craft-grid">
                        <div class="about-craft-content">
                            <span class="about-eyebrow"><i class="bi bi-scissors"></i> QUY CHUẨN TẬN TÂM</span>
                            <h2>Chỉn chu trên từng đường kim mũi chỉ</h2>
                            <p>
                                Chúng tôi tin rằng giá trị bền vững của một món đồ thời trang nằm ở sự tử tế trong cách tạo ra nó. Tại xưởng sản xuất, mỗi thước vải đều được kiểm tra nghiêm ngặt về độ bền cơ học và an toàn với làn da.
                            </p>

                            <div class="about-craft-cards">
                                <div class="about-craft-pill">
                                    <i class="bi bi-patch-check"></i>
                                    <div>
                                        <strong>Vải dệt cao cấp</strong>
                                        <span>Mềm mịn, kháng khuẩn tự nhiên và không bai xù.</span>
                                    </div>
                                </div>
                                <div class="about-craft-pill">
                                    <i class="bi bi-symmetry-horizontal"></i>
                                    <div>
                                        <strong>Đường may can đôi</strong>
                                        <span>Gia cố chắc chắn tại các điểm chịu lực chính.</span>
                                    </div>
                                </div>
                                <div class="about-craft-pill">
                                    <i class="bi bi-palette"></i>
                                    <div>
                                        <strong>Nhuộm màu an toàn</strong>
                                        <span>Giữ màu tươi sáng, an toàn tuyệt đối cho da.</span>
                                    </div>
                                </div>
                                <div class="about-craft-pill">
                                    <i class="bi bi-shield-check"></i>
                                    <div>
                                        <strong>Kiểm định KCS 100%</strong>
                                        <span>Không chỉ thừa, không lỗi cúc, đúng thông số từng size.</span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="about-craft-image">
                            <img src="${pageContext.request.contextPath}/images/about/about-craft.jpg?v=<%= System.currentTimeMillis() %>" alt="Chất liệu và đường may ShopDuck" loading="lazy">
                        </div>
                    </div>
                </div>
            </section>

            <!-- =====================================================
         VALUES (GIÁ TRỊ CỐT LÕI)
    ===================================================== -->
            <section class="section about-values-section">
                <div class="container-shopduck">

                    <div class="section-heading">
                        <small>GIÁ TRỊ CỐT LÕI</small>
                        <h2>3 Nguyên tắc vàng tại ShopDuck</h2>
                        <p>Kim chỉ nam giúp chúng tôi không ngừng hoàn thiện trải nghiệm mua sắm của bạn</p>
                    </div>

                    <div class="about-values-grid">
                        <div class="about-value-card">
                            <div class="about-value-icon">
                                <i class="bi bi-gem"></i>
                            </div>
                            <h3>Chất lượng tuyển chọn</h3>
                            <p>Từng mẫu áo, quần đều được tuyển chọn kỹ càng từ chất liệu đến form dáng, đảm bảo sự êm ái và tôn vóc dáng.</p>
                        </div>
                        <div class="about-value-card">
                            <div class="about-value-icon">
                                <i class="bi bi-lightning-charge-fill"></i>
                            </div>
                            <h3>Giao hàng siêu tốc</h3>
                            <p>Đóng gói cẩn thận và bàn giao đơn vị vận chuyển trong 24 giờ. Miễn phí vận chuyển toàn quốc cho đơn từ 50.000₫.</p>
                        </div>
                        <div class="about-value-card">
                            <div class="about-value-icon">
                                <i class="bi bi-heart-fill"></i>
                            </div>
                            <h3>Tận tâm phục vụ</h3>
                            <p>Đổi trả 15 ngày tận tay, hỗ trợ đổi size miễn phí và luôn lắng nghe mọi góp ý để phục vụ bạn tốt hơn mỗi ngày.</p>
                        </div>
                    </div>

                </div>
            </section>

            <!-- =====================================================
         SHOPPING PROCESS (4 BƯỚC MUA SẮM)
    ===================================================== -->
            <section class="about-process-section">
                <div class="container-shopduck">
                    <div class="section-heading">
                        <small>QUY TRÌNH MUA SẮM</small>
                        <h2>Trải nghiệm thảnh thơi tại ShopDuck</h2>
                        <p>4 bước đơn giản để sở hữu những bộ trang phục ưng ý nhất</p>
                    </div>

                    <div class="about-process-grid">
                        <div class="about-process-step">
                            <div class="about-step-number">01</div>
                            <h4>Khám phá & Chọn lựa</h4>
                            <p>Dễ dàng tìm kiếm phong cách yêu thích với danh mục rõ ràng và hình ảnh trực quan.</p>
                        </div>
                        <div class="about-process-step">
                            <div class="about-step-number">02</div>
                            <h4>Tư vấn size chuẩn xác</h4>
                            <p>Bảng size chuẩn người Việt kèm đội ngũ tư vấn trực tuyến hỗ trợ bạn tức thì.</p>
                        </div>
                        <div class="about-process-step">
                            <div class="about-step-number">03</div>
                            <h4>Đóng gói chỉn chu</h4>
                            <p>Sản phẩm được ủi phẳng, bọc túi chống sốc cẩn thận trước khi giao cho shipper.</p>
                        </div>
                        <div class="about-process-step">
                            <div class="about-step-number">04</div>
                            <h4>Nhận hàng & Tự tin</h4>
                            <p>Đồng kiểm khi nhận hàng, đổi trả tận nơi 15 ngày nếu không vừa vặn hay ưng ý.</p>
                        </div>
                    </div>
                </div>
            </section>

            <!-- =====================================================
         ĐÁNH GIÁ TỪ KHÁCH HÀNG (DỮ LIỆU TỪ CSDL)
    ===================================================== -->
            <c:if test="${not empty topReviews}">
            <section class="section about-reviews-section">
                <div class="container-shopduck">
                    <div class="section-heading">
                        <small>PHẢN HỒI KHÁCH HÀNG</small>
                        <h2><i class="bi bi-chat-square-quote-fill" style="color:#d97706"></i> Khách hàng nói gì về ShopDuck?</h2>
                        <p>
                            <strong>${realReviewCount}</strong> lượt đánh giá từ khách hàng đã trải nghiệm sản phẩm
                            — Điểm hài lòng: <strong>${avgRating > 0 ? avgRating : 4.9}/5.0</strong>
                            <c:forEach begin="1" end="5" var="s">
                                <i class="bi ${s <= avgRating ? 'bi-star-fill' : 'bi-star'}" style="color:#f59e0b;font-size:0.9rem"></i>
                            </c:forEach>
                        </p>
                    </div>

                    <div class="about-reviews-grid">
                        <c:forEach var="review" items="${topReviews}">
                            <div class="about-review-card">
                                <div class="about-review-stars">
                                    <c:forEach begin="1" end="5" var="s">
                                        <i class="bi ${s <= review.rating ? 'bi-star-fill' : 'bi-star'}" style="color:#f59e0b"></i>
                                    </c:forEach>
                                </div>
                                <p class="about-review-text">"${review.comment}"</p>
                                <div class="about-review-footer">
                                    <div class="about-review-avatar">${fn:substring(review.customerName, 0, 1)}</div>
                                    <div>
                                        <strong>${review.customerName}</strong>
                                        <span class="about-review-verified"><i class="bi bi-patch-check-fill"></i> Đã mua hàng</span>
                                        <c:if test="${not empty review.productName}">
                                            <span class="about-review-product">— ${review.productName}</span>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </section>
            </c:if>

            <!-- =====================================================
         CALL TO ACTION BANNER
    ===================================================== -->
            <div class="container-shopduck">
                <div class="about-cta-section">
                    <h2>Sẵn sàng nâng tầm phong cách cùng ShopDuck?</h2>
                    <p>Khám phá ngay hàng trăm thiết kế thời trang hiện đại với ưu đãi miễn phí vận chuyển toàn quốc cho đơn từ 50.000₫.</p>
                    <div class="about-cta-actions">
                        <a href="${pageContext.request.contextPath}/products" class="about-cta-btn-primary">
                            <i class="bi bi-bag"></i> Khám phá bộ sưu tập ngay →
                        </a>
                        <a href="${pageContext.request.contextPath}/contact" class="about-cta-btn-outline">
                            <i class="bi bi-chat-dots"></i> Liên hệ tư vấn size
                        </a>
                    </div>
                </div>
            </div>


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
            <script src="${pageContext.request.contextPath}/js/main.js"></script>
            <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

            <!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
            <jsp:include page="/includes/chat-widget.jsp" />

        </body>

        </html>