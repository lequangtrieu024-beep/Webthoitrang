package com.shopduck.filter;

import com.shopduck.dao.AdminDAO;
import com.shopduck.model.Admin;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URI;
import java.util.Locale;
import java.util.Set;

/**
 * Filter kiểm soát phân quyền (RBAC) cho khu vực Quản trị (fail-closed):
 * - admin: Toàn quyền truy cập tất cả các mục.
 * - warehouse (Nhân viên kho): Kho, Danh mục, Nhà cung cấp, Hình ảnh SP, xem Sản phẩm.
 * - sales (Nhân viên bán hàng): Đơn hàng, Chi tiết đơn, Khách hàng, Tin nhắn, Đánh giá, chỉ XEM Sản phẩm (GET).
 * - Bất kỳ vai trò thiếu/lạ đều bị từ chối (deny-by-default).
 */
@WebFilter(filterName = "AdminRoleFilter", urlPatterns = {"/admin/*", "/api/admin-*"})
public class AdminRoleFilter implements Filter {

    private static final Set<String> VALID_ROLES = Set.of("admin", "warehouse", "sales");

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath = request.getContextPath() != null ? request.getContextPath() : "";
        String path = resolveNormalizedPath(request, contextPath);
        if (path == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Đường dẫn không hợp lệ.");
            return;
        }

        // 1. Ngoại lệ chính xác cho trang đăng nhập, đăng xuất và tài nguyên tĩnh ngoài trang quản trị
        if (isPublicAdminEndpoint(path)) {
            chain.doFilter(req, res);
            return;
        }

        boolean isApiRequest = path.startsWith("/api/");

