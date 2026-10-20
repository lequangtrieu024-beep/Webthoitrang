package com.shopduck.config;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class InitProductImages {

    public static void main(String[] args) {
        try (Connection conn = DBConnection.getConnection()) {
            System.out.println("Dang ket noi database...");

            // 1. Tao bang product_images neu chua co
            String createTableSql = """
                CREATE TABLE IF NOT EXISTS `product_images` (
                    `id` INT AUTO_INCREMENT PRIMARY KEY,
                    `product_id` INT NOT NULL,
                    `image_url` VARCHAR(255) NOT NULL,
                    `color_name` VARCHAR(50) DEFAULT NULL,
                    `color_code` VARCHAR(30) DEFAULT NULL,
                    `is_primary` TINYINT(1) DEFAULT 0,
                    `sort_order` INT DEFAULT 0,
                    INDEX (`product_id`)
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
            """;
            try (Statement stmt = conn.createStatement()) {
                stmt.execute(createTableSql);
                System.out.println("Da kiem tra/tao bang product_images thanh cong!");
            }

            // 2. Kiem tra xem da co du lieu chua
            int rowCount = 0;
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM product_images")) {
                if (rs.next()) {
                    rowCount = rs.getInt(1);
                }
            }

            if (rowCount > 0) {
                System.out.println("Bang product_images da co " + rowCount + " dong du lieu.");
            }

            // Xoa du lieu cu de nap du lieu chuan neu muon lam moi
            try (Statement stmt = conn.createStatement()) {
                stmt.execute("DELETE FROM product_images");
                System.out.println("Lam sach bang product_images de nap bo anh mau...");
            }

            String insertSql = """
                INSERT INTO `product_images` (product_id, image_url, color_name, color_code, is_primary, sort_order)
                VALUES (?, ?, ?, ?, ?, ?)
            """;

            try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                // Ham them nhanh
                addImage(ps, 4, "1789405597552_1673b0dd.webp", "Xanh hoa", "#60a5fa", 1, 1);
                addImage(ps, 4, "1789025673101_c9da5536.png", "Trắng", "#f8fafc", 0, 2);
                addImage(ps, 4, "1789404962166_0700cc81.jpg", "Đen", "#111827", 0, 3);
                addImage(ps, 4, "1789406164079_84ede55c.webp", "Đỏ", "#ef4444", 0, 4);

                // San pham 1: Ao khoac du
                addImage(ps, 1, "1789405769976_27331cee.jpeg", "Đen", "#111827", 1, 1);
                addImage(ps, 1, "1789404849893_03e82af9.webp", "Xám", "#6b7280", 0, 2);
                addImage(ps, 1, "1789405693196_ecfe5be9.jpg", "Xanh Navy", "#1e3a8a", 0, 3);
                addImage(ps, 1, "1789406199900_80ec6626.webp", "Be", "#fef3c7", 0, 4);

                // San pham 19: Ao khoac nam cao cap PC
                addImage(ps, 19, "1789404849893_03e82af9.webp", "Xám", "#6b7280", 1, 1);
                addImage(ps, 19, "1789405769976_27331cee.jpeg", "Đen", "#111827", 0, 2);
                addImage(ps, 19, "1789405693196_ecfe5be9.jpg", "Xanh Navy", "#1e3a8a", 0, 3);

                // San pham 20: Giay New Balance 550
                addImage(ps, 20, "1789406004314_37804189.webp", "Trắng Xanh", "#3b82f6", 1, 1);
                addImage(ps, 20, "1789406054955_53a9a1b9.webp", "Trắng Xám", "#e2e8f0", 0, 2);
                addImage(ps, 20, "1789406278340_572a0330.webp", "Hồng", "#f472b6", 0, 3);
                addImage(ps, 20, "1789406506063_5d778928.webp", "Đen", "#111827", 0, 4);

                // San pham 21: Giay New Balance 550 White Grey
                addImage(ps, 21, "1789406054955_53a9a1b9.webp", "Trắng Xám", "#e2e8f0", 1, 1);
                addImage(ps, 21, "1789406004314_37804189.webp", "Trắng Xanh", "#3b82f6", 0, 2);
                addImage(ps, 21, "1789406343213_68f99aa7.webp", "Xám Hồng", "#f9a8d4", 0, 3);

                // San pham 22: Ao MLB Cardigan Boston
                addImage(ps, 22, "1789406164079_84ede55c.webp", "Đỏ Đô", "#991b1b", 1, 1);
                addImage(ps, 22, "1789406199900_80ec6626.webp", "Đen", "#111827", 0, 2);
                addImage(ps, 22, "1789405693196_ecfe5be9.jpg", "Xanh Navy", "#1e3a8a", 0, 3);

                // San pham 23: Ao MLB Monogram Sweatshirt
                addImage(ps, 23, "1789406199900_80ec6626.webp", "Đen", "#111827", 1, 1);
                addImage(ps, 23, "1789406164079_84ede55c.webp", "Đỏ", "#dc2626", 0, 2);
                addImage(ps, 23, "1789404849893_03e82af9.webp", "Xám", "#6b7280", 0, 3);

                // San pham 24: Giay Jeep Outdoor Shoes
                addImage(ps, 24, "1789406278340_572a0330.webp", "Hồng", "#f472b6", 1, 1);
                addImage(ps, 24, "1789406343213_68f99aa7.webp", "Xám", "#9ca3af", 0, 2);
                addImage(ps, 24, "1789406004314_37804189.webp", "Trắng", "#ffffff", 0, 3);

                // San pham 25: Giay Adidas Falcon
                addImage(ps, 25, "1789406343213_68f99aa7.webp", "Xám Hồng", "#f472b6", 1, 1);
                addImage(ps, 25, "1789406278340_572a0330.webp", "Hồng Phấn", "#fbcfe8", 0, 2);
                addImage(ps, 25, "1789406054955_53a9a1b9.webp", "Trắng", "#ffffff", 0, 3);

                // San pham 26: Giay Cole HAAN
                addImage(ps, 26, "1789406506063_5d778928.webp", "Đen", "#111827", 1, 1);
                addImage(ps, 26, "1789406004314_37804189.webp", "Trắng", "#ffffff", 0, 2);
                addImage(ps, 26, "1789406054955_53a9a1b9.webp", "Xám", "#6b7280", 0, 3);

                // San pham 27: Quan
                addImage(ps, 27, "1789406586362_546447c0.jpg", "Xanh Jean", "#2563eb", 1, 1);
                addImage(ps, 27, "1789405438236_02412f76.jpg", "Đen", "#111827", 0, 2);
                addImage(ps, 27, "1789025680777_84b4c46b.png", "Xanh Nhạt", "#93c5fd", 0, 3);

                // San pham 5: Dep da nam
                addImage(ps, 5, "1789405090945_84090870.jpg", "Nâu Bò", "#78350f", 1, 1);
                addImage(ps, 5, "1789406506063_5d778928.webp", "Đen", "#111827", 0, 2);

                // San pham 6: Giay
                addImage(ps, 6, "1789404738294_0e9a9b56.webp", "Trắng", "#ffffff", 1, 1);
                addImage(ps, 6, "1789406004314_37804189.webp", "Xanh Dương", "#3b82f6", 0, 2);
                addImage(ps, 6, "1789406506063_5d778928.webp", "Đen", "#111827", 0, 3);

                ps.executeBatch();
                System.out.println("Da nap thanh cong toan bo du lieu anh theo mau vao bang product_images!");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void addImage(PreparedStatement ps, int productId, String imageUrl, String colorName, String colorCode, int isPrimary, int sortOrder) throws Exception {
        ps.setInt(1, productId);
        ps.setString(2, imageUrl);
        ps.setString(3, colorName);
        ps.setString(4, colorCode);
        ps.setInt(5, isPrimary);
        ps.setInt(6, sortOrder);
        ps.addBatch();
    }
}
