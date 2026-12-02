package com.shopduck.controller;

import com.shopduck.dao.AdminDAO;
import com.shopduck.model.Admin;
import com.shopduck.util.ValidationUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/employees")
public class AdminEmployeeServlet extends HttpServlet {

    private final AdminDAO adminDAO = new AdminDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        // Kiểm tra quyền: Chỉ Quản trị viên (admin) mới được quản lý nhân sự
        String currentRole = (String) session.getAttribute("adminRole");
        if (!"admin".equalsIgnoreCase(currentRole)) {
            response.sendRedirect(request.getContextPath() + "/admin/index?error=access_denied");
            return;
        }

        String action = request.getParameter("action");
        if ("delete".equalsIgnoreCase(action) || "toggleStatus".equalsIgnoreCase(action)) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Thao tác thay đổi dữ liệu phải dùng POST.");
            return;
        }

        listEmployees(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        String currentRole = (String) session.getAttribute("adminRole");
        if (!"admin".equalsIgnoreCase(currentRole)) {
            response.sendRedirect(request.getContextPath() + "/admin/index?error=access_denied");
            return;
        }

        String action = request.getParameter("action");
        if ("add".equalsIgnoreCase(action)) {
            addEmployee(request, response);
        } else if ("update".equalsIgnoreCase(action)) {
            updateEmployee(request, response);
        } else if ("toggleStatus".equalsIgnoreCase(action)) {
            toggleStatus(request, response);
        } else if ("delete".equalsIgnoreCase(action)) {
            deleteEmployee(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/employees");
        }
    }

    private void listEmployees(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession currentSession = request.getSession(false);
        if (currentSession != null) {
            Integer currentAdminId = (Integer) currentSession.getAttribute("adminId");
            if (currentAdminId != null) {
                Admin me = adminDAO.getAdminById(currentAdminId);
                if (me != null) {
                    currentSession.setAttribute("adminFullName", me.getFullName());
                    currentSession.setAttribute("adminEmail", me.getEmail());
                }
            }
        }

        List<Admin> employees = adminDAO.getAllAdmins();

        String roleFilter = request.getParameter("role");
        String search = request.getParameter("search");

        if (roleFilter != null && !roleFilter.isBlank() && !"all".equalsIgnoreCase(roleFilter)) {
            employees = employees.stream()
                    .filter(e -> roleFilter.equalsIgnoreCase(e.getRole()))
                    .toList();
        }

        if (search != null && !search.isBlank()) {
            String q = search.trim().toLowerCase();
            employees = employees.stream()
                    .filter(e -> (e.getFullName() != null && e.getFullName().toLowerCase().contains(q))
                            || (e.getUsername() != null && e.getUsername().toLowerCase().contains(q))
                            || (e.getEmail() != null && e.getEmail().toLowerCase().contains(q))
                            || (e.getPhone() != null && e.getPhone().contains(q)))
                    .toList();
        }

        List<Admin> allAdmins = adminDAO.getAllAdmins();
        long totalCount = allAdmins.size();
        long adminCount = allAdmins.stream().filter(Admin::isAdmin).count();
        long warehouseCount = allAdmins.stream().filter(Admin::isWarehouse).count();
        long salesCount = allAdmins.stream().filter(Admin::isSales).count();

        request.setAttribute("employees", employees);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("adminCount", adminCount);
        request.setAttribute("warehouseCount", warehouseCount);
        request.setAttribute("salesCount", salesCount);
        request.setAttribute("selectedRole", roleFilter);
        request.setAttribute("searchKeyword", search);

        request.getRequestDispatcher("/admin/employees.jsp").forward(request, response);
    }

    private void addEmployee(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String role = request.getParameter("role");

        if (username == null || username.isBlank() || password == null || password.isBlank() || fullName == null || fullName.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=missing_fields");
            return;
        }

        if (!ValidationUtil.isValidUsername(username) || !ValidationUtil.isValidPassword(password)) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_credentials_format");
            return;
        }

        if (email != null && !email.isBlank() && !ValidationUtil.isValidEmail(email)) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_email");
            return;
        }

        if (phone != null && !phone.isBlank() && !ValidationUtil.isValidPhone(phone)) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_phone");
            return;
        }

        String normalizedRole = ValidationUtil.normalizeEmployeeRole(role);
        if (normalizedRole == null) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_role");
            return;
        }

        Admin emp = new Admin();
        emp.setUsername(username.trim());
        emp.setPassword(password);
        emp.setFullName(fullName.trim());
        emp.setEmail(email != null && !email.isBlank() ? email.trim().toLowerCase() : null);
        emp.setPhone(phone != null && !phone.isBlank() ? ValidationUtil.normalizePhone(phone) : null);
        emp.setRole(normalizedRole);
        emp.setStatus("active");

        boolean ok = adminDAO.addAdmin(emp);
        if (ok) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?msg=add_success");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=add_failed");
        }
    }

    private void updateEmployee(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String role = request.getParameter("role");
            String password = request.getParameter("password");
            String status = request.getParameter("status");

            Admin emp = adminDAO.getAdminById(id);
            if (emp == null) {
                response.sendRedirect(request.getContextPath() + "/admin/employees?error=not_found");
                return;
            }

            if (fullName != null && !fullName.isBlank()) {
                emp.setFullName(fullName.trim());
            }
            if (email != null && !email.isBlank()) {
                if (!ValidationUtil.isValidEmail(email)) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_email");
                    return;
                }
                emp.setEmail(email.trim().toLowerCase());
            }
            if (phone != null && !phone.isBlank()) {
                if (!ValidationUtil.isValidPhone(phone)) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_phone");
                    return;
                }
                emp.setPhone(ValidationUtil.normalizePhone(phone));
            }
            if (role != null && !role.isBlank()) {
                String normalizedRole = ValidationUtil.normalizeEmployeeRole(role);
                if (normalizedRole == null) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_role");
                    return;
                }
                if (emp.isAdmin() && !"admin".equals(normalizedRole) && isLastActiveAdmin(id)) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=cannot_demote_last_admin");
                    return;
                }
                emp.setRole(normalizedRole);
            }
            if (password != null && !password.isBlank()) {
                if (!ValidationUtil.isValidPassword(password)) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_password");
                    return;
                }
                emp.setPassword(password);
            }
            if (status != null && !status.isBlank()) {
                String cleanStatus = status.trim().toLowerCase();
                if (!"active".equals(cleanStatus) && !"locked".equals(cleanStatus)) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_status");
                    return;
                }
                if ("locked".equals(cleanStatus) && (isSelf(request, id) || isLastActiveAdmin(id))) {
                    response.sendRedirect(request.getContextPath() + "/admin/employees?error=cannot_lock_admin");
                    return;
                }
                emp.setStatus(cleanStatus);
            }

            boolean ok = adminDAO.updateAdmin(emp);
            if (ok) {
                response.sendRedirect(request.getContextPath() + "/admin/employees?msg=update_success");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/employees?error=update_failed");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_id");
        }
    }

    private void toggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String status = request.getParameter("status");
            String cleanStatus = status != null ? status.trim().toLowerCase() : "";
            if (!"active".equals(cleanStatus) && !"locked".equals(cleanStatus)) {
                response.sendRedirect(request.getContextPath() + "/admin/employees?error=invalid_status");
                return;
            }
            if ("locked".equals(cleanStatus) && (isSelf(request, id) || isLastActiveAdmin(id))) {
                response.sendRedirect(request.getContextPath() + "/admin/employees?error=cannot_lock_admin");
                return;
            }
            adminDAO.toggleStatus(id, cleanStatus);
            response.sendRedirect(request.getContextPath() + "/admin/employees?msg=status_updated");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=error");
        }
    }

    private void deleteEmployee(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            if (isSelf(request, id) || isLastActiveAdmin(id)) {
                response.sendRedirect(request.getContextPath() + "/admin/employees?error=cannot_delete_admin");
                return;
            }
            adminDAO.deleteAdmin(id);
            response.sendRedirect(request.getContextPath() + "/admin/employees?msg=deleted");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/employees?error=error");
        }
    }

    private boolean isSelf(HttpServletRequest request, int targetId) {
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute("adminId") instanceof Integer currentId && currentId == targetId;
    }

    private boolean isLastActiveAdmin(int targetId) {
        List<Admin> all = adminDAO.getAllAdmins();
        long activeOtherAdmins = all.stream()
                .filter(a -> a.getId() != targetId && a.isAdmin() && "active".equalsIgnoreCase(a.getStatus()))
                .count();
        Admin target = all.stream().filter(a -> a.getId() == targetId).findFirst().orElse(null);
        return target != null && target.isAdmin() && "active".equalsIgnoreCase(target.getStatus()) && activeOtherAdmins == 0;
    }
}
