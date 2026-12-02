package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.dao.OrderDAO;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.Order;
import com.shopduck.service.OrderService;
import com.shopduck.service.OrderService.CancelOrderResult;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;

@WebServlet({"/customer/orders", "/my-orders"})
public class CustomerOrderServlet extends HttpServlet {

    private static final Gson GSON = new Gson();
    private OrderDAO orderDAO;
    private ReviewDAO reviewDAO;
    private OrderService orderService;

    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
        reviewDAO = new ReviewDAO();
        orderService = new OrderService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Object customerIdObj = (session != null) ? session.getAttribute("customerId") : null;

        // Nếu chưa đăng nhập, chuyển hướng đến trang đăng nhập
        if (customerIdObj == null) {
            String redirectUrl = request.getContextPath() + "/customer/orders";
            response.sendRedirect(request.getContextPath() + "/login?redirect="
                    + URLEncoder.encode(redirectUrl, StandardCharsets.UTF_8));
            return;
        }

        int customerId = (Integer) customerIdObj;

        // Lấy tất cả đơn hàng kèm chi tiết sản phẩm của khách hàng
        List<Order> allOrders = orderDAO.getOrdersByCustomerId(customerId);

        // Đếm theo từng trạng thái để làm badge trên các tab
        int countPending = 0;
        int countProcessing = 0;
        int countShipping = 0;
        int countCompleted = 0;
        int countReturning = 0;
        int countReturned = 0;
        int countCancelled = 0;

        for (Order o : allOrders) {
            String st = o.getStatus() != null ? o.getStatus().toLowerCase() : "";
            switch (st) {
                case "pending" -> countPending++;
                case "processing" -> countProcessing++;
                case "shipping" -> countShipping++;
                case "completed" -> countCompleted++;
                case "returning" -> countReturning++;
                case "returned" -> countReturned++;
                case "cancelled" -> countCancelled++;
            }
        }

        // Lọc theo trạng thái tab nếu có
        String statusFilter = request.getParameter("status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "all";
        } else {
            statusFilter = statusFilter.trim().toLowerCase();
        }

        List<Order> displayOrders = new ArrayList<>();
        if ("all".equals(statusFilter)) {
            displayOrders = allOrders;
        } else {
            for (Order o : allOrders) {
                if (statusFilter.equalsIgnoreCase(o.getStatus())) {
                    displayOrders.add(o);
                }
            }
        }

        request.setAttribute("orders", displayOrders);
        request.setAttribute("currentStatus", statusFilter);
        request.setAttribute("totalCount", allOrders.size());
        request.setAttribute("pendingCount", countPending);
        request.setAttribute("processingCount", countProcessing);
        request.setAttribute("shippingCount", countShipping);
        request.setAttribute("completedCount", countCompleted);
        request.setAttribute("returningCount", countReturning);
        request.setAttribute("returnedCount", countReturned);
        request.setAttribute("cancelledCount", countCancelled);

        Set<String> reviewedKeys = reviewDAO.getReviewedKeysByCustomer(customerId);
        request.setAttribute("reviewedKeys", reviewedKeys);

        request.getRequestDispatcher("/customer/orders.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        Object customerIdObj = (session != null) ? session.getAttribute("customerId") : null;

        if (customerIdObj == null) {
            out.write("{\"success\": false, \"message\": \"Vui lòng đăng nhập để thực hiện thao tác này!\"}");
            return;
        }

        int customerId = (Integer) customerIdObj;
        String action = request.getParameter("action");
        String orderIdStr = request.getParameter("orderId");

        if (orderIdStr == null || orderIdStr.isBlank()) {
            out.write("{\"success\": false, \"message\": \"Thiếu thông tin mã đơn hàng!\"}");
            return;
        }

        int orderId;
        try {
            orderId = Integer.parseInt(orderIdStr.trim());
        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"Mã đơn hàng không hợp lệ!\"}");
            return;
        }

        Order order = orderDAO.getOrderById(orderId);
        if (order == null || order.getCustomerId() != customerId) {
            out.write("{\"success\": false, \"message\": \"Đơn hàng không tồn tại hoặc không thuộc về bạn!\"}");
            return;
        }

        String currentStatus = (order.getStatus() != null) ? order.getStatus().toLowerCase() : "";

