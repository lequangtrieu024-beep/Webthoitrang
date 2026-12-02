package com.shopduck.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Set;

/**
 * Filter thiết lập Security Headers (CSP, X-Content-Type-Options, X-Frame-Options, Referrer-Policy)
 * và bảo vệ CSRF bằng Synchronizer Token + XSRF-TOKEN cookie cho mọi thao tác thay đổi trạng thái.
 */
@WebFilter(filterName = "SecurityHeadersAndCsrfFilter", urlPatterns = {"/*"}, dispatcherTypes = {DispatcherType.REQUEST})
public class SecurityHeadersAndCsrfFilter implements Filter {

    public static final String CSRF_SESSION_ATTR = "csrfToken";
    public static final String CSRF_PARAM = "_csrf";
    public static final String CSRF_HEADER = "X-CSRF-Token";
    public static final String XSRF_COOKIE_NAME = "XSRF-TOKEN";

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private static final Set<String> SAFE_METHODS = Set.of("GET", "HEAD", "OPTIONS", "TRACE");
    private static final Set<String> WEBHOOK_EXEMPT_PATHS = Set.of(
            "/api/bank-webhook",
            "/momo-ipn"
    );

    private static final String CSP_POLICY =
            "default-src 'self'; "
            + "script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; "
            + "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com https://cdn.jsdelivr.net; "
            + "font-src 'self' https://fonts.gstatic.com https://cdn.jsdelivr.net data:; "
            + "img-src 'self' data: https:; "
            + "connect-src 'self'; "
            + "object-src 'none'; "
            + "base-uri 'self'; "
            + "frame-ancestors 'self'";

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // 1. Security Headers bắt buộc trên mọi response
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "SAMEORIGIN");
        response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        response.setHeader("Content-Security-Policy", CSP_POLICY);

        String method = request.getMethod() != null ? request.getMethod().toUpperCase(Locale.ROOT) : "GET";
        String path = getRelativePath(request);

        // 2. Bỏ qua kiểm tra CSRF cho các webhook xác thực bằng chữ ký/HMAC từ bên thứ ba
        if (WEBHOOK_EXEMPT_PATHS.contains(path)) {
            chain.doFilter(req, res);
            return;
        }

        // 3. Với request GET/HEAD (không phải tài nguyên tĩnh), đảm bảo session có CSRF token và cookie XSRF-TOKEN
        if (SAFE_METHODS.contains(method)) {
            if (!isStaticAsset(path)) {
                HttpSession session = request.getSession(true);
                String token = ensureCsrfToken(session);
                request.setAttribute(CSRF_SESSION_ATTR, token);
                syncXsrfCookie(request, response, token);
            }
            chain.doFilter(req, res);
            return;
        }

        // 4. Với các phương thức thay đổi dữ liệu (POST, PUT, DELETE, PATCH): xác thực CSRF token
        HttpSession session = request.getSession(false);
        String expectedToken = (session != null) ? (String) session.getAttribute(CSRF_SESSION_ATTR) : null;
        String providedToken = extractProvidedToken(request);

        if (!isValidCsrfToken(expectedToken, providedToken)) {
            String accept = request.getHeader("Accept");
            String xRequestedWith = request.getHeader("X-Requested-With");
            String contentType = request.getContentType();
            boolean expectsJson = (accept != null && accept.contains("application/json"))
                    || "XMLHttpRequest".equalsIgnoreCase(xRequestedWith)
                    || (contentType != null && contentType.contains("application/json"));

            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            if (expectsJson) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"Phiên làm việc hoặc mã bảo mật CSRF không hợp lệ. Vui lòng tải lại trang và thử lại.\"}");
            } else {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token.");
            }
            return;
        }

        request.setAttribute(CSRF_SESSION_ATTR, expectedToken);
        chain.doFilter(req, res);
    }

    public static String ensureCsrfToken(HttpSession session) {
        Object existing = session.getAttribute(CSRF_SESSION_ATTR);
        if (existing instanceof String token && !token.isBlank()) {
            return token;
        }
        byte[] bytes = new byte[32];
        SECURE_RANDOM.nextBytes(bytes);
        String token = HexFormat.of().formatHex(bytes);
        session.setAttribute(CSRF_SESSION_ATTR, token);
        return token;
    }

    public static boolean isValidCsrfToken(String expectedToken, String providedToken) {
        if (expectedToken == null || expectedToken.isBlank()
                || providedToken == null || providedToken.isBlank()) {
            return false;
        }
        return MessageDigest.isEqual(
                expectedToken.trim().getBytes(StandardCharsets.UTF_8),
                providedToken.trim().getBytes(StandardCharsets.UTF_8)
        );
    }

    private static String extractProvidedToken(HttpServletRequest request) {
        String headerToken = request.getHeader(CSRF_HEADER);
        if (headerToken != null && !headerToken.isBlank()) {
            return headerToken.trim();
        }
        String paramToken = request.getParameter(CSRF_PARAM);
        if (paramToken != null && !paramToken.isBlank()) {
            return paramToken.trim();
        }
        return null;
    }

    private static void syncXsrfCookie(HttpServletRequest request, HttpServletResponse response, String token) {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if (XSRF_COOKIE_NAME.equals(c.getName()) && token.equals(c.getValue())) {
                    return;
                }
            }
        }
        String contextPath = request.getContextPath();
        String cookiePath = (contextPath != null && !contextPath.isEmpty()) ? contextPath : "/";
        StringBuilder sb = new StringBuilder();
        sb.append(XSRF_COOKIE_NAME).append("=").append(token)
          .append("; Path=").append(cookiePath)
          .append("; SameSite=Lax");
        if (request.isSecure()) {
            sb.append("; Secure");
        }
        response.addHeader("Set-Cookie", sb.toString());
    }

    private static String getRelativePath(HttpServletRequest request) {
        String servletPath = request.getServletPath();
        if (servletPath != null && !servletPath.isEmpty()) {
            return servletPath;
        }
        String uri = request.getRequestURI();
        String ctx = request.getContextPath();
        if (uri != null && ctx != null && !ctx.isEmpty() && uri.startsWith(ctx)) {
            return uri.substring(ctx.length());
        }
        return uri != null ? uri : "";
    }

    private static boolean isStaticAsset(String path) {
        return path.startsWith("/css/")
                || path.startsWith("/js/")
                || path.startsWith("/images/")
                || path.startsWith("/uploads/")
                || path.startsWith("/admin/css/")
                || path.startsWith("/admin/js/")
                || path.startsWith("/admin/images/")
                || path.startsWith("/admin/uploads/");
    }
}
