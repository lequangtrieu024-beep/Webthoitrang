package com.shopduck.controller;

import com.shopduck.dao.ReviewDAO;
import com.shopduck.util.UploadUtil;
import com.shopduck.util.UploadUtil.BadUploadException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.PrintWriter;

/**
 * API đánh giá sản phẩm — hỗ trợ tải ảnh thực tế khi nhận hàng từ khách hàng thật
 */
@WebServlet("/review")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 5 * 1024 * 1024,        // 5MB
        maxRequestSize = 10 * 1024 * 1024     // 10MB
)
public class ReviewServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(ReviewServlet.class);
    private final ReviewDAO reviewDAO = new ReviewDAO();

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

            // 5. Xử lý ảnh tải lên (nếu có) — kiểm tra whitelist và magic bytes
            String savedImageFileName = null;
            Part filePart = request.getPart("reviewImage");
            if (filePart == null || filePart.getSize() <= 0) {
                filePart = request.getPart("image");
            }
            if (filePart != null && filePart.getSize() > 0) {
                try {
                    savedImageFileName = UploadUtil.saveImage(filePart, "rev_");
                } catch (BadUploadException bue) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.write("{\"success\": false, \"message\": \"" + escapeJson(bue.getMessage()) + "\"}");
                    return;
                }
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
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\": false, \"message\": \"Dữ liệu đánh giá không hợp lệ.\"}");
        } catch (Exception e) {
            LOG.error("Lỗi khi lưu đánh giá sản phẩm", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"success\": false, \"message\": \"Lỗi hệ thống. Vui lòng thử lại sau!\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
