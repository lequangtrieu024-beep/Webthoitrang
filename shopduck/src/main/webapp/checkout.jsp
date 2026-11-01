<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:if test="${empty sessionScope.customerId}">
    <c:redirect url="/login?redirect=${pageContext.request.contextPath}/checkout&msg=checkout" />
</c:if>

<c:if test="${empty cart || empty cart.items}">
    <c:redirect url="/cart" />
</c:if>

<fmt:formatNumber var="grandTotalRaw" value="${cart.grandTotal}" pattern="#" />

<!DOCTYPE html>
<html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Thanh toán - ShopDuck</title>
                    <meta name="description" content="Thanh toán đơn hàng ShopDuck - An toàn, nhanh chóng, bảo mật">

                    <!-- Google Fonts — matches main site -->
                    <link rel="preconnect" href="https://fonts.googleapis.com">
                    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Space+Grotesk:wght@400;500;600;700;800&display=swap">

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS -->
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%=System.currentTimeMillis()%>">
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/checkout.css?v=<%=System.currentTimeMillis()%>">
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%=System.currentTimeMillis()%>">
                </head>


                <body data-context-path="${pageContext.request.contextPath}"
                    data-linked-wallet="${not empty sessionScope.linkedWalletType ? 'true' : 'false'}"
                    data-linked-wallet-type="${sessionScope.linkedWalletType != null ? sessionScope.linkedWalletType : ''}">

                    <!-- ==================================================
                         TOP BAR ANNOUNCEMENT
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
                         PAGE HERO PRO (TIẾN HÀNH THANH TOÁN)
                    ===================================================== -->
                    <section class="about-hero-pro checkout-hero-pro">
                        <div class="container-shopduck">
                            <div class="page-hero-breadcrumb" style="display:flex; justify-content:center; align-items:center; gap:8px; margin-bottom:14px; font-size:13px; color:#94a3b8;">
                                <a href="${pageContext.request.contextPath}/" style="color:#64748b; text-decoration:none;">Trang chủ</a>
                                <i class="bi bi-chevron-right" style="font-size:11px;"></i>
                                <a href="${pageContext.request.contextPath}/cart" style="color:#64748b; text-decoration:none;">Giỏ hàng</a>
                                <i class="bi bi-chevron-right" style="font-size:11px;"></i>
                                <span style="color:#0f172a; font-weight:600;">Thanh toán</span>
                            </div>
                            <div>
                                <span class="about-hero-badge">
                                    <i class="bi bi-shield-check"></i> BẢO MẬT THANH TOÁN 100% & GIAO HÀNG TẬN NƠI
                                </span>
                            </div>
                            <h1>Tiến hành <span class="text-highlight">thanh toán</span></h1>
                            <p class="about-hero-subtitle">
                                Hoàn tất thông tin nhận hàng và phương thức thanh toán an toàn để chúng tôi xử lý đơn hàng tới bạn nhanh nhất.
                            </p>
                            <div class="about-hero-pills">
                                <span class="about-hero-pill"><i class="bi bi-shield-lock-fill"></i> Bảo mật SSL 256-bit</span>
                                <span class="about-hero-pill"><i class="bi bi-arrow-repeat"></i> Đổi trả 15 ngày linh hoạt</span>
                                <span class="about-hero-pill"><i class="bi bi-truck"></i> Giao hàng toàn quốc từ 24h</span>
                                <span class="about-hero-pill"><i class="bi bi-headset"></i> Hỗ trợ chuẩn chu đáo</span>
                            </div>
                        </div>
                    </section>

                    <!-- ==================================================
     MAIN CHECKOUT
