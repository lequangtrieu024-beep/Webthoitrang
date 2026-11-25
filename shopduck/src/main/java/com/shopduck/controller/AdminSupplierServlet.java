package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.dao.SupplierDAO;
import com.shopduck.model.Product;
import com.shopduck.model.ProductColorQuantity;
import com.shopduck.model.Supplier;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/suppliers")
public class AdminSupplierServlet extends HttpServlet {

    private final SupplierDAO supplierDAO = new SupplierDAO();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // Hỗ trợ AJAX lấy danh sách supplier (trả JSON) cho dropdown
            String ajax = request.getParameter("ajax");
            if ("list".equalsIgnoreCase(ajax)) {
                List<Supplier> activeList = supplierDAO.getActiveSuppliers();
                response.setContentType("application/json; charset=UTF-8");
                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < activeList.size(); i++) {
                    Supplier s = activeList.get(i);
                    json.append(String.format("{\"id\":%d,\"code\":\"%s\",\"name\":\"%s\"}",
                            s.getId(),
                            escapeJson(s.getCode()),
                            escapeJson(s.getName())));
                    if (i < activeList.size() - 1) json.append(",");
                }
                json.append("]");
                response.getWriter().write(json.toString());
                return;
            }

            // Hỗ trợ AJAX lấy danh sách sản phẩm & tồn kho từng màu của 1 nhà cung cấp
            String action = request.getParameter("action");
            if ("getSupplierInventory".equalsIgnoreCase(action) || "getProducts".equalsIgnoreCase(action)) {
                int supId = 0;
                try {
                    supId = Integer.parseInt(request.getParameter("supplierId"));
                } catch (Exception ignored) {}

                List<Product> prods = productDAO.getProductsBySupplier(supId);
                response.setContentType("application/json; charset=UTF-8");
                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < prods.size(); i++) {
                    Product p = prods.get(i);
                    json.append("{")
                        .append("\"id\":").append(p.getId()).append(",")
                        .append("\"code\":\"").append(escapeJson(p.getCode())).append("\",")
                        .append("\"name\":\"").append(escapeJson(p.getName())).append("\",")
                        .append("\"price\":").append(p.getPrice()).append(",")
                        .append("\"stock\":").append(p.getStock()).append(",")
                        .append("\"image\":\"").append(escapeJson(p.getImage() != null ? p.getImage() : "")).append("\",")
                        .append("\"colors\":[");
                    List<ProductColorQuantity> colors = p.getColorQuantities();
                    if (colors != null) {
                        for (int j = 0; j < colors.size(); j++) {
                            ProductColorQuantity c = colors.get(j);
                            json.append("{")
                                .append("\"id\":").append(c.getId()).append(",")
                                .append("\"colorName\":\"").append(escapeJson(c.getColorName())).append("\",")
                                .append("\"colorCode\":\"").append(escapeJson(c.getColorCode())).append("\",")
                                .append("\"quantity\":").append(c.getQuantity())
                                .append("}");
                            if (j < colors.size() - 1) json.append(",");
                        }
                    }
                    json.append("]}");
                    if (i < prods.size() - 1) json.append(",");
                }
                json.append("]");
                response.getWriter().write(json.toString());
                return;
            }

            List<Supplier> suppliers = supplierDAO.getAllSuppliers();
            int total = suppliers.size();
            long activeCount = suppliers.stream().filter(s -> "active".equalsIgnoreCase(s.getStatus())).count();
            long inactiveCount = total - activeCount;

            request.setAttribute("suppliers", suppliers);
            request.setAttribute("totalSuppliers", total);
            request.setAttribute("activeSuppliers", activeCount);
            request.setAttribute("inactiveSuppliers", inactiveCount);

            request.getRequestDispatcher("/admin/suppliers.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Lỗi tải danh sách nhà cung cấp", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("add".equalsIgnoreCase(action)) {
                addSupplier(request, response);
            } else if ("update".equalsIgnoreCase(action)) {
                updateSupplier(request, response);
            } else if ("delete".equalsIgnoreCase(action)) {
                deleteSupplier(request, response);
            } else if ("restockSupplierColor".equalsIgnoreCase(action)) {
                handleRestockSupplierColor(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/suppliers");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=server_error");
        }
    }

    private void handleRestockSupplierColor(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            int supplierId = Integer.parseInt(request.getParameter("supplierId"));
            int productId = Integer.parseInt(request.getParameter("productId"));

            String[] colorNames = request.getParameterValues("colorAddName");
            String[] colorQtys = request.getParameterValues("colorAddQty");
            Map<String, Integer> map = new LinkedHashMap<>();

            if (colorNames != null && colorQtys != null) {
                for (int i = 0; i < colorNames.length; i++) {
                    String cName = colorNames[i];
                    if (cName == null || cName.isBlank()) continue;
                    int q = 0;
                    if (i < colorQtys.length) {
                        try { q = Integer.parseInt(colorQtys[i]); } catch (Exception ignored) {}
                    }
                    if (q > 0) {
                        map.put(cName.trim(), q);
                    }
                }
            }

            if (!map.isEmpty()) {
                productDAO.restockProductColors(productId, map, supplierId);
                response.sendRedirect(request.getContextPath() + "/admin/suppliers?msg=restock_success");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=invalid_qty");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=server_error");
        }
    }

    private void addSupplier(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String code = request.getParameter("code");
        if (code == null || code.isBlank() || supplierDAO.existsByCode(code.trim())) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=code_exists");
            return;
        }

        Supplier s = new Supplier();
        s.setCode(code.trim().toUpperCase());
        s.setName(request.getParameter("name"));
        s.setContactName(request.getParameter("contactName"));
        s.setPhone(request.getParameter("phone"));
        s.setEmail(request.getParameter("email"));
        s.setAddress(request.getParameter("address"));
        s.setStatus(request.getParameter("status") != null ? request.getParameter("status") : "active");
        s.setNotes(request.getParameter("notes"));

        boolean success = supplierDAO.addSupplier(s);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?msg=added");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=failed");
        }
    }

    private void updateSupplier(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String code = request.getParameter("code");

        Supplier s = new Supplier();
        s.setId(id);
        s.setCode(code != null ? code.trim().toUpperCase() : "");
        s.setName(request.getParameter("name"));
        s.setContactName(request.getParameter("contactName"));
        s.setPhone(request.getParameter("phone"));
        s.setEmail(request.getParameter("email"));
        s.setAddress(request.getParameter("address"));
        s.setStatus(request.getParameter("status"));
        s.setNotes(request.getParameter("notes"));

        boolean success = supplierDAO.updateSupplier(s);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?msg=updated");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=failed");
        }
    }

    private void deleteSupplier(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        boolean success = supplierDAO.deleteSupplier(id);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?msg=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers?error=failed");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\"", "\\\"").replace("\n", " ").replace("\r", "");
    }
}

