package com.shopduck.controller;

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

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(true);
        Integer customerId = (Integer) session.getAttribute("customerId");

        // Nếu chưa đăng nhập, bắt buộc đăng nhập trước khi liên kết ví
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

        com.shopduck.dao.CustomerDAO customerDAO = new com.shopduck.dao.CustomerDAO();
        com.shopduck.model.Customer customer = customerDAO.getCustomerById(customerId);
        request.setAttribute("customer", customer);

        com.shopduck.dao.CustomerDAO.LinkedWalletInfo currentWallet = customerDAO.getLinkedWalletInfo(customerId);
        request.setAttribute("currentWallet", currentWallet);

        double currentBalance = customerDAO.getWalletBalance(customerId);
        request.setAttribute("currentBalance", currentBalance);

        String walletType = request.getParameter("type");
        if (walletType == null || walletType.isBlank()) {
            walletType = currentWallet != null ? currentWallet.type : "momo";
        } else {
            walletType = walletType.trim().toLowerCase();
        }

        String redirect = request.getParameter("redirect");
        if (redirect == null || redirect.isBlank()) {
            redirect = request.getContextPath() + "/checkout";
        }

        request.setAttribute("walletType", walletType);
        request.setAttribute("redirectUrl", redirect);

        request.getRequestDispatcher("/link-wallet.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        String action = request.getParameter("action");
        String redirect = request.getParameter("redirect");
        if (redirect == null || redirect.isBlank()) {
            redirect = request.getContextPath() + "/checkout";
        }

        com.shopduck.dao.CustomerDAO customerDAO = new com.shopduck.dao.CustomerDAO();
        Integer customerId = (Integer) session.getAttribute("customerId");

        String isAjax = request.getHeader("X-Requested-With");
        boolean isAjaxReq = "XMLHttpRequest".equalsIgnoreCase(isAjax) || "1".equals(request.getParameter("ajax"));

        // XỬ LÝ HỦY LIÊN KẾT VÍ
        if ("unlink".equalsIgnoreCase(action)) {
            if (customerId != null) {
                customerDAO.unlinkWallet(customerId);
            }
            session.removeAttribute("linkedWalletType");
            session.removeAttribute("linkedWalletTypeName");
            session.removeAttribute("linkedWalletPhone");
            session.removeAttribute("linkedWalletName");
            session.removeAttribute("linkedWalletTime");
            session.removeAttribute("walletBalance");

            if (isAjaxReq) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\": true, \"message\": \"Hủy liên kết ví thành công!\", \"redirect\": \"" + redirect + "\"}");
                return;
            }

            response.sendRedirect(redirect + (redirect.contains("?") ? "&" : "?") + "walletUnlinked=1");
            return;
        }

        // XỬ LÝ NẠP TIỀN VÀO VÍ (TOP-UP)
        if ("topup".equalsIgnoreCase(action)) {
            double topupAmount = 0.0;
            try {
                String amountStr = request.getParameter("amount");
                if (amountStr != null) {
                    amountStr = amountStr.replaceAll("[^0-9.]", "");
                    topupAmount = Double.parseDouble(amountStr);
                }
            } catch (Exception ignored) {}

            if (customerId != null && topupAmount > 0) {
                double newBalance = customerDAO.addWalletBalance(customerId, topupAmount);
                session.setAttribute("walletBalance", newBalance);

                if (isAjaxReq) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write(String.format("{\"success\": true, \"balance\": %.0f, \"message\": \"Nạp tiền thành công!\"}", newBalance));
                    return;
                }
                response.sendRedirect(redirect + (redirect.contains("?") ? "&" : "?") + "walletTopup=1");
                return;
            } else {
                if (isAjaxReq) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"success\": false, \"message\": \"Số tiền nạp không hợp lệ!\"}");
                    return;
                }
                response.sendRedirect(redirect);
                return;
            }
        }

        // XỬ LÝ LIÊN KẾT VÍ MỚI
        String walletType = request.getParameter("walletType");
        if (walletType == null || walletType.isBlank()) {
            walletType = "momo";
        }
        walletType = walletType.trim().toLowerCase();

        String walletTypeName = switch (walletType) {
            case "zalopay" -> "Ví ZaloPay";
            case "vnpay" -> "Ví VNPAY";
            default -> "Ví MoMo";
        };

        com.shopduck.model.Customer currentCustomer = customerId != null ? customerDAO.getCustomerById(customerId) : null;

        String phone = request.getParameter("phone");
        if (phone == null || phone.isBlank()) {
            phone = currentCustomer != null ? currentCustomer.getPhone() : (String) session.getAttribute("phone");
            if (phone == null || phone.isBlank()) {
                phone = "0987654321";
            }
        }

        String accountName = request.getParameter("accountName");
        if (accountName == null || accountName.isBlank()) {
            accountName = currentCustomer != null ? currentCustomer.getFullName() : (String) session.getAttribute("fullName");
            if (accountName == null || accountName.isBlank()) {
                accountName = "NGUYEN VAN A";
            }
        }

        // Lấy số dư ban đầu nếu người dùng tự thiết lập
        Double customBalance = null;
        String initialBalanceStr = request.getParameter("initialBalance");
        if (initialBalanceStr != null && !initialBalanceStr.isBlank()) {
            try {
                String cleaned = initialBalanceStr.replaceAll("[^0-9.]", "");
                customBalance = Double.parseDouble(cleaned);
            } catch (Exception ignored) {}
        }

        double balance = 2000000.0;
        if (customerId != null) {
            customerDAO.saveLinkedWallet(customerId, walletType, phone.trim(), accountName.trim().toUpperCase(), customBalance);
            balance = customerDAO.getWalletBalance(customerId);
        }

        session.setAttribute("linkedWalletType", walletType);
        session.setAttribute("linkedWalletTypeName", walletTypeName);
        session.setAttribute("linkedWalletPhone", phone.trim());
        session.setAttribute("linkedWalletName", accountName.trim().toUpperCase());
        session.setAttribute("linkedWalletTime", System.currentTimeMillis());
        session.setAttribute("walletBalance", balance);

        // Kiểm tra xem là AJAX request hay Form submit
        if (isAjaxReq) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\": true, \"message\": \"Liên kết ví thành công!\", \"redirect\": \"" + redirect + "\"}");
            return;
        }

        // Chuyển hướng quay lại trang thanh toán
        response.sendRedirect(redirect + (redirect.contains("?") ? "&" : "?") + "walletLinked=1");
    }
}
