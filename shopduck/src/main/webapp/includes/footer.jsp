<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- =====================================================
     SHOPDUCK LUXURY MODERN FOOTER (PRO EDITION)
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
                    <li><a href="${pageContext.request.contextPath}/products?category=1"><i class="bi bi-chevron-right"></i> Áo thun & Polo</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?category=2"><i class="bi bi-chevron-right"></i> Quần short & Kaki</a></li>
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
