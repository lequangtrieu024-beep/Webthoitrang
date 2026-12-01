package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/link-wallet")
public class LinkWalletServlet extends HttpServlet {

    private static final Gson GSON = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Integer customerId = getAuthenticatedCustomerId(session);

        if (customerId == null) {
            String redirectUrl = request.getContextPath() + "/link-wallet";
            String q = request.getQueryString();
            if (q != null && !q.isBlank()) {
                redirectUrl += "?" + q;
            }
            response.sendRedirect(request.getContextPath() + "/login?redirect=" +
                    URLEncoder.encode(redirectUrl, StandardCharsets.UTF_8));
            return;
        }

        CustomerDAO customerDAO = new CustomerDAO();
        Customer customer = customerDAO.getCustomerById(customerId);
        request.setAttribute("customer", customer);

        CustomerDAO.LinkedWalletInfo currentWallet = customerDAO.getLinkedWalletInfo(customerId);
        request.setAttribute("currentWallet", currentWallet);

        double currentBalance = customerDAO.getWalletBalance(customerId);
        request.setAttribute("currentBalance", currentBalance);

        String walletType = normalizeWalletType(request.getParameter("type"),
                currentWallet != null ? currentWallet.type : "momo");
        String redirect = sanitizeRedirect(request.getParameter("redirect"), request.getContextPath());

        request.setAttribute("walletType", walletType);
        request.setAttribute("redirectUrl", redirect);