        // 2. Kiểm tra phiên đăng nhập quản trị
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("adminId") instanceof Integer adminId) || adminId <= 0) {
            if (isApiRequest) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"Yêu cầu đăng nhập quản trị.\"}");
            } else {
                response.sendRedirect(contextPath + "/admin/login");
            }
            return;
        }

        // Đồng bộ thông tin admin từ DB nếu chưa làm mới hoặc có ký tự lỗi
        String currentName = (String) session.getAttribute("adminFullName");
        if (currentName == null || currentName.contains("?") || currentName.contains("¶")
                || currentName.contains("Ã") || session.getAttribute("adminInfoRefreshed") == null) {
            Admin me = new AdminDAO().getAdminById(adminId);
            if (me == null || !"active".equalsIgnoreCase(me.getStatus())) {
                session.invalidate();
                if (isApiRequest) {
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"success\":false,\"message\":\"Tài khoản quản trị không hợp lệ.\"}");
                } else {
                    response.sendRedirect(contextPath + "/admin/login");
                }
                return;
            }
            session.setAttribute("adminFullName", me.getFullName());
            session.setAttribute("adminEmail", me.getEmail());
            session.setAttribute("adminRole", me.getRole());
            session.setAttribute("adminInfoRefreshed", Boolean.TRUE);
        }

        // 3. Fail-closed: role thiếu/rỗng -> buộc đăng nhập lại; role lạ -> 403
        Object roleObj = session.getAttribute("adminRole");
        if (!(roleObj instanceof String rawRole) || rawRole.isBlank()) {
            if (isApiRequest) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"Không xác định được vai trò quản trị.\"}");
            } else {
                session.invalidate();
                response.sendRedirect(contextPath + "/admin/login");
            }
            return;
        }

        String role = rawRole.trim().toLowerCase(Locale.ROOT);
        if (!VALID_ROLES.contains(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vai trò không được phép.");
            return;
        }

        String method = request.getMethod() != null ? request.getMethod().toUpperCase(Locale.ROOT) : "GET";
        if (isRoleAllowed(role, path, method, request.getParameter("action"))) {
            chain.doFilter(req, res);
            return;
        }

        if (isApiRequest) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":false,\"message\":\"Không có quyền truy cập.\"}");
            return;
        }

        if ("warehouse".equals(role)) {
            response.sendRedirect(contextPath + "/admin/inventory?error=access_denied");
        } else if ("sales".equals(role)) {
            response.sendRedirect(contextPath + "/admin/orders?error=access_denied");
        } else {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
        }
    }

    /**
     * Chuẩn hóa đường dẫn bằng servletPath + pathInfo và kiểm tra URI thô để chống bypass qua /../ hoặc ;.
     */
    public static String resolveNormalizedPath(HttpServletRequest request, String contextPath) {
        String rawUri = request.getRequestURI();
        if (rawUri == null) {
            return null;
        }
        String rawRelative = rawUri;
        if (contextPath != null && !contextPath.isEmpty() && rawUri.startsWith(contextPath)) {
            rawRelative = rawUri.substring(contextPath.length());
        }
        if (rawRelative.contains("..") || rawRelative.contains("\\") || rawRelative.contains(";")) {
            return null;
        }
        try {
            String normalizedRaw = URI.create(rawRelative).normalize().getPath();
            if (normalizedRaw == null || !normalizedRaw.equals(rawRelative.replaceAll("/+", "/"))) {
                return null;
            }
        } catch (IllegalArgumentException e) {
            return null;
        }

        String servletPath = request.getServletPath();
        String pathInfo = request.getPathInfo();
        if (servletPath != null && !servletPath.isEmpty()) {
            String combined = servletPath + (pathInfo != null ? pathInfo : "");
            return combined.replaceAll("/+", "/");
        }
        return rawRelative.replaceAll("/+", "/");
    }

    public static boolean isPublicAdminEndpoint(String path) {
        if ("/admin/login".equals(path) || "/admin/admin-login.jsp".equals(path) || "/admin/logout".equals(path)) {
            return true;
        }
        boolean isStaticDir = path.startsWith("/admin/css/")
                || path.startsWith("/admin/js/")
                || path.startsWith("/admin/images/")
                || path.startsWith("/admin/uploads/");
        if (!isStaticDir) {
            return false;
        }
        String lower = path.toLowerCase(Locale.ROOT);
        return !lower.endsWith(".jsp") && !lower.endsWith(".jspx");
    }

    public static boolean isRoleAllowed(String role, String path, String method, String action) {
        if (role == null || path == null) {
            return false;
        }
        String normalizedRole = role.trim().toLowerCase(Locale.ROOT);
        String normalizedMethod = method != null ? method.trim().toUpperCase(Locale.ROOT) : "GET";

        return switch (normalizedRole) {
            case "admin" -> true;
            case "warehouse" -> isWarehouseAllowed(path, normalizedMethod, action);
            case "sales" -> isSalesAllowed(path, normalizedMethod);
            default -> false;
        };
    }

    private static boolean isWarehouseAllowed(String path, String method, String action) {
        if ("/api/admin-notifications".equals(path)) {
            return true;
        }
        if (matchesPrefix(path, "/admin/inventory")
                || matchesPrefix(path, "/admin/categories")
                || matchesPrefix(path, "/admin/suppliers")
                || matchesPrefix(path, "/admin/product-images")) {
            return true;
        }
        // Nhân viên kho chỉ được XEM sản phẩm (GET) hoặc cập nhật số lượng màu; không được xóa sản phẩm
        if (matchesPrefix(path, "/admin/products")) {
            if ("GET".equals(method) && !"delete".equalsIgnoreCase(action) && !path.contains("/delete")) {
                return true;
            }
            return false;
        }
        return false;
    }

    private static boolean isSalesAllowed(String path, String method) {
        if ("/api/admin-notifications".equals(path)) {
            return true;
        }
        if (matchesPrefix(path, "/admin/orders")
                || matchesPrefix(path, "/admin/order-details")
                || matchesPrefix(path, "/admin/customers")
                || matchesPrefix(path, "/admin/messages")
                || matchesPrefix(path, "/admin/reviews")) {
            return true;
        }
        // Nhân viên bán hàng chỉ được XEM danh sách sản phẩm (GET), không được thêm/sửa/xóa
        if (matchesPrefix(path, "/admin/products")) {
            return "GET".equals(method) && !path.contains("/delete");
        }
        return false;
    }

    private static boolean matchesPrefix(String path, String prefix) {
        return path.equals(prefix) || path.startsWith(prefix + "/");
    }
}
