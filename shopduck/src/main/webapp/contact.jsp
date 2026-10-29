<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Liên hệ - ShopDuck</title>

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
                <a href="${pageContext.request.contextPath}/contact" class="active">LIÊN HỆ</a>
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
    <section class="contact-hero-pro">
        <div class="container-shopduck">
            <div class="page-hero-breadcrumb" style="justify-content: center; margin-bottom: 14px;">
                <a href="${pageContext.request.contextPath}/">Trang chủ</a>
                <i class="bi bi-chevron-right"></i>
                <span>Liên hệ</span>
            </div>
            <div>
                <span class="contact-hero-badge">
                    <i class="bi bi-headset"></i> TRUNG TÂM HỖ TRỢ & KẾT NỐI KHÁCH HÀNG 24/7
                </span>
            </div>
            <h1>Kết nối cùng <span class="text-highlight">ShopDuck</span></h1>
            <p class="contact-hero-subtitle">
                Đội ngũ chăm sóc khách hàng của ShopDuck luôn sẵn sàng lắng nghe, tư vấn chọn size chuẩn và hỗ trợ mọi đơn hàng của bạn nhanh chóng.
            </p>
            <div class="contact-hero-pills">
                <span class="contact-hero-pill"><i class="bi bi-lightning-charge-fill"></i> Phản hồi trong 15 phút</span>
                <span class="contact-hero-pill"><i class="bi bi-arrow-repeat"></i> Đổi size tận tay 15 ngày</span>
                <span class="contact-hero-pill"><i class="bi bi-shield-check"></i> 100% Bảo đảm quyền lợi</span>
                <span class="contact-hero-pill"><i class="bi bi-chat-dots-fill"></i> Hỗ trợ trực tuyến 24/7</span>
            </div>
        </div>
    </section>

    <!-- =====================================================
         CONTACT CHANNELS GRID
    ===================================================== -->
    <section class="section" style="padding-bottom: 20px;">
        <div class="container-shopduck">
            <div class="contact-channels-grid">

                <!-- 1. Flagship Store -->
                <div class="contact-channel-card">
                    <div>
                        <div class="contact-channel-top">
                            <div class="contact-channel-icon">
                                <i class="bi bi-geo-alt-fill"></i>
                            </div>
                            <span class="contact-status-tag open">
                                <span class="contact-pulse-dot"></span> Đang mở cửa
                            </span>
                        </div>
                        <h3>Flagship Boutique</h3>
                        <p>123 Nguyễn Trãi, Phường Bến Thành, Quận 1, TP. Hồ Chí Minh</p>
                    </div>
                    <a href="https://maps.google.com/?q=123+Nguyen+Trai+Quan+1+TP+Ho+Chi+Minh" target="_blank" class="contact-action-link">
                        Xem bản đồ chỉ đường →
                    </a>
                </div>

                <!-- 2. Hotline -->
                <div class="contact-channel-card">
                    <div>
                        <div class="contact-channel-top">
                            <div class="contact-channel-icon">
                                <i class="bi bi-telephone-fill"></i>
                            </div>
                            <span class="contact-status-tag available">
                                <span class="contact-pulse-dot"></span> Trực 24/7
                            </span>
                        </div>
                        <h3>Hotline Đặt Hàng & CSKH</h3>
                        <p><strong>0774 329 190</strong><br>Miễn phí cước gọi — Hỗ trợ 24/7</p>
                    </div>
                    <a href="tel:0774329190" class="contact-action-link">
                        Gọi tư vấn viên ngay →
                    </a>
                </div>

                <!-- 3. Email -->
                <div class="contact-channel-card">
                    <div>
                        <div class="contact-channel-top">
                            <div class="contact-channel-icon">
                                <i class="bi bi-envelope-fill"></i>
                            </div>
                            <span class="contact-status-tag fast">
                                <span class="contact-pulse-dot"></span> Phản hồi < 24h
                            </span>
                        </div>
                        <h3>Hòm thư hỗ trợ</h3>
                        <p><strong>support@shopduck.com</strong><br>Giải quyết thắc mắc & hợp tác</p>
                    </div>
                    <a href="mailto:support@shopduck.com" class="contact-action-link">
                        Gửi thư điện tử →
                    </a>
                </div>

                <!-- 4. Hours -->
                <div class="contact-channel-card">
                    <div>
                        <div class="contact-channel-top">
                            <div class="contact-channel-icon">
                                <i class="bi bi-clock-fill"></i>
                            </div>
                            <span class="contact-status-tag neutral">
                                Cả tuần
                            </span>
                        </div>
                        <h3>Giờ mở cửa cửa hàng</h3>
                        <p>Thứ 2 - Thứ 7: 08:00 - 21:30<br>Chủ nhật: 09:00 - 20:30</p>
                    </div>
                    <span class="contact-action-link" style="color: #64748b; cursor: default;">
                        Trực tuyến phục vụ 24/7
                    </span>
                </div>

            </div>
        </div>
    </section>

    <!-- =====================================================
         STORE FLAGSHIP SHOWCASE SECTION
    ===================================================== -->
    <section class="contact-store-section">
        <div class="container-shopduck">
            <div class="contact-store-grid">
                <!-- Image -->
                <div class="contact-store-image-wrap">
                    <img src="${pageContext.request.contextPath}/images/contact/store-flagship.jpg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck Flagship Boutique Store" loading="lazy">
                    <div class="contact-store-floating-badge">
                        <div class="about-floating-icon">
                            <i class="bi bi-shop"></i>
                        </div>
                        <div class="about-floating-text">
                            <strong>ShopDuck Flagship Store</strong>
                            <span>Không gian trải nghiệm thời trang hiện đại</span>
                        </div>
                    </div>
                </div>

                <!-- Text & Perks -->
                <div class="contact-store-content">
                    <span class="about-eyebrow"><i class="bi bi-stars"></i> TRẢI NGHIỆM TRỰC TIẾP</span>
                    <h2>Ghé thăm cửa hàng thực tế ShopDuck</h2>
                    <p>
                        Nếu bạn muốn trực tiếp cảm nhận chất liệu vải, ướm thử form dáng hoặc cần stylist tư vấn trang phục phù hợp cho sự kiện sắp tới, hãy ghé thăm không gian mua sắm của ShopDuck tại trung tâm Quận 1!
                    </p>

                    <div class="contact-store-perks">
                        <div class="contact-perk-item">
                            <i class="bi bi-person-check-fill"></i>
                            <div>
                                <strong>Stylist tư vấn riêng</strong>
                                <span>Gợi ý phối đồ chuẩn phong cách hoàn toàn miễn phí.</span>
                            </div>
                        </div>
                        <div class="contact-perk-item">
                            <i class="bi bi-door-open-fill"></i>
                            <div>
                                <strong>Phòng thử đồ VIP</strong>
                                <span>Gương nịnh dáng, ánh sáng studio tiêu chuẩn cao.</span>
                            </div>
                        </div>
                        <div class="contact-perk-item">
                            <i class="bi bi-cup-hot-fill"></i>
                            <div>
                                <strong>Khu lounge thư giãn</strong>
                                <span>Miễn phí nước ngọt, cà phê và bãi đỗ xe an toàn.</span>
                            </div>
                        </div>
                        <div class="contact-perk-item">
                            <i class="bi bi-credit-card-2-front-fill"></i>
                            <div>
                                <strong>Thanh toán đa dạng</strong>
                                <span>Hỗ trợ VietQR, Ví ShopDuck, Thẻ Visa/Mastercard.</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- =====================================================
         CONTACT FORM & SUPPORT CHANNELS
    ===================================================== -->
    <section class="section contact-form-section">
        <div class="container-shopduck">

            <div class="contact-form-wrap">

                <!-- Left Column: Support info & quick channels -->
                <div class="contact-form-intro">
                    <div class="section-heading" style="text-align: left; align-items: flex-start; margin-bottom: 0;">
                        <small>GỬI THẮC MẮC</small>
                        <h2>Gửi tin nhắn trực tiếp</h2>
                        <p>
                            Điền thông tin bên dưới — tin nhắn của bạn sẽ được chuyển thẳng tới đội ngũ quản trị viên và nhân viên tư vấn. Chúng tôi cam kết phản hồi chu đáo trong thời gian sớm nhất!
                        </p>
                    </div>

                    <div class="contact-support-channels-box">
                        <h4><i class="bi bi-chat-heart-fill" style="color: #d97706;"></i> Kết nối nhanh với tư vấn viên</h4>
                        
                        <div class="contact-support-item item-chat" onclick="triggerCustomerChat(event)" onkeydown="if(event.key==='Enter'||event.key===' ')triggerCustomerChat(event)" role="button" tabindex="0" title="Bấm để mở khung chat trực tuyến ngay lập tức">
                            <div class="contact-support-item-label">
                                <i class="bi bi-chat-dots-fill"></i>
                                <span>Khung chat trực tuyến</span>
                            </div>
                            <span class="contact-support-item-action">
                                Mở khung chat →
                            </span>
                        </div>

                        <div class="contact-support-item item-zalo" onclick="openZaloModal()" onkeydown="if(event.key==='Enter'||event.key===' ')openZaloModal()" role="button" tabindex="0" title="Bấm để quét mã QR hoặc mở Zalo Thành Công (0774 329 190)">
                            <div class="contact-support-item-label">
                                <i class="bi bi-chat-text-fill"></i>
                                <span>Zalo CSKH (Thành Công - 0774 329 190)</span>
                            </div>
                            <span class="contact-support-item-action">
                                Quét QR / Mở Zalo →
                            </span>
                        </div>

                        <a href="https://web.facebook.com/mthnh.cong?_rdc=1&_rdr#" target="_blank" rel="noopener noreferrer" class="contact-support-item item-fb" title="Nhắn tin qua Facebook Thành Công (ShopDuck)">
                            <div class="contact-support-item-label">
                                <i class="bi bi-facebook"></i>
                                <span>Facebook ShopDuck (Thành Công)</span>
                            </div>
                            <span class="contact-support-item-action">
                                Nhắn tin Facebook →
                            </span>
                        </a>
                    </div>

                    <ul class="about-point-list-pro">
                        <li class="about-point-item">
                            <div class="about-point-icon"><i class="bi bi-check-lg"></i></div>
                            <div class="about-point-text">
                                <strong>Đồng bộ tự động</strong>
                                <span>Khách đã đăng nhập có thể theo dõi phản hồi ngay tại lịch sử khung chat.</span>
                            </div>
                        </li>
                        <li class="about-point-item">
                            <div class="about-point-icon"><i class="bi bi-check-lg"></i></div>
                            <div class="about-point-text">
                                <strong>Hỗ trợ khách vãng lai</strong>
                                <span>Bạn sẽ nhận được email hoặc tin nhắn SMS phản hồi chi tiết từ bộ phận CSKH.</span>
                            </div>
                        </li>
                    </ul>
                </div>

                <!-- Right Column: Interactive Form -->
                <form class="contact-form" id="contactForm"
                    action="${pageContext.request.contextPath}/contact" method="post">

                    <c:if test="${not empty sessionScope.customer}">
                        <div class="contact-user-autofill-banner">
                            <i class="bi bi-person-check-fill" style="font-size: 16px;"></i>
                            <span>Xin chào <strong>${sessionScope.customer.fullName}</strong>! Thông tin của bạn đã được điền tự động.</span>
                        </div>
                    </c:if>

                    <c:if test="${not empty param.sent and param.sent == '1'}">
                        <div class="contact-alert contact-alert-success">
                            <i class="bi bi-check-circle-fill"></i>
                            <span><strong>Đã gửi tin nhắn thành công!</strong> Đội ngũ ShopDuck sẽ liên hệ hỗ trợ bạn sớm nhất.</span>
                        </div>
                    </c:if>

                    <c:if test="${not empty param.error}">
                        <div class="contact-alert contact-alert-error">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>${param.error}</span>
                        </div>
                    </c:if>

                    <!-- Topic quick pill selector -->
                    <div class="contact-topic-selector">
                        <label class="contact-topic-label">Bạn cần hỗ trợ về chủ đề gì?</label>
                        <div class="contact-topic-pills">
                            <label class="contact-topic-pill-label">
                                <input type="radio" name="topic" value="Tư vấn size" class="contact-topic-pill-radio" checked>
                                <i class="bi bi-tag-fill"></i> Tư vấn chọn size
                            </label>
                            <label class="contact-topic-pill-label">
                                <input type="radio" name="topic" value="Tra cứu đơn hàng" class="contact-topic-pill-radio">
                                <i class="bi bi-box-seam-fill"></i> Tra cứu đơn hàng
                            </label>
                            <label class="contact-topic-pill-label">
                                <input type="radio" name="topic" value="Đổi trả / Bảo hành" class="contact-topic-pill-radio">
                                <i class="bi bi-arrow-repeat"></i> Đổi trả hàng
                            </label>
                            <label class="contact-topic-pill-label">
                                <input type="radio" name="topic" value="Góp ý / Hợp tác" class="contact-topic-pill-radio">
                                <i class="bi bi-chat-quote-fill"></i> Hợp tác / Góp ý
                            </label>
                        </div>
                    </div>

                    <div class="contact-form-row">
                        <div class="contact-form-group">
                            <label for="contactName">Họ và tên <span class="required">*</span></label>
                            <div class="contact-input-wrap">
                                <i class="bi bi-person"></i>
                                <input type="text" id="contactName" name="name" required
                                    placeholder="Ví dụ: Nguyễn Văn A"
                                    value="${not empty param.name ? param.name : (not empty sessionScope.customer ? sessionScope.customer.fullName : '')}">
                            </div>
                        </div>
                        <div class="contact-form-group">
                            <label for="contactPhone">Số điện thoại</label>
                            <div class="contact-input-wrap">
                                <i class="bi bi-phone"></i>
                                <input type="tel" id="contactPhone" name="phone"
                                    placeholder="Ví dụ: 0987 654 321"
                                    value="${not empty param.phone ? param.phone : (not empty sessionScope.customer ? sessionScope.customer.phone : '')}">
                            </div>
                        </div>
                    </div>

                    <div class="contact-form-group">
                        <label for="contactEmail">Địa chỉ Email <span class="required">*</span></label>
                        <div class="contact-input-wrap">
                            <i class="bi bi-envelope"></i>
                            <input type="email" id="contactEmail" name="email" required
                                placeholder="name@example.com"
                                value="${not empty param.email ? param.email : (not empty sessionScope.customer ? sessionScope.customer.email : '')}">
                        </div>
                    </div>

                    <div class="contact-form-group">
                        <label for="contactMessage">Nội dung yêu cầu <span class="required">*</span></label>
                        <textarea id="contactMessage" name="message" rows="4" required
                            placeholder="Mô tả chi tiết yêu cầu của bạn (mã đơn hàng, chiều cao cân nặng để tư vấn size, mẫu muốn đổi...)...">${not empty param.message ? param.message : ''}</textarea>
                    </div>

                    <button type="submit" class="contact-submit-btn">
                        <i class="bi bi-send-fill"></i>
                        GỬI TIN NHẮN TỚI SHOPDUCK
                    </button>

                </form>

            </div>

        </div>
    </section>

    <!-- =====================================================
         FAQ SECTION PRO
    ===================================================== -->
    <section class="contact-faq-section">
        <div class="container-shopduck">
            <div class="contact-faq-header">
                <span class="contact-faq-badge">
                    <i class="bi bi-patch-question-fill"></i> HỎI ĐÁP & HỖ TRỢ KHÁCH HÀNG
                </span>
                <h2>Giải đáp nhanh các <span class="text-highlight">thắc mắc phổ biến</span></h2>
                <p>Những thông tin chi tiết và chính sách hỗ trợ bạn có thể đang tìm kiếm trước khi liên hệ</p>
            </div>

            <div class="contact-faq-grid">
                <!-- Card 1 -->
                <div class="contact-faq-card card-shipping">
                    <div class="faq-card-top">
                        <div class="faq-icon-box icon-amber">
                            <i class="bi bi-truck"></i>
                        </div>
                        <span class="faq-category-pill pill-amber">
                            <i class="bi bi-lightning-charge-fill"></i> Giao nhận tốc độ
                        </span>
                    </div>
                    <div class="faq-card-body">
                        <h3>Bao lâu thì tôi nhận được hàng?</h3>
                        <p>
                            Thời gian giao hàng tiêu chuẩn từ <strong>24h - 48h</strong> đối với khu vực TP.HCM và Hà Nội. Các tỉnh thành khác chỉ mất từ <strong>2 - 4 ngày làm việc</strong> với mã vận đơn cập nhật hành trình thời gian thực.
                        </p>
                    </div>
                    <div class="faq-card-footer">
                        <a href="${pageContext.request.contextPath}/track-order" class="faq-link">
                            <span>Tra cứu đơn hàng ngay</span> <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>

                <!-- Card 2 -->
                <div class="contact-faq-card card-check">
                    <div class="faq-card-top">
                        <div class="faq-icon-box icon-emerald">
                            <i class="bi bi-shield-check"></i>
                        </div>
                        <span class="faq-category-pill pill-emerald">
                            <i class="bi bi-check-circle-fill"></i> 100% Đồng kiểm
                        </span>
                    </div>
                    <div class="faq-card-body">
                        <h3>Tôi có được kiểm tra hàng trước khi thanh toán không?</h3>
                        <p>
                            <strong>Có!</strong> ShopDuck áp dụng chính sách <strong>đồng kiểm 100%</strong> khi nhận hàng. Quý khách hoàn toàn được mở bưu kiện kiểm tra mẫu mã, chất liệu và size trước khi trả tiền cho shipper.
                        </p>
                    </div>
                    <div class="faq-card-footer">
                        <a href="${pageContext.request.contextPath}/policy?topic=shipping" class="faq-link">
                            <span>Xem chính sách đồng kiểm</span> <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>

                <!-- Card 3 -->
                <div class="contact-faq-card card-exchange">
                    <div class="faq-card-top">
                        <div class="faq-icon-box icon-indigo">
                            <i class="bi bi-arrow-repeat"></i>
                        </div>
                        <span class="faq-category-pill pill-indigo">
                            <i class="bi bi-stars"></i> Đổi size tận tay
                        </span>
                    </div>
                    <div class="faq-card-body">
                        <h3>Nếu mặc không vừa size thì đổi trả như thế nào?</h3>
                        <p>
                            ShopDuck hỗ trợ <strong>đổi size miễn phí tận nhà trong vòng 15 ngày</strong>. Shipper sẽ mang áo mới tới đổi và thu lại áo cũ, bạn hoàn toàn không cần phải ra bưu cục gửi hàng.
                        </p>
                    </div>
                    <div class="faq-card-footer">
                        <a href="${pageContext.request.contextPath}/policy?topic=returns" class="faq-link">
                            <span>Quy trình đổi trả 15 ngày</span> <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>

                <!-- Card 4 -->
                <div class="contact-faq-card card-fee">
                    <div class="faq-card-top">
                        <div class="faq-icon-box icon-rose">
                            <i class="bi bi-gift-fill"></i>
                        </div>
                        <span class="faq-category-pill pill-rose">
                            <i class="bi bi-tag-fill"></i> Miễn phí ship
                        </span>
                    </div>
                    <div class="faq-card-body">
                        <h3>Phí vận chuyển được tính như thế nào?</h3>
                        <p>
                            ShopDuck <strong>MIỄN PHÍ VẬN CHUYỂN TOÀN QUỐC</strong> cho mọi đơn hàng từ <strong>50.000₫</strong>. Với đơn dưới 50.000₫, phí vận chuyển đồng giá ưu đãi chỉ <strong>20.000₫</strong>.
                        </p>
                    </div>
                    <div class="faq-card-footer">
                        <a href="${pageContext.request.contextPath}/products" class="faq-link">
                            <span>Khám phá ưu đãi freeship</span> <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>
            </div>

            <!-- CTA BANNER HỖ TRỢ TRỰC TIẾP -->
            <div class="contact-faq-cta-banner">
                <div class="faq-cta-content">
                    <div class="faq-cta-icon-wrap">
                        <i class="bi bi-headset"></i>
                    </div>
                    <div class="faq-cta-text">
                        <h3>Vẫn còn thắc mắc về đơn hàng hay sản phẩm?</h3>
                        <p>Đội ngũ CSKH ShopDuck luôn sẵn sàng hỗ trợ trực tuyến 24/7 để tư vấn size và giải quyết mọi yêu cầu của bạn.</p>
                    </div>
                </div>
                <div class="faq-cta-actions">
                    <button type="button" class="btn-faq-cta primary" onclick="triggerCustomerChat(event)">
                        <i class="bi bi-chat-dots-fill"></i> Nhắn tin tư vấn viên
                    </button>
                    <a href="tel:0774329190" class="btn-faq-cta secondary">
                        <i class="bi bi-telephone-fill"></i> Gọi 0774 329 190
                    </a>
                </div>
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

    <!-- KHUNG CHAT & PHẢN HỒI CHO KHÁCH HÀNG -->
    <jsp:include page="/includes/chat-widget.jsp" />

    <!-- MODAL QUÉT MÃ QR ZALO THÀNH CÔNG -->
    <div id="zaloQrModal" class="zalo-qr-modal" onclick="closeZaloModal(event)">
        <div class="zalo-qr-modal-dialog" onclick="event.stopPropagation()">
            <button type="button" class="zalo-qr-close" onclick="closeZaloModal()" aria-label="Đóng">&times;</button>
            <div class="zalo-qr-header">
                <div class="zalo-qr-badge"><i class="bi bi-qr-code"></i> Quét mã kết nối Zalo</div>
                <h3>Zalo Chăm Sóc Khách Hàng</h3>
                <p>Kết nối trực tiếp cùng <strong>Thành Công (0774 329 190)</strong></p>
            </div>
            <div class="zalo-qr-image-wrapper">
                <img src="${pageContext.request.contextPath}/images/contact/zalo_qr_thanhcong.png" alt="Mã QR Zalo Thành Công ShopDuck" />
            </div>
            <div class="zalo-qr-footer">
                <a href="https://zalo.me/0774329190/" target="_blank" rel="noopener noreferrer" class="btn-zalo-open">
                    <i class="bi bi-box-arrow-up-right"></i> Mở Zalo Thành Công (0774 329 190)
                </a>
                <p class="zalo-qr-tip">Mở ứng dụng Zalo trên điện thoại quét mã QR hoặc bấm nút trên để nhắn tin trực tiếp qua Zalo.</p>
            </div>
        </div>
    </div>

    <script>
    function triggerCustomerChat(e) {
        if (e) {
            if (typeof e.preventDefault === 'function') e.preventDefault();
            if (typeof e.stopPropagation === 'function') e.stopPropagation();
        }
        
        // 1. Kiểm tra API window.openCustomerChat từ widget
        if (typeof window.openCustomerChat === 'function') {
            window.openCustomerChat('Xin chào tư vấn viên ShopDuck, em cần hỗ trợ tư vấn sản phẩm!');
            return false;
        }

        // 2. Fallback: Kích hoạt nút bấm mở launcher
        var launcher = document.getElementById('chatLauncher');
        if (launcher) {
            launcher.click();
            return false;
        }

        // 3. Fallback: Mở trực tiếp class open trên khung chat
        var box = document.getElementById('chatBox');
        if (box) {
            box.classList.add('open');
            var input = document.getElementById('chatInputText');
            if (input) {
                setTimeout(function () {
                    try { input.focus(); } catch (err) {}
                }, 200);
            }
            return false;
        }
        return false;
    }

    function openZaloModal() {
        var modal = document.getElementById('zaloQrModal');
        if (modal) {
            modal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }
    }

    function closeZaloModal(e) {
        var modal = document.getElementById('zaloQrModal');
        if (modal) {
            modal.classList.remove('active');
            document.body.style.overflow = '';
        }
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeZaloModal();
        }
    });
    </script>
</body>

</html>