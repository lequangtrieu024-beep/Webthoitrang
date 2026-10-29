package com.shopduck.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Trang chính sách / hỗ trợ — /policy?topic=shipping|returns|faq
 * topic mặc định: shipping (Chính sách vận chuyển)
 */
@WebServlet("/policy")
public class PolicyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String topic = request.getParameter("topic");

        if (topic == null || topic.isBlank()) {
            topic = "shipping";
        }

        // Chỉ cho phép 3 topic hợp lệ, chống tham số lạ
        if (!"shipping".equals(topic) && !"returns".equals(topic) && !"faq".equals(topic)) {
            topic = "shipping";
        }

        request.setAttribute("topic", topic);

        request.getRequestDispatcher("/policy.jsp").forward(request, response);
    }
}