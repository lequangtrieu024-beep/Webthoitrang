package com.shopduck.dao;

import com.shopduck.model.Statistics;
import com.shopduck.model.TopProduct;
import com.shopduck.config.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.sql.Timestamp;

public class StatisticsDAO {

    // =========================================
    // LẤY TỔNG QUAN THỐNG KÊ
    // =========================================
    public Statistics getStatistics(String period) {

    Statistics statistics = new Statistics();

    if (period == null || period.isEmpty()) {
        period = "month";
    }

    LocalDateTime now = LocalDateTime.now();
    LocalDateTime currentStart;
    LocalDateTime currentEnd;
    LocalDateTime previousStart;
    LocalDateTime previousEnd;

    switch (period) {

        case "today":
            currentStart = now.toLocalDate().atStartOfDay();
            currentEnd = currentStart.plusDays(1).minusNanos(1);
            previousStart = currentStart.minusDays(1);
            previousEnd = currentStart.minusNanos(1);
            break;

        case "week":
            currentStart = now.minusDays(7).toLocalDate().atStartOfDay();
            currentEnd = now.plusDays(1).toLocalDate().atStartOfDay().minusNanos(1);
            previousStart = currentStart.minusDays(7);
            previousEnd = currentStart.minusNanos(1);
            break;

        case "year":
            currentStart = LocalDateTime.of(now.getYear(), 1, 1, 0, 0);
            currentEnd = currentStart.plusYears(1).minusNanos(1);
            previousStart = currentStart.minusYears(1);
            previousEnd = currentStart.minusNanos(1);
            break;

        case "month":
        default:
            currentStart = LocalDateTime.of(now.getYear(), now.getMonth(), 1, 0, 0);
            currentEnd = currentStart.plusMonths(1).minusNanos(1);
            previousStart = currentStart.minusMonths(1);
            previousEnd = currentStart.minusNanos(1);
            break;
    }

    try (Connection conn = DBConnection.getConnection()) {

        // ================= DOANH THU =================
        double currentRevenue = queryRevenue(conn, currentStart, currentEnd);
        double previousRevenue = queryRevenue(conn, previousStart, previousEnd);

        statistics.setTotalRevenue(currentRevenue);
        statistics.setRevenueGrowth(calcGrowth(currentRevenue, previousRevenue));

        // ================= ĐƠN HÀNG =================
        int currentOrders = queryOrderCount(conn, currentStart, currentEnd);
        int previousOrders = queryOrderCount(conn, previousStart, previousEnd);

        statistics.setTotalOrders(currentOrders);
        statistics.setOrdersGrowth(calcGrowth(currentOrders, previousOrders));

        // ================= KHÁCH HÀNG MỚI =================
        int currentCustomers = queryNewCustomers(conn, currentStart, currentEnd);
        int previousCustomers = queryNewCustomers(conn, previousStart, previousEnd);

        statistics.setNewCustomers(currentCustomers);
        statistics.setCustomersGrowth(calcGrowth(currentCustomers, previousCustomers));

        // ================= SẢN PHẨM ĐÃ BÁN =================
        int currentProductsSold = queryProductsSold(conn, currentStart, currentEnd);
        int previousProductsSold = queryProductsSold(conn, previousStart, previousEnd);

        statistics.setTotalProductsSold(currentProductsSold);
        statistics.setProductsGrowth(calcGrowth(currentProductsSold, previousProductsSold));

        // ================= PHÂN BỐ TRẠNG THÁI ĐƠN (toàn thời gian, không lọc theo kỳ) =================
        statistics.setPendingOrders(queryStatusCount(conn, "pending"));
        statistics.setProcessingOrders(queryStatusCount(conn, "processing"));
        statistics.setShippingOrders(queryStatusCount(conn, "shipping"));
        statistics.setCompletedOrders(queryStatusCount(conn, "completed"));
        statistics.setReturningOrders(queryStatusCount(conn, "returning"));
        statistics.setReturnedOrders(queryStatusCount(conn, "returned"));
        statistics.setCancelledOrders(queryStatusCount(conn, "cancelled"));

        int totalReturned = statistics.getReturningOrders() + statistics.getReturnedOrders();
        int totalForPercent =
                statistics.getPendingOrders()
                + statistics.getProcessingOrders()
                + statistics.getShippingOrders()
                + statistics.getCompletedOrders()
                + totalReturned
                + statistics.getCancelledOrders();

        if (totalForPercent > 0) {
            statistics.setPendingPercent(statistics.getPendingOrders() * 100.0 / totalForPercent);
            statistics.setProcessingPercent(statistics.getProcessingOrders() * 100.0 / totalForPercent);
            statistics.setShippingPercent(statistics.getShippingOrders() * 100.0 / totalForPercent);
            statistics.setCompletedPercent(statistics.getCompletedOrders() * 100.0 / totalForPercent);
            statistics.setReturnedPercent(totalReturned * 100.0 / totalForPercent);
            statistics.setCancelledPercent(statistics.getCancelledOrders() * 100.0 / totalForPercent);
            statistics.setCancelReturnPercent((statistics.getCancelledOrders() + totalReturned) * 100.0 / totalForPercent);
        }

        // ================= CHỈ SỐ MỞ RỘNG (AOV & COMPLETION RATE) =================
        int completedInPeriod = queryCompletedOrderCount(conn, currentStart, currentEnd);
        statistics.setCompletedInPeriod(completedInPeriod);
        if (completedInPeriod > 0) {
            statistics.setAverageOrderValue(Math.round(currentRevenue / completedInPeriod));
        } else {
            statistics.setAverageOrderValue(0);
        }

        if (currentOrders > 0) {
            statistics.setCompletionRate(Math.round((completedInPeriod * 1000.0) / currentOrders) / 10.0);
        } else {
            statistics.setCompletionRate(0);
        }

    } catch (Exception e) {
        e.printStackTrace();
    }

    return statistics;
}

private double queryRevenue(Connection conn, LocalDateTime start, LocalDateTime end) throws Exception {

    String sql =
            "SELECT COALESCE(SUM(total_amount), 0) AS revenue "
          + "FROM orders "
          + "WHERE status = 'completed' "
          + "AND created_at BETWEEN ? AND ?";

    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setTimestamp(1, Timestamp.valueOf(start));
        ps.setTimestamp(2, Timestamp.valueOf(end));

        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble("revenue") : 0;
        }
    }
}

