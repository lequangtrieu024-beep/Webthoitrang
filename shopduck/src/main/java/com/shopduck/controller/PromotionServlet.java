package com.shopduck.controller;

import com.shopduck.dao.CouponDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import com.shopduck.model.Coupon;

/**
 * Trang khuyến mãi — hiển thị các mã giảm giá đang hoạt động cho khách hàng.
 * Dữ liệu lấy từ bảng coupons (chỉ mã active, còn hạn, còn lượt dùng).
 */
@WebServlet("/promotions")
public class PromotionServlet extends HttpServlet {

    private final CouponDAO couponDAO = new CouponDAO();

    // Số mã khuyến mãi hiển thị mỗi trang
    private static final int COUPONS_PER_PAGE = 6;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Danh sách mã đang hoạt động (active, còn hạn, còn lượt dùng)
        List<Coupon> allActive = couponDAO.getActiveAvailable();

        // ============================================
        // PHÂN TRANG: mỗi trang COUPONS_PER_PAGE mã
        // ============================================
        int totalCoupons = allActive.size();
        int totalPages = (int) Math.ceil((double) totalCoupons / COUPONS_PER_PAGE);
        if (totalPages < 1) {
            totalPages = 1;
        }

        int currentPage = 1;
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isBlank()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }

        if (currentPage < 1) {
            currentPage = 1;
        }
        if (currentPage > totalPages) {
            currentPage = totalPages;
        }

        int fromIndex = (currentPage - 1) * COUPONS_PER_PAGE;
        int toIndex = Math.min(fromIndex + COUPONS_PER_PAGE, totalCoupons);

        List<Coupon> activeCoupons = new java.util.ArrayList<>();
        if (fromIndex < toIndex) {
            activeCoupons = allActive.subList(fromIndex, toIndex);
        }

        request.setAttribute("activeCoupons", activeCoupons);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);

        request.getRequestDispatcher("/promotions.jsp").forward(request, response);
    }
}