================================================== -->
                    <main class="checkout-section">
                        <div class="checkout-container">

                            <c:if test="${param.walletLinked == '1'}">
                                <div
                                    style="background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 12px 18px; border-radius: 10px; margin-bottom: 20px; font-size: 14px; display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-check-circle-fill" style="color: #10b981; font-size: 18px;"></i>
                                    <span><strong>Thành công!</strong> Bạn đã liên kết ví điện tử với ShopDuck. Giờ đây
                                        bạn có thể thanh toán siêu tốc 1 chạm!</span>
                                </div>
                            </c:if>

                            <c:if test="${param.walletUnlinked == '1'}">
                                <div
                                    style="background: #fffbeb; color: #92400e; border: 1px solid #fde68a; padding: 12px 18px; border-radius: 10px; margin-bottom: 20px; font-size: 14px; display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-info-circle-fill" style="color: #f59e0b; font-size: 18px;"></i>
                                    <span><strong>Đã hủy liên kết ví điện tử thành công.</strong> Bạn có thể liên kết
                                        lại bất cứ lúc nào!</span>
                                </div>
                            </c:if>

                            <c:if test="${param.walletTopup == '1'}">
                                <div
                                    style="background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 12px 18px; border-radius: 10px; margin-bottom: 20px; font-size: 14px; display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-check-circle-fill" style="color: #10b981; font-size: 18px;"></i>
                                    <span><strong>Nạp tiền ví thành công!</strong> Số dư ví điện tử của bạn đã được cập
                                        nhật. Bạn có thể bấm Đặt hàng ngay!</span>
                                </div>
                            </c:if>

                            <c:if test="${not empty errorMessage or not empty param.momoError}">
                                <div class="alert-error"
                                    style="background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; padding: 14px 18px; border-radius: 10px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-exclamation-triangle-fill" style="font-size: 20px;"></i>
                                    <span>
                                        <c:out value="${not empty errorMessage ? errorMessage : param.momoError}" />
                                    </span>
                                </div>
                            </c:if>

                            <form id="checkoutForm" action="${pageContext.request.contextPath}/checkout" method="post"
                                class="checkout-layout" novalidate>
                                <input type="hidden" name="buyNow" value="${isBuyNow ? 'true' : 'false'}">

                                <!-- ==================================================
                 LEFT - SHIPPING & PAYMENT FORM
            ================================================== -->
                                <div class="checkout-form-area">

                                    <!-- 1. THÔNG TIN GIAO HÀNG -->
                                    <section class="form-box">
                                        <h2>
                                            <i class="bi bi-geo-alt"></i> Thông tin nhận hàng
                                        </h2>

                                        <!-- BADGE TÀI KHOẢN ĐANG ĐẶT HÀNG -->
                                        <div style="display:flex; align-items:center; justify-content:space-between; padding:14px 16px; background:linear-gradient(135deg,#f8fafc,#f1f5f9); border:1.5px solid #e2e8f0; border-radius:14px; margin-bottom:22px; gap:12px;">
                                            <div style="display:flex; align-items:center; gap:12px;">
                                                <div style="width:40px; height:40px; border-radius:50%; background:linear-gradient(135deg,#6366f1,#8b5cf6); color:#fff; display:flex; align-items:center; justify-content:center; font-size:17px; flex-shrink:0; box-shadow:0 4px 12px rgba(99,102,241,.3);">
                                                    <i class="bi bi-person-fill"></i>
                                                </div>
                                                <div>
                                                    <div style="font-size:13.5px; font-weight:700; color:#0f172a; margin-bottom:2px;">Xin chào, <c:out value="${customer != null ? customer.fullName : sessionScope.fullName}" /></div>
                                                    <div style="font-size:12px; color:#64748b;"><i class="bi bi-envelope" style="margin-right:4px;"></i><c:out value="${customer != null ? customer.email : sessionScope.email}" /></div>
                                                </div>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/logout?redirect=${pageContext.request.contextPath}/checkout"
                                                style="font-size:12px; font-weight:600; color:#94a3b8; text-decoration:none; display:flex; align-items:center; gap:5px; white-space:nowrap; padding:7px 12px; border:1.5px solid #e2e8f0; border-radius:8px; background:#fff; transition:all .2s;"
                                                onmouseover="this.style.borderColor='#ef4444';this.style.color='#ef4444';"
                                                onmouseout="this.style.borderColor='#e2e8f0';this.style.color='#94a3b8';">
                                                <i class="bi bi-box-arrow-right"></i> Đổi tài khoản
                                            </a>
                                        </div>

                                        <div class="form-grid">
                                            <div class="form-group full">
                                                <label for="fullname">Họ và tên <span class="required">*</span></label>
                                                <input type="text" id="fullname" name="fullname"
                                                    placeholder="Ví dụ: Nguyễn Văn A"
                                                    value="${customer != null ? customer.fullName : ''}" required>
                                                <small class="error-text" id="fullnameError"></small>
                                            </div>

                                            <div class="form-group">
                                                <label for="phone">Số điện thoại <span class="required">*</span></label>
                                                <input type="tel" id="phone" name="phone"
                                                    placeholder="Ví dụ: 0987654321"
                                                    value="${customer != null ? customer.phone : ''}" required>
                                                <small class="error-text" id="phoneError"></small>
                                            </div>

                                            <div class="form-group">
                                                <label for="email">Địa chỉ Email <span class="required">*</span></label>
                                                <input type="email" id="email" name="email"
                                                    placeholder="email@example.com"
                                                    value="${customer != null ? customer.email : ''}" required>
                                                <small class="error-text" id="emailError"></small>
                                            </div>

                                            <div class="form-group full">
                                                <label for="address">Địa chỉ nhà (Số nhà, Tên đường) <span
                                                        class="required">*</span></label>
                                                <input type="text" id="address" name="address"
                                                    placeholder="Số 123 đường ABC, phường XYZ"
                                                    value="${customer != null ? customer.address : ''}" required>
                                                <small class="error-text" id="addressError"></small>
                                            </div>

                                            <div class="form-group">
                                                <label for="city">Tỉnh / Thành phố <span
                                                        class="required">*</span></label>
                                                <select id="city" name="city" required>
                                                    <option value="">-- Chọn Tỉnh / Thành phố --</option>
                                                    <option value="Hà Nội" selected>Hà Nội</option>
                                                    <option value="Hồ Chí Minh">TP. Hồ Chí Minh</option>
                                                    <option value="Đà Nẵng">Đà Nẵng</option>
                                                    <option value="Hải Phòng">Hải Phòng</option>
                                                    <option value="Cần Thơ">Cần Thơ</option>
                                                    <option value="Bình Dương">Bình Dương</option>
                                                    <option value="Đồng Nai">Đồng Nai</option>
                                                    <option value="Quảng Ninh">Quảng Ninh</option>
                                                    <option value="Khánh Hòa">Khánh Hòa</option>
                                                    <option value="Khác">Tỉnh thành khác</option>
                                                </select>
                                            </div>

                                            <div class="form-group">
                                                <label for="district">Quận / Huyện</label>
                                                <select id="district" name="district">
                                                    <option value="Cầu Giấy" selected>Quận Cầu Giấy</option>
                                                    <option value="Đống Đa">Quận Đống Đa</option>
                                                    <option value="Ba Đình">Quận Ba Đình</option>
                                                    <option value="Hoàn Kiếm">Quận Hoàn Kiếm</option>
                                                    <option value="Hai Bà Trưng">Quận Hai Bà Trưng</option>
                                                    <option value="Thanh Xuân">Quận Thanh Xuân</option>
                                                    <option value="Nam Từ Liêm">Quận Nam Từ Liêm</option>
                                                    <option value="Bắc Từ Liêm">Quận Bắc Từ Liêm</option>
                                                    <option value="Hà Đông">Quận Hà Đông</option>
                                                    <option value="Quận 1">Quận 1 (TP.HCM)</option>
                                                    <option value="Quận 3">Quận 3 (TP.HCM)</option>
                                                    <option value="Khác">Quận / Huyện khác</option>
                                                </select>
                                            </div>
                                        </div>
                                    </section>

                                    <!-- 2. PHƯƠNG THỨC THANH TOÁN -->
                                    <section class="form-box">
                                        <h2>
                                            <i class="bi bi-credit-card"></i> Phương thức thanh toán
                                        </h2>

                                        <div class="payment-methods">
                                            <!-- 0. VÍ MOMO ĐÃ LIÊN KẾT (THANH TOÁN 1 CHẠM TRỪ TIỀN VÍ) -->
                                            <c:choose>
                                                <c:when test="${not empty sessionScope.linkedWalletType}">
                                                    <label class="payment-item active" data-method="wallet" id="walletMethodItem" style="border: 2px solid #a50064; background: #fff5f9;">
                                                        <input type="radio" name="payment" value="wallet" checked>

                                                        <div class="payment-icon" style="background: linear-gradient(135deg, #a50064 0%, #be185d 100%); color: #fff; box-shadow: 0 4px 12px rgba(165,0,100,0.3);">
                                                            <i class="bi bi-wallet-fill"></i>
                                                        </div>

                                                        <div class="payment-content">
                                                            <div class="payment-header-row">
                                                                <strong style="color: #a50064; font-size: 15px;">Ví MoMo Đã Liên Kết</strong>
                                                                <span class="pay-badge" style="background: #10b981; color: #fff; font-weight: 700;">
                                                                    <i class="bi bi-shield-check"></i> Đã liên kết &bull; Trừ tiền ví
                                                                </span>
                                                            </div>
                                                            <span style="color: #475569;">
                                                                Ví MoMo: <strong>${sessionScope.linkedWalletPhone}</strong> (${sessionScope.linkedWalletName}) &bull; Số dư ví: <strong style="color: #059669; font-weight: 800;"><fmt:formatNumber value="${sessionScope.walletBalance}" type="number" groupingUsed="true" />đ</strong>
                                                            </span>
                                                        </div>

                                                        <i class="bi bi-check-circle-fill payment-check" style="color: #a50064;"></i>
                                                    </label>
                                                </c:when>
                                                <c:otherwise>
                                                    <label class="payment-item" data-method="wallet-unlinked" id="walletUnlinkedItem" style="border: 1.5px dashed #f472b6; background: #fdf2f8;">
                                                        <input type="radio" name="payment" value="wallet" style="display:none;">

                                                        <div class="payment-icon" style="background: #fdf2f8; color: #a50064; border: 1.5px dashed #f472b6;">
                                                            <i class="bi bi-wallet2"></i>
                                                        </div>

                                                        <div class="payment-content">
                                                            <div class="payment-header-row">
                                                                <strong style="color: #a50064;">Ví MoMo Liên Kết</strong>
                                                                <a href="${pageContext.request.contextPath}/link-wallet?type=momo&redirect=${pageContext.request.contextPath}/checkout" 
                                                                   class="pay-badge" style="background: #a50064; color: #fff; text-decoration: none; font-weight: 700; display: inline-flex; align-items: center; gap: 4px; padding: 4px 10px; border-radius: 6px;">
                                                                    <i class="bi bi-link-45deg"></i> Bấm để liên kết ngay
                                                                </a>
                                                            </div>
                                                            <span style="color: #64748b;">Chưa liên kết ví MoMo. Bấm "Liên kết ngay" để liên kết ví thanh toán 1 chạm siêu nhanh!</span>
                                                        </div>
                                                    </label>
                                                </c:otherwise>
                                            </c:choose>

                                            <!-- 1. COD -->
                                            <label class="payment-item ${empty sessionScope.linkedWalletType ? 'active' : ''}" data-method="cod">
                                                <input type="radio" name="payment" value="cod" ${empty sessionScope.linkedWalletType ? 'checked' : ''}>

                                                <div class="payment-icon icon-cod">
                                                    <i class="bi bi-cash-stack"></i>
                                                </div>

                                                <div class="payment-content">
                                                    <div class="payment-header-row">
                                                        <strong>Thanh toán khi nhận hàng (COD)</strong>
                                                        <span class="pay-badge badge-cash">Tiền mặt</span>
                                                    </div>
                                                    <span>Thanh toán tiền mặt cho shipper khi nhận được hàng.</span>
                                                </div>

                                                <i class="bi bi-check-circle-fill payment-check"></i>
                                            </label>

                                            <!-- 2. BANK (VIETQR) -->
                                            <label class="payment-item" data-method="bank">
                                                <input type="radio" name="payment" value="bank">

                                                <div class="payment-icon icon-bank">
                                                    <i class="bi bi-qr-code-scan"></i>
                                                </div>

                                                <div class="payment-content">
                                                    <div class="payment-header-row">
                                                        <strong>Chuyển khoản ngân hàng qua mã QR (VietQR)</strong>
                                                        <span class="pay-badge badge-vietqr">Quét mã QR</span>
                                                    </div>
                                                    <span>Quét mã VietQR bằng mọi ứng dụng ngân hàng (MB, VCB,
                                                        Techcombank,...).</span>
                                                </div>

                                                <i class="bi bi-check-circle-fill payment-check"></i>
                                            </label>

                                            <!-- 3. THANH TOÁN VÍ MOMO THẬT -->
                                            <label class="payment-item" data-method="momo" id="momoMethodItem">
                                                <input type="radio" name="payment" value="momo">

                                                <div class="payment-icon" style="background: #a50064; color: #fff;">
                                                    <i class="bi bi-wallet2"></i>
                                                </div>

                                                <div class="payment-content">
                                                    <div class="payment-header-row">
                                                        <strong>Ví MoMo (VietQR Napas 247)</strong>
                                                        <span class="pay-badge" style="background: #a50064; color: #fff; font-weight: 700;">
                                                            <i class="bi bi-qr-code"></i> Quét mã MoMo
                                                        </span>
                                                    </div>
                                                    <span>Quét mã QR bằng App MoMo hoặc ứng dụng ngân hàng bất kỳ.</span>
                                                </div>

                                                <i class="bi bi-check-circle-fill payment-check"></i>
                                            </label>

                                        </div>

                                        <!-- Panel chi tiết từng phương thức thanh toán -->
                                        <div class="payment-details-container">
                                            <!-- 0. Panel Ví MoMo Đã Liên Kết -->
                                            <c:if test="${not empty sessionScope.linkedWalletType}">
                                                <div id="panel-wallet" class="payment-detail-card active">
                                                    <div style="background: linear-gradient(135deg, #fdf2f8 0%, #fff1f2 100%); border: 1.5px solid #f472b6; border-radius: 14px; padding: 18px;">
                                                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px; border-bottom:1px dashed #fbcfe8; padding-bottom:12px;">
                                                            <div style="display:flex; align-items:center; gap:12px;">
                                                                <div style="width:44px; height:44px; border-radius:12px; background:#a50064; color:#fff; display:flex; align-items:center; justify-content:center; font-size:22px; box-shadow:0 4px 12px rgba(165,0,100,0.25);">
                                                                    <i class="bi bi-wallet-fill"></i>
                                                                </div>
                                                                <div>
                                                                    <strong style="color:#831843; font-size:15.5px; display:block;">Ví MoMo: ${sessionScope.linkedWalletPhone}</strong>
                                                                    <span style="font-size:13px; color:#9d174d;">Chủ tài khoản ví: <strong style="text-transform:uppercase;">${sessionScope.linkedWalletName}</strong></span>
                                                                </div>
                                                            </div>
                                                            <div style="display:flex; gap:8px;">
                                                                <a href="${pageContext.request.contextPath}/link-wallet?type=momo&redirect=${pageContext.request.contextPath}/checkout" 
                                                                   style="background:#fff; border:1px solid #f472b6; color:#a50064; padding:5px 12px; border-radius:8px; font-size:12px; font-weight:600; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                                                    <i class="bi bi-arrow-repeat"></i> Đổi ví
                                                                </a>
                                                                <button type="button" onclick="unlinkWallet()" style="background:#fff; border:1px solid #ef4444; color:#ef4444; padding:5px 12px; border-radius:8px; font-size:12px; font-weight:600; cursor:pointer;">
                                                                    <i class="bi bi-x-circle"></i> Hủy liên kết
                                                                </button>
                                                            </div>
                                                        </div>

                                                        <div style="display:flex; justify-content:space-between; margin-bottom:9px; font-size:13.5px;">
                                                            <span style="color:#64748b;">Số dư ví MoMo hiện tại:</span>
                                                            <strong style="color:#059669; font-size:15.5px;"><fmt:formatNumber value="${sessionScope.walletBalance}" type="number" groupingUsed="true" />đ</strong>
                                                        </div>
                                                        <div style="display:flex; justify-content:space-between; margin-bottom:9px; font-size:13.5px;">
                                                            <span style="color:#64748b;">Số tiền cần thanh toán:</span>
                                                            <strong style="color:#dc2626; font-size:16px; font-weight:800;"><fmt:formatNumber value="${cart.grandTotal}" type="number" groupingUsed="true" />đ</strong>
                                                        </div>
                                                        <div style="display:flex; justify-content:space-between; font-size:13.5px; border-top:1px dashed #fbcfe8; padding-top:9px;">
                                                            <span style="color:#64748b;">Số dư ví dự kiến còn lại:</span>
                                                            <strong style="color:#1e40af; font-size:15px;">
                                                                <fmt:formatNumber value="${sessionScope.walletBalance - cart.grandTotal}" type="number" groupingUsed="true" />đ
                                                            </strong>
                                                        </div>

                                                        <c:choose>
                                                            <c:when test="${sessionScope.walletBalance >= cart.grandTotal}">
                                                                <div style="margin-top:12px; padding:10px 14px; background:#ecfdf5; border:1px solid #a7f3d0; border-radius:10px; color:#065f46; font-size:13px; display:flex; align-items:center; gap:8px;">
                                                                    <i class="bi bi-check-circle-fill" style="color:#10b981; font-size:16px;"></i>
                                                                    <span>Số dư ví MoMo đủ để thanh toán. Bấm nút <strong>"THANH TOÁN BẰNG VÍ MOMO"</strong> bên phải để trừ tiền và nhận đơn hàng ngay!</span>
                                                                </div>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div style="margin-top:12px; padding:10px 14px; background:#fef2f2; border:1px solid #fecaca; border-radius:10px; color:#b91c1c; font-size:13px; display:flex; align-items:center; gap:8px;">
                                                                    <i class="bi bi-exclamation-triangle-fill" style="color:#ef4444; font-size:16px;"></i>
                                                                    <span>Số dư ví không đủ. Vui lòng nạp thêm tiền vào ví hoặc chọn phương thức COD / Chuyển khoản VietQR bên dưới!</span>
                                                                </div>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </div>
                                            </c:if>

                                            <!-- 1. COD Panel -->
                                            <div id="panel-cod" class="payment-detail-card ${empty sessionScope.linkedWalletType ? 'active' : ''}">
                                                <div class="cod-note-box">
                                                    <i class="bi bi-shield-check"></i>
                                                    <div>
                                                        <strong>Thanh toán tiền mặt khi nhận hàng</strong>
                                                        <p>Bạn sẽ kiểm tra hàng trước khi thanh toán cho nhân viên giao
                                                            hàng
                                                            tận nơi. Vui lòng chuẩn bị sẵn số tiền thanh toán.</p>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- 2. VietQR Bank Panel -->
                                            <div id="panel-bank" class="payment-detail-card">
                                                <div class="qr-payment-layout">
                                                    <div class="qr-code-box">
                                                        <div class="qr-image-wrapper">
                                                            <img id="vietqrImage"
                                                                src="https://img.vietqr.io/image/MB-40020720059999-compact2.png?amount=${grandTotalRaw}&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK"
                                                                alt="Mã VietQR MB Bank">
                                                        </div>
                                                        <span class="qr-caption"><i class="bi bi-camera"></i> Quét bằng
                                                            App
                                                            ngân hàng bất kỳ</span>
                                                    </div>

                                                    <div class="qr-info-box">
                                                        <div class="qr-info-header bank-theme">
                                                            <i class="bi bi-bank2"></i>
                                                            <span>MB Bank (Ngân hàng TMCP Quân Đội)</span>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Số tài khoản:</span>
                                                            <div class="qr-info-val-wrap">
                                                                <strong class="highlight-text"
                                                                    id="bankAccNumber">40020720059999</strong>
                                                                <button type="button" class="btn-copy-code"
                                                                    data-copy="40020720059999"
                                                                    title="Sao chép số tài khoản">
                                                                    <i class="bi bi-clipboard"></i> Sao chép
                                                                </button>
                                                            </div>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Chủ tài khoản:</span>
                                                            <strong>MAI THANH CONG</strong>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Số tiền tạm tính:</span>
                                                            <strong class="price-highlight" id="qrBankAmount">
                                                                <fmt:formatNumber value="${cart.grandTotal}"
                                                                    type="number" groupingUsed="true" />đ
                                                            </strong>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Nội dung CK:</span>
                                                            <span class="qr-info-hint">Mã đơn hàng sẽ tạo sau khi bấm
                                                                <strong>"ĐẶT HÀNG"</strong></span>
                                                                                   <!-- 3. Ví MoMo Panel (QUÉT MÃ MOMO VIETQR THẬT) -->
                                            <div id="panel-momo" class="payment-detail-card">
                                                <div class="qr-payment-layout">
                                                    <div class="qr-code-box">
                                                        <div class="qr-image-wrapper" style="border: 2px solid #f472b6;">
                                                            <img id="momoQrImage"
                                                                src="https://img.vietqr.io/image/971025-0774329190-compact2.png?amount=${grandTotalRaw}&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK"
                                                                onerror="this.src='${pageContext.request.contextPath}/images/momo-qr.png'"
                                                                alt="Mã QR Ví MoMo MAI THANH CONG">
                                                        </div>
                                                        <span class="qr-caption" style="color: #a50064; font-weight: 700;">
                                                            <i class="bi bi-phone"></i> Quét bằng App MoMo hoặc Ngân hàng
                                                        </span>
                                                    </div>

                                                    <div class="qr-info-box">
                                                        <div class="qr-info-header" style="background: #fdf2f8; color: #a50064; border-bottom: 1.5px solid #fbcfe8;">
                                                            <i class="bi bi-wallet2"></i>
                                                            <span>Ví Điện Tử MoMo (VietQR Napas 247)</span>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Chủ tài khoản:</span>
                                                            <strong style="text-transform: uppercase; color: #831843;">MAI THANH CONG</strong>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Số ĐT Ví MoMo:</span>
                                                            <div class="qr-info-val-wrap">
                                                                <strong class="highlight-text" style="color: #a50064;" id="momoAccNumber">0774 329 190</strong>
                                                                <button type="button" class="btn-copy-code"
                                                                    data-copy="0774329190"
                                                                    title="Sao chép số MoMo">
                                                                    <i class="bi bi-clipboard"></i> Sao chép
                                                                </button>
                                                            </div>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Số tiền tạm tính:</span>
                                                            <strong class="price-highlight" style="color: #a50064;" id="qrMoMoAmount">
                                                                <fmt:formatNumber value="${cart.grandTotal}"
                                                                    type="number" groupingUsed="true" />đ
                                                            </strong>
                                                        </div>

                                                        <div class="qr-info-row">
                                                            <span class="qr-info-label">Nội dung CK:</span>
                                                            <span class="qr-info-hint">Mã đơn hàng sẽ tạo sau khi bấm
                                                                <strong>"ĐẶT HÀNG"</strong></span>
                                                        </div>

                                                        <div class="qr-help-note" style="background: #fff1f2; border: 1px solid #fecdd3; color: #9f1239;">
                                                            <i class="bi bi-info-circle-fill" style="color: #e11d48;"></i>
                                                            Mở App <strong>MoMo</strong> (hoặc app ngân hàng bất kỳ) chọn <strong>"Quét mã"</strong> để thanh toán tiền thật vào Ví MoMo mà không bị lỗi.
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </section>


                                </div>

                                <!-- ==================================================
                 RIGHT - ORDER SUMMARY
            ================================================== -->
                                <aside class="order-summary">
                                    <h2>Đơn hàng của bạn (${cart.totalQuantity} sản phẩm)</h2>

                                    <!-- PRODUCT LIST -->
                                    <div class="checkout-product-list"
                                        style="max-height: 380px; overflow-y: auto; margin-bottom: 20px;">
                                        <c:forEach var="item" items="${cart.items}">
                                            <div class="checkout-product">
                                                <div class="checkout-product-image">
                                                    <c:choose>
                                                        <c:when test="${not empty item.product.image}">
                                                            <img src="${pageContext.request.contextPath}/images/${item.product.image}"
                                                                alt="${item.product.name}">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="${pageContext.request.contextPath}/images/no-image.png"
                                                                alt="${item.product.name}">
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <span>${item.quantity}</span>
                                                </div>

                                                <div class="checkout-product-info">
                                                    <h3>
                                                        <c:out value="${item.product.name}" />
                                                    </h3>
                                                    <p>Màu:
                                                        <c:out value="${item.color}" />
                                                    </p>
                                                    <p>Size:
                                                        <c:out value="${item.size}" />
                                                    </p>
                                                </div>

                                                <strong>
                                                    <fmt:formatNumber value="${item.subtotal}" type="number"
                                                        groupingUsed="true" />đ
                                                </strong>
                                            </div>
                                        </c:forEach>
                                    </div>

                                    <!-- DANH SÁCH VOUCHER KHUYẾN MÃI CÓ HẠN SỬ DỤNG -->
                                    <div class="voucher-section" style="margin-bottom: 18px;">
                                        <div
                                            style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 8px;">
                                            <span
                                                style="font-size: 13px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 6px;">
                                                <i class="bi bi-ticket-perforated-fill" style="color: #f59e0b;"></i> Mã
                                                giảm giá dành cho bạn
                                            </span>
                                            <c:if test="${not empty activeCoupons}">
                                                <span
                                                    style="font-size: 11.5px; color: #2563eb; font-weight: 600;">${fn:length(activeCoupons)}
                                                    mã có sẵn</span>
                                            </c:if>
                                        </div>

                                        <!-- VOUCHER CARDS CONTAINER -->
                                        <c:if test="${not empty activeCoupons}">
                                            <div class="voucher-list-scroll"
                                                style="max-height: 200px; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; margin-bottom: 12px; padding-right: 4px;">
                                                <c:forEach var="vc" items="${activeCoupons}">
                                                    <div class="voucher-ticket-card" id="vc-card-${vc.code}"
                                                        style="background: #fff; border: 1px dashed #cbd5e1; border-left: 4px solid #f59e0b; border-radius: 8px; padding: 10px 12px; display: flex; justify-content: space-between; align-items: center; gap: 10px; transition: all 0.2s;">
                                                        <div style="flex: 1; min-width: 0;">
                                                            <div
                                                                style="display: flex; align-items: center; gap: 6px; flex-wrap: wrap;">
                                                                <strong
                                                                    style="font-family: monospace; font-size: 13px; color: #d97706; background: #fef3c7; padding: 2px 6px; border-radius: 4px;">
                                                                    ${vc.code}
                                                                </strong>
                                                                <span
                                                                    style="font-size: 12.5px; font-weight: 700; color: #0f172a;">
                                                                    <c:choose>
                                                                        <c:when test="${vc.discountType == 'PERCENT'}">
                                                                            Giảm
                                                                            <fmt:formatNumber
                                                                                value="${vc.discountValue}"
                                                                                pattern="#" />%
                                                                        </c:when>
                                                                        <c:otherwise>Giảm
                                                                            <fmt:formatNumber
                                                                                value="${vc.discountValue}"
                                                                                type="number" groupingUsed="true" />đ
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </span>
                                                            </div>
                                                            <div
                                                                style="font-size: 11.5px; color: #64748b; margin-top: 3px;">
                                                                <c:choose>
                                                                    <c:when test="${vc.minOrderAmount > 0}">Đơn từ
                                                                        <fmt:formatNumber value="${vc.minOrderAmount}"
                                                                            type="number" groupingUsed="true" />đ
                                                                    </c:when>
                                                                    <c:otherwise>Mọi đơn hàng</c:otherwise>
                                                                </c:choose>
                                                                &bull; <span
                                                                    style="color: #ea580c; font-weight: 600;"><i
                                                                        class="bi bi-clock-history"></i> HSD:
                                                                    ${vc.formattedExpiry}
                                                                    (${vc.remainingTimeText})</span>
                                                            </div>
                                                        </div>
                                                        <button type="button" class="btn-apply-voucher"
                                                            data-code="${vc.code}"
                                                            onclick="applyVoucherCode('${vc.code}')"
                                                            style="background: #f8fafc; border: 1px solid #cbd5e1; color: #0f172a; padding: 6px 12px; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; white-space: nowrap; transition: all 0.2s;">
                                                            Áp dụng
                                                        </button>
                                                    </div>
                                                </c:forEach>
                                            </div>
                                        </c:if>

                                        <!-- COUPON INPUT BOX -->
                                        <div class="coupon-box" style="display: flex; gap: 8px;">
                                            <input type="text" id="coupon" name="coupon"
                                                value="${not empty cart.couponCode ? cart.couponCode : ''}"
                                                placeholder="Nhập mã giảm giá..."
                                                style="text-transform: uppercase; font-weight: 700; flex: 1;"
                                                oninput="this.value = this.value.toUpperCase();">

                                            <button type="button" id="applyCoupon" onclick="submitApplyCoupon()"
                                                style="white-space: nowrap;">
                                                Áp dụng
                                            </button>
                                        </div>
                                        <div id="couponMessage"
                                            style="font-size: 12px; margin-top: 6px; margin-bottom: 8px; display: none; font-weight: 600;">
                                        </div>

                                        <!-- THẺ BADGE MÃ ĐANG ÁP DỤNG -->
                                        <div id="appliedCouponBadge" ${not empty cart.couponCode and cart.discountAmount > 0 ? '' : 'style="display: none;"'}>
                                            <div
                                                style="display:flex; align-items:center; gap:6px; font-size:12.5px; color:#065f46;">
                                                <i class="bi bi-check-circle-fill" style="color:#10b981;"></i>
                                                <span>Đang áp dụng: <strong id="appliedCodeText"
                                                        style="font-family:monospace; font-size:13px;">${cart.couponCode}</strong></span>
                                            </div>
                                            <button type="button" onclick="removeCoupon()"
                                                style="background:none; border:none; color:#ef4444; font-weight:700; font-size:12px; cursor:pointer; display:flex; align-items:center; gap:3px;">
                                                <i class="bi bi-x-circle"></i> Bỏ chọn
                                            </button>
                                        </div>
                                    </div>

                                    <!-- TOTALS -->
                                    <div class="summary-line">
                                        <span>Tạm tính</span>
                                        <strong id="subtotalValue" data-subtotal="${cart.totalAmount}">
                                            <fmt:formatNumber value="${cart.totalAmount}" type="number"
                                                groupingUsed="true" />đ
                                        </strong>
                                    </div>

                                    <div class="summary-line">
                                        <span>Phí vận chuyển</span>
                                        <strong id="shippingValue">
                                            <c:choose>
                                                <c:when test="${cart.shippingFee == 0}">Miễn phí</c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${cart.shippingFee}" type="number"
                                                        groupingUsed="true" />đ
                                                </c:otherwise>
                                            </c:choose>
                                        </strong>
                                    </div>

                                    <div class="summary-line discount-line" id="discountRow" style="${cart.discountAmount > 0 ? 'display: flex;' : 'display: none;'}">
                                        <span>Giảm giá</span>
                                        <strong id="discountValue" style="color: #10b981;">
                                            -
                                            <fmt:formatNumber value="${cart.discountAmount}" type="number"
                                                groupingUsed="true" />đ
                                        </strong>
                                    </div>

                                    <div class="summary-total">
                                        <span>Tổng cộng</span>
                                        <strong id="grandTotalValue" style="color: #e11d48;">
                                            <fmt:formatNumber value="${cart.grandTotal}" type="number"
                                                groupingUsed="true" />đ
                                        </strong>
                                    </div>

                                    <!-- SUBMIT BUTTON -->
                                    <button type="button" class="place-order-button" id="placeOrderButton">
                                        <span>ĐẶT HÀNG</span>
                                        <i class="bi bi-arrow-right"></i>
                                    </button>

                                    <p class="secure-note">
                                        <i class="bi bi-shield-check"></i> Thông tin thanh toán của bạn được bảo mật
                                        tuyệt
                                        đối.
                                    </p>

                                    <a href="${pageContext.request.contextPath}/cart" class="back-cart">
                                        <i class="bi bi-arrow-left"></i> Quay lại giỏ hàng
                                    </a>
                                </aside>

                            </form>

                            <!-- STANDALONE UNLINK WALLET FORM (ĐẶT NGOÀI CHECKOUT FORM ĐỂ TRÁNH LỒNG FORM) -->
                            <form id="unlinkWalletForm" action="${pageContext.request.contextPath}/link-wallet"
                                method="post" style="display: none;">
                                <input type="hidden" name="action" value="unlink">
                                <input type="hidden" name="redirect"
                                    value="${pageContext.request.contextPath}/checkout">
                            </form>

                        </div>
                    </main>

                    <!-- FOOTER -->
                    <jsp:include page="/includes/footer.jsp" />

                    <!-- JS -->
                    <script
                        src="${pageContext.request.contextPath}/js/checkout.js?v=<%=System.currentTimeMillis()%>"></script>
                    <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

                    <script>
                        function showDesktopScanToast(walletName) {
                            var oldToast = document.getElementById("walletScanToast");
                            if (oldToast) oldToast.remove();

                            var toast = document.createElement("div");
                            toast.id = "walletScanToast";
                            toast.className = "wallet-toast";
                            toast.innerHTML = '<i class="bi bi-phone"></i><div><strong>Đang mở ' + walletName + '...</strong><p style="margin: 3px 0 0 0; font-size: 12px; opacity: 0.9;">Do bạn đang dùng máy tính, hãy dùng ứng dụng ' + walletName + ' trên điện thoại quét mã QR trên màn hình để thanh toán nhanh nhất nhé!</p></div>';
                            document.body.appendChild(toast);

                            setTimeout(function () {
                                if (toast) toast.remove();
                            }, 6000);
                        }

                        function openWalletApp(walletType) {
                            var isMobile = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);

                            if (walletType === 'momo') {
                                if (isMobile) {
                                    window.location.href = 'momo://app';
                                    setTimeout(function () {
                                        window.open('https://momo.vn', '_blank');
                                    }, 1500);
                                } else {
                                    window.open('https://momo.vn', '_blank');
                                    showDesktopScanToast('Ví MoMo');
                                }
                            } else if (walletType === 'zalopay') {
                                if (isMobile) {
                                    window.location.href = 'zalopay://';
                                    setTimeout(function () {
                                        window.open('https://zalopay.vn', '_blank');
                                    }, 1500);
                                } else {
                                    window.open('https://zalopay.vn', '_blank');
                                    showDesktopScanToast('Ví ZaloPay');
                                }
                            } else if (walletType === 'vnpay') {
                                window.open('https://vnpay.vn', '_blank');
                                if (!isMobile) {
                                    showDesktopScanToast('VNPAY');
                                }
                            }
                        }
                    </script>

                    <!-- ==================================================
                     MODAL QUÉT MÃ QR THANH TOÁN ĐỂ HOÀN THÀNH ĐƠN
                ================================================== -->
                    <div class="shopduck-modal-overlay" id="qrPaymentModal"
                        style="display: none; position: fixed; inset: 0; background: rgba(15, 23, 42, 0.78); z-index: 999999; align-items: center; justify-content: center; backdrop-filter: blur(4px); padding: 16px;">
                        <div class="shopduck-modal-card"
                            style="background: #fff; border-radius: 18px; max-width: 480px; width: 100%; box-shadow: 0 25px 50px -12px rgba(0,0,0,0.35); overflow: hidden; animation: modalPop 0.25s ease;">
                            <div class="shopduck-modal-header"
                                style="background: linear-gradient(135deg, #1e3a8a, #2563eb); color: #fff; padding: 18px 22px; display: flex; justify-content: space-between; align-items: center;">
                                <h3
                                    style="margin: 0; font-size: 16px; font-weight: 700; display: flex; align-items: center; gap: 8px; color: #fff;">
                                    <i class="bi bi-qr-code-scan"></i> Quét mã QR để hoàn tất đặt hàng
                                </h3>
                                <button type="button" id="btnCloseQrModal" onclick="closeQrPaymentModal()"
                                    style="background: transparent; border: none; font-size: 24px; color: #fff; cursor: pointer; line-height: 1;">&times;</button>
                            </div>
                            <div class="shopduck-modal-body"
                                style="padding: 22px; text-align: center; max-height: 80vh; overflow-y: auto;">
                                <p style="font-size: 13px; color: #475569; margin-top: 0; margin-bottom: 14px;">
                                    Vui lòng mở App Ngân hàng hoặc Ví điện tử quét mã QR bên dưới để chuyển khoản:
                                </p>

                                <!-- QR DISPLAY CONTAINER -->
                                <div
                                    style="background: #f8fafc; border: 2px dashed #93c5fd; border-radius: 14px; padding: 12px; display: inline-block; margin-bottom: 12px; box-shadow: 0 4px 12px rgba(37,99,235,0.08);">
                                    <img id="modalQrCodeImg"
                                        src="https://img.vietqr.io/image/MB-40020720059999-compact2.png?amount=${grandTotalRaw}&accountName=MAI%20THANH%20CONG&addInfo=SHOPDUCK"
                                        alt="Mã QR Chuyển khoản VietQR MB Bank"
                                        style="width: 220px; height: 220px; object-fit: contain; border-radius: 8px; display: block; margin: 0 auto;">

                                    <img id="modalOriginalDuckQrImg"
                                        src="${pageContext.request.contextPath}/images/mb_qr_maithanhcong.png"
                                        alt="Mã QR gốc MB Bank ShopDuck"
                                        style="width: 220px; height: auto; max-height: 320px; object-fit: contain; border-radius: 8px; display: none; margin: 0 auto;">
                                </div>

                                <!-- TOGGLE QR VIEW BUTTON -->
                                <div style="margin-bottom: 14px;">
                                    <button type="button" id="btnToggleDuckQr" onclick="toggleDuckQrView()"
                                        style="background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 20px; font-size: 12px; font-weight: 600; color: #1d4ed8; padding: 5px 14px; cursor: pointer; display: inline-flex; align-items: center; gap: 6px;">
                                        <i class="bi bi-image"></i> <span id="toggleQrBtnText">Xem ảnh QR gốc chú vịt
                                            ShopDuck</span>
                                    </button>
                                </div>

                                <!-- BANK TRANSFER DETAILS -->
                                <div
                                    style="background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 10px; padding: 14px; text-align: left; font-size: 13px; line-height: 1.7; color: #1e3a8a;">
                                    <div style="display: flex; justify-content: space-between;">
                                        <span>Ngân hàng thụ hưởng:</span>
                                        <strong>MB Bank (Quân Đội)</strong>
                                    </div>
                                    <div style="display: flex; justify-content: space-between; align-items: center;">
                                        <span>Số tài khoản:</span>
                                        <div style="display: flex; align-items: center; gap: 6px;">
                                            <strong style="color: #2563eb; font-size: 15px;">40020720059999</strong>
                                            <button type="button" class="btn-copy-code" data-copy="40020720059999"
                                                title="Sao chép"
                                                style="padding: 2px 8px; font-size: 11px; background: #fff; border: 1px solid #cbd5e1; border-radius: 4px; cursor: pointer;">
                                                <i class="bi bi-clipboard"></i> Copy
                                            </button>
                                        </div>
                                    </div>
                                    <div style="display: flex; justify-content: space-between;">
                                        <span>Chủ tài khoản:</span>
                                        <strong style="text-transform: uppercase;">MAI THANH CONG</strong>
                                    </div>
                                    <div style="display: flex; justify-content: space-between; align-items: center;">
                                        <span>Số tiền cần thanh toán:</span>
                                        <strong style="color: #dc2626; font-size: 16px;" id="modalQrAmountText">
                                            <fmt:formatNumber value="${cart.grandTotal}" type="number"
                                                groupingUsed="true" />đ
                                        </strong>
                                    </div>
                                    <div style="display: flex; justify-content: space-between;">
                                        <span>Nội dung chuyển khoản:</span>
                                        <strong id="modalQrMemoText" style="color: #0f172a;">SHOPDUCK THANHTOAN</strong>
                                    </div>
                                </div>

                                <div id="qrStatusBox"
                                    style="margin-top: 14px; padding: 12px 14px; border-radius: 12px; background: #eff6ff; border: 1px solid #bfdbfe; text-align: left; display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-info-circle-fill"
                                        style="color: #2563eb; font-size: 18px; flex-shrink: 0;"></i>
                                    <div style="font-size: 12.5px; color: #1e40af; line-height: 1.5;">
                                        Sau khi bạn mở App ngân hàng quét mã và <strong>chuyển khoản thành
                                            công</strong>, hãy bấm nút <strong>"Tôi đã chuyển khoản xong"</strong> bên
                                        dưới để hệ thống hoàn tất đơn hàng!
                                    </div>
                                </div>
                            </div>

                            <!-- MODAL SUCCESS OVERLAY -->
                            <div id="qrSuccessOverlay"
                                style="display: none; padding: 36px 24px; text-align: center; animation: modalPop 0.3s ease;">
                                <div
                                    style="width: 72px; height: 72px; margin: 0 auto 16px auto; background: #dcfce7; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 40px; color: #16a34a; box-shadow: 0 10px 25px rgba(22, 163, 74, 0.25);">
                                    <i class="bi bi-check-lg"></i>
                                </div>
                                <h2 style="font-size: 20px; font-weight: 800; color: #15803d; margin: 0 0 8px 0;">
                                    ĐÃ XÁC NHẬN CHUYỂN KHOẢN!
                                </h2>
                                <p style="font-size: 14px; color: #475569; margin: 0 0 16px 0;">
                                    Đang gửi thông tin đơn hàng tới hệ thống ShopDuck...
                                </p>
                                <div
                                    style="display: inline-flex; align-items: center; gap: 10px; background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 20px; padding: 8px 18px; font-size: 13px; color: #1d4ed8; font-weight: 600;">
                                    <span
                                        style="width: 14px; height: 14px; border: 2px solid #2563eb; border-top-color: transparent; border-radius: 50%; animation: qrSpin 0.8s linear infinite; display: inline-block;"></span>
                                    <span>Vui lòng chờ trong giây lát...</span>
                                </div>
                            </div>

                            <div class="shopduck-modal-footer" id="qrModalFooter"
                                style="background: #f8fafc; border-top: 1px solid #e2e8f0; padding: 14px 20px; display: flex; justify-content: space-between; align-items: center; gap: 10px;">
                                <button type="button" onclick="closeQrPaymentModal()"
                                    style="background: #fff; border: 1px solid #cbd5e1; color: #475569; padding: 10px 16px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer;">
                                    Quay lại
                                </button>
                                <button type="button" id="btnConfirmQrPaid"
                                    style="background: #10b981; border: none; color: #fff; padding: 10px 20px; border-radius: 8px; font-size: 13.5px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 4px 12px rgba(16,185,129,0.35);">
                                    <i class="bi bi-check2-circle" style="font-size: 17px;"></i> Tôi đã chuyển khoản
                                    xong
                                </button>
                            </div>
                        </div>
                    </div>

                </body>

                </html>