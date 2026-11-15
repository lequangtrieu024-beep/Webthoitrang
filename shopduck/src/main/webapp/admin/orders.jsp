<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

                <!DOCTYPE html>
                <html lang="vi">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">

                    <title>Quản lý đơn hàng - ShopDuck Admin</title>

                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

                    <!-- CSS Admin -->
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">
                    <!-- Invoice Export CSS -->
                    <link rel="stylesheet"
                        href="${pageContext.request.contextPath}/css/invoice-export.css?v=<%= System.currentTimeMillis() %>">

                    <style>
                        .order-pay-filter-bar {
                            margin-top: 14px;
                            margin-bottom: 20px;
                            padding: 10px 18px;
                            background: #ffffff;
                            border: 1px solid var(--border, #e2e8f0);
                            border-radius: 12px;
                            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.05);
                            display: flex;
                            align-items: center;
                            justify-content: space-between;
                            flex-wrap: wrap;
                            gap: 12px;
                        }

                        .order-pay-btns {
                            display: flex;
                            align-items: center;
                            flex-wrap: wrap;
                            gap: 8px;
                        }

                        .order-pay-label {
                            font-size: 13px;
                            font-weight: 700;
                            color: #d97706;
                            display: inline-flex;
                            align-items: center;
                            gap: 6px;
                            text-transform: uppercase;
                            letter-spacing: 0.5px;
                            margin-right: 4px;
                        }

                        .order-pay-btn {
                            display: inline-flex;
                            align-items: center;
                            gap: 6px;
                            padding: 7px 15px;
                            border-radius: 8px;
                            font-size: 13px;
                            font-weight: 600;
                            color: #475569;
                            background: #f8fafc;
                            border: 1px solid #cbd5e1;
                            cursor: pointer;
                            transition: all 0.2s ease;
                        }

                        .order-pay-btn:hover {
                            color: #0f172a;
                            background: #f1f5f9;
                            border-color: #94a3b8;
                            transform: translateY(-1px);
                        }

                        .order-pay-btn.active {
                            color: #ffffff !important;
                            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%) !important;
                            border-color: #d97706 !important;
                            font-weight: 700;
                            box-shadow: 0 2px 10px rgba(217, 119, 6, 0.25);
                        }
                    </style>

                </head>

                <body data-context-path="${pageContext.request.contextPath}">

                    <div class="admin-wrapper">

                        <!-- ================= SIDEBAR (RBAC) ================= -->
                        <jsp:include page="/admin/includes/sidebar.jsp">
                            <jsp:param name="active" value="orders" />
                        </jsp:include>


                        <!-- ================= MAIN ================= -->
                        <main class="admin-main">

                            <!-- HEADER -->
                            <header class="admin-header">

                                <div class="header-left">

                                    <button type="button" class="sidebar-toggle" id="sidebarToggle">
                                        <i class="bi bi-list"></i>
                                    </button>

                                    <div class="admin-search">
                                        <i class="bi bi-search"></i>

                                        <input type="text" id="orderSearch" placeholder="Tìm mã đơn, khách hàng...">
                                    </div>

                                </div>


                                <div class="header-right">

                                    <div class="notification-wrapper">

                                        <button type="button" class="notification-button" id="notificationButton">

                                            <i class="bi bi-bell"></i>

                                            <span class="notification-badge">
                                                3
                                            </span>

                                        </button>


                                        <div class="notification-menu" id="notificationMenu">

                                            <div class="notification-title">
                                                <h4>Thông báo</h4>
                                                <span>3 mới</span>
                                            </div>


                                            <div class="notification-item">

                                                <div class="notification-icon">
                                                    <i class="bi bi-bag-check"></i>
                                                </div>

                                                <div class="notification-content">
                                                    <strong>Có đơn hàng mới</strong>
                                                    <span>Đơn hàng mới vừa được tạo</span>
                                                </div>

                                            </div>


                                            <div class="notification-item">

                                                <div class="notification-icon">
                                                    <i class="bi bi-truck"></i>
                                                </div>

                                                <div class="notification-content">
                                                    <strong>Đơn hàng đang giao</strong>
                                                    <span>Đơn hàng đang được vận chuyển</span>
                                                </div>

                                            </div>

                                        </div>

                                    </div>


                                    <div class="admin-profile">
                                        <div class="admin-avatar">
                                            <%= session.getAttribute("adminFullName") !=null ?
                                                session.getAttribute("adminFullName").toString().substring(0,
                                                1).toUpperCase() : "A" %>
                                        </div>
                                        <div class="admin-info">
                                            <strong>
                                                <%= session.getAttribute("adminFullName") !=null ?
                                                    session.getAttribute("adminFullName") : "Admin" %>
                                            </strong>
                                            <span>
                                                <%= session.getAttribute("adminRoleTitle") !=null ?
                                                    session.getAttribute("adminRoleTitle") : "Quản trị viên" %>
                                            </span>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn"
                                        title="Đăng xuất khỏi hệ thống">
                                        <i class="bi bi-box-arrow-right"></i>
                                        <span>Đăng xuất</span>
                                    </a>

                                </div>

                            </header>


                            <!-- ================= CONTENT ================= -->
                            <section class="admin-content">

                                <!-- PAGE HEADER -->
                                <div class="page-header">

                                    <div>
                                        <p class="page-subtitle">
                                            SHOPDUCK ADMIN
                                        </p>

                                        <h1>
                                            Quản lý đơn hàng
                                        </h1>

                                        <span>
                                            Theo dõi đơn hàng và xem chi tiết sản phẩm trong từng đơn hàng.
                                        </span>
                                    </div>

                                </div>

                                <% if ("access_denied".equals(request.getParameter("error"))) { %>
                                    <div
                                        style="background: #fef2f2; border: 1px solid #f87171; border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; color: #991b1b; display: flex; align-items: center; gap: 10px;">
                                        <i class="bi bi-shield-exclamation" style="font-size: 20px;"></i>
                                        <div>
                                            <strong>Không có quyền truy cập:</strong> Tài khoản của bạn là <b>Nhân viên
                                                bán hàng</b>, chỉ được thao tác tại khu vực <b>Đơn hàng, Khách hàng, Tin
                                                nhắn & Đánh giá sản phẩm</b>.
                                        </div>
                                    </div>
                                    <% } %>


                                        <!-- ================= STATISTICS ================= -->
                                        <div class="order-statistics">

                                            <div class="order-stat-card">

                                                <div class="order-stat-icon blue">
                                                    <i class="bi bi-receipt"></i>
                                                </div>

                                                <div>
                                                    <span>Tổng đơn hàng</span>
                                                    <h3 id="totalOrders">${totalOrders}</h3>
                                                </div>

                                            </div>


                                            <div class="order-stat-card">

                                                <div class="order-stat-icon orange">
                                                    <i class="bi bi-hourglass-split"></i>
                                                </div>

                                                <div>
                                                    <span>Chờ xác nhận</span>
                                                    <h3 id="pendingOrders">${pendingOrders}</h3>
                                                </div>

                                            </div>


                                            <div class="order-stat-card">

                                                <div class="order-stat-icon cyan"
                                                    style="background:#e0f2fe; color:#0284c7;">
                                                    <i class="bi bi-box-seam"></i>
                                                </div>

                                                <div>
                                                    <span>Chờ lấy hàng</span>
                                                    <h3 id="processingOrders">${processingOrders}</h3>
                                                </div>

                                            </div>


                                            <div class="order-stat-card">

                                                <div class="order-stat-icon purple">
                                                    <i class="bi bi-truck"></i>
                                                </div>

                                                <div>
                                                    <span>Chờ giao hàng</span>
                                                    <h3 id="shippingOrders">${shippingOrders}</h3>
                                                </div>

                                            </div>


                                            <div class="order-stat-card">

                                                <div class="order-stat-icon green">
                                                    <i class="bi bi-star-fill"></i>
                                                </div>

                                                <div>
                                                    <span>Đã giao / Đánh giá</span>
                                                    <h3 id="completedOrders">${completedOrders}</h3>
                                                </div>

                                            </div>

                                        </div>


                                        <!-- ================= FILTER ================= -->
                                        <div class="order-filter">

                                            <div class="filter-left">

                                                <button type="button" class="order-filter-btn active" data-status="all">
                                                    Tất cả
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="pending">
                                                    Chờ xác nhận
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="processing">
                                                    Chờ lấy hàng
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="shipping">
                                                    Chờ giao hàng
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="completed">
                                                    Hoàn thành
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="returning">
                                                    Chờ hoàn về
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="returned">
                                                    Đã hoàn đơn
                                                </button>

                                                <button type="button" class="order-filter-btn" data-status="cancelled">
                                                    Đã hủy
                                                </button>

                                            </div>


                                            <div class="filter-right"
                                                style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">



                                                <select id="orderSort">

                                                    <option value="newest">
                                                        Mới nhất
                                                    </option>

                                                    <option value="oldest">
                                                        Cũ nhất
                                                    </option>

                                                    <option value="highest">
                                                        Giá trị cao nhất
                                                    </option>

                                                    <option value="lowest">
                                                        Giá trị thấp nhất
                                                    </option>

                                                </select>

                                            </div>

                                        </div>



                                        <!-- ================= BỘ LỌC PHƯƠNG THỨC THANH TOÁN ================= -->
                                        <div class="order-pay-filter-bar">
                                            <div class="order-pay-btns">
                                                <span class="order-pay-label">
                                                    <i class="bi bi-credit-card-2-front-fill"></i> Lọc thanh toán:
                                                </span>
                                                <button type="button" class="order-pay-btn active" data-payment="all">
                                                    Tất cả phương thức
                                                </button>
                                                <button type="button" class="order-pay-btn" data-payment="COD">
                                                    <i class="bi bi-cash-stack"></i> Tiền mặt (COD)
                                                </button>
                                                <button type="button" class="order-pay-btn" data-payment="BANK">
                                                    <i class="bi bi-bank"></i> Chuyển khoản (VietQR)
                                                </button>
                                                <button type="button" class="order-pay-btn" data-payment="MOMO">
                                                    <i class="bi bi-wallet2"></i> Ví MoMo
                                                </button>
                                                <button type="button" class="order-pay-btn" data-payment="ZALOPAY">
                                                    <i class="bi bi-wallet"></i> ZaloPay
                                                </button>
                                                <button type="button" class="order-pay-btn" data-payment="VNPAY">
                                                    <i class="bi bi-qr-code"></i> VNPAY
                                                </button>
                                            </div>
                                            <div style="font-size: 13px; color: #94a3b8;">
                                                Đang hiển thị: <b id="displayedOrderCount"
                                                    style="color: #f8fafc;">${orders.size()}</b> đơn hàng
                                            </div>
                                        </div>

                                        <!-- ================= ORDERS TABLE ================= -->
                                        <div class="table-wrapper">

                                            <table class="order-table" id="orderTable">

                                                <thead>

                                                    <tr>
                                                        <th>Mã đơn</th>
                                                        <th>Khách hàng</th>
                                                        <th>Ngày đặt</th>
                                                        <th>Tổng tiền</th>
                                                        <th>Thanh toán</th>
                                                        <th>Trạng thái</th>
                                                        <th>Thao tác</th>
                                                    </tr>

                                                </thead>


                                                <tbody>

                                                    <c:forEach var="order" items="${orders}">

                                                        <c:choose>
                                                            <c:when test="${order.status == 'pending'}">
                                                                <c:set var="statusLabel" value="Chờ xác nhận" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'processing'}">
                                                                <c:set var="statusLabel" value="Chờ lấy hàng" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'shipping'}">
                                                                <c:set var="statusLabel" value="Chờ giao hàng" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'completed'}">
                                                                <c:set var="statusLabel"
                                                                    value="Hoàn thành (Đã giao / Đánh giá)" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'returning'}">
                                                                <c:set var="statusLabel" value="Chờ đơn hoàn về" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'returned'}">
                                                                <c:set var="statusLabel"
                                                                    value="Đã hoàn đơn (Trả hàng)" />
                                                            </c:when>
                                                            <c:when test="${order.status == 'cancelled'}">
                                                                <c:set var="statusLabel" value="Đã hủy" />
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:set var="statusLabel" value="${order.status}" />
                                                            </c:otherwise>
                                                        </c:choose>

                                                        <c:set var="nameParts"
                                                            value="${fn:split(order.customerName, ' ')}" />
                                                        <c:set var="displayOrderCode"
                                                            value="${not empty order.code ? (fn:startsWith(order.code, '#') ? order.code : ('#'.concat(order.code))) : ('#'.concat(order.id))}" />

                                                        <tr data-status="${order.status}"
                                                            data-payment="${not empty order.paymentMethod ? order.paymentMethod : 'COD'}"
                                                            data-search="${displayOrderCode} ${order.code} ${order.id} ${order.customerName} ${order.customerEmail}">

                                                            <td>
                                                                <strong
                                                                    style="color: #b45309; font-weight: 700; font-family: monospace; font-size: 13.5px;">
                                                                    <c:out value="${displayOrderCode}" />
                                                                </strong>
                                                            </td>

                                                            <td>
                                                                <div class="customer-cell">
                                                                    <div class="customer-avatar">
                                                                        ${fn:substring(nameParts[0],0,1)}${fn:substring(nameParts[fn:length(nameParts)-1],0,1)}
                                                                    </div>
                                                                    <div>
                                                                        <strong>${order.customerName}</strong>
                                                                        <span>${order.customerEmail}</span>
                                                                    </div>
                                                                </div>
                                                            </td>

                                                            <td>
                                                                <fmt:formatDate value="${order.createdAt}"
                                                                    pattern="dd/MM/yyyy" />
                                                            </td>

                                                            <td class="order-price">
                                                                <fmt:formatNumber value="${order.totalAmount}"
                                                                    pattern="#,##0" />đ
                                                            </td>

                                                            <td>
                                                                <span
                                                                    class="payment-method ${order.paymentMethod != 'COD' ? 'online' : ''}">
                                                                    <c:choose>
                                                                        <c:when test="${order.paymentMethod == 'BANK'}">
                                                                            VietQR
                                                                        </c:when>
                                                                        <c:when test="${order.paymentMethod == 'MOMO'}">
                                                                            MoMo
                                                                        </c:when>
                                                                        <c:when
                                                                            test="${order.paymentMethod == 'ZALOPAY'}">
                                                                            ZaloPay</c:when>
                                                                        <c:when
                                                                            test="${order.paymentMethod == 'VNPAY'}">
                                                                            VNPAY
                                                                        </c:when>
                                                                        <c:otherwise>${not empty order.paymentMethod ?
                                                                            order.paymentMethod : 'COD'}</c:otherwise>
                                                                    </c:choose>
                                                                </span>
                                                            </td>

                                                            <td>
                                                                <span
                                                                    class="order-status ${order.status}">${statusLabel}</span>
                                                                <c:if
                                                                    test="${order.status == 'cancelled' && order.paymentMethod != 'COD'}">
                                                                    <div style="margin-top: 4px;">
                                                                        <span
                                                                            style="display:inline-flex; align-items:center; gap:4px; font-size:11px; font-weight:800; color:#b91c1c; background:#fee2e2; border:1px solid #fecaca; padding:2px 7px; border-radius:4px;"
                                                                            title="Khách hủy đơn đã thanh toán qua QR/Chuyển khoản - Cần hoàn tiền lại cho khách">
                                                                            <i
                                                                                class="bi bi-exclamation-triangle-fill"></i>
                                                                            CẦN HOÀN TIỀN
                                                                        </span>
                                                                    </div>
                                                                </c:if>
                                                            </td>

                                                            <td>
                                                                <div class="action-buttons">
                                                                    <button type="button" class="btn-view view-order"
                                                                        data-id="${order.id}"
                                                                        data-code="${displayOrderCode}"
                                                                        data-customer="${order.customerName}"
                                                                        data-email="${order.customerEmail}"
                                                                        data-phone="${order.customerPhone}"
                                                                        data-address="${order.shippingAddress}"
                                                                        data-payment="${order.paymentMethod}"
                                                                        data-date="<fmt:formatDate value='${order.createdAt}' pattern='dd/MM/yyyy HH:mm' />"
                                                                        data-total="<fmt:formatNumber value='${order.totalAmount}' pattern='#,##0'/>đ"
                                                                        data-raw-total="${order.totalAmount}"
                                                                        data-discount="<fmt:formatNumber value='${order.discountAmount}' pattern='#,##0'/>đ"
                                                                        data-status="${statusLabel}"
                                                                        data-status-value="${order.status}"
                                                                        data-return-bank="${order.returnBank}"
                                                                        data-return-acc="${order.returnAccountNumber}"
                                                                        data-return-name="${order.returnAccountName}"
                                                                        data-return-reason="${order.returnReason}"
                                                                        title="Xem chi tiết đơn hàng">
                                                                        <i class="bi bi-eye"></i>
                                                                    </button>
                                                                    <button type="button"
                                                                        class="btn-export-quick export-order-img"
                                                                        data-id="${order.id}"
                                                                        data-code="${displayOrderCode}"
                                                                        data-customer="${order.customerName}"
                                                                        data-email="${order.customerEmail}"
                                                                        data-phone="${order.customerPhone}"
                                                                        data-address="${order.shippingAddress}"
                                                                        data-payment="${order.paymentMethod}"
                                                                        data-date="<fmt:formatDate value='${order.createdAt}' pattern='dd/MM/yyyy HH:mm' />"
                                                                        data-total="<fmt:formatNumber value='${order.totalAmount}' pattern='#,##0'/>đ"
                                                                        data-raw-total="${order.totalAmount}"
                                                                        data-discount="<fmt:formatNumber value='${order.discountAmount}' pattern='#,##0'/>đ"
                                                                        data-status="${statusLabel}"
                                                                        data-status-value="${order.status}"
                                                                        title="Xuất nhanh hóa đơn ra ảnh (PNG)">
                                                                        <i class="bi bi-file-earmark-image"></i>
                                                                    </button>
                                                                    <button type="button"
                                                                        class="btn-action-delete delete-order-btn"
                                                                        data-id="${order.id}"
                                                                        data-code="${displayOrderCode}"
                                                                        style="width:34px; height:34px; border-radius:8px; border:1px solid #fee2e2; background:#fef2f2; color:#ef4444; display:inline-flex; align-items:center; justify-content:center; cursor:pointer; transition:all 0.2s;"
                                                                        title="Xóa đơn hàng này"
                                                                        onmouseover="this.style.background='#ef4444';this.style.color='#fff';"
                                                                        onmouseout="this.style.background='#fef2f2';this.style.color='#ef4444';">
                                                                        <i class="bi bi-trash3"></i>
                                                                    </button>
                                                                </div>
                                                            </td>

                                                        </tr>

                                                    </c:forEach>

                                                </tbody>

                                            </table>

                                        </div>


                                        <!-- ================= NO RESULT ================= -->
                                        <div class="no-result" id="noOrderResult" style="display: none;">

                                            <i class="bi bi-search"></i>

                                            <h3>
                                                Không tìm thấy đơn hàng
                                            </h3>

                                            <p>
                                                Hãy thử tìm kiếm với từ khóa khác.
                                            </p>

                                        </div>


                                        <!-- ================= PAGINATION ================= -->
                                        <div class="pagination">

                                            <button type="button" id="prevPageBtn">
                                                <i class="bi bi-chevron-left"></i>
                                            </button>

                                            <div class="pagination-numbers" id="paginationNumbers">
                                                <!-- JS sẽ render các nút số trang ở đây -->
                                            </div>

                                            <button type="button" id="nextPageBtn">
                                                <i class="bi bi-chevron-right"></i>
                                            </button>

                                        </div>

                            </section>

                        </main>

                    </div>


                    <!-- ================================================= -->
                    <!-- MODAL CHI TIẾT ĐƠN HÀNG + ORDER_DETAILS -->
                    <!-- ================================================= -->

                    <div class="admin-modal" id="orderModal" style="display: none;">

                        <div class="modal-content order-modal-content">

                            <!-- MODAL HEADER -->
                            <div class="modal-header">

                                <div>

                                    <p class="page-subtitle">
                                        CHI TIẾT ĐƠN HÀNG
                                    </p>

                                    <h2 id="modalOrderId">
                                        #1
                                    </h2>

                                </div>

                                <button type="button" id="closeOrderModal">
                                    <i class="bi bi-x-lg"></i>
                                </button>

                            </div>


                            <!-- ORDER INFO -->
                            <div class="order-detail-grid">

                                <!-- CUSTOMER -->
                                <div class="order-detail-box">

                                    <h4>
                                        Thông tin khách hàng
                                    </h4>

                                    <p>
                                        <strong id="modalCustomer">
                                            Nguyễn Văn An
                                        </strong>
                                    </p>

                                    <p id="modalEmail">
                                        an@gmail.com
                                    </p>

                                    <p id="modalPhone">
                                        0901 234 567
                                    </p>

                                </div>


                                <!-- PAYMENT -->
                                <div class="order-detail-box">

                                    <h4>
                                        Thông tin thanh toán
                                    </h4>

                                    <p>
                                        Phương thức:
                                        <strong id="modalPayment">
                                            COD
                                        </strong>
                                    </p>

                                    <p>
                                        Trạng thái:
                                        <select id="modalStatusSelect">
                                            <option value="pending">Chờ xác nhận</option>
                                            <option value="processing">Chờ lấy hàng</option>
                                            <option value="shipping">Chờ giao hàng</option>
                                            <option value="completed">Hoàn thành (Đã giao / Đánh giá)</option>
                                            <option value="returning">Chờ đơn hoàn về</option>
                                            <option value="returned">Đã hoàn đơn (Trả hàng)</option>
                                            <option value="cancelled">Đã hủy</option>
                                        </select>
                                    </p>

                                    <p>
                                        Tổng tiền:
                                        <strong id="modalTotal">
                                            548.000đ
                                        </strong>
                                    </p>

                                </div>

                                <!-- REFUND INFO (IF REQUESTED) -->
                                <div class="order-detail-box" id="modalRefundBox"
                                    style="display:none; border-left: 4px solid #f59e0b; background: #fffbeb;">
                                    <h4 style="color:#b45309;">
                                        <i class="bi bi-arrow-return-left"></i> Thông tin tài khoản hoàn tiền
                                    </h4>
                                    <p>Ngân hàng nhận: <strong id="modalRefundBank" style="color:#1e40af;">-</strong>
                                    </p>
                                    <p>Số tài khoản: <strong id="modalRefundAcc"
                                            style="color:#1e40af; font-family:monospace; font-size:15px;">-</strong></p>
                                    <p>Chủ tài khoản: <strong id="modalRefundName">-</strong></p>
                                    <p>Lý do hoàn: <span id="modalRefundReason"
                                            style="font-style:italic; color:#4b5563;">-</span></p>
                                </div>

                            </div>


                            <!-- ================================================= -->
                            <!-- ORDER_DETAILS TABLE -->
                            <!-- ================================================= -->

                            <div class="order-products-list">

                                <h4>
                                    Chi tiết sản phẩm trong đơn hàng
                                </h4>


                                <div class="table-wrapper">

                                    <table class="order-table" id="detailTable">

                                        <thead>

                                            <tr>
                                                <th>STT</th>
                                                <th>Mã đơn</th>
                                                <th>Sản phẩm</th>
                                                <th>Số lượng</th>
                                                <th>Đơn giá</th>
                                                <th>Thành tiền</th>
                                            </tr>

                                        </thead>


                                        <tbody id="orderDetailBody">

                                            <!-- JavaScript sẽ hiển thị order_details ở đây -->

                                        </tbody>

                                    </table>

                                </div>

                            </div>


                            <!-- MODAL ACTION -->
                            <div class="modal-actions"
                                style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;">

                                <!-- CÁC THAO TÁC XUẤT HÓA ĐƠN / ẢNH -->
                                <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                                    <button type="button" class="btn-action-invoice btn-export-png"
                                        id="exportOrderImgBtn" title="Tải xuống hóa đơn dạng ảnh PNG sắc nét">
                                        <i class="bi bi-file-earmark-image-fill"></i> Xuất ảnh hóa đơn (PNG)
                                    </button>
                                    <button type="button" class="btn-action-invoice btn-copy-png" id="copyOrderImgBtn"
                                        title="Sao chép ảnh hóa đơn để dán vào Zalo / Messenger">
                                        <i class="bi bi-clipboard2-check"></i> Sao chép ảnh
                                    </button>
                                    <button type="button" class="btn-action-invoice btn-print" id="printOrderBtn"
                                        title="Mở bản in hóa đơn hoặc lưu PDF">
                                        <i class="bi bi-printer"></i> In hóa đơn
                                    </button>
                                </div>

                                <!-- CẬP NHẬT TRẠNG THÁI & ĐÓNG -->
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <button type="button" class="btn-save" id="saveOrderStatusBtn">
                                        Cập nhật trạng thái
                                    </button>
                                    <button type="button" class="btn-cancel" id="closeOrderModalBottom">
                                        Đóng
                                    </button>
                                </div>

                            </div>

                        </div>

                    </div>


                    <script
                        src="${pageContext.request.contextPath}/js/html2canvas.min.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script
                        src="${pageContext.request.contextPath}/js/invoice-export.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script
                        src="${pageContext.request.contextPath}/js/orders.js?v=<%= System.currentTimeMillis() %>"></script>
                    <script
                        src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>

                </body>

                </html>