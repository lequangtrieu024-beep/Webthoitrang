package com.shopduck.controller;

import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.ProductReview;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;

/**
 * Servlet Quản lý Đánh giá sản phẩm dành cho Admin
 */
@WebServlet("/admin/reviews")
public class AdminReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        // Đọc các bộ lọc
        String statusParam = request.getParameter("status");
        if (statusParam == null || statusParam.isBlank()) {
            statusParam = "all";
        }

        String ratingParam = request.getParameter("rating");
        Integer ratingFilter = null;
        if (ratingParam != null && !ratingParam.isBlank() && !"all".equalsIgnoreCase(ratingParam)) {
            try {
                ratingFilter = Integer.parseInt(ratingParam.trim());
            } catch (NumberFormatException ignored) {}
        }

        String keyword = request.getParameter("keyword");
        if (keyword != null) {
            keyword = keyword.trim();
        }

        int page = 1;
        String pageParam = request.getParameter("page");
        if (pageParam != null && !pageParam.isBlank()) {
            try {
                page = Math.max(1, Integer.parseInt(pageParam.trim()));
            } catch (NumberFormatException ignored) {}
        }

        // Truy vấn dữ liệu
        List<ProductReview> reviews = reviewDAO.getAllReviewsForAdmin(statusParam, ratingFilter, keyword, page, PAGE_SIZE);
        int totalCount = reviewDAO.countAllReviewsForAdmin(statusParam, ratingFilter, keyword);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalCount / PAGE_SIZE));
        if (page > totalPages && totalPages > 0) {
            page = totalPages;
            reviews = reviewDAO.getAllReviewsForAdmin(statusParam, ratingFilter, keyword, page, PAGE_SIZE);
        }

        Map<String, Object> stats = reviewDAO.getAdminReviewStats();

        // Gắn dữ liệu vào request
        request.setAttribute("reviews", reviews);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("statusFilter", statusParam);
        request.setAttribute("ratingFilter", ratingFilter);
        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("stats", stats);

        request.getRequestDispatcher("/admin/reviews.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            out.write("{\"success\": false, \"message\": \"Phiên làm việc đã hết hạn. Vui lòng đăng nhập lại!\"}");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            out.write("{\"success\": false, \"message\": \"Hành động không hợp lệ!\"}");
            return;
        }

        try {
            switch (action) {
                case "update_status": {
                    String reviewIdStr = request.getParameter("reviewId");
                    String status = request.getParameter("status");
                    if (reviewIdStr == null || status == null) {
                        out.write("{\"success\": false, \"message\": \"Thiếu thông tin cập nhật!\"}");
                        return;
                    }

                    int reviewId = Integer.parseInt(reviewIdStr.trim());
                    if (!"approved".equals(status) && !"hidden".equals(status)) {
                        out.write("{\"success\": false, \"message\": \"Trạng thái không hợp lệ!\"}");
                        return;
                    }

                    boolean ok = reviewDAO.updateReviewStatus(reviewId, status);
                    if (ok) {
                        String statusName = "approved".equals(status) ? "Hiển thị" : "Ẩn";
                        out.write("{\"success\": true, \"message\": \"Đã cập nhật trạng thái đánh giá thành " + statusName + "!\"}");
                    } else {
                        out.write("{\"success\": false, \"message\": \"Không tìm thấy đánh giá để cập nhật!\"}");
                    }
                    break;
                }

                case "reply": {
                    String reviewIdStr = request.getParameter("reviewId");
                    String reply = request.getParameter("reply");
                    if (reviewIdStr == null || reply == null || reply.trim().isEmpty()) {
                        out.write("{\"success\": false, \"message\": \"Vui lòng nhập nội dung phản hồi!\"}");
                        return;
                    }

                    int reviewId = Integer.parseInt(reviewIdStr.trim());
                    boolean ok = reviewDAO.replyReview(reviewId, reply.trim());
                    if (ok) {
                        out.write("{\"success\": true, \"message\": \"Đã lưu phản hồi cho khách hàng thành công!\"}");
                    } else {
                        out.write("{\"success\": false, \"message\": \"Không thể lưu phản hồi. Vui lòng thử lại!\"}");
                    }
                    break;
                }

                case "delete": {
                    String reviewIdStr = request.getParameter("reviewId");
                    if (reviewIdStr == null) {
                        out.write("{\"success\": false, \"message\": \"Thiếu mã đánh giá cần xóa!\"}");
                        return;
                    }

                    int reviewId = Integer.parseInt(reviewIdStr.trim());
                    boolean ok = reviewDAO.deleteReview(reviewId);
                    if (ok) {
                        out.write("{\"success\": true, \"message\": \"Đã xóa đánh giá thành công!\"}");
                    } else {
                        out.write("{\"success\": false, \"message\": \"Không thể xóa đánh giá!\"}");
                    }
                    break;
                }

                default:
                    out.write("{\"success\": false, \"message\": \"Hành động không được hỗ trợ!\"}");
                    break;
            }
        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"Mã đánh giá không hợp lệ!\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"Lỗi máy chủ: " + escapeJson(e.getMessage()) + "\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
