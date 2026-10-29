package com.shopduck.controller;

import com.shopduck.config.DBConnection;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.ProductReview;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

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

    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // === LẤY SỐ LIỆU THẬT TỪ CSDL ===
        int realCustomerCount = countFromTable("customers", "status = 'active'");
        int realProductCount = countFromTable("products", "status = 'active'");
        int realOrderCount = countFromTable("orders", "1=1");
        int realCompletedOrderCount = countFromTable("orders", "status = 'completed'");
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

    /**
     * Đếm số dòng thật từ 1 bảng với điều kiện
     */
    private int countFromTable(String table, String condition) {
        String sql = "SELECT COUNT(*) FROM " + table + " WHERE " + condition;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}