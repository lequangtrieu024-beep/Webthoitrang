package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.model.Product;
import com.shopduck.dao.CategoryDAO;
import com.shopduck.model.Category;
import com.shopduck.dao.SupplierDAO;
import com.shopduck.model.Supplier;
import com.shopduck.model.ProductImage;
import com.shopduck.model.ProductColorQuantity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet({"/admin/products","/admin/products/*"})
// Cho phép nhận dữ liệu dạng multipart/form-data (hỗ trợ tải nhiều ảnh lớn)
@MultipartConfig(fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 50 * 1024 * 1024, // 50MB mỗi ảnh
        maxRequestSize = 250 * 1024 * 1024 // 250MB cho toàn bộ request
)
public class ProductServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final SupplierDAO supplierDAO = new SupplierDAO();

    // Thư mục THẬT trên ổ đĩa để lưu ảnh sản phẩm
    private static final String UPLOAD_DIR = "D:/ShopDuck/uploads/images";

    // =====================================
    // HIỂN THỊ DANH SÁCH SẢN PHẨM
    // =====================================
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {

        String action = request.getParameter("action");
        if ("getColors".equalsIgnoreCase(action)) {
            response.setContentType("application/json; charset=UTF-8");
            int pId = parseIntSafe(request.getParameter("productId"), 0);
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

        List<Product> products;
        List<Category> categories;
        List<Category> parentCategories;
        List<Supplier> suppliers;

        try {
            products = productDAO.getAllProducts();
            categories = categoryDAO.getAllCategories();
            parentCategories = categoryDAO.getParentCategories();
            suppliers = supplierDAO.getActiveSuppliers();
        } catch (Exception e) {
            throw new ServletException("Unable to load data", e);
        }

        long activeCount = products.stream()
                .filter(p -> !"inactive".equalsIgnoreCase(p.getStatus()) && p.getStock() > 10)
                .count();

        long lowStockCount = products.stream()
                .filter(p -> !"inactive".equalsIgnoreCase(p.getStatus()) && p.getStock() > 0 && p.getStock() <= 10)
                .count();

        long inactiveCount = products.stream()
                .filter(p -> "inactive".equalsIgnoreCase(p.getStatus()) || p.getStock() <= 0)
                .count();

        java.util.Map<Integer, Integer> imageCountMap = productDAO.getAllProductImageCounts();
        Map<Integer, List<ProductColorQuantity>> productColorMap = productDAO.getAllProductColorQuantities();

        request.setAttribute("products", products);
        request.setAttribute("categories", categories);
        request.setAttribute("parentCategories", parentCategories);
        request.setAttribute("suppliers", suppliers);
        request.setAttribute("imageCountMap", imageCountMap);
        request.setAttribute("productColorMap", productColorMap);
        request.setAttribute("activeProductCount", activeCount);
        request.setAttribute("lowStockCount", lowStockCount);
        request.setAttribute("inactiveProductCount", inactiveCount);

        request.getRequestDispatcher("/admin/products.jsp")
                .forward(request, response);
    }

    // =====================================
    // HELPER: ĐỌC DỮ LIỆU AN TOÀN TỪ FORM MULTIPART
    // =====================================
    private String getFormParam(HttpServletRequest request, String name) {
        String val = null;
        try {
            val = request.getParameter(name);
        } catch (Exception ignored) {
        }
        if (val != null && !val.isBlank()) {
            return val.trim();
        }
        try {
            Part part = request.getPart(name);
            if (part != null && part.getSize() > 0) {
                String partVal = new String(part.getInputStream().readAllBytes(),
                        java.nio.charset.StandardCharsets.UTF_8).trim();
                if (!partVal.isBlank()) {
                    return partVal;
                }
            }
        } catch (Exception ignored) {
        }
        return (val != null) ? val.trim() : null;
    }

    private List<String> getFormParams(HttpServletRequest request, String name) {
        List<String> list = new ArrayList<>();
        try {
            String[] vals = request.getParameterValues(name);
            if (vals != null && vals.length > 0) {
                for (String v : vals) {
                    if (v != null) list.add(v.trim());
                }
                return list;
            }
        } catch (Exception ignored) {}
        try {
            for (Part part : request.getParts()) {
                if (part.getName() != null && part.getName().equals(name)) {
                    String partVal = new String(part.getInputStream().readAllBytes(),
                            java.nio.charset.StandardCharsets.UTF_8).trim();
                    list.add(partVal);
                }
            }
        } catch (Exception ignored) {}
        return list;
    }

    private List<ProductColorQuantity> extractColorQuantities(HttpServletRequest request, int productId,
            String defaultMainColor, String defaultMainCode, int fallbackStock) {
        Map<String, ProductColorQuantity> map = new LinkedHashMap<>();

        // 1. Nhận các mảng: colorVariantName, colorVariantCode, colorVariantQty
        List<String> names = getFormParams(request, "colorVariantName");
        List<String> codes = getFormParams(request, "colorVariantCode");
        List<String> qtys = getFormParams(request, "colorVariantQty");

        if (names.isEmpty()) {
            names = getFormParams(request, "color_name");
            codes = getFormParams(request, "color_code");
            qtys = getFormParams(request, "color_qty");
        }

        for (int i = 0; i < names.size(); i++) {
            String cName = names.get(i);
            if (cName == null || cName.isBlank()) continue;
            String cCode = (i < codes.size() && !codes.get(i).isBlank()) ? codes.get(i) : "#111827";
            int cQty = 0;
            if (i < qtys.size()) {
                cQty = parseIntSafe(qtys.get(i), 0);
            }
            ProductColorQuantity pcq = new ProductColorQuantity(productId, cName.trim(), cCode.trim(), Math.max(0, cQty));
            map.put(cName.trim().toLowerCase(), pcq);
        }

        // 2. Nhận các tham số đánh số index: colorVariantName_0, colorVariantCode_0, colorVariantQty_0
        for (int i = 0; i < 50; i++) {
            String cName = getFormParam(request, "colorVariantName_" + i);
            if (cName == null || cName.isBlank()) {
                cName = getFormParam(request, "colorName_" + i);
            }
            if (cName != null && !cName.isBlank()) {
                String cCode = getFormParam(request, "colorVariantCode_" + i);
                if (cCode == null || cCode.isBlank()) cCode = getFormParam(request, "colorCode_" + i);
                if (cCode == null || cCode.isBlank()) cCode = "#111827";

                String qtyStr = getFormParam(request, "colorVariantQty_" + i);
                if (qtyStr == null || qtyStr.isBlank()) qtyStr = getFormParam(request, "colorQty_" + i);
                int cQty = parseIntSafe(qtyStr, 0);

                ProductColorQuantity pcq = new ProductColorQuantity(productId, cName.trim(), cCode.trim(), Math.max(0, cQty));
                map.put(cName.trim().toLowerCase(), pcq);
            }
        }

        // 3. Nếu chưa có màu nào trong bảng phân loại, lấy màu chính & tồn kho chung làm mặc định
        if (map.isEmpty()) {
            String mName = (defaultMainColor != null && !defaultMainColor.isBlank()) ? defaultMainColor.trim() : "Mặc định";
            String mCode = (defaultMainCode != null && !defaultMainCode.isBlank()) ? defaultMainCode.trim() : "#111827";
            int mQty = Math.max(0, fallbackStock);
            map.put(mName.toLowerCase(), new ProductColorQuantity(productId, mName, mCode, mQty));
        }

        return new ArrayList<>(map.values());
    }

    private int parseIntSafe(String val, int defaultVal) {
        if (val == null || val.isBlank())
            return defaultVal;
        try {
            return Integer.parseInt(val.trim());
        } catch (Exception e) {
            return defaultVal;
        }
    }

    private double parseDoubleSafe(String val, double defaultVal) {
        if (val == null || val.isBlank())
            return defaultVal;
        try {
            return Double.parseDouble(val.trim().replace(",", ""));
        } catch (Exception e) {
            return defaultVal;
        }
    }

    // =====================================
    // THÊM - SỬA - XÓA
    // =====================================
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = getFormParam(request, "action");
        if (action == null || action.isBlank()) {
            String idStr = getFormParam(request, "id");
            if (idStr != null && !idStr.isBlank()) {
                int pId = parseIntSafe(idStr, 0);
                if (pId > 0) {
                    action = "edit";
                }
            }
        }
        if (action == null || action.isBlank()) {
            action = "add";
        }

        try {
            if ("add".equalsIgnoreCase(action)) {
                addProduct(request, response);
            } else if ("update".equalsIgnoreCase(action) || "edit".equalsIgnoreCase(action)) {
                updateProduct(request, response);
            } else if ("delete".equalsIgnoreCase(action)) {
                deleteProduct(request, response);
            } else {
                response.getWriter().println("Action không hợp lệ: " + action);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<h3 style='color:red;'>Có lỗi: " + e.getMessage() + "</h3>");
            response.getWriter().println(
                    "<p><a href='" + request.getContextPath() + "/admin/products'>Quay lại trang sản phẩm</a></p>");
        }
    }

    // =====================================
    // THÊM SẢN PHẨM (KÈM NHIỀU ẢNH & MÀU SẮC)
    // =====================================
    private void addProduct(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        String name = getFormParam(request, "name");
        String newCode = getFormParam(request, "code");
        if (name == null || name.isBlank() || newCode == null || newCode.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=missing_fields");
            return;
        }

        Product product = new Product();
        product.setName(name);
        product.setCode(newCode);

        // Danh mục lớn (bắt buộc)
        int catId = parseIntSafe(getFormParam(request, "categoryId"), 0);
        if (catId <= 0) {
            List<Category> allCats = categoryDAO.getAllCategories();
            if (!allCats.isEmpty()) {
                catId = allCats.get(0).getId();
            }
        }
        product.setCategoryId(catId);

        // Danh mục con
        int subId = parseIntSafe(getFormParam(request, "subCategoryId"), 0);
        if (subId > 0) {
            product.setSubCategoryId(subId);
        }

        // Nhà cung cấp
        int supId = parseIntSafe(getFormParam(request, "supplierId"), 0);
        if (supId > 0) {
            product.setSupplierId(supId);
        }

        double price = parseDoubleSafe(getFormParam(request, "price"), 0.0);
        product.setPrice(price);

        int stock = parseIntSafe(getFormParam(request, "stock"), 0);
        String status = getFormParam(request, "status");
        if (!"inactive".equalsIgnoreCase(status)) {
            if (stock <= 0) {
                status = "out_of_stock";
            } else if (stock <= 10) {
                status = "low_stock";
            } else {
                status = "active";
            }
        }
        product.setStock(stock);
        product.setStatus(status);
        product.setDescription(getFormParam(request, "description"));

        // 1. Lưu ảnh đại diện chính (nếu người dùng có chọn file)
        Part mainImagePart = null;
        try {
            mainImagePart = request.getPart("image");
        } catch (Exception ignored) {
        }

        // Kiểm tra trùng mã sản phẩm trước khi thêm
        if (productDAO.existsByCode(newCode.trim())) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=code_exists");
            return;
        }

        String mainImageFileName = null;
        if (mainImagePart != null && mainImagePart.getSize() > 0) {
            mainImageFileName = saveUploadedFilePart(mainImagePart);
        }

        String mainColorName = getFormParam(request, "mainColorName");
        String mainColorCode = getFormParam(request, "mainColorCode");
        if (mainColorName == null || mainColorName.isBlank()) {
            mainColorName = "Be";
        }
        if (mainColorCode == null || mainColorCode.isBlank()) {
            mainColorCode = "#fef3c7";
        }

        // 2. Thu thập và lưu các ảnh chi tiết kèm màu sắc
        List<ProductImage> detailImageList = new ArrayList<>();
        int sortOrderCounter = 2;

        try {
            for (Part part : request.getParts()) {
                String partName = part.getName();
                if (partName != null && partName.startsWith("detailImage_") && part.getSize() > 0) {
                    String suffix = partName.substring("detailImage_".length());
                    String savedDetailFileName = saveUploadedFilePart(part);
                    if (savedDetailFileName != null && !savedDetailFileName.isBlank()) {
                        String cName = getFormParam(request, "detailColorName_" + suffix);
                        String cCode = getFormParam(request, "detailColorCode_" + suffix);
                        if (cName == null || cName.isBlank()) {
                            cName = mainColorName;
                        }
                        if (cCode == null || cCode.isBlank()) {
                            cCode = mainColorCode;
                        }

                        ProductImage img = new ProductImage();
                        img.setImageUrl(savedDetailFileName);
                        img.setColorName(cName != null ? cName.trim() : null);
                        img.setColorCode(cCode != null ? cCode.trim() : null);
                        img.setPrimary(false);
                        img.setSortOrder(sortOrderCounter++);
                        detailImageList.add(img);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if ((mainImageFileName == null || mainImageFileName.isBlank()) && !detailImageList.isEmpty()) {
            ProductImage first = detailImageList.remove(0);
            mainImageFileName = first.getImageUrl();
            mainColorName = first.getColorName();
            mainColorCode = first.getColorCode();
        }

        // Ensure there is an image reference; use placeholder if none
        if (mainImageFileName == null || mainImageFileName.isBlank()) {
            // you can adjust the placeholder file name as needed
            mainImageFileName = "no-image.png";
        }
        product.setImage(mainImageFileName);

        // Trích xuất số lượng theo từng màu sắc
        List<ProductColorQuantity> colorList = extractColorQuantities(request, 0, mainColorName, mainColorCode, stock);
        if (!colorList.isEmpty()) {
            int totalColorStock = 0;
            for (ProductColorQuantity pcq : colorList) {
                totalColorStock += pcq.getQuantity();
            }
            if (totalColorStock > 0 || stock <= 0) {
                stock = totalColorStock;
                product.setStock(stock);
                if (!"inactive".equalsIgnoreCase(status)) {
                    if (stock <= 0) product.setStatus("out_of_stock");
                    else if (stock <= 10) product.setStatus("low_stock");
                    else product.setStatus("active");
                }
            }
        }

        // 3. Thêm sản phẩm vào bảng products và lấy newId
        int newProductId = productDAO.addProductAndReturnId(product);

        if (newProductId > 0) {
            // Lưu phân bổ số lượng từng màu
            for (ProductColorQuantity pcq : colorList) {
                pcq.setProductId(newProductId);
            }
            productDAO.setProductColorQuantities(newProductId, colorList);

            if (mainImageFileName != null && !mainImageFileName.isBlank()
                    && !"no-image.png".equals(mainImageFileName)) {
                ProductImage primaryImg = new ProductImage();
                primaryImg.setProductId(newProductId);
                primaryImg.setImageUrl(mainImageFileName);
                primaryImg.setColorName(mainColorName.trim());
                primaryImg.setColorCode(mainColorCode.trim());
                primaryImg.setPrimary(true);
                primaryImg.setSortOrder(1);
                productDAO.addProductImage(primaryImg);
            }

            for (ProductImage dImg : detailImageList) {
                dImg.setProductId(newProductId);
                productDAO.addProductImage(dImg);
            }

            response.sendRedirect(request.getContextPath() + "/admin/products?msg=added");
        } else {
            response.getWriter().println("Thêm sản phẩm thất bại!");
        }
    }

    // =====================================
    // SỬA SẢN PHẨM (KÈM THÊM ẢNH & MÀU SẮC)
    // =====================================
    private void updateProduct(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        int id = parseIntSafe(getFormParam(request, "id"), 0);
        if (id <= 0) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_id");
            return;
        }

        String oldImage = getFormParam(request, "oldImage");

        Product product = new Product();
        product.setId(id);
        product.setName(getFormParam(request, "name"));
        product.setCode(getFormParam(request, "code"));

        int catId = parseIntSafe(getFormParam(request, "categoryId"), 0);
        if (catId <= 0) {
            List<Category> allCats = categoryDAO.getAllCategories();
            if (!allCats.isEmpty()) {
                catId = allCats.get(0).getId();
            }
        }
        product.setCategoryId(catId);

        // Danh mục con
        int subId = parseIntSafe(getFormParam(request, "subCategoryId"), 0);
        if (subId > 0) {
            product.setSubCategoryId(subId);
        }

        // Nhà cung cấp
        int supId = parseIntSafe(getFormParam(request, "supplierId"), 0);
        if (supId > 0) {
            product.setSupplierId(supId);
        }

        double price = parseDoubleSafe(getFormParam(request, "price"), 0.0);
        product.setPrice(price);

        int stock = parseIntSafe(getFormParam(request, "stock"), 0);
        String status = getFormParam(request, "status");
        if (!"inactive".equalsIgnoreCase(status)) {
            if (stock <= 0) {
                status = "out_of_stock";
            } else if (stock <= 10) {
                status = "low_stock";
            } else {
                status = "active";
            }
        }
        product.setStock(stock);
        product.setStatus(status);
        product.setDescription(getFormParam(request, "description"));

        Part mainImagePart = null;
        try {
            mainImagePart = request.getPart("image");
        } catch (Exception ignored) {
        }

        String savedImageName = oldImage;
        boolean hasNewMainImage = false;
        if (mainImagePart != null && mainImagePart.getSize() > 0) {
            String uploaded = saveUploadedFilePart(mainImagePart);
            if (uploaded != null) {
                savedImageName = uploaded;
                hasNewMainImage = true;
            }
        }
        product.setImage(savedImageName);

        boolean result = productDAO.updateProduct(product);

        if (result) {
            String mainColorName = getFormParam(request, "mainColorName");
            String mainColorCode = getFormParam(request, "mainColorCode");

            // Lưu phân bổ số lượng từng màu
            List<ProductColorQuantity> colorList = extractColorQuantities(request, id, mainColorName, mainColorCode, stock);
            if (!colorList.isEmpty()) {
                productDAO.setProductColorQuantities(id, colorList);
            }

            if (hasNewMainImage) {
                // Nếu tải lên ảnh chính mới, ghi đè ảnh cũ và tạo bản ghi mới
                ProductImage primaryImg = new ProductImage();
                primaryImg.setProductId(id);
                primaryImg.setImageUrl(savedImageName);
                primaryImg.setColorName(
                        (mainColorName != null && !mainColorName.isBlank()) ? mainColorName.trim() : "Mặc định");
                primaryImg.setColorCode(
                        (mainColorCode != null && !mainColorCode.isBlank()) ? mainColorCode.trim() : "#111827");
                primaryImg.setPrimary(true);
                primaryImg.setSortOrder(1);
                productDAO.addProductImage(primaryImg);
            } else {
                // Không thay đổi ảnh chính: chỉ cập nhật thông tin màu của ảnh chính hiện tại
                productDAO.updatePrimaryImageInfo(id,
                        (mainColorName != null && !mainColorName.isBlank()) ? mainColorName.trim() : "Mặc định",
                        (mainColorCode != null && !mainColorCode.isBlank()) ? mainColorCode.trim() : "#111827");
            }

            try {
                int nextSort = 20;
                for (Part part : request.getParts()) {
                    String partName = part.getName();
                    if (partName != null && partName.startsWith("detailImage_") && part.getSize() > 0) {
                        String suffix = partName.substring("detailImage_".length());
                        String savedDetail = saveUploadedFilePart(part);
                        if (savedDetail != null && !savedDetail.isBlank()) {
                            String cName = getFormParam(request, "detailColorName_" + suffix);
                            String cCode = getFormParam(request, "detailColorCode_" + suffix);
                            if (cName == null || cName.isBlank()) {
                                cName = mainColorName;
                            }
                            if (cCode == null || cCode.isBlank()) {
                                cCode = mainColorCode;
                            }

                            ProductImage img = new ProductImage();
                            img.setProductId(id);
                            img.setImageUrl(savedDetail);
                            img.setColorName(cName != null ? cName.trim() : null);
                            img.setColorCode(cCode != null ? cCode.trim() : null);
                            img.setPrimary(false);
                            img.setSortOrder(nextSort++);
                            productDAO.addProductImage(img);
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            response.sendRedirect(request.getContextPath() + "/admin/products?msg=updated");
        } else {
            response.getWriter().println("Cập nhật sản phẩm thất bại!");
        }
    }

    // =====================================
    // XÓA SẢN PHẨM
    // =====================================
    private void deleteProduct(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        int id = parseIntSafe(getFormParam(request, "id"), 0);
        if (id <= 0) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_id");
            return;
        }

        boolean result = productDAO.deleteProduct(id);

        if (result) {
            response.sendRedirect(request.getContextPath() + "/admin/products?msg=deleted");
        } else {
            response.getWriter().println("Xóa sản phẩm thất bại!");
        }
    }

    // =====================================
    // LƯU FILE ẢNH
    // =====================================
    private String saveUploadedFilePart(Part imagePart) throws IOException {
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

        String newFileName = System.currentTimeMillis()
                + "_" + UUID.randomUUID().toString().substring(0, 8)
                + extension;

        File uploadDir = new File(UPLOAD_DIR);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        File targetFile = new File(uploadDir, newFileName);
        try (InputStream input = imagePart.getInputStream()) {
            Files.copy(input, targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        // Đồng bộ ảnh sang các thư mục khác để luôn hiển thị ngay lập tức
        String[] syncDirs = {
                getServletContext().getRealPath("/images"),
                "C:/apache-tomcat-10.1.57-windows-x64/apache-tomcat-10.1.57/webapps/ShopDuck/images",
                "d:/ShopDuck/shopduck/src/main/webapp/images",
                "d:/Downloads/ShopDuck/uploads/images"
        };
        for (String dirPath : syncDirs) {
            if (dirPath != null && !dirPath.isBlank()) {
                try {
                    File d = new File(dirPath);
                    if (!d.exists()) {
                        d.mkdirs();
                    }
                    File dest = new File(d, newFileName);
                    if (!dest.equals(targetFile)) {
                        Files.copy(targetFile.toPath(), dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
                    }
                } catch (Exception ignored) {
                }
            }
        }

        return newFileName;
    }

    private String extractFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) {
            return null;
        }
        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf('=') + 1)
                        .trim()
                        .replace("\"", "");
                if (name.isEmpty()) {
                    return null;
                }
                return Paths.get(name).getFileName().toString();
            }
        }
        return null;
    }
}
