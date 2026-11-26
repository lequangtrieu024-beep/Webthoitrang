package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.security.SecureRandom;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private CustomerDAO customerDAO;

    @Override
    public void init() {
        customerDAO = new CustomerDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        if (action == null || action.isBlank()) {
            action = "send_otp";
        }

        HttpSession session = request.getSession(true);

        if ("send_otp".equalsIgnoreCase(action)) {
            String identifier = request.getParameter("identifier");
            if (identifier == null || identifier.trim().isEmpty()) {
                out.write("{\"success\": false, \"message\": \"Vui lòng nhập Email hoặc Tên tài khoản.\"}");
                return;
            }

            identifier = identifier.trim();
            Customer customer = customerDAO.getCustomerByUsernameOrEmail(identifier);

            if (customer == null) {
                out.write("{\"success\": false, \"message\": \"Không tìm thấy tài khoản với thông tin đã nhập!\"}");
                return;
            }

            if ("locked".equalsIgnoreCase(customer.getStatus())) {
                out.write("{\"success\": false, \"message\": \"Tài khoản này đã bị khóa. Vui lòng liên hệ quản trị viên!\"}");
                return;
            }

            // Sinh mã OTP ngẫu nhiên 6 chữ số
            SecureRandom random = new SecureRandom();
            int otpCode = 100000 + random.nextInt(900000);
            String otpStr = String.valueOf(otpCode);

            // Lưu vào session, có hiệu lực 10 phút
            long expiryTime = System.currentTimeMillis() + (10 * 60 * 1000L);
            session.setAttribute("fp_identifier", identifier);
            session.setAttribute("fp_otp", otpStr);
            session.setAttribute("fp_expiry", expiryTime);
            session.setAttribute("fp_user_email", customer.getEmail());
            session.setAttribute("fp_user_name", customer.getFullName());

            // Trả về JSON thành công kèm OTP để giao diện hỗ trợ xác thực trực tiếp
            out.write("{" +
                    "\"success\": true, " +
                    "\"message\": \"Mã xác thực OTP đã được tạo thành công!\", " +
                    "\"otp\": \"" + otpStr + "\", " +
                    "\"email\": \"" + customer.getEmail() + "\", " +
                    "\"fullName\": \"" + customer.getFullName() + "\"" +
                    "}");

        } else if ("reset_password".equalsIgnoreCase(action)) {
            String otpInput = request.getParameter("otp");
            String newPassword = request.getParameter("password");
            String confirmPassword = request.getParameter("confirmPassword");

            String sessionOtp = (String) session.getAttribute("fp_otp");
            String sessionIdentifier = (String) session.getAttribute("fp_identifier");
            Long expiry = (Long) session.getAttribute("fp_expiry");

            if (sessionOtp == null || sessionIdentifier == null || expiry == null) {
                out.write("{\"success\": false, \"message\": \"Phiên xác thực đã hết hạn. Vui lòng lấy lại mã OTP!\"}");
                return;
            }

            if (System.currentTimeMillis() > expiry) {
                session.removeAttribute("fp_otp");
                session.removeAttribute("fp_identifier");
                session.removeAttribute("fp_expiry");
                out.write("{\"success\": false, \"message\": \"Mã OTP đã hết hạn (quá 10 phút). Vui lòng yêu cầu mã mới!\"}");
                return;
            }

            if (otpInput == null || !otpInput.trim().equals(sessionOtp)) {
                out.write("{\"success\": false, \"message\": \"Mã OTP không chính xác. Vui lòng kiểm tra lại!\"}");
                return;
            }

            if (newPassword == null || newPassword.trim().length() < 6) {
                out.write("{\"success\": false, \"message\": \"Mật khẩu mới phải có ít nhất 6 ký tự!\"}");
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                out.write("{\"success\": false, \"message\": \"Mật khẩu xác nhận không khớp!\"}");
                return;
            }

            boolean updated = customerDAO.updatePassword(sessionIdentifier, newPassword);

            if (updated) {
                // Xóa session OTP sau khi đổi thành công
                session.removeAttribute("fp_otp");
                session.removeAttribute("fp_identifier");
                session.removeAttribute("fp_expiry");
                session.removeAttribute("fp_user_email");
                session.removeAttribute("fp_user_name");

                out.write("{\"success\": true, \"message\": \"Đổi mật khẩu thành công! Bạn có thể đăng nhập ngay bây giờ.\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"Không thể cập nhật mật khẩu. Vui lòng thử lại sau!\"}");
            }
        } else {
            out.write("{\"success\": false, \"message\": \"Yêu cầu không hợp lệ!\"}");
        }
    }
}
