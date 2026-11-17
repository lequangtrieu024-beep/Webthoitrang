package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Coupon;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CouponDAO {

    static {
        ensureTableAndSeedExists();
    }

    private static void ensureTableAndSeedExists() {
        String createTableSql = """
            CREATE TABLE IF NOT EXISTS `coupons` (
                `id` INT AUTO_INCREMENT PRIMARY KEY,
                `code` VARCHAR(50) NOT NULL UNIQUE,
                `title` VARCHAR(255) NOT NULL,
                `description` TEXT NULL,
                `discount_type` VARCHAR(20) NOT NULL DEFAULT 'FIXED',
                `discount_value` DECIMAL(12, 2) NOT NULL DEFAULT 0,
                `min_order_amount` DECIMAL(12, 2) NOT NULL DEFAULT 0,
                `max_discount_amount` DECIMAL(12, 2) NOT NULL DEFAULT 0,
                `usage_limit` INT NOT NULL DEFAULT 0,
                `used_count` INT NOT NULL DEFAULT 0,
                `start_date` DATETIME NULL,
                `end_date` DATETIME NULL,
                `is_active` TINYINT(1) NOT NULL DEFAULT 1,
                `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        """;

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.executeUpdate(createTableSql);

            // Kiểm tra và khởi tạo dữ liệu mẫu nếu chưa có
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM `coupons`");
            if (rs.next() && rs.getInt(1) == 0) {
                long now = System.currentTimeMillis();
                long oneMonthLater = now + (30L * 24 * 60 * 60 * 1000L); // 30 ngày sau

                String seedSql = """
                    INSERT INTO `coupons` (`code`, `title`, `description`, `discount_type`, `discount_value`, `min_order_amount`, `max_discount_amount`, `usage_limit`, `used_count`, `start_date`, `end_date`, `is_active`)
                    VALUES 
                    ('DUCK20K', 'Giảm ngay 20.000đ', 'Áp dụng cho mọi đơn hàng từ 100.000đ', 'FIXED', 20000, 100000, 0, 100, 0, ?, ?, 1),
                    ('SHOPDUCK10', 'Giảm 10% đơn hàng', 'Giảm tối đa 50.000đ cho đơn hàng từ 150.000đ', 'PERCENT', 10, 150000, 50000, 200, 0, ?, ?, 1),
                    ('FREESHIP', 'Mã Miễn Phí Vận Chuyển', 'Giảm 30.000đ phí giao hàng cho đơn từ 200.000đ', 'FIXED', 30000, 200000, 0, 500, 0, ?, ?, 1);
                """;

                try (PreparedStatement ps = conn.prepareStatement(seedSql)) {
                    Timestamp start = new Timestamp(now);
                    Timestamp end = new Timestamp(oneMonthLater);

                    ps.setTimestamp(1, start);
                    ps.setTimestamp(2, end);
                    ps.setTimestamp(3, start);
                    ps.setTimestamp(4, end);
                    ps.setTimestamp(5, start);
                    ps.setTimestamp(6, end);

                    ps.executeUpdate();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Coupon mapResultSetToCoupon(ResultSet rs) throws SQLException {
        Coupon c = new Coupon();
        c.setId(rs.getInt("id"));
        c.setCode(rs.getString("code"));
        c.setTitle(rs.getString("title"));
        c.setDescription(rs.getString("description"));
        c.setDiscountType(rs.getString("discount_type"));
        c.setDiscountValue(rs.getDouble("discount_value"));
        c.setMinOrderAmount(rs.getDouble("min_order_amount"));
        c.setMaxDiscountAmount(rs.getDouble("max_discount_amount"));
        c.setUsageLimit(rs.getInt("usage_limit"));
        c.setUsedCount(rs.getInt("used_count"));
        c.setStartDate(rs.getTimestamp("start_date"));
        c.setEndDate(rs.getTimestamp("end_date"));
        c.setActive(rs.getInt("is_active") == 1);
        c.setCreatedAt(rs.getTimestamp("created_at"));
        return c;
    }

    /**
     * Lấy toàn bộ mã giảm giá cho Admin
     */
    public List<Coupon> getAll() {
        List<Coupon> list = new ArrayList<>();
        String sql = "SELECT * FROM `coupons` ORDER BY `id` DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapResultSetToCoupon(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy danh sách mã đang hoạt động và còn thời hạn cho khách hàng
     */
    public List<Coupon> getActiveAvailable() {
        List<Coupon> list = new ArrayList<>();
        String sql = """
            SELECT * FROM `coupons` 
            WHERE `is_active` = 1 
              AND (`start_date` IS NULL OR `start_date` <= NOW())
              AND (`end_date` IS NULL OR `end_date` >= NOW())
              AND (`usage_limit` = 0 OR `used_count` < `usage_limit`)
            ORDER BY `discount_value` DESC, `id` DESC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapResultSetToCoupon(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Tìm mã giảm giá theo mã code
     */
    public Coupon getByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        String sql = "SELECT * FROM `coupons` WHERE UPPER(`code`) = UPPER(?) LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCoupon(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Lấy mã theo ID
     */
    public Coupon getById(int id) {
        String sql = "SELECT * FROM `coupons` WHERE `id` = ? LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCoupon(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Thêm mới mã giảm giá
     */
    public boolean add(Coupon c) {
        String sql = """
            INSERT INTO `coupons` 
            (`code`, `title`, `description`, `discount_type`, `discount_value`, `min_order_amount`, `max_discount_amount`, `usage_limit`, `used_count`, `start_date`, `end_date`, `is_active`)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, c.getCode().toUpperCase());
            ps.setString(2, c.getTitle() != null ? c.getTitle() : "");
            ps.setString(3, c.getDescription() != null ? c.getDescription() : "");
            ps.setString(4, c.getDiscountType() != null ? c.getDiscountType() : "FIXED");
            ps.setDouble(5, c.getDiscountValue());
            ps.setDouble(6, c.getMinOrderAmount());
            ps.setDouble(7, c.getMaxDiscountAmount());
            ps.setInt(8, c.getUsageLimit());
            ps.setInt(9, c.getUsedCount());
            ps.setTimestamp(10, c.getStartDate());
            ps.setTimestamp(11, c.getEndDate());
            ps.setInt(12, c.isActive() ? 1 : 0);

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        c.setId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Cập nhật mã giảm giá
     */
    public boolean update(Coupon c) {
        String sql = """
            UPDATE `coupons`
            SET `code` = ?, `title` = ?, `description` = ?, `discount_type` = ?, `discount_value` = ?,
                `min_order_amount` = ?, `max_discount_amount` = ?, `usage_limit` = ?,
                `start_date` = ?, `end_date` = ?, `is_active` = ?
            WHERE `id` = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, c.getCode().toUpperCase());
            ps.setString(2, c.getTitle());
            ps.setString(3, c.getDescription());
            ps.setString(4, c.getDiscountType());
            ps.setDouble(5, c.getDiscountValue());
            ps.setDouble(6, c.getMinOrderAmount());
            ps.setDouble(7, c.getMaxDiscountAmount());
            ps.setInt(8, c.getUsageLimit());
            ps.setTimestamp(9, c.getStartDate());
            ps.setTimestamp(10, c.getEndDate());
            ps.setInt(11, c.isActive() ? 1 : 0);
            ps.setInt(12, c.getId());

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa mã giảm giá
     */
    public boolean delete(int id) {
        String sql = "DELETE FROM `coupons` WHERE `id` = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Bật / tắt trạng thái mã giảm giá
     */
    public boolean toggleStatus(int id) {
        String sql = "UPDATE `coupons` SET `is_active` = 1 - `is_active` WHERE `id` = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Tăng số lượt đã sử dụng sau khi đặt hàng thành công
     */
    public boolean incrementUsedCount(String code) {
        if (code == null || code.trim().isEmpty()) return false;
        String sql = "UPDATE `coupons` SET `used_count` = `used_count` + 1 WHERE UPPER(`code`) = UPPER(?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, code.trim());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Kiểm tra mã code đã tồn tại chưa
     */
    public boolean isCodeExists(String code, int excludeId) {
        if (code == null || code.trim().isEmpty()) return false;
        String sql = "SELECT id FROM `coupons` WHERE UPPER(`code`) = UPPER(?) AND `id` != ? LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, code.trim());
            ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
