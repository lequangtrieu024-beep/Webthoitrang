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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // LẤY TOÀN BỘ DÒNG DỮ LIỆU CỦA KHÁCH HÀNG THEO USERNAME
        String sql = "SELECT id, full_name, username, email, phone, password, address, status " +
                "FROM customers WHERE username = ?";

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, username);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    // KHÔNG TÌM THẤY USERNAME
                    resp.getWriter().write(
                            "{\"success\": false, \"field\": \"username\", " +
                                    "\"message\": \"Tài khoản không tồn tại.\"}");
                    return;
                }

                String dbPassword = rs.getString("password");
                String status = rs.getString("status");

                // Xác thực mật khẩu bằng PasswordUtil (hỗ trợ cả mã băm PBKDF2/SHA-256 và mật khẩu cũ)
                if (!com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                    resp.getWriter().write(
                            "{\"success\": false, \"field\": \"password\", " +
                                    "\"message\": \"Mật khẩu không đúng.\"}");
                    return;
                }

                // Tự động nâng cấp mật khẩu cũ (plain text) sang mã băm an toàn PBKDF2
                if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                    new com.shopduck.dao.CustomerDAO().updatePassword(rs.getString("username"), com.shopduck.util.PasswordUtil.hashPassword(password));
                }

                if ("locked".equalsIgnoreCase(status)) {
                    resp.getWriter().write(
                            "{\"success\": false, " +
                                    "\"message\": \"Tài khoản đã bị khóa.\"}");
                    return;
                }

                // ĐĂNG NHẬP THÀNH CÔNG -> LƯU THÔNG TIN VÀO SESSION
                HttpSession session = req.getSession(true);
                int custId = rs.getInt("id");
                session.setAttribute("customerId", custId);
                session.setAttribute("fullName", rs.getString("full_name"));
                session.setAttribute("username", rs.getString("username"));
                session.setAttribute("email", rs.getString("email"));
                session.setAttribute("phone", rs.getString("phone"));

                com.shopduck.model.Customer customer = new com.shopduck.model.Customer();
                customer.setId(custId);
                customer.setFullName(rs.getString("full_name"));
                customer.setUsername(rs.getString("username"));
                customer.setEmail(rs.getString("email"));
                customer.setPhone(rs.getString("phone"));
                customer.setAddress(rs.getString("address"));
                customer.setStatus(status);
                session.setAttribute("customer", customer);

                // Khôi phục giỏ hàng đã lưu trong CSDL của khách hàng
                com.shopduck.dao.CartDAO cartDAO = new com.shopduck.dao.CartDAO();
                com.shopduck.model.Cart dbCart = cartDAO.getCartByCustomerId(custId);
                com.shopduck.model.Cart sessionCart = (com.shopduck.model.Cart) session.getAttribute("cart");
                if (sessionCart != null && !sessionCart.isEmpty()) {
                    for (com.shopduck.model.CartItem item : sessionCart.getItems()) {
                        if (item.getProduct() != null) {
                            dbCart.addItem(item.getProduct(), item.getQuantity(), item.getSize(), item.getColor());
                        }
                    }
                    cartDAO.syncCartToDb(custId, dbCart);
                }
                session.setAttribute("cart", dbCart);

                resp.getWriter().write(
                        "{\"success\": true, \"message\": \"Đăng nhập thành công!\", " +
                                "\"fullName\": \"" + rs.getString("full_name") + "\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write(
                    "{\"success\": false, \"message\": \"Lỗi hệ thống, vui lòng thử lại.\"}");
        }
    }
}