private int queryOrderCount(Connection conn, LocalDateTime start, LocalDateTime end) throws Exception {

    String sql =
            "SELECT COUNT(*) AS total "
          + "FROM orders "
          + "WHERE created_at BETWEEN ? AND ?";

    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setTimestamp(1, Timestamp.valueOf(start));
        ps.setTimestamp(2, Timestamp.valueOf(end));

        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt("total") : 0;
        }
    }
}

private int queryNewCustomers(Connection conn, LocalDateTime start, LocalDateTime end) throws Exception {

    String sql =
            "SELECT COUNT(*) AS total "
          + "FROM customers "
          + "WHERE created_at BETWEEN ? AND ?";

    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setTimestamp(1, Timestamp.valueOf(start));
        ps.setTimestamp(2, Timestamp.valueOf(end));

        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt("total") : 0;
        }
    }
}

private int queryProductsSold(Connection conn, LocalDateTime start, LocalDateTime end) throws Exception {

    String sql =
            "SELECT COALESCE(SUM(od.quantity), 0) AS total "
          + "FROM order_details od "
          + "INNER JOIN orders o ON od.order_id = o.id "
          + "WHERE o.status = 'completed' "
          + "AND o.created_at BETWEEN ? AND ?";

    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setTimestamp(1, Timestamp.valueOf(start));
        ps.setTimestamp(2, Timestamp.valueOf(end));

        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt("total") : 0;
        }
    }
}

    private int queryCompletedOrderCount(Connection conn, LocalDateTime start, LocalDateTime end) throws Exception {
        String sql = "SELECT COUNT(*) AS total FROM orders WHERE status = 'completed' AND created_at BETWEEN ? AND ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTimestamp(1, Timestamp.valueOf(start));
            ps.setTimestamp(2, Timestamp.valueOf(end));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("total") : 0;
            }
        }
    }

    private int queryStatusCount(Connection conn, String status) throws Exception {

    String sql = "SELECT COUNT(*) AS total FROM orders WHERE status = ?";

    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, status);

        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt("total") : 0;
        }
    }
}

private double calcGrowth(double current, double previous) {

    if (previous == 0) {
        return current == 0 ? 0 : 100;
    }

    return Math.round(((current - previous) / previous) * 1000) / 10.0; // làm tròn 1 số thập phân
}

    // =========================================
    // TOP 5 SẢN PHẨM BÁN CHẠY
    // =========================================
    public List<TopProduct> getTopProducts() {

        List<TopProduct> list = new ArrayList<>();

        String sql =
                "SELECT "
                + "p.id, "
                + "p.name, "
                + "p.image, "
                + "p.price, "
                + "COALESCE(c.name, 'Thời trang') AS category_name, "
                + "COALESCE(SUM(od.quantity), 0) AS totalSold, "
                + "COALESCE(SUM(od.quantity * od.price), 0) AS totalRevenue "
                + "FROM order_details od "
                + "INNER JOIN products p ON od.product_id = p.id "
                + "LEFT JOIN categories c ON p.category_id = c.id "
                + "INNER JOIN orders o ON od.order_id = o.id "
                + "WHERE o.status = 'completed' "
                + "GROUP BY p.id, p.name, p.image, p.price, c.name "
                + "ORDER BY totalSold DESC "
                + "LIMIT 5";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                TopProduct product = new TopProduct();
                product.setProductId(rs.getInt("id"));
                product.setProductName(rs.getString("name"));
                product.setImage(rs.getString("image"));
                product.setPrice(rs.getDouble("price"));
                product.setCategoryName(rs.getString("category_name"));
                product.setTotalSold(rs.getInt("totalSold"));
                product.setTotalRevenue(rs.getDouble("totalRevenue"));

                list.add(product);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}