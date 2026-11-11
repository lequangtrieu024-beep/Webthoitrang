package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class DashboardDAO {

    // =========================================
    // 1. TỔNG DOANH THU
    // =========================================
    public double getTotalRevenue() {
        double totalRevenue = 0;
        String sql = """
                     SELECT COALESCE(SUM(total_amount), 0) AS total
                     FROM orders
                     WHERE status = 'completed'
                     """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                totalRevenue = rs.getDouble("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return totalRevenue;
    }

    // =========================================
    // 2. TỔNG ĐƠN HÀNG
    // =========================================
    public int getTotalOrders() {
        int totalOrders = 0;
        String sql = "SELECT COUNT(*) AS total FROM orders";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                totalOrders = rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return totalOrders;
    }

    // =========================================
    // 3. ĐƠN HÀNG MỚI HÔM NAY
    // =========================================
    public int getNewOrders() {
        int newOrders = 0;
        String sql = "SELECT COUNT(*) AS total FROM orders WHERE DATE(created_at) = CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                newOrders = rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return newOrders;
    }

    // =========================================
    // 4. TỔNG SẢN PHẨM
    // =========================================
    public int getTotalProducts() {
        int totalProducts = 0;
        String sql = "SELECT COUNT(*) AS total FROM products";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                totalProducts = rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return totalProducts;
    }

    // =========================================
    // 5. TỔNG KHÁCH HÀNG
    // =========================================
    public int getTotalCustomers() {
        int totalCustomers = 0;
        String sql = "SELECT COUNT(*) AS total FROM customers";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                totalCustomers = rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return totalCustomers;
    }

    // =========================================
    // 6. KHÁCH HÀNG MỚI HÔM NAY
    // =========================================
    public int getNewCustomers() {
        int newCustomers = 0;
        String sql = "SELECT COUNT(*) AS total FROM customers WHERE DATE(created_at) = CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                newCustomers = rs.getInt("total");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return newCustomers;
    }

    // =========================================
    // 7. LẤY 5 ĐƠN HÀNG GẦN ĐÂY
    // =========================================
    public List<Object[]> getRecentOrders() {
        List<Object[]> orders = new ArrayList<>();
        String sql = """
                     SELECT
                         o.id,
                         o.code,
                         o.total_amount,
                         o.status,
                         o.created_at,
                         c.full_name,
                         COALESCE(o.payment_method, 'COD') AS payment_method
                     FROM orders o
                     LEFT JOIN customers c ON o.customer_id = c.id
                     ORDER BY o.created_at DESC
                     LIMIT 6
                     """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Object[] order = new Object[7];
                order[0] = rs.getInt("id");
                order[1] = rs.getString("code");
                order[2] = rs.getDouble("total_amount");
                order[3] = rs.getString("status");
                order[4] = rs.getTimestamp("created_at");
                order[5] = rs.getString("full_name");
                order[6] = rs.getString("payment_method");
                orders.add(order);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return orders;
    }

    // =========================================
    // 8. ĐẾM ĐƠN HÀNG THEO TRẠNG THÁI + KHOẢNG NGÀY
    // =========================================
    public int getOrderCountByStatusInRange(String status, String fromDate, String toDate) {
        int count = 0;
        String sql = """
                     SELECT COUNT(*) AS total
                     FROM orders
                     WHERE status = ?
                       AND DATE(created_at) BETWEEN ? AND ?
                     """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, fromDate);
            ps.setString(3, toDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    count = rs.getInt("total");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    // =========================================
    // 9. DOANH THU THEO KHOẢNG NGÀY
    // =========================================
    public double getRangeRevenue(String fromDate, String toDate) {
        double revenue = 0;
        String sql = """
                     SELECT COALESCE(SUM(total_amount), 0) AS total
                     FROM orders
                     WHERE status = 'completed'
                       AND DATE(created_at) BETWEEN ? AND ?
                     """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fromDate);
            ps.setString(2, toDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    revenue = rs.getDouble("total");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return revenue;
    }

    // =========================================
    // 10. TỔNG SỐ SẢN PHẨM ĐÃ BÁN THEO KHOẢNG NGÀY
    // =========================================
    public int getTotalItemsSold(String fromDate, String toDate) {
        int totalItems = 0;
        String sql = """
                     SELECT COALESCE(SUM(od.quantity), 0) AS total
                     FROM order_details od
                     JOIN orders o ON od.order_id = o.id
                     WHERE o.status = 'completed'
                       AND DATE(o.created_at) BETWEEN ? AND ?
                     """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fromDate);
            ps.setString(2, toDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    totalItems = rs.getInt("total");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return totalItems;
    }

    // =========================================
    // 11. DANH MỤC
    // =========================================
    public int getTotalCategories() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM categories";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return total;
    }

    public int getParentCategoriesCount() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM categories WHERE parent_id IS NULL OR parent_id = 0";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public int getChildCategoriesCount() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM categories WHERE parent_id IS NOT NULL AND parent_id > 0";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    // =========================================
    // 12. NHÀ CUNG CẤP (SUPPLIERS)
    // =========================================
    public int getTotalSuppliers() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM suppliers";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public int getActiveSuppliersCount() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM suppliers WHERE status = 'active'";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    // =========================================
    // 13. TỒN KHO & CẢNH BÁO
    // =========================================
    public int getLowStockProductsCount() {
        int count = 0;
        String sql = "SELECT COUNT(*) AS total FROM products WHERE status != 'inactive' AND quantity > 0 AND quantity <= 10";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) count = rs.getInt("total");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    public int getOutOfStockProductsCount() {
        int count = 0;
        String sql = "SELECT COUNT(*) AS total FROM products WHERE status != 'inactive' AND quantity <= 0";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) count = rs.getInt("total");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    public List<Object[]> getTopLowStockProducts(int limit) {
        List<Object[]> list = new ArrayList<>();
        String sql = """
            SELECT p.id, p.code, p.name, p.quantity, p.image, c.name AS category_name
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            WHERE p.status != 'inactive' AND p.quantity <= 10
            ORDER BY p.quantity ASC, p.id DESC
            LIMIT ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit <= 0 ? 5 : limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Object[] item = new Object[6];
                    item[0] = rs.getInt("id");
                    item[1] = rs.getString("code");
                    item[2] = rs.getString("name");
                    item[3] = rs.getInt("quantity");
                    item[4] = rs.getString("image");
                    item[5] = rs.getString("category_name");
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================
    // 14. ĐÁNH GIÁ SẢN PHẨM (REVIEWS)
    // =========================================
    public int getTotalReviews() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM product_reviews";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public double getAverageRating() {
        double avg = 5.0;
        String sql = "SELECT COALESCE(AVG(rating), 5.0) AS avg_rate FROM product_reviews WHERE status = 'approved'";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) avg = rs.getDouble("avg_rate");
        } catch (Exception ignored) {}
        return Math.round(avg * 10.0) / 10.0;
    }

    // =========================================
    // 15. TIN NHẮN TƯ VẤN (MESSAGES)
    // =========================================
    public int getTotalMessages() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM customer_messages";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public int getUnreadMessagesCount() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM customer_messages WHERE status = 'unread' AND sender_type = 'customer'";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    // =========================================
    // 16. MÃ GIẢM GIÁ (COUPONS)
    // =========================================
    public int getTotalCoupons() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM coupons";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public int getActiveCouponsCount() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM coupons WHERE status = 'active' AND (end_date IS NULL OR end_date >= CURDATE())";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    // =========================================
    // 17. TÀI KHOẢN NGÂN HÀNG & NHÂN SỰ
    // =========================================
    public int getTotalBankAccounts() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM bank_accounts WHERE is_active = 1";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    public int getTotalEmployees() {
        int total = 0;
        String sql = "SELECT COUNT(*) AS total FROM admins WHERE status = 'active'";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) total = rs.getInt("total");
        } catch (Exception ignored) {}
        return total;
    }

    // =========================================
    // 18. DOANH THU THEO PHƯƠNG THỨC THANH TOÁN
    // =========================================
    public Map<String, Double> getRevenueByPaymentMethod() {
        Map<String, Double> map = new HashMap<>();
        map.put("COD", 0.0);
        map.put("BANK", 0.0);
        map.put("MOMO", 0.0);
        map.put("OTHER", 0.0);

        String sql = """
            SELECT COALESCE(payment_method, 'COD') AS p_method,
                   COALESCE(SUM(total_amount), 0) AS sum_amount
            FROM orders
            WHERE status = 'completed'
            GROUP BY p_method
        """;
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                String method = rs.getString("p_method");
                double val = rs.getDouble("sum_amount");
                if (method == null) method = "COD";
                method = method.toUpperCase();
                if (map.containsKey(method)) {
                    map.put(method, val);
                } else {
                    map.put("OTHER", map.get("OTHER") + val);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // =========================================
    // 19. TOP SẢN PHẨM BÁN CHẠY NHẤT
    // =========================================
    public List<Object[]> getTopSellingProducts(int limit) {
        List<Object[]> list = new ArrayList<>();
        String sql = """
            SELECT p.id, p.code, p.name, p.image,
                   COALESCE(SUM(od.quantity), 0) AS total_sold,
                   COALESCE(SUM(od.subtotal), 0) AS total_revenue
            FROM order_details od
            JOIN orders o ON od.order_id = o.id
            JOIN products p ON od.product_id = p.id
            WHERE o.status = 'completed'
            GROUP BY p.id, p.code, p.name, p.image
            ORDER BY total_sold DESC
            LIMIT ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit <= 0 ? 5 : limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Object[] item = new Object[6];
                    item[0] = rs.getInt("id");
                    item[1] = rs.getString("code");
                    item[2] = rs.getString("name");
                    item[3] = rs.getString("image");
                    item[4] = rs.getInt("total_sold");
                    item[5] = rs.getDouble("total_revenue");
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
