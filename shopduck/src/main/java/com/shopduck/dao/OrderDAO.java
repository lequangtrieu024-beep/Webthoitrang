package com.shopduck.dao;

import com.shopduck.model.Order;
import com.shopduck.model.OrderDetail;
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

public class OrderDAO {

    static {
        ensureReturnColumnsExist();
    }

    private static void ensureReturnColumnsExist() {
        String[] cols = {
                "ALTER TABLE orders ADD COLUMN return_bank VARCHAR(100) NULL",
                "ALTER TABLE orders ADD COLUMN return_account_number VARCHAR(50) NULL",
                "ALTER TABLE orders ADD COLUMN return_account_name VARCHAR(100) NULL",
                "ALTER TABLE orders ADD COLUMN return_reason VARCHAR(255) NULL",
                "ALTER TABLE orders ADD COLUMN coupon_code VARCHAR(50) NULL",
                "ALTER TABLE orders ADD COLUMN discount_amount DECIMAL(12,2) DEFAULT 0",
                "ALTER TABLE order_details ADD COLUMN size VARCHAR(20) DEFAULT 'M'",
                "ALTER TABLE order_details ADD COLUMN color VARCHAR(50) DEFAULT 'Mặc định'",
                """
                CREATE TABLE IF NOT EXISTS used_bank_transactions (
                    tx_id VARCHAR(128) NOT NULL PRIMARY KEY,
                    order_code VARCHAR(50) NOT NULL,
                    amount DECIMAL(14,2) NOT NULL,
                    gateway VARCHAR(30) NOT NULL,
                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                    KEY idx_used_tx_order_code (order_code)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
                """
        };
        try (Connection conn = DBConnection.getConnection(); Statement stmt = conn.createStatement()) {
            for (String sql : cols) {
                try {
                    stmt.executeUpdate(sql);
                } catch (SQLException ignored) {
                }
            }
        } catch (Exception ignored) {
        }
    }

