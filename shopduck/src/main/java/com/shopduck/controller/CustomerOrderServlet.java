package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.dao.OrderDAO;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.Customer;
import com.shopduck.model.CustomerMessage;
import com.shopduck.model.Order;
import com.shopduck.service.NotificationService;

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

    private OrderDAO orderDAO;
    private ReviewDAO reviewDAO;

    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
        reviewDAO = new ReviewDAO();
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
            // QUY TẮC: Khi đang giao hàng thì KHÔNG ĐƯỢC HỦY ĐƠN
            if ("shipping".equals(currentStatus)) {
                out.write("{\"success\": false, \"message\": \"Đơn hàng đang trong quá trình vận chuyển (Chờ giao hàng), không thể hủy!\"}");
                return;
            }

            // QUY TẮC: Cho phép hủy đơn khi đơn hàng chưa vận chuyển (pending hoặc processing)
            if (!"pending".equals(currentStatus) && !"processing".equals(currentStatus)) {
                out.write("{\"success\": false, \"message\": \"Chỉ có thể hủy đơn hàng khi đơn hàng chưa vận chuyển (Chờ xác nhận hoặc Chờ lấy hàng)!\"}");
                return;
            }

            String reason = request.getParameter("reason");
            if (reason == null || reason.isBlank()) {
                reason = "Khách hàng đổi ý / muốn hủy đơn";
            } else {
                reason = reason.trim();
            }

            CustomerDAO custDao = new CustomerDAO();
            String payment = order.getPaymentMethod() != null ? order.getPaymentMethod().toUpperCase() : "COD";
            // Chỉ những đơn đã thực sự được xác nhận thanh toán (processing) mới phát sinh nghiệp vụ hoàn tiền
            boolean wasActuallyPaid = "processing".equals(currentStatus);
            // Chỉ hoàn vào ví nội bộ khi đơn hàng thực sự có bút toán trừ ví (DEBIT ORDER_PAYMENT) trong wallet_transactions
            boolean paidViaInternalWallet = wasActuallyPaid && custDao.hasWalletPaymentForOrder(customerId, order.getCode());
            boolean paidViaExternalGateway = wasActuallyPaid && !paidViaInternalWallet && !"COD".equalsIgnoreCase(payment);

            String reasonRecord;
            if (paidViaInternalWallet) {
                reasonRecord = "HỦY ĐƠN (Đã TT qua Ví liên kết) - ĐÃ HOÀN VÀO SỔ CÁI VÍ: " + reason;
            } else if (paidViaExternalGateway) {
                reasonRecord = "HỦY ĐƠN (Đã TT qua " + payment + ") - CẦN HOÀN TIỀN: " + reason;
            } else if ("COD".equalsIgnoreCase(payment)) {
                reasonRecord = "Hủy đơn COD: " + reason;
            } else {
                reasonRecord = "Hủy đơn chưa thanh toán (" + payment + "): " + reason;
            }

            boolean ok = orderDAO.cancelOrder(orderId, customerId, reasonRecord);
            if (ok) {
                Customer customer = custDao.getCustomerById(customerId);
                String cName = (customer != null && customer.getFullName() != null)
                        ? customer.getFullName()
                        : (String) session.getAttribute("fullName");
                if (cName == null || cName.isBlank()) {
                    cName = "Quý khách";
                }
                String cPhone = (customer != null && customer.getPhone() != null)
                        ? customer.getPhone()
                        : (String) session.getAttribute("phone");
                String cEmail = (customer != null) ? customer.getEmail() : null;

                if (paidViaInternalWallet) {
                    // HOÀN TIỀN NGUYÊN TỬ & IDEMPOTENT QUA BẢNG SỔ CÁI wallet_transactions
                    double refundAmount = order.getTotalAmount() != null ? order.getTotalAmount().doubleValue() : 0.0;
                    double newBalance = custDao.refundOrderToWallet(customerId, order.getCode());
                    if (newBalance >= 0) {
                        session.setAttribute("walletBalance", newBalance);
                    }

                    java.text.NumberFormat nf = java.text.NumberFormat.getInstance(new java.util.Locale("vi", "VN"));
                    String formattedAmount = nf.format(refundAmount) + "₫";

                    // Thông báo đến Admin
                    NotificationService.addRefundNotification(
                            order.getCode(),
                            order.getTotalAmount(),
                            cName,
                            cPhone,
                            "Ví liên kết (Đã hoàn tự động " + formattedAmount + " vào Ví)",
                            reason
                    );

                    // Gửi tin nhắn tự động từ Admin xác nhận đã hoàn tiền vào ví
                    String adminAutoMessage = "Chào " + cName + " ạ! Em là Quản trị viên ShopDuck.\n"
                            + "Hệ thống ghi nhận bạn vừa hủy đơn hàng #" + order.getCode() + " (thanh toán qua Ví liên kết).\n"
                            + "Toàn bộ số tiền " + formattedAmount + " đã được hoàn trực tiếp vào Ví của bạn.\n"
                            + "Bạn có thể kiểm tra lại số dư Ví trong tài khoản bất kỳ lúc nào nhé! Cảm ơn bạn rất nhiều ạ ❤️";

                    try {
                        CustomerMessage autoMsg = new CustomerMessage();
                        autoMsg.setConversationId("conv_cust_" + customerId);
                        autoMsg.setCustomerId(customerId);
                        autoMsg.setCustomerName(cName);
                        autoMsg.setCustomerEmail(cEmail);
                        autoMsg.setCustomerPhone(cPhone);
                        autoMsg.setSenderType("admin");
                        autoMsg.setMessage(adminAutoMessage);
                        autoMsg.setStatus("unread");
                        new CustomerMessageDAO().addMessage(autoMsg);
                    } catch (Exception ex) {
                        ex.printStackTrace();
                    }

                    String json = "{"
                            + "\"success\": true,"
                            + "\"isQrRefund\": false,"
                            + "\"isWalletRefund\": true,"
                            + "\"refundAmount\": \"" + escapeJson(formattedAmount) + "\","
                            + "\"orderCode\": \"" + escapeJson(order.getCode()) + "\","
                            + "\"customerName\": \"" + escapeJson(cName) + "\","
                            + "\"message\": \"Hủy đơn hàng thành công! Số tiền " + escapeJson(formattedAmount) + " đã được hoàn vào Ví của bạn.\""
                            + "}";
                    out.write(json);

                } else if (paidViaExternalGateway) {
                    // NẾU ĐƠN HÀNG ĐÃ THANH TOÁN BẰNG QR NGÂN HÀNG / VIETQR:
                    // Bắn thông báo realtime đến Admin & Quản trị kho
                    NotificationService.addRefundNotification(
                            order.getCode(),
                            order.getTotalAmount(),
                            cName,
                            cPhone,
                            payment,
                            reason
                    );

                    String paymentLabel = "mã QR ngân hàng";
                    if ("BANK".equalsIgnoreCase(payment) || "VIETQR".equalsIgnoreCase(payment)) {
                        paymentLabel = "mã QR VietQR";
                    } else if ("VNPAY".equalsIgnoreCase(payment)) {
                        paymentLabel = "cổng VNPAY QR";
                    } else {
                        paymentLabel = "mã QR (" + payment + ")";
                    }

                    // TỰ ĐỘNG TẠO TIN NHẮN TỪ ADMIN XIN MÃ QR / STK HOÀN TIỀN
                    String adminAutoMessage = "Chào " + cName + " ạ! Em là Quản trị viên ShopDuck.\n"
                            + "Hệ thống ghi nhận bạn vừa hủy đơn hàng #" + order.getCode() + " (đã thanh toán qua " + paymentLabel + ").\n"
                            + "Để Shop có thể hoàn tiền đơn hàng này nhanh nhất, bạn vui lòng gửi lại hình ảnh mã QR hoặc Số tài khoản ngân hàng (Tên ngân hàng, Số TK, Tên chủ tài khoản) vào đây giúp Shop nhé!\n"
                            + "Cảm ơn bạn rất nhiều ạ ❤️";

                    try {
                        CustomerMessage autoMsg = new CustomerMessage();
                        autoMsg.setConversationId("conv_cust_" + customerId);
                        autoMsg.setCustomerId(customerId);
                        autoMsg.setCustomerName(cName);
                        autoMsg.setCustomerEmail(cEmail);
                        autoMsg.setCustomerPhone(cPhone);
                        autoMsg.setSenderType("admin");
                        autoMsg.setMessage(adminAutoMessage);
                        autoMsg.setStatus("unread");
                        new CustomerMessageDAO().addMessage(autoMsg);
                    } catch (Exception ex) {
                        ex.printStackTrace();
                    }

                    String json = "{"
                            + "\"success\": true,"
                            + "\"isQrRefund\": true,"
                            + "\"isWalletRefund\": false,"
                            + "\"orderCode\": \"" + escapeJson(order.getCode()) + "\","
                            + "\"customerName\": \"" + escapeJson(cName) + "\","
                            + "\"adminMessage\": \"" + escapeJson(adminAutoMessage) + "\","
                            + "\"message\": \"Hủy đơn hàng thành công! Quản trị viên ShopDuck đã gửi lời nhắn yêu cầu mã QR hoàn tiền đến bạn.\""
                            + "}";
                    out.write(json);
                } else {
                    out.write("{\"success\": true, \"isQrRefund\": false, \"isWalletRefund\": false, \"message\": \"Hủy đơn hàng thành công! Số lượng sản phẩm đã được tự động hoàn lại kho.\"}");
                }
            } else {
                out.write("{\"success\": false, \"message\": \"Không thể hủy đơn hàng. Vui lòng thử lại sau!\"}");
            }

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
