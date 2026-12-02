package com.shopduck.controller;

import com.shopduck.dao.ProductDAO;
import com.shopduck.model.ProductImage;
import com.shopduck.util.UploadUtil;
import com.shopduck.util.UploadUtil.BadUploadException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/product-images")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 5 * 1024 * 1024,        // 5MB
        maxRequestSize = 10 * 1024 * 1024     // 10MB
)
public class AdminProductImageServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(AdminProductImageServlet.class);
    private final ProductDAO productDAO = new ProductDAO();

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
            LOG.error("Lỗi tải danh sách ảnh sản phẩm", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Lỗi hệ thống khi tải danh sách ảnh.\"}");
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
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Tham số số nguyên không hợp lệ\"}");
        } catch (Exception e) {
            LOG.error("Lỗi xử lý ảnh sản phẩm", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Lỗi hệ thống khi xử lý ảnh sản phẩm.\"}");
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

        String savedFileName;
        try {
            savedFileName = UploadUtil.saveImage(filePart, "");
        } catch (BadUploadException bue) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"" + escapeJson(bue.getMessage()) + "\"}");
            return;
        }
        if (savedFileName == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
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
