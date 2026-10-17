package com.shopduck.controller;

import com.shopduck.dao.CategoryDAO;
import com.shopduck.dao.ProductDAO;
import com.shopduck.dao.ReviewDAO;
import com.shopduck.model.Category;
import com.shopduck.model.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@WebServlet("/products")
public class ProductsServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ============================================
        // DANH MỤC (chỉ lấy danh mục đang hoạt động,
        // dùng để render nút lọc theo category)
        // ============================================
        List<Category> categories = new ArrayList<>();
        List<Category> parentCategories = new ArrayList<>();
        try {
            List<Category> allCategories = categoryDAO.getAllCategories();
            for (Category c : allCategories) {
                if ("active".equalsIgnoreCase(c.getStatus())) {
                    categories.add(c);
                    if (c.isParent()) {
                        parentCategories.add(c);
                    }
                }
            }
        } catch (Exception e) {
            throw new ServletException("Không tải được danh mục", e);
        }

        // ============================================
        // SẢN PHẨM (chỉ hiển thị sản phẩm đang bán được:
        // active hoặc low_stock — ẩn inactive)
        // ============================================
        String categoryParam = request.getParameter("category");
        String colorParam = request.getParameter("color");
        String searchParam = request.getParameter("search");
        if (categoryParam != null) categoryParam = categoryParam.trim();
        if (colorParam != null) colorParam = colorParam.trim();
        if (searchParam != null) searchParam = searchParam.trim();

        Integer targetCategoryId = null;
        if (categoryParam != null && !categoryParam.isBlank()) {
            try {
                targetCategoryId = Integer.parseInt(categoryParam);
            } catch (NumberFormatException ignored) { }
        }

        List<Product> products = new ArrayList<>();
        try {
            List<Product> allProducts = productDAO.getAllProducts();
            for (Product p : allProducts) {
                String status = p.getStatus();
                boolean isSellable = "active".equalsIgnoreCase(status) || "low_stock".equalsIgnoreCase(status);
                if (!isSellable) continue;
                if (targetCategoryId != null) {
                    if (p.getCategoryId() != targetCategoryId && p.getSubCategoryId() != targetCategoryId) {
                        continue;
                    }
                }
                products.add(p);
            }
        } catch (Exception e) {
            throw new ServletException("Không tải được sản phẩm", e);
        }

        // Lấy thông tin màu sắc và đánh giá
        Map<Integer, List<String>> productColorsMap = productDAO.getAllProductColors();
        Map<Integer, double[]> ratingMap = reviewDAO.getProductRatingSummaryMap();

        // Gán dữ liệu sang JSP
        request.setAttribute("dataLoaded", true);
        request.setAttribute("categories", categories);
        request.setAttribute("parentCategories", parentCategories);
        request.setAttribute("products", products);
        request.setAttribute("productColorsMap", productColorsMap);
        request.setAttribute("ratingMap", ratingMap);
        request.setAttribute("searchKeyword", searchParam != null ? searchParam : "");
        request.setAttribute("selectedColor", colorParam != null ? colorParam : "");

        // Chuyển tiếp tới giao diện sản phẩm của khách hàng
        request.getRequestDispatcher("/products.jsp").forward(request, response);
    }
}
