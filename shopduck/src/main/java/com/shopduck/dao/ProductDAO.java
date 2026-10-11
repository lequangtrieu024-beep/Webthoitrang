package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Product;
import com.shopduck.model.ProductColorQuantity;
import com.shopduck.model.ProductImage;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class ProductDAO {

    /**
     * Update color information for the primary image of a product.
     * Called when editing a product without changing the main image.
     */
    public void updatePrimaryImageInfo(int productId, String colorName, String colorCode) {
        String sql = "UPDATE product_images SET color_name = ?, color_code = ? WHERE product_id = ? AND is_primary = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, colorName);
            ps.setString(2, colorCode);
            ps.setInt(3, productId);
            int rows = ps.executeUpdate();
            if (rows == 0) {
                String fallbackSql = "UPDATE product_images SET color_name = ?, color_code = ?, is_primary = 1 WHERE product_id = ? ORDER BY id ASC LIMIT 1";
                try (PreparedStatement ps2 = conn.prepareStatement(fallbackSql)) {
                    ps2.setString(1, colorName);
                    ps2.setString(2, colorCode);
                    ps2.setInt(3, productId);
                    ps2.executeUpdate();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public Map<Integer, List<String>> getAllProductColors() {
        Map<Integer, List<String>> map = new HashMap<>();
        String sql = "SELECT DISTINCT product_id, color_name FROM product_images WHERE color_name IS NOT NULL AND TRIM(color_name) != ''";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                int pid = rs.getInt("product_id");
                String c = rs.getString("color_name").trim();
                map.computeIfAbsent(pid, k -> new ArrayList<>()).add(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }


    static {
        ensureProductColumnsExist();
    }

    private static void ensureProductColumnsExist() {
        String[] cols = {
            "ALTER TABLE products ADD COLUMN sub_category_id INT NULL DEFAULT NULL",
            "ALTER TABLE products ADD COLUMN supplier_id INT NULL DEFAULT NULL",
            "ALTER TABLE products ADD KEY idx_products_sub_category (sub_category_id)",
            "ALTER TABLE products ADD KEY idx_products_supplier (supplier_id)",
            "ALTER TABLE product_images ADD COLUMN quantity INT NOT NULL DEFAULT 0",
            """
            CREATE TABLE IF NOT EXISTS product_color_quantities (
                id INT AUTO_INCREMENT PRIMARY KEY,
                product_id INT NOT NULL,
                color_name VARCHAR(100) NOT NULL,
                color_code VARCHAR(50) DEFAULT '#111827',
                quantity INT NOT NULL DEFAULT 0,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                UNIQUE KEY uq_prod_color (product_id, color_name),
                INDEX idx_pcq_product (product_id),
                CONSTRAINT fk_pcq_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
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

    private static final String BASE_SELECT = """
            SELECT p.*,
                   c.name AS category_name,
                   sub.name AS sub_category_name,
                   s.name AS supplier_name
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            LEFT JOIN categories sub ON p.sub_category_id = sub.id
            LEFT JOIN suppliers s ON p.supplier_id = s.id
            """;

    // =========================
    // LẤY TẤT CẢ SẢN PHẨM
    // =========================
    public List<Product> getAllProducts() throws Exception {

        List<Product> products = new ArrayList<>();
        String sql = BASE_SELECT + " ORDER BY p.id DESC";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                products.add(mapProduct(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
            throw e;
        }

        return products;
    }

    // =========================
    // LẤY SẢN PHẨM ĐANG BÁN (active, low_stock)
    // =========================
    public List<Product> getSellableProducts(int limit) {
        List<Product> products = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE p.status IN ('active', 'low_stock') ORDER BY p.id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit <= 0 ? 50 : limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    products.add(mapProduct(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return products;
    }

    // =========================
    // LẤY SẢN PHẨM THEO DANH MỤC
    // =========================
    public List<Product> getProductsByCategory(int categoryId, int limit) {
        List<Product> products = new ArrayList<>();
        String sql = BASE_SELECT + """
                WHERE (p.category_id = ? OR p.sub_category_id = ?)
                  AND p.status IN ('active', 'low_stock')
                ORDER BY p.id DESC
                LIMIT ?
                """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ps.setInt(2, categoryId);
            ps.setInt(3, limit <= 0 ? 50 : limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    products.add(mapProduct(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return products;
    }

    // =========================
    // TÌM KIẾM SẢN PHẨM THEO TÊN
    // =========================
    public List<Product> searchProducts(String keyword, int limit) {
        List<Product> all = getSellableProducts(200);
        if (keyword == null || keyword.trim().isEmpty()) {
            return all;
        }

        String normKeyword = removeAccent(keyword.trim().toLowerCase());
        List<Product> matches = new ArrayList<>();
        for (Product p : all) {
            String normName = removeAccent(p.getName().toLowerCase());
            String normCat = p.getCategoryName() != null ? removeAccent(p.getCategoryName().toLowerCase()) : "";
            String normSub = p.getSubCategoryName() != null ? removeAccent(p.getSubCategoryName().toLowerCase()) : "";
            if (normName.contains(normKeyword) || normCat.contains(normKeyword) || normSub.contains(normKeyword)) {
                matches.add(p);
            }
        }

        if (!matches.isEmpty()) {
            matches.sort((a, b) -> {
                String n1 = removeAccent(a.getName().toLowerCase());
                String n2 = removeAccent(b.getName().toLowerCase());
                boolean m1 = n1.contains(normKeyword);
                boolean m2 = n2.contains(normKeyword);
                if (m1 && !m2) return -1;
                if (!m1 && m2) return 1;
                return 0;
            });
        }

        if (limit > 0 && matches.size() > limit) {
            return new ArrayList<>(matches.subList(0, limit));
        }
        return matches;
    }

    public Product getProductByCode(String code) throws Exception {
        if (code == null || code.trim().isEmpty()) return null;
        String sql = BASE_SELECT + " WHERE p.code = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Product p = mapProduct(rs);
                    p.setColorQuantities(getProductColorQuantities(p.getId()));
                    return p;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw e;
        }
        return null;
    }

    public List<Product> searchProductsForBot(String keyword, Double maxPrice, Double minPrice, Integer categoryId, int limit) {
        List<Product> baseList = (keyword != null && !keyword.isBlank()) 
                ? searchProducts(keyword, 100) 
                : getSellableProducts(100);
        
        List<Product> result = new ArrayList<>();
        for (Product p : baseList) {
            if (categoryId != null && p.getCategoryId() != categoryId) {
                continue;
            }
            double price = p.getPrice();
            if (minPrice != null && price < minPrice) {
                continue;
            }
            if (maxPrice != null && price > maxPrice) {
                continue;
            }
            result.add(p);
            if (limit > 0 && result.size() >= limit) {
                break;
            }
        }
        return result;
    }

    private String removeAccent(String s) {
        if (s == null) return "";
        String n = java.text.Normalizer.normalize(s, java.text.Normalizer.Form.NFD);
        return n.replaceAll("\\p{M}", "").replace("đ", "d").replace("Đ", "D");
    }

    // =========================
    // THÊM SẢN PHẨM & TRẢ VỀ ID TỰ TĂNG
    // =========================
    public int addProductAndReturnId(Product product) throws Exception {

        String sql = """
                INSERT INTO products
                (
                    code,
                    name,
                    category_id,
                    sub_category_id,
                    supplier_id,
                    price,
                    quantity,
                    status,
                    image,
                    description
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, product.getCode());
            ps.setString(2, product.getName());
            ps.setInt(3, product.getCategoryId());

            if (product.getSubCategoryId() != null && product.getSubCategoryId() > 0) {
                ps.setInt(4, product.getSubCategoryId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }

            if (product.getSupplierId() != null && product.getSupplierId() > 0) {
                ps.setInt(5, product.getSupplierId());
            } else {
                ps.setNull(5, Types.INTEGER);
            }

            ps.setDouble(6, product.getPrice());
            ps.setInt(7, product.getStock());
            ps.setString(8, product.getStatus());
            ps.setString(9, product.getImage());
            ps.setString(10, product.getDescription());

            int result = ps.executeUpdate();

            if (result > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        int generatedId = rs.getInt(1);
                        product.setId(generatedId);
                        return generatedId;
                    }
                }
            }

            return 0;

        } catch (Exception e) {
            e.printStackTrace();
            throw e;
        }
    }

    public boolean addProduct(Product product) throws Exception {
        int id = addProductAndReturnId(product);
        return id > 0;
    }

    // =========================
    // KIỂM TRA MÃ SẢN PHẨM
    // =========================
    public boolean existsByCode(String code) throws Exception {

        String sql = "SELECT COUNT(*) FROM products WHERE code = ?";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, code);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            throw e;
        }

        return false;
    }

    // =========================
    // SỬA SẢN PHẨM
    // =========================
    public boolean updateProduct(Product product) {

        String sql = """
                UPDATE products
                SET name = ?,
                    code = ?,
                    category_id = ?,
                    sub_category_id = ?,
                    supplier_id = ?,
                    price = ?,
                    quantity = ?,
                    status = ?,
                    image = ?,
                    description = ?
                WHERE id = ?
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, product.getName());
            statement.setString(2, product.getCode());
            statement.setInt(3, product.getCategoryId());

            if (product.getSubCategoryId() != null && product.getSubCategoryId() > 0) {
                statement.setInt(4, product.getSubCategoryId());
            } else {
                statement.setNull(4, Types.INTEGER);
            }

            if (product.getSupplierId() != null && product.getSupplierId() > 0) {
                statement.setInt(5, product.getSupplierId());
            } else {
                statement.setNull(5, Types.INTEGER);
            }

            statement.setDouble(6, product.getPrice());
            statement.setInt(7, product.getStock());
            statement.setString(8, product.getStatus());
            statement.setString(9, product.getImage());
            statement.setString(10, product.getDescription());
            statement.setInt(11, product.getId());

            return statement.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // =========================
    // XÓA SẢN PHẨM
    // =========================
    public boolean deleteProduct(int id) {
        // 1. Dọn dẹp ảnh liên quan trong bảng product_images & giỏ hàng
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement psImages = conn.prepareStatement("DELETE FROM product_images WHERE product_id = ?")) {
                psImages.setInt(1, id);
                psImages.executeUpdate();
            }
            try (PreparedStatement psCart = conn.prepareStatement("DELETE FROM cart_items WHERE product_id = ?")) {
                psCart.setInt(1, id);
                psCart.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 2. Xóa sản phẩm khỏi bảng products (các bảng phụ thuộc như order_details sẽ SET NULL, product_reviews CASCADE)
        String hardDeleteSql = "DELETE FROM products WHERE id = ?";

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(hardDeleteSql)) {

            statement.setInt(1, id);
            return statement.executeUpdate() > 0;

        } catch (SQLIntegrityConstraintViolationException fkError) {
            return softDeleteProduct(id);
        } catch (SQLException e) {
            if (e.getErrorCode() == 1451) {
                return softDeleteProduct(id);
            }
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean softDeleteProduct(int id) {
        String sql = "UPDATE products SET status = 'inactive' WHERE id = ?";
        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);
            return statement.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // =========================
    // Chi tiết sản phẩm theo ID
    // =========================
    public Product getProductById(int id) throws Exception {

        String sql = BASE_SELECT + " WHERE p.id = ?";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Product p = mapProduct(rs);
                    p.setColorQuantities(getProductColorQuantities(p.getId()));
                    return p;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            throw e;
        }

        return null;
    }

    // =========================
    // LẤY DANH SÁCH ẢNH CỦA SẢN PHẨM
    // =========================
    public List<ProductImage> getProductImages(int productId) {
        List<ProductImage> images = new ArrayList<>();
        String sql = "SELECT * FROM product_images WHERE product_id = ? ORDER BY is_primary DESC, color_name ASC, sort_order ASC, id ASC";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductImage img = new ProductImage();
                    img.setId(rs.getInt("id"));
                    img.setProductId(rs.getInt("product_id"));
                    img.setImageUrl(rs.getString("image_url"));
                    img.setColorName(rs.getString("color_name"));
                    img.setColorCode(rs.getString("color_code"));
                    img.setPrimary(rs.getBoolean("is_primary"));
                    img.setSortOrder(rs.getInt("sort_order"));
                    try {
                        img.setQuantity(rs.getInt("quantity"));
                    } catch (SQLException ignored) {}
                    images.add(img);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (images.isEmpty()) {
            try {
                Product p = getProductById(productId);
                if (p != null && p.getImage() != null && !p.getImage().isBlank()) {
                    images.add(new ProductImage(0, productId, p.getImage(), "Mặc định", "#0f172a", true, 1));
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }

        return images;
    }

    public boolean addProductImage(ProductImage img) {
        String sql = "INSERT INTO product_images (product_id, image_url, color_name, color_code, is_primary, sort_order, quantity) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, img.getProductId());
            ps.setString(2, img.getImageUrl());
            ps.setString(3, img.getColorName());
            ps.setString(4, img.getColorCode());
            ps.setInt(5, img.isPrimary() ? 1 : 0);
            ps.setInt(6, img.getSortOrder());
            ps.setInt(7, img.getQuantity());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        img.setId(rs.getInt(1));
                    }
                }
                if (img.isPrimary()) {
                    setPrimaryImage(img.getProductId(), img.getId());
                }
                if (img.getColorName() != null && !img.getColorName().isBlank() && img.getQuantity() > 0) {
                    saveOrUpdateColorQuantity(img.getProductId(), img.getColorName(), img.getColorCode(), img.getQuantity());
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteProductImage(int imageId) {
        String sql = "DELETE FROM product_images WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean setPrimaryImage(int productId, int imageId) {
        String resetSql = "UPDATE product_images SET is_primary = 0 WHERE product_id = ?";
        String setSql = "UPDATE product_images SET is_primary = 1 WHERE id = ? AND product_id = ?";
        String syncProductSql = "UPDATE products p JOIN product_images pi ON p.id = pi.product_id SET p.image = pi.image_url WHERE pi.id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psReset = conn.prepareStatement(resetSql);
                 PreparedStatement psSet = conn.prepareStatement(setSql);
                 PreparedStatement psSync = conn.prepareStatement(syncProductSql)) {

                psReset.setInt(1, productId);
                psReset.executeUpdate();

                psSet.setInt(1, imageId);
                psSet.setInt(2, productId);
                psSet.executeUpdate();

                psSync.setInt(1, imageId);
                psSync.executeUpdate();

                conn.commit();
                return true;
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateProductImageColor(int imageId, String colorName, String colorCode) {
        return updateProductImageColorAndQty(imageId, colorName, colorCode, -1);
    }

    public boolean updateProductImageColorAndQty(int imageId, String colorName, String colorCode, int quantity) {
        String sql = (quantity >= 0)
                ? "UPDATE product_images SET color_name = ?, color_code = ?, quantity = ? WHERE id = ?"
                : "UPDATE product_images SET color_name = ?, color_code = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, colorName);
            ps.setString(2, colorCode);
            if (quantity >= 0) {
                ps.setInt(3, quantity);
                ps.setInt(4, imageId);
            } else {
                ps.setInt(3, imageId);
            }
            boolean ok = ps.executeUpdate() > 0;
            if (ok && quantity >= 0 && colorName != null && !colorName.isBlank()) {
                // Đồng bộ sang product_color_quantities
                String findPidSql = "SELECT product_id FROM product_images WHERE id = ?";
                try (PreparedStatement psPid = conn.prepareStatement(findPidSql)) {
                    psPid.setInt(1, imageId);
                    try (ResultSet rs = psPid.executeQuery()) {
                        if (rs.next()) {
                            int pid = rs.getInt("product_id");
                            saveOrUpdateColorQuantity(pid, colorName, colorCode, quantity);
                        }
                    }
                }
            }
            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ==========================================
    // QUẢN LÝ SỐ LƯỢNG TỒN KHO THEO TỪNG MÀU
    // ==========================================

    /**
     * Lấy danh sách số lượng theo từng màu của 1 sản phẩm.
     * Nếu bảng product_color_quantities chưa có dữ liệu cho sản phẩm này,
     * tự động quét từ product_images (hoặc tạo 1 màu mặc định) để khởi tạo.
     */
    public List<ProductColorQuantity> getProductColorQuantities(int productId) {
        List<ProductColorQuantity> list = new ArrayList<>();
        String sql = "SELECT * FROM product_color_quantities WHERE product_id = ? ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductColorQuantity pcq = new ProductColorQuantity();
                    pcq.setId(rs.getInt("id"));
                    pcq.setProductId(rs.getInt("product_id"));
                    pcq.setColorName(rs.getString("color_name"));
                    pcq.setColorCode(rs.getString("color_code"));
                    pcq.setQuantity(rs.getInt("quantity"));
                    list.add(pcq);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Tự động khởi tạo nếu sản phẩm chưa có dòng màu nào trong bảng phân loại
        if (list.isEmpty()) {
            list = initColorQuantitiesFromImagesOrProduct(productId);
        }

        return list;
    }

    /**
     * Khởi tạo màu sắc từ ảnh hiện có hoặc tạo mặc định từ tổng tồn kho của sản phẩm
     */
    public List<ProductColorQuantity> initColorQuantitiesFromImagesOrProduct(int productId) {
        List<ProductColorQuantity> list = new ArrayList<>();
        try {
            Product p = getProductById(productId);
            if (p == null) return list;

            List<ProductImage> images = getProductImages(productId);
            Set<String> seenColors = new LinkedHashSet<>();
            List<String[]> colors = new ArrayList<>();

            String[] angleKeywords = {
                "mặt trước", "mặt sau", "cận chất vải", "cận vải", "bo cổ", "bo tay", 
                "chi tiết", "logo", "tag mác", "khóa kéo", "dây rút", "mác áo", 
                "góc chụp", "ảnh phụ", "default", "mặc định"
            };

            for (ProductImage img : images) {
                String cName = img.getColorName();
                if (cName != null && !cName.isBlank()) {
                    String lower = cName.trim().toLowerCase();
                    boolean isAngle = false;
                    for (String kw : angleKeywords) {
                        if (lower.contains(kw)) {
                            isAngle = true;
                            break;
                        }
                    }
                    if (!isAngle && !seenColors.contains(lower)) {
                        seenColors.add(lower);
                        String cCode = img.getColorCode() != null && !img.getColorCode().isBlank() ? img.getColorCode() : "#111827";
                        int imgQty = img.getQuantity();
                        colors.add(new String[]{cName.trim(), cCode.trim(), String.valueOf(imgQty)});
                    }
                }
            }

            int totalStock = p.getStock();
            if (colors.isEmpty()) {
                colors.add(new String[]{"Mặc định", "#111827", String.valueOf(totalStock)});
            }

            int count = colors.size();
            int baseQty = totalStock / count;
            int remainder = totalStock % count;

            for (int i = 0; i < count; i++) {
                String[] c = colors.get(i);
                int parsedQty = 0;
                try {
                    parsedQty = Integer.parseInt(c[2]);
                } catch (Exception ignored) {}

                int qty = (parsedQty > 0) ? parsedQty : (baseQty + (i == 0 ? remainder : 0));
                saveOrUpdateColorQuantity(productId, c[0], c[1], qty);
                ProductColorQuantity pcq = new ProductColorQuantity(productId, c[0], c[1], qty);
                list.add(pcq);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy map productId -> List<ProductColorQuantity> cho toàn bộ sản phẩm
     */
    public Map<Integer, List<ProductColorQuantity>> getAllProductColorQuantities() {
        Map<Integer, List<ProductColorQuantity>> map = new HashMap<>();
        String sql = "SELECT * FROM product_color_quantities ORDER BY product_id ASC, id ASC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                int pid = rs.getInt("product_id");
                ProductColorQuantity pcq = new ProductColorQuantity();
                pcq.setId(rs.getInt("id"));
                pcq.setProductId(pid);
                pcq.setColorName(rs.getString("color_name"));
                pcq.setColorCode(rs.getString("color_code"));
                pcq.setQuantity(rs.getInt("quantity"));
                map.computeIfAbsent(pid, k -> new ArrayList<>()).add(pcq);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    /**
     * Lưu hoặc cập nhật số lượng cho 1 màu cụ thể
     */
    public boolean saveOrUpdateColorQuantity(int productId, String colorName, String colorCode, int quantity) {
        if (colorName == null || colorName.isBlank()) return false;
        String sql = """
            INSERT INTO product_color_quantities (product_id, color_name, color_code, quantity)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                color_code = VALUES(color_code),
                quantity = VALUES(quantity),
                updated_at = CURRENT_TIMESTAMP
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setString(2, colorName.trim());
            ps.setString(3, (colorCode != null && !colorCode.isBlank()) ? colorCode.trim() : "#111827");
            ps.setInt(4, Math.max(0, quantity));
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Cập nhật toàn bộ danh sách màu và số lượng cho 1 sản phẩm.
     * Tự động tính tổng tồn kho và cập nhật vào products.quantity và status.
     */
    public boolean setProductColorQuantities(int productId, List<ProductColorQuantity> colors) {
        if (colors == null || colors.isEmpty()) return false;

        String deleteOldSql = "DELETE FROM product_color_quantities WHERE product_id = ?";
        String insertSql = "INSERT INTO product_color_quantities (product_id, color_name, color_code, quantity) VALUES (?, ?, ?, ?)";
        String updateProductSql = """
            UPDATE products
            SET quantity = ?,
                status = CASE
                    WHEN ? <= 0 THEN 'out_of_stock'
                    WHEN ? <= 10 THEN 'low_stock'
                    ELSE 'active'
                END
            WHERE id = ?
        """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int totalQuantity = 0;

                try (PreparedStatement psDel = conn.prepareStatement(deleteOldSql)) {
                    psDel.setInt(1, productId);
                    psDel.executeUpdate();
                }

                try (PreparedStatement psIns = conn.prepareStatement(insertSql)) {
                    for (ProductColorQuantity pcq : colors) {
                        if (pcq.getColorName() == null || pcq.getColorName().isBlank()) continue;
                        int qty = Math.max(0, pcq.getQuantity());
                        totalQuantity += qty;
                        psIns.setInt(1, productId);
                        psIns.setString(2, pcq.getColorName().trim());
                        psIns.setString(3, pcq.getColorCode() != null ? pcq.getColorCode().trim() : "#111827");
                        psIns.setInt(4, qty);
                        psIns.addBatch();
                    }
                    psIns.executeBatch();
                }

                try (PreparedStatement psUp = conn.prepareStatement(updateProductSql)) {
                    psUp.setInt(1, totalQuantity);
                    psUp.setInt(2, totalQuantity);
                    psUp.setInt(3, totalQuantity);
                    psUp.setInt(4, productId);
                    psUp.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Nhập thêm hàng (Restock) cho từng màu của sản phẩm.
     * Cộng dồn số lượng nhập thêm vào từng màu, cộng vào products.quantity và cập nhật nhà cung cấp nếu có.
     */
    public boolean restockProductColors(int productId, Map<String, Integer> additionalPerColor, Integer supplierId) {
        if (additionalPerColor == null || additionalPerColor.isEmpty()) return false;

        String upsertColorSql = """
            INSERT INTO product_color_quantities (product_id, color_name, color_code, quantity)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                quantity = quantity + VALUES(quantity),
                color_code = CASE WHEN VALUES(color_code) IS NOT NULL THEN VALUES(color_code) ELSE color_code END,
                updated_at = CURRENT_TIMESTAMP
        """;

        String syncTotalSql = """
            UPDATE products
            SET quantity = (SELECT COALESCE(SUM(quantity), 0) FROM product_color_quantities WHERE product_id = ?),
                status = CASE
                    WHEN (SELECT COALESCE(SUM(quantity), 0) FROM product_color_quantities WHERE product_id = ?) <= 0 THEN 'out_of_stock'
                    WHEN (SELECT COALESCE(SUM(quantity), 0) FROM product_color_quantities WHERE product_id = ?) <= 10 THEN 'low_stock'
                    ELSE 'active'
                END,
                supplier_id = CASE WHEN ? > 0 THEN ? ELSE supplier_id END
            WHERE id = ?
        """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement psColor = conn.prepareStatement(upsertColorSql)) {
                    for (Map.Entry<String, Integer> entry : additionalPerColor.entrySet()) {
                        String cName = entry.getKey();
                        int addQty = entry.getValue() != null ? entry.getValue() : 0;
                        if (cName == null || cName.isBlank() || addQty <= 0) continue;

                        psColor.setInt(1, productId);
                        psColor.setString(2, cName.trim());
                        psColor.setString(3, "#111827");
                        psColor.setInt(4, addQty);
                        psColor.addBatch();
                    }
                    psColor.executeBatch();
                }

                try (PreparedStatement psSync = conn.prepareStatement(syncTotalSql)) {
                    psSync.setInt(1, productId);
                    psSync.setInt(2, productId);
                    psSync.setInt(3, productId);
                    int sId = (supplierId != null && supplierId > 0) ? supplierId : 0;
                    psSync.setInt(4, sId);
                    psSync.setInt(5, sId);
                    psSync.setInt(6, productId);
                    psSync.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lấy danh sách sản phẩm của 1 Nhà cung cấp kèm danh sách màu & số lượng từng màu
     */
    public List<Product> getProductsBySupplier(int supplierId) {
        List<Product> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE p.supplier_id = ? ORDER BY p.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, supplierId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = mapProduct(rs);
                    p.setColorQuantities(getProductColorQuantities(p.getId()));
                    list.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Map<Integer, Integer> getAllProductImageCounts() {
        Map<Integer, Integer> map = new HashMap<>();
        String sql = "SELECT product_id, COUNT(*) as cnt FROM product_images GROUP BY product_id";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                map.put(rs.getInt("product_id"), rs.getInt("cnt"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    private Product mapProduct(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getInt("id"));
        p.setCode(rs.getString("code"));
        p.setName(rs.getString("name"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));

        int subId = rs.getInt("sub_category_id");
        if (!rs.wasNull() && subId > 0) {
            p.setSubCategoryId(subId);
        } else {
            p.setSubCategoryId(null);
        }

        int supId = rs.getInt("supplier_id");
        if (!rs.wasNull() && supId > 0) {
            p.setSupplierId(supId);
        } else {
            p.setSupplierId(null);
        }

        try {
            p.setSubCategoryName(rs.getString("sub_category_name"));
        } catch (SQLException ignored) {}

        try {
            p.setSupplierName(rs.getString("supplier_name"));
        } catch (SQLException ignored) {}

        p.setPrice(rs.getDouble("price"));
        p.setStock(rs.getInt("quantity"));
        p.setStatus(rs.getString("status"));
        p.setImage(rs.getString("image"));
        p.setDescription(rs.getString("description"));

        return p;
    }
}
