package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Order;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;

@WebServlet("/momo-ipn")
public class MoMoIPNServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }

        System.out.println("=== MOMO IPN RECEIVED ===\n" + sb);

        try {
            JsonObject json = gson.fromJson(sb.toString(), JsonObject.class);
            if (json != null && json.has("orderId") && json.has("resultCode")) {
                String orderId = json.get("orderId").getAsString();
                int resultCode = json.get("resultCode").getAsInt();

                if (resultCode == 0 || resultCode == 9000) {
                    Order order = orderDAO.getOrderByCode(orderId);
                    if (order != null) {
                        orderDAO.updateOrderStatus(order.getId(), "processing");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // MoMo yêu cầu phản hồi HTTP 204 No Content
        response.setStatus(HttpServletResponse.SC_NO_CONTENT);
    }
}
