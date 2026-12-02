package com.shopduck.controller;

import com.shopduck.dao.CartDAO;
import com.shopduck.model.Cart;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URI;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Không cho phép đăng xuất bằng GET để tránh bị kích hoạt qua thẻ img/link CSRF
        response.sendRedirect(request.getContextPath() + "/");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processLogout(request, response);
    }

    public void processLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            // Lấy customerId và cart TRƯỚC KHI xóa attribute hoặc invalidate session
            Object custIdObj = session.getAttribute("customerId");
            Integer customerId = (custIdObj instanceof Integer id && id > 0) ? id : null;
            Object cartObj = session.getAttribute("cart");
            Cart cart = (cartObj instanceof Cart c) ? c : null;

            if (customerId != null && cart != null) {
                syncCartToDb(customerId, cart);
            }

            session.removeAttribute("customerId");
            session.removeAttribute("fullName");
            session.removeAttribute("username");
            session.removeAttribute("email");
            session.removeAttribute("phone");
            session.removeAttribute("customer");
            session.removeAttribute("cart");
            session.removeAttribute("paymentMethod");
            session.removeAttribute("selectedAddress");
            session.removeAttribute("shippingFee");
            session.removeAttribute("couponCode");

            session.invalidate();
        }

        String redirect = request.getParameter("redirect");
        String contextPath = request.getContextPath() != null ? request.getContextPath() : "";
        if (isSafeInternalRedirect(redirect, contextPath)) {
            response.sendRedirect(redirect.trim());
        } else {
            response.sendRedirect(contextPath + "/login?msg=logged_out");
        }
    }

    protected void syncCartToDb(int customerId, Cart cart) {
        new CartDAO().syncCartToDb(customerId, cart);
    }

    public static boolean isSafeInternalRedirect(String redirect, String contextPath) {
        if (redirect == null || redirect.isBlank()) {
            return false;
        }
        String trimmed = redirect.trim();
        if (trimmed.indexOf('\r') >= 0 || trimmed.indexOf('\n') >= 0) {
            return false;
        }
        if (!trimmed.startsWith("/") || trimmed.startsWith("//") || trimmed.startsWith("/\\")) {
            return false;
        }
        try {
            URI parsed = URI.create(trimmed);
            if (parsed.isAbsolute() || parsed.getHost() != null || parsed.getAuthority() != null) {
                return false;
            }
        } catch (IllegalArgumentException e) {
            return false;
        }
        if (contextPath != null && !contextPath.isEmpty()) {
            return trimmed.equals(contextPath) || trimmed.startsWith(contextPath + "/");
        }
        return true;
    }
}
