package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.config.BankConfig;
import com.shopduck.model.AdminNotification;
import com.shopduck.service.NotificationService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/api/admin-notifications")
public class AdminNotificationServlet extends HttpServlet {

    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        List<AdminNotification> list = NotificationService.getRecentNotifications();
        int unread = NotificationService.getUnreadCount();

        JsonObject json = new JsonObject();
        json.addProperty("success", true);
        json.addProperty("unreadCount", unread);
        json.add("notifications", gson.toJsonTree(list));

        out.print(gson.toJson(json));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject json = new JsonObject();

        String action = request.getParameter("action");

        if ("mark-all-read".equalsIgnoreCase(action)) {
            NotificationService.markAllAsRead();
            json.addProperty("success", true);
            json.addProperty("message", "Đã đánh dấu tất cả thông báo là đã đọc");
        } else if ("mark-read".equalsIgnoreCase(action)) {
            String id = request.getParameter("id");
            NotificationService.markAsRead(id);
            json.addProperty("success", true);
        } else if ("simulate-payment".equalsIgnoreCase(action)) {
            String code = request.getParameter("code");
            if (code == null || code.isBlank()) {
                code = "DH" + (int)(100000 + Math.random() * 900000);
            }
            BigDecimal amount = new BigDecimal("31000");
            AdminNotification n = NotificationService.addPaymentNotification(
                    code.trim().toUpperCase(),
                    amount,
                    BankConfig.BANK_NAME,
                    BankConfig.ACCOUNT_NUMBER
            );
            json.addProperty("success", true);
            json.addProperty("orderCode", code);
            json.addProperty("message", "Đã mô phỏng nhận tiền thành công!");
            json.add("notification", gson.toJsonTree(n));
        } else {
            json.addProperty("success", false);
            json.addProperty("message", "Hành động không hợp lệ");
        }

        out.print(gson.toJson(json));
    }
}
