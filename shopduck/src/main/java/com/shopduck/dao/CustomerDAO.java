package com.shopduck.dao;

import com.shopduck.model.Customer;
import com.shopduck.config.DBConnection;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.List;

public class CustomerDAO {

    static {
        ensureWalletColumnsExist();
    }

    private static void ensureWalletColumnsExist() {
        String[] ddl = {
            "ALTER TABLE customers ADD COLUMN wallet_balance DECIMAL(14,2) NOT NULL DEFAULT 0.00",
            "ALTER TABLE customers MODIFY COLUMN wallet_balance DECIMAL(14,2) NOT NULL DEFAULT 0.00",
            "ALTER TABLE customers ADD COLUMN linked_wallet_type VARCHAR(50) NULL",
            "ALTER TABLE customers ADD COLUMN linked_wallet_phone VARCHAR(50) NULL",
            "ALTER TABLE customers ADD COLUMN linked_wallet_name VARCHAR(100) NULL",
            """
            CREATE TABLE IF NOT EXISTS wallet_transactions (
                id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
                customer_id INT NOT NULL,
                entry_type VARCHAR(20) NOT NULL,
                tx_category VARCHAR(30) NOT NULL,
                amount DECIMAL(14,2) NOT NULL,
                balance_before DECIMAL(14,2) NOT NULL,
                balance_after DECIMAL(14,2) NOT NULL,
                reference_id VARCHAR(128) NOT NULL,
                order_code VARCHAR(50) DEFAULT NULL,
                description VARCHAR(255) DEFAULT NULL,
                created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY uk_wallet_tx_ref (reference_id),
                KEY idx_wallet_tx_customer (customer_id),
                KEY idx_wallet_tx_order (order_code)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
            """
        };
        try (Connection conn = DBConnection.getConnection(); Statement stmt = conn.createStatement()) {
            for (String sql : ddl) {
                try {
                    stmt.executeUpdate(sql);
                } catch (SQLException ignored) {
                }
            }
        } catch (Exception ignored) {
        }
    }

