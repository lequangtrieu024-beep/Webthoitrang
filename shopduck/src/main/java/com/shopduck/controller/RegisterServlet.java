
package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private CustomerDAO customerDAO;


    @Override
    public void init() {

        customerDAO = new CustomerDAO();

    }


    // ==========================================
    // GET — mở trang đăng ký
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/register.jsp")
                .forward(request, response);
    }


    // ==========================================
    // POST — nhận request từ fetch(), trả về JSON
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();


        // LẤY DỮ LIỆU FORM

        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String city = request.getParameter("city");
        String district = request.getParameter("district");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");


        // ==========================================
        // KIỂM TRA RỖNG
        // ==========================================

        if (isBlank(fullName) || isBlank(username) || isBlank(email)
                || isBlank(phone) || isBlank(password) || isBlank(confirmPassword)) {

            writeJson(out, false, "form", "Vui lòng nhập đầy đủ thông tin!");
            return;
        }


        // ==========================================
        // KIỂM TRA PASSWORD
        // ==========================================

        if (!password.equals(confirmPassword)) {

            writeJson(out, false, "confirmPassword", "Mật khẩu nhập lại không giống nhau!");
            return;
        }


        // ==========================================
        // KIỂM TRA USERNAME
        // ==========================================

        if (customerDAO.usernameExists(username.trim())) {

            writeJson(out, false, "username", "Tên tài khoản này đã được sử dụng!");
            return;
        }


        // ==========================================
        // KIỂM TRA EMAIL
        // ==========================================

        if (customerDAO.emailExists(email.trim())) {

            writeJson(out, false, "email", "Email này đã được đăng ký!");
            return;
        }


        // ==========================================
        // TẠO ĐỊA CHỈ ĐẦY ĐỦ
        // ==========================================

        StringBuilder fullAddress = new StringBuilder();
        if (address != null && !address.trim().isEmpty()) {
            fullAddress.append(address.trim());
        }
        if (district != null && !district.trim().isEmpty() && !fullAddress.toString().toLowerCase().contains(district.trim().toLowerCase())) {
            if (fullAddress.length() > 0) fullAddress.append(", ");
            fullAddress.append(district.trim());
        }
        if (city != null && !city.trim().isEmpty() && !fullAddress.toString().toLowerCase().contains(city.trim().toLowerCase())) {
            if (fullAddress.length() > 0) fullAddress.append(", ");
            fullAddress.append(city.trim());
        }


        // ==========================================
        // TẠO CUSTOMER
        // ==========================================

        Customer customer = new Customer();

        customer.setFullName(fullName.trim());
        customer.setUsername(username.trim());
        customer.setEmail(email.trim());
        customer.setPhone(phone.trim());
        customer.setPassword(com.shopduck.util.PasswordUtil.hashPassword(password));
        customer.setAddress(fullAddress.toString());
        customer.setStatus("active");


        // ==========================================
        // INSERT DATABASE
        // ==========================================

        boolean success = customerDAO.addCustomer(customer);

        if (success) {
            // Tự động đăng nhập người dùng vào session để quay lại app
            Customer created = customerDAO.getCustomerByEmail(customer.getEmail());
            if (created != null) {
                jakarta.servlet.http.HttpSession session = request.getSession(true);
                session.setAttribute("customerId", created.getId());
                session.setAttribute("fullName", created.getFullName());
                session.setAttribute("username", created.getUsername());
                session.setAttribute("email", created.getEmail());
                session.setAttribute("phone", created.getPhone());
                session.setAttribute("customer", created);
            }
            writeJson(out, true, null, null);
        } else {
            writeJson(out, false, "form", "Đăng ký thất bại! Vui lòng thử lại.");
        }
    }


    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }


    private void writeJson(
            PrintWriter out,
            boolean success,
            String field,
            String message) {

        StringBuilder json = new StringBuilder();
        json.append("{\"success\":").append(success);

        if (field != null) {
            json.append(",\"field\":\"").append(field).append("\"");
        }

        if (message != null) {
            json.append(",\"message\":\"")
                    .append(message.replace("\"", "\\\""))
                    .append("\"");
        }

        json.append("}");

        out.print(json);
    }
}