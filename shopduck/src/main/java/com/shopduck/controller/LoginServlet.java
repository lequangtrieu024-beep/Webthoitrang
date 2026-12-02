package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(LoginServlet.class);
    private static final Gson GSON = new Gson();
    private static final String INVALID_CRED_MSG = "Sai tài khoản hoặc mật khẩu.";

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

        String rawUsername = req.getParameter("username");
        String password = req.getParameter("password");
        String username = rawUsername != null ? rawUsername.trim() : "";

        if (username.isEmpty() || password == null || password.isEmpty()) {
            writeError(resp, HttpServletResponse.SC_BAD_REQUEST, "password", "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
            return;
        }

        String clientIp = req.getRemoteAddr() != null ? req.getRemoteAddr() : "unknown";
        String rateKey = "login:cust:" + clientIp + ":" + username.toLowerCase(Locale.ROOT);
        if (RateLimitService.isBlocked(rateKey, RateLimitService.LOGIN_MAX_ATTEMPTS, RateLimitService.LOGIN_WINDOW_MS)) {
            writeError(resp, 429, "password", "Bạn đã đăng nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.");
            return;
        }

        String sql = "SELECT id, full_name, username, email, phone, password, address, status " +
                "FROM customers WHERE username = ?";

        try (Connection conn = DBConnection.getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, username);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    RateLimitService.recordFailure(rateKey, RateLimitService.LOGIN_WINDOW_MS);
                    writeError(resp, HttpServletResponse.SC_UNAUTHORIZED, "password", INVALID_CRED_MSG);
                    return;
                }

                String dbPassword = rs.getString("password");
                String status = rs.getString("status");

                if (!com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                    RateLimitService.recordFailure(rateKey, RateLimitService.LOGIN_WINDOW_MS);
                    writeError(resp, HttpServletResponse.SC_UNAUTHORIZED, "password", INVALID_CRED_MSG);
                    return;
                }

                if ("locked".equalsIgnoreCase(status)) {
                    writeError(resp, HttpServletResponse.SC_FORBIDDEN, "password", "Tài khoản đã bị khóa.");
                    return;
                }

                RateLimitService.reset(rateKey);

                int custId = rs.getInt("id");
                // Tự động nâng cấp mật khẩu cũ (10.000 vòng) sang chuẩn 600.000 vòng
                if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                    new com.shopduck.dao.CustomerDAO().updatePasswordById(custId, password);
                }

                // Chống Session Fixation: tạo hoặc đổi Session ID mới ngay khi xác thực thành công
                HttpSession session = req.getSession(true);
                req.changeSessionId();

                String fullName = rs.getString("full_name");
                session.setAttribute("customerId", custId);
                session.setAttribute("fullName", fullName);
                session.setAttribute("username", rs.getString("username"));
                session.setAttribute("email", rs.getString("email"));
                session.setAttribute("phone", rs.getString("phone"));

                com.shopduck.model.Customer customer = new com.shopduck.model.Customer();
                customer.setId(custId);
                customer.setFullName(fullName);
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

                JsonObject ok = new JsonObject();
                ok.addProperty("success", true);
                ok.addProperty("message", "Đăng nhập thành công!");
                ok.addProperty("fullName", fullName != null ? fullName : "");
                resp.getWriter().write(GSON.toJson(ok));
            }

        } catch (Exception e) {
            LOG.error("Lỗi đăng nhập khách hàng", e);
            writeError(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, null, "Lỗi hệ thống, vui lòng thử lại.");
        }
    }

    private void writeError(HttpServletResponse resp, int statusCode, String field, String message) throws IOException {
        resp.setStatus(statusCode);
        JsonObject err = new JsonObject();
        err.addProperty("success", false);
        if (field != null) {
            err.addProperty("field", field);
        }
        err.addProperty("message", message);
        resp.getWriter().write(GSON.toJson(err));
    }
}