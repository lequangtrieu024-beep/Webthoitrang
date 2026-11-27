package com.shopduck.controller;

import com.shopduck.config.DBConnection;
import com.shopduck.dao.StatisticsDAO;
import com.shopduck.model.Statistics;
import com.shopduck.model.TopProduct;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin/statistics")
public class StatisticsServlet extends HttpServlet {

    private StatisticsDAO statisticsDAO;

    @Override
    public void init() throws ServletException {
        statisticsDAO = new StatisticsDAO();
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // ============================================
        // TỔNG QUAN + TOP SẢN PHẨM
        // ============================================
        String period = request.getParameter("period");
        if (period == null || period.isEmpty()) {
        period = "month";
        }

        Statistics statistics = statisticsDAO.getStatistics(period);
        List<TopProduct> topProducts = statisticsDAO.getTopProducts();

        request.setAttribute("statistics", statistics);
        request.setAttribute("topProducts", topProducts);
        request.setAttribute("period", period);

        // ============================================
        // BIỂU ĐỒ DOANH THU 6 THÁNG (KHỞI TẠO ĐỦ 6 THÁNG)
        // ============================================
        java.time.LocalDate todayDate = java.time.LocalDate.now();
        java.time.format.DateTimeFormatter monthFmt = java.time.format.DateTimeFormatter.ofPattern("MM/yyyy");
        java.util.Map<String, Double> monthRevenueMap = new java.util.LinkedHashMap<>();
        java.util.Map<String, Integer> monthOrdersMap = new java.util.LinkedHashMap<>();

        for (int i = 5; i >= 0; i--) {
            java.time.LocalDate m = todayDate.minusMonths(i);
            String label = m.format(monthFmt);
            monthRevenueMap.put(label, 0.0);
            monthOrdersMap.put(label, 0);
        }

        String revenueSql =
                "SELECT DATE_FORMAT(created_at, '%m/%Y') AS month_label, "
              + "COALESCE(SUM(total_amount), 0) AS revenue, "
              + "COUNT(*) AS order_count "
              + "FROM orders "
              + "WHERE status = 'completed' "
              + "AND created_at >= DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 5 MONTH), '%Y-%m-01') "
              + "GROUP BY DATE_FORMAT(created_at, '%m/%Y'), YEAR(created_at), MONTH(created_at) "
              + "ORDER BY YEAR(created_at), MONTH(created_at)";

        double maxRevenue = 0;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(revenueSql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                String ml = rs.getString("month_label");
                if (monthRevenueMap.containsKey(ml)) {
                    double rev = rs.getDouble("revenue");
                    monthRevenueMap.put(ml, rev);
                    monthOrdersMap.put(ml, rs.getInt("order_count"));
                    if (rev > maxRevenue) {
                        maxRevenue = rev;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (maxRevenue == 0) {
            maxRevenue = 1;
        }

        List<String> revenueLabels = new ArrayList<>(monthRevenueMap.keySet());
        List<Double> revenueData = new ArrayList<>(monthRevenueMap.values());
        List<Integer> revenueOrdersData = new ArrayList<>(monthOrdersMap.values());

        double sixMonthTotal = 0;
        int sixMonthOrdersTotal = 0;
        for (double v : revenueData) sixMonthTotal += v;
        for (int c : revenueOrdersData) sixMonthOrdersTotal += c;

        request.setAttribute("revenueLabels", revenueLabels);
        request.setAttribute("revenueData", revenueData);
        request.setAttribute("revenueOrdersData", revenueOrdersData);
        request.setAttribute("maxRevenue", maxRevenue);
        request.setAttribute("sixMonthTotal", sixMonthTotal);
        request.setAttribute("sixMonthOrdersTotal", sixMonthOrdersTotal);

        // ============================================
        // PHÂN BỔ DOANH THU THEO DANH MỤC LỚN
        // ============================================
        List<String> categoryLabels = new ArrayList<>();
        List<Integer> categoryData = new ArrayList<>();
        List<Double> categoryRevenueData = new ArrayList<>();
        long categoryTotal = 0;
        double categoryRevenueTotal = 0;

        String categorySql =
                "SELECT c.name AS category_name, "
              + "COALESCE(SUM(CASE WHEN o.status = 'completed' THEN od.quantity ELSE 0 END), 0) AS total_sold, "
              + "COALESCE(SUM(CASE WHEN o.status = 'completed' THEN od.subtotal ELSE 0 END), 0) AS total_revenue "
              + "FROM categories c "
              + "LEFT JOIN products p ON (p.category_id = c.id OR p.category_id IN (SELECT sub.id FROM categories sub WHERE sub.parent_id = c.id)) "
              + "LEFT JOIN order_details od ON od.product_id = p.id "
              + "LEFT JOIN orders o ON od.order_id = o.id "
              + "WHERE c.parent_id IS NULL OR c.parent_id = 0 "
              + "GROUP BY c.id, c.name "
              + "ORDER BY total_sold DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(categorySql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                categoryLabels.add(rs.getString("category_name"));
                int sold = rs.getInt("total_sold");
                double rev = rs.getDouble("total_revenue");
                categoryData.add(sold);
                categoryRevenueData.add(rev);
                categoryTotal += sold;
                categoryRevenueTotal += rev;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        if (categoryTotal == 0) categoryTotal = 1;

        request.setAttribute("categoryLabels", categoryLabels);
        request.setAttribute("categoryData", categoryData);
        request.setAttribute("categoryRevenueData", categoryRevenueData);
        request.setAttribute("categoryTotal", categoryTotal);
        request.setAttribute("categoryRevenueTotal", categoryRevenueTotal);

        // ============================================
        // PHÂN BỔ PHƯƠNG THỨC THANH TOÁN
        // ============================================
        List<String> paymentLabels = new ArrayList<>();
        List<Integer> paymentCounts = new ArrayList<>();
        List<Double> paymentAmounts = new ArrayList<>();
        double paymentTotal = 0;

        String paymentSql =
                "SELECT payment_method, COUNT(*) AS total_count, COALESCE(SUM(total_amount), 0) AS total_amount "
              + "FROM orders "
              + "WHERE status = 'completed' "
              + "GROUP BY payment_method "
              + "ORDER BY total_amount DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(paymentSql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                String pm = rs.getString("payment_method");
                if ("BANK".equalsIgnoreCase(pm)) pm = "Chuyển khoản (VietQR)";
                else if ("MOMO".equalsIgnoreCase(pm)) pm = "Ví điện tử MoMo";
                else if ("COD".equalsIgnoreCase(pm)) pm = "Thanh toán khi nhận (COD)";
                paymentLabels.add(pm);
                paymentCounts.add(rs.getInt("total_count"));
                double amt = rs.getDouble("total_amount");
                paymentAmounts.add(amt);
                paymentTotal += amt;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("paymentLabels", paymentLabels);
        request.setAttribute("paymentCounts", paymentCounts);
        request.setAttribute("paymentAmounts", paymentAmounts);
        request.setAttribute("paymentTotal", paymentTotal);

        // ============================================
        // DANH SÁCH ĐƠN HÀNG MỚI NHẤT
        // ============================================
        List<java.util.Map<String, Object>> recentOrders = new ArrayList<>();
        String recentOrdersSql =
                "SELECT o.id, o.code, COALESCE(c.full_name, 'Khách vãng lai') AS customer_name, "
              + "o.total_amount, o.status, o.payment_method, o.created_at "
              + "FROM orders o "
              + "LEFT JOIN customers c ON o.customer_id = c.id "
              + "ORDER BY o.created_at DESC "
              + "LIMIT 6";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(recentOrdersSql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                java.util.Map<String, Object> map = new java.util.HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("code", rs.getString("code"));
                map.put("customerName", rs.getString("customer_name"));
                map.put("totalAmount", rs.getDouble("total_amount"));
                map.put("status", rs.getString("status"));
                map.put("paymentMethod", rs.getString("payment_method"));
                map.put("createdAt", rs.getTimestamp("created_at"));
                recentOrders.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        request.setAttribute("recentOrders", recentOrders);

        // ============================================
        // SẢN PHẨM ĐÃ BÁN RA (TỶ LỆ %)
        // ============================================
        List<String> productSoldLabels = new ArrayList<>();
        List<Integer> productSoldData = new ArrayList<>();
        long productSoldTotal = 0;

        String productSoldSql =
                "SELECT p.name AS product_name, SUM(od.quantity) AS total_sold "
              + "FROM order_details od "
              + "JOIN products p ON od.product_id = p.id "
              + "JOIN orders o ON od.order_id = o.id "
              + "WHERE o.status = 'completed' "
              + "GROUP BY p.id, p.name "
              + "ORDER BY total_sold DESC "
              + "LIMIT 10";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(productSoldSql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                productSoldLabels.add(rs.getString("product_name"));
                int sold = rs.getInt("total_sold");
                productSoldData.add(sold);
                productSoldTotal += sold;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // Tổng số lượng sản phẩm đã bán (tổng thật, có thể = 0)
        request.setAttribute("productSoldTotal", productSoldTotal);

        // Mẫu số dùng để tính % (tránh chia cho 0)
        long productSoldDivisor = (productSoldTotal == 0) ? 1 : productSoldTotal;

        request.setAttribute("productSoldDivisor", productSoldDivisor);
        request.setAttribute("productSoldLabels", productSoldLabels);
        request.setAttribute("productSoldData", productSoldData);


        // ============================================
        // CHUYỂN SANG statistics.jsp
        // ============================================
        request.getRequestDispatcher(
                "/admin/statistics.jsp"
        ).forward(request, response);
    }
}