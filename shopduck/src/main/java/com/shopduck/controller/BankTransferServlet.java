package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.config.BankConfig;
import com.shopduck.service.BankService;
import com.shopduck.service.BankService.BankCheckResult;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet(name = "BankTransferServlet", urlPatterns = {"/api/bank-status", "/api/bank-webhook"})
public class BankTransferServlet extends HttpServlet {

    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject json = new JsonObject();

        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            json.addProperty("success", false);
            json.addProperty("message", "Thiếu mã đơn hàng");
            out.print(gson.toJson(json));
            return;
        }

        // TỰ ĐỘNG KIỂM TRA ĐƠN HÀNG VÀ GIAO DỊCH MB BANK
        BankCheckResult checkResult = BankService.checkOrderPayment(code.trim());

        json.addProperty("success", checkResult.success);
        json.addProperty("orderCode", checkResult.orderCode != null ? checkResult.orderCode : code.trim().toUpperCase());
        json.addProperty("status", checkResult.status);
        json.addProperty("isPaid", checkResult.isPaid);
        json.addProperty("autoDetected", checkResult.autoDetected);
        json.addProperty("sepayConfigured", BankConfig.isSepayConfigured());
        json.addProperty("message", checkResult.message);

        if (checkResult.transactionId != null) {
            json.addProperty("transactionId", checkResult.transactionId);
        }
        if (checkResult.amount != null) {
            json.addProperty("amount", checkResult.amount);
        }
        if (checkResult.transactionDate != null) {
            json.addProperty("transactionDate", checkResult.transactionDate);
        }

        json.addProperty("bankName", BankConfig.BANK_NAME);
        json.addProperty("accountNumber", BankConfig.ACCOUNT_NUMBER);
        json.addProperty("accountName", BankConfig.ACCOUNT_NAME);

        out.print(gson.toJson(json));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject json = new JsonObject();

        String path = request.getServletPath();

        // 1. CLIENT GỌI XÁC NHẬN HOẶC GIẢ LẬP / CẤU HÌNH TOKEN
        if ("/api/bank-status".equals(path)) {
            String code = request.getParameter("code");
            String action = request.getParameter("action");

            // Lưu token SePay trực tiếp từ giao diện (không cần restart server)
            if ("save-token".equalsIgnoreCase(action)) {
                String token = request.getParameter("token");
                if (token != null && !token.trim().isEmpty()) {
                    BankConfig.setSepayApiToken(token.trim());
                    json.addProperty("success", true);
                    json.addProperty("sepayConfigured", true);
                    json.addProperty("message", "Đã kích hoạt SePay API Token thành công!");
                } else {
                    json.addProperty("success", false);
                    json.addProperty("message", "Token không được để trống");
                }
                out.print(gson.toJson(json));
                return;
            }

            // Kiểm tra kết nối SePay trực tiếp
            if ("test-sepay".equalsIgnoreCase(action)) {
                String token = request.getParameter("token");
                if (token == null || token.trim().isEmpty()) {
                    token = BankConfig.SEPAY_API_TOKEN;
                }
                JsonObject testResult = BankService.testSepayConnection(token);
                out.print(gson.toJson(testResult));
                return;
            }

            if (code == null || code.trim().isEmpty()) {
                json.addProperty("success", false);
                json.addProperty("message", "Thiếu mã đơn hàng");
                out.print(gson.toJson(json));
                return;
            }

            // Xác nhận hoặc Giả lập thanh toán
            if ("confirm".equalsIgnoreCase(action) || "simulate".equalsIgnoreCase(action)) {
                BankCheckResult confirmResult = BankService.confirmOrder(code.trim());
                json.addProperty("success", confirmResult.success);
                json.addProperty("orderCode", confirmResult.orderCode);
                json.addProperty("status", confirmResult.status);
                json.addProperty("isPaid", confirmResult.isPaid);
                json.addProperty("autoDetected", "simulate".equalsIgnoreCase(action));
                json.addProperty("message", confirmResult.message);
                out.print(gson.toJson(json));
                return;
            }

            // Mặc định kiểm tra
            BankCheckResult defaultCheck = BankService.checkOrderPayment(code.trim());
            json.addProperty("success", defaultCheck.success);
            json.addProperty("orderCode", defaultCheck.orderCode);
            json.addProperty("status", defaultCheck.status);
            json.addProperty("isPaid", defaultCheck.isPaid);
            json.addProperty("autoDetected", defaultCheck.autoDetected);
            json.addProperty("sepayConfigured", BankConfig.isSepayConfigured());
            json.addProperty("message", defaultCheck.message);
            out.print(gson.toJson(json));
            return;
        }

        // 2. WEBHOOK TỰ ĐỘNG TỪ SEPAY / CASSO / MB BANK
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }

        String rawBody = sb.toString();
        String paramCode = request.getParameter("code");

        BankCheckResult webhookResult = BankService.processWebhook(rawBody, paramCode);

        json.addProperty("success", webhookResult.success);
        json.addProperty("orderCode", webhookResult.orderCode);
        json.addProperty("isPaid", webhookResult.isPaid);
        json.addProperty("message", webhookResult.message);

        out.print(gson.toJson(json));
    }
}
