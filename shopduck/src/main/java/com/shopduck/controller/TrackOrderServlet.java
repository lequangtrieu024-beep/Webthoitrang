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
            orderCode = orderCode.trim().toUpperCase();
            if (!orderCode.startsWith("DH") && orderCode.matches("\\d+")) {
                orderCode = "DH" + orderCode;
            }

            Order order = orderDAO.getOrderByCode(orderCode);

            if (order != null) {
                // Nếu người dùng nhập thêm số điện thoại thì đối chiếu
                if (phone != null && !phone.isBlank()) {
                    String cleanInputPhone = phone.replaceAll("\\D", "");
                    String orderPhone = order.getCustomerPhone() != null ? order.getCustomerPhone().replaceAll("\\D", "") : "";
                    if (!cleanInputPhone.isEmpty() && !orderPhone.isEmpty() && !orderPhone.endsWith(cleanInputPhone) && !cleanInputPhone.endsWith(orderPhone)) {
                        request.setAttribute("errorMessage", "Số điện thoại không khớp với thông tin đơn hàng này.");
                        request.getRequestDispatcher("/track-order.jsp").forward(request, response);
                        return;
                    }
                }

                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                order.setOrderDetails(details);
                request.setAttribute("order", order);
            } else {
                request.setAttribute("errorMessage", "Không tìm thấy đơn hàng với mã \"" + orderCode + "\". Vui lòng kiểm tra lại!");
            }
        }

        request.setAttribute("searchOrderCode", orderCode);
        request.setAttribute("searchPhone", phone);
        request.getRequestDispatcher("/track-order.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
