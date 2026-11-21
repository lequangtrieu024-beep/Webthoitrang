package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.ProductReview;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO đánh giá sản phẩm — truy vấn dữ liệu thật từ bảng product_reviews
 */
public class ReviewDAO {

    /**
     * Lấy tất cả đánh giá đã duyệt của 1 sản phẩm (mới nhất trước)
     */
    public List<ProductReview> getReviewsByProductId(int productId) {
        return getReviewsByProductId(productId, null, false);
    }

    /**
     * Lấy đánh giá của 1 sản phẩm kèm lọc theo số sao và lọc có ảnh
     */
    public List<ProductReview> getReviewsByProductId(int productId, Integer ratingFilter, boolean onlyHasImage) {
        List<ProductReview> reviews = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT r.*, c.full_name AS customer_name "
                + "FROM product_reviews r "
                + "JOIN customers c ON r.customer_id = c.id "
                + "WHERE r.product_id = ? AND r.status = 'approved' "
        );

        if (ratingFilter != null && ratingFilter >= 1 && ratingFilter <= 5) {
            sql.append("AND r.rating = ? ");
        }
        if (onlyHasImage) {
            sql.append("AND r.image_url IS NOT NULL AND r.image_url != '' ");
        }
        sql.append("ORDER BY r.created_at DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            stmt.setInt(paramIndex++, productId);
            if (ratingFilter != null && ratingFilter >= 1 && ratingFilter <= 5) {
                stmt.setInt(paramIndex++, ratingFilter);
            }

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    reviews.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reviews;
    }

