package com.shopduck.controller;

import com.shopduck.dao.OrderDAO;
import com.shopduck.dao.OrderDetailDAO;
import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;
import com.shopduck.service.RateLimitService;
import com.shopduck.util.ValidationUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/track-order")
public class TrackOrderServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String orderCode = request.getParameter("orderCode");
        String phone = request.getParameter("phone");

        if (orderCode != null && !orderCode.isBlank()) {
            String clientIp = request.getRemoteAddr() != null ? request.getRemoteAddr() : "unknown";
            if (!RateLimitService.tryConsume("track:" + clientIp,
                    RateLimitService.TRACK_ORDER_MAX_ATTEMPTS,
                    RateLimitService.TRACK_ORDER_WINDOW_MS)) {
                response.setStatus(429);
                request.setAttribute("errorMessage", "Bạn đã tra cứu quá nhiều lần. Vui lòng thử lại sau vài phút.");
                request.setAttribute("searchOrderCode", orderCode);
                request.setAttribute("searchPhone", phone);
                request.getRequestDispatcher("/track-order.jsp").forward(request, response);
                return;
            }

            String normalizedCode = orderCode.trim().toUpperCase();
            if (!normalizedCode.startsWith("DH") && normalizedCode.matches("\\d+")) {
                normalizedCode = "DH" + normalizedCode;
            }

            HttpSession session = request.getSession(false);
            Integer sessionCustomerId = (session != null && session.getAttribute("customerId") instanceof Integer cid && cid > 0)
                    ? cid : null;

            Order order = orderDAO.getOrderByCode(normalizedCode);

            boolean isOwner = order != null && sessionCustomerId != null && order.getCustomerId() == sessionCustomerId;

            if (!isOwner) {
                if (phone == null || phone.isBlank() || !ValidationUtil.isValidPhone(phone)) {
                    request.setAttribute("errorMessage", "Vui lòng nhập đầy đủ mã đơn hàng và số điện thoại đặt hàng (10 chữ số) để xác thực.");
                    request.setAttribute("searchOrderCode", normalizedCode);
                    request.setAttribute("searchPhone", phone);
                    request.getRequestDispatcher("/track-order.jsp").forward(request, response);
                    return;
                }
            }

            if (order == null) {
                request.setAttribute("errorMessage", "Không tìm thấy đơn hàng hoặc số điện thoại không khớp.");
            } else if (!isOwner && !isExactPhoneMatch(phone, order.getCustomerPhone())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                request.setAttribute("errorMessage", "Không tìm thấy đơn hàng hoặc số điện thoại không khớp.");
            } else {
                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                order.setOrderDetails(details);
                request.setAttribute("order", order);
            }
            orderCode = normalizedCode;
        }

        request.setAttribute("searchOrderCode", orderCode);
        request.setAttribute("searchPhone", phone);
        request.getRequestDispatcher("/track-order.jsp").forward(request, response);
    }

    public static boolean isExactPhoneMatch(String inputPhone, String orderPhone) {
        if (inputPhone == null || orderPhone == null) {
            return false;
        }
        String cleanInput = inputPhone.replaceAll("\\D", "");
        String cleanOrder = orderPhone.replaceAll("\\D", "");
        return cleanInput.length() >= 9 && !cleanOrder.isEmpty() && cleanInput.equals(cleanOrder);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
