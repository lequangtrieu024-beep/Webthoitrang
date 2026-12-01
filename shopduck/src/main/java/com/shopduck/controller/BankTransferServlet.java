package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.config.BankConfig;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Customer;
import com.shopduck.model.Order;
import com.shopduck.service.BankService;
import com.shopduck.service.BankService.BankCheckResult;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.BufferedReader;
import java.io.IOException;

@WebServlet(name = "BankTransferServlet", urlPatterns = {"/api/bank-status", "/api/bank-webhook"})
public class BankTransferServlet extends HttpServlet {

    private static final int MAX_WEBHOOK_BODY_CHARS = 65_536;

    private final Gson gson = new Gson();
    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        if (!"/api/bank-status".equals(request.getServletPath())) {
            writeError(response, HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Phương thức không được hỗ trợ.");
            return;
        }

        Integer customerId = getAuthenticatedCustomerId(request.getSession(false));
        if (customerId == null) {
            writeError(response, HttpServletResponse.SC_UNAUTHORIZED, "Vui lòng đăng nhập để kiểm tra trạng thái đơn hàng.");
            return;
        }

        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            writeError(response, HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã đơn hàng.");
            return;
        }

        Order order = orderDAO.getOrderByCode(code.trim().toUpperCase());
        if (order == null || order.getCustomerId() != customerId) {
            writeError(response, HttpServletResponse.SC_FORBIDDEN, "Không tìm thấy đơn hàng hoặc bạn không có quyền truy cập.");
            return;
        }

        BankCheckResult checkResult = BankService.checkOrderPayment(order);
        writeCheckResult(response, checkResult);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String path = request.getServletPath();

        if ("/api/bank-status".equals(path)) {
            handleBankStatusPost(request, response);
            return;
        }

        if ("/api/bank-webhook".equals(path)) {
            handleBankWebhook(request, response);
            return;
        }

        writeError(response, HttpServletResponse.SC_NOT_FOUND, "Endpoint không hợp lệ.");
    }

    private void handleBankStatusPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String action = request.getParameter("action");

        // Xóa hoàn toàn confirm / save-token / test-sepay khỏi /api/bank-status.
        // Chỉ cho phép simulate khi cờ dev được bật tường minh ở môi trường phát triển VÀ đúng chủ đơn hàng.
        if (!BankConfig.isDevSimulateEnabled() || !"simulate".equalsIgnoreCase(action)) {
            writeError(response, HttpServletResponse.SC_FORBIDDEN, "Thao tác không được phép.");
            return;
        }

        Integer customerId = getAuthenticatedCustomerId(request.getSession(false));
        if (customerId == null) {
            writeError(response, HttpServletResponse.SC_UNAUTHORIZED, "Vui lòng đăng nhập.");
            return;
        }

        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            writeError(response, HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã đơn hàng.");
            return;
        }

        Order order = orderDAO.getOrderByCode(code.trim().toUpperCase());
        if (order == null || order.getCustomerId() != customerId) {
            writeError(response, HttpServletResponse.SC_FORBIDDEN, "Không tìm thấy đơn hàng hoặc bạn không có quyền truy cập.");
            return;
        }

        BankCheckResult simResult = BankService.simulateOrderInDevMode(order);
        writeCheckResult(response, simResult);
    }

    private void handleBankWebhook(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String authHeader = request.getHeader("Authorization");
        String secureTokenHeader = request.getHeader("secure-token");

        if (!BankService.verifyWebhookAuth(authHeader, secureTokenHeader)) {
            writeError(response, HttpServletResponse.SC_UNAUTHORIZED, "Xác thực webhook không hợp lệ.");
            return;
        }

        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            char[] buf = new char[4096];
            int read;
            while ((read = reader.read(buf)) != -1) {
                if (sb.length() + read > MAX_WEBHOOK_BODY_CHARS) {
                    writeError(response, HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE, "Payload webhook vượt quá giới hạn cho phép.");
                    return;
                }
                sb.append(buf, 0, read);
            }
        }

        BankCheckResult webhookResult = BankService.processWebhook(sb.toString());
        response.setStatus(webhookResult.httpStatus > 0 ? webhookResult.httpStatus : HttpServletResponse.SC_OK);

        JsonObject json = new JsonObject();
        json.addProperty("success", webhookResult.success);
        if (webhookResult.orderCode != null) {
            json.addProperty("orderCode", webhookResult.orderCode);
        }
        json.addProperty("isPaid", webhookResult.isPaid);
        json.addProperty("message", webhookResult.message);
        response.getWriter().print(gson.toJson(json));
    }

    private Integer getAuthenticatedCustomerId(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object idObj = session.getAttribute("customerId");
        if (idObj instanceof Integer id && id > 0) {
            return id;
        }
        Object custObj = session.getAttribute("customer");
        if (custObj instanceof Customer customer && customer.getId() > 0) {
            return customer.getId();
        }
        return null;
    }

    private void writeCheckResult(HttpServletResponse response, BankCheckResult result) throws IOException {
        response.setStatus(result.httpStatus > 0 ? result.httpStatus : HttpServletResponse.SC_OK);
        JsonObject json = new JsonObject();
        json.addProperty("success", result.success);
        if (result.orderCode != null) {
            json.addProperty("orderCode", result.orderCode);
        }
        if (result.status != null) {
            json.addProperty("status", result.status);
        }
        json.addProperty("isPaid", result.isPaid);
        json.addProperty("autoDetected", result.autoDetected);
        json.addProperty("message", result.message);
        if (result.transactionId != null && !result.transactionId.isEmpty()) {
            json.addProperty("transactionId", result.transactionId);
        }
        if (result.amount != null) {
            json.addProperty("amount", result.amount);
        }
        if (result.transactionDate != null && !result.transactionDate.isEmpty()) {
            json.addProperty("transactionDate", result.transactionDate);
        }
        response.getWriter().print(gson.toJson(json));
    }

    private void writeError(HttpServletResponse response, int statusCode, String message) throws IOException {
        response.setStatus(statusCode);
        JsonObject json = new JsonObject();
        json.addProperty("success", false);
        json.addProperty("isPaid", false);
        json.addProperty("message", message);
        response.getWriter().print(gson.toJson(json));
    }
}
