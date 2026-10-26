package com.shopduck.controller;

import com.shopduck.model.Cart;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processLogout(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processLogout(request, response);
    }

    private void processLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            // Xóa thông tin khách hàng khỏi session
            session.removeAttribute("customerId");
            session.removeAttribute("fullName");
            session.removeAttribute("username");
            session.removeAttribute("email");
            session.removeAttribute("phone");
            session.removeAttribute("customer");

            // Đồng bộ giỏ hàng hiện tại vào Database trước khi đăng xuất để khi đăng nhập lại vẫn còn nguyên
            Integer customerId = (Integer) session.getAttribute("customerId");
            Cart cart = (Cart) session.getAttribute("cart");
            if (customerId != null && cart != null) {
                new com.shopduck.dao.CartDAO().syncCartToDb(customerId, cart);
            }

            // Xóa giỏ hàng khỏi session của phiên hiện tại
            session.removeAttribute("cart");

            // Xóa các thông tin liên quan đến thanh toán
            session.removeAttribute("paymentMethod");
            session.removeAttribute("selectedAddress");
            session.removeAttribute("shippingFee");
            session.removeAttribute("couponCode");
        }

        String redirect = request.getParameter("redirect");
        if (redirect != null && !redirect.trim().isEmpty() &&
                (redirect.startsWith("/") || redirect.startsWith(request.getContextPath()))) {
            response.sendRedirect(redirect);
        } else {
            response.sendRedirect(request.getContextPath() + "/login?msg=logged_out");
        }
    }
}
