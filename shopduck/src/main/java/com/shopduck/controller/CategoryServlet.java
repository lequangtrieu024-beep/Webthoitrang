package com.shopduck.controller;

import com.shopduck.dao.CategoryDAO;
import com.shopduck.model.Category;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/categories")
public class CategoryServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    // =====================================
    // HIỂN THỊ DANH SÁCH DANH MỤC
    // =====================================
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        try {
            // Hỗ trợ AJAX lấy danh mục con theo parentId
            String ajaxAction = request.getParameter("ajax");
            if ("subcategories".equalsIgnoreCase(ajaxAction)) {
                int parentId = 0;
                try {
                    parentId = Integer.parseInt(request.getParameter("parentId"));
                } catch (Exception ignored) {}
                List<Category> subs = categoryDAO.getChildCategories(parentId);
                response.setContentType("application/json; charset=UTF-8");
                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < subs.size(); i++) {
                    Category c = subs.get(i);
                    json.append(String.format("{\"id\":%d,\"name\":\"%s\",\"code\":\"%s\"}",
                            c.getId(),
                            escapeJson(c.getName()),
                            escapeJson(c.getCode())));
                    if (i < subs.size() - 1) json.append(",");
                }
                json.append("]");
                response.getWriter().write(json.toString());
                return;
            }

            List<Category> categories = categoryDAO.getAllCategories();
            List<Category> parentCategories = categoryDAO.getParentCategories();

            request.setAttribute("categories", categories);
            request.setAttribute("parentCategories", parentCategories);

            int activeCount = 0;
            int inactiveCount = 0;
            int parentCount = 0;
            int subCount = 0;

            for (Category category : categories) {
                if ("active".equalsIgnoreCase(category.getStatus())) {
                    activeCount++;
                } else {
                    inactiveCount++;
                }
                if (category.getParentId() == null || category.getParentId() == 0) {
                    parentCount++;
                } else {
                    subCount++;
                }
            }

            request.setAttribute("activeCategoryCount", activeCount);
            request.setAttribute("inactiveCategoryCount", inactiveCount);
            request.setAttribute("parentCategoryCount", parentCount);
            request.setAttribute("subCategoryCount", subCount);

            request.getRequestDispatcher("/admin/categories.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Không thể tải danh sách danh mục", e);
        }
    }

    // =====================================
    // THÊM - SỬA - XÓA
    // =====================================
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                addCategory(request, response);
            } else if ("update".equals(action)) {
                updateCategory(request, response);
            } else if ("delete".equals(action)) {
                deleteCategory(request, response);
            } else {
                response.getWriter().println("Action không hợp lệ!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("text/html; charset=UTF-8");
            response.getWriter().println("Có lỗi xảy ra: " + e.getMessage());
        }
    }

    private void addCategory(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws Exception {

        Category category = getCategoryFromRequest(request);

        if (categoryDAO.existsByCode(category.getCode())) {
            response.sendRedirect(request.getContextPath() + "/admin/categories?error=code_exists");
            return;
        }

        boolean result = categoryDAO.addCategory(category);
        if (result) {
            response.sendRedirect(request.getContextPath() + "/admin/categories?msg=added");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/categories?error=failed");
        }
    }

    private void updateCategory(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws Exception {

        int id = Integer.parseInt(request.getParameter("id"));
        Category category = getCategoryFromRequest(request);
        category.setId(id);

        boolean result = categoryDAO.updateCategory(category);
        if (result) {
            response.sendRedirect(request.getContextPath() + "/admin/categories?msg=updated");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/categories?error=failed");
        }
    }

    private void deleteCategory(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws Exception {

        int id = Integer.parseInt(request.getParameter("id"));
        boolean result = categoryDAO.deleteCategory(id);
        if (result) {
            response.sendRedirect(request.getContextPath() + "/admin/categories?msg=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/categories?error=failed");
        }
    }

    private Category getCategoryFromRequest(HttpServletRequest request) {
        Category category = new Category();
        category.setCode(request.getParameter("code"));
        category.setName(request.getParameter("name"));
        category.setDescription(request.getParameter("description"));
        category.setStatus(request.getParameter("status"));

        String parentIdStr = request.getParameter("parentId");
        if (parentIdStr != null && !parentIdStr.isBlank()) {
            try {
                int pId = Integer.parseInt(parentIdStr);
                if (pId > 0) {
                    category.setParentId(pId);
                } else {
                    category.setParentId(null);
                }
            } catch (NumberFormatException e) {
                category.setParentId(null);
            }
        } else {
            category.setParentId(null);
        }

        return category;
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\"", "\\\"").replace("\n", " ").replace("\r", "");
    }
}
