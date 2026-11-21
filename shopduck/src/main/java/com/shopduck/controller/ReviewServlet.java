package com.shopduck.controller;

import com.shopduck.dao.ReviewDAO;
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
import java.io.PrintWriter;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/**
 * API đánh giá sản phẩm — hỗ trợ tải ảnh thực tế khi nhận hàng từ khách hàng thật
 */
@WebServlet("/review")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 10 * 1024 * 1024,       // 10MB
        maxRequestSize = 25 * 1024 * 1024     // 25MB
)
public class ReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();
    private static final String UPLOAD_DIR = "D:/ShopDuck/uploads/images";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        // 1. Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        Object customerIdObj = (session != null) ? session.getAttribute("customerId") : null;
        if (customerIdObj == null) {
            out.write("{\"success\": false, \"message\": \"Vui lòng đăng nhập để đánh giá sản phẩm.\"}");
            return;
        }
        int customerId = (Integer) customerIdObj;

        // 2. Đọc tham số
        String productIdStr = request.getParameter("productId");
        String ratingStr = request.getParameter("rating");
        String comment = request.getParameter("comment");
        String orderIdStr = request.getParameter("orderId");

        if (productIdStr == null || ratingStr == null || comment == null || comment.trim().isEmpty()) {
            out.write("{\"success\": false, \"message\": \"Vui lòng nhập đầy đủ số sao và bình luận đánh giá.\"}");
            return;
        }

        try {
            int productId = Integer.parseInt(productIdStr.trim());
            int rating = Integer.parseInt(ratingStr.trim());
            Integer orderId = (orderIdStr != null && !orderIdStr.isBlank()) ? Integer.parseInt(orderIdStr.trim()) : null;

            if (rating < 1 || rating > 5) {
                out.write("{\"success\": false, \"message\": \"Số sao đánh giá phải từ 1 đến 5 sao.\"}");
                return;
            }

            if (comment.trim().length() < 5) {
                out.write("{\"success\": false, \"message\": \"Đánh giá cần tối thiểu 5 ký tự để chia sẻ trải nghiệm thực tế.\"}");
                return;
            }

            // 3. Kiểm tra đã mua sản phẩm chưa
            if (!reviewDAO.hasCustomerPurchasedProduct(customerId, productId)) {
                out.write("{\"success\": false, \"message\": \"Bạn cần mua sản phẩm này trước khi đánh giá. Chỉ khách hàng đã mua mới có thể viết đánh giá!\"}");
                return;
            }

            // 4. Kiểm tra đã đánh giá chưa (theo đơn hàng hoặc theo sản phẩm)
            if (reviewDAO.hasCustomerReviewed(customerId, productId, orderId)) {
                out.write("{\"success\": false, \"message\": \"Bạn đã gửi đánh giá cho sản phẩm này rồi!\"}");
                return;
            }

            // 5. Xử lý ảnh tải lên (nếu có)
            String savedImageFileName = null;
            try {
                Part filePart = request.getPart("reviewImage");
                if (filePart == null || filePart.getSize() <= 0) {
                    filePart = request.getPart("image");
                }
                if (filePart != null && filePart.getSize() > 0) {
                    savedImageFileName = saveUploadedFile(filePart, request);
                }
            } catch (Exception e) {
                // Không bắt buộc phải có ảnh, nếu lỗi upload thì log lại
                System.err.println("Lỗi upload ảnh đánh giá: " + e.getMessage());
            }

            // 6. Lưu đánh giá thật vào Database
            boolean success = reviewDAO.addReview(productId, customerId, orderId, rating, comment.trim(), savedImageFileName);

            if (success) {
                String imgJson = (savedImageFileName != null) ? ",\n  \"imageUrl\": \"" + savedImageFileName + "\"" : "";
                out.write("{\"success\": true, \"message\": \"Cảm ơn bạn đã đánh giá sản phẩm! Đánh giá thực tế của bạn đã được ghi nhận ❤️\"" + imgJson + "}");
            } else {
                out.write("{\"success\": false, \"message\": \"Có lỗi xảy ra khi lưu đánh giá. Vui lòng thử lại sau!\"}");
            }

        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"Dữ liệu đánh giá không hợp lệ.\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"Lỗi hệ thống: " + escapeJson(e.getMessage()) + "\"}");
        }
    }

    private String saveUploadedFile(Part part, HttpServletRequest request) throws IOException {
        String submittedName = extractFileName(part);
        if (submittedName == null || submittedName.isBlank()) return null;

        String ext = "";
        int dot = submittedName.lastIndexOf('.');
        if (dot >= 0) {
            ext = submittedName.substring(dot).toLowerCase();
        }

        if (!ext.equals(".jpg") && !ext.equals(".jpeg") && !ext.equals(".png") && !ext.equals(".webp") && !ext.equals(".gif")) {
            return null;
        }

        String newName = "rev_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

        File dir = new File(UPLOAD_DIR);
        if (!dir.exists()) {
            dir.mkdirs();
        }

        File target = new File(dir, newName);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        // Đồng bộ vào webapp uploads/images nếu có thư mục deploy
        try {
            String webappUploadPath = request.getServletContext().getRealPath("/uploads/images");
            if (webappUploadPath != null) {
                File webappDir = new File(webappUploadPath);
                if (!webappDir.exists()) webappDir.mkdirs();
                Files.copy(target.toPath(), new File(webappDir, newName).toPath(), StandardCopyOption.REPLACE_EXISTING);
            }
        } catch (Exception ignored) {}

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
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
