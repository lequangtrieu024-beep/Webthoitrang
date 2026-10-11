package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.Category;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    static {
        ensureCategoryColumnsExist();
    }

    private static void ensureCategoryColumnsExist() {
        String[] sqls = {
            "ALTER TABLE categories ADD COLUMN parent_id INT NULL DEFAULT NULL",
            "ALTER TABLE categories ADD KEY idx_categories_parent (parent_id)"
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

    // =====================================
    // LẤY TẤT CẢ DANH MỤC (KÈM TÊN DANH MỤC CHA)
    // =====================================
    public List<Category> getAllCategories() throws Exception {

        List<Category> categories = new ArrayList<>();

        String sql = """
                SELECT c.*, p.name AS parent_name
                FROM categories c
                LEFT JOIN categories p ON c.parent_id = p.id
                ORDER BY COALESCE(c.parent_id, c.id) ASC, c.parent_id IS NOT NULL, c.id ASC
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql);
                ResultSet resultSet = statement.executeQuery()
        ) {

            while (resultSet.next()) {
                Category category = mapCategory(resultSet);
                categories.add(category);
            }
        }

        return categories;
    }

    // =====================================
    // LẤY CÁC DANH MỤC LỚN (CHA - GỐC)
    // =====================================
    public List<Category> getParentCategories() throws Exception {

        List<Category> list = new ArrayList<>();

        String sql = """
                SELECT *
                FROM categories
                WHERE parent_id IS NULL OR parent_id = 0
                ORDER BY name ASC
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql);
                ResultSet resultSet = statement.executeQuery()
        ) {

            while (resultSet.next()) {
                Category c = new Category();
                c.setId(resultSet.getInt("id"));
                c.setCode(resultSet.getString("code"));
                c.setName(resultSet.getString("name"));
                c.setDescription(resultSet.getString("description"));
                c.setStatus(resultSet.getString("status"));
                c.setParentId(null);
                list.add(c);
            }
        }

        return list;
    }

    // =====================================
    // LẤY CÁC DANH MỤC CON CỦA 1 DANH MỤC CHA
    // =====================================
    public List<Category> getChildCategories(int parentId) throws Exception {

        List<Category> list = new ArrayList<>();

        String sql = """
                SELECT c.*, p.name AS parent_name
                FROM categories c
                LEFT JOIN categories p ON c.parent_id = p.id
                WHERE c.parent_id = ?
                ORDER BY c.name ASC
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)
        ) {
            statement.setInt(1, parentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    list.add(mapCategory(resultSet));
                }
            }
        }

        return list;
    }

    // =====================================
    // LẤY CHI TIẾT DANH MỤC THEO ID
    // =====================================
    public Category getCategoryById(int id) throws Exception {

        String sql = """
                SELECT c.*, p.name AS parent_name
                FROM categories c
                LEFT JOIN categories p ON c.parent_id = p.id
                WHERE c.id = ?
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)
        ) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return mapCategory(resultSet);
                }
            }
        }
        return null;
    }

    // =====================================
    // THÊM DANH MỤC
    // =====================================
    public boolean addCategory(Category category) throws Exception {

        String sql = """
                INSERT INTO categories
                (
                    code,
                    name,
                    description,
                    status,
                    parent_id
                )
                VALUES (?, ?, ?, ?, ?)
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)
        ) {

            statement.setString(1, category.getCode());
            statement.setString(2, category.getName());
            statement.setString(3, category.getDescription());
            statement.setString(4, category.getStatus());

            if (category.getParentId() != null && category.getParentId() > 0) {
                statement.setInt(5, category.getParentId());
            } else {
                statement.setNull(5, Types.INTEGER);
            }

            return statement.executeUpdate() > 0;
        }
    }

    // =====================================
    // SỬA DANH MỤC
    // =====================================
    public boolean updateCategory(Category category) throws Exception {

        String sql = """
                UPDATE categories
                SET
                    code = ?,
                    name = ?,
                    description = ?,
                    status = ?,
                    parent_id = ?
                WHERE id = ?
                """;

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)
        ) {

            statement.setString(1, category.getCode());
            statement.setString(2, category.getName());
            statement.setString(3, category.getDescription());
            statement.setString(4, category.getStatus());

            if (category.getParentId() != null && category.getParentId() > 0) {
                statement.setInt(5, category.getParentId());
            } else {
                statement.setNull(5, Types.INTEGER);
            }

            statement.setInt(6, category.getId());

            return statement.executeUpdate() > 0;
        }
    }

    // =====================================
    // XÓA DANH MỤC
    // =====================================
    public boolean deleteCategory(int id) throws Exception {

        String detachChildrenSql = "UPDATE categories SET parent_id = NULL WHERE parent_id = ?";
        String sql = "DELETE FROM categories WHERE id = ?";

        try (Connection connection = DBConnection.getConnection()) {
            try (PreparedStatement detachStmt = connection.prepareStatement(detachChildrenSql)) {
                detachStmt.setInt(1, id);
                detachStmt.executeUpdate();
            }
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setInt(1, id);
                return statement.executeUpdate() > 0;
            }
        }
    }

    // =====================================
    // KIỂM TRA MÃ DANH MỤC
    // =====================================
    public boolean existsByCode(String code) throws Exception {

        String sql = "SELECT COUNT(*) FROM categories WHERE code = ?";

        try (
                Connection connection = DBConnection.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)
        ) {
            statement.setString(1, code);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return resultSet.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    private Category mapCategory(ResultSet rs) throws SQLException {
        Category category = new Category();
        category.setId(rs.getInt("id"));
        category.setCode(rs.getString("code"));
        category.setName(rs.getString("name"));
        category.setDescription(rs.getString("description"));
        category.setStatus(rs.getString("status"));

        int pId = rs.getInt("parent_id");
        if (!rs.wasNull() && pId > 0) {
            category.setParentId(pId);
        } else {
            category.setParentId(null);
        }

        try {
            category.setParentName(rs.getString("parent_name"));
        } catch (SQLException ignored) {
        }

        return category;
    }
}