    /**
     * Đếm số đánh giá đã duyệt của 1 sản phẩm
     */
    public int countByProductId(int productId) {
        String sql = "SELECT COUNT(*) FROM product_reviews WHERE product_id = ? AND status = 'approved'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Tính điểm trung bình sao của 1 sản phẩm
     */
    public double getAverageRating(int productId) {
        String sql = "SELECT AVG(rating) FROM product_reviews WHERE product_id = ? AND status = 'approved'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    double avg = rs.getDouble(1);
                    return rs.wasNull() ? 0 : avg;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Đếm số đánh giá theo từng mức sao (1-5) cho 1 sản phẩm
     */
    public int[] getRatingDistribution(int productId) {
        int[] dist = new int[5]; // index 0 = 1 sao, index 4 = 5 sao
        String sql = "SELECT rating, COUNT(*) AS cnt FROM product_reviews "
                + "WHERE product_id = ? AND status = 'approved' GROUP BY rating";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    int r = rs.getInt("rating");
                    int c = rs.getInt("cnt");
                    if (r >= 1 && r <= 5) dist[r - 1] = c;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return dist;
    }

    /**
     * Thêm đánh giá mới từ khách hàng thật (chỉ cho phép nếu đã mua sản phẩm)
     */
    public boolean addReview(int productId, int customerId, Integer orderId, int rating, String comment) {
        return addReview(productId, customerId, orderId, rating, comment, null);
    }

    /**
     * Thêm đánh giá mới kèm ảnh chụp sản phẩm thực tế
     */
    public boolean addReview(int productId, int customerId, Integer orderId, int rating, String comment, String imageUrl) {
        String sql = "INSERT INTO product_reviews (product_id, customer_id, order_id, rating, comment, image_url, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, 'approved')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, productId);
            stmt.setInt(2, customerId);
            if (orderId != null) {
                stmt.setInt(3, orderId);
            } else {
                stmt.setNull(3, Types.INTEGER);
            }
            stmt.setInt(4, rating);
            stmt.setString(5, comment);
            stmt.setString(6, imageUrl);

            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Kiểm tra khách hàng đã từng mua sản phẩm này chưa (đơn hoàn thành hoặc đang giao)
     */
    public boolean hasCustomerPurchasedProduct(int customerId, int productId) {
        String sql = "SELECT COUNT(*) FROM orders o "
                + "JOIN order_details od ON o.id = od.order_id "
                + "WHERE o.customer_id = ? AND od.product_id = ? "
                + "AND o.status IN ('completed', 'shipping', 'returning', 'returned')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, customerId);
            stmt.setInt(2, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Kiểm tra khách hàng đã đánh giá sản phẩm này chưa
     */
    public boolean hasCustomerReviewed(int customerId, int productId) {
        return hasCustomerReviewed(customerId, productId, null);
    }

    /**
     * Kiểm tra khách hàng đã đánh giá sản phẩm theo đơn hàng cụ thể chưa
     */
    public boolean hasCustomerReviewed(int customerId, int productId, Integer orderId) {
        if (orderId != null && orderId > 0) {
            String sql = "SELECT COUNT(*) FROM product_reviews WHERE customer_id = ? AND product_id = ? AND order_id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, customerId);
                stmt.setInt(2, productId);
                stmt.setInt(3, orderId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) return true;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            return false;
        }

        String sql = "SELECT COUNT(*) FROM product_reviews WHERE customer_id = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, customerId);
            stmt.setInt(2, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lấy danh sách các mã định danh đã đánh giá của khách hàng: "orderId_productId" và "p_productId"
     */
    public java.util.Set<String> getReviewedKeysByCustomer(int customerId) {
        java.util.Set<String> set = new java.util.HashSet<>();
        String sql = "SELECT order_id, product_id FROM product_reviews WHERE customer_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, customerId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    int pId = rs.getInt("product_id");
                    int oId = rs.getInt("order_id");
                    set.add("p_" + pId);
                    if (!rs.wasNull() && oId > 0) {
                        set.add(oId + "_" + pId);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return set;
    }

    /**
     * Lấy tổng số đánh giá toàn hệ thống (cho trang Giới thiệu)
     */
    public int getTotalReviewCount() {
        String sql = "SELECT COUNT(*) FROM product_reviews WHERE status = 'approved'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Lấy điểm đánh giá trung bình toàn hệ thống
     */
    public double getOverallAverageRating() {
        String sql = "SELECT AVG(rating) FROM product_reviews WHERE status = 'approved'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                double avg = rs.getDouble(1);
                return rs.wasNull() ? 0 : avg;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Lấy các đánh giá nổi bật (5 sao) mới nhất cho trang Giới thiệu
     */
    public List<ProductReview> getTopReviews(int limit) {
        List<ProductReview> reviews = new ArrayList<>();
        String sql = "SELECT r.*, c.full_name AS customer_name, p.name AS product_name "
                + "FROM product_reviews r "
                + "JOIN customers c ON r.customer_id = c.id "
                + "JOIN products p ON r.product_id = p.id "
                + "WHERE r.status = 'approved' AND r.rating >= 4 "
                + "ORDER BY r.rating DESC, r.created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, limit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    ProductReview review = mapRow(rs);
                    try { review.setProductName(rs.getString("product_name")); } catch (Exception ignore) {}
                    reviews.add(review);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return reviews;
    }

    // ==================== ADMIN QUẢN LÝ ĐÁNH GIÁ ====================

    /**
     * Lấy danh sách đánh giá phục vụ trang quản trị Admin (kèm phân trang, lọc sao, trạng thái, tìm kiếm)
     */
    public List<ProductReview> getAllReviewsForAdmin(String status, Integer rating, String keyword, int page, int pageSize) {
        List<ProductReview> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT r.*, c.full_name AS customer_name, c.email AS customer_email, c.phone AS customer_phone, "
                + "p.name AS product_name, p.image AS product_image, o.code AS order_code "
                + "FROM product_reviews r "
                + "JOIN customers c ON r.customer_id = c.id "
                + "JOIN products p ON r.product_id = p.id "
                + "LEFT JOIN orders o ON r.order_id = o.id "
                + "WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();
        if (status != null && !status.isBlank() && !"all".equalsIgnoreCase(status)) {
            sql.append("AND r.status = ? ");
            params.add(status.trim());
        }
        if (rating != null && rating >= 1 && rating <= 5) {
            sql.append("AND r.rating = ? ");
            params.add(rating);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (c.full_name LIKE ? OR p.name LIKE ? OR r.comment LIKE ? OR o.code LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }

        sql.append("ORDER BY r.created_at DESC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Đếm tổng số đánh giá phục vụ phân trang Admin
     */
    public int countAllReviewsForAdmin(String status, Integer rating, String keyword) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM product_reviews r "
                + "JOIN customers c ON r.customer_id = c.id "
                + "JOIN products p ON r.product_id = p.id "
                + "LEFT JOIN orders o ON r.order_id = o.id "
                + "WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();
        if (status != null && !status.isBlank() && !"all".equalsIgnoreCase(status)) {
            sql.append("AND r.status = ? ");
            params.add(status.trim());
        }
        if (rating != null && rating >= 1 && rating <= 5) {
            sql.append("AND r.rating = ? ");
            params.add(rating);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (c.full_name LIKE ? OR p.name LIKE ? OR r.comment LIKE ? OR o.code LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Cập nhật trạng thái hiển thị của đánh giá ('approved' hoặc 'hidden')
     */
    public boolean updateReviewStatus(int reviewId, String status) {
        String sql = "UPDATE product_reviews SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, reviewId);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa vĩnh viễn 1 đánh giá (chỉ dùng cho spam/tục tĩu)
     */
    public boolean deleteReview(int reviewId) {
        String sql = "DELETE FROM product_reviews WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, reviewId);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Admin phản hồi đánh giá khách hàng
     */
    public boolean replyReview(int reviewId, String adminReply) {
        String sql = "UPDATE product_reviews SET admin_reply = ?, reply_at = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, adminReply);
            stmt.setInt(2, reviewId);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Thống kê tổng hợp số liệu đánh giá cho Dashboard Admin
     */
    public Map<String, Object> getAdminReviewStats() {
        Map<String, Object> stats = new HashMap<>();
        int total = 0;
        int approved = 0;
        int hidden = 0;
        double avgRating = 0.0;
        int[] stars = new int[5];

        String sql = "SELECT COUNT(*) AS total, "
                + "SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approved, "
                + "SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) AS hidden, "
                + "AVG(CASE WHEN status = 'approved' THEN rating ELSE NULL END) AS avg_rating "
                + "FROM product_reviews";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                total = rs.getInt("total");
                approved = rs.getInt("approved");
                hidden = rs.getInt("hidden");
                avgRating = rs.getDouble("avg_rating");
                if (rs.wasNull()) avgRating = 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        String distSql = "SELECT rating, COUNT(*) AS cnt FROM product_reviews GROUP BY rating";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(distSql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                int r = rs.getInt("rating");
                int c = rs.getInt("cnt");
                if (r >= 1 && r <= 5) stars[r - 1] = c;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        stats.put("total", total);
        stats.put("approved", approved);
        stats.put("hidden", hidden);
        stats.put("avgRating", Math.round(avgRating * 10.0) / 10.0);
        stats.put("stars", stars);
        return stats;
    }

    /**
     * Bản đồ điểm số sao và số lượt đánh giá theo từng sản phẩm (dùng hiển thị card sản phẩm)
     * Map key = productId, value = double[]{avgRating, reviewCount}
     */
    public Map<Integer, double[]> getProductRatingSummaryMap() {
        Map<Integer, double[]> map = new HashMap<>();
        String sql = "SELECT product_id, AVG(rating) AS avg_rating, COUNT(*) AS cnt "
                + "FROM product_reviews WHERE status = 'approved' GROUP BY product_id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                int pId = rs.getInt("product_id");
                double avg = Math.round(rs.getDouble("avg_rating") * 10.0) / 10.0;
                int count = rs.getInt("cnt");
                map.put(pId, new double[]{avg, count});
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // ==================== PRIVATE HELPERS ====================

    private ProductReview mapRow(ResultSet rs) throws SQLException {
        ProductReview r = new ProductReview();
        r.setId(rs.getInt("id"));
        r.setProductId(rs.getInt("product_id"));
        r.setCustomerId(rs.getInt("customer_id"));
        int ordId = rs.getInt("order_id");
        r.setOrderId(rs.wasNull() ? null : ordId);
        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        try { r.setImageUrl(rs.getString("image_url")); } catch (Exception ignore) {}
        try { r.setAdminReply(rs.getString("admin_reply")); } catch (Exception ignore) {}
        try { r.setReplyAt(rs.getTimestamp("reply_at")); } catch (Exception ignore) {}
        r.setStatus(rs.getString("status"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        try { r.setCustomerName(rs.getString("customer_name")); } catch (Exception ignore) {}
        try { r.setCustomerEmail(rs.getString("customer_email")); } catch (Exception ignore) {}
        try { r.setCustomerPhone(rs.getString("customer_phone")); } catch (Exception ignore) {}
        try { r.setProductName(rs.getString("product_name")); } catch (Exception ignore) {}
        try { r.setProductImage(rs.getString("product_image")); } catch (Exception ignore) {}
        try { r.setOrderCode(rs.getString("order_code")); } catch (Exception ignore) {}
        return r;
    }
}
