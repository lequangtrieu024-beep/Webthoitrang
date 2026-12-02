package com.shopduck.controller;

import com.shopduck.config.DBConnection;
import com.shopduck.service.RateLimitService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Locale;
import java.util.Set;

@WebServlet("/admin/login")
public class AdminLoginServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(AdminLoginServlet.class);
    private static final Set<String> ALLOWED_ROLES = Set.of("admin", "warehouse", "sales");

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || username.trim().isEmpty()
                || password == null || password.isEmpty()) {

            request.setAttribute("error", "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
            request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
            return;
        }

        String input = username.trim();
        String clientIp = request.getRemoteAddr() != null ? request.getRemoteAddr() : "unknown";
        String rateKey = "login:admin:" + clientIp + ":" + input.toLowerCase(Locale.ROOT);
        if (RateLimitService.isBlocked(rateKey, RateLimitService.LOGIN_MAX_ATTEMPTS, RateLimitService.LOGIN_WINDOW_MS)) {
            response.setStatus(429);
            request.setAttribute("error", "Bạn đã đăng nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.");
            request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
            return;
        }

        String sql =
                "SELECT id, username, password, full_name, email, role, status " +
                "FROM admins " +
                "WHERE (username = ? OR email = ?) " +
                "AND status = 'active'";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, input);
            ps.setString(2, input);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                String dbPassword = rs.getString("password");

                if (!com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                    RateLimitService.recordFailure(rateKey, RateLimitService.LOGIN_WINDOW_MS);
                    request.setAttribute("error", "Sai tài khoản hoặc mật khẩu.");
                    request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
                    return;
                }

                String rawRole = rs.getString("role");
                String role = (rawRole != null) ? rawRole.trim().toLowerCase(Locale.ROOT) : "";
                if (!ALLOWED_ROLES.contains(role)) {
                    request.setAttribute("error", "Tài khoản chưa được phân quyền hợp lệ.");
                    request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
                    return;
                }

                RateLimitService.reset(rateKey);

                // Tự động nâng cấp sang mã băm PBKDF2 600.000 vòng nếu mật khẩu cũ dùng số vòng thấp hơn
                if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                    new com.shopduck.dao.AdminDAO().updatePassword(rs.getInt("id"), password);
                }

                // Chống Session Fixation: đổi Session ID sau khi đăng nhập thành công
                HttpSession session = request.getSession(true);
                request.changeSessionId();

                session.setAttribute("adminId", rs.getInt("id"));
                session.setAttribute("adminUsername", rs.getString("username"));
                session.setAttribute("adminFullName", rs.getString("full_name"));
                session.setAttribute("adminEmail", rs.getString("email"));
                session.setAttribute("adminRole", role);
                session.setAttribute("adminInfoRefreshed", Boolean.TRUE);

                String roleTitle = switch (role) {
                    case "warehouse" -> "Nhân viên kho";
                    case "sales" -> "Nhân viên bán hàng";
                    default -> "Quản trị viên";
                };
                session.setAttribute("adminRoleTitle", roleTitle);

                if ("warehouse".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/admin/inventory");
                } else if ("sales".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/admin/orders");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/index");
                }

            } else {
                RateLimitService.recordFailure(rateKey, RateLimitService.LOGIN_WINDOW_MS);
                request.setAttribute("error", "Sai tài khoản hoặc mật khẩu.");
                request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
            }

        } catch (Exception e) {
            LOG.error("Lỗi đăng nhập quản trị", e);
            request.setAttribute("error", "Không thể kết nối cơ sở dữ liệu.");
            request.getRequestDispatcher("/admin/admin-login.jsp").forward(request, response);
        }
    }


    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher(
                "/admin/admin-login.jsp"
        ).forward(request, response);
    }
}