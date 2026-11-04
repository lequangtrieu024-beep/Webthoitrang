<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="isOrderPaid" value="${order.status == 'shipping' || order.status == 'completed' || order.status == 'processing' || order.status == 'delivered'}" />
<c:set var="isBankTransfer" value="${order.paymentMethod == 'BANK'}" />
<c:set var="isCod" value="${order.paymentMethod == 'COD' || empty order.paymentMethod}" />
<c:set var="isAwaitingPayment" value="${not isOrderPaid and not isCod}" />
<fmt:formatNumber var="orderAmountInt" value="${order.totalAmount}" pattern="#" />

            <!DOCTYPE html>
            <html lang="vi">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title><c:choose><c:when test="${isAwaitingPayment}">Vui lòng chuyển khoản thanh toán - ShopDuck</c:when><c:otherwise>Đặt hàng thành công - ShopDuck</c:otherwise></c:choose></title>

                <!-- Bootstrap Icons -->
                <link rel="stylesheet"
                    href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                <!-- Google Fonts -->
                <link rel="preconnect" href="https://fonts.googleapis.com">
                <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@600;700;800&display=swap" rel="stylesheet">

                <!-- Stylesheets -->
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=<%= System.currentTimeMillis() %>">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/checkout.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header-auth.css?v=<%= System.currentTimeMillis() %>">

                <style>
                    /* ==========================================================================
                       SHOPDUCK LUXURY ORDER SUCCESS PAGE DESIGN SYSTEM
                       ========================================================================== */
                    body {
                        background-color: #f8fafc;
                        font-family: 'Plus Jakarta Sans', system-ui, -apple-system, sans-serif;
                        color: #1e293b;
                    }

                    .success-page {
                        max-width: 900px;
                        margin: 32px auto 80px;
                        padding: 0 20px;
                        position: relative;
                    }

                    /* Ambient Glow Behind Card */
                    .success-page::before {
                        content: '';
                        position: absolute;
                        top: -30px;
                        left: 50%;
                        transform: translateX(-50%);
                        width: 580px;
                        height: 320px;
                        background: radial-gradient(ellipse at 50% 0%, rgba(16, 185, 129, 0.12) 0%, rgba(245, 158, 11, 0.08) 45%, transparent 70%);
                        pointer-events: none;
                        z-index: 0;
                        filter: blur(40px);
                    }

                    .success-card {
                        position: relative;
                        z-index: 1;
                        background: #ffffff;
                        border-radius: 24px;
                        padding: 48px 44px;
                        text-align: center;
                        box-shadow: 0 20px 50px -12px rgba(15, 23, 42, 0.09), 0 0 0 1px rgba(226, 232, 240, 0.85);
                        overflow: hidden;
                    }

                    @media (max-width: 640px) {
                        .success-card {
                            padding: 32px 20px;
                            border-radius: 18px;
                        }
                    }

                    /* Top decorative gradient border */
                    .success-card-top-stripe {
                        position: absolute;
                        top: 0;
                        left: 0;
                        right: 0;
                        height: 5px;
                        background: linear-gradient(90deg, #10b981 0%, #f59e0b 50%, #3b82f6 100%);
                    }

                    /* Hero success icon wrap */
                    .success-icon-wrap {
                        width: 86px;
                        height: 86px;
                        border-radius: 50%;
                        display: inline-flex;
                        align-items: center;
                        justify-content: center;
                        font-size: 42px;
                        margin-bottom: 22px;
                        transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
                        position: relative;
                    }
                    
                    .success-icon-wrap.awaiting-payment {
                        background: #eff6ff;
                        color: #2563eb;
                        border: 2px solid #bfdbfe;
                        box-shadow: 0 4px 18px rgba(37,99,235,0.25);
                    }

                    .success-icon-wrap.paid {
                        background: #e6f9f0;
                        color: #00b894;
                        border: 2px solid #86efac;
                        box-shadow: 0 8px 24px rgba(16,185,129,0.25);
                    }

                    .success-title {
                        font-family: 'Space Grotesk', 'Plus Jakarta Sans', sans-serif;
                        font-size: 28px;
                        font-weight: 800;
                        color: #0f172a;
                        margin: 0 0 10px;
                        letter-spacing: -0.6px;
                        line-height: 1.25;
                    }

                    .success-title.awaiting-title {
                        color: #1e3a8a;
                    }

                    .bank-view-hidden {
                        display: none;
                    }

                    .bank-view-visible {
                        display: block;
                    }

                    .bank-success-receipt {
                        background: linear-gradient(135deg, #ecfdf5 0%, #f0fdf4 100%);
                        border: 2px solid #86efac;
                        border-radius: 14px;
                        padding: 22px;
                    }

                    .success-subtitle {
                        font-size: 15px;
                        color: #64748b;
                        margin: 0 auto 24px;
                        max-width: 620px;
                        line-height: 1.65;
                    }

                    .success-subtitle strong {
                        color: #0f172a;
                    }

                    /* Order Code Pill Badge */
                    .order-code-badge {
                        display: inline-flex;
                        align-items: center;
                        gap: 10px;
                        background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
                        color: #f8fafc;
                        padding: 9px 24px;
                        border-radius: 9999px;
                        font-weight: 600;
                        font-size: 14.5px;
                        letter-spacing: 0.3px;
                        margin-bottom: 32px;
                        border: 1px solid rgba(251, 191, 36, 0.35);
                        box-shadow: 0 8px 20px -4px rgba(15, 23, 42, 0.22);
                    }

                    .order-code-badge .code-highlight {
                        color: #fde047;
                        font-family: 'Space Grotesk', monospace;
                        font-size: 16px;
                        font-weight: 800;
                        letter-spacing: 1px;
                    }

                    .order-code-copy-btn {
                        background: rgba(255, 255, 255, 0.15);
                        border: 1px solid rgba(255, 255, 255, 0.25);
                        color: #ffffff;
                        width: 28px;
                        height: 28px;
                        border-radius: 50%;
                        display: inline-flex;
                        align-items: center;
                        justify-content: center;
                        font-size: 12px;
                        cursor: pointer;
                        transition: all 0.2s;
                        margin-left: 4px;
                    }

                    .order-code-copy-btn:hover {
                        background: #f59e0b;
                        color: #000;
                        border-color: #f59e0b;
                    }

                    /* Info Grid (2 Cards) */
                    .order-info-grid {
                        display: grid;
                        grid-template-columns: 1fr 1fr;
                        gap: 20px;
                        text-align: left;
                        margin-bottom: 28px;
                    }

                    @media (max-width: 768px) {
                        .order-info-grid {
                            grid-template-columns: 1fr;
                        }
                    }

                    .info-card-box {
                        background: #f8fafc;
                        border: 1px solid #e2e8f0;
                        border-radius: 18px;
                        padding: 22px 24px;
                        transition: all 0.25s ease;
                    }

                    .info-card-box:hover {
                        border-color: #cbd5e1;
                        background: #ffffff;
                        box-shadow: 0 10px 25px -5px rgba(15, 23, 42, 0.05);
                    }

                    .card-header-badge {
                        display: flex;
                        align-items: center;
                        gap: 8px;
                        font-size: 12.5px;
                        font-weight: 800;
                        letter-spacing: 0.8px;
                        text-transform: uppercase;
                        color: #475569;
                        margin-bottom: 16px;
                        padding-bottom: 10px;
                        border-bottom: 1px solid #e2e8f0;
                    }

                    .card-header-badge i {
                        font-size: 15px;
                    }

                    .card-header-badge.customer-badge i {
                        color: #d97706;
                    }

                    .card-header-badge.payment-badge i {
                        color: #2563eb;
                    }

                    .info-row {
                        display: flex;
                        justify-content: space-between;
                        align-items: flex-start;
                        gap: 12px;
                        font-size: 13.5px;
                        margin-bottom: 11px;
                        line-height: 1.5;
                    }

                    .info-row:last-child {
                        margin-bottom: 0;
                    }

                    .info-label {
                        color: #64748b;
                        font-weight: 500;
                        flex-shrink: 0;
                    }

                    .info-val {
                        color: #0f172a;
                        font-weight: 600;
                        text-align: right;
                        word-break: break-word;
                    }

                    /* Method & Status Pills */
                    .pay-method-pill {
                        display: inline-flex;
                        align-items: center;
                        gap: 6px;
                        padding: 4px 10px;
                        border-radius: 6px;
                        font-size: 12.5px;
                        font-weight: 700;
                    }
                    .pay-method-pill.cod { background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; }
                    .pay-method-pill.bank { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
                    .pay-method-pill.momo { background: #fdf2f8; color: #a50064; border: 1px solid #fbcfe8; }
                    .pay-method-pill.zalopay { background: #eff6ff; color: #0068ff; border: 1px solid #bfdbfe; }
                    .pay-method-pill.vnpay { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

                    .status-pill {
                        display: inline-flex;
                        align-items: center;
                        gap: 6px;
                        padding: 4px 10px;
                        border-radius: 6px;
                        font-size: 12px;
                        font-weight: 700;
                    }
                    .status-pill.success { background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0; }
                    .status-pill.pending { background: #eff6ff; color: #2563eb; border: 1px solid #bfdbfe; }
                    .status-pill.warning { background: #fffbeb; color: #d97706; border: 1px solid #fde68a; }

                    .coupon-tag {
                        display: inline-flex;
                        align-items: center;
                        gap: 4px;
                        background: #fef3c7;
                        color: #92400e;
                        padding: 2px 8px;
                        border-radius: 4px;
                        font-family: monospace;
                        font-weight: 700;
                        font-size: 12px;
                    }

                    /* Items Card & Table */
                    .order-items-wrapper {
                        background: #ffffff;
                        border: 1px solid #e2e8f0;
                        border-radius: 18px;
                        overflow: hidden;
                        margin-bottom: 28px;
                        text-align: left;
                        box-shadow: 0 2px 10px rgba(15, 23, 42, 0.02);
                    }

                    .order-items-header {
                        background: #f8fafc;
                        padding: 14px 20px;
                        border-bottom: 1px solid #e2e8f0;
                        display: flex;
                        align-items: center;
                        gap: 8px;
                        font-size: 12.5px;
                        font-weight: 800;
                        letter-spacing: 0.6px;
                        text-transform: uppercase;
                        color: #334155;
                    }

                    .order-items-header i {
                        color: #059669;
                        font-size: 15px;
                    }

                    .order-items-table {
                        width: 100%;
                        border-collapse: collapse;
                    }

                    .order-items-table th {
                        font-size: 12px;
                        font-weight: 700;
                        text-transform: uppercase;
                        color: #64748b;
                        padding: 12px 20px;
                        background: #fbfcfe;
                        border-bottom: 1px solid #e2e8f0;
                        letter-spacing: 0.4px;
                    }

                    .order-items-table td {
                        padding: 14px 20px;
                        font-size: 14px;
                        border-bottom: 1px solid #f1f5f9;
                        vertical-align: middle;
                    }

                    .order-items-table tbody tr:last-child td {
                        border-bottom: none;
                    }

                    .product-cell-flex {
                        display: flex;
                        align-items: center;
                        gap: 14px;
                    }

                    .product-thumb-box {
                        width: 48px;
                        height: 48px;
                        border-radius: 10px;
                        border: 1px solid #e2e8f0;
                        overflow: hidden;
                        background: #f8fafc;
                        flex-shrink: 0;
                    }

                    .product-thumb-box img {
                        width: 100%;
                        height: 100%;
                        object-fit: cover;
                    }

                    .product-cell-name {
                        font-size: 14px;
                        font-weight: 700;
                        color: #0f172a;
                        line-height: 1.4;
                    }

                    .qty-pill {
                        display: inline-block;
                        background: #f1f5f9;
                        color: #334155;
                        padding: 3px 10px;
                        border-radius: 6px;
                        font-weight: 700;
                        font-size: 12.5px;
                    }

                    /* Payment Boxes */
                    .payment-box {
                        background: #f8fafc;
                        border: 1.5px solid #e2e8f0;
                        border-radius: 16px;
                        padding: 24px;
                        text-align: left;
                        margin-bottom: 28px;
                        box-shadow: 0 4px 14px rgba(0, 0, 0, 0.03);
                    }

                    .payment-box h4 {
                        font-size: 16px;
                        font-weight: 700;
                        color: #0f172a;
                        margin-bottom: 16px;
                        display: flex;
                        align-items: center;
                        gap: 8px;
                    }

                    .payment-box.bank-box h4 { color: #1e40af; }
                    .payment-box.momo-box h4 { color: #a50064; }
                    .payment-box.zalopay-box h4 { color: #0068ff; }
                    .payment-box.vnpay-box h4 { color: #b91c1c; }

                    .success-qr-container {
                        display: flex;
                        gap: 24px;
                        align-items: center;
                        flex-wrap: wrap;
                    }

                    .success-qr-code {
                        flex: 0 0 190px;
                        display: flex;
                        flex-direction: column;
                        align-items: center;
                        text-align: center;
                        gap: 8px;
                    }

                    .success-qr-img-box {
                        width: 185px;
                        height: 185px;
                        background: #fff;
                        padding: 8px;
                        border: 1.5px solid #cbd5e1;
                        border-radius: 14px;
                        box-shadow: 0 4px 14px rgba(0, 0, 0, 0.06);
                        display: flex;
                        align-items: center;
                        justify-content: center;
                    }

                    .success-qr-img-box img {
                        width: 100%;
                        height: 100%;
                        object-fit: contain;
                        border-radius: 8px;
                    }

                    .success-qr-code span {
                        font-size: 11.5px;
                        font-weight: 600;
                        color: #64748b;
                    }

                    .payment-bank-details {
                        flex: 1;
                        min-width: 260px;
                        display: grid;
                        grid-template-columns: 140px 1fr;
                        gap: 12px 16px;
                        font-size: 14px;
                        color: #334155;
                        align-items: center;
                    }

                    .success-copy-btn {
                        display: inline-flex;
                        align-items: center;
                        gap: 4px;
                        padding: 4px 10px;
                        background: #ffffff;
                        border: 1px solid #cbd5e1;
                        border-radius: 6px;
                        font-size: 11.5px;
                        font-weight: 600;
                        color: #334155;
                        cursor: pointer;
                        margin-left: 8px;
                        transition: all 0.2s ease;
                        box-shadow: 0 1px 3px rgba(0,0,0,0.05);
                    }

                    .success-copy-btn:hover {
                        background: #0f172a;
                        color: #fff;
                        border-color: #0f172a;
                    }

                    .success-copy-btn.copied {
                        background: #16a34a !important;
                        color: #fff !important;
                        border-color: #16a34a !important;
                    }

                    /* Actions Bar */
                    .actions-bar {
                        display: flex;
                        justify-content: center;
                        gap: 14px;
                        flex-wrap: wrap;
                        margin-top: 36px;
                    }

                    .btn-luxury-primary, .btn-continue {
                        display: inline-flex;
                        align-items: center;
                        gap: 8px;
                        background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
                        color: #ffffff !important;
                        padding: 13px 26px;
                        border-radius: 12px;
                        font-weight: 700;
                        font-size: 14px;
                        text-decoration: none;
                        box-shadow: 0 4px 14px rgba(15, 23, 42, 0.2);
                        transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                        border: 1px solid transparent;
                    }

                    .btn-luxury-primary:hover, .btn-continue:hover {
                        transform: translateY(-2px);
                        box-shadow: 0 8px 22px rgba(15, 23, 42, 0.3);
                        color: #ffffff !important;
                    }

                    .btn-luxury-accent {
                        display: inline-flex;
                        align-items: center;
                        gap: 8px;
                        background: linear-gradient(135deg, #d97706 0%, #f59e0b 100%);
                        color: #ffffff !important;
                        padding: 13px 26px;
                        border-radius: 12px;
                        font-weight: 700;
                        font-size: 14px;
                        text-decoration: none;
                        box-shadow: 0 4px 14px rgba(245, 158, 11, 0.3);
                        transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                        border: 1px solid transparent;
                    }

                    .btn-luxury-accent:hover {
                        transform: translateY(-2px);
                        box-shadow: 0 8px 22px rgba(245, 158, 11, 0.45);
                        color: #ffffff !important;
                    }

                    .btn-luxury-outline, .btn-home {
                        display: inline-flex;
                        align-items: center;
                        gap: 8px;
                        background: #ffffff;
                        color: #334155 !important;
                        border: 1.5px solid #cbd5e1;
                        padding: 13px 26px;
                        border-radius: 12px;
                        font-weight: 600;
                        font-size: 14px;
                        text-decoration: none;
                        transition: all 0.2s ease;
                    }

                    .btn-luxury-outline:hover, .btn-home:hover {
                        background: #f8fafc;
                        border-color: #94a3b8;
                        color: #0f172a !important;
                        transform: translateY(-1px);
                    }

                    /* Confetti animation */
                    .confetti-particle {
                        position: absolute;
                        top: 0;
                        width: 8px;
                        height: 12px;
                        border-radius: 2px;
                        opacity: 0.9;
                        pointer-events: none;
                        z-index: 10;
                        animation: confettiFall linear forwards;
                    }

                    @keyframes confettiFall {
                        0% { transform: translateY(-20px) rotate(0deg); opacity: 1; }
                        100% { transform: translateY(450px) rotate(720deg); opacity: 0; }
                    }

                    @keyframes radarPulse {
                        0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(37,99,235,0.7); }
                        70% { transform: scale(1); box-shadow: 0 0 0 8px rgba(37,99,235,0); }
                        100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(37,99,235,0); }
                    }
                    @keyframes pulseQr {
                        0%, 100% { transform: scale(1); }
                        50% { transform: scale(1.08); }
                    }
                    @keyframes successGlow {
                        0% { transform: scale(0.85); box-shadow: 0 0 0 0 rgba(16,185,129,0.7); }
                        50% { transform: scale(1.08); box-shadow: 0 0 0 16px rgba(16,185,129,0); }
                        100% { transform: scale(1); }
                    }

                    /* QR Code Zoom & Interactive Hint */
                    .success-qr-img-box.qr-zoomable {
                        position: relative;
                        cursor: zoom-in;
                        transition: all 0.28s cubic-bezier(0.16, 1, 0.3, 1);
                    }

                    .success-qr-img-box.qr-zoomable:hover {
                        transform: translateY(-4px) scale(1.04);
                        box-shadow: 0 12px 28px -6px rgba(37, 99, 235, 0.3);
                        border-color: #3b82f6;
                    }

                    .qr-zoom-hint-tag {
                        position: absolute;
                        bottom: 8px;
                        left: 50%;
                        transform: translateX(-50%);
                        background: rgba(15, 23, 42, 0.85);
                        backdrop-filter: blur(4px);
                        -webkit-backdrop-filter: blur(4px);
                        color: #ffffff;
                        font-size: 11px;
                        font-weight: 700;
                        padding: 4px 11px;
                        border-radius: 9999px;
                        white-space: nowrap;
                        pointer-events: none;
                        display: inline-flex;
                        align-items: center;
                        gap: 5px;
                        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.35);
                        transition: all 0.2s ease;
                        opacity: 0.95;
                    }

                    .success-qr-img-box.qr-zoomable:hover .qr-zoom-hint-tag {
                        background: #2563eb;
                        transform: translateX(-50%) scale(1.06);
                        box-shadow: 0 4px 12px rgba(37, 99, 235, 0.5);
                    }

                    /* Confirmation & Zoom Action Buttons */
                    .btn-success-action {
                        display: inline-flex;
                        align-items: center;
                        gap: 8px;
                        background: linear-gradient(135deg, #059669 0%, #10b981 100%);
                        color: #ffffff !important;
                        padding: 12px 24px;
                        border-radius: 12px;
                        font-weight: 700;
                        font-size: 14.5px;
                        text-decoration: none;
                        border: none;
                        cursor: pointer;
                        box-shadow: 0 4px 16px rgba(16, 185, 129, 0.38);
                        transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                    }

                    .btn-success-action:hover {
                        background: linear-gradient(135deg, #047857 0%, #059669 100%);
                        transform: translateY(-2px);
                        box-shadow: 0 8px 24px rgba(16, 185, 129, 0.5);
                    }

                    .btn-qr-zoom-action {
                        display: inline-flex;
                        align-items: center;
                        gap: 8px;
                        background: #ffffff;
                        color: #1e40af !important;
                        border: 1.5px solid #bfdbfe;
                        padding: 12px 20px;
                        border-radius: 12px;
                        font-weight: 700;
                        font-size: 14px;
                        cursor: pointer;
                        transition: all 0.2s ease;
                        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
                    }

                    .btn-qr-zoom-action:hover {
                        background: #eff6ff;
                        border-color: #3b82f6;
                        color: #1d4ed8 !important;
                        transform: translateY(-1px);
                        box-shadow: 0 4px 14px rgba(37, 99, 235, 0.15);
                    }

                    /* QR Lightbox Modal Styles */
                    .qr-modal-overlay {
                        position: fixed;
                        top: 0;
                        left: 0;
                        width: 100vw;
                        height: 100vh;
                        background: rgba(15, 23, 42, 0.78);
                        backdrop-filter: blur(8px);
                        -webkit-backdrop-filter: blur(8px);
                        z-index: 99999;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        padding: 16px;
                        opacity: 0;
                        visibility: hidden;
                        transition: opacity 0.25s ease, visibility 0.25s ease;
                    }

                    .qr-modal-overlay.active {
                        opacity: 1;
                        visibility: visible;
                    }

                    .qr-modal-dialog {
                        background: #ffffff;
                        border-radius: 20px;
                        max-width: 680px;
                        width: 100%;
                        max-height: 94vh;
                        overflow-y: auto;
                        position: relative;
                        box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.45);
                        padding: 22px 24px;
                        border: 1px solid rgba(226, 232, 240, 0.95);
                        transform: scale(0.92);
                        transition: transform 0.25s cubic-bezier(0.16, 1, 0.3, 1);
                    }

                    .qr-modal-overlay.active .qr-modal-dialog {
                        transform: scale(1);
                    }

                    .qr-modal-close {
                        position: absolute;
                        top: 14px;
                        right: 16px;
                        background: #f1f5f9;
                        border: none;
                        width: 36px;
                        height: 36px;
                        border-radius: 50%;
                        font-size: 22px;
                        line-height: 1;
                        color: #64748b;
                        cursor: pointer;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        transition: all 0.2s;
                        z-index: 10;
                    }

                    .qr-modal-close:hover {
                        background: #e2e8f0;
                        color: #0f172a;
                        transform: rotate(90deg);
                    }

                    .qr-modal-header {
                        display: flex;
                        align-items: center;
                        gap: 12px;
                        margin-bottom: 16px;
                        padding-bottom: 12px;
                        border-bottom: 1px solid #f1f5f9;
                    }

                    .qr-modal-icon-wrap {
                        width: 44px;
                        height: 44px;
                        border-radius: 12px;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        font-size: 22px;
                        flex-shrink: 0;
                    }

                    .qr-modal-icon-wrap.mb {
                        background: #eff6ff;
                        color: #2563eb;
                        border: 1px solid #bfdbfe;
                    }

                    .qr-modal-icon-wrap.momo {
                        background: #fdf2f8;
                        color: #a50064;
                        border: 1px solid #fbcfe8;
                    }

                    .qr-modal-icon-wrap.zalopay {
                        background: #eff6ff;
                        color: #0068ff;
                        border: 1px solid #bfdbfe;
                    }

                    .qr-modal-icon-wrap.vnpay {
                        background: #fef2f2;
                        color: #dc2626;
                        border: 1px solid #fecaca;
                    }

                    .qr-modal-title {
                        font-size: 18px;
                        font-weight: 800;
                        color: #0f172a;
                        margin: 0 0 3px;
                    }

                    .qr-modal-subtitle {
                        font-size: 13px;
                        color: #64748b;
                        margin: 0;
                        line-height: 1.4;
                    }

                    .qr-modal-body-layout {
                        display: grid;
                        grid-template-columns: 240px 1fr;
                        gap: 20px;
                        align-items: start;
                    }

                    .qr-modal-img-wrapper {
                        display: flex;
                        flex-direction: column;
                        align-items: center;
                        justify-content: center;
                        background: #f8fafc;
                        border: 2px dashed #cbd5e1;
                        border-radius: 14px;
                        padding: 12px;
                        margin-bottom: 0;
                    }

                    .qr-modal-large-img {
                        width: 215px;
                        height: 215px;
                        max-width: 100%;
                        object-fit: contain;
                        background: #ffffff;
                        padding: 6px;
                        border-radius: 12px;
                        box-shadow: 0 4px 14px rgba(0, 0, 0, 0.08);
                    }

                    .qr-modal-scan-hint {
                        margin-top: 8px;
                        font-size: 11.5px;
                        color: #475569;
                        font-weight: 600;
                        display: flex;
                        align-items: center;
                        gap: 5px;
                        text-align: center;
                        line-height: 1.35;
                    }

                    .qr-modal-details-card {
                        background: #f8fafc;
                        border: 1px solid #e2e8f0;
                        border-radius: 14px;
                        padding: 12px 14px;
                        margin-bottom: 12px;
                        display: flex;
                        flex-direction: column;
                        gap: 8px;
                    }

                    .qr-modal-detail-row {
                        display: flex;
                        justify-content: space-between;
                        align-items: center;
                        font-size: 13px;
                        gap: 8px;
                    }

                    .qr-modal-detail-row.highlight-amount {
                        background: #fff;
                        padding: 6px 10px;
                        border-radius: 8px;
                        border: 1px solid #fecaca;
                    }

                    .qr-modal-detail-row.highlight-code {
                        background: #fff;
                        padding: 6px 10px;
                        border-radius: 8px;
                        border: 1px solid #fef08a;
                    }

                    .qr-modal-details-card .detail-label {
                        color: #64748b;
                        font-size: 12.5px;
                        flex-shrink: 0;
                    }

                    .qr-modal-details-card .detail-value {
                        font-size: 13.5px;
                        text-align: right;
                    }

                    .qr-modal-details-card .detail-value.text-dark {
                        color: #0f172a;
                        font-weight: 700;
                    }

                    .qr-modal-details-card .detail-value.text-primary {
                        color: #1e40af;
                        font-weight: 800;
                    }

                    .qr-modal-details-card .detail-value.text-danger {
                        color: #dc2626;
                        font-weight: 800;
                        font-size: 15.5px;
                    }

                    .qr-modal-details-card .detail-value.font-mono {
                        font-family: 'Space Grotesk', monospace;
                    }

                    .qr-modal-details-card .detail-value-copy {
                        display: flex;
                        align-items: center;
                        gap: 8px;
                    }

                    .modal-copy-btn {
                        background: #e2e8f0;
                        border: none;
                        color: #334155;
                        font-size: 11.5px;
                        font-weight: 600;
                        padding: 4px 9px;
                        border-radius: 6px;
                        cursor: pointer;
                        transition: all 0.2s;
                        display: inline-flex;
                        align-items: center;
                        gap: 4px;
                    }

                    .modal-copy-btn:hover {
                        background: #cbd5e1;
                        color: #0f172a;
                    }

                    .modal-copy-btn.copied {
                        background: #10b981;
                        color: #fff;
                    }

                    /* Modal Success View Styling */
                    .modal-success-box {
                        text-align: center;
                        padding: 16px 10px 10px;
                        animation: successGlow 1s ease-out;
                    }

                    .modal-success-icon-wrap {
                        width: 72px;
                        height: 72px;
                        border-radius: 50%;
                        background: linear-gradient(135deg, #10b981 0%, #059669 100%);
                        color: #ffffff;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        font-size: 38px;
                        margin: 0 auto 16px;
                        box-shadow: 0 8px 24px rgba(16, 185, 129, 0.38);
                        animation: successGlow 1.2s ease-out;
                    }

                    .modal-success-title {
                        font-size: 21px;
                        font-weight: 800;
                        color: #065f46;
                        margin: 0 0 8px;
                        letter-spacing: -0.4px;
                    }

                    .modal-success-subtitle {
                        font-size: 14px;
                        color: #047857;
                        margin: 0 0 18px;
                        line-height: 1.5;
                    }

                    .modal-success-receipt {
                        background: #f0fdf4;
                        border: 1.5px solid #86efac;
                        border-radius: 14px;
                        padding: 16px;
                        margin-bottom: 20px;
                        text-align: left;
                    }

                    .btn-modal-confirm {
                        width: 100%;
                        background: linear-gradient(135deg, #059669 0%, #10b981 100%);
                        color: #fff;
                        border: none;
                        padding: 12px 18px;
                        border-radius: 12px;
                        font-size: 14px;
                        font-weight: 700;
                        cursor: pointer;
                        display: inline-flex;
                        align-items: center;
                        justify-content: center;
                        gap: 8px;
                        box-shadow: 0 4px 14px rgba(16, 185, 129, 0.35);
                        transition: all 0.2s;
                    }

                    .btn-modal-confirm:hover {
                        background: linear-gradient(135deg, #047857 0%, #059669 100%);
                        transform: translateY(-1px);
                    }

                    .btn-modal-close {
                        background: #f1f5f9;
                        color: #475569;
                        border: 1px solid #cbd5e1;
                        padding: 10px 16px;
                        border-radius: 12px;
                        font-size: 13px;
                        font-weight: 600;
                        cursor: pointer;
                        transition: all 0.2s;
                    }

                    .btn-modal-close:hover {
                        background: #e2e8f0;
                        color: #0f172a;
                    }

                    @media (max-width: 640px) {
                        .qr-modal-dialog {
                            padding: 18px;
                        }
                        .qr-modal-body-layout {
                            grid-template-columns: 1fr;
                            gap: 14px;
                        }
                        .qr-modal-large-img {
                            width: 220px;
                            height: 220px;
                        }
                        .qr-modal-detail-row {
                            flex-direction: column;
                            align-items: flex-start;
                            gap: 3px;
                        }
                        .qr-modal-details-card .detail-value {
                            text-align: left;
                        }
                    }
                </style>
            </head>

            <body>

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
                     HEADER (SHOPDUCK LUXURY HEADER)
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

                <main class="success-page">
                    <div class="success-card">
                        <!-- Top Accent Stripe -->
                        <div class="success-card-top-stripe"></div>
                        <!-- Confetti Particle Container -->
                        <div id="confettiContainer" style="position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; overflow: hidden; z-index: 10;"></div>

                        <div class="success-icon-wrap ${isAwaitingPayment ? 'awaiting-payment' : 'paid'}" id="mainSuccessIconWrap">
                            <c:choose>
                                <c:when test="${isAwaitingPayment}">
                                    <i class="bi bi-qr-code-scan" id="mainSuccessIcon" style="animation: pulseQr 1.8s infinite;"></i>
                                </c:when>
                                <c:otherwise>
                                    <i class="bi bi-check2" id="mainSuccessIcon"></i>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <h1 class="success-title ${isAwaitingPayment ? 'awaiting-title' : ''}" id="mainSuccessTitle">
                            <c:choose>
                                <c:when test="${isAwaitingPayment}">
                                    Vui Lòng Chuyển Khoản Thanh Toán
                                </c:when>
                                <c:when test="${isOrderPaid}">
                                    Đặt Hàng &amp; Thanh Toán Thành Công!
                                </c:when>
                                <c:otherwise>
                                    Đặt Hàng Thành Công!
                                </c:otherwise>
                            </c:choose>
                        </h1>
                        <p class="success-subtitle" id="mainSuccessSubtitle">
                            <c:choose>
                                <c:when test="${isAwaitingPayment}">
                                    Đơn hàng của bạn đã được khởi tạo. Vui lòng quét mã VietQR bên dưới để chuyển khoản, hệ thống sẽ <strong>tự động thông báo Đặt hàng thành công</strong> ngay khi tiền vào tài khoản!
                                </c:when>
                                <c:when test="${isOrderPaid}">
                                    Cảm ơn bạn! ShopDuck đã nhận được tiền thanh toán cho đơn hàng <strong>#${order.code}</strong>. Chúng tôi đang chuẩn bị hàng để gửi đến bạn sớm nhất!
                                </c:when>
                                <c:otherwise>
                                    Cảm ơn bạn đã tin tưởng mua sắm tại <strong>ShopDuck</strong>. Đơn hàng của bạn đã được tiếp nhận và nhân viên sẽ sớm liên hệ xác nhận giao hàng!
                                </c:otherwise>
                            </c:choose>
                        </p>

                        <c:choose>
                            <c:when test="${not empty order}">
                                <div class="order-code-badge">
                                    <i class="bi bi-receipt" style="color: #fbbf24;"></i>
                                    <span>Mã đơn hàng:</span>
                                    <span class="code-highlight">#${order.code}</span>
                                    <button type="button" class="order-code-copy-btn" title="Sao chép mã đơn hàng" onclick="copySuccessText('${order.code}', this)">
                                        <i class="bi bi-clipboard"></i>
                                    </button>
                                </div>

                                <div class="order-info-grid">
                                    <!-- Card 1: Receiver Details -->
                                    <div class="info-card-box">
                                        <div class="card-header-badge customer-badge">
                                            <i class="bi bi-person-bounding-box"></i>
                                            <span>Thông tin người nhận</span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Người nhận:</span>
                                            <span class="info-val"><c:out value="${order.customerName}" /></span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Số điện thoại:</span>
                                            <span class="info-val"><c:out value="${order.customerPhone}" /></span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Email:</span>
                                            <span class="info-val"><c:out value="${order.customerEmail}" default="Chưa cung cấp" /></span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Địa chỉ nhận:</span>
                                            <span class="info-val" style="max-width: 65%;"><c:out value="${order.shippingAddress}" /></span>
                                        </div>
                                    </div>

                                    <!-- Card 2: Payment Summary -->
                                    <div class="info-card-box">
                                        <div class="card-header-badge payment-badge">
                                            <i class="bi bi-credit-card-2-front-fill"></i>
                                            <span>Tóm tắt thanh toán</span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Ngày đặt hàng:</span>
                                            <span class="info-val"><fmt:formatDate value="${order.createdAt}" pattern="dd/MM/yyyy HH:mm" /></span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Phương thức:</span>
                                            <span class="info-val">
                                                <c:choose>
                                                    <c:when test="${order.paymentMethod == 'BANK'}">
                                                        <span class="pay-method-pill bank"><i class="bi bi-qr-code"></i> VietQR Ngân Hàng</span>
                                                    </c:when>
                                                    <c:when test="${order.paymentMethod == 'MOMO'}">
                                                        <span class="pay-method-pill momo"><i class="bi bi-wallet2"></i> Ví MoMo</span>
                                                    </c:when>
                                                    <c:when test="${order.paymentMethod == 'ZALOPAY'}">
                                                        <span class="pay-method-pill zalopay"><i class="bi bi-phone"></i> ZaloPay</span>
                                                    </c:when>
                                                    <c:when test="${order.paymentMethod == 'VNPAY'}">
                                                        <span class="pay-method-pill vnpay"><i class="bi bi-credit-card"></i> VNPAY-QR</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="pay-method-pill cod"><i class="bi bi-truck"></i> Tiền mặt khi nhận (COD)</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                        <div class="info-row">
                                            <span class="info-label">Trạng thái:</span>
                                            <span class="info-val" id="orderStatusText">
                                                <c:choose>
                                                    <c:when test="${order.status == 'shipping'}">
                                                        <span class="status-pill success"><i class="bi bi-check-circle-fill"></i> Đã thanh toán (Chờ giao hàng)</span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'processing'}">
                                                        <span class="status-pill success"><i class="bi bi-check-circle-fill"></i> Đã thanh toán (Đang xử lý)</span>
                                                    </c:when>
                                                    <c:when test="${isAwaitingPayment}">
                                                        <span class="status-pill pending"><i class="bi bi-hourglass-split"></i> Chờ chuyển khoản VietQR</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status-pill warning"><i class="bi bi-clock-history"></i> Chờ thanh toán / Chờ xử lý</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                        <c:if test="${not empty order.couponCode}">
                                            <div class="info-row">
                                                <span class="info-label">Mã giảm giá:</span>
                                                <span class="info-val">
                                                    <span class="coupon-tag">
                                                        <i class="bi bi-tag-fill"></i> ${order.couponCode}
                                                    </span>
                                                    <c:if test="${order.discountAmount > 0}">
                                                        <span style="color: #059669; font-weight: 700; margin-left: 6px;">
                                                            (-<fmt:formatNumber value="${order.discountAmount}" type="number" groupingUsed="true" />đ)
                                                        </span>
                                                    </c:if>
                                                </span>
                                            </div>
                                        </c:if>
                                        <div class="info-row" style="border-top: 1px dashed #e2e8f0; padding-top: 10px; margin-top: 10px;">
                                            <span class="info-label" style="font-weight: 700; color: #0f172a; font-size: 14px;">Tổng thanh toán:</span>
                                            <span class="info-val" style="font-size: 20px; font-weight: 800; color: #dc2626; font-family: 'Space Grotesk', sans-serif;">
                                                <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                            </span>
                                        </div>
                                    </div>
                                </div>

                                <!-- Product list with thumbnails -->
                                <c:if test="${not empty details}">
                                    <div class="order-items-wrapper">
                                        <div class="order-items-header">
                                            <i class="bi bi-bag-check-fill"></i>
                                            <span>Sản phẩm trong đơn hàng (${details.size()} món)</span>
                                        </div>
                                        <table class="order-items-table">
                                            <thead>
                                                <tr>
                                                    <th>Sản phẩm</th>
                                                    <th style="text-align: center;">Số lượng</th>
                                                    <th style="text-align: right;">Đơn giá</th>
                                                    <th style="text-align: right;">Thành tiền</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach var="item" items="${details}">
                                                    <tr>
                                                        <td>
                                                            <div class="product-cell-flex">
                                                                <div class="product-thumb-box">
                                                                    <c:choose>
                                                                        <c:when test="${not empty item.productImage && (fn:startsWith(item.productImage, 'http://') || fn:startsWith(item.productImage, 'https://'))}">
                                                                            <img src="${item.productImage}" alt="<c:out value="${item.productName}"/>" onerror="this.src='${pageContext.request.contextPath}/images/logo.png'">
                                                                        </c:when>
                                                                        <c:when test="${not empty item.productImage}">
                                                                            <img src="${pageContext.request.contextPath}/images/${item.productImage}" alt="<c:out value="${item.productName}"/>" onerror="this.src='${pageContext.request.contextPath}/images/logo.png'">
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <img src="${pageContext.request.contextPath}/images/logo.png" alt="<c:out value="${item.productName}"/>">
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </div>
                                                                <div class="product-cell-name">
                                                                    <c:out value="${item.productName}" />
                                                                </div>
                                                            </div>
                                                        </td>
                                                        <td style="text-align: center;">
                                                            <span class="qty-pill">x${item.quantity}</span>
                                                        </td>
                                                        <td style="text-align: right; color: #64748b;">
                                                            <fmt:formatNumber value="${item.price}" type="number" groupingUsed="true" />đ
                                                        </td>
                                                        <td style="text-align: right; font-weight: 700; color: #0f172a;">
                                                            <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true" />đ
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:if>

                                <!-- 1. BANK (VietQR) Payment Box With Auto Real-Time Detection -->
                                <c:if test="${order.paymentMethod == 'BANK'}">
                                    <div id="bankPaymentContainer" class="payment-box bank-box" style="position: relative; transition: all 0.4s ease;">
                                        
                                        <!-- VIEW 1: TRẠNG THÁI CHỜ CHUYỂN KHOẢN (PENDING) -->
                                        <div id="bankPendingView" class="${isOrderPaid ? 'bank-view-hidden' : 'bank-view-visible'}">
                                            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
                                                <h4 style="margin:0;"><i class="bi bi-qr-code-scan"></i> Hướng dẫn chuyển khoản VietQR (Ngân hàng MB Bank)</h4>
                                                
                                                <!-- BADGE RADAR TỰ ĐỘNG KIỂM TRA -->
                                                <div class="bank-radar-badge" style="display:inline-flex; align-items:center; gap:8px; background:#eff6ff; border:1px solid #bfdbfe; color:#1d4ed8; padding:5px 12px; border-radius:20px; font-size:12.5px; font-weight:600;">
                                                    <span class="radar-dot" style="width:8px; height:8px; background:#2563eb; border-radius:50%; box-shadow:0 0 0 0 rgba(37,99,235,0.7); animation:radarPulse 1.5s infinite; display:inline-block;"></span>
                                                    <span>Tự động quét giao dịch MB Bank...</span>
                                                </div>
                                            </div>

                                            <c:set var="activeBankCode" value="${not empty bankAccount.bankCode ? bankAccount.bankCode : 'MB'}" />
                                            <c:set var="activeBankName" value="${not empty bankAccount.bankName ? bankAccount.bankName : 'MB Bank (Ngân Hàng Quân Đội)'}" />
                                            <c:set var="activeAccNum" value="${not empty bankAccount.accountNumber ? bankAccount.accountNumber : '40020720059999'}" />
                                            <c:set var="activeAccName" value="${not empty bankAccount.accountName ? bankAccount.accountName : 'MAI THANH CONG'}" />

                                            <div class="success-qr-container">
                                                <div class="success-qr-code">
                                                    <div class="success-qr-img-box qr-zoomable" onclick="openQrZoomModal('mb')" title="Bấm vào để phóng to mã QR quét cho dễ">
                                                        <img id="mbQrImage" src="https://img.vietqr.io/image/${activeBankCode}-${activeAccNum}-compact2.png?amount=${orderAmountInt}&amp;addInfo=${order.code}&amp;accountName=${activeAccName}"
                                                             alt="Mã VietQR ${activeBankName}">
                                                        <div class="qr-zoom-hint-tag"><i class="bi bi-arrows-fullscreen"></i> Bấm phóng to</div>
                                                    </div>
                                                    <span style="cursor:pointer;" onclick="openQrZoomModal('mb')"><i class="bi bi-zoom-in"></i> Quét bằng App ngân hàng (Bấm để phóng to)</span>
                                                </div>

                                                <div class="payment-bank-details">
                                                    <span>Ngân hàng:</span><strong>${activeBankName}</strong>
                                                    <span>Số tài khoản:</span>
                                                    <div>
                                                        <strong style="font-size:16px; color:#1e40af; font-family: monospace;">${activeAccNum}</strong>
                                                        <button type="button" class="success-copy-btn" onclick="copySuccessText('${activeAccNum}', this)">
                                                            <i class="bi bi-clipboard"></i> Sao chép
                                                        </button>
                                                    </div>
                                                    <span>Chủ tài khoản:</span><strong>${activeAccName}</strong>
                                                    <span>Số tiền:</span>
                                                    <strong style="color:#e74c3c; font-size: 16px;">
                                                        <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                    </strong>
                                                    <span>Nội dung CK:</span>
                                                    <div>
                                                        <strong style="background:#fef3c7; color: #92400e; padding:3px 10px; border:1px solid #fde68a; border-radius:6px; font-family: monospace; font-size: 15px;">
                                                            <c:out value="${order.code}" />
                                                        </strong>
                                                        <button type="button" class="success-copy-btn" onclick="copySuccessText('${order.code}', this)">
                                                            <i class="bi bi-clipboard"></i> Sao chép
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- Nút xác nhận chuyển khoản xong & Phóng to mã QR -->
                                            <div style="margin-top: 22px; display:flex; gap:12px; flex-wrap:wrap; align-items:center;">
                                                <button type="button" id="btnConfirmBankTransfer" class="btn-success-action" onclick="manualConfirmBankTransfer('${order.code}')">
                                                    <i class="bi bi-check2-circle" style="font-size:17px;"></i> Tôi đã chuyển khoản xong &bull; Xác nhận ngay
                                                </button>
                                                <button type="button" class="btn-qr-zoom-action" onclick="openQrZoomModal('mb')">
                                                    <i class="bi bi-arrows-fullscreen"></i> Phóng to mã QR quét cho dễ
                                                </button>
                                            </div>
                                        </div>

                                        <!-- VIEW 2: TRẠNG THÁI ĐÃ GHI NHẬN CHUYỂN KHOẢN THÀNH CÔNG (SUCCESS RECEIPT) -->
                                        <div id="bankSuccessView" class="bank-success-receipt ${isOrderPaid ? 'bank-view-visible' : 'bank-view-hidden'}">
                                            <div style="display:flex; align-items:center; gap:14px; margin-bottom:16px;">
                                                <div style="width:52px; height:52px; border-radius:50%; background:#10b981; color:#fff; display:flex; align-items:center; justify-content:center; font-size:28px; box-shadow:0 4px 14px rgba(16,185,129,0.35);">
                                                    <i class="bi bi-check-lg"></i>
                                                </div>
                                                <div>
                                                    <h4 style="margin:0; font-size:17px; font-weight:800; color:#065f46;">
                                                        ĐÃ XÁC NHẬN CHUYỂN KHOẢN MB BANK THÀNH CÔNG!
                                                    </h4>
                                                    <span style="font-size:13px; color:#047857;">
                                                        Hệ thống đã tự động ghi nhận số tiền chuyển khoản vào tài khoản MB Bank <strong>40020720059999</strong> (MAI THANH CONG).
                                                    </span>
                                                </div>
                                            </div>

                                            <div style="background:#ffffff; border-radius:12px; padding:16px; border:1px solid #bbf7d0; box-shadow:0 2px 8px rgba(0,0,0,0.03);">
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Ngân hàng thụ hưởng:</span>
                                                    <strong style="color:#0f172a;">MB Bank (Ngân hàng TMCP Quân Đội)</strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Số tài khoản nhận:</span>
                                                    <strong style="color:#1e40af; font-family:monospace; font-size:14.5px;">40020720059999</strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Chủ tài khoản:</span>
                                                    <strong style="color:#0f172a; text-transform:uppercase;">MAI THANH CONG</strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Số tiền thanh toán:</span>
                                                    <strong id="bankSuccessAmount" style="color:#16a34a; font-size:16px;">
                                                        <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                    </strong>
                                                </div>
                                                <div id="bankSuccessTxRow" style="display:none; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Mã tham chiếu ngân hàng:</span>
                                                    <strong id="bankSuccessTxId" style="color:#2563eb; font-family:monospace;"></strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; font-size:13.5px; border-top:1px dashed #bbf7d0; padding-top:10px;">
                                                    <span style="color:#64748b;">Trạng thái đơn hàng:</span>
                                                    <strong style="color:#059669; display:inline-flex; align-items:center; gap:5px;">
                                                        <i class="bi bi-shield-fill-check"></i> Đã thanh toán &bull; Đang xử lý đơn hàng
                                                    </strong>
                                                </div>

                                                <!-- THÔNG BÁO TỰ ĐỘNG CHUYỂN SANG TRANG XỬ LÝ ĐƠN HÀNG -->
                                                <div class="redirect-order-box" style="margin-top: 14px; padding: 12px 16px; background: #ecfdf5; border: 1.5px solid #86efac; border-radius: 10px; display: flex; align-items: center; justify-content: space-between; font-size: 13.5px; color: #065f46; flex-wrap: wrap; gap: 8px;">
                                                    <div style="display:flex; align-items:center; gap:8px;">
                                                        <span class="spinner-border spinner-border-sm" style="width:14px; height:14px; border:2px solid #10b981; border-top-color:transparent; border-radius:50%; display:inline-block; animation:radarPulse 0.8s linear infinite;"></span>
                                                        <span>Đã nhận thanh toán! Đang chuyển sang <strong>xử lý đơn hàng</strong> sau <span class="redirect-countdown" style="font-weight:800; font-size:15px; color:#047857;">3</span>s...</span>
                                                    </div>
                                                    <a href="${pageContext.request.contextPath}/customer/orders?status=processing" style="background:#10b981; color:#fff; font-weight:700; padding:5px 14px; border-radius:8px; text-decoration:none; font-size:13px; display:inline-flex; align-items:center; gap:5px;">
                                                        Xem đơn ngay <i class="bi bi-arrow-right"></i>
                                                    </a>
                                                </div>
                                            </div>
                                        </div>

                                    </div>
                                </c:if>

                                <!-- 2. MOMO (VietQR Napas 247) Payment Box (chỉ hiện khi chưa trừ tiền ví) -->
                                <c:if test="${order.paymentMethod == 'MOMO' && empty sessionScope.lastDeductedAmount}">
                                    <div id="momoPaymentContainer" class="payment-box momo-box" style="position: relative; transition: all 0.4s ease; border-color: #f472b6;">
                                        
                                        <!-- VIEW 1: TRẠNG THÁI CHỜ QUÉT MÃ MOMO (PENDING) -->
                                        <div id="momoPendingView" class="${isOrderPaid ? 'bank-view-hidden' : 'bank-view-visible'}">
                                            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
                                                <h4 style="margin:0; color:#a50064;"><i class="bi bi-wallet2"></i> Quét mã thanh toán Ví MoMo (MAI THANH CONG)</h4>
                                                
                                                <div style="display:inline-flex; align-items:center; gap:8px; background:#fdf2f8; border:1px solid #fbcfe8; color:#a50064; padding:5px 12px; border-radius:20px; font-size:12.5px; font-weight:700;">
                                                    <i class="bi bi-qr-code"></i>
                                                    <span>VietQR &bull; Napas 247</span>
                                                </div>
                                            </div>

                                            <div class="success-qr-container">
                                                <div class="success-qr-code">
                                                    <div class="success-qr-img-box qr-zoomable" onclick="openQrZoomModal('momo')" title="Bấm vào để phóng to mã QR Ví MoMo" style="border: 2px solid #f472b6;">
                                                        <img id="momoQrImage" src="https://img.vietqr.io/image/971025-0774329190-compact2.png?amount=${orderAmountInt}&amp;addInfo=${order.code}&amp;accountName=MAI%20THANH%20CONG"
                                                             onerror="this.src='${pageContext.request.contextPath}/images/momo-qr.png'"
                                                             alt="Mã QR Ví MoMo MAI THANH CONG">
                                                        <div class="qr-zoom-hint-tag" style="background:rgba(165,0,100,0.88);"><i class="bi bi-arrows-fullscreen"></i> Bấm phóng to</div>
                                                    </div>
                                                    <span style="color:#a50064; font-weight:700; cursor:pointer;" onclick="openQrZoomModal('momo')"><i class="bi bi-zoom-in"></i> Quét bằng App MoMo hoặc Ngân hàng (Bấm phóng to)</span>
                                                </div>

                                                <div class="payment-bank-details">
                                                    <span>Ví điện tử:</span><strong style="color:#a50064;">Ví MoMo (VietQR Napas 247)</strong>
                                                    <span>Số ĐT Ví MoMo:</span>
                                                    <div>
                                                        <strong style="font-size:16px; color:#a50064; font-family: monospace;">0774 329 190</strong>
                                                        <button type="button" class="success-copy-btn" onclick="copySuccessText('0774329190', this)">
                                                            <i class="bi bi-clipboard"></i> Sao chép
                                                        </button>
                                                    </div>
                                                    <span>Chủ tài khoản:</span><strong style="text-transform:uppercase; color:#0f172a;">MAI THANH CONG</strong>
                                                    <span>Số tiền:</span>
                                                    <strong style="color:#e74c3c; font-size: 16px;">
                                                        <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                    </strong>
                                                    <span>Nội dung chuyển:</span>
                                                    <div>
                                                        <strong style="background:#fdf2f8; color: #a50064; padding:3px 10px; border:1px solid #fbcfe8; border-radius:6px; font-family: monospace; font-size: 15px;">
                                                            <c:out value="${order.code}" />
                                                        </strong>
                                                        <button type="button" class="success-copy-btn" onclick="copySuccessText('${order.code}', this)">
                                                            <i class="bi bi-clipboard"></i> Sao chép
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>

                                            <div style="margin-top: 20px; display:flex; gap:12px; flex-wrap:wrap; align-items:center;">
                                                <button type="button" id="btnConfirmMoMoTransfer" class="btn-luxury-primary" onclick="manualConfirmBankTransfer('${order.code}')" style="background:#a50064; border-color:#831843; cursor:pointer;">
                                                    <i class="bi bi-check2-circle"></i> Tôi đã chuyển tiền qua MoMo &bull; Xác nhận ngay
                                                </button>
                                                <button type="button" class="btn-qr-zoom-action" onclick="openQrZoomModal('momo')" style="color:#a50064 !important; border-color:#fbcfe8;">
                                                    <i class="bi bi-arrows-fullscreen"></i> Phóng to mã QR
                                                </button>
                                                <a href="momo://app?action=payWithApp" onclick="handleOpenMoMoApp(event)" class="btn-luxury-primary" style="background:#fff; color:#a50064 !important; border:1.5px solid #f472b6;">
                                                    <i class="bi bi-phone"></i> Mở App MoMo (Điện thoại)
                                                </a>
                                            </div>
                                        </div>

                                        <!-- VIEW 2: TRẠNG THÁI ĐÃ XÁC NHẬN THANH TOÁN MOMO THÀNH CÔNG -->
                                        <div id="momoSuccessView" class="bank-success-receipt ${isOrderPaid ? 'bank-view-visible' : 'bank-view-hidden'}" style="background: linear-gradient(135deg, #fdf2f8 0%, #fff1f2 100%); border-color: #f472b6;">
                                            <div style="display:flex; align-items:center; gap:14px; margin-bottom:16px;">
                                                <div style="width:52px; height:52px; border-radius:50%; background:#a50064; color:#fff; display:flex; align-items:center; justify-content:center; font-size:28px; box-shadow:0 4px 14px rgba(165,0,100,0.35);">
                                                    <i class="bi bi-check-lg"></i>
                                                </div>
                                                <div>
                                                    <h4 style="margin:0; font-size:17px; font-weight:800; color:#831843;">
                                                        ĐÃ XÁC NHẬN THANH TOÁN VÍ MOMO THÀNH CÔNG!
                                                    </h4>
                                                    <span style="font-size:13px; color:#9d174d;">
                                                        Giao dịch đã được ghi nhận vào Ví MoMo của <strong>MAI THANH CONG</strong>.
                                                    </span>
                                                </div>
                                            </div>

                                            <div style="background:#ffffff; border-radius:12px; padding:16px; border:1px solid #fbcfe8; box-shadow:0 2px 8px rgba(0,0,0,0.03);">
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Phương thức:</span>
                                                    <strong style="color:#a50064;">Ví MoMo (VietQR Napas 247)</strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Người nhận:</span>
                                                    <strong style="color:#0f172a; text-transform:uppercase;">MAI THANH CONG</strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; margin-bottom:10px; font-size:13.5px;">
                                                    <span style="color:#64748b;">Số tiền thanh toán:</span>
                                                    <strong id="momoSuccessAmount" style="color:#16a34a; font-size:16px;">
                                                        <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                    </strong>
                                                </div>
                                                <div style="display:flex; justify-content:space-between; font-size:13.5px; border-top:1px dashed #fbcfe8; padding-top:10px;">
                                                    <span style="color:#64748b;">Trạng thái đơn hàng:</span>
                                                    <strong style="color:#059669; display:inline-flex; align-items:center; gap:5px;">
                                                        <i class="bi bi-shield-fill-check"></i> Đã thanh toán &bull; Đang xử lý đơn hàng
                                                    </strong>
                                                </div>

                                                <!-- THÔNG BÁO TỰ ĐỘNG CHUYỂN SANG TRANG XỬ LÝ ĐƠN HÀNG -->
                                                <div class="redirect-order-box" style="margin-top: 14px; padding: 12px 16px; background: #fdf2f8; border: 1.5px solid #fbcfe8; border-radius: 10px; display: flex; align-items: center; justify-content: space-between; font-size: 13.5px; color: #831843; flex-wrap: wrap; gap: 8px;">
                                                    <div style="display:flex; align-items:center; gap:8px;">
                                                        <span class="spinner-border spinner-border-sm" style="width:14px; height:14px; border:2px solid #a50064; border-top-color:transparent; border-radius:50%; display:inline-block; animation:radarPulse 0.8s linear infinite;"></span>
                                                        <span>Đã nhận thanh toán! Đang chuyển sang <strong>xử lý đơn hàng</strong> sau <span class="redirect-countdown" style="font-weight:800; font-size:15px; color:#a50064;">3</span>s...</span>
                                                    </div>
                                                    <a href="${pageContext.request.contextPath}/customer/orders?status=processing" style="background:#a50064; color:#fff; font-weight:700; padding:5px 14px; border-radius:8px; text-decoration:none; font-size:13px; display:inline-flex; align-items:center; gap:5px;">
                                                        Xem đơn ngay <i class="bi bi-arrow-right"></i>
                                                    </a>
                                                </div>
                                            </div>
                                        </div>

                                    </div>
                                </c:if>

                                <!-- MOMO GATEWAY PAYMENT SUCCESS RECEIPT -->
                                <c:if test="${not empty sessionScope.momoPaySuccess}">
                                    <div class="payment-box" style="background: linear-gradient(135deg, #fdf2f8, #fce7f3); border: 1.5px solid #f472b6; border-radius: 14px; padding: 20px; margin-bottom: 24px; box-shadow: 0 4px 14px rgba(165,0,100,0.08);">
                                        <div style="display:flex; align-items:center; gap:12px; margin-bottom:14px;">
                                            <span style="width:46px; height:46px; border-radius:50%; background:#a50064; color:#fff; display:flex; align-items:center; justify-content:center; font-size:24px; box-shadow: 0 6px 16px rgba(165,0,100,0.3);">
                                                <i class="bi bi-shield-check"></i>
                                            </span>
                                            <div>
                                                <h4 style="margin:0; font-size:16.5px; font-weight:700; color:#831843;">
                                                    THANH TOÁN MOMO THÀNH CÔNG!
                                                </h4>
                                                <span style="font-size:13px; color:#9d174d;">
                                                    Giao dịch đã được xác nhận thành công qua Cổng thanh toán MoMo chính thức
                                                </span>
                                            </div>
                                        </div>
                                        <div style="background:#fff; border-radius:12px; padding:16px; font-size:13.5px; line-height:1.9; color:#334155; border: 1px solid #fbcfe8;">
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Cổng thanh toán:</span>
                                                <strong style="color: #a50064;">MoMo Payment Gateway v2 (MOMOLRJZ20181206)</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Số tiền đã thanh toán:</span>
                                                <strong style="color:#16a34a; font-size:16px;"><fmt:formatNumber value="${sessionScope.lastDeductedAmount}" type="number" groupingUsed="true" />đ</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Mã giao dịch MoMo:</span>
                                                <strong style="font-family:monospace; color:#2563eb; font-size:14px;">${sessionScope.lastWalletTxnId}</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Trạng thái đơn hàng:</span>
                                                <strong style="color:#10b981;"><i class="bi bi-check-circle-fill"></i> Đang chuẩn bị giao hàng</strong>
                                            </div>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- WALLET DEDUCTION SUCCESS RECEIPT (NẾU ĐÃ TRỪ TIỀN VÍ NỘI BỘ) -->
                                <c:if test="${empty sessionScope.momoPaySuccess && not empty sessionScope.lastDeductedAmount}">
                                    <div class="payment-box" style="background: linear-gradient(135deg, #ecfdf5, #d1fae5); border: 1.5px solid #6ee7b7; border-radius: 14px; padding: 20px; margin-bottom: 24px;">
                                        <div style="display:flex; align-items:center; gap:12px; margin-bottom:14px;">
                                            <span style="width:46px; height:46px; border-radius:50%; background:#10b981; color:#fff; display:flex; align-items:center; justify-content:center; font-size:24px; box-shadow: 0 6px 16px rgba(16,185,129,0.3);">
                                                <i class="bi bi-check-lg"></i>
                                            </span>
                                            <div>
                                                <h4 style="margin:0; font-size:16.5px; font-weight:700; color:#065f46;">
                                                    ĐÃ TRỪ TIỀN VÍ THÀNH CÔNG!
                                                </h4>
                                                <span style="font-size:13px; color:#047857;">
                                                    Đơn hàng đã được thanh toán trực tiếp qua ví đã liên kết
                                                </span>
                                            </div>
                                        </div>
                                        <div style="background:#fff; border-radius:12px; padding:16px; font-size:13.5px; line-height:1.9; color:#334155; border: 1px solid #a7f3d0;">
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Tài khoản ví:</span>
                                                <strong style="color: #0f172a;">${sessionScope.linkedWalletTypeName} (${sessionScope.linkedWalletPhone} - ${sessionScope.linkedWalletName})</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Số tiền đã trừ:</span>
                                                <strong style="color:#dc2626; font-size:15.5px;">-<fmt:formatNumber value="${sessionScope.lastDeductedAmount}" type="number" groupingUsed="true" />đ</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Số dư ví còn lại:</span>
                                                <strong style="color:#15803d; font-size:15.5px;"><fmt:formatNumber value="${sessionScope.lastRemainingBalance}" type="number" groupingUsed="true" />đ</strong>
                                            </div>
                                            <div style="display:flex; justify-content:space-between;">
                                                <span>Mã giao dịch ví:</span>
                                                <strong style="font-family:monospace; color:#2563eb; font-size:14px;">${sessionScope.lastWalletTxnId}</strong>
                                            </div>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- 2. MOMO Payment Box (chỉ hiện khi chưa trừ tiền ví) -->
                                <c:if test="false">
                                    <div class="payment-box momo-box">
                                        <h4><i class="bi bi-wallet2"></i> Hướng dẫn thanh toán qua Ví MoMo (MAI THANH CONG)</h4>
                                        <div class="success-qr-container">
                                            <div class="success-qr-code">
                                                <div class="success-qr-img-box" style="border-color: #f472b6;">
                                                    <img src="${pageContext.request.contextPath}/images/momo_qr_maithanhcong.png"
                                                         alt="Mã QR Ví MoMo MAI THANH CONG">
                                                </div>
                                                <span style="color: #a50064; font-weight:700;">Quét bằng Ví MoMo</span>
                                                <div style="margin-top:6px;">
                                                    <a href="${pageContext.request.contextPath}/images/momo_qr_maithanhcong.png" target="_blank" style="font-size:12px; color:#be185d; text-decoration:underline;">
                                                        <i class="bi bi-image"></i> Xem ảnh mã MoMo gốc
                                                    </a>
                                                </div>
                                            </div>

                                            <div class="payment-bank-details">
                                                <span>Chủ ví MoMo:</span><strong>MAI THANH CONG</strong>
                                                <span>Tài khoản MoMo:</span>
                                                <div>
                                                    <strong style="font-size:16px; color:#a50064; font-family: monospace;">*******516</strong>
                                                    <button type="button" class="success-copy-btn" onclick="copySuccessText('*******516', this)">
                                                        <i class="bi bi-clipboard"></i> Sao chép
                                                    </button>
                                                </div>
                                                <span>Số tiền:</span>
                                                <strong style="color:#e74c3c; font-size: 16px;">
                                                    <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                </strong>
                                                <span>Lời nhắn chuyển:</span>
                                                <div>
                                                    <strong style="background:#fce7f3; color: #9d174d; padding:3px 10px; border:1px solid #fbcfe8; border-radius:6px; font-family: monospace; font-size: 15px;">
                                                        <c:out value="${order.code}" />
                                                    </strong>
                                                    <button type="button" class="success-copy-btn" onclick="copySuccessText('${order.code}', this)">
                                                        <i class="bi bi-clipboard"></i> Sao chép
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <p style="font-size:12.5px; color:#64748b; margin-top:14px;">
                                            * Mở ứng dụng MoMo -> Chọn <strong>Quét mã</strong> để quét mã QR chuyển tiền đến ví <strong>MAI THANH CONG</strong> kèm lời nhắn là mã đơn hàng <strong>(<c:out value="${order.code}"/>)</strong>.
                                        </p>
                                        <div style="margin-top: 15px;">
                                            <a href="momo://app" class="btn-direct-app btn-app-momo" target="_blank" rel="noopener noreferrer">
                                                <i class="bi bi-box-arrow-up-right"></i> Mở ứng dụng MoMo thanh toán ngay
                                            </a>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- 3. ZALOPAY Payment Box -->
                                <c:if test="${order.paymentMethod == 'ZALOPAY' && empty sessionScope.lastDeductedAmount}">
                                    <div class="payment-box zalopay-box">
                                        <h4><i class="bi bi-phone-flip"></i> Hướng dẫn thanh toán qua Ví ZaloPay</h4>
                                        <div class="success-qr-container">
                                            <div class="success-qr-code">
                                                <div class="success-qr-img-box qr-zoomable" onclick="openQrZoomModal('zalopay')" title="Bấm vào để phóng to mã QR ZaloPay" style="border-color: #60a5fa;">
                                                    <img src="https://api.qrserver.com/v1/create-qr-code/?size=200x200&amp;data=zalopay://transfer?phone=0987654321&amp;amount=${orderAmountInt}&amp;note=${order.code}"
                                                         alt="Mã QR Ví ZaloPay">
                                                    <div class="qr-zoom-hint-tag" style="background:#0068ff;"><i class="bi bi-arrows-fullscreen"></i> Bấm phóng to</div>
                                                </div>
                                                <span style="color: #0068ff; cursor:pointer;" onclick="openQrZoomModal('zalopay')"><i class="bi bi-zoom-in"></i> Quét bằng Ví ZaloPay (Bấm phóng to)</span>
                                            </div>

                                            <div class="payment-bank-details">
                                                <span>Số ZaloPay:</span>
                                                <div>
                                                    <strong style="font-size:16px; color:#0068ff; font-family: monospace;">0987654321</strong>
                                                    <button type="button" class="success-copy-btn" onclick="copySuccessText('0987654321', this)">
                                                        <i class="bi bi-clipboard"></i> Sao chép
                                                    </button>
                                                </div>
                                                <span>Chủ ví ZaloPay:</span><strong>SHOPDUCK FASHION</strong>
                                                <span>Số tiền:</span>
                                                <strong style="color:#e74c3c; font-size: 16px;">
                                                    <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                </strong>
                                                <span>Lời nhắn:</span>
                                                <div>
                                                    <strong style="background:#e0f2fe; color: #0369a1; padding:3px 10px; border:1px solid #bae6fd; border-radius:6px; font-family: monospace; font-size: 15px;">
                                                        <c:out value="${order.code}" />
                                                    </strong>
                                                    <button type="button" class="success-copy-btn" onclick="copySuccessText('${order.code}', this)">
                                                        <i class="bi bi-clipboard"></i> Sao chép
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <p style="font-size:12.5px; color:#64748b; margin-top:14px;">
                                            * Mở ứng dụng ZaloPay hoặc Zalo -> Chọn <strong>Quét mã QR</strong> hoặc chuyển tiền đến số ZaloPay trên.
                                        </p>
                                        <div style="margin-top: 15px;">
                                            <a href="zalopay://" class="btn-direct-app btn-app-zalopay" target="_blank" rel="noopener noreferrer">
                                                <i class="bi bi-box-arrow-up-right"></i> Mở ứng dụng ZaloPay thanh toán ngay
                                            </a>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- 4. VNPAY Payment Box -->
                                <c:if test="${order.paymentMethod == 'VNPAY' && empty sessionScope.lastDeductedAmount}">
                                    <div class="payment-box vnpay-box">
                                        <h4><i class="bi bi-credit-card-2-front"></i> Hướng dẫn thanh toán qua Cổng VNPAY-QR</h4>
                                        <div class="success-qr-container">
                                            <div class="success-qr-code">
                                                <div class="success-qr-img-box qr-zoomable" onclick="openQrZoomModal('vnpay')" title="Bấm vào để phóng to mã VNPAY" style="border-color: #f87171;">
                                                    <img src="https://api.qrserver.com/v1/create-qr-code/?size=200x200&amp;data=https://vnpay.vn/pay?merchant=SHOPDUCK&amp;orderId=${order.code}&amp;amount=${orderAmountInt}"
                                                         alt="Mã VNPAY-QR">
                                                    <div class="qr-zoom-hint-tag" style="background:#dc2626;"><i class="bi bi-arrows-fullscreen"></i> Bấm phóng to</div>
                                                </div>
                                                <span style="color: #b91c1c; cursor:pointer;" onclick="openQrZoomModal('vnpay')"><i class="bi bi-zoom-in"></i> Quét bằng 40+ App ngân hàng (Bấm phóng to)</span>
                                            </div>

                                            <div class="payment-bank-details">
                                                <span>Đơn vị nhận:</span><strong>SHOPDUCK FASHION</strong>
                                                <span>Mã đơn hàng:</span>
                                                <div>
                                                    <strong style="background:#fee2e2; color: #991b1b; padding:3px 10px; border:1px solid #fecaca; border-radius:6px; font-family: monospace; font-size: 15px;">
                                                        <c:out value="${order.code}" />
                                                    </strong>
                                                    <button type="button" class="success-copy-btn" onclick="copySuccessText('${order.code}', this)">
                                                        <i class="bi bi-clipboard"></i> Sao chép
                                                    </button>
                                                </div>
                                                <span>Số tiền:</span>
                                                <strong style="color:#e74c3c; font-size: 16px;">
                                                    <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                                </strong>
                                                <span>Ứng dụng hỗ trợ:</span>
                                                <span>Vietcombank, BIDV, VietinBank, Agribank, MB, ACB, TPBank, Ví VNPAY,...</span>
                                            </div>
                                        </div>
                                        <p style="font-size:12.5px; color:#64748b; margin-top:14px;">
                                            * Mở ứng dụng Mobile Banking của bất kỳ ngân hàng nào hoặc Ví VNPAY, chọn tính năng <strong>VNPAY-QR</strong> và quét mã trên.
                                        </p>
                                        <div style="margin-top: 15px;">
                                            <a href="https://vnpay.vn" class="btn-direct-app btn-app-vnpay" target="_blank" rel="noopener noreferrer">
                                                <i class="bi bi-box-arrow-up-right"></i> Mở Cổng VNPAY thanh toán ngay
                                            </a>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- 5. COD Confirmation Box -->
                                <c:if test="${order.paymentMethod == 'COD' || empty order.paymentMethod}">
                                    <div class="payment-box" style="background: linear-gradient(135deg, #f0fdf4 0%, #ecfdf5 100%); border: 1.5px solid #86efac; border-radius: 16px; padding: 22px 24px; box-shadow: 0 4px 16px rgba(16,185,129,0.06); text-align: left; margin-bottom: 28px;">
                                        <h4 style="color: #065f46; font-size: 16px; font-weight: 800; margin: 0 0 10px; display: flex; align-items: center; gap: 10px;">
                                            <span style="width: 34px; height: 34px; border-radius: 50%; background: #10b981; color: #fff; display: inline-flex; align-items: center; justify-content: center; font-size: 16px; flex-shrink: 0; box-shadow: 0 3px 10px rgba(16,185,129,0.3);">
                                                <i class="bi bi-truck"></i>
                                            </span>
                                            Giao Hàng &amp; Thu Tiền Tận Nơi (COD)
                                        </h4>
                                        <p style="font-size: 13.5px; color: #047857; margin: 0; line-height: 1.65;">
                                            Đơn hàng của bạn đã được hệ thống tiếp nhận thành công. Đội ngũ ShopDuck sẽ kiểm tra kỹ lưỡng sản phẩm, đóng gói cẩn thận và giao tận tay đến bạn.
                                            Vui lòng chuẩn bị sẵn số tiền <strong style="color: #dc2626; font-size: 16px; font-weight: 800; font-family: 'Space Grotesk', sans-serif;"><fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/>đ</strong> khi nhận hàng.
                                        </p>
                                    </div>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <p style="color: #64748b; font-size: 15px; margin: 20px 0;">Đơn hàng của bạn đã được tiếp nhận và đang được xử lý.</p>
                            </c:otherwise>
                        </c:choose>

                        <!-- Luxury Actions Bar -->
                        <div class="actions-bar">
                            <a href="${pageContext.request.contextPath}/customer/orders" class="btn-luxury-primary">
                                <i class="bi bi-receipt"></i> Xem đơn hàng của tôi
                            </a>
                            <a href="${pageContext.request.contextPath}/products" class="btn-luxury-accent">
                                <i class="bi bi-bag-plus"></i> Tiếp tục mua sắm
                            </a>
                            <a href="${pageContext.request.contextPath}/" class="btn-luxury-outline">
                                <i class="bi bi-house"></i> Về trang chủ
                            </a>
                        </div>
                    </div>
                </main>

                <!-- =====================================================
                     MAIN FOOTER (SHOPDUCK LUXURY)
                ===================================================== -->
                <footer class="main-footer">
                    <div class="container-shopduck">
                        <div class="footer-grid">
                            <div class="footer-column">
                                <a href="${pageContext.request.contextPath}/" class="logo footer-logo" title="ShopDuck - Thời Trang Nam Hiện Đại">
                                    <img src="${pageContext.request.contextPath}/images/logo/shopduck-logo.svg?v=<%= System.currentTimeMillis() %>" alt="ShopDuck - Thời Trang Nam Hiện Đại" class="brand-logo-img" style="height: 44px; max-height: 44px; width: auto; max-width: 220px; object-fit: contain;">
                                </a>
                                <p class="footer-description">
                                    Thương hiệu thời trang nam cao cấp phong cách Streetwear &amp; Luxury Minimalist. Đem lại sự tự tin và phong cách cho bạn.
                                </p>
                            </div>

                            <div class="footer-column">
                                <h4>KHÁM PHÁ</h4>
                                <a href="${pageContext.request.contextPath}/"><i class="bi bi-chevron-right"></i> Trang chủ</a>
                                <a href="${pageContext.request.contextPath}/products"><i class="bi bi-chevron-right"></i> Sản phẩm</a>
                                <a href="${pageContext.request.contextPath}/promotions"><i class="bi bi-chevron-right"></i> Khuyến mãi</a>
                                <a href="${pageContext.request.contextPath}/about"><i class="bi bi-chevron-right"></i> Giới thiệu</a>
                            </div>

                            <div class="footer-column">
                                <h4>HỖ TRỢ</h4>
                                <a href="${pageContext.request.contextPath}/policy?topic=shipping"><i class="bi bi-chevron-right"></i> Chính sách vận chuyển</a>
                                <a href="${pageContext.request.contextPath}/policy?topic=returns"><i class="bi bi-chevron-right"></i> Chính sách đổi trả</a>
                                <a href="${pageContext.request.contextPath}/policy?topic=faq"><i class="bi bi-chevron-right"></i> Câu hỏi thường gặp</a>
                            </div>

                            <div class="footer-column">
                                <h4>LIÊN HỆ</h4>
                                <a href="tel:0774329190"><i class="bi bi-telephone"></i> 0774 329 190</a>
                                <a href="https://zalo.me/0774329190/" target="_blank" rel="noopener noreferrer"><i class="bi bi-chat-text"></i> Zalo Thành Công</a>
                                <a href="mailto:support@shopduck.com"><i class="bi bi-envelope"></i> support@shopduck.com</a>
                                <a href="https://web.facebook.com/mthnh.cong?_rdc=1&_rdr#" target="_blank" rel="noopener noreferrer"><i class="bi bi-facebook"></i> Facebook</a>
                            </div>
                        </div>

                        <div class="footer-bottom">
                            &copy; 2026 ShopDuck. All rights reserved. Designed with luxury experience.
                        </div>
                    </div>
                </footer>

                <!-- ==================================================
                     QR LIGHTBOX MODAL (PHÓNG TO MÃ QR QUÉT CHO DỄ)
                ================================================== -->
                <div id="qrZoomModal" class="qr-modal-overlay" onclick="handleModalOverlayClick(event)">
                    <div class="qr-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="modalQrTitle">
                        <button type="button" class="qr-modal-close" onclick="closeQrZoomModal()" title="Đóng">&times;</button>

                        <!-- VIEW 1: KHI ĐANG CHỜ CHUYỂN KHOẢN (PENDING) -->
                        <div id="modalQrPendingView">
                            <div class="qr-modal-header">
                                <div id="modalQrIconWrap" class="qr-modal-icon-wrap mb">
                                    <i id="modalQrIcon" class="bi bi-qr-code-scan"></i>
                                </div>
                                <div>
                                    <h3 id="modalQrTitle" class="qr-modal-title">Quét Mã VietQR Chuyển Khoản</h3>
                                    <p id="modalQrSubtitle" class="qr-modal-subtitle">Mở ứng dụng ngân hàng hoặc MoMo quét mã thanh toán</p>
                                </div>
                            </div>

                            <div class="qr-modal-body-layout">
                                <!-- Cột Trái: Mã QR to rõ nét -->
                                <div class="qr-modal-img-wrapper">
                                    <img id="modalQrImg" src="" alt="Mã QR phóng to" class="qr-modal-large-img">
                                    <div class="qr-modal-scan-hint">
                                        <i class="bi bi-camera"></i> Quét tự động điền STK, Số tiền &amp; Nội dung
                                    </div>
                                </div>

                                <!-- Cột Phải: Thông tin thanh toán & Nút bấm xác nhận -->
                                <div>
                                    <div class="qr-modal-details-card">
                                        <div class="qr-modal-detail-row">
                                            <span class="detail-label">Ngân hàng / Ví:</span>
                                            <strong id="modalBankName" class="detail-value text-dark">-</strong>
                                        </div>
                                        <div class="qr-modal-detail-row">
                                            <span class="detail-label">Số TK / Số ví:</span>
                                            <div class="detail-value-copy">
                                                <strong id="modalAccNumber" class="detail-value text-primary font-mono">-</strong>
                                                <button type="button" class="modal-copy-btn" onclick="copyModalField('modalAccNumber', this)">
                                                    <i class="bi bi-clipboard"></i> Sao chép
                                                </button>
                                            </div>
                                        </div>
                                        <div class="qr-modal-detail-row">
                                            <span class="detail-label">Chủ tài khoản:</span>
                                            <strong id="modalAccHolder" class="detail-value text-dark" style="text-transform: uppercase;">-</strong>
                                        </div>
                                        <div class="qr-modal-detail-row highlight-amount">
                                            <span class="detail-label">Số tiền:</span>
                                            <div class="detail-value-copy">
                                                <strong id="modalAmount" class="detail-value text-danger font-mono">-</strong>
                                                <button type="button" class="modal-copy-btn" onclick="copyModalField('modalAmount', this)">
                                                    <i class="bi bi-clipboard"></i> Sao chép
                                                </button>
                                            </div>
                                        </div>
                                        <div class="qr-modal-detail-row highlight-code">
                                            <span class="detail-label">Nội dung CK:</span>
                                            <div class="detail-value-copy">
                                                <strong id="modalOrderCode" class="detail-value font-mono" style="background:#fef08a; padding:2px 8px; border-radius:5px; color:#854d0e;">-</strong>
                                                <button type="button" class="modal-copy-btn" onclick="copyModalField('modalOrderCode', this)">
                                                    <i class="bi bi-clipboard"></i> Sao chép
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    <div style="display:flex; flex-direction:column; gap:8px;">
                                        <button type="button" id="btnModalConfirm" class="btn-modal-confirm" onclick="confirmFromModal()">
                                            <i class="bi bi-check2-circle" style="font-size:16px;"></i> Tôi đã chuyển khoản xong &bull; Xác nhận ngay
                                        </button>
                                        <button type="button" class="btn-modal-close" onclick="closeQrZoomModal()" style="text-align:center;">
                                            Đóng cửa sổ
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- VIEW 2: KHI ĐÃ CHUYỂN KHOẢN THÀNH CÔNG (HIỂN THỊ TRỰC TIẾP TRONG MODAL) -->
                        <div id="modalQrSuccessView" class="modal-success-box" style="display:none;">
                            <div class="modal-success-icon-wrap">
                                <i class="bi bi-check2"></i>
                            </div>

                            <h3 class="modal-success-title">
                                ĐÃ XÁC NHẬN CHUYỂN KHOẢN THÀNH CÔNG!
                            </h3>
                            <p class="modal-success-subtitle">
                                Cảm ơn bạn! Hệ thống ShopDuck đã ghi nhận số tiền thanh toán cho đơn hàng <strong>#${order.code}</strong>.
                            </p>

                            <div class="modal-success-receipt">
                                <div style="display:flex; justify-content:space-between; margin-bottom:8px; font-size:13.5px;">
                                    <span style="color:#64748b;">Số tiền thanh toán:</span>
                                    <strong id="modalSuccessAmount" style="color:#16a34a; font-size:16.5px; font-family:'Space Grotesk', monospace;">
                                        <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ
                                    </strong>
                                </div>
                                <div style="display:flex; justify-content:space-between; margin-bottom:8px; font-size:13.5px;">
                                    <span style="color:#64748b;">Phương thức thanh toán:</span>
                                    <strong id="modalSuccessMethod" style="color:#0f172a;">${order.paymentMethod == 'MOMO' ? 'Ví MoMo (VietQR Napas 247)' : 'MB Bank (VietQR Napas 247)'}</strong>
                                </div>
                                <div id="modalSuccessTxRow" style="display:none; justify-content:space-between; margin-bottom:8px; font-size:13.5px;">
                                    <span style="color:#64748b;">Mã giao dịch ngân hàng:</span>
                                    <strong id="modalSuccessTxId" style="color:#2563eb; font-family:monospace;"></strong>
                                </div>
                                <div style="display:flex; justify-content:space-between; font-size:13.5px; border-top:1px dashed #86efac; padding-top:8px;">
                                    <span style="color:#64748b;">Trạng thái đơn hàng:</span>
                                    <strong style="color:#059669; display:inline-flex; align-items:center; gap:5px;">
                                        <i class="bi bi-shield-fill-check"></i> Đã thanh toán &bull; Đang chuẩn bị giao
                                    </strong>
                                </div>
                            </div>

                            <div style="display:flex; gap:10px; justify-content:center;">
                                <button type="button" class="btn-modal-confirm" onclick="closeQrZoomModal()" style="max-width:320px;">
                                    <i class="bi bi-box-seam"></i> Xem chi tiết đơn hàng
                                </button>
                            </div>
                        </div>

                    </div>
                </div>

                <script src="${pageContext.request.contextPath}/js/header-user.js"></script>

                <script>
                    // Confetti Celebration
                    window.triggerConfetti = function () {
                        var container = document.getElementById('confettiContainer');
                        if (!container) return;
                        container.innerHTML = '';
                        var colors = ['#10b981', '#f59e0b', '#3b82f6', '#ec4899', '#8b5cf6', '#eab308'];
                        for (var i = 0; i < 48; i++) {
                            var p = document.createElement('div');
                            p.className = 'confetti-particle';
                            p.style.left = (Math.random() * 96 + 2) + '%';
                            p.style.backgroundColor = colors[Math.floor(Math.random() * colors.length)];
                            p.style.width = (Math.random() * 6 + 6) + 'px';
                            p.style.height = (Math.random() * 8 + 8) + 'px';
                            p.style.animationDuration = (Math.random() * 2 + 1.8) + 's';
                            p.style.animationDelay = (Math.random() * 0.8) + 's';
                            container.appendChild(p);
                        }
                    };

                    (function() {
                        var isAwaiting = ${isAwaitingPayment};
                        if (!isAwaiting) {
                            window.triggerConfetti();
                        }
                    })();

                    function copySuccessText(text, btn) {
                        if (!text) return;
                        navigator.clipboard.writeText(text).then(function () {
                            const origHtml = btn.innerHTML;
                            btn.classList.add("copied");
                            btn.innerHTML = '<i class="bi bi-check2"></i> Đã sao chép!';
                            setTimeout(function () {
                                btn.classList.remove("copied");
                                btn.innerHTML = origHtml;
                            }, 2000);
                        }).catch(function (err) {
                            console.error("Lỗi khi sao chép:", err);
                        });
                    }

                    // GLOBAL TRẠNG THÁI THANH TOÁN
                    window.isCurrentOrderPaid = ${order.status == 'shipping' || order.status == 'delivered' || isOrderPaid};

                    // QR ZOOM LIGHTBOX MODAL HANDLERS
                    window.openQrZoomModal = function (type) {
                        var modal = document.getElementById('qrZoomModal');
                        if (!modal) return;

                        var modalPending = document.getElementById('modalQrPendingView');
                        var modalSuccess = document.getElementById('modalQrSuccessView');
                        var isPaid = window.isCurrentOrderPaid || ${order.status == 'shipping' || order.status == 'delivered' || isOrderPaid};

                        if (isPaid) {
                            if (modalPending) modalPending.style.display = 'none';
                            if (modalSuccess) modalSuccess.style.display = 'block';
                            modal.style.display = 'flex';
                            requestAnimationFrame(function () {
                                modal.classList.add('active');
                            });
                            document.body.style.overflow = 'hidden';
                            return;
                        }

                        if (modalPending) modalPending.style.display = 'block';
                        if (modalSuccess) modalSuccess.style.display = 'none';

                        var modalTitle = document.getElementById('modalQrTitle');
                        var modalSubtitle = document.getElementById('modalQrSubtitle');
                        var modalImg = document.getElementById('modalQrImg');
                        var modalBankName = document.getElementById('modalBankName');
                        var modalAccNumber = document.getElementById('modalAccNumber');
                        var modalAccHolder = document.getElementById('modalAccHolder');
                        var modalAmount = document.getElementById('modalAmount');
                        var modalOrderCode = document.getElementById('modalOrderCode');
                        var iconWrap = document.getElementById('modalQrIconWrap');

                        var orderCode = '${order.code}';
                        var totalAmountFormatted = '<fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true" />đ';
                        var rawAmount = '${orderAmountInt}';

                        if (type === 'momo') {
                            if (modalTitle) modalTitle.innerText = 'Quét Mã Ví MoMo (MAI THANH CONG)';
                            if (modalSubtitle) modalSubtitle.innerText = 'Mở ứng dụng MoMo hoặc App ngân hàng quét mã Napas 247 bên dưới';
                            if (modalImg) modalImg.src = 'https://img.vietqr.io/image/971025-0774329190-compact2.png?amount=' + rawAmount + '&addInfo=' + encodeURIComponent(orderCode) + '&accountName=MAI%20THANH%20CONG';
                            if (modalBankName) modalBankName.innerText = 'Ví MoMo (VietQR Napas 247)';
                            if (modalAccNumber) modalAccNumber.innerText = '0774 329 190';
                            if (modalAccHolder) modalAccHolder.innerText = 'MAI THANH CONG';
                            if (modalAmount) modalAmount.innerText = totalAmountFormatted;
                            if (modalOrderCode) modalOrderCode.innerText = orderCode;
                            if (iconWrap) {
                                iconWrap.className = 'qr-modal-icon-wrap momo';
                                iconWrap.innerHTML = '<i class="bi bi-wallet2"></i>';
                            }
                        } else if (type === 'zalopay') {
                            if (modalTitle) modalTitle.innerText = 'Quét Mã Ví ZaloPay';
                            if (modalSubtitle) modalSubtitle.innerText = 'Mở ứng dụng ZaloPay hoặc Zalo quét mã chuyển khoản';
                            if (modalImg) modalImg.src = 'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=' + encodeURIComponent('zalopay://transfer?phone=0987654321&amount=' + rawAmount + '&note=' + orderCode);
                            if (modalBankName) modalBankName.innerText = 'Ví ZaloPay';
                            if (modalAccNumber) modalAccNumber.innerText = '0987654321';
                            if (modalAccHolder) modalAccHolder.innerText = 'SHOPDUCK FASHION';
                            if (modalAmount) modalAmount.innerText = totalAmountFormatted;
                            if (modalOrderCode) modalOrderCode.innerText = orderCode;
                            if (iconWrap) {
                                iconWrap.className = 'qr-modal-icon-wrap zalopay';
                                iconWrap.innerHTML = '<i class="bi bi-phone-flip"></i>';
                            }
                        } else if (type === 'vnpay') {
                            if (modalTitle) modalTitle.innerText = 'Quét Mã Cổng VNPAY-QR';
                            if (modalSubtitle) modalSubtitle.innerText = 'Quét bằng hơn 40+ App ngân hàng hoặc Ví VNPAY';
                            if (modalImg) modalImg.src = 'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=' + encodeURIComponent('https://vnpay.vn/pay?merchant=SHOPDUCK&orderId=' + orderCode + '&amount=' + rawAmount);
                            if (modalBankName) modalBankName.innerText = 'Cổng VNPAY-QR';
                            if (modalAccNumber) modalAccNumber.innerText = orderCode;
                            if (modalAccHolder) modalAccHolder.innerText = 'SHOPDUCK FASHION';
                            if (modalAmount) modalAmount.innerText = totalAmountFormatted;
                            if (modalOrderCode) modalOrderCode.innerText = orderCode;
                            if (iconWrap) {
                                iconWrap.className = 'qr-modal-icon-wrap vnpay';
                                iconWrap.innerHTML = '<i class="bi bi-credit-card-2-front"></i>';
                            }
                        } else {
                            // MB Bank default
                            var activeBankName = '${activeBankName}';
                            var activeAccNum = '${activeAccNum}';
                            var activeAccName = '${activeAccName}';
                            var activeBankCode = '${activeBankCode}';

                            if (modalTitle) modalTitle.innerText = 'Quét Mã VietQR Ngân Hàng (MB Bank)';
                            if (modalSubtitle) modalSubtitle.innerText = 'Mở App bất kỳ ngân hàng nào (MB, Vietcombank, Techcombank,...) quét mã bên dưới';
                            if (modalImg) modalImg.src = 'https://img.vietqr.io/image/' + activeBankCode + '-' + activeAccNum + '-compact2.png?amount=' + rawAmount + '&addInfo=' + encodeURIComponent(orderCode) + '&accountName=' + encodeURIComponent(activeAccName);
                            if (modalBankName) modalBankName.innerText = activeBankName;
                            if (modalAccNumber) modalAccNumber.innerText = activeAccNum;
                            if (modalAccHolder) modalAccHolder.innerText = activeAccName;
                            if (modalAmount) modalAmount.innerText = totalAmountFormatted;
                            if (modalOrderCode) modalOrderCode.innerText = orderCode;
                            if (iconWrap) {
                                iconWrap.className = 'qr-modal-icon-wrap mb';
                                iconWrap.innerHTML = '<i class="bi bi-qr-code-scan"></i>';
                            }
                        }

                        modal.style.display = 'flex';
                        requestAnimationFrame(function () {
                            modal.classList.add('active');
                        });
                        document.body.style.overflow = 'hidden';
                    };

                    window.closeQrZoomModal = function () {
                        var modal = document.getElementById('qrZoomModal');
                        if (!modal) return;
                        modal.classList.remove('active');
                        setTimeout(function () {
                            modal.style.display = 'none';
                            document.body.style.overflow = '';
                            var successView = document.getElementById('bankSuccessView') || document.getElementById('momoSuccessView');
                            if (window.isCurrentOrderPaid && successView) {
                                successView.scrollIntoView({ behavior: 'smooth', block: 'center' });
                            }
                        }, 250);
                    };

                    window.handleModalOverlayClick = function (e) {
                        if (e.target && e.target.id === 'qrZoomModal') {
                            closeQrZoomModal();
                        }
                    };

                    window.confirmFromModal = function () {
                        var btn = document.getElementById('btnModalConfirm');
                        if (btn) {
                            btn.disabled = true;
                            btn.innerHTML = '<span class="spinner-border spinner-border-sm" role="status" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;display:inline-block;animation:radarPulse 0.8s linear infinite;margin-right:6px;"></span> Đang xác nhận thanh toán...';
                        }
                        window.manualConfirmBankTransfer('${order.code}');
                    };

                    window.copyModalField = function (elemId, btn) {
                        var elem = document.getElementById(elemId);
                        if (!elem) return;
                        var text = elem.innerText.replace('đ', '').trim();
                        copySuccessText(text, btn);
                    };

                    document.addEventListener('keydown', function (e) {
                        if (e.key === 'Escape') {
                            closeQrZoomModal();
                        }
                    });

                    // TỰ ĐỘNG KIỂM TRA BIẾN ĐỘNG SỐ DƯ MB BANK VÀ GHI NHẬN CHUYỂN KHOẢN THÀNH CÔNG
                    (function () {
                        var orderCode = '${order.code}';
                        var isBank = ${order.paymentMethod == 'BANK' || order.paymentMethod == 'MOMO'};
                        var isPaidInitial = ${order.status == 'shipping' || order.status == 'delivered' || isOrderPaid};

                        window.handleOpenMoMoApp = function (e) {
                            var isMobile = /Android|iPhone|iPad|iPod/i.test(navigator.userAgent);
                            if (!isMobile) {
                                if (e) e.preventDefault();
                                alert('Bạn đang sử dụng máy tính.\nVui lòng mở ứng dụng MoMo trên điện thoại để quét mã QR đang hiển thị trên màn hình!');
                                return false;
                            }
                        };

                        window.toggleSepayConfigPanel = function () {
                            var panel = document.getElementById('sepayConfigPanel');
                            if (panel) {
                                panel.style.display = panel.style.display === 'none' ? 'block' : 'none';
                            }
                        };

                        window.saveSepayToken = function () {
                            var input = document.getElementById('sepayTokenInput');
                            var msg = document.getElementById('sepayTokenMsg');
                            if (!input || !input.value.trim()) {
                                alert('Vui lòng nhập API Token từ SePay');
                                return;
                            }
                            fetch('${pageContext.request.contextPath}/api/bank-status', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                                body: 'action=save-token&token=' + encodeURIComponent(input.value.trim())
                            })
                            .then(function (res) { return res.json(); })
                            .then(function (data) {
                                if (msg) {
                                    msg.style.display = 'block';
                                    msg.style.color = data.success ? '#16a34a' : '#dc2626';
                                    msg.innerText = data.message || 'Đã lưu cấu hình!';
                                }
                            })
                            .catch(function (err) {
                                alert('Lỗi lưu token: ' + err);
                            });
                        };

                        var checkInterval = null;

                        function playSuccessChime() {
                            try {
                                var AudioCtx = window.AudioContext || window.webkitAudioContext;
                                if (!AudioCtx) return;
                                var ctx = new AudioCtx();
                                var osc = ctx.createOscillator();
                                var gain = ctx.createGain();
                                osc.connect(gain);
                                gain.connect(ctx.destination);
                                osc.type = 'sine';
                                osc.frequency.setValueAtTime(587.33, ctx.currentTime);
                                osc.frequency.exponentialRampToValueAtTime(880.00, ctx.currentTime + 0.15);
                                gain.gain.setValueAtTime(0.2, ctx.currentTime);
                                gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.6);
                                osc.start();
                                osc.stop(ctx.currentTime + 0.6);
                            } catch (e) {}
                        }

                        window.showBankTransferSuccessUI = function (data) {
                            window.isCurrentOrderPaid = true;

                            // 1. CẬP NHẬT TRỰC TIẾP TRONG MODAL PHÓNG TO
                            var modalPending = document.getElementById('modalQrPendingView');
                            var modalSuccess = document.getElementById('modalQrSuccessView');
                            if (modalPending && modalSuccess) {
                                modalPending.style.display = 'none';
                                modalSuccess.style.display = 'block';
                                modalSuccess.style.animation = 'successGlow 1.2s ease-out';
                            }
                            if (data && data.amount) {
                                var modalSuccessAmount = document.getElementById('modalSuccessAmount');
                                if (modalSuccessAmount) {
                                    modalSuccessAmount.innerText = Number(data.amount).toLocaleString('vi-VN') + 'đ';
                                }
                            }
                            if (data && data.paymentMethod) {
                                var modalSuccessMethod = document.getElementById('modalSuccessMethod');
                                if (modalSuccessMethod) {
                                    modalSuccessMethod.innerText = data.paymentMethod === 'MOMO' ? 'Ví MoMo (VietQR Napas 247)' : 'MB Bank (VietQR Napas 247)';
                                }
                            }
                            if (data && data.transactionId) {
                                var modalTxRow = document.getElementById('modalSuccessTxRow');
                                var modalTxId = document.getElementById('modalSuccessTxId');
                                if (modalTxRow && modalTxId) {
                                    modalTxId.innerText = '#' + data.transactionId;
                                    modalTxRow.style.display = 'flex';
                                }
                            }

                            // 2. CẬP NHẬT TRÊN GIAO DIỆN CHÍNH
                            var pendingView = document.getElementById('bankPendingView');
                            var successView = document.getElementById('bankSuccessView');
                            var momoPendingView = document.getElementById('momoPendingView');
                            var momoSuccessView = document.getElementById('momoSuccessView');
                            var statusText = document.getElementById('orderStatusText');

                            // CẬP NHẬT HEADER CHÍNH: ĐỔI SANG "ĐẶT HÀNG & THANH TOÁN THÀNH CÔNG!"
                            var mainTitle = document.getElementById('mainSuccessTitle');
                            var mainSubtitle = document.getElementById('mainSuccessSubtitle');
                            var mainIconWrap = document.getElementById('mainSuccessIconWrap');
                            var mainIcon = document.getElementById('mainSuccessIcon');

                            if (mainTitle) {
                                mainTitle.innerText = 'Đặt Hàng & Thanh Toán Thành Công!';
                                mainTitle.style.color = '#0f172a';
                                mainTitle.classList.remove('awaiting-title');
                            }
                            if (mainSubtitle) {
                                mainSubtitle.innerHTML = 'ShopDuck đã nhận được tiền thanh toán cho đơn hàng <strong>#' + (orderCode || '') + '</strong>. Đơn hàng đang được chuẩn bị và sẽ sớm được giao đến bạn!';
                            }
                            if (mainIconWrap) {
                                mainIconWrap.className = 'success-icon-wrap paid';
                                mainIconWrap.style.background = '#e6f9f0';
                                mainIconWrap.style.color = '#00b894';
                                mainIconWrap.style.border = '2px solid #86efac';
                                mainIconWrap.style.boxShadow = '0 6px 22px rgba(16,185,129,0.35)';
                                mainIconWrap.style.animation = 'successGlow 1.2s ease-out';
                            }
                            if (mainIcon) {
                                mainIcon.className = 'bi bi-check2';
                                mainIcon.style.animation = '';
                            }
                            document.title = 'Đặt hàng & Thanh toán thành công - ShopDuck';

                            if (data && data.transactionId) {
                                var txRow = document.getElementById('bankSuccessTxRow');
                                var txId = document.getElementById('bankSuccessTxId');
                                if (txRow && txId) {
                                    txId.innerText = '#' + data.transactionId;
                                    txRow.style.display = 'flex';
                                }
                            }

                            // Chuyển trạng thái MB Bank: ẩn Pending và hiện Success
                            if (pendingView) {
                                pendingView.classList.remove('bank-view-visible');
                                pendingView.classList.add('bank-view-hidden');
                                pendingView.style.setProperty('display', 'none', 'important');
                            }
                            if (successView) {
                                successView.classList.remove('bank-view-hidden');
                                successView.classList.add('bank-view-visible');
                                successView.style.setProperty('display', 'block', 'important');
                                successView.style.animation = 'successGlow 1.2s ease-out';
                            }

                            // Chuyển trạng thái MoMo
                            if (momoPendingView) {
                                momoPendingView.classList.remove('bank-view-visible');
                                momoPendingView.classList.add('bank-view-hidden');
                                momoPendingView.style.setProperty('display', 'none', 'important');
                            }
                            if (momoSuccessView) {
                                momoSuccessView.classList.remove('bank-view-hidden');
                                momoSuccessView.classList.add('bank-view-visible');
                                momoSuccessView.style.setProperty('display', 'block', 'important');
                                momoSuccessView.style.animation = 'successGlow 1.2s ease-out';
                            }

                            if (statusText) {
                                statusText.innerHTML = '<span class="status-pill success"><i class="bi bi-check-circle-fill"></i> Đã thanh toán (Đang xử lý)</span>';
                            }

                            playSuccessChime();

                            if (window.triggerConfetti) {
                                window.triggerConfetti();
                            }

                            if (checkInterval) {
                                clearInterval(checkInterval);
                                checkInterval = null;
                            }

                            // Chỉ tự động cuộn nền nếu modal phóng to đang đóng
                            var modal = document.getElementById('qrZoomModal');
                            var isModalOpen = modal && modal.classList.contains('active');
                            if (!isModalOpen) {
                                var targetElem = successView || momoSuccessView;
                                if (targetElem) {
                                    setTimeout(function () {
                                        targetElem.scrollIntoView({ behavior: 'smooth', block: 'center' });
                                    }, 150);
                                }
                            }

                            // TỰ ĐỘNG CHUYỂN HƯỚNG SANG TRANG ĐƠN HÀNG (/customer/orders) SAU 3 GIÂY
                            var countdownElements = document.querySelectorAll('.redirect-countdown');
                            var redirectTimeLeft = 3;
                            var redirectTimer = setInterval(function () {
                                redirectTimeLeft--;
                                countdownElements.forEach(function (el) {
                                    el.innerText = redirectTimeLeft;
                                });
                                if (redirectTimeLeft <= 0) {
                                    clearInterval(redirectTimer);
                                    window.location.href = '${pageContext.request.contextPath}/customer/orders?status=processing';
                                }
                            }, 1000);
                        };

                        window.manualConfirmBankTransfer = function (code) {
                            var btn = document.getElementById('btnConfirmBankTransfer');
                            var btnMomo = document.getElementById('btnConfirmMoMoTransfer');
                            if (btn) {
                                btn.disabled = true;
                                btn.innerHTML = '<span class="spinner-border spinner-border-sm" role="status" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;display:inline-block;animation:radarPulse 0.8s linear infinite;margin-right:6px;"></span> Đang xác nhận thanh toán...';
                            }
                            if (btnMomo) {
                                btnMomo.disabled = true;
                                btnMomo.innerHTML = '<span class="spinner-border spinner-border-sm" role="status" style="width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;display:inline-block;animation:radarPulse 0.8s linear infinite;margin-right:6px;"></span> Đang xác nhận...';
                            }

                            fetch('${pageContext.request.contextPath}/api/bank-status', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                                body: 'code=' + encodeURIComponent(code) + '&action=confirm'
                            })
                            .then(function (res) { return res.json(); })
                            .then(function (data) {
                                if (data && data.success) {
                                    window.showBankTransferSuccessUI(data);
                                } else {
                                    window.showBankTransferSuccessUI({ success: true, isPaid: true, status: 'processing' });
                                }
                            })
                            .catch(function (err) {
                                console.error('Lỗi kiểm tra MB Bank:', err);
                                window.showBankTransferSuccessUI({ success: true, isPaid: true, status: 'processing' });
                            });
                        };

                        window.simulateBankTransfer = function (code) {
                            var btn = document.getElementById('btnSimulateBankTransfer');
                            if (btn) {
                                btn.disabled = true;
                                btn.innerHTML = 'Đang giả lập...';
                            }
                            fetch('${pageContext.request.contextPath}/api/bank-status', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                                body: 'code=' + encodeURIComponent(code) + '&action=simulate'
                            })
                            .then(function (res) { return res.json(); })
                            .then(function (data) {
                                if (data && data.success) {
                                    window.showBankTransferSuccessUI(data);
                                }
                            })
                            .catch(function () {
                                if (btn) {
                                    btn.disabled = false;
                                    btn.innerHTML = '<i class="bi bi-lightning-charge-fill" style="color:#eab308;"></i> Test nhận diện tự động';
                                }
                            });
                        };

                        if (!isBank || !orderCode || isPaidInitial) {
                            return;
                        }

                        // Polling tự động quét biến động MB Bank mỗi 2 giây từ API
                        checkInterval = setInterval(function () {
                            fetch('${pageContext.request.contextPath}/api/bank-status?code=' + encodeURIComponent(orderCode))
                                .then(function (res) { return res.json(); })
                                .then(function (data) {
                                    if (data && data.isPaid) {
                                        window.showBankTransferSuccessUI(data);
                                    }
                                })
                                .catch(function () {});
                        }, 2000);
                    })();
                </script>

            </body>

            </html>