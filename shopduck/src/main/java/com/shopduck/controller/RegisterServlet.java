
package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;
import com.shopduck.util.ValidationUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final Gson GSON = new Gson();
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
        // KIỂM TRA ĐỊNH DẠNG ĐẦU VÀO
        // ==========================================

        if (!ValidationUtil.isValidUsername(username)) {
            writeJson(out, false, "username", "Tên tài khoản phải dài 3-30 ký tự, chỉ gồm chữ, số và dấu gạch dưới.");
            return;
        }

        if (!ValidationUtil.isValidEmail(email)) {
            writeJson(out, false, "email", "Địa chỉ email không hợp lệ!");
            return;
        }

        if (!ValidationUtil.isValidPhone(phone)) {
            writeJson(out, false, "phone", "Số điện thoại phải gồm đúng 10 chữ số (bắt đầu bằng 0)!");
            return;
        }

        if (!ValidationUtil.isValidPassword(password)) {
            writeJson(out, false, "password", "Mật khẩu phải có ít nhất 8 ký tự!");
            return;
        }

        if (!password.equals(confirmPassword)) {
            writeJson(out, false, "confirmPassword", "Mật khẩu nhập lại không giống nhau!");
            return;
        }

        String normalizedUsername = username.trim();
        String normalizedEmail = email.trim().toLowerCase();
        String normalizedPhone = ValidationUtil.normalizePhone(phone);

        if (customerDAO.usernameExists(normalizedUsername)) {
            writeJson(out, false, "username", "Tên tài khoản này đã được sử dụng!");
            return;
        }

        if (customerDAO.emailExists(normalizedEmail)) {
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
        customer.setUsername(normalizedUsername);
        customer.setEmail(normalizedEmail);
        customer.setPhone(normalizedPhone);
        // Truyền mật khẩu gốc để CustomerDAO.addCustomer băm đúng một lần
        customer.setPassword(password);
        customer.setAddress(fullAddress.toString());
        customer.setStatus("active");


        // ==========================================
        // INSERT DATABASE (bắt lỗi trùng từ ràng buộc UNIQUE)
        // ==========================================

        boolean success = customerDAO.addCustomer(customer);

        if (success) {
            Customer created = customerDAO.getCustomerByEmail(customer.getEmail());
            if (created != null) {
                HttpSession session = request.getSession(true);
                request.changeSessionId();
                session.setAttribute("customerId", created.getId());
                session.setAttribute("fullName", created.getFullName());
                session.setAttribute("username", created.getUsername());
                session.setAttribute("email", created.getEmail());
                session.setAttribute("phone", created.getPhone());
                session.setAttribute("customer", created);
            }
            writeJson(out, true, null, null);
        } else {
            writeJson(out, false, "form", "Tên tài khoản hoặc email đã tồn tại, hoặc đăng ký thất bại!");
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

        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        if (field != null) {
            json.addProperty("field", field);
        }
        if (message != null) {
            json.addProperty("message", message);
        }
        out.print(GSON.toJson(json));
    }
}