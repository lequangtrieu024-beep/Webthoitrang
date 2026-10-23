package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Cart;
import com.shopduck.model.CartItem;
import com.shopduck.model.Product;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class CartDAO {

    private final ProductDAO productDAO = new ProductDAO();

    static {
        initTable();
    }

    /**
     * Tự động khởi tạo bảng cart_items nếu chưa tồn tại
     */
    public static void initTable() {
        String sql = """
            CREATE TABLE IF NOT EXISTS cart_items (
                id INT AUTO_INCREMENT PRIMARY KEY,
                customer_id INT NOT NULL,
                product_id INT NOT NULL,
                quantity INT NOT NULL DEFAULT 1,
                size VARCHAR(50) DEFAULT 'M',
                color VARCHAR(50) DEFAULT 'Mặc định',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                UNIQUE KEY uq_customer_product_variant (customer_id, product_id, size, color)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        """;
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.execute(sql);
        } catch (Exception e) {
            System.err.println("Lỗi khởi tạo bảng cart_items: " + e.getMessage());
        }
    }

    /**
     * Lấy toàn bộ giỏ hàng của khách hàng từ Database
     */
    public Cart getCartByCustomerId(int customerId) {
        Cart cart = new Cart();
        String sql = "SELECT product_id, quantity, size, color FROM cart_items WHERE customer_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, customerId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    int productId = rs.getInt("product_id");
                    int quantity = rs.getInt("quantity");
                    String size = rs.getString("size");
                    String color = rs.getString("color");

                    Product product = productDAO.getProductById(productId);
                    if (product != null && "active".equalsIgnoreCase(product.getStatus()) && product.getStock() > 0) {
                        cart.addItem(product, quantity, size, color);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return cart;
    }

    /**
     * Lưu hoặc cập nhật một sản phẩm trong giỏ hàng vào Database
     */
    public void saveOrUpdateItem(int customerId, int productId, int quantity, String size, String color) {
        String safeSize = (size != null && !size.trim().isEmpty()) ? size.trim() : "M";
        String safeColor = (color != null && !color.trim().isEmpty()) ? color.trim() : "Mặc định";

        String sql = """
            INSERT INTO cart_items (customer_id, product_id, quantity, size, color)
            VALUES (?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE quantity = ?, updated_at = CURRENT_TIMESTAMP
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, customerId);
            stmt.setInt(2, productId);
            stmt.setInt(3, quantity);
            stmt.setString(4, safeSize);
            stmt.setString(5, safeColor);
            stmt.setInt(6, quantity);

            stmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Xóa một sản phẩm cụ thể khỏi giỏ hàng trong Database
     */
    public void removeItem(int customerId, int productId, String size, String color) {
        String safeSize = (size != null && !size.trim().isEmpty()) ? size.trim() : "M";
        String safeColor = (color != null && !color.trim().isEmpty()) ? color.trim() : "Mặc định";

        String sql = "DELETE FROM cart_items WHERE customer_id = ? AND product_id = ? AND size = ? AND color = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, customerId);
            stmt.setInt(2, productId);
            stmt.setString(3, safeSize);
            stmt.setString(4, safeColor);

            stmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Đồng bộ toàn bộ Cart từ session xuống Database
     */
    public void syncCartToDb(int customerId, Cart cart) {
        if (cart == null) return;

        // Xóa giỏ hàng cũ và nạp lại toàn bộ
        clearCart(customerId);

        String sql = "INSERT INTO cart_items (customer_id, product_id, quantity, size, color) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            for (CartItem item : cart.getItems()) {
                if (item.getProduct() != null) {
                    stmt.setInt(1, customerId);
                    stmt.setInt(2, item.getProduct().getId());
                    stmt.setInt(3, item.getQuantity());
                    stmt.setString(4, item.getSize());
                    stmt.setString(5, item.getColor());
                    stmt.addBatch();
                }
            }
            stmt.executeBatch();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Xóa sạch giỏ hàng của khách hàng trong Database (sau khi đặt hàng thành công)
     */
    public void clearCart(int customerId) {
        String sql = "DELETE FROM cart_items WHERE customer_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, customerId);
            stmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
