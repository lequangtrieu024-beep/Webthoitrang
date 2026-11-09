package com.shopduck.controller;

import com.shopduck.config.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/admin/login")
public class AdminLoginServlet extends HttpServlet {

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String username =
                request.getParameter("username");

        String password =
                request.getParameter("password");


        // ==============================
        // KIỂM TRA RỖNG
        // ==============================

        if (username == null || username.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {

            request.setAttribute(
                    "error",
                    "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu."
            );

            request.getRequestDispatcher(
                    "/admin/admin-login.jsp"
            ).forward(request, response);

            return;
        }


        // ==============================
        // SQL
        // ==============================

        String sql =
                "SELECT id, username, password, full_name, email, role, status " +
                "FROM admins " +
                "WHERE (username = ? OR email = ?) " +
                "AND status = 'active'";


        try (
                Connection conn = DBConnection.getConnection();

                PreparedStatement ps =
                        conn.prepareStatement(sql)
        ) {

            String input = username.trim();
            ps.setString(1, input);
            ps.setString(2, input);


            ResultSet rs = ps.executeQuery();


            // ==============================
            // KIỂM TRA MẬT KHẨU & ĐĂNG NHẬP
            // ==============================

            if (rs.next()) {

                String dbPassword = rs.getString("password");

                if (!com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                    request.setAttribute(
                            "error",
                            "Tên đăng nhập hoặc mật khẩu không đúng."
                    );
                    request.getRequestDispatcher(
                            "/admin/admin-login.jsp"
                    ).forward(request, response);
                    return;
                }

                // Tự động nâng cấp sang mã băm PBKDF2 nếu mật khẩu cũ là plain text
                if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                    new com.shopduck.dao.AdminDAO().updatePassword(rs.getInt("id"), com.shopduck.util.PasswordUtil.hashPassword(password));
                }

                HttpSession session =
                        request.getSession();

                session.setAttribute(
                        "adminId",
                        rs.getInt("id")
                );

                session.setAttribute(
                        "adminUsername",
                        rs.getString("username")
                );

                session.setAttribute(
                        "adminFullName",
                        rs.getString("full_name")
                );

                session.setAttribute(
                        "adminEmail",
                        rs.getString("email")
                );

                String role = "admin";
                try {
                    String r = rs.getString("role");
                    if (r != null && !r.isBlank()) role = r;
                } catch (Exception ignored) {}

                session.setAttribute("adminRole", role);

                String roleTitle = "Quản trị viên";
                if ("warehouse".equalsIgnoreCase(role)) {
                    roleTitle = "Nhân viên kho";
                } else if ("sales".equalsIgnoreCase(role)) {
                    roleTitle = "Nhân viên bán hàng";
                }
                session.setAttribute("adminRoleTitle", roleTitle);


                // Chuyển sang đúng trang theo phân quyền nhân sự
                if ("warehouse".equalsIgnoreCase(role)) {
                    response.sendRedirect(request.getContextPath() + "/admin/inventory");
                } else if ("sales".equalsIgnoreCase(role)) {
                    response.sendRedirect(request.getContextPath() + "/admin/orders");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/index");
                }

            } else {

                // ==============================
                // ĐĂNG NHẬP THẤT BẠI
                // ==============================

                request.setAttribute(
                        "error",
                        "Tên đăng nhập hoặc mật khẩu không đúng."
                );

                request.getRequestDispatcher(
                        "/admin/admin-login.jsp"
                ).forward(request, response);
            }


        } catch (Exception e) {

            e.printStackTrace();

            request.setAttribute(
                    "error",
                    "Không thể kết nối cơ sở dữ liệu."
            );

            request.getRequestDispatcher(
                    "/admin/admin-login.jsp"
            ).forward(request, response);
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