        if ("cancel".equalsIgnoreCase(action)) {
            CancelOrderResult res = orderService.cancelCustomerOrder(customerId, order, request.getParameter("reason"));
            if (res.isWalletRefund && res.newWalletBalance >= 0) {
                session.setAttribute("walletBalance", res.newWalletBalance);
            }
            JsonObject json = new JsonObject();
            json.addProperty("success", res.success);
            json.addProperty("isQrRefund", res.isQrRefund);
            json.addProperty("isWalletRefund", res.isWalletRefund);
            if (res.formattedAmount != null) {
                json.addProperty("refundAmount", res.formattedAmount);
            }
            if (res.orderCode != null) {
                json.addProperty("orderCode", res.orderCode);
            }
            if (res.customerName != null) {
                json.addProperty("customerName", res.customerName);
            }
            if (res.adminMessage != null) {
                json.addProperty("adminMessage", res.adminMessage);
            }
            json.addProperty("message", res.message);
            out.write(GSON.toJson(json));

        } else if ("return".equalsIgnoreCase(action)) {
            // QUY TẮC: Khi hoàn thành có thể hoàn đơn hàng
            if (!"completed".equals(currentStatus)) {
                out.write("{\"success\": false, \"message\": \"Chỉ có thể yêu cầu hoàn đơn khi đơn hàng đã Hoàn thành!\"}");
                return;
            }

            String reason = request.getParameter("reason");
            String bankName = request.getParameter("bankName");
            String accountNumber = request.getParameter("accountNumber");
            String accountName = request.getParameter("accountName");

            if (reason == null || reason.isBlank()) {
                reason = "Khách hàng yêu cầu hoàn trả";
            }

            if (bankName == null || bankName.isBlank() || accountNumber == null || accountNumber.isBlank() || accountName == null || accountName.isBlank()) {
                out.write("{\"success\": false, \"message\": \"Vui lòng cung cấp đầy đủ thông tin tài khoản ngân hàng để nhận tiền hoàn!\"}");
                return;
            }

            boolean ok = orderDAO.returnOrder(orderId, customerId, reason.trim(), bankName.trim(), accountNumber.trim(), accountName.trim().toUpperCase());
            if (ok) {
                out.write("{\"success\": true, \"message\": \"Gửi yêu cầu hoàn đơn thành công! Đơn hàng đang ở trạng thái 'Chờ đơn hoàn về'. Tiền sẽ được hoàn về tài khoản ngân hàng của bạn ngay khi shop nhận lại kiện hàng.\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"Không thể gửi yêu cầu hoàn đơn. Vui lòng thử lại sau!\"}");
            }

        } else if ("update_info".equalsIgnoreCase(action)) {
            // QUY TẮC: Đổi thông tin giao hàng & thanh toán khi đơn còn Chờ xác nhận
            if (!"pending".equals(currentStatus)) {
                out.write("{\"success\": false, \"message\": \"Chỉ có thể thay đổi thông tin khi đơn hàng đang Chờ xác nhận!\"}");
                return;
            }

            String newFullName = request.getParameter("fullName");
            String newAddress = request.getParameter("address");
            String newPhone = request.getParameter("phone");
            String newPayment = request.getParameter("paymentMethod");

            if (newAddress == null || newAddress.isBlank()) {
                out.write("{\"success\": false, \"message\": \"Địa chỉ nhận hàng không được để trống!\"}");
                return;
            }

            if (newPayment == null || newPayment.isBlank()) {
                newPayment = order.getPaymentMethod();
            }

            boolean ok = orderDAO.updateOrderShippingAndPayment(orderId, customerId, newAddress.trim(), newPayment.trim(), newPhone, newFullName);
            if (ok) {
                if (newFullName != null && !newFullName.isBlank()) {
                    session.setAttribute("fullName", newFullName.trim());
                    session.setAttribute("customerName", newFullName.trim());
                }
                if (newPhone != null && !newPhone.isBlank()) {
                    session.setAttribute("phone", newPhone.trim());
                }
                out.write("{\"success\": true, \"message\": \"Cập nhật thông tin nhận hàng & phương thức thanh toán thành công!\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"Không thể cập nhật thông tin đơn hàng. Vui lòng thử lại!\"}");
            }

        } else if ("confirm_received".equalsIgnoreCase(action)) {
            // QUY TẮC: Khách hàng xác nhận đã nhận hàng (chuyển sang completed để đánh giá sản phẩm)
            if (!"shipping".equals(currentStatus) && !"processing".equals(currentStatus)) {
                out.write("{\"success\": false, \"message\": \"Chỉ có thể xác nhận đã nhận hàng khi đơn hàng đang trong quá trình vận chuyển!\"}");
                return;
            }

            boolean ok = orderDAO.updateOrderStatus(orderId, "completed");
            if (ok) {
                out.write("{\"success\": true, \"message\": \"Xác nhận đã nhận hàng thành công! Đơn hàng đã hoàn thành, bạn có thể đánh giá sản phẩm ngay bây giờ ❤️\", \"orderId\": " + orderId + "}");
            } else {
                out.write("{\"success\": false, \"message\": \"Không thể cập nhật trạng thái đơn hàng. Vui lòng thử lại sau!\"}");
            }

        } else {
            out.write("{\"success\": false, \"message\": \"Thao tác không hợp lệ!\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", "\\r")
                .replace("\n", "\\n")
                .replace("\t", "\\t");
    }
}
