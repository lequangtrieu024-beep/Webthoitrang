package com.shopduck.controller;

import com.shopduck.dao.OrderDAO;
import com.shopduck.dao.OrderDetailDAO;
import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Set;

@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã đơn hàng.");
            return;
        }

        String normalizedCode = code.trim().toUpperCase();
        Order order = orderDAO.getOrderByCode(normalizedCode);
        if (order == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Không tìm thấy đơn hàng hoặc bạn không có quyền xem.");
            return;
        }

        HttpSession session = request.getSession(false);
        if (!isAuthorizedToViewOrder(session, order)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập thông tin đơn hàng này.");
            return;
        }

        List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
        request.setAttribute("order", order);
        request.setAttribute("details", details);
        request.setAttribute("bankAccount", new com.shopduck.dao.BankAccountDAO().getActive());
        request.getRequestDispatcher("/order-success.jsp").forward(request, response);
    }

    @SuppressWarnings("unchecked")
    public static boolean isAuthorizedToViewOrder(HttpSession session, Order order) {
        if (session == null || order == null) {
            return false;
        }
        Object custIdObj = session.getAttribute("customerId");
        if (custIdObj instanceof Integer customerId && customerId > 0 && order.getCustomerId() == customerId) {
            return true;
        }
        Object authorizedObj = session.getAttribute("authorizedOrderCodes");
        if (authorizedObj instanceof Set<?> authorizedCodes && order.getCode() != null) {
            return authorizedCodes.contains(order.getCode().trim().toUpperCase());
        }
        return false;
    }
}
