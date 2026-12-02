package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class AdminDAO {

    static {
        ensureColumnsExist();
    }

    private static void ensureColumnsExist() {
        String[] sqls = {
            "ALTER TABLE admins ADD COLUMN role VARCHAR(30) NOT NULL DEFAULT 'admin'",
            "ALTER TABLE admins ADD COLUMN phone VARCHAR(20) NULL"
        };
        try (Connection conn = DBConnection.getConnection(); Statement stmt = conn.createStatement()) {
            for (String sql : sqls) {
                try {
                    stmt.executeUpdate(sql);
                } catch (SQLException ignored) {
                }
            }
        } catch (Exception ignored) {
        }
    }

    public Admin login(String username, String password) {

        String sql = """
                SELECT id, username, password, full_name, email, phone, role, status, created_at
                FROM admins
                WHERE (username = ? OR email = ?)
                AND status = 'active'
                """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            String input = username != null ? username.trim() : "";
            ps.setString(1, input);
            ps.setString(2, input);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String dbPassword = rs.getString("password");
                    if (com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                        if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                            updatePassword(rs.getInt("id"), password);
                        }
                        return mapRow(rs);
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }

    public List<Admin> getAllAdmins() {
        List<Admin> list = new ArrayList<>();
        String sql = "SELECT id, username, password, full_name, email, phone, role, status, created_at FROM admins ORDER BY id ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Admin getAdminById(int id) {
        String sql = "SELECT id, username, password, full_name, email, phone, role, status, created_at FROM admins WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addAdmin(Admin admin) {
        String sql = """
            INSERT INTO admins (username, password, full_name, email, phone, role, status, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, admin.getUsername().trim());
            ps.setString(2, com.shopduck.util.PasswordUtil.hashPassword(admin.getPassword() != null ? admin.getPassword().trim() : ""));
            ps.setString(3, admin.getFullName().trim());
            ps.setString(4, admin.getEmail() != null ? admin.getEmail().trim() : null);
            ps.setString(5, admin.getPhone() != null ? admin.getPhone().trim() : null);
            ps.setString(6, admin.getRole() != null ? admin.getRole() : "sales");
            ps.setString(7, admin.getStatus() != null ? admin.getStatus() : "active");

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateAdmin(Admin admin) {
        StringBuilder sql = new StringBuilder("UPDATE admins SET full_name = ?, email = ?, phone = ?, role = ?, status = ?");
        boolean updatePassword = admin.getPassword() != null && !admin.getPassword().trim().isEmpty();
        if (updatePassword) {
            sql.append(", password = ?");
        }
        sql.append(" WHERE id = ?");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            ps.setString(1, admin.getFullName().trim());
            ps.setString(2, admin.getEmail() != null ? admin.getEmail().trim() : null);
            ps.setString(3, admin.getPhone() != null ? admin.getPhone().trim() : null);
            ps.setString(4, admin.getRole() != null ? admin.getRole() : "sales");
            ps.setString(5, admin.getStatus() != null ? admin.getStatus() : "active");

            int idx = 6;
            if (updatePassword) {
                ps.setString(idx++, com.shopduck.util.PasswordUtil.hashPassword(admin.getPassword().trim()));
            }
            ps.setInt(idx, admin.getId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updatePassword(int adminId, String newPlainPassword) {
        if (adminId <= 0 || newPlainPassword == null || newPlainPassword.isEmpty()) {
            return false;
        }
        String sql = "UPDATE admins SET password = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, com.shopduck.util.PasswordUtil.hashPassword(newPlainPassword));
            ps.setInt(2, adminId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean toggleStatus(int id, String newStatus) {
        if (id == 1) return false; // Không khóa admin gốc
        String sql = "UPDATE admins SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteAdmin(int id) {
        if (id == 1) return false; // Không xóa admin gốc
        String sql = "DELETE FROM admins WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Admin mapRow(ResultSet rs) throws SQLException {
        Admin admin = new Admin();
        admin.setId(rs.getInt("id"));
        admin.setUsername(rs.getString("username"));
        admin.setPassword(rs.getString("password"));
        admin.setFullName(rs.getString("full_name"));
        admin.setEmail(rs.getString("email"));
        try {
            admin.setPhone(rs.getString("phone"));
        } catch (SQLException ignored) {
        }
        try {
            String role = rs.getString("role");
            admin.setRole(role != null ? role : "admin");
        } catch (SQLException ignored) {
            admin.setRole("admin");
        }
        admin.setStatus(rs.getString("status"));
        admin.setCreatedAt(rs.getTimestamp("created_at"));
        return admin;
    }
}