        request.getRequestDispatcher("/link-wallet.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String isAjax = request.getHeader("X-Requested-With");
        boolean isAjaxReq = "XMLHttpRequest".equalsIgnoreCase(isAjax) || "1".equals(request.getParameter("ajax"));
        String redirect = sanitizeRedirect(request.getParameter("redirect"), request.getContextPath());

        HttpSession session = request.getSession(false);
        Integer customerId = getAuthenticatedCustomerId(session);

        if (customerId == null) {
            if (isAjaxReq) {
                writeJson(response, HttpServletResponse.SC_UNAUTHORIZED, false, "Vui lòng đăng nhập để thực hiện thao tác này!", null);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/login?redirect=" +
                    URLEncoder.encode(request.getContextPath() + "/link-wallet", StandardCharsets.UTF_8));
            return;
        }

        String action = request.getParameter("action");

        // Tuyệt đối vô hiệu hóa tự nạp tiền (topup) trực tiếp từ client mà không qua cổng thanh toán xác thực
        if ("topup".equalsIgnoreCase(action)) {
            if (isAjaxReq) {
                writeJson(response, HttpServletResponse.SC_FORBIDDEN, false,
                        "Chức năng tự nạp số dư trực tiếp đã bị vô hiệu hóa. Số dư chỉ thay đổi qua giao dịch cổng thanh toán hợp lệ.", null);
                return;
            }
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chức năng tự nạp số dư bị vô hiệu hóa.");
            return;
        }

        CustomerDAO customerDAO = new CustomerDAO();

        // XỬ LÝ HỦY LIÊN KẾT VÍ
        if ("unlink".equalsIgnoreCase(action)) {
            customerDAO.unlinkWallet(customerId);
            session.removeAttribute("linkedWalletType");
            session.removeAttribute("linkedWalletTypeName");
            session.removeAttribute("linkedWalletPhone");
            session.removeAttribute("linkedWalletName");
            session.removeAttribute("linkedWalletTime");
            session.removeAttribute("walletBalance");

            if (isAjaxReq) {
                writeJson(response, HttpServletResponse.SC_OK, true, "Hủy liên kết ví thành công!", redirect);
                return;
            }
            response.sendRedirect(redirect + (redirect.contains("?") ? "&" : "?") + "walletUnlinked=1");
            return;
        }

        // XỬ LÝ LIÊN KẾT VÍ (KHÔNG nhận tham số initialBalance từ client; giữ nguyên số dư thực tế trong DB, mặc định 0đ)
        String walletType = normalizeWalletType(request.getParameter("walletType"), "momo");
        String walletTypeName = switch (walletType) {
            case "zalopay" -> "Ví ZaloPay";
            case "vnpay" -> "Ví VNPAY";
            default -> "Ví MoMo";
        };

        Customer currentCustomer = customerDAO.getCustomerById(customerId);

        String phone = request.getParameter("phone");
        if (phone == null || phone.isBlank()) {
            phone = currentCustomer != null ? currentCustomer.getPhone() : (String) session.getAttribute("phone");
        }
        if (phone == null || !phone.trim().matches("^0\\d{8,10}$")) {
            if (isAjaxReq) {
                writeJson(response, HttpServletResponse.SC_BAD_REQUEST, false, "Số điện thoại ví không hợp lệ!", null);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/link-wallet?type=" + walletType + "&error=invalid_phone");
            return;
        }

        String accountName = request.getParameter("accountName");
        if (accountName == null || accountName.isBlank()) {
            accountName = currentCustomer != null ? currentCustomer.getFullName() : (String) session.getAttribute("fullName");
        }
        if (accountName == null || accountName.trim().isEmpty()) {
            if (isAjaxReq) {
                writeJson(response, HttpServletResponse.SC_BAD_REQUEST, false, "Vui lòng nhập họ tên chủ ví!", null);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/link-wallet?type=" + walletType + "&error=invalid_name");
            return;
        }

        String cleanPhone = phone.trim();
        String cleanName = accountName.trim().toUpperCase();

        customerDAO.saveLinkedWallet(customerId, walletType, cleanPhone, cleanName);
        double balance = customerDAO.getWalletBalance(customerId);

        session.setAttribute("linkedWalletType", walletType);
        session.setAttribute("linkedWalletTypeName", walletTypeName);
        session.setAttribute("linkedWalletPhone", cleanPhone);
        session.setAttribute("linkedWalletName", cleanName);
        session.setAttribute("linkedWalletTime", System.currentTimeMillis());
        session.setAttribute("walletBalance", balance);

        if (isAjaxReq) {
            writeJson(response, HttpServletResponse.SC_OK, true, "Liên kết ví thành công!", redirect);
            return;
        }

        response.sendRedirect(redirect + (redirect.contains("?") ? "&" : "?") + "walletLinked=1");
    }

    private static Integer getAuthenticatedCustomerId(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object idObj = session.getAttribute("customerId");
        if (idObj instanceof Integer id && id > 0) {
            return id;
        }
        Object custObj = session.getAttribute("customer");
        if (custObj instanceof Customer c && c.getId() > 0) {
            return c.getId();
        }
        return null;
    }

    private static String normalizeWalletType(String input, String fallback) {
        String val = (input != null && !input.isBlank()) ? input.trim().toLowerCase() : fallback;
        return switch (val) {
            case "zalopay", "vnpay", "momo" -> val;
            default -> "momo";
        };
    }

    private static String sanitizeRedirect(String redirect, String contextPath) {
        String defaultRedirect = contextPath + "/checkout";
        if (redirect == null || redirect.isBlank()) {
            return defaultRedirect;
        }
        String trimmed = redirect.trim();
        // Chỉ cho phép đường dẫn nội bộ bắt đầu bằng "/" và không phải "//" (chống Open Redirect)
        if (!trimmed.startsWith("/") || trimmed.startsWith("//") || trimmed.contains("\\") || trimmed.contains("\r") || trimmed.contains("\n")) {
            return defaultRedirect;
        }
        return trimmed;
    }

    private static void writeJson(HttpServletResponse response, int statusCode, boolean success, String message, String redirect)
            throws IOException {
        response.setStatus(statusCode);
        response.setContentType("application/json;charset=UTF-8");
        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        json.addProperty("message", message);
        if (redirect != null) {
            json.addProperty("redirect", redirect);
        }
        response.getWriter().write(GSON.toJson(json));
    }
}
