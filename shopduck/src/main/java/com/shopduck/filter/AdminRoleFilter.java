package com.shopduck.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Filter kiểm soát phân quyền (RBAC) cho khu vực Quản trị:
 * - admin: Toàn quyền truy cập tất cả các mục.
 * - warehouse (Nhân viên kho): Chỉ truy cập Quản lý kho, Sản phẩm, Danh mục.
 * - sales (Nhân viên bán hàng): Chỉ truy cập Đơn hàng, Khách hàng, Tin nhắn tư vấn, Xem sản phẩm.
 */
@WebFilter(filterName = "AdminRoleFilter", urlPatterns = {"/admin/*"})
public class AdminRoleFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = uri.substring(contextPath.length());

        // 1. Ngoại lệ: Cho phép truy cập trang đăng nhập, đăng xuất và tài nguyên tĩnh
        if (path.equals("/admin/login") || path.equals("/admin/admin-login.jsp")
                || path.equals("/admin/logout")
                || path.startsWith("/admin/css/")
                || path.startsWith("/admin/js/")
                || path.startsWith("/admin/images/")
                || path.startsWith("/admin/uploads/")) {
            chain.doFilter(req, res);
            return;
        }

        // 2. Kiểm tra phiên đăng nhập quản trị
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect(contextPath + "/admin/login");
            return;
        }

        // Tự động đồng bộ tên admin và thông tin từ DB để tránh lỗi session font/mojibake
        Integer adminId = (Integer) session.getAttribute("adminId");
        if (adminId != null) {
            String currentName = (String) session.getAttribute("adminFullName");
            if (currentName == null || currentName.contains("?") || currentName.contains("¶") || currentName.contains("Ã") || session.getAttribute("adminInfoRefreshed") == null) {
                com.shopduck.model.Admin me = new com.shopduck.dao.AdminDAO().getAdminById(adminId);
                if (me != null) {
                    session.setAttribute("adminFullName", me.getFullName());
                    session.setAttribute("adminEmail", me.getEmail());
                    session.setAttribute("adminRole", me.getRole());
                    session.setAttribute("adminInfoRefreshed", Boolean.TRUE);
                }
            }
        }

        String role = (String) session.getAttribute("adminRole");
        if (role == null || role.isBlank()) {
            role = "admin";
        }

        // 3. Phân quyền theo vai trò (RBAC)
        // 3.1. Admin / Chủ shop: Có toàn quyền xem và quản lý mọi mục
        if ("admin".equalsIgnoreCase(role)) {
            chain.doFilter(req, res);
            return;
        }

        // 3.2. Nhân viên kho: Chỉ truy cập Quản lý kho, Sản phẩm, Danh mục, Hình ảnh sản phẩm
        if ("warehouse".equalsIgnoreCase(role)) {
            if (path.startsWith("/admin/inventory")
                    || path.startsWith("/admin/products")
                    || path.startsWith("/admin/categories")
                    || path.startsWith("/admin/suppliers")
                    || path.startsWith("/admin/product-images")) {
                chain.doFilter(req, res);
                return;
            }

            // Chặn truy cập các mục khác (Doanh thu, Đơn hàng, Khách hàng, Nhân sự, Mã giảm giá, TK ngân hàng...)
            response.sendRedirect(contextPath + "/admin/inventory?error=access_denied");
            return;
        }

        // 3.3. Nhân viên bán hàng: Chỉ truy cập Đơn hàng, Chi tiết đơn, Khách hàng, Tin nhắn, Xem sản phẩm, Đánh giá
        if ("sales".equalsIgnoreCase(role)) {
            if (path.startsWith("/admin/orders")
                    || path.startsWith("/admin/order-detail")
                    || path.startsWith("/admin/customers")
                    || path.startsWith("/admin/messages")
                    || path.startsWith("/admin/products")
                    || path.startsWith("/admin/reviews")) {
                chain.doFilter(req, res);
                return;
            }

            // Chặn truy cập các mục khác (Kho, Thống kê doanh thu, Nhân sự, Mã giảm giá, TK ngân hàng, Danh mục...)
            response.sendRedirect(contextPath + "/admin/orders?error=access_denied");
            return;
        }

        // Mặc định cho phép nếu là vai trò khác
        chain.doFilter(req, res);
    }
}
