<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hỗ trợ - ShopDuck</title>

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
                <span>Hỗ trợ</span>
            </div>

            <c:choose>
                <c:when test="${topic == 'shipping'}">
                    <small>HO TRO</small>
                    <h1>Chính sách vận chuyển</h1>
                    <p>
                        Giao hàng toàn quốc nhanh chóng, minh bạch chi phí —
                        miễn phí vận chuyển cho đơn từ 50.000₫.
                    </p>
                </c:when>
                <c:when test="${topic == 'returns'}">
                    <small>HO TRO</small>
                    <h1>Chính sách đổi trả</h1>
                    <p>
                        Đổi trả miễn phí trong 15 ngày — mua sắm tại ShopDuck
                        luôn an tâm, không lo rủi ro.
                    </p>
                </c:when>
                <c:otherwise>
                    <small>HO TRO</small>
                    <h1>Câu hỏi thường gặp</h1>
                    <p>
                        Giải đáp nhanh các thắc mắc về đặt hàng, thanh toán,
                        vận chuyển và đổi trả tại ShopDuck.
                    </p>
                </c:otherwise>
            </c:choose>
        </div>
    </section>

    <!-- =====================================================
         POLICY BODY
    ===================================================== -->
    <section class="section policy-section">
        <div class="container-shopduck">

            <div class="policy-layout">

                <!-- SIDE NAV -->
                <aside class="policy-sidenav">
                    <h4>HỖ TRỢ</h4>
                    <a href="${pageContext.request.contextPath}/policy?topic=shipping"
                        class="${topic == 'shipping' ? 'active' : ''}">
                        <i class="bi bi-truck"></i> Chính sách vận chuyển
                    </a>
                    <a href="${pageContext.request.contextPath}/policy?topic=returns"
                        class="${topic == 'returns' ? 'active' : ''}">
                        <i class="bi bi-arrow-repeat"></i> Chính sách đổi trả
                    </a>
                    <a href="${pageContext.request.contextPath}/policy?topic=faq"
                        class="${topic == 'faq' ? 'active' : ''}">
                        <i class="bi bi-patch-question"></i> Câu hỏi thường gặp
                    </a>
                    <a href="${pageContext.request.contextPath}/contact">
                        <i class="bi bi-chat-dots"></i> Gửi liên hệ
                    </a>
                </aside>

                <!-- CONTENT -->
                <div class="policy-content">

                    <%-- ================= VẬN CHUYỂN ================= --%>
                    <c:if test="${topic == 'shipping'}">

                        <h2><i class="bi bi-truck"></i> Chính sách vận chuyển</h2>

                        <div class="policy-item">
                            <h3>1. Phí & thời gian giao hàng</h3>
                            <p>
                                ShopDuck áp dụng <strong>miễn phí vận chuyển toàn quốc cho đơn hàng từ 50.000₫</strong>.
                                Đơn dưới 50.000₫ tính phí cố định 15.000₫. Thời gian giao dự kiến:
                            </p>
                            <ul>
                                <li>Nội thành Hà Nội & TP. Hồ Chí Minh: <strong>1 – 2 ngày</strong></li>
                                <li>Các tỉnh thành khác: <strong>2 – 5 ngày</strong></li>
                                <li>Vùng sâu, vùng xa, hải đảo: <strong>3 – 7 ngày</strong></li>
                            </ul>
                        </div>

                        <div class="policy-item">
                            <h3>2. Đóng gói & vận chuyển</h3>
                            <p>
                                Mọi sản phẩm được đóng gói riêng bằng túi chống ẩm, chống xô lệch.
                                ShopDuck phối hợp với các đối tác vận chuyển uy tín (GHN, GHTK,
                                Viettel Post) kèm mã vận đơn theo dõi từng bước.
                            </p>
                        </div>

                        <div class="policy-item">
                            <h3>3. Kiểm tra khi nhận hàng</h3>
                            <p>
                                Bạn được quyền <strong>mở hàng kiểm tra trước khi thanh toán</strong>
                                (áp dụng với đơn COD). Nếu phát hiện lỗi, sai mẫu hoặc sai size,
                                bạn có thể từ chối nhận ngay — được hoàn 100% giá trị đơn.
                            </p>
                        </div>

                        <div class="policy-item">
                            <h3>4. Trễ đơn & ngoại lệ</h3>
                            <p>
                                Trường hợp đơn giao chậm hơn dự kiến quá 3 ngày vì lỗi phía ShopDuck,
                                bạn sẽ được tặng mã giảm giá cho lần mua kế tiếp. Thời tiết, thiên tai
                                hoặc giãn cách có thể ảnh hưởng tiến độ giao — đội ngũ hỗ trợ sẽ chủ
                                động thông báo qua số điện thoại/email của bạn.
                            </p>
                        </div>

                    </c:if>

                    <%-- ================= ĐỔI TRẢ ================= --%>
                    <c:if test="${topic == 'returns'}">

                        <h2><i class="bi bi-arrow-repeat"></i> Chính sách đổi trả</h2>

                        <div class="policy-item">
                            <h3>1. Điều kiện đổi trả</h3>
                            <p>
                                ShopDuck hỗ trợ đổi trả trong <strong>15 ngày kể từ khi nhận hàng</strong>
                                với các điều kiện:
                            </p>
                            <ul>
                                <li>Sản phẩm còn nguyên tag, chưa qua giặt và sử dụng</li>
                                <li>Sản phẩm lỗi do nhà sản xuất, sai mẫu/sai size so với đơn đặt</li>
                                <li>Giữ hóa đơn hoặc mã đơn hàng để đối chiếu</li>
                            </ul>
                        </div>

                        <div class="policy-item">
                            <h3>2. Cách thức đổi trả</h3>
                            <p>
                                Truy cập <strong>Đơn mua</strong> trên tài khoản, chọn đơn hàng cần đổi
                                trả và gửi yêu cầu kèm lý do (kèm ảnh nếu sản phẩm lỗi). Bộ phận CSKH
                                phản hồi trong 24 giờ làm việc và hướng dẫn gửi trả hàng — phí đổi trả
                                do ShopDuck chịu nếu lỗi thuộc về bên bán.
                            </p>
                        </div>

                        <div class="policy-item">
                            <h3>3. Hoàn tiền</h3>
                            <p>
                                Sau khi nhận hàng trả và kiểm tra chất lượng (tối đa 48 giờ), ShopDuck
                                hoàn tiền theo hình thức: <strong>hoàn vào ví ShopDuck</strong> (nhận
                                ngay, kèm ưu đãi) hoặc chuyển khoản/ngược về cổng thanh toán trong
                                3 – 5 ngày làm việc.
                            </p>
                        </div>

                        <div class="policy-item">
                            <h3>4. Trường hợp không chấp nhận đổi trả</h3>
                            <ul>
                                <li>Sản phẩm đã qua giặt, có mùi, mất tag phụ</li>
                                <li>Quá 15 ngày kể từ ngày nhận hàng</li>
                                <li>Sản phẩm khuyến mãi đánh dấu "Không đổi trả" trên trang chi tiết</li>
                            </ul>
                        </div>

                    </c:if>

                    <%-- ================= FAQ ================= --%>
                    <c:if test="${topic == 'faq'}">

                        <h2><i class="bi bi-patch-question"></i> Câu hỏi thường gặp</h2>

                        <details class="faq-item" open>
                            <summary>Làm sao đặt hàng trên ShopDuck?</summary>
                            <p>
                                Chọn sản phẩm → thêm vào giỏ → bấm giỏ hàng → "Thanh toán". Bạn có thể mua
                                không cần tài khoản (nhập thông tin nhận hàng trực tiếp) hoặc đăng nhập để
                                theo dõi đơn và đổi trả dễ dàng hơn.
                            </p>
                        </details>

                        <details class="faq-item">
                            <summary>ShopDuck nhận những hình thức thanh toán nào?</summary>
                            <p>
                                Thanh toán khi nhận hàng (COD), chuyển khoản ngân hàng và ví điện tử
                                (MoMo/ZaloPay/VNPay) đã liên kết với tài khoản. Mọi giao dịch được mã hóa,
                                an toàn tuyệt đối.
                            </p>
                        </details>

                        <details class="faq-item">
                            <summary>Mã giảm giá dùng thế nào?</summary>
                            <p>
                                Xem danh sách mã đang chạy ở trang
                                <a href="${pageContext.request.contextPath}/promotions">Khuyến mãi</a>,
                                sao chép mã và dán vào ô "Mã giảm giá" ở bước thanh toán. Điều kiện đơn
                                tối thiểu và hạn dùng được ghi rõ trên từng mã.
                            </p>
                        </details>

                        <details class="faq-item">
                            <summary>Không vừa size, có đổi được không?</summary>
                            <p>
                                Có — bạn được đổi size trong 15 ngày kể từ khi nhận hàng, sản phẩm còn
                                nguyên tag và chưa qua sử dụng. Xem chi tiết tại
                                <a href="${pageContext.request.contextPath}/policy?topic=returns">Chính sách đổi trả</a>.
                            </p>
                        </details>

                        <details class="faq-item">
                            <summary>Đơn hàng mất bao lâu để giao?</summary>
                            <p>
                                Nội thành HN & HCM 1 – 2 ngày, tỉnh khác 2 – 5 ngày. Xem chi tiết tại
                                <a href="${pageContext.request.contextPath}/policy?topic=shipping">Chính sách vận chuyển</a>.
                                Mỗi đơn đều có mã vận đơn để bạn theo dõi.
                            </p>
                        </details>

                        <details class="faq-item">
                            <summary>Liên hệ hỗ trợ bằng cách nào?</summary>
                            <p>
                                Gọi hotline <strong>0774 329 190</strong> (24/7), email
                                <strong>support@shopduck.com</strong> hoặc dùng khung chat "Hỗ trợ & Phản hồi"
                                góc màn hình — chúng tôi phản hồi trong 24 giờ.
                            </p>
                        </details>

                    </c:if>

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

</body>

</html>