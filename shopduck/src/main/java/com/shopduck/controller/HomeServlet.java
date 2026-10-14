package com.shopduck.controller;

import com.shopduck.dao.CategoryDAO;
import com.shopduck.dao.ProductDAO;
import com.shopduck.model.Category;
import com.shopduck.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.shopduck.dao.ReviewDAO;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@WebServlet({"", "/index"})
public class HomeServlet extends HttpServlet {

    private CategoryDAO categoryDAO;
    private ProductDAO productDAO;
    private ReviewDAO reviewDAO;

    // Số sản phẩm nổi bật hiển thị ở trang chủ
    private static final int FEATURED_PRODUCT_LIMIT = 8;

    @Override
    public void init() throws ServletException {
        categoryDAO = new CategoryDAO();
        productDAO = new ProductDAO();
        reviewDAO = new ReviewDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ============================================
        // DANH MỤC (chỉ lấy danh mục đang hoạt động)
        // ============================================
        List<Category> categories = new ArrayList<>();

        try {
            List<Category> allCategories = categoryDAO.getAllCategories();

            for (Category c : allCategories) {
                if ("active".equalsIgnoreCase(c.getStatus())) {
                    categories.add(c);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // ============================================
        // SẢN PHẨM NỔI BẬT (chỉ lấy sản phẩm đang hoạt động)
        // Có phân trang: mỗi trang FEATURED_PRODUCT_LIMIT sản phẩm
        // ============================================
        List<Product> sellableProducts = new ArrayList<>();

        try {
            List<Product> allProducts = productDAO.getAllProducts();

            for (Product p : allProducts) {

                // Hiển thị sản phẩm đang bán được: "active" hoặc "low_stock".
                // Chỉ ẩn sản phẩm "inactive" (ngừng kinh doanh).
                String status = p.getStatus();

                boolean isSellable =
                        "active".equalsIgnoreCase(status)
                        || "low_stock".equalsIgnoreCase(status);

                if (!isSellable) {
                    continue;
                }

                sellableProducts.add(p);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // ============================================
        // PHÂN TRANG TRANG CHỦ
        // ============================================
        int totalSellable = sellableProducts.size();
        int totalPages = (int) Math.ceil((double) totalSellable / FEATURED_PRODUCT_LIMIT);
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

        int fromIndex = (currentPage - 1) * FEATURED_PRODUCT_LIMIT;
        int toIndex = Math.min(fromIndex + FEATURED_PRODUCT_LIMIT, totalSellable);

        List<Product> featuredProducts = new ArrayList<>();
        if (fromIndex < toIndex) {
            featuredProducts = sellableProducts.subList(fromIndex, toIndex);
        }

        Map<Integer, double[]> ratingMap = reviewDAO.getProductRatingSummaryMap();

        request.setAttribute("categories", categories);
        request.setAttribute("featuredProducts", featuredProducts);
        request.setAttribute("ratingMap", ratingMap);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);

        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}
