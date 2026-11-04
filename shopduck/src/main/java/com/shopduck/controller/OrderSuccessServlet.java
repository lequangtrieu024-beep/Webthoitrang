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

@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String code = request.getParameter("code");

        if (code != null && !code.trim().isEmpty()) {
            Order order = orderDAO.getOrderByCode(code.trim());
            if (order != null) {
                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                request.setAttribute("order", order);
                request.setAttribute("details", details);
            }
        }

        request.setAttribute("bankAccount", new com.shopduck.dao.BankAccountDAO().getActive());
        request.getRequestDispatcher("/order-success.jsp").forward(request, response);
    }
}
