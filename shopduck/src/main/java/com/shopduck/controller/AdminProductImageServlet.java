package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.model.ProductImage;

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
import java.util.List;
import java.util.UUID;

@WebServlet("/admin/product-images")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 10 * 1024 * 1024,       // 10MB
        maxRequestSize = 20 * 1024 * 1024     // 20MB
)
public class AdminProductImageServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private static final String UPLOAD_DIR = "D:/ShopDuck/uploads/images";

    // =====================================================
    // GET: Lấy danh sách ảnh chi tiết theo productId (JSON)
    // =====================================================
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json; charset=UTF-8");

        String productIdParam = request.getParameter("productId");
        if (productIdParam == null || productIdParam.isBlank()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Thiếu productId\"}");
            return;
        }

        try {
            int productId = Integer.parseInt(productIdParam);
            List<ProductImage> list = productDAO.getProductImages(productId);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < list.size(); i++) {
                ProductImage img = list.get(i);
                if (i > 0) json.append(",");
                json.append("{")
                    .append("\"id\":").append(img.getId()).append(",")
                    .append("\"productId\":").append(img.getProductId()).append(",")
                    .append("\"imageUrl\":\"").append(escapeJson(img.getImageUrl())).append("\",")
                    .append("\"colorName\":\"").append(escapeJson(img.getColorName())).append("\",")
                    .append("\"colorCode\":\"").append(escapeJson(img.getColorCode())).append("\",")
                    .append("\"isPrimary\":").append(img.isPrimary()).append(",")
                    .append("\"sortOrder\":").append(img.getSortOrder()).append(",")
                    .append("\"quantity\":").append(img.getQuantity())
                    .append("}");
            }
            json.append("]");

            response.getWriter().write(json.toString());

        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"productId không hợp lệ\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + escapeJson(e.getMessage()) + "\"}");
        }
    }

    // =====================================================
    // POST: Thêm, Sửa màu, Xóa, Đặt ảnh chính
    // =====================================================
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        String action = request.getParameter("action");
        if (action == null || action.isBlank()) {
            action = "add";
        }

        try {
            switch (action.toLowerCase()) {
                case "add" -> handleAddImage(request, response);
                case "delete" -> handleDeleteImage(request, response);
                case "setprimary" -> handleSetPrimary(request, response);
                case "updatecolor" -> handleUpdateColor(request, response);
                case "updatequantity" -> handleUpdateQuantity(request, response);
                default -> {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Action không hợp lệ\"}");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + escapeJson(e.getMessage()) + "\"}");
        }
    }

    // THÊM ẢNH
    private void handleAddImage(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int productId = Integer.parseInt(request.getParameter("productId"));
        String colorName = request.getParameter("colorName");
        String colorCode = request.getParameter("colorCode");
        boolean isPrimary = "true".equalsIgnoreCase(request.getParameter("isPrimary")) || "1".equals(request.getParameter("isPrimary"));
        int sortOrder = 0;
        try {
            sortOrder = Integer.parseInt(request.getParameter("sortOrder"));
        } catch (Exception ignored) {}

        if (colorName == null || colorName.isBlank()) {
            colorName = "Chi tiết";
        }
        if (colorCode == null || colorCode.isBlank()) {
            colorCode = "#0f172a";
        }

        // Lưu file upload
        Part filePart = request.getPart("imageFile");
        if (filePart == null || filePart.getSize() <= 0) {
            response.getWriter().write("{\"success\": false, \"message\": \"Vui lòng chọn file ảnh!\"}");
            return;
        }

        String savedFileName = saveUploadedFile(filePart);
        if (savedFileName == null) {
            response.getWriter().write("{\"success\": false, \"message\": \"Không thể lưu file ảnh!\"}");
            return;
        }

        ProductImage img = new ProductImage();
        img.setProductId(productId);
        img.setImageUrl(savedFileName);
        img.setColorName(colorName.trim());
        img.setColorCode(colorCode.trim());
        img.setPrimary(isPrimary);
        img.setSortOrder(sortOrder);

        boolean ok = productDAO.addProductImage(img);
        if (ok) {
            response.getWriter().write(String.format(
                "{\"success\": true, \"message\": \"Thêm ảnh thành công!\", \"image\": {\"id\": %d, \"productId\": %d, \"imageUrl\": \"%s\", \"colorName\": \"%s\", \"colorCode\": \"%s\", \"isPrimary\": %b, \"sortOrder\": %d}}",
                img.getId(), img.getProductId(), escapeJson(img.getImageUrl()), escapeJson(img.getColorName()), escapeJson(img.getColorCode()), img.isPrimary(), img.getSortOrder()
            ));
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"Không thể lưu thông tin ảnh vào Database!\"}");
        }
    }

    // XÓA ẢNH
    private void handleDeleteImage(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int imageId = Integer.parseInt(request.getParameter("imageId"));
        boolean ok = productDAO.deleteProductImage(imageId);
        if (ok) {
            response.getWriter().write("{\"success\": true, \"message\": \"Đã xóa ảnh thành công!\"}");
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"Xóa ảnh thất bại!\"}");
        }
    }

    // ĐẶT LÀM ẢNH CHÍNH
    private void handleSetPrimary(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int productId = Integer.parseInt(request.getParameter("productId"));
        int imageId = Integer.parseInt(request.getParameter("imageId"));
        boolean ok = productDAO.setPrimaryImage(productId, imageId);
        if (ok) {
            response.getWriter().write("{\"success\": true, \"message\": \"Đã đặt làm ảnh chính thành công!\"}");
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"Không thể đặt làm ảnh chính!\"}");
        }
    }

    // CẬP NHẬT MÀU SẮC
    private void handleUpdateColor(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int imageId = Integer.parseInt(request.getParameter("imageId"));
        String colorName = request.getParameter("colorName");
        String colorCode = request.getParameter("colorCode");

        if (colorName == null || colorName.isBlank()) colorName = "Mặc định";
        if (colorCode == null || colorCode.isBlank()) colorCode = "#0f172a";

        boolean ok = productDAO.updateProductImageColor(imageId, colorName.trim(), colorCode.trim());
        if (ok) {
            response.getWriter().write("{\"success\": true, \"message\": \"Cập nhật màu sắc thành công!\"}");
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"Cập nhật thất bại!\"}");
        }
    }

    // CẬP NHẬT SỐ LƯỢNG MÀU
    private void handleUpdateQuantity(HttpServletRequest request, HttpServletResponse response) throws Exception {
        int imageId = Integer.parseInt(request.getParameter("imageId"));
        int quantity = 0;
        try {
            quantity = Integer.parseInt(request.getParameter("quantity"));
        } catch (Exception ignored) {}
        String colorName = request.getParameter("colorName");
        String colorCode = request.getParameter("colorCode");

        boolean ok = productDAO.updateProductImageColorAndQty(imageId, colorName, colorCode, quantity);
        if (ok) {
            response.getWriter().write("{\"success\": true, \"message\": \"Cập nhật số lượng màu thành công!\"}");
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"Cập nhật số lượng thất bại!\"}");
        }
    }

    // Lưu file vào thư mục UPLOAD_DIR
    private String saveUploadedFile(Part part) throws IOException {
        String submittedName = extractFileName(part);
        if (submittedName == null || submittedName.isBlank()) return null;

        String ext = "";
        int dot = submittedName.lastIndexOf('.');
        if (dot >= 0) {
            ext = submittedName.substring(dot).toLowerCase();
        }

        String newName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

        File dir = new File(UPLOAD_DIR);
        if (!dir.exists()) {
            dir.mkdirs();
        }

        File target = new File(dir, newName);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        // Đồng bộ thêm các thư mục webapp và workspace
        String[] syncDirs = {
                getServletContext().getRealPath("/images"),
                "C:/apache-tomcat-10.1.57-windows-x64/apache-tomcat-10.1.57/webapps/ShopDuck/images",
                "d:/ShopDuck/shopduck/src/main/webapp/images",
                "d:/Dowloads/ShopDuck/uploads/images"
        };
        for (String dirPath : syncDirs) {
            if (dirPath != null && !dirPath.isBlank()) {
                try {
                    File d = new File(dirPath);
                    if (!d.exists()) d.mkdirs();
                    File dest = new File(d, newName);
                    if (!dest.equals(target)) {
                        Files.copy(target.toPath(), dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
                    }
                } catch (Exception ignored) {}
            }
        }

        return newName;
    }

    private String extractFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) return null;

        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                if (name.isEmpty()) return null;
                return Paths.get(name).getFileName().toString();
            }
        }
        return null;
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
