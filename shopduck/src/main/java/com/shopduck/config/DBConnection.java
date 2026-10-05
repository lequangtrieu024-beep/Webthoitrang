package com.shopduck.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/shopduck?useSSL=false&serverTimezone=Asia/Ho_Chi_Minh";

    private static final String USER = "root";

    private static final String PASSWORD = "";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Không tìm thấy MySQL JDBC Driver trong classpath", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static void main(String[] args) {

        try (Connection conn = DBConnection.getConnection()) {

            if (conn != null) {
                System.out.println("KET NOI DATABASE THANH CONG!");
            }

        } catch (SQLException e) {
            System.out.println("KET NOI DATABASE THAT BAI!");
            e.printStackTrace();
        }
    }
}
