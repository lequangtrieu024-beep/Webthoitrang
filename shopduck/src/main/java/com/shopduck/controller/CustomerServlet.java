package com.shopduck.controller;

import com.shopduck.dao.CustomerDAO;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Customer;
import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/customers")
public class CustomerServlet extends HttpServlet {

    private CustomerDAO customerDAO;
    private OrderDAO orderDAO;

    @Override
    public void init() {
        customerDAO = new CustomerDAO();
        orderDAO = new OrderDAO();
    }


    // =================================================
    // GET
    // =================================================
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if (action == null) {

            action = "list";
        }

        switch (action) {

            case "list":
                listCustomers(request, response);
                break;

            case "search":
                searchCustomers(request, response);
                break;

            case "delete":
                response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Thao tác xóa phải dùng POST.");
                break;

            case "orders":
                getCustomerOrders(request, response);
                break;

            default:
                listCustomers(request, response);
                break;
        }
    }


    // =================================================
    // POST
    // =================================================
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if (action == null) {

            action = "";
        }

        switch (action) {

            case "add":
                addCustomer(request, response);
                break;

            case "update":
                updateCustomer(request, response);
                break;

            case "delete":
                deleteCustomer(request, response);
                break;

            default:
                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/customers"
                );
                break;
        }
    }


    // =================================================
    // HIỂN THỊ DANH SÁCH
    // =================================================
    private void listCustomers(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws ServletException, IOException {

        List<Customer> customers =
                customerDAO.getAllCustomers();

        request.setAttribute("customers", customers);
        request.setAttribute("totalCustomers", customerDAO.countCustomers());
        request.setAttribute("activeCustomers", customerDAO.countCustomersByStatus("active"));
        request.setAttribute("lockedCustomers", customerDAO.countCustomersByStatus("locked"));
        request.setAttribute("newCustomers", customerDAO.countNewCustomers(7));

        RequestDispatcher dispatcher =
                request.getRequestDispatcher(
                        "/admin/customers.jsp"
                );

        dispatcher.forward(
                request,
                response
        );
    }


    // =================================================
    // TÌM KIẾM
    // =================================================
    private void searchCustomers(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws ServletException, IOException {

        String keyword =
                request.getParameter("keyword");

        if (keyword == null) {

            keyword = "";
        }

        List<Customer> customers =
                customerDAO.searchCustomers(keyword);

        request.setAttribute("customers", customers);
        request.setAttribute("keyword", keyword);
        request.setAttribute("totalCustomers", customerDAO.countCustomers());
        request.setAttribute("activeCustomers", customerDAO.countCustomersByStatus("active"));
        request.setAttribute("lockedCustomers", customerDAO.countCustomersByStatus("locked"));
        request.setAttribute("newCustomers", customerDAO.countNewCustomers(7));

        RequestDispatcher dispatcher =
                request.getRequestDispatcher(
                        "/admin/customers.jsp"
                );

        dispatcher.forward(
                request,
                response
        );
    }


    // =================================================
    // THÊM KHÁCH HÀNG
    // =================================================
    private void addCustomer(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws IOException {

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String address = request.getParameter("address");
        String status = request.getParameter("status");

        if (fullName == null || fullName.isBlank()
                || !com.shopduck.util.ValidationUtil.isValidEmail(email)
                || (phone != null && !phone.isBlank() && !com.shopduck.util.ValidationUtil.isValidPhone(phone))
                || !com.shopduck.util.ValidationUtil.isValidPassword(password)) {
            response.sendRedirect(request.getContextPath() + "/admin/customers?error=invalid_input");
            return;
        }

        Customer customer = new Customer();
        customer.setFullName(fullName.trim());
        customer.setEmail(email.trim().toLowerCase());
        customer.setPhone(phone != null && !phone.isBlank() ? com.shopduck.util.ValidationUtil.normalizePhone(phone) : "");
        customer.setPassword(password);
        customer.setAddress(address != null ? address.trim() : "");
        String cleanStatus = (status != null && ("active".equalsIgnoreCase(status) || "locked".equalsIgnoreCase(status)))
                ? status.trim().toLowerCase() : "active";
        customer.setStatus(cleanStatus);

        boolean ok = customerDAO.addCustomer(customer);

        response.sendRedirect(
                request.getContextPath()
                + "/admin/customers" + (ok ? "?msg=add_success" : "?error=add_failed")
        );
    }


    // =================================================
    // CẬP NHẬT
    // =================================================
    private void updateCustomer(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws IOException {

        try {
            Customer customer = new Customer();

            customer.setId(Integer.parseInt(request.getParameter("id")));
            customer.setFullName(request.getParameter("fullName"));
            customer.setEmail(request.getParameter("email"));
            customer.setPhone(request.getParameter("phone"));
            customer.setAddress(request.getParameter("address"));
            customer.setStatus(request.getParameter("status"));
            String pwd = request.getParameter("password");
            if (pwd != null && !pwd.trim().isEmpty()) {
                customer.setPassword(pwd.trim());
            }

            boolean ok = customerDAO.updateCustomer(customer);

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin/customers" + (ok ? "?msg=update_success" : "?error=update_failed")
            );
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/customers?error=invalid_id");
        }
    }


    // =================================================
    // XÓA
    // =================================================
    private void deleteCustomer(
            HttpServletRequest request,
            HttpServletResponse response
    )
            throws IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));

            boolean success = customerDAO.deleteCustomer(id);

            String redirectUrl = request.getContextPath() + "/admin/customers";

            if (success) {
                redirectUrl += "?msg=delete_success";
            } else {
                redirectUrl += "?error=delete_failed";
            }

            response.sendRedirect(redirectUrl);
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/customers?error=invalid_id");
        }
    }


    // =================================================
    // LẤY DANH SÁCH ĐƠN HÀNG VÀ SẢN PHẨM CỦA KHÁCH HÀNG (JSON)
    // =================================================
    private void getCustomerOrders(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        response.setContentType("application/json;charset=UTF-8");

        String customerIdParam = request.getParameter("customerId");
        if (customerIdParam == null || customerIdParam.isBlank()) {
            response.getWriter().write("[]");
            return;
        }

        try {
            int customerId = Integer.parseInt(customerIdParam);
            List<Order> orders = orderDAO.getOrdersByCustomerId(customerId);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < orders.size(); i++) {
                Order o = orders.get(i);
                if (i > 0) json.append(",");

                json.append("{")
                    .append("\"id\":").append(o.getId()).append(",")
                    .append("\"code\":\"").append(escape(o.getCode())).append("\",")
                    .append("\"status\":\"").append(escape(o.getStatus())).append("\",")
                    .append("\"paymentMethod\":\"").append(escape(o.getPaymentMethod())).append("\",")
                    .append("\"shippingAddress\":\"").append(escape(o.getShippingAddress())).append("\",")
                    .append("\"totalAmount\":").append(o.getTotalAmount() != null ? o.getTotalAmount() : 0).append(",")
                    .append("\"createdAt\":\"").append(o.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(o.getCreatedAt()) : "").append("\",")
                    .append("\"items\":[");

                List<OrderDetail> items = o.getOrderDetails();
                if (items != null) {
                    for (int j = 0; j < items.size(); j++) {
                        OrderDetail item = items.get(j);
                        if (j > 0) json.append(",");
                        json.append("{")
                            .append("\"productId\":").append(item.getProductId()).append(",")
                            .append("\"productName\":\"").append(escape(item.getProductName())).append("\",")
                            .append("\"productImage\":\"").append(escape(item.getProductImage())).append("\",")
                            .append("\"quantity\":").append(item.getQuantity()).append(",")
                            .append("\"price\":").append(item.getPrice() != null ? item.getPrice() : 0).append(",")
                            .append("\"subtotal\":").append(item.getSubtotal() != null ? item.getSubtotal() : 0)
                            .append("}");
                    }
                }

                json.append("]}");
            }
            json.append("]");

            response.getWriter().write(json.toString());
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("[]");
        }
    }

    private String escape(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "\\r");
    }
}