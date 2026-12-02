package com.shopduck.service;

import com.shopduck.dao.CustomerDAO;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

/**
 * Service quản lý nghiệp vụ Ví nội bộ và Sổ cái giao dịch (wallet_transactions).
 */
public class WalletService {

    private final CustomerDAO customerDAO = new CustomerDAO();

    public static class InsufficientFundsException extends Exception {
        private final BigDecimal availableBalance;
        private final BigDecimal requiredAmount;

        public InsufficientFundsException(BigDecimal availableBalance, BigDecimal requiredAmount) {
            super("Số dư ví không đủ để thanh toán.");
            this.availableBalance = availableBalance;
            this.requiredAmount = requiredAmount;
        }

        public BigDecimal getAvailableBalance() {
            return availableBalance;
        }

        public BigDecimal getRequiredAmount() {
            return requiredAmount;
        }
    }

    /**
     * Trừ tiền ví nguyên tử BÊN TRONG một JDBC transaction đang mở (cùng transaction tạo đơn hàng).
     * Trả về số dư mới sau khi trừ.
     */
    public BigDecimal debitInTransaction(Connection conn, int customerId, BigDecimal orderAmount, String orderCode)
            throws SQLException, InsufficientFundsException {
        if (conn == null || customerId <= 0 || orderAmount == null || orderCode == null || orderCode.isBlank()) {
            throw new IllegalArgumentException("Tham số trừ ví không hợp lệ.");
        }
        BigDecimal normalizedAmount = orderAmount.setScale(2, RoundingMode.HALF_UP);
        if (normalizedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Số tiền trừ ví phải lớn hơn 0.");
        }

        String cleanOrderCode = orderCode.trim().toUpperCase();
        String refId = "ORDER_PAY:" + cleanOrderCode;

        BigDecimal currentBalance;
        String lockSql = "SELECT wallet_balance FROM customers WHERE id = ? FOR UPDATE";
        try (PreparedStatement psLock = conn.prepareStatement(lockSql)) {
            psLock.setInt(1, customerId);
            try (ResultSet rs = psLock.executeQuery()) {
                if (!rs.next()) {
                    throw new SQLException("Không tìm thấy tài khoản khách hàng.");
                }
                BigDecimal dbBal = rs.getBigDecimal("wallet_balance");
                currentBalance = dbBal != null
                        ? dbBal.setScale(2, RoundingMode.HALF_UP)
                        : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
            }
        }

        if (currentBalance.compareTo(normalizedAmount) < 0) {
            throw new InsufficientFundsException(currentBalance, normalizedAmount);
        }

        String updateBalSql = "UPDATE customers SET wallet_balance = wallet_balance - ? WHERE id = ? AND wallet_balance >= ?";
        int updated;
        try (PreparedStatement psUpdate = conn.prepareStatement(updateBalSql)) {
            psUpdate.setBigDecimal(1, normalizedAmount);
            psUpdate.setInt(2, customerId);
            psUpdate.setBigDecimal(3, normalizedAmount);
            updated = psUpdate.executeUpdate();
        }
        if (updated <= 0) {
            throw new InsufficientFundsException(currentBalance, normalizedAmount);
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
            throw new SQLException("Giao dịch thanh toán đơn hàng đã tồn tại.", dupEx);
        }

        return newBalance;
    }

    public boolean hasWalletPaymentForOrder(int customerId, String orderCode) {
        return customerDAO.hasWalletPaymentForOrder(customerId, orderCode);
    }

    public double refundOrderToWallet(int customerId, String orderCode) {
        return customerDAO.refundOrderToWallet(customerId, orderCode);
    }

    public double getWalletBalance(int customerId) {
        return customerDAO.getWalletBalance(customerId);
    }
}
