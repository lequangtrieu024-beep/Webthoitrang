package com.shopduck.controller;

import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.model.Customer;
import com.shopduck.model.CustomerMessage;
import com.shopduck.service.NotificationService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

/**
 * Trang liên hệ — hiển thị /contact (GET)
 * và xử lý gửi tin nhắn liên hệ (POST).
 *
 * Tin nhắn được lưu vào bảng customer_messages (hệ thống hỗ trợ khách hàng),
 * nên Admin nhận được ngay trong trang Tin nhắn & Phản hồi, kèm thông báo.
 * - Khách đã đăng nhập: gắn customerId, hội thoại conv_cust_<id>
 * - Khách vãng lai: hội thoại conv_guest_<uuid>, Admin hồi âm qua email/điện thoại
 */
@WebServlet("/contact")
public class ContactServlet extends HttpServlet {

    private final CustomerMessageDAO messageDAO = new CustomerMessageDAO();
    private final com.shopduck.dao.CustomerDAO customerDAO = new com.shopduck.dao.CustomerDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/contact.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String message = request.getParameter("message");
        String topic = request.getParameter("topic");

        // ============================================
        // KIỂM TRA DỮ LIỆU
        // ============================================
        if (name == null || name.isBlank()
                || email == null || email.isBlank()
                || message == null || message.isBlank()) {

            response.sendRedirect(buildContactUrl("Vui lòng điền đầy đủ họ tên, email và nội dung tin nhắn!",
                    name, email, phone, message, false));
            return;
        }

        if (message.trim().length() < 10) {
            response.sendRedirect(buildContactUrl("Nội dung tin nhắn quá ngắn, vui lòng mô tả chi tiết hơn!",
                    name, email, phone, message, false));
            return;
        }

        // ============================================
        // XÁC ĐỊNH NGƯỜI GỬI (đã đăng nhập hay khách vãng lai)
        // ============================================
        Customer customer = getLoggedInCustomer(request);

        String conversationId;
        Integer customerId;
        String customerName;

        if (customer != null) {
            // Đã đăng nhập: gắn với tài khoản, hội thoại cố định conv_cust_<id>
            customerId = customer.getId();
            conversationId = "conv_cust_" + customer.getId();
            customerName = (customer.getFullName() != null && !customer.getFullName().isBlank())
                    ? customer.getFullName()
                    : name.trim();
        } else {
            // Khách vãng lai: hội thoại conv_guest_<uuid>, customerId = null
            customerId = null;
            conversationId = "conv_guest_" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
            customerName = name.trim();
        }

        // ============================================
        // LƯU TIN NHẮN VÀO HỆ THỐNG HỖ TRỢ
        // ============================================
        CustomerMessage msg = new CustomerMessage();
        msg.setConversationId(conversationId);
        msg.setCustomerId(customerId);
        msg.setCustomerName(customerName);
        msg.setCustomerEmail(email.trim());
        msg.setCustomerPhone(phone != null ? phone.trim() : "");
        msg.setSenderType("customer");
        String fullMessage = (topic != null && !topic.isBlank())
                ? "[" + topic.trim() + "] " + message.trim()
                : message.trim();
        msg.setMessage(fullMessage);
        msg.setStatus("unread");

        boolean ok = messageDAO.addMessage(msg);

        if (ok) {
            // Tạo thông báo cho Admin (giống hệt khung chat)
            String snippet = message.trim().length() > 50 ? message.trim().substring(0, 50) + "..." : message.trim();
            NotificationService.addCustomerMessageNotification(customerName, snippet);

            response.sendRedirect("/ShopDuck/contact?sent=1");
        } else {
            response.sendRedirect(buildContactUrl("Không thể gửi tin nhắn lúc này, vui lòng thử lại sau!",
                    name, email, phone, message, false));
        }
    }

    // ============================================
    // LẤY KHÁCH HÀNG ĐANG ĐĂNG NHẬP TỪ SESSION
    // (giống CustomerMessageServlet)
    // ============================================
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

    // ============================================
    // DỰNG URL REDIRECT VỀ /contact KÈM THÔNG BÁO + GIỮ LẠI FORM
    // ============================================
    private String buildContactUrl(String error, String name, String email, String phone,
                                   String message, boolean success) {

        StringBuilder url = new StringBuilder("/ShopDuck/contact?");

        if (success) {
            url.append("sent=1");
            return url.toString();
        }

        url.append("error=").append(URLEncoder.encode(error, StandardCharsets.UTF_8));

        if (name != null && !name.isBlank()) {
            url.append("&name=").append(URLEncoder.encode(name, StandardCharsets.UTF_8));
        }
        if (email != null && !email.isBlank()) {
            url.append("&email=").append(URLEncoder.encode(email, StandardCharsets.UTF_8));
        }
        if (phone != null && !phone.isBlank()) {
            url.append("&phone=").append(URLEncoder.encode(phone, StandardCharsets.UTF_8));
        }
        if (message != null && !message.isBlank()) {
            url.append("&message=").append(URLEncoder.encode(message, StandardCharsets.UTF_8));
        }

        return url.toString();
    }
}
