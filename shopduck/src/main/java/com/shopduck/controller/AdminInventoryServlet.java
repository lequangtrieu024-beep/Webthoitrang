package com.shopduck.controller;

import com.shopduck.config.DBConnection;
import com.shopduck.dao.CategoryDAO;
import com.shopduck.dao.ProductDAO;
import com.shopduck.dao.SupplierDAO;
import com.shopduck.model.Category;
import com.shopduck.model.Product;
import com.shopduck.model.ProductColorQuantity;
import com.shopduck.model.ProductImage;
import com.shopduck.model.Supplier;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/admin/inventory")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 25 * 1024 * 1024,       // 25MB
        maxRequestSize = 50 * 1024 * 1024     // 50MB
)
public class AdminInventoryServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final SupplierDAO supplierDAO = new SupplierDAO();

    private static final String UPLOAD_DIR = "D:/ShopDuck/uploads/images";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        String action = request.getParameter("action");
        if ("getColors".equalsIgnoreCase(action)) {
            response.setContentType("application/json; charset=UTF-8");
            int pId = 0;
            try {
                pId = Integer.parseInt(request.getParameter("productId"));
            } catch (Exception ignored) {}
            List<ProductColorQuantity> colors = productDAO.getProductColorQuantities(pId);
            StringBuilder sb = new StringBuilder("[");
            for (int i = 0; i < colors.size(); i++) {
                ProductColorQuantity c = colors.get(i);
                sb.append(String.format("{\"id\":%d,\"productId\":%d,\"colorName\":\"%s\",\"colorCode\":\"%s\",\"quantity\":%d}",
                        c.getId(), c.getProductId(),
                        c.getColorName() != null ? c.getColorName().replace("\"", "\\\"") : "",
                        c.getColorCode() != null ? c.getColorCode().replace("\"", "\\\"") : "#111827",
                        c.getQuantity()));
                if (i < colors.size() - 1) sb.append(",");
            }
            sb.append("]");
            response.getWriter().write(sb.toString());
            return;
        }

        List<Product> allProducts;
        List<Category> categories;
        List<Supplier> suppliers;
        try {
            allProducts = productDAO.getAllProducts();
            categories = categoryDAO.getAllCategories();
            suppliers = supplierDAO.getActiveSuppliers();
        } catch (Exception e) {
            throw new ServletException("Cannot load inventory data", e);
        }

        // Thống kê kho
        long totalProducts = allProducts.size();
        long totalQuantity = 0;
        long lowStockCount = 0;
        long outOfStockCount = 0;
        double totalInventoryValue = 0;

        for (Product p : allProducts) {
            int q = p.getStock();
            totalQuantity += q;
            totalInventoryValue += (q * p.getPrice());

            if (q <= 0 || "out_of_stock".equalsIgnoreCase(p.getStatus())) {
                outOfStockCount++;
            } else if (q <= 10) {
                lowStockCount++;
            }
        }

        // Lọc theo trạng thái kho
        String stockStatus = request.getParameter("status");
        String categoryIdParam = request.getParameter("categoryId");
        String supplierIdParam = request.getParameter("supplierId");
        String search = request.getParameter("search");

        List<Product> filtered = new ArrayList<>(allProducts);

        if (stockStatus != null && !stockStatus.isBlank() && !"all".equalsIgnoreCase(stockStatus)) {
            filtered = filtered.stream().filter(p -> {
                int q = p.getStock();
                return switch (stockStatus) {
                    case "out_of_stock" -> q <= 0 || "out_of_stock".equalsIgnoreCase(p.getStatus());
                    case "low_stock" -> (q > 0 && q <= 10);
                    case "in_stock" -> q > 10 && !"out_of_stock".equalsIgnoreCase(p.getStatus());
                    default -> true;
                };
            }).toList();
        }

        if (categoryIdParam != null && !categoryIdParam.isBlank() && !"all".equalsIgnoreCase(categoryIdParam)) {
            try {
                int catId = Integer.parseInt(categoryIdParam);
                filtered = filtered.stream().filter(p -> p.getCategoryId() == catId).toList();
            } catch (NumberFormatException ignored) {}
        }

        if (supplierIdParam != null && !supplierIdParam.isBlank() && !"all".equalsIgnoreCase(supplierIdParam)) {
            try {
                int supId = Integer.parseInt(supplierIdParam);
                filtered = filtered.stream().filter(p -> p.getSupplierId() != null && p.getSupplierId() == supId).toList();
            } catch (NumberFormatException ignored) {}
        }

        if (search != null && !search.isBlank()) {
            String q = search.trim().toLowerCase();
            filtered = filtered.stream().filter(p ->
                    (p.getName() != null && p.getName().toLowerCase().contains(q)) ||
                    (p.getCode() != null && p.getCode().toLowerCase().contains(q))
            ).toList();
        }

        request.setAttribute("products", filtered);
        request.setAttribute("categories", categories);
        request.setAttribute("suppliers", suppliers);
        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("totalQuantity", totalQuantity);
        request.setAttribute("lowStockCount", lowStockCount);
        request.setAttribute("outOfStockCount", outOfStockCount);
        request.setAttribute("totalInventoryValue", totalInventoryValue);
        request.setAttribute("selectedStatus", stockStatus);
        request.setAttribute("selectedCategory", categoryIdParam);
        request.setAttribute("selectedSupplier", supplierIdParam);
        request.setAttribute("searchKeyword", search);

        Map<Integer, List<ProductColorQuantity>> productColorMap = productDAO.getAllProductColorQuantities();
        request.setAttribute("productColorMap", productColorMap);

        request.getRequestDispatcher("/admin/inventory.jsp").forward(request, response);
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

        String action = request.getParameter("action");

        if ("importNewProduct".equalsIgnoreCase(action)) {
            handleImportNewProduct(request, response);
        } else if ("restock".equalsIgnoreCase(action)) {
            handleRestock(request, response);
        } else if ("updateStock".equalsIgnoreCase(action)) {
            handleUpdateStock(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/inventory");
        }
    }

    /**
     * Nhập mặt hàng mới riêng biệt từ Nhà cung cấp (Tạo sản phẩm mới độc lập vào kho)
     */
    private void handleImportNewProduct(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            String name = request.getParameter("name");
            String code = request.getParameter("code");
            String categoryIdParam = request.getParameter("categoryId");
            String supplierIdParam = request.getParameter("supplierId");
            String priceParam = request.getParameter("price");
            String stockParam = request.getParameter("stock");
            String description = request.getParameter("description");

            if (name == null || name.isBlank() || categoryIdParam == null || priceParam == null || stockParam == null) {
                response.sendRedirect(request.getContextPath() + "/admin/inventory?error=missing_fields");
                return;
            }

            int categoryId = Integer.parseInt(categoryIdParam);
            double price = Double.parseDouble(priceParam);
            int stock = Integer.parseInt(stockParam);

            // Kiểm tra phân loại số lượng theo từng màu sắc nhập kho
            String[] importColorNames = request.getParameterValues("importColorName");
            String[] importColorCodes = request.getParameterValues("importColorCode");
            String[] importColorStocks = request.getParameterValues("importColorStock");

            List<ProductColorQuantity> initialColors = new ArrayList<>();
            int totalColorStock = 0;
            if (importColorNames != null && importColorNames.length > 0) {
                for (int i = 0; i < importColorNames.length; i++) {
                    String cName = importColorNames[i];
                    if (cName == null || cName.isBlank()) continue;
                    String cCode = (importColorCodes != null && i < importColorCodes.length && !importColorCodes[i].isBlank()) ? importColorCodes[i] : "#111827";
                    int q = 0;
                    if (importColorStocks != null && i < importColorStocks.length) {
                        try { q = Integer.parseInt(importColorStocks[i]); } catch (Exception ignored) {}
                    }
                    q = Math.max(0, q);
                    totalColorStock += q;
                    initialColors.add(new ProductColorQuantity(0, cName.trim(), cCode.trim(), q));
                }
            }

            if (!initialColors.isEmpty()) {
                stock = totalColorStock;
            }

            Integer supplierId = null;
            if (supplierIdParam != null && !supplierIdParam.isBlank()) {
                int sid = Integer.parseInt(supplierIdParam);
                if (sid > 0) supplierId = sid;
            }

            // Sinh mã code SKU tự động nếu để trống
            if (code == null || code.isBlank()) {
                code = "NCC-" + (System.currentTimeMillis() % 1000000);
            } else {
                code = code.trim().toUpperCase();
            }

            // Kiểm tra trùng mã SKU
            if (productDAO.existsByCode(code)) {
                code = code + "-" + (System.currentTimeMillis() % 1000);
            }

            String status;
            if (stock <= 0) {
                status = "out_of_stock";
            } else if (stock <= 10) {
                status = "low_stock";
            } else {
                status = "active";
            }

            // Lưu ảnh sản phẩm nếu có
            Part imagePart = null;
            try {
                imagePart = request.getPart("image");
            } catch (Exception ignored) {}

            String imageName = null;
            if (imagePart != null && imagePart.getSize() > 0) {
                imageName = saveUploadedFile(imagePart);
            }

            Product product = new Product();
            product.setName(name.trim());
            product.setCode(code);
            product.setCategoryId(categoryId);
            product.setSupplierId(supplierId);
            product.setPrice(price);
            product.setStock(stock);
            product.setStatus(status);
            product.setImage(imageName);
            product.setDescription(description);

            int newId = productDAO.addProductAndReturnId(product);
            if (newId > 0) {
                // Lưu phân loại màu sắc ban đầu vào kho
                if (!initialColors.isEmpty()) {
                    for (ProductColorQuantity pcq : initialColors) {
                        pcq.setProductId(newId);
                    }
                    productDAO.setProductColorQuantities(newId, initialColors);
                }

                if (imageName != null && !imageName.isBlank()) {
                    ProductImage pImg = new ProductImage();
                    pImg.setProductId(newId);
                    pImg.setImageUrl(imageName);
                    String primaryColor = (!initialColors.isEmpty()) ? initialColors.get(0).getColorName() : "Mặc định";
                    String primaryCode = (!initialColors.isEmpty()) ? initialColors.get(0).getColorCode() : "#111827";
                    pImg.setColorName(primaryColor);
                    pImg.setColorCode(primaryCode);
                    pImg.setPrimary(true);
                    pImg.setSortOrder(1);
                    productDAO.addProductImage(pImg);
                }
                response.sendRedirect(request.getContextPath() + "/admin/inventory?msg=import_new_success");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/inventory?error=server_error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/inventory?error=server_error");
        }
    }

    private void handleRestock(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            String supplierIdParam = request.getParameter("supplierId");
            int supplierId = 0;
            if (supplierIdParam != null && !supplierIdParam.isBlank()) {
                try {
                    supplierId = Integer.parseInt(supplierIdParam);
                } catch (NumberFormatException ignored) {}
            }

            // 1. Kiểm tra xem có dữ liệu nhập thêm theo từng màu sắc không
            String[] colorNames = request.getParameterValues("colorAddName");
            String[] colorQtys = request.getParameterValues("colorAddQty");
            Map<String, Integer> additionalPerColor = new LinkedHashMap<>();

            if (colorNames != null && colorQtys != null) {
                for (int i = 0; i < colorNames.length; i++) {
                    String cName = colorNames[i];
                    if (cName == null || cName.isBlank()) continue;
                    int q = 0;
                    if (i < colorQtys.length) {
                        try { q = Integer.parseInt(colorQtys[i]); } catch (Exception ignored) {}
                    }
                    if (q > 0) {
                        additionalPerColor.put(cName.trim(), q);
                    }
                }
            }

            if (!additionalPerColor.isEmpty()) {
                productDAO.restockProductColors(productId, additionalPerColor, supplierId > 0 ? supplierId : null);
                response.sendRedirect(request.getContextPath() + "/admin/inventory?msg=restock_success");
                return;
            }

            // 2. Fallback nếu chỉ nhập một số lượng tổng chung
            int addQty = Integer.parseInt(request.getParameter("additionalQuantity"));
            if (addQty <= 0) {
                response.sendRedirect(request.getContextPath() + "/admin/inventory?error=invalid_qty");
                return;
            }

            String sql = """
                UPDATE products
                SET status = CASE
                        WHEN (quantity + ?) <= 0 THEN 'out_of_stock'
                        WHEN (quantity + ?) <= 10 THEN 'low_stock'
                        ELSE 'active'
                    END,
                    quantity = quantity + ?,
                    supplier_id = CASE WHEN ? > 0 THEN ? ELSE supplier_id END
                WHERE id = ?
            """;

            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {

                ps.setInt(1, addQty);
                ps.setInt(2, addQty);
                ps.setInt(3, addQty);
                ps.setInt(4, supplierId);
                ps.setInt(5, supplierId);
                ps.setInt(6, productId);

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    response.sendRedirect(request.getContextPath() + "/admin/inventory?msg=restock_success");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/inventory?error=product_not_found");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/inventory?error=server_error");
        }
    }

    private void handleUpdateStock(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            String supplierIdParam = request.getParameter("supplierId");
            Integer supplierId = null;
            if (supplierIdParam != null && !supplierIdParam.isBlank()) {
                try {
                    int sid = Integer.parseInt(supplierIdParam);
                    if (sid > 0) supplierId = sid;
                } catch (NumberFormatException ignored) {}
            }

            // 1. Kiểm tra cập nhật tồn kho theo từng màu sắc
            String[] colorNames = request.getParameterValues("colorUpdateName");
            String[] colorCodes = request.getParameterValues("colorUpdateCode");
            String[] colorQtys = request.getParameterValues("colorUpdateQty");

            if (colorNames != null && colorNames.length > 0) {
                List<ProductColorQuantity> colorList = new ArrayList<>();
                for (int i = 0; i < colorNames.length; i++) {
                    String cName = colorNames[i];
                    if (cName == null || cName.isBlank()) continue;
                    String cCode = (colorCodes != null && i < colorCodes.length && !colorCodes[i].isBlank()) ? colorCodes[i] : "#111827";
                    int q = 0;
                    if (colorQtys != null && i < colorQtys.length) {
                        try { q = Integer.parseInt(colorQtys[i]); } catch (Exception ignored) {}
                    }
                    colorList.add(new ProductColorQuantity(productId, cName.trim(), cCode.trim(), Math.max(0, q)));
                }

                if (!colorList.isEmpty()) {
                    productDAO.setProductColorQuantities(productId, colorList);
                    if (supplierId != null) {
                        String sqlSup = "UPDATE products SET supplier_id = ? WHERE id = ?";
                        try (Connection conn = DBConnection.getConnection();
                             PreparedStatement psSup = conn.prepareStatement(sqlSup)) {
                            psSup.setInt(1, supplierId);
                            psSup.setInt(2, productId);
                            psSup.executeUpdate();
                        }
                    }
                    response.sendRedirect(request.getContextPath() + "/admin/inventory?msg=update_success");
                    return;
                }
            }

            // 2. Fallback nếu chỉ cập nhật 1 số lượng tổng
            int newQty = Integer.parseInt(request.getParameter("quantity"));
            String status = request.getParameter("status");

            if (newQty < 0) {
                response.sendRedirect(request.getContextPath() + "/admin/inventory?error=invalid_qty");
                return;
            }

            if (status == null || status.isBlank()) {
                if (newQty <= 0) status = "out_of_stock";
                else if (newQty <= 10) status = "low_stock";
                else status = "active";
            }

            String sql = "UPDATE products SET quantity = ?, status = ?, supplier_id = ? WHERE id = ?";

            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {

                ps.setInt(1, newQty);
                ps.setString(2, status);
                if (supplierId != null) {
                    ps.setInt(3, supplierId);
                } else {
                    ps.setNull(3, Types.INTEGER);
                }
                ps.setInt(4, productId);

                ps.executeUpdate();
                response.sendRedirect(request.getContextPath() + "/admin/inventory?msg=update_success");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/inventory?error=server_error");
        }
    }

    private String saveUploadedFile(Part imagePart) throws IOException {
        if (imagePart == null || imagePart.getSize() <= 0) {
            return null;
        }

        String submittedFileName = extractFileName(imagePart);
        if (submittedFileName == null || submittedFileName.isBlank()) {
            return null;
        }

        String extension = "";
        int dotIndex = submittedFileName.lastIndexOf('.');
        if (dotIndex >= 0) {
            extension = submittedFileName.substring(dotIndex).toLowerCase();
        }

        String newFileName = "prod_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 6) + extension;

        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        File targetFile = new File(uploadDir, newFileName);
        try (InputStream input = imagePart.getInputStream()) {
            Files.copy(input, targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        return newFileName;
    }

    private String extractFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp == null) return null;
        for (String token : contentDisp.split(";")) {
            if (token.trim().startsWith("filename")) {
                String fileName = token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                return fileName.substring(fileName.lastIndexOf('\\') + 1);
            }
        }
        return null;
    }
}
