package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Supplier;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class SupplierDAO {

    static {
        ensureSupplierTableExist();
    }

    private static void ensureSupplierTableExist() {
        String createTableSql = """
            CREATE TABLE IF NOT EXISTS suppliers (
                id INT NOT NULL AUTO_INCREMENT,
                code VARCHAR(50) NOT NULL UNIQUE,
                name VARCHAR(150) NOT NULL,
                contact_name VARCHAR(100) DEFAULT NULL,
                phone VARCHAR(20) DEFAULT NULL,
                email VARCHAR(100) DEFAULT NULL,
                address VARCHAR(255) DEFAULT NULL,
                status VARCHAR(20) NOT NULL DEFAULT 'active',
                notes TEXT DEFAULT NULL,
                created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        """;

        String alterProductsSql = "ALTER TABLE products ADD COLUMN supplier_id INT NULL DEFAULT NULL";
        String alterProductsKey = "ALTER TABLE products ADD KEY idx_products_supplier (supplier_id)";

        try (Connection conn = DBConnection.getConnection(); Statement stmt = conn.createStatement()) {
            stmt.executeUpdate(createTableSql);

            try {
                stmt.executeUpdate(alterProductsSql);
            } catch (SQLException ignored) {}

            try {
                stmt.executeUpdate(alterProductsKey);
            } catch (SQLException ignored) {}

            // Thêm dữ liệu mẫu nếu bảng rỗng
            try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM suppliers")) {
                if (rs.next() && rs.getInt(1) == 0) {
                    stmt.executeUpdate("""
                        INSERT INTO suppliers (code, name, contact_name, phone, email, address, status, notes) VALUES
                        ('NCC001', 'Tổng kho May Mặc An Phước', 'Nguyễn Thị Loan', '0903123456', 'anphuoc.textile@gmail.com', '120 Hoàng Hoa Thám, Ba Đình, Hà Nội', 'active', 'Cung cấp áo sơ mi nam, áo thun cao cấp'),
                        ('NCC002', 'Công ty TNHH Dệt May Duck Cotton', 'Trần Văn Hải', '0912888999', 'duckcotton@shopduck.vn', '45 Lê Duẩn, Hải Châu, Đà Nẵng', 'active', 'Chuyên cung cấp quần jeans, kaki nam'),
                        ('NCC003', 'Xưởng Giày Dép & Phụ Kiện Sài Gòn', 'Phạm Quốc Bảo', '0988776655', 'giaydepsaigon@gmail.com', '78 CMT8, Quận 3, TP. Hồ Chí Minh', 'active', 'Cung cấp giày sneaker, dép thời trang'),
                        ('NCC004', 'Thời Trang Trẻ Nữ Duck Chic', 'Lê Mai Anh', '0933445566', 'duckchic@gmail.com', '24 Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 'active', 'Cung cấp đầm, áo thun nữ cao cấp');
                    """);
                }
            } catch (SQLException ignored) {}

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =====================================
    // LẤY TẤT CẢ NHÀ CUNG CẤP (KÈM SỐ LƯỢNG SP)
    // =====================================
    public List<Supplier> getAllSuppliers() {
        List<Supplier> list = new ArrayList<>();
        String sql = """
            SELECT s.*, (SELECT COUNT(*) FROM products p WHERE p.supplier_id = s.id) AS product_count
            FROM suppliers s
            ORDER BY s.id DESC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Supplier s = mapSupplier(rs);
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =====================================
    // LẤY DANH SÁCH NHÀ CUNG CẤP ĐANG HOẠT ĐỘNG
    // =====================================
    public List<Supplier> getActiveSuppliers() {
        List<Supplier> list = new ArrayList<>();
        String sql = "SELECT * FROM suppliers WHERE status = 'active' ORDER BY name ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Supplier s = new Supplier();
                s.setId(rs.getInt("id"));
                s.setCode(rs.getString("code"));
                s.setName(rs.getString("name"));
                s.setContactName(rs.getString("contact_name"));
                s.setPhone(rs.getString("phone"));
                s.setEmail(rs.getString("email"));
                s.setAddress(rs.getString("address"));
                s.setStatus(rs.getString("status"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =====================================
    // LẤY THEO ID
    // =====================================
    public Supplier getSupplierById(int id) {
        String sql = """
            SELECT s.*, (SELECT COUNT(*) FROM products p WHERE p.supplier_id = s.id) AS product_count
            FROM suppliers s
            WHERE s.id = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapSupplier(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // =====================================
    // THÊM NHÀ CUNG CẤP
    // =====================================
    public boolean addSupplier(Supplier s) {
        String sql = """
            INSERT INTO suppliers (code, name, contact_name, phone, email, address, status, notes)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, s.getCode());
            ps.setString(2, s.getName());
            ps.setString(3, s.getContactName());
            ps.setString(4, s.getPhone());
            ps.setString(5, s.getEmail());
            ps.setString(6, s.getAddress());
            ps.setString(7, s.getStatus());
            ps.setString(8, s.getNotes());

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================
    // CẬP NHẬT NHÀ CUNG CẤP
    // =====================================
    public boolean updateSupplier(Supplier s) {
        String sql = """
            UPDATE suppliers
            SET code = ?, name = ?, contact_name = ?, phone = ?, email = ?, address = ?, status = ?, notes = ?
            WHERE id = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, s.getCode());
            ps.setString(2, s.getName());
            ps.setString(3, s.getContactName());
            ps.setString(4, s.getPhone());
            ps.setString(5, s.getEmail());
            ps.setString(6, s.getAddress());
            ps.setString(7, s.getStatus());
            ps.setString(8, s.getNotes());
            ps.setInt(9, s.getId());

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================
    // XÓA NHÀ CUNG CẤP
    // =====================================
    public boolean deleteSupplier(int id) {
        // Gỡ liên kết sản phẩm trước khi xóa
        String clearProdSql = "UPDATE products SET supplier_id = NULL WHERE supplier_id = ?";
        String delSql = "DELETE FROM suppliers WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psClear = conn.prepareStatement(clearProdSql);
             PreparedStatement psDel = conn.prepareStatement(delSql)) {

            psClear.setInt(1, id);
            psClear.executeUpdate();

            psDel.setInt(1, id);
            return psDel.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================
    // KIỂM TRA MÃ TỒN TẠI
    // =====================================
    public boolean existsByCode(String code) {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE code = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================
    // THỐNG KÊ
    // =====================================
    public int getTotalSuppliers() {
        String sql = "SELECT COUNT(*) FROM suppliers";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int getActiveSuppliersCount() {
        String sql = "SELECT COUNT(*) FROM suppliers WHERE status = 'active'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Supplier mapSupplier(ResultSet rs) throws SQLException {
        Supplier s = new Supplier();
        s.setId(rs.getInt("id"));
        s.setCode(rs.getString("code"));
        s.setName(rs.getString("name"));
        s.setContactName(rs.getString("contact_name"));
        s.setPhone(rs.getString("phone"));
        s.setEmail(rs.getString("email"));
        s.setAddress(rs.getString("address"));
        s.setStatus(rs.getString("status"));
        s.setNotes(rs.getString("notes"));
        s.setCreatedAt(rs.getTimestamp("created_at"));
        try {
            s.setProductCount(rs.getInt("product_count"));
        } catch (SQLException ignored) {}
        return s;
    }
}

