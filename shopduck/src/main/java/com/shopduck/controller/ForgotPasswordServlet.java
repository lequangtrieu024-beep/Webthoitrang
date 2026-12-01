package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;
import com.shopduck.service.EmailService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private static final long OTP_TTL_MS = 10 * 60 * 1000L;
    private static final int MAX_OTP_ATTEMPTS = 5;
    private static final int SALT_LENGTH = 16;

    private static final String ATTR_CUSTOMER_ID = "fp_customer_id";
    private static final String ATTR_OTP_HASH = "fp_otp_hash";
    private static final String ATTR_OTP_SALT = "fp_otp_salt";
    private static final String ATTR_EXPIRY = "fp_expiry";
    private static final String ATTR_ATTEMPTS = "fp_attempts";
    private static final String ATTR_LOCK = "fp_lock";

    private static final String GENERIC_SEND_MESSAGE =
            "Nếu tài khoản tồn tại, mã OTP đã được gửi đến email đăng ký.";
    private static final String INVALID_OR_EXPIRED_SESSION_MESSAGE =
            "Mã OTP không chính xác hoặc phiên xác thực đã hết hạn. Vui lòng yêu cầu mã OTP mới!";

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private static final Gson GSON = new Gson();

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

        String action = request.getParameter("action");
        if (action == null || action.isBlank()) {
            action = "send_otp";
        }

        if ("send_otp".equalsIgnoreCase(action)) {
            handleSendOtp(request, response);
        } else if ("reset_password".equalsIgnoreCase(action)) {
            handleResetPassword(request, response);
        } else {
            writeJson(response, false, "Yêu cầu không hợp lệ!");
        }
    }

    private void handleSendOtp(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String identifier = request.getParameter("identifier");
        if (identifier == null || identifier.trim().isEmpty()) {
            writeJson(response, false, "Vui lòng nhập Email hoặc Tên tài khoản.");
            return;
        }

        HttpSession session = request.getSession(true);
        clearResetSession(session);

        Customer customer = customerDAO.getCustomerByUsernameOrEmail(identifier.trim());
        if (customer != null
                && !"locked".equalsIgnoreCase(customer.getStatus())
                && customer.getEmail() != null
                && !customer.getEmail().isBlank()) {

            String otp = String.format("%06d", SECURE_RANDOM.nextInt(1_000_000));
            byte[] salt = new byte[SALT_LENGTH];
            SECURE_RANDOM.nextBytes(salt);
            byte[] otpHash = sha256(salt, otp);

            long expiryTime = System.currentTimeMillis() + OTP_TTL_MS;
            session.setAttribute(ATTR_CUSTOMER_ID, customer.getId());
            session.setAttribute(ATTR_OTP_HASH, otpHash);
            session.setAttribute(ATTR_OTP_SALT, salt);
            session.setAttribute(ATTR_EXPIRY, expiryTime);
            session.setAttribute(ATTR_ATTEMPTS, 0);
            session.setAttribute(ATTR_LOCK, new Object());

            EmailService.sendPasswordResetOtpAsync(customer.getEmail(), customer.getFullName(), otp);
        }

        // Phản hồi luôn giống nhau dù tài khoản có tồn tại hay không và không bao giờ trả OTP
        writeJson(response, true, GENERIC_SEND_MESSAGE);
    }

    private void handleResetPassword(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            writeJson(response, false, INVALID_OR_EXPIRED_SESSION_MESSAGE);
            return;
        }

        String otpInput = request.getParameter("otp");
        String newPassword = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        Object lockObj = session.getAttribute(ATTR_LOCK);
        Object lock = (lockObj != null) ? lockObj : session;

        Integer verifiedCustomerId = null;

        synchronized (lock) {
            Object customerIdObj = session.getAttribute(ATTR_CUSTOMER_ID);
            Object hashObj = session.getAttribute(ATTR_OTP_HASH);
            Object saltObj = session.getAttribute(ATTR_OTP_SALT);
            Object expiryObj = session.getAttribute(ATTR_EXPIRY);
            Object attemptsObj = session.getAttribute(ATTR_ATTEMPTS);

            if (!(customerIdObj instanceof Integer customerId)
                    || !(hashObj instanceof byte[] expectedHash)
                    || !(saltObj instanceof byte[] salt)
                    || !(expiryObj instanceof Long expiry)) {
                writeJson(response, false, INVALID_OR_EXPIRED_SESSION_MESSAGE);
                return;
            }

            if (System.currentTimeMillis() > expiry) {
                clearResetSession(session);
                writeJson(response, false, "Mã OTP đã hết hạn (quá 10 phút). Vui lòng yêu cầu mã mới!");
                return;
            }

            int attempts = (attemptsObj instanceof Integer) ? (Integer) attemptsObj : 0;
            if (attempts >= MAX_OTP_ATTEMPTS) {
                clearResetSession(session);
                writeJson(response, false, "Bạn đã nhập sai mã OTP quá 5 lần. Mã OTP đã bị khóa, vui lòng yêu cầu mã mới!");
                return;
            }

            String trimmedOtp = (otpInput != null) ? otpInput.trim() : "";
            boolean otpValid = trimmedOtp.matches("\\d{6}") && verifyOtpHash(trimmedOtp, expectedHash, salt);
            if (!otpValid) {
                int nextAttempts = attempts + 1;
                if (nextAttempts >= MAX_OTP_ATTEMPTS) {
                    clearResetSession(session);
                    writeJson(response, false, "Bạn đã nhập sai mã OTP quá 5 lần. Mã OTP đã bị khóa, vui lòng yêu cầu mã mới!");
                } else {
                    session.setAttribute(ATTR_ATTEMPTS, nextAttempts);
                    int remaining = MAX_OTP_ATTEMPTS - nextAttempts;
                    writeJson(response, false, "Mã OTP không chính xác. Bạn còn " + remaining + " lần thử!");
                }
                return;
            }

            if (newPassword == null || newPassword.trim().length() < 6) {
                writeJson(response, false, "Mật khẩu mới phải có ít nhất 6 ký tự!");
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                writeJson(response, false, "Mật khẩu xác nhận không khớp!");
                return;
            }

            verifiedCustomerId = customerId;
        }

        Customer customer = customerDAO.getCustomerById(verifiedCustomerId);
        if (customer == null || "locked".equalsIgnoreCase(customer.getStatus())) {
            clearResetSession(session);
            writeJson(response, false, "Không thể cập nhật mật khẩu. Vui lòng thử lại sau!");
            return;
        }

        boolean updated = customerDAO.updatePasswordById(verifiedCustomerId, newPassword);
        if (updated) {
            clearResetSession(session);
            writeJson(response, true, "Đổi mật khẩu thành công! Bạn có thể đăng nhập ngay bây giờ.");
        } else {
            writeJson(response, false, "Không thể cập nhật mật khẩu. Vui lòng thử lại sau!");
        }
    }

    private static void clearResetSession(HttpSession session) {
        if (session == null) {
            return;
        }
        session.removeAttribute(ATTR_CUSTOMER_ID);
        session.removeAttribute(ATTR_OTP_HASH);
        session.removeAttribute(ATTR_OTP_SALT);
        session.removeAttribute(ATTR_EXPIRY);
        session.removeAttribute(ATTR_ATTEMPTS);
        session.removeAttribute(ATTR_LOCK);
        // Xóa các khóa session cũ nếu còn sót
        session.removeAttribute("fp_otp");
        session.removeAttribute("fp_identifier");
        session.removeAttribute("fp_user_email");
        session.removeAttribute("fp_user_name");
    }

    private static byte[] sha256(byte[] salt, String otp) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(salt);
            return md.digest(otp.getBytes(StandardCharsets.UTF_8));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 không khả dụng", e);
        }
    }

    private static boolean verifyOtpHash(String otp, byte[] expectedHash, byte[] salt) {
        byte[] actualHash = sha256(salt, otp);
        return MessageDigest.isEqual(expectedHash, actualHash);
    }

    private static void writeJson(HttpServletResponse response, boolean success, String message) throws IOException {
        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        json.addProperty("message", message);
        response.getWriter().write(GSON.toJson(json));
    }
}