    // LẤY TẤT CẢ ĐƠN HÀNG
    public List<Order> getAllOrders() {

        List<Order> list = new ArrayList<>();

        String sql = """
                    SELECT o.id,
                           o.code,
                           o.customer_id,
                           c.full_name AS customer_name,
                           c.email AS customer_email,
                           c.phone AS customer_phone,
                           o.total_amount,
                           o.status,
                           o.payment_method,
                           o.shipping_address,
                           o.return_bank,
                           o.return_account_number,
                           o.return_account_name,
                           o.return_reason,
                           o.coupon_code,
                           o.discount_amount,
                           o.created_at
                    FROM orders o
                    LEFT JOIN customers c
                        ON o.customer_id = c.id
                    ORDER BY o.created_at DESC
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Order order = new Order();

                order.setId(rs.getInt("id"));
                order.setCode(rs.getString("code"));
                order.setCustomerId(rs.getInt("customer_id"));

                order.setCustomerName(
                        rs.getString("customer_name"));

                order.setCustomerEmail(
                        rs.getString("customer_email"));

                order.setCustomerPhone(
                        rs.getString("customer_phone"));

                order.setTotalAmount(
                        rs.getBigDecimal("total_amount"));

                order.setStatus(
                        rs.getString("status"));

                order.setPaymentMethod(
                        rs.getString("payment_method"));

                order.setShippingAddress(
                        rs.getString("shipping_address"));

                order.setReturnBank(rs.getString("return_bank"));
                order.setReturnAccountNumber(rs.getString("return_account_number"));
                order.setReturnAccountName(rs.getString("return_account_name"));
                order.setReturnReason(rs.getString("return_reason"));

                try {
                    order.setCouponCode(rs.getString("coupon_code"));
                    order.setDiscountAmount(rs.getBigDecimal("discount_amount"));
                } catch (Exception ignored) {
                }

                order.setCreatedAt(
                        rs.getTimestamp("created_at"));

                list.add(order);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // TÌM ĐƠN HÀNG THEO ID
    public Order getOrderById(int id) {

        Order order = null;

        String sql = """
                    SELECT o.id,
                           o.code,
                           o.customer_id,
                           c.full_name AS customer_name,
                           c.email AS customer_email,
                           c.phone AS customer_phone,
                           o.total_amount,
                           o.status,
                           o.payment_method,
                           o.shipping_address,
                           o.return_bank,
                           o.return_account_number,
                           o.return_account_name,
                           o.return_reason,
                           o.coupon_code,
                           o.discount_amount,
                           o.created_at
                    FROM orders o
                    LEFT JOIN customers c
                        ON o.customer_id = c.id
                    WHERE o.id = ?
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                order = new Order();

                order.setId(rs.getInt("id"));
                order.setCode(rs.getString("code"));
                order.setCustomerId(rs.getInt("customer_id"));
                order.setCustomerName(rs.getString("customer_name"));
                order.setCustomerEmail(rs.getString("customer_email"));
                order.setCustomerPhone(rs.getString("customer_phone"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setReturnBank(rs.getString("return_bank"));
                order.setReturnAccountNumber(rs.getString("return_account_number"));
                order.setReturnAccountName(rs.getString("return_account_name"));
                order.setReturnReason(rs.getString("return_reason"));
                try {
                    order.setCouponCode(rs.getString("coupon_code"));
                    order.setDiscountAmount(rs.getBigDecimal("discount_amount"));
                } catch (Exception ignored) {
                }
                order.setCreatedAt(rs.getTimestamp("created_at"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return order;
    }

    // ĐẾM TỔNG ĐƠN
    public int countOrders() {

        String sql = "SELECT COUNT(*) FROM orders";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ĐẾM ĐƠN THEO TRẠNG THÁI
    public int countByStatus(String status) {

        String sql = """
                    SELECT COUNT(*)
                    FROM orders
                    WHERE status = ?
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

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

    // CẬP NHẬT TRẠNG THÁI
    public boolean updateStatus(int id, String status) {
        if ("returned".equalsIgnoreCase(status)) {
            return confirmReturnReceived(id);
        }

        String sql = """
                    UPDATE orders
                    SET status = ?
                    WHERE id = ?
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, id);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // TÌM ĐƠN HÀNG THEO MÃ CODE
    public Order getOrderByCode(String code) {

        Order order = null;

        String sql = """
                    SELECT o.id,
                           o.code,
                           o.customer_id,
                           c.full_name AS customer_name,
                           c.email AS customer_email,
                           c.phone AS customer_phone,
                           o.total_amount,
                           o.status,
                           o.payment_method,
                           o.shipping_address,
                           o.return_bank,
                           o.return_account_number,
                           o.return_account_name,
                           o.return_reason,
                           o.coupon_code,
                           o.discount_amount,
                           o.created_at
                    FROM orders o
                    LEFT JOIN customers c
                        ON o.customer_id = c.id
                    WHERE o.code = ?
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, code);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                order = new Order();
                order.setId(rs.getInt("id"));
                order.setCode(rs.getString("code"));
                order.setCustomerId(rs.getInt("customer_id"));
                order.setCustomerName(rs.getString("customer_name"));
                order.setCustomerEmail(rs.getString("customer_email"));
                order.setCustomerPhone(rs.getString("customer_phone"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setReturnBank(rs.getString("return_bank"));
                order.setReturnAccountNumber(rs.getString("return_account_number"));
                order.setReturnAccountName(rs.getString("return_account_name"));
                order.setReturnReason(rs.getString("return_reason"));
                try {
                    order.setCouponCode(rs.getString("coupon_code"));
                    order.setDiscountAmount(rs.getBigDecimal("discount_amount"));
                } catch (Exception ignored) {
                }
                order.setCreatedAt(rs.getTimestamp("created_at"));

                OrderDetailDAO orderDetailDAO = new OrderDetailDAO();
                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                order.setOrderDetails(details);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return order;
    }

    // TẠO ĐƠN HÀNG MỚI VỚI TRANSACTION VÀ TRỪ TỒN KHO
    public int createOrder(Order order, List<OrderDetail> details) throws Exception {

        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Kiểm tra tồn kho và trừ số lượng sản phẩm
            String checkStockSql = "SELECT id, name, quantity FROM products WHERE id = ? FOR UPDATE";
            String updateStockSql = """
                        UPDATE products
                        SET quantity = quantity - ?,
                            status = CASE
                                WHEN (quantity - ?) <= 0 THEN 'out_of_stock'
                                WHEN (quantity - ?) <= 10 THEN 'low_stock'
                                ELSE 'active'
                            END
                        WHERE id = ?
                    """;

            for (OrderDetail d : details) {
                try (PreparedStatement psCheck = conn.prepareStatement(checkStockSql)) {
                    psCheck.setInt(1, d.getProductId());
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Sản phẩm ID " + d.getProductId() + " không tồn tại.");
                        }
                        int currentStock = rs.getInt("quantity");
                        String pName = rs.getString("name");
                        if (currentStock < d.getQuantity()) {
                            throw new SQLException("Sản phẩm \"" + pName + "\" không đủ số lượng trong kho (chỉ còn "
                                    + currentStock + ").");
                        }
                    }
                }

                try (PreparedStatement psUpdate = conn.prepareStatement(updateStockSql)) {
                    psUpdate.setInt(1, d.getQuantity());
                    psUpdate.setInt(2, d.getQuantity());
                    psUpdate.setInt(3, d.getQuantity());
                    psUpdate.setInt(4, d.getProductId());
                    psUpdate.executeUpdate();
                }
            }

            // 2. Chèn đơn hàng vào bảng orders
            String insertOrderSql = """
                        INSERT INTO orders (code, customer_id, total_amount, status, payment_method, shipping_address, coupon_code, discount_amount, created_at)
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
                    """;

            int orderId = 0;
            try (PreparedStatement psOrder = conn.prepareStatement(insertOrderSql,
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                psOrder.setString(1, order.getCode());
                psOrder.setInt(2, order.getCustomerId());
                psOrder.setBigDecimal(3, order.getTotalAmount());
                psOrder.setString(4, order.getStatus() != null ? order.getStatus() : "pending");
                psOrder.setString(5, order.getPaymentMethod());
                psOrder.setString(6, order.getShippingAddress());
                psOrder.setString(7, order.getCouponCode());
                psOrder.setBigDecimal(8,
                        order.getDiscountAmount() != null ? order.getDiscountAmount() : java.math.BigDecimal.ZERO);

                psOrder.executeUpdate();

                try (ResultSet rs = psOrder.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                        order.setId(orderId);
                    }
                }
            }

            if (orderId == 0) {
                throw new SQLException("Không lấy được mã ID đơn hàng sau khi thêm.");
            }

            // 3. Chèn các chi tiết đơn hàng
            String insertDetailSql = """
                        INSERT INTO order_details (order_id, product_id, quantity, size, color, price, subtotal)
                        VALUES (?, ?, ?, ?, ?, ?, ?)
                    """;

            try (PreparedStatement psDetail = conn.prepareStatement(insertDetailSql)) {
                for (OrderDetail d : details) {
                    psDetail.setInt(1, orderId);
                    psDetail.setInt(2, d.getProductId());
                    psDetail.setInt(3, d.getQuantity());
                    psDetail.setString(4, d.getSize() != null ? d.getSize() : "M");
                    psDetail.setString(5, d.getColor() != null ? d.getColor() : "Mặc định");
                    psDetail.setBigDecimal(6, d.getPrice());
                    psDetail.setBigDecimal(7, d.getSubtotal());
                    psDetail.addBatch();
                }
                psDetail.executeBatch();
            }

            conn.commit();
            return orderId;

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }

    // =========================================================
    // LẤY DANH SÁCH ĐƠN HÀNG CỦA KHÁCH HÀNG (KÈM CHI TIẾT SẢN PHẨM)
    // =========================================================
    public List<Order> getOrdersByCustomerId(int customerId) {
        List<Order> list = new ArrayList<>();
        String sql = """
                    SELECT o.id,
                           o.code,
                           o.customer_id,
                           c.full_name AS customer_name,
                           c.email AS customer_email,
                           c.phone AS customer_phone,
                           o.total_amount,
                           o.status,
                           o.payment_method,
                           o.shipping_address,
                           o.return_bank,
                           o.return_account_number,
                           o.return_account_name,
                           o.return_reason,
                           o.created_at
                    FROM orders o
                    LEFT JOIN customers c ON o.customer_id = c.id
                    WHERE o.customer_id = ?
                    ORDER BY o.created_at DESC
                """;

        OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setCode(rs.getString("code"));
                order.setCustomerId(rs.getInt("customer_id"));
                order.setCustomerName(rs.getString("customer_name"));
                order.setCustomerEmail(rs.getString("customer_email"));
                order.setCustomerPhone(rs.getString("customer_phone"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setReturnBank(rs.getString("return_bank"));
                order.setReturnAccountNumber(rs.getString("return_account_number"));
                order.setReturnAccountName(rs.getString("return_account_name"));
                order.setReturnReason(rs.getString("return_reason"));
                order.setCreatedAt(rs.getTimestamp("created_at"));

                // Nạp chi tiết sản phẩm cho từng đơn hàng
                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                order.setOrderDetails(details);

                list.add(order);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // =========================================================
    // LẤY DANH SÁCH ĐƠN HÀNG THEO SỐ ĐIỆN THOẠI (KÈM CHI TIẾT SẢN PHẨM)
    // =========================================================
    public List<Order> getOrdersByPhone(String phone) {
        List<Order> list = new ArrayList<>();
        if (phone == null || phone.isBlank())
            return list;
        String cleanPhone = phone.replaceAll("[^0-9]", "");
        if (cleanPhone.length() < 9)
            return list;

        String sql = """
                    SELECT o.id,
                           o.code,
                           o.customer_id,
                           c.full_name AS customer_name,
                           c.email AS customer_email,
                           c.phone AS customer_phone,
                           o.total_amount,
                           o.status,
                           o.payment_method,
                           o.shipping_address,
                           o.return_bank,
                           o.return_account_number,
                           o.return_account_name,
                           o.return_reason,
                           o.created_at
                    FROM orders o
                    LEFT JOIN customers c ON o.customer_id = c.id
                    WHERE REPLACE(REPLACE(c.phone, ' ', ''), '-', '') LIKE ?
                       OR o.shipping_address LIKE ?
                    ORDER BY o.created_at DESC
                    LIMIT 5
                """;

        OrderDetailDAO orderDetailDAO = new OrderDetailDAO();

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + cleanPhone + "%");
            ps.setString(2, "%" + cleanPhone + "%");
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setCode(rs.getString("code"));
                order.setCustomerId(rs.getInt("customer_id"));
                order.setCustomerName(rs.getString("customer_name"));
                order.setCustomerEmail(rs.getString("customer_email"));
                order.setCustomerPhone(rs.getString("customer_phone"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setReturnBank(rs.getString("return_bank"));
                order.setReturnAccountNumber(rs.getString("return_account_number"));
                order.setReturnAccountName(rs.getString("return_account_name"));
                order.setReturnReason(rs.getString("return_reason"));
                order.setCreatedAt(rs.getTimestamp("created_at"));

                List<OrderDetail> details = orderDetailDAO.getByOrderId(order.getId());
                order.setOrderDetails(details);

                list.add(order);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // =========================================================
    // HỦY ĐƠN HÀNG (CHỈ KHI TRẠNG THÁI LÀ 'pending') VÀ HOÀN TỒN KHO
    // =========================================================
    public boolean cancelOrder(int orderId, int customerId) {
        return cancelOrder(orderId, customerId, null);
    }

    public boolean cancelOrder(int orderId, int customerId, String reason) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Kiểm tra trạng thái đơn hàng hiện tại
            String checkSql = "SELECT status FROM orders WHERE id = ? AND customer_id = ? FOR UPDATE";
            try (PreparedStatement psCheck = conn.prepareStatement(checkSql)) {
                psCheck.setInt(1, orderId);
                psCheck.setInt(2, customerId);
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    String currentStatus = rs.getString("status");
                    // Chỉ cho phép hủy khi chưa vận chuyển: 'pending' (Chờ xác nhận) hoặc
                    // 'processing' (Chờ lấy hàng / chuẩn bị hàng)
                    if (!"pending".equalsIgnoreCase(currentStatus) && !"processing".equalsIgnoreCase(currentStatus)) {
                        conn.rollback();
                        return false;
                    }
                }
            }

            // 2. Lấy danh sách sản phẩm trong order_details để hoàn trả tồn kho
            String getItemsSql = "SELECT product_id, quantity FROM order_details WHERE order_id = ?";
            String restoreStockSql = """
                        UPDATE products
                        SET quantity = quantity + ?,
                            status = CASE
                                WHEN (quantity + ?) > 10 THEN 'active'
                                ELSE status
                            END
                        WHERE id = ?
                    """;

            try (PreparedStatement psItems = conn.prepareStatement(getItemsSql);
                    PreparedStatement psRestore = conn.prepareStatement(restoreStockSql)) {
                psItems.setInt(1, orderId);
                try (ResultSet rsItems = psItems.executeQuery()) {
                    while (rsItems.next()) {
                        int pId = rsItems.getInt("product_id");
                        int qty = rsItems.getInt("quantity");
                        psRestore.setInt(1, qty);
                        psRestore.setInt(2, qty);
                        psRestore.setInt(3, pId);
                        psRestore.addBatch();
                    }
                }
                psRestore.executeBatch();
            }

            // 3. Cập nhật trạng thái đơn thành 'cancelled' (cho cả pending và processing)
            // kèm lý do hủy
            String updateOrderSql = "UPDATE orders SET status = 'cancelled', return_reason = COALESCE(?, return_reason) WHERE id = ? AND (status = 'pending' OR status = 'processing')";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateOrderSql)) {
                psUpdate.setString(1, reason);
                psUpdate.setInt(2, orderId);
                int rows = psUpdate.executeUpdate();
                if (rows > 0) {
                    conn.commit();
                    return true;
                } else {
                    conn.rollback();
                    return false;
                }
            }

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }

    // =========================================================
    // YÊU CẦU HOÀN ĐƠN HÀNG (CHỈ KHI TRẠNG THÁI LÀ 'completed')
    // Chuyển sang trạng thái 'returning' (Chờ đơn hoàn về)
    // =========================================================
    public boolean returnOrder(int orderId, int customerId, String reason) {
        return returnOrder(orderId, customerId, reason, null, null, null);
    }

    public boolean returnOrder(int orderId, int customerId, String reason, String bankName, String accountNumber,
            String accountName) {
        String sql = """
                    UPDATE orders
                    SET status = 'returning',
                        return_reason = ?,
                        return_bank = ?,
                        return_account_number = ?,
                        return_account_name = ?
                    WHERE id = ? AND customer_id = ? AND status = 'completed'
                """;
        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, reason);
            ps.setString(2, bankName);
            ps.setString(3, accountNumber);
            ps.setString(4, accountName);
            ps.setInt(5, orderId);
            ps.setInt(6, customerId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================
    // XÁC NHẬN ĐÃ HOÀN VỀ KHO (CHUYỂN SANG 'returned' VÀ HOÀN TỒN KHO)
    // =========================================================
    public boolean confirmReturnReceived(int orderId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String updateOrderSql = "UPDATE orders SET status = 'returned' WHERE id = ?";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateOrderSql)) {
                psUpdate.setInt(1, orderId);
                int rows = psUpdate.executeUpdate();
                if (rows <= 0) {
                    conn.rollback();
                    return false;
                }
            }

            // Hoàn trả tồn kho
            String getItemsSql = "SELECT product_id, quantity FROM order_details WHERE order_id = ?";
            String restoreStockSql = """
                        UPDATE products
                        SET quantity = quantity + ?,
                            status = CASE
                                WHEN (quantity + ?) > 10 THEN 'active'
                                ELSE status
                            END
                        WHERE id = ?
                    """;

            try (PreparedStatement psItems = conn.prepareStatement(getItemsSql);
                    PreparedStatement psRestore = conn.prepareStatement(restoreStockSql)) {
                psItems.setInt(1, orderId);
                try (ResultSet rsItems = psItems.executeQuery()) {
                    while (rsItems.next()) {
                        int pId = rsItems.getInt("product_id");
                        int qty = rsItems.getInt("quantity");
                        psRestore.setInt(1, qty);
                        psRestore.setInt(2, qty);
                        psRestore.setInt(3, pId);
                        psRestore.addBatch();
                    }
                }
                psRestore.executeBatch();
            }

            conn.commit();
            return true;
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }

    // =========================================================
    // ĐỔI THÔNG TIN GIAO HÀNG & PHƯƠNG THỨC THANH TOÁN (CHỈ KHI 'pending')
    // =========================================================
    public boolean updateOrderShippingAndPayment(int orderId, int customerId, String shippingAddress,
            String paymentMethod, String receiverPhone) {
        return updateOrderShippingAndPayment(orderId, customerId, shippingAddress, paymentMethod, receiverPhone, null);
    }

    public boolean updateOrderShippingAndPayment(int orderId, int customerId, String shippingAddress,
            String paymentMethod, String receiverPhone, String receiverName) {
        String sql = "UPDATE orders SET shipping_address = ?, payment_method = ? WHERE id = ? AND customer_id = ? AND status = 'pending'";
        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, shippingAddress);
            ps.setString(2, paymentMethod);
            ps.setInt(3, orderId);
            ps.setInt(4, customerId);
            boolean updated = ps.executeUpdate() > 0;

            if (updated) {
                String updateCustSql = """
                            UPDATE customers
                            SET full_name = COALESCE(NULLIF(?, ''), full_name),
                                phone = COALESCE(NULLIF(?, ''), phone),
                                address = COALESCE(NULLIF(?, ''), address)
                            WHERE id = ?
                        """;
                try (PreparedStatement psCust = conn.prepareStatement(updateCustSql)) {
                    psCust.setString(1, receiverName != null ? receiverName.trim() : "");
                    psCust.setString(2, receiverPhone != null ? receiverPhone.trim() : "");
                    psCust.setString(3, shippingAddress != null ? shippingAddress.trim() : "");
                    psCust.setInt(4, customerId);
                    psCust.executeUpdate();
                }
            }
            return updated;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public enum PaymentConfirmStatus {
        CONFIRMED_NEW,
        ALREADY_PROCESSED,
        ORDER_ALREADY_PAID,
        ORDER_NOT_FOUND,
        AMOUNT_MISMATCH,
        TX_ALREADY_USED,
        INVALID_ORDER_STATUS,
        ERROR
    }

    public static class PaymentConfirmOutcome {
        public final PaymentConfirmStatus status;
        public final BigDecimal orderTotal;

        public PaymentConfirmOutcome(PaymentConfirmStatus status, BigDecimal orderTotal) {
            this.status = status;
            this.orderTotal = orderTotal;
        }

        public boolean isPaid() {
            return status == PaymentConfirmStatus.CONFIRMED_NEW
                    || status == PaymentConfirmStatus.ALREADY_PROCESSED
                    || status == PaymentConfirmStatus.ORDER_ALREADY_PAID;
        }

        public boolean isNewlyConfirmed() {
            return status == PaymentConfirmStatus.CONFIRMED_NEW;
        }
    }

    /**
     * Xác nhận thanh toán chuyển khoản nguyên tử (atomic) và idempotent:
     * - Khóa dòng đơn hàng (FOR UPDATE)
     * - So khớp chính xác số tiền đơn hàng với số tiền giao dịch (order.total == tx.amount)
     * - Đảm bảo mỗi tx_id chỉ được sử dụng tối đa một lần trong bảng used_bank_transactions
     */
    public PaymentConfirmOutcome confirmOrderPaymentAtomic(String orderCode, String txId, BigDecimal txAmount, String gateway) {
        if (orderCode == null || orderCode.isBlank()
                || txId == null || txId.isBlank()
                || txAmount == null || txAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return new PaymentConfirmOutcome(PaymentConfirmStatus.ERROR, null);
        }

        String normalizedCode = orderCode.trim().toUpperCase();
        String normalizedTxId = txId.trim();
        String normalizedGateway = (gateway != null && !gateway.isBlank()) ? gateway.trim().toUpperCase() : "BANK";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int orderId;
            BigDecimal dbTotal;
            String currentStatus;

            String lockOrderSql = "SELECT id, total_amount, status FROM orders WHERE code = ? FOR UPDATE";
            try (PreparedStatement psOrder = conn.prepareStatement(lockOrderSql)) {
                psOrder.setString(1, normalizedCode);
                try (ResultSet rs = psOrder.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return new PaymentConfirmOutcome(PaymentConfirmStatus.ORDER_NOT_FOUND, null);
                    }
                    orderId = rs.getInt("id");
                    dbTotal = rs.getBigDecimal("total_amount");
                    currentStatus = rs.getString("status");
                }
            }

            if (dbTotal == null) {
                conn.rollback();
                return new PaymentConfirmOutcome(PaymentConfirmStatus.ERROR, null);
            }

            BigDecimal expectedVnd = dbTotal.setScale(0, RoundingMode.HALF_UP);
            BigDecimal actualVnd = txAmount.setScale(0, RoundingMode.HALF_UP);
            if (expectedVnd.compareTo(BigDecimal.ZERO) <= 0 || actualVnd.compareTo(expectedVnd) != 0) {
                conn.rollback();
                return new PaymentConfirmOutcome(PaymentConfirmStatus.AMOUNT_MISMATCH, dbTotal);
            }

            String checkTxSql = "SELECT order_code FROM used_bank_transactions WHERE tx_id = ?";
            try (PreparedStatement psCheckTx = conn.prepareStatement(checkTxSql)) {
                psCheckTx.setString(1, normalizedTxId);
                try (ResultSet rsTx = psCheckTx.executeQuery()) {
                    if (rsTx.next()) {
                        String usedForOrder = rsTx.getString("order_code");
                        conn.rollback();
                        if (usedForOrder != null && usedForOrder.equalsIgnoreCase(normalizedCode)) {
                            return new PaymentConfirmOutcome(PaymentConfirmStatus.ALREADY_PROCESSED, dbTotal);
                        }
                        return new PaymentConfirmOutcome(PaymentConfirmStatus.TX_ALREADY_USED, dbTotal);
                    }
                }
            }

            String normalizedStatus = currentStatus != null ? currentStatus.trim().toLowerCase() : "pending";
            if ("processing".equals(normalizedStatus)
                    || "shipping".equals(normalizedStatus)
                    || "delivered".equals(normalizedStatus)
                    || "completed".equals(normalizedStatus)) {
                conn.rollback();
                return new PaymentConfirmOutcome(PaymentConfirmStatus.ORDER_ALREADY_PAID, dbTotal);
            }

            if (!"pending".equals(normalizedStatus)) {
                conn.rollback();
                return new PaymentConfirmOutcome(PaymentConfirmStatus.INVALID_ORDER_STATUS, dbTotal);
            }

            String insertTxSql = "INSERT INTO used_bank_transactions (tx_id, order_code, amount, gateway) VALUES (?, ?, ?, ?)";
            try (PreparedStatement psInsertTx = conn.prepareStatement(insertTxSql)) {
                psInsertTx.setString(1, normalizedTxId);
                psInsertTx.setString(2, normalizedCode);
                psInsertTx.setBigDecimal(3, txAmount);
                psInsertTx.setString(4, normalizedGateway);
                psInsertTx.executeUpdate();
            } catch (SQLIntegrityConstraintViolationException dupEx) {
                conn.rollback();
                return new PaymentConfirmOutcome(PaymentConfirmStatus.TX_ALREADY_USED, dbTotal);
            }

            String updateOrderSql = "UPDATE orders SET status = 'processing' WHERE id = ? AND status = 'pending'";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateOrderSql)) {
                psUpdate.setInt(1, orderId);
                int updated = psUpdate.executeUpdate();
                if (updated <= 0) {
                    conn.rollback();
                    return new PaymentConfirmOutcome(PaymentConfirmStatus.INVALID_ORDER_STATUS, dbTotal);
                }
            }

            conn.commit();
            return new PaymentConfirmOutcome(PaymentConfirmStatus.CONFIRMED_NEW, dbTotal);
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            e.printStackTrace();
            return new PaymentConfirmOutcome(PaymentConfirmStatus.ERROR, null);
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

    public boolean isTransactionUsedForOtherOrder(String txId, String orderCode) {
        if (txId == null || txId.isBlank()) {
            return true;
        }
        String sql = "SELECT order_code FROM used_bank_transactions WHERE tx_id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, txId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String existingOrder = rs.getString("order_code");
                    return existingOrder == null || !existingOrder.equalsIgnoreCase(orderCode);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateOrderStatusByCode(String code, String status) {
        String sql = "UPDATE orders SET status = ? WHERE code = ?";
        try (Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, code);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteOrder(int orderId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String sqlDetails = "DELETE FROM order_details WHERE order_id = ?";
            try (PreparedStatement psDetails = conn.prepareStatement(sqlDetails)) {
                psDetails.setInt(1, orderId);
                psDetails.executeUpdate();
            }

            String sqlOrder = "DELETE FROM orders WHERE id = ?";
            try (PreparedStatement psOrder = conn.prepareStatement(sqlOrder)) {
                psOrder.setInt(1, orderId);
                int rows = psOrder.executeUpdate();
                if (rows > 0) {
                    conn.commit();
                    return true;
                } else {
                    conn.rollback();
                    return false;
                }
            }
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }
}