package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.model.Customer;
import com.shopduck.model.CustomerMessage;
import com.shopduck.service.BotService;
import com.shopduck.service.NotificationService;
import com.shopduck.service.RateLimitService;
import com.shopduck.util.UploadUtil;
import com.shopduck.util.UploadUtil.BadUploadException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.UUID;

@WebServlet("/customer-chat")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class CustomerMessageServlet extends HttpServlet {

    private final CustomerMessageDAO messageDAO = new CustomerMessageDAO();
    private final CustomerDAO customerDAO = new CustomerDAO();
    private final BotService botService = new BotService();

    private Customer getLoggedInCustomer(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return null;

        Object customerObj = session.getAttribute("customer");
        if (customerObj instanceof Customer) {
            return (Customer) customerObj;
        }

        Object customerIdObj = session.getAttribute("customerId");
        if (customerIdObj instanceof Integer) {
            Customer c = customerDAO.getCustomerById((Integer) customerIdObj);
            if (c != null) {
                session.setAttribute("customer", c);
                return c;
            }
        }
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        String action = request.getParameter("action");

        Customer customer = getLoggedInCustomer(request);

        if ("init".equalsIgnoreCase(action)) {
            // Khởi tạo thông tin phiên chat cho khách hàng
            StringBuilder json = new StringBuilder("{");
            if (customer != null) {
                json.append("\"isLoggedIn\":true,");
                json.append("\"customerId\":").append(customer.getId()).append(",");
                json.append("\"customerName\":").append(escapeJson(customer.getFullName())).append(",");
                json.append("\"customerEmail\":").append(escapeJson(customer.getEmail() != null ? customer.getEmail() : "")).append(",");
                json.append("\"customerPhone\":").append(escapeJson(customer.getPhone() != null ? customer.getPhone() : "")).append(",");
                json.append("\"conversationId\":\"conv_cust_").append(customer.getId()).append("\"");
            } else {
                json.append("\"isLoggedIn\":false,");
                json.append("\"customerId\":null,");
                json.append("\"customerName\":\"Khách vãng lai\",");
                json.append("\"customerEmail\":\"\",");
                json.append("\"customerPhone\":\"\",");
                json.append("\"conversationId\":\"\"");
            }
            json.append("}");
            out.print(json.toString());
            return;
        }

        if ("get".equalsIgnoreCase(action)) {
            String conversationId;
            if (customer != null) {
                // Người dùng đã đăng nhập: BẮT BUỘC chỉ xem hội thoại của chính mình
                conversationId = "conv_cust_" + customer.getId();
            } else {
                // Khách vãng lai: chỉ được phép lấy hội thoại dạng conv_guest_...
                conversationId = request.getParameter("conversationId");
                if (conversationId == null || !conversationId.startsWith("conv_guest_")) {
                    out.print("[]");
                    return;
                }
            }

            // Đánh dấu tin nhắn từ admin đã được khách đọc
            messageDAO.markConversationAsRead(conversationId, "customer");

            List<CustomerMessage> messages = messageDAO.getMessagesByConversation(conversationId);
            out.print(toJsonArray(messages));
            return;
        }

        out.print("[]");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        if ("send".equalsIgnoreCase(action)) {
            String clientIp = request.getRemoteAddr() != null ? request.getRemoteAddr() : "unknown";
            HttpSession chatSession = request.getSession(false);
            String sessionKey = (chatSession != null) ? chatSession.getId() : clientIp;
            if (!RateLimitService.tryConsume("chat:" + clientIp + ":" + sessionKey,
                    RateLimitService.CHATBOT_MAX_REQUESTS,
                    RateLimitService.CHATBOT_WINDOW_MS)) {
                response.setStatus(429);
                out.print("{\"success\":false,\"message\":\"Bạn gửi tin nhắn quá nhanh. Vui lòng đợi ít phút rồi thử lại!\"}");
                return;
            }

            Customer customer = getLoggedInCustomer(request);

            String conversationId;
            Integer customerId;
            String customerName;
            String customerEmail;
            String customerPhone;
            String messageText = request.getParameter("message");

            // Xử lý upload ảnh mã QR / ảnh chuyển khoản nếu có
            String uploadedImgUrl = null;
            try {
                Part filePart = request.getPart("image");
                if (filePart != null && filePart.getSize() > 0) {
                    String savedName = UploadUtil.saveImage(filePart, "chat_qr_");
                    if (savedName != null) {
                        uploadedImgUrl = request.getContextPath() + "/uploads/images/" + savedName;
                    }
                }
            } catch (BadUploadException bue) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"success\":false,\"message\":" + escapeJson(bue.getMessage()) + "}");
                return;
            } catch (Exception e) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print("{\"success\":false,\"message\":\"Không thể tải ảnh lên. Vui lòng thử lại!\"}");
                return;
            }

            if (uploadedImgUrl != null) {
                if (messageText == null || messageText.isBlank()) {
                    messageText = "![Ảnh mã QR hoàn tiền](" + uploadedImgUrl + ")";
                } else {
                    messageText = messageText.trim() + "\n\n![Ảnh mã QR hoàn tiền](" + uploadedImgUrl + ")";
                }
            }

            if (messageText == null || messageText.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Nội dung tin nhắn không được để trống!\"}");
                return;
            }

            if (customer != null) {
                customerId = customer.getId();
                conversationId = "conv_cust_" + customer.getId(); // Bắt buộc gắn với id tài khoản đang đăng nhập
                customerName = (customer.getFullName() != null && !customer.getFullName().isBlank()) 
                        ? customer.getFullName() 
                        : "Khách hàng #" + customer.getId();
                customerEmail = customer.getEmail();
                customerPhone = customer.getPhone();
            } else {
                customerId = null;
                conversationId = request.getParameter("conversationId");
                if (conversationId == null || !conversationId.startsWith("conv_guest_")) {
                    conversationId = "conv_guest_" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
                }
                customerName = request.getParameter("customerName");
                if (customerName == null || customerName.isBlank()) {
                    customerName = "Khách hàng " + UUID.randomUUID().toString().substring(0, 4).toUpperCase();
                }
                customerEmail = request.getParameter("customerEmail");
                customerPhone = request.getParameter("customerPhone");
            }

            CustomerMessage msg = new CustomerMessage();
            msg.setConversationId(conversationId);
            msg.setCustomerId(customerId);
            msg.setCustomerName(customerName);
            msg.setCustomerEmail(customerEmail);
            msg.setCustomerPhone(customerPhone);
            msg.setSenderType("customer");
            msg.setMessage(messageText.trim());
            msg.setStatus("unread");

            boolean ok = messageDAO.addMessage(msg);
            if (ok) {
                // Tạo thông báo cho Admin
                String snippet = messageText.length() > 50 ? messageText.substring(0, 50) + "..." : messageText;
                NotificationService.addCustomerMessageNotification(customerName, snippet);

                // Bot tự động phản hồi (không phá request nếu bot lỗi)
                CustomerMessage botReply = botService.replyToCustomerMessage(msg, request);

                StringBuilder json = new StringBuilder("{");
                json.append("\"success\":true,");
                json.append("\"conversationId\":\"").append(conversationId).append("\",");
                json.append("\"message\":{");
                json.append("\"id\":").append(msg.getId()).append(",");
                json.append("\"senderType\":\"customer\",");
                json.append("\"message\":").append(escapeJson(msg.getMessage())).append(",");
                json.append("\"time\":").append(escapeJson(msg.getShortTime()));
                json.append("}, \"botReply\": ");
                if (botReply != null) {
                    json.append("{")
                        .append("\"id\":").append(botReply.getId()).append(",")
                        .append("\"senderType\":\"bot\",")
                        .append("\"message\":").append(escapeJson(botReply.getMessage())).append(",")
                        .append("\"time\":").append(escapeJson(botReply.getShortTime()))
                        .append("}");
                } else {
                    json.append("null");
                }
                json.append("}");
                out.print(json.toString());
            } else {
                out.print("{\"success\":false,\"message\":\"Lỗi lưu tin nhắn!\"}");
            }
        } else {
            out.print("{\"success\":false,\"message\":\"Action không hợp lệ!\"}");
        }
    }

    private String toJsonArray(List<CustomerMessage> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            CustomerMessage m = list.get(i);
            sb.append("{");
            sb.append("\"id\":").append(m.getId()).append(",");
            sb.append("\"conversationId\":").append(escapeJson(m.getConversationId())).append(",");
            sb.append("\"senderType\":").append(escapeJson(m.getSenderType())).append(",");
            sb.append("\"customerName\":").append(escapeJson(m.getCustomerName())).append(",");
            sb.append("\"message\":").append(escapeJson(m.getMessage())).append(",");
            sb.append("\"status\":").append(escapeJson(m.getStatus())).append(",");
            sb.append("\"time\":").append(escapeJson(m.getFormattedTime())).append(",");
            sb.append("\"shortTime\":").append(escapeJson(m.getShortTime()));
            sb.append("}");
            if (i < list.size() - 1) sb.append(",");
        }
        sb.append("]");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "\"\"";
        return "\"" + s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t") + "\"";
    }
}
