package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/social-auth")
public class SocialAuthServlet extends HttpServlet {

    private CustomerDAO customerDAO;

    @Override
    public void init() {
        customerDAO = new CustomerDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/login");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");

        String provider = req.getParameter("provider");
        String email = req.getParameter("email");
        String fullName = req.getParameter("fullName");

        if (provider == null || provider.trim().isEmpty()) {
            provider = "google";
        }
        provider = provider.trim().toLowerCase();

        if (email == null || email.trim().isEmpty()) {
            resp.getWriter().write("{\"success\": false, \"message\": \"Email từ tài khoản mạng xã hội không hợp lệ!\"}");
            return;
        }
        email = email.trim().toLowerCase();

        if (fullName == null || fullName.trim().isEmpty()) {
            String namePart = email.contains("@") ? email.substring(0, email.indexOf("@")) : email;
            fullName = namePart.substring(0, 1).toUpperCase() + (namePart.length() > 1 ? namePart.substring(1) : "");
        } else {
            fullName = fullName.trim();
        }

        try {
            Customer customer = customerDAO.getCustomerByEmail(email);
            boolean isNew = false;

            if (customer == null) {
                // Tạo tài khoản mới từ tài khoản Google / Facebook
                isNew = true;
                Customer newCust = new Customer();
                newCust.setFullName(fullName);
                newCust.setEmail(email);

                // Sinh username duy nhất từ email
                String baseUsername = email.contains("@") ? email.substring(0, email.indexOf("@")) : "user";
                baseUsername = baseUsername.replaceAll("[^a-zA-Z0-9_]", "");
                if (baseUsername.length() < 3) {
                    baseUsername = provider + "_" + baseUsername;
                }
                String username = baseUsername;
                int suffix = 1;
                while (customerDAO.usernameExists(username)) {
                    username = baseUsername + suffix;
                    suffix++;
                }

                newCust.setUsername(username);
                newCust.setPassword("social_" + System.currentTimeMillis());
                newCust.setPhone("0774329190");
                newCust.setAddress("Hà Nội, Việt Nam");
                newCust.setStatus("active");

                boolean created = customerDAO.addCustomer(newCust);
                if (!created) {
                    resp.getWriter().write("{\"success\": false, \"message\": \"Không thể tạo tài khoản từ " + provider + "!\"}");
                    return;
                }

                customer = customerDAO.getCustomerByEmail(email);
            }

            if (customer == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Lỗi đồng bộ thông tin khách hàng!\"}");
                return;
            }

            if ("locked".equalsIgnoreCase(customer.getStatus())) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Tài khoản này đã bị khóa. Vui lòng liên hệ hỗ trợ!\"}");
                return;
            }

            // Ghi nhận session đăng nhập đầy đủ
            HttpSession session = req.getSession(true);
            int custId = customer.getId();
            session.setAttribute("customerId", custId);
            session.setAttribute("fullName", customer.getFullName());
            session.setAttribute("username", customer.getUsername());
            session.setAttribute("email", customer.getEmail());
            session.setAttribute("phone", customer.getPhone());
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

            String providerLabel = "facebook".equals(provider) ? "Facebook" : "Google";
            String successMsg = isNew
                    ? "Đăng ký thành công và đăng nhập qua " + providerLabel + "!"
                    : "Đăng nhập bằng " + providerLabel + " thành công!";

            resp.getWriter().write(
                    "{\"success\": true, \"message\": \"" + escapeJson(successMsg) + "\", " +
                    "\"fullName\": \"" + escapeJson(customer.getFullName()) + "\", " +
                    "\"isNew\": " + isNew + "}"
            );

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"success\": false, \"message\": \"Lỗi máy chủ: " + escapeJson(e.getMessage()) + "\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }
}
