package com.shopduck.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Filter tự động loại bỏ đuôi .jsp trên thanh địa chỉ trình duyệt (Clean / Pretty URLs):
 * - /index.jsp -> /
 * - /admin/admin-login.jsp -> /admin/login
 * - /admin/login.jsp -> /admin/login
 * - /admin/index.jsp -> /admin/index
 * - /{tên-trang}.jsp -> /{tên-trang}
 * 
 * Chỉ áp dụng cho REQUEST trực tiếp từ trình duyệt, KHÔNG chặn FORWARD nội bộ của Servlet.
 */
@WebFilter(filterName = "CleanUrlFilter", urlPatterns = {"*.jsp"}, dispatcherTypes = {DispatcherType.REQUEST})
public class CleanUrlFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        // Nếu request này là internal forward từ Servlet, bỏ qua cho JSP render
        if (req.getAttribute("jakarta.servlet.forward.request_uri") != null 
                || req.getAttribute("javax.servlet.forward.request_uri") != null) {
            chain.doFilter(request, response);
            return;
        }

        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();
        String path = uri.substring(contextPath.length());

        // Bỏ qua các file include nội bộ
        if (path.startsWith("/includes/") || path.startsWith("/admin/includes/") || path.startsWith("/WEB-INF/")) {
            chain.doFilter(request, response);
            return;
        }

        // Chuyển đổi sang Clean URL
        String cleanPath;
        if (path.equalsIgnoreCase("/index.jsp")) {
            cleanPath = "/";
        } else if (path.equalsIgnoreCase("/admin/admin-login.jsp") || path.equalsIgnoreCase("/admin/login.jsp")) {
            cleanPath = "/admin/login";
        } else if (path.equalsIgnoreCase("/admin/index.jsp")) {
            cleanPath = "/admin/index";
        } else if (path.endsWith(".jsp")) {
            cleanPath = path.substring(0, path.length() - 4);
        } else {
            cleanPath = path;
        }

        // Bảo toàn query string nếu có
        String queryString = req.getQueryString();
        String targetUrl = contextPath + cleanPath + (queryString != null && !queryString.isBlank() ? "?" + queryString : "");

        // Chuyển hướng 302 sang Clean URL để loại bỏ hoàn toàn .jsp trên thanh địa chỉ
        resp.sendRedirect(targetUrl);
    }
}

