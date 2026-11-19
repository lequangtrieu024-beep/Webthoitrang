package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.BankAccount;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BankAccountDAO {

    public BankAccountDAO() {
        initTable();
    }

    private void initTable() {
        String sql = """
            CREATE TABLE IF NOT EXISTS `bank_accounts` (
              `id` int(11) NOT NULL AUTO_INCREMENT,
              `bank_code` varchar(20) NOT NULL,
              `bank_name` varchar(100) NOT NULL,
              `account_number` varchar(50) NOT NULL,
              `account_name` varchar(100) NOT NULL,
              `sepay_token` varchar(255) DEFAULT '',
              `is_active` tinyint(1) NOT NULL DEFAULT 1,
              `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
              PRIMARY KEY (`id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        """;

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.execute(sql);

            // Kiểm tra nếu bảng trống thì chèn tài khoản mặc định MB Bank
            String countSql = "SELECT COUNT(*) FROM `bank_accounts`";
            try (ResultSet rs = stmt.executeQuery(countSql)) {
                if (rs.next() && rs.getInt(1) == 0) {
                    String insertDefault = """
                        INSERT INTO `bank_accounts` (`bank_code`, `bank_name`, `account_number`, `account_name`, `sepay_token`, `is_active`)
                        VALUES ('MB', 'MB Bank (Ngân hàng TMCP Quân Đội)', '40020720059999', 'MAI THANH CONG', '', 1)
                    """;
                    stmt.executeUpdate(insertDefault);
                }
            }
        } catch (Exception e) {
            System.err.println("Khởi tạo bảng bank_accounts: " + e.getMessage());
        }
    }

    public List<BankAccount> getAll() {
        List<BankAccount> list = new ArrayList<>();
        String sql = "SELECT * FROM `bank_accounts` ORDER BY `is_active` DESC, `id` DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                BankAccount acc = new BankAccount();
                acc.setId(rs.getInt("id"));
                acc.setBankCode(rs.getString("bank_code"));
                acc.setBankName(rs.getString("bank_name"));
                acc.setAccountNumber(rs.getString("account_number"));
                acc.setAccountName(rs.getString("account_name"));
                acc.setSepayToken(rs.getString("sepay_token"));
                acc.setActive(rs.getInt("is_active") == 1);
                acc.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(acc);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public BankAccount getActive() {
        String sql = "SELECT * FROM `bank_accounts` WHERE `is_active` = 1 LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                BankAccount acc = new BankAccount();
                acc.setId(rs.getInt("id"));
                acc.setBankCode(rs.getString("bank_code"));
                acc.setBankName(rs.getString("bank_name"));
                acc.setAccountNumber(rs.getString("account_number"));
                acc.setAccountName(rs.getString("account_name"));
                acc.setSepayToken(rs.getString("sepay_token"));
                acc.setActive(true);
                acc.setCreatedAt(rs.getTimestamp("created_at"));
                return acc;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Fallback default
        return new BankAccount(1, "MB", "MB Bank (Ngân hàng TMCP Quân Đội)", "40020720059999", "MAI THANH CONG", "", true, new Timestamp(System.currentTimeMillis()));
    }

    public boolean updateSepayTokenForActive(String token) {
        String sql = "UPDATE `bank_accounts` SET `sepay_token` = ? WHERE `is_active` = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, token);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean saveOrUpdate(BankAccount acc) {
        String checkSql = "SELECT id FROM `bank_accounts` WHERE `account_number` = ?";
        try (Connection conn = DBConnection.getConnection()) {
            if (acc.isActive()) {
                try (Statement st = conn.createStatement()) {
                    st.executeUpdate("UPDATE `bank_accounts` SET `is_active` = 0");
                }
            }
            int existingId = -1;
            try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                checkPs.setString(1, acc.getAccountNumber());
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next()) existingId = rs.getInt("id");
                }
            }

            if (existingId > 0) {
                String updateSql = "UPDATE `bank_accounts` SET `bank_code` = ?, `bank_name` = ?, `account_name` = ?, `sepay_token` = ?, `is_active` = ? WHERE `id` = ?";
                try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                    ps.setString(1, acc.getBankCode());
                    ps.setString(2, acc.getBankName());
                    ps.setString(3, acc.getAccountName());
                    ps.setString(4, acc.getSepayToken() != null ? acc.getSepayToken() : "");
                    ps.setInt(5, acc.isActive() ? 1 : 0);
                    ps.setInt(6, existingId);
                    return ps.executeUpdate() > 0;
                }
            } else {
                return add(acc);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean add(BankAccount acc) {
        String sql = """
            INSERT INTO `bank_accounts` (`bank_code`, `bank_name`, `account_number`, `account_name`, `sepay_token`, `is_active`)
            VALUES (?, ?, ?, ?, ?, ?)
        """;

        try (Connection conn = DBConnection.getConnection()) {
            if (acc.isActive()) {
                // Đặt tất cả tài khoản khác về không kích hoạt
                try (Statement st = conn.createStatement()) {
                    st.executeUpdate("UPDATE `bank_accounts` SET `is_active` = 0");
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, acc.getBankCode());
                ps.setString(2, acc.getBankName());
                ps.setString(3, acc.getAccountNumber());
                ps.setString(4, acc.getAccountName());
                ps.setString(5, acc.getSepayToken() != null ? acc.getSepayToken() : "");
                ps.setInt(6, acc.isActive() ? 1 : 0);

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) {
                            acc.setId(rs.getInt(1));
                        }
                    }
                    return true;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(BankAccount acc) {
        String sql = """
            UPDATE `bank_accounts`
            SET `bank_code` = ?, `bank_name` = ?, `account_number` = ?, `account_name` = ?, `sepay_token` = ?
            WHERE `id` = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, acc.getBankCode());
            ps.setString(2, acc.getBankName());
            ps.setString(3, acc.getAccountNumber());
            ps.setString(4, acc.getAccountName());
            ps.setString(5, acc.getSepayToken() != null ? acc.getSepayToken() : "");
            ps.setInt(6, acc.getId());

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean setActive(int id) {
        try (Connection conn = DBConnection.getConnection()) {
            try (Statement st = conn.createStatement()) {
                st.executeUpdate("UPDATE `bank_accounts` SET `is_active` = 0");
            }
            try (PreparedStatement ps = conn.prepareStatement("UPDATE `bank_accounts` SET `is_active` = 1 WHERE `id` = ?")) {
                ps.setInt(1, id);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM `bank_accounts` WHERE `id` = ? AND `is_active` = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
