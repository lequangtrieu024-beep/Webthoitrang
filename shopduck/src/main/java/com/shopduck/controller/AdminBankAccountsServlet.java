package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.config.BankConfig;
import com.shopduck.dao.BankAccountDAO;
import com.shopduck.model.BankAccount;
import com.shopduck.service.BankService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/bank-accounts")
public class AdminBankAccountsServlet extends HttpServlet {

    private BankAccountDAO bankAccountDAO;

    @Override
    public void init() {
        bankAccountDAO = new BankAccountDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<BankAccount> list = bankAccountDAO.getAll();
        BankAccount activeAccount = bankAccountDAO.getActive();

        request.setAttribute("bankAccounts", list);
        request.setAttribute("activeAccount", activeAccount);

        String msg = request.getParameter("msg");
        if (msg != null) {
            switch (msg) {
                case "added", "saved" -> request.setAttribute("successMessage", "Đã lưu và kích hoạt thông tin tài khoản nhận tiền thành công!");
                case "activated" -> request.setAttribute("successMessage", "Đã chuyển tài khoản nhận tiền chính thành công!");
                case "deleted" -> request.setAttribute("successMessage", "Đã xóa tài khoản ngân hàng thành công!");
                case "updated" -> request.setAttribute("successMessage", "Đã cập nhật thông tin tài khoản ngân hàng thành công!");
            }
        }

        request.getRequestDispatcher("/admin/bank-accounts.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("test-sepay".equalsIgnoreCase(action)) {
            response.setContentType("application/json;charset=UTF-8");
            HttpSession session = request.getSession(false);
            String role = session != null ? (String) session.getAttribute("adminRole") : null;
            if (session == null || session.getAttribute("adminId") == null
                    || (role != null && !role.isBlank() && !"admin".equalsIgnoreCase(role))) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                JsonObject denied = new JsonObject();
                denied.addProperty("success", false);
                denied.addProperty("message", "Không có quyền thực hiện thao tác này.");
                response.getWriter().print(new Gson().toJson(denied));
                return;
            }
            String token = request.getParameter("token");
            if (token == null || token.trim().isEmpty()) {
                token = BankConfig.SEPAY_API_TOKEN;
            }
            JsonObject testResult = BankService.testSepayConnection(token);
            response.getWriter().print(new Gson().toJson(testResult));
            return;
        }

        if ("add".equalsIgnoreCase(action) || "save".equalsIgnoreCase(action)) {
            String bankCode = request.getParameter("bankCode");
            String bankName = request.getParameter("bankName");
            String accountNumber = request.getParameter("accountNumber");
            String accountName = request.getParameter("accountName");
            String sepayToken = request.getParameter("sepayToken");
            boolean isActive = "on".equals(request.getParameter("isActive")) || "true".equals(request.getParameter("isActive"));

            if (bankCode != null && accountNumber != null && !accountNumber.isBlank() && accountName != null && !accountName.isBlank()) {
                BankAccount acc = new BankAccount();
                acc.setBankCode(bankCode.trim().toUpperCase());
                acc.setBankName(bankName != null ? bankName.trim() : bankCode.trim());
                acc.setAccountNumber(accountNumber.trim());
                acc.setAccountName(accountName.trim().toUpperCase());
                acc.setSepayToken(sepayToken != null ? sepayToken.trim() : "");
                acc.setActive(isActive);

                bankAccountDAO.saveOrUpdate(acc);

                if (isActive) {
                    BankConfig.setActiveAccount(acc.getBankCode(), acc.getBankName(), acc.getAccountNumber(), acc.getAccountName(), acc.getSepayToken());
                }
                BankConfig.loadFromDatabase();
            }
            response.sendRedirect(request.getContextPath() + "/admin/bank-accounts?msg=saved");
            return;
        }

        if ("set-active".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                try {
                    int id = Integer.parseInt(idStr);
                    bankAccountDAO.setActive(id);
                    BankConfig.loadFromDatabase();
                } catch (Exception ignored) {
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/bank-accounts?msg=activated");
            return;
        }

        if ("delete".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                try {
                    int id = Integer.parseInt(idStr);
                    bankAccountDAO.delete(id);
                } catch (Exception ignored) {
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/bank-accounts?msg=deleted");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/admin/bank-accounts");
    }
}