    public double getWalletBalance(int customerId) {
        if (customerId <= 0) {
            return 0.0;
        }
        String sql = "SELECT wallet_balance FROM customers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal bal = rs.getBigDecimal("wallet_balance");
                    return bal != null ? bal.doubleValue() : 0.0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * Trừ tiền ví nguyên tử khi thanh toán đơn hàng (ghi sổ kép DEBIT vào wallet_transactions).
     * Trả về số dư mới (>= 0) nếu thành công, hoặc -1 nếu không đủ số dư / lỗi.
     */
    public double debitWalletForOrder(int customerId, BigDecimal orderAmount, String orderCode) {
        if (customerId <= 0 || orderAmount == null || orderCode == null || orderCode.isBlank()) {
            return -1.0;
        }
        BigDecimal normalizedAmount = orderAmount.setScale(2, RoundingMode.HALF_UP);
        if (normalizedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return -1.0;
        }
        String cleanOrderCode = orderCode.trim().toUpperCase();
        String refId = "ORDER_PAY:" + cleanOrderCode;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            BigDecimal currentBalance;
            String lockSql = "SELECT wallet_balance FROM customers WHERE id = ? FOR UPDATE";
            try (PreparedStatement psLock = conn.prepareStatement(lockSql)) {
                psLock.setInt(1, customerId);
                try (ResultSet rs = psLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return -1.0;
                    }
                    BigDecimal dbBal = rs.getBigDecimal("wallet_balance");
                    currentBalance = dbBal != null ? dbBal.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
                }
            }

            if (currentBalance.compareTo(normalizedAmount) < 0) {
                conn.rollback();
                return -1.0;
            }

            BigDecimal newBalance = currentBalance.subtract(normalizedAmount);

            String insertLedgerSql = """
                INSERT INTO wallet_transactions
                (customer_id, entry_type, tx_category, amount, balance_before, balance_after, reference_id, order_code, description)
                VALUES (?, 'DEBIT', 'ORDER_PAYMENT', ?, ?, ?, ?, ?, ?)
            """;
            try (PreparedStatement psLedger = conn.prepareStatement(insertLedgerSql)) {
                psLedger.setInt(1, customerId);
                psLedger.setBigDecimal(2, normalizedAmount);
                psLedger.setBigDecimal(3, currentBalance);
                psLedger.setBigDecimal(4, newBalance);
                psLedger.setString(5, refId);
                psLedger.setString(6, cleanOrderCode);
                psLedger.setString(7, "Thanh toán đơn hàng #" + cleanOrderCode);
                psLedger.executeUpdate();
            } catch (SQLIntegrityConstraintViolationException dupEx) {
                conn.rollback();
                return -1.0;
            }

            String updateBalSql = "UPDATE customers SET wallet_balance = ? WHERE id = ?";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateBalSql)) {
                psUpdate.setBigDecimal(1, newBalance);
                psUpdate.setInt(2, customerId);
                psUpdate.executeUpdate();
            }

            conn.commit();
            return newBalance.doubleValue();
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            e.printStackTrace();
            return -1.0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    /**
     * Kiểm tra xem đơn hàng có thực sự đã trừ tiền từ ví nội bộ (có bút toán DEBIT ORDER_PAYMENT) hay không.
     */
    public boolean hasWalletPaymentForOrder(int customerId, String orderCode) {
        if (customerId <= 0 || orderCode == null || orderCode.isBlank()) {
            return false;
        }
        String sql = "SELECT id FROM wallet_transactions WHERE customer_id = ? AND reference_id = ? AND entry_type = 'DEBIT' LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ps.setString(2, "ORDER_PAY:" + orderCode.trim().toUpperCase());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Hoàn tiền đơn hàng vào ví một cách nguyên tử & idempotent (chỉ cho đơn đã có bút toán DEBIT trong wallet_transactions).
     * Trả về số dư mới nếu hoàn thành công, hoặc -1 nếu đơn chưa từng trừ ví hoặc đã hoàn trước đó.
     */
    public double refundOrderToWallet(int customerId, String orderCode) {
        if (customerId <= 0 || orderCode == null || orderCode.isBlank()) {
            return -1.0;
        }
        String cleanOrderCode = orderCode.trim().toUpperCase();
        String debitRef = "ORDER_PAY:" + cleanOrderCode;
        String refundRef = "ORDER_REFUND:" + cleanOrderCode;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            BigDecimal currentBalance;
            String lockSql = "SELECT wallet_balance FROM customers WHERE id = ? FOR UPDATE";
            try (PreparedStatement psLock = conn.prepareStatement(lockSql)) {
                psLock.setInt(1, customerId);
                try (ResultSet rs = psLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return -1.0;
                    }
                    BigDecimal dbBal = rs.getBigDecimal("wallet_balance");
                    currentBalance = dbBal != null ? dbBal.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
                }
            }

            // Bắt buộc phải có bút toán DEBIT gốc của đúng đơn hàng này, lấy đúng số tiền đã trừ
            BigDecimal paidAmount;
            String checkDebitSql = "SELECT amount FROM wallet_transactions WHERE customer_id = ? AND reference_id = ? AND entry_type = 'DEBIT'";
            try (PreparedStatement psDebit = conn.prepareStatement(checkDebitSql)) {
                psDebit.setInt(1, customerId);
                psDebit.setString(2, debitRef);
                try (ResultSet rs = psDebit.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return -1.0;
                    }
                    paidAmount = rs.getBigDecimal("amount").setScale(2, RoundingMode.HALF_UP);
                }
            }

            BigDecimal newBalance = currentBalance.add(paidAmount);

            String insertRefundSql = """
                INSERT INTO wallet_transactions
                (customer_id, entry_type, tx_category, amount, balance_before, balance_after, reference_id, order_code, description)
                VALUES (?, 'CREDIT', 'ORDER_REFUND', ?, ?, ?, ?, ?, ?)
            """;
            try (PreparedStatement psRefund = conn.prepareStatement(insertRefundSql)) {
                psRefund.setInt(1, customerId);
                psRefund.setBigDecimal(2, paidAmount);
                psRefund.setBigDecimal(3, currentBalance);
                psRefund.setBigDecimal(4, newBalance);
                psRefund.setString(5, refundRef);
                psRefund.setString(6, cleanOrderCode);
                psRefund.setString(7, "Hoàn tiền hủy đơn hàng #" + cleanOrderCode);
                psRefund.executeUpdate();
            } catch (SQLIntegrityConstraintViolationException dupEx) {
                conn.rollback();
                return currentBalance.doubleValue();
            }

            String updateBalSql = "UPDATE customers SET wallet_balance = ? WHERE id = ?";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateBalSql)) {
                psUpdate.setBigDecimal(1, newBalance);
                psUpdate.setInt(2, customerId);
                psUpdate.executeUpdate();
            }

            conn.commit();
            return newBalance.doubleValue();
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            e.printStackTrace();
            return -1.0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    /**
     * Ghi có vào ví CHỈ KHI có giao dịch nạp tiền đã xác thực từ cổng thanh toán bên thứ ba (gắn mã giao dịch duy nhất).
     */
    public double creditWalletFromVerifiedGateway(int customerId, BigDecimal amount, String gateway, String gatewayTxId, String description) {
        if (customerId <= 0 || amount == null || gateway == null || gateway.isBlank() || gatewayTxId == null || gatewayTxId.isBlank()) {
            return -1.0;
        }
        BigDecimal normalizedAmount = amount.setScale(2, RoundingMode.HALF_UP);
        if (normalizedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return -1.0;
        }
        String refId = "TOPUP:" + gateway.trim().toUpperCase() + ":" + gatewayTxId.trim();

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            BigDecimal currentBalance;
            String lockSql = "SELECT wallet_balance FROM customers WHERE id = ? FOR UPDATE";
            try (PreparedStatement psLock = conn.prepareStatement(lockSql)) {
                psLock.setInt(1, customerId);
                try (ResultSet rs = psLock.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return -1.0;
                    }
                    BigDecimal dbBal = rs.getBigDecimal("wallet_balance");
                    currentBalance = dbBal != null ? dbBal.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
                }
            }

            BigDecimal newBalance = currentBalance.add(normalizedAmount);

            String insertLedgerSql = """
                INSERT INTO wallet_transactions
                (customer_id, entry_type, tx_category, amount, balance_before, balance_after, reference_id, description)
                VALUES (?, 'CREDIT', 'GATEWAY_TOPUP', ?, ?, ?, ?, ?)
            """;
            try (PreparedStatement psLedger = conn.prepareStatement(insertLedgerSql)) {
                psLedger.setInt(1, customerId);
                psLedger.setBigDecimal(2, normalizedAmount);
                psLedger.setBigDecimal(3, currentBalance);
                psLedger.setBigDecimal(4, newBalance);
                psLedger.setString(5, refId);
                psLedger.setString(6, description != null ? description : ("Nạp ví qua " + gateway.trim().toUpperCase()));
                psLedger.executeUpdate();
            } catch (SQLIntegrityConstraintViolationException dupEx) {
                conn.rollback();
                return currentBalance.doubleValue();
            }

            String updateBalSql = "UPDATE customers SET wallet_balance = ? WHERE id = ?";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateBalSql)) {
                psUpdate.setBigDecimal(1, newBalance);
                psUpdate.setInt(2, customerId);
                psUpdate.executeUpdate();
            }

            conn.commit();
            return newBalance.doubleValue();
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            e.printStackTrace();
            return -1.0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    public boolean saveLinkedWallet(int customerId, String walletType, String phone, String name) {
        String sql = "UPDATE customers SET linked_wallet_type = ?, linked_wallet_phone = ?, linked_wallet_name = ?, wallet_balance = COALESCE(wallet_balance, 0.00) WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, walletType);
            ps.setString(2, phone);
            ps.setString(3, name);
            ps.setInt(4, customerId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean unlinkWallet(int customerId) {
        String sql = "UPDATE customers SET linked_wallet_type = NULL, linked_wallet_phone = NULL, linked_wallet_name = NULL WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public static class LinkedWalletInfo {
        public String type;
        public String phone;
        public String name;
        public double balance;

        public String getType() { return type; }
        public void setType(String type) { this.type = type; }

        public String getPhone() { return phone; }
        public void setPhone(String phone) { this.phone = phone; }

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public double getBalance() { return balance; }
        public void setBalance(double balance) { this.balance = balance; }
    }

    public LinkedWalletInfo getLinkedWalletInfo(int customerId) {
        String sql = "SELECT linked_wallet_type, linked_wallet_phone, linked_wallet_name, wallet_balance FROM customers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String type = rs.getString("linked_wallet_type");
                    if (type != null && !type.isBlank()) {
                        LinkedWalletInfo info = new LinkedWalletInfo();
                        info.type = type.trim().toLowerCase();
                        info.phone = rs.getString("linked_wallet_phone");
                        info.name = rs.getString("linked_wallet_name");
                        BigDecimal bal = rs.getBigDecimal("wallet_balance");
                        info.balance = bal != null ? bal.doubleValue() : 0.0;
                        return info;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // =================================================
    // LẤY TẤT CẢ KHÁCH HÀNG
    // =================================================
    public List<Customer> getAllCustomers() {

        List<Customer> list = new ArrayList<>();

        String sql = "SELECT * FROM customers ORDER BY id DESC";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery()
        ) {

            while (rs.next()) {

                list.add(mapRow(rs));
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return list;
    }


    // =================================================
    // LẤY KHÁCH HÀNG THEO ID
    // =================================================
    public Customer getCustomerById(int id) {

        Customer customer = null;

        String sql = "SELECT * FROM customers WHERE id = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                customer = mapRow(rs);
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return customer;
    }


    // =================================================
    // LẤY KHÁCH HÀNG THEO EMAIL
    // =================================================
    public Customer getCustomerByEmail(String email) {

        if (email == null || email.trim().isEmpty()) {
            return null;
        }

        Customer customer = null;
        String sql = "SELECT * FROM customers WHERE email = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, email.trim());

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                customer = mapRow(rs);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return customer;
    }


    // =================================================
    // TẠO HOẶC LẤY ID KHÁCH HÀNG VÃNG LAI ĐẶT HÀNG
    // =================================================
    public int createGuestCustomer(String fullName, String email, String phone, String address) {

        Customer existing = getCustomerByEmail(email);
        if (existing != null) {
            return existing.getId();
        }

        String username = generateUsername(email);
        String randomSecret = java.util.UUID.randomUUID().toString();
        String sql = """
            INSERT INTO customers
            (full_name, username, email, phone, password, address, status, created_at)
            VALUES (?, ?, ?, ?, ?, ?, 'active', NOW())
        """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)
        ) {

            ps.setString(1, (fullName != null && !fullName.trim().isEmpty()) ? fullName.trim() : "Khách vãng lai");
            ps.setString(2, username);
            ps.setString(3, email != null ? email.trim() : "");
            ps.setString(4, phone != null ? phone.trim() : "");
            ps.setString(5, com.shopduck.util.PasswordUtil.hashPassword(randomSecret));
            ps.setString(6, address != null ? address.trim() : "");

            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 1;
    }


    // =================================================
    // TÌM KIẾM KHÁCH HÀNG
    // =================================================
    public List<Customer> searchCustomers(String keyword) {

        List<Customer> list = new ArrayList<>();

        String sql = """
            SELECT *
            FROM customers
            WHERE full_name LIKE ?
               OR email LIKE ?
               OR phone LIKE ?
               OR username LIKE ?
            ORDER BY id DESC
        """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            String search = "%" + keyword + "%";

            ps.setString(1, search);
            ps.setString(2, search);
            ps.setString(3, search);
            ps.setString(4, search);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return list;
    }


    // =================================================
    // THÊM KHÁCH HÀNG
    // Dùng chung cho:
    //  - Đăng ký công khai: customer.getUsername() đã có sẵn (người dùng tự nhập)
    //  - Admin thêm tay: customer.getUsername() rỗng/null -> tự sinh từ email
    // =================================================
    public boolean addCustomer(Customer customer) {

        String username = customer.getUsername();

        if (username == null || username.trim().isEmpty()) {
            username = generateUsername(customer.getEmail());
        }

        String sql = """
            INSERT INTO customers
            (full_name, username, email, phone, password, address, status, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
        """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, customer.getFullName());
            ps.setString(2, username);
            ps.setString(3, customer.getEmail());
            ps.setString(4, customer.getPhone());
            ps.setString(5, com.shopduck.util.PasswordUtil.hashPassword(customer.getPassword()));
            ps.setString(6, customer.getAddress());
            ps.setString(7, customer.getStatus());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {

            e.printStackTrace();
        }

        return false;
    }


    // =================================================
    // SỬA KHÁCH HÀNG
    // =================================================
    public boolean updateCustomer(Customer customer) {

        boolean hasPassword = customer.getPassword() != null && !customer.getPassword().trim().isEmpty();
        String sql;
        if (hasPassword) {
            sql = """
                UPDATE customers
                SET full_name = ?,
                    email = ?,
                    phone = ?,
                    password = ?,
                    address = ?,
                    status = ?
                WHERE id = ?
            """;
        } else {
            sql = """
                UPDATE customers
                SET full_name = ?,
                    email = ?,
                    phone = ?,
                    address = ?,
                    status = ?
                WHERE id = ?
            """;
        }

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            int idx = 1;
            ps.setString(idx++, customer.getFullName());
            ps.setString(idx++, customer.getEmail());
            ps.setString(idx++, customer.getPhone());
            if (hasPassword) {
                ps.setString(idx++, com.shopduck.util.PasswordUtil.hashPassword(customer.getPassword().trim()));
            }
            ps.setString(idx++, customer.getAddress());
            ps.setString(idx++, customer.getStatus());
            ps.setInt(idx, customer.getId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {

            e.printStackTrace();
        }

        return false;
    }

    // =================================================
    // CẬP NHẬT THÔNG TIN GIAO HÀNG / ĐẶT HÀNG CỦA KHÁCH HÀNG
    // =================================================
    public boolean updateCustomerShippingInfo(int id, String fullName, String phone, String address) {
        String sql = """
            UPDATE customers
            SET full_name = COALESCE(NULLIF(?, ''), full_name),
                phone = COALESCE(NULLIF(?, ''), phone),
                address = COALESCE(NULLIF(?, ''), address)
            WHERE id = ?
        """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, fullName != null ? fullName.trim() : "");
            ps.setString(2, phone != null ? phone.trim() : "");
            ps.setString(3, address != null ? address.trim() : "");
            ps.setInt(4, id);

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }


    // =================================================
    // XÓA KHÁCH HÀNG
    // =================================================
    public boolean deleteCustomer(int id) {

        String sql = "DELETE FROM customers WHERE id = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, id);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {

            // Nếu vướng khóa ngoại (khách hàng đã có đơn hàng),
            // lỗi sẽ hiện ở đây trong console/log server.
            e.printStackTrace();
        }

        return false;
    }


    // =================================================
    // ĐĂNG NHẬP (dùng cho luồng đăng ký/đăng nhập công khai)
    // =================================================
    public Customer login(String emailOrUsername, String password) {

        String sql = "SELECT * FROM customers WHERE (email = ? OR username = ?) AND status = 'active'";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            String input = emailOrUsername != null ? emailOrUsername.trim() : "";
            ps.setString(1, input);
            ps.setString(2, input);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                Customer customer = mapRow(rs);
                String dbPassword = customer.getPassword();
                if (com.shopduck.util.PasswordUtil.checkPassword(password, dbPassword)) {
                    // Tự động nâng cấp sang PBKDF2 600k vòng nếu mật khẩu cũ dùng số vòng thấp hơn
                    if (com.shopduck.util.PasswordUtil.needsRehash(dbPassword)) {
                        updatePasswordById(customer.getId(), password);
                    }
                    return customer;
                }
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return null;
    }


    // =================================================
    // ĐẾM TỔNG KHÁCH HÀNG
    // =================================================
    public int countCustomers() {

        String sql = "SELECT COUNT(*) FROM customers";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery()
        ) {

            if (rs.next()) {

                return rs.getInt(1);
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }


    // =================================================
    // ĐẾM THEO TRẠNG THÁI (active / locked)
    // =================================================
    public int countCustomersByStatus(String status) {

        String sql = "SELECT COUNT(*) FROM customers WHERE status = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, status);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }


    // =================================================
    // ĐẾM KHÁCH HÀNG MỚI (N ngày gần nhất)
    // =================================================
    public int countNewCustomers(int days) {

        String sql = "SELECT COUNT(*) FROM customers WHERE created_at >= (NOW() - INTERVAL ? DAY)";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, days);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return 0;
    }


    // =================================================
    // ĐẾM SỐ ĐƠN HÀNG CỦA 1 KHÁCH HÀNG
    // =================================================
    public int countOrdersByCustomerId(int customerId) {

        String sql = "SELECT COUNT(*) FROM orders WHERE customer_id = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, customerId);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {

            // Nếu bảng orders chưa có hoặc tên cột khác,
            // lỗi sẽ hiện ở đây — Đơn hàng vẫn hiển thị 0 an toàn.
            e.printStackTrace();
        }

        return 0;
    }


    // =================================================
    // KIỂM TRA EMAIL ĐÃ TỒN TẠI
    // =================================================
    public boolean emailExists(String email) {

        String sql = "SELECT id FROM customers WHERE email = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, email);

            ResultSet rs = ps.executeQuery();

            return rs.next();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return false;
    }


    // =================================================
    // KIỂM TRA USERNAME ĐÃ TỒN TẠI
    // =================================================
    public boolean usernameExists(String username) {

        String sql = "SELECT id FROM customers WHERE username = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setString(1, username);

            ResultSet rs = ps.executeQuery();

            return rs.next();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return false;
    }


    // =================================================
    // TỰ SINH USERNAME TỪ EMAIL
    // (dùng khi admin thêm khách hàng thủ công, không nhập username)
    // =================================================
    private String generateUsername(String email) {

        String base;

        if (email != null && email.contains("@")) {
            base = email.substring(0, email.indexOf("@"));
        } else {
            base = "user";
        }

        base = base.replaceAll("[^a-zA-Z0-9_]", "");

        if (base.isEmpty()) {
            base = "user";
        }

        String username = base;
        int suffix = 1;

        while (usernameExists(username)) {
            username = base + suffix;
            suffix++;
        }

        return username;
    }


    // =================================================
    // TÌM KHÁCH HÀNG THEO EMAIL HOẶC USERNAME
    // =================================================
    public Customer getCustomerByUsernameOrEmail(String identifier) {
        if (identifier == null || identifier.trim().isEmpty()) {
            return null;
        }

        String sql = "SELECT * FROM customers WHERE (email = ? OR username = ?) LIMIT 1";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            String val = identifier.trim();
            ps.setString(1, val);
            ps.setString(2, val);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }

    // =================================================
    // CẬP NHẬT MẬT KHẨU MỚI THEO ID (ĐÃ XÁC ĐỊNH ĐÚNG 1 TÀI KHOẢN)
    // =================================================
    public boolean updatePasswordById(int customerId, String newPassword) {
        if (customerId <= 0 || newPassword == null || newPassword.isEmpty()) {
            return false;
        }

        String sql = "UPDATE customers SET password = ? WHERE id = ?";

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setString(1, com.shopduck.util.PasswordUtil.hashPassword(newPassword));
            ps.setInt(2, customerId);

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // =================================================
    // MAP 1 DÒNG ResultSet -> Customer
    // =================================================
    private Customer mapRow(ResultSet rs) throws Exception {

        Customer customer = new Customer();

        customer.setId(rs.getInt("id"));
        customer.setFullName(rs.getString("full_name"));
        customer.setUsername(rs.getString("username"));
        customer.setEmail(rs.getString("email"));
        customer.setPhone(rs.getString("phone"));
        customer.setPassword(rs.getString("password"));
        customer.setAddress(rs.getString("address"));
        customer.setStatus(rs.getString("status"));
        customer.setCreatedAt(rs.getTimestamp("created_at"));
        customer.setOrdersCount(countOrdersByCustomerId(customer.getId()));

        return customer;
    }
}