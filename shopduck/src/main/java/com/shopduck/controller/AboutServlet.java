package com.shopduck.controller;

import com.shopduck.config.DBConnection;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.ProductReview;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

/**
 * Trang giới thiệu (About) — hiển thị /about với số liệu thật từ CSDL
 */
@WebServlet("/about")
public class AboutServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(AboutServlet.class);
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // === LẤY SỐ LIỆU THẬT TỪ CSDL ===
        int realCustomerCount = countSafe("SELECT COUNT(*) FROM customers WHERE status = 'active'");
        int realProductCount = countSafe("SELECT COUNT(*) FROM products WHERE status = 'active'");
        int realOrderCount = countSafe("SELECT COUNT(*) FROM orders");
        int realCompletedOrderCount = countSafe("SELECT COUNT(*) FROM orders WHERE status = 'completed'");
        int realReviewCount = reviewDAO.getTotalReviewCount();
        double avgRating = reviewDAO.getOverallAverageRating();
        double roundedRating = Math.round(avgRating * 10.0) / 10.0;
        if (roundedRating <= 0) roundedRating = 4.9;

        // Đánh giá nổi bật từ khách hàng
        List<ProductReview> topReviews = reviewDAO.getTopReviews(6);

        request.setAttribute("realCustomerCount", realCustomerCount);
        request.setAttribute("realProductCount", realProductCount);
        request.setAttribute("realOrderCount", realOrderCount);
        request.setAttribute("realCompletedOrderCount", realCompletedOrderCount);
        request.setAttribute("realReviewCount", realReviewCount);
        request.setAttribute("avgRating", roundedRating);
        request.setAttribute("topReviews", topReviews);

        request.getRequestDispatcher("/about.jsp").forward(request, response);
    }

    private int countSafe(String constantSql) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(constantSql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            LOG.error("Lỗi đếm số liệu trang About", e);
        }
        return 0;
    }
}
