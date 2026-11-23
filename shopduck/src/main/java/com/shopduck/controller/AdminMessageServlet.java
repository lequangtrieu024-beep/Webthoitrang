package com.shopduck.controller;

import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.model.CustomerMessage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/admin/messages")
@MultipartConfig
public class AdminMessageServlet extends HttpServlet {

    private final CustomerMessageDAO messageDAO = new CustomerMessageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        // Trả về JSON số lượng tin nhắn chưa đọc
        if ("unread_count".equalsIgnoreCase(action)) {
            response.setContentType("application/json;charset=UTF-8");
            int count = messageDAO.getTotalUnreadCount();
            response.getWriter().print("{\"unreadCount\":" + count + "}");
            return;
        }

        // Trả về JSON danh sách các cuộc hội thoại
        if ("list_json".equalsIgnoreCase(action)) {
            response.setContentType("application/json;charset=UTF-8");
            List<CustomerMessage> convs = messageDAO.getAllConversations();
            response.getWriter().print(toConvJsonArray(convs));
            return;
        }

        // Trả về JSON chi tiết các tin nhắn của 1 cuộc hội thoại
        if ("messages_json".equalsIgnoreCase(action)) {
            response.setContentType("application/json;charset=UTF-8");
            String conversationId = request.getParameter("conversationId");
            if (conversationId != null && !conversationId.isBlank()) {
                // Admin mở xem cuộc hội thoại -> đánh dấu đã đọc
                messageDAO.markConversationAsRead(conversationId, "admin");
                List<CustomerMessage> messages = messageDAO.getMessagesByConversation(conversationId);
                response.getWriter().print(toMessagesJsonArray(messages));
            } else {
                response.getWriter().print("[]");
            }
            return;
        }

        // Mặc định: render trang JSP quản lý tin nhắn
        List<CustomerMessage> conversations = messageDAO.getAllConversations();
        int totalUnread = messageDAO.getTotalUnreadCount();
        request.setAttribute("conversations", conversations);
        request.setAttribute("totalUnread", totalUnread);

        request.getRequestDispatcher("/admin/messages.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");

        // Admin trả lời tin nhắn
        if ("reply".equalsIgnoreCase(action)) {
            String conversationId = request.getParameter("conversationId");
            String replyText = request.getParameter("message");

            if (conversationId == null || conversationId.isBlank()) {
                out.print("{\"success\":false,\"message\":\"Thiếu mã hội thoại!\"}");
                return;
            }
            if (replyText == null || replyText.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Nội dung phản hồi không được để trống!\"}");
                return;
            }

            // Lấy thông tin khách hàng từ các tin nhắn trước
            List<CustomerMessage> history = messageDAO.getMessagesByConversation(conversationId);
            String customerName = "Khách hàng";
            String customerEmail = null;
            String customerPhone = null;
            Integer customerId = null;

            if (!history.isEmpty()) {
                CustomerMessage first = history.get(0);
                customerName = first.getCustomerName();
                customerEmail = first.getCustomerEmail();
                customerPhone = first.getCustomerPhone();
                customerId = first.getCustomerId();
            }

            CustomerMessage replyMsg = new CustomerMessage();
            replyMsg.setConversationId(conversationId);
            replyMsg.setCustomerId(customerId);
            replyMsg.setCustomerName(customerName);
            replyMsg.setCustomerEmail(customerEmail);
            replyMsg.setCustomerPhone(customerPhone);
            replyMsg.setSenderType("admin");
            replyMsg.setMessage(replyText.trim());
            replyMsg.setStatus("unread"); // Khách hàng chưa đọc

            boolean ok = messageDAO.addMessage(replyMsg);
            if (ok) {
                // Đánh dấu toàn bộ tin nhắn trước đó của khách trong cuộc hội thoại này là đã đọc/đã trả lời
                messageDAO.markConversationAsRead(conversationId, "admin");

                StringBuilder json = new StringBuilder("{");
                json.append("\"success\":true,");
                json.append("\"message\":{");
                json.append("\"id\":").append(replyMsg.getId()).append(",");
                json.append("\"senderType\":\"admin\",");
                json.append("\"message\":").append(escapeJson(replyMsg.getMessage())).append(",");
                json.append("\"time\":").append(escapeJson(replyMsg.getShortTime()));
                json.append("}}");
                out.print(json.toString());
            } else {
                out.print("{\"success\":false,\"message\":\"Lỗi khi lưu phản hồi!\"}");
            }
            return;
        }

        // Xóa cuộc hội thoại
        if ("delete".equalsIgnoreCase(action)) {
            String conversationId = request.getParameter("conversationId");
            if (conversationId != null && !conversationId.isBlank()) {
                boolean ok = messageDAO.deleteConversation(conversationId);
                out.print("{\"success\":" + ok + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Thiếu mã hội thoại!\"}");
            }
            return;
        }

        out.print("{\"success\":false,\"message\":\"Hành động không hợp lệ!\"}");
    }

    private String toConvJsonArray(List<CustomerMessage> list) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            CustomerMessage c = list.get(i);
            sb.append("{");
            sb.append("\"conversationId\":").append(escapeJson(c.getConversationId())).append(",");
            sb.append("\"customerId\":").append(c.getCustomerId() != null ? c.getCustomerId() : "null").append(",");
            sb.append("\"customerName\":").append(escapeJson(c.getCustomerName())).append(",");
            sb.append("\"customerEmail\":").append(escapeJson(c.getCustomerEmail())).append(",");
            sb.append("\"customerPhone\":").append(escapeJson(c.getCustomerPhone())).append(",");
            sb.append("\"lastMessage\":").append(escapeJson(c.getLastMessage())).append(",");
            sb.append("\"lastSenderType\":").append(escapeJson(c.getSenderType())).append(",");
            sb.append("\"lastTime\":").append(escapeJson(c.getFormattedLastTime())).append(",");
            sb.append("\"unreadCount\":").append(c.getUnreadCount());
            sb.append("}");
            if (i < list.size() - 1) sb.append(",");
        }
        sb.append("]");
        return sb.toString();
    }

    private String toMessagesJsonArray(List<CustomerMessage> list) {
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
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '"' -> sb.append("\\\"");
                case '\\' -> sb.append("\\\\");
                case '\b' -> sb.append("\\b");
                case '\f' -> sb.append("\\f");
                case '\n' -> sb.append("\\n");
                case '\r' -> sb.append("\\r");
                case '\t' -> sb.append("\\t");
                default -> {
                    if (ch < ' ') {
                        String t = "000" + Integer.toHexString(ch);
                        sb.append("\\u").append(t.substring(t.length() - 4));
                    } else {
                        sb.append(ch);
                    }
                }
            }
        }
        sb.append("\"");
        return sb.toString();
    }
}
