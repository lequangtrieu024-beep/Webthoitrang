<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String currentAdminRole = (String) session.getAttribute("adminRole");
    if (currentAdminRole == null) {
        currentAdminRole = "";
    }
    boolean isSuperAdmin = "admin".equalsIgnoreCase(currentAdminRole);
    boolean isWarehouse = "warehouse".equalsIgnoreCase(currentAdminRole);
    boolean isSales = "sales".equalsIgnoreCase(currentAdminRole);

    String active = request.getParameter("active");
    if (active == null) active = "";
%>
<aside class="admin-sidebar" id="adminSidebar">
    <a href="${pageContext.request.contextPath}/admin/index" class="sidebar-logo" title="ShopDuck Admin">
        <img src="${pageContext.request.contextPath}/images/logo/shopduck-icon.svg" alt="ShopDuck" style="width: 34px; height: 34px; border-radius: 9px; flex-shrink: 0; box-shadow: 0 2px 8px rgba(217, 119, 6, 0.2);">
        <span>SHOPDUCK</span>
    </a>

    <div style="padding: 10px 18px 14px; border-bottom: 1px solid var(--border, #e2e8f0); margin-bottom: 8px;">
        <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 0.8px; color: var(--text-muted, #64748b); font-weight: 600;">Vai trò hiện tại</div>
        <div style="display: flex; align-items: center; gap: 6px; margin-top: 4px;">
            <% if (isSuperAdmin) { %>
                <span style="display: inline-flex; align-items: center; gap: 4px; background: #fef3c7; color: #b45309; font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; border: 1px solid #fde68a;">
                    <i class="bi bi-shield-lock-fill"></i> Quản trị viên
                </span>
            <% } else if (isWarehouse) { %>
                <span style="display: inline-flex; align-items: center; gap: 4px; background: #eff6ff; color: #1d4ed8; font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; border: 1px solid #bfdbfe;">
                    <i class="bi bi-boxes"></i> Nhân viên kho
                </span>
            <% } else if (isSales) { %>
                <span style="display: inline-flex; align-items: center; gap: 4px; background: #ecfdf5; color: #047857; font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; border: 1px solid #a7f3d0;">
                    <i class="bi bi-headset"></i> Nhân viên bán hàng
                </span>
            <% } %>
        </div>
    </div>

    <nav class="sidebar-menu">
        <% if (isSuperAdmin) { %>
        <!-- TỔNG QUAN (Chỉ Admin) -->
        <a href="${pageContext.request.contextPath}/admin/index" class="<%= "index".equals(active) ? "active" : "" %>">
            <i class="bi bi-grid"></i>
            <span>Tổng quan</span>
        </a>
        <% } %>

        <% if (isSuperAdmin || isWarehouse || isSales) { %>
        <!-- SẢN PHẨM (Admin, Kho, Bán hàng đều xem được) -->
        <a href="${pageContext.request.contextPath}/admin/products" class="<%= "products".equals(active) ? "active" : "" %>">
            <i class="bi bi-box-seam"></i>
            <span>Sản phẩm</span>
        </a>
        <% } %>

        <% if (isSuperAdmin || isWarehouse) { %>
        <!-- QUẢN LÝ KHO (Chỉ Admin & Nhân viên kho) -->
        <a href="${pageContext.request.contextPath}/admin/inventory" class="<%= "inventory".equals(active) ? "active" : "" %>">
            <i class="bi bi-boxes"></i>
            <span>Quản lý kho</span>
        </a>

        <!-- DANH MỤC (Chỉ Admin & Nhân viên kho) -->
        <a href="${pageContext.request.contextPath}/admin/categories" class="<%= "categories".equals(active) ? "active" : "" %>">
            <i class="bi bi-tags"></i>
            <span>Danh mục</span>
        </a>

        <!-- NHÀ CUNG CẤP (Chỉ Admin & Nhân viên kho) -->
        <a href="${pageContext.request.contextPath}/admin/suppliers" class="<%= "suppliers".equals(active) ? "active" : "" %>">
            <i class="bi bi-truck"></i>
            <span>Nhà cung cấp</span>
        </a>
        <% } %>

        <% if (isSuperAdmin || isSales) { %>
        <!-- ĐƠN HÀNG (Chỉ Admin & Nhân viên bán hàng) -->
        <a href="${pageContext.request.contextPath}/admin/orders" class="<%= "orders".equals(active) ? "active" : "" %>">
            <i class="bi bi-bag-check"></i>
            <span>Đơn hàng</span>
        </a>

        <!-- KHÁCH HÀNG (Chỉ Admin & Nhân viên bán hàng) -->
        <a href="${pageContext.request.contextPath}/admin/customers" class="<%= "customers".equals(active) ? "active" : "" %>">
            <i class="bi bi-people"></i>
            <span>Khách hàng</span>
        </a>

        <!-- TIN NHẮN & PHẢN HỒI (Chỉ Admin & Nhân viên bán hàng) -->
        <a href="${pageContext.request.contextPath}/admin/messages" class="<%= "messages".equals(active) ? "active" : "" %>">
            <i class="bi bi-chat-left-text-fill"></i>
            <span>Tin nhắn & Phản hồi</span>
        </a>

        <!-- ĐÁNH GIÁ SẢN PHẨM (Chỉ Admin & Nhân viên bán hàng) -->
        <a href="${pageContext.request.contextPath}/admin/reviews" class="<%= "reviews".equals(active) ? "active" : "" %>">
            <i class="bi bi-star-half"></i>
            <span>Đánh giá sản phẩm</span>
        </a>
        <% } %>

        <% if (isSuperAdmin) { %>
        <!-- QUẢN LÝ NHÂN SỰ & PHÂN QUYỀN (Chỉ Admin) -->
        <a href="${pageContext.request.contextPath}/admin/employees" class="<%= "employees".equals(active) ? "active" : "" %>">
            <i class="bi bi-person-badge-fill"></i>
            <span>Quản lý nhân sự</span>
        </a>

        <!-- MÃ GIẢM GIÁ (Chỉ Admin) -->
        <a href="${pageContext.request.contextPath}/admin/coupons" class="<%= "coupons".equals(active) ? "active" : "" %>">
            <i class="bi bi-ticket-perforated"></i>
            <span>Mã giảm giá</span>
        </a>

        <!-- THỐNG KÊ DOANH THU (Chỉ Admin) -->
        <a href="${pageContext.request.contextPath}/admin/statistics" class="<%= "statistics".equals(active) ? "active" : "" %>">
            <i class="bi bi-bar-chart"></i>
            <span>Thống kê</span>
        </a>

        <!-- TÀI KHOẢN NHẬN TIỀN (Chỉ Admin) -->
        <a href="${pageContext.request.contextPath}/admin/bank-accounts" class="<%= "bank-accounts".equals(active) ? "active" : "" %>">
            <i class="bi bi-bank"></i>
            <span>Tài khoản nhận tiền</span>
        </a>
        <% } %>
    </nav>

    <div class="sidebar-bottom">
        <a href="${pageContext.request.contextPath}/" title="Về trang bán hàng">
            <i class="bi bi-house"></i>
            <span>Về trang ShopDuck</span>
        </a>
        <form action="${pageContext.request.contextPath}/admin/logout" method="post" style="margin:0;">
            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
            <button type="submit" class="sidebar-logout" title="Đăng xuất khỏi hệ thống" style="width:100%;background:none;border:none;text-align:left;cursor:pointer;">
                <i class="bi bi-box-arrow-right"></i>
                <span>Đăng xuất</span>
            </button>
        </form>
    </div>
</aside>

<!-- REALTIME NOTIFICATIONS SCRIPT CHO TẤT CẢ TRANG QUẢN TRỊ (ADMIN & NHÂN VIÊN) -->
<script>window.APP_CONTEXT_PATH = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/js/csrf.js"></script>
<script src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>
