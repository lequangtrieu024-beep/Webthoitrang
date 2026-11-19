package com.shopduck.controller;

import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Order;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/momo-callback")
public class MoMoCallbackServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        String orderId = request.getParameter("orderId");
        String amount = request.getParameter("amount");
        String transId = request.getParameter("transId");
        String resultCode = request.getParameter("resultCode");
        String message = request.getParameter("message");

        System.out.println("=== MOMO CALLBACK RECEIVED ===");
        System.out.println("orderId: " + orderId + ", resultCode: " + resultCode + ", transId: " + transId + ", message: " + message);

        if (orderId == null || orderId.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/checkout");
            return;
        }

        // Kiểm tra kết quả thanh toán
        // resultCode = 0 hoặc 9000 là thành công theo chuẩn MoMo
        boolean isSuccess = "0".equals(resultCode) || "9000".equals(resultCode);

        if (isSuccess) {
            Order order = orderDAO.getOrderByCode(orderId);
            if (order != null) {
                // Cập nhật trạng thái đơn hàng sang đã thanh toán (processing - Đang xử lý)
                orderDAO.updateOrderStatus(order.getId(), "processing");
                session.setAttribute("lastWalletTxnId", "MOMO-" + (transId != null ? transId : System.currentTimeMillis()));
                session.setAttribute("lastDeductedAmount", amount != null ? Double.parseDouble(amount) : order.getTotalAmount().doubleValue());
                session.setAttribute("momoPaySuccess", true);
            }

            response.sendRedirect(request.getContextPath() + "/order-success?code=" + orderId);
        } else {
            String errorMsg = (message != null && !message.isBlank()) ? message : "Giao dịch qua MoMo không thành công hoặc bạn đã hủy giao dịch.";
            response.sendRedirect(request.getContextPath() + "/checkout?momoError=" + URLEncoder.encode(errorMsg, StandardCharsets.UTF_8));
        }
    }
}
