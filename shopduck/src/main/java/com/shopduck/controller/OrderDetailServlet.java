package com.shopduck.controller;

import com.shopduck.dao.OrderDetailDAO;
import com.shopduck.model.OrderDetail;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/order-details")
public class OrderDetailServlet extends HttpServlet {

    private OrderDetailDAO orderDetailDAO;

    @Override
    public void init() {
        orderDetailDAO = new OrderDetailDAO();
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String rawOrderId = request.getParameter("orderId");
        int orderId;
        try {
            orderId = Integer.parseInt(rawOrderId != null ? rawOrderId.trim() : "");
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.setContentType("application/json; charset=UTF-8");
            response.getWriter().write("{\"success\":false,\"message\":\"Mã đơn hàng không hợp lệ\"}");
            return;
        }

        List<OrderDetail> details = orderDetailDAO.getByOrderId(orderId);

        response.setContentType("application/json; charset=UTF-8");

        StringBuilder json = new StringBuilder("[");

        for (int i = 0; i < details.size(); i++) {

            OrderDetail d = details.get(i);

            if (i > 0) json.append(",");

            json.append("{")
                .append("\"id\":").append(d.getId()).append(",")
                .append("\"productId\":").append(d.getProductId()).append(",")
                .append("\"productName\":\"").append(escape(d.getProductName())).append("\",")
                .append("\"productImage\":\"").append(escape(d.getProductImage())).append("\",")
                .append("\"size\":\"").append(escape(d.getSize())).append("\",")
                .append("\"color\":\"").append(escape(d.getColor())).append("\",")
                .append("\"quantity\":").append(d.getQuantity()).append(",")
                .append("\"price\":").append(d.getPrice()).append(",")
                .append("\"subtotal\":").append(d.getSubtotal())
                .append("}");
        }

        json.append("]");

        response.getWriter().write(json.toString());
    }

    private String escape(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}