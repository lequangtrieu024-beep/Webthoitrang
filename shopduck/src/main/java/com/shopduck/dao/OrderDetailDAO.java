package com.shopduck.dao;

import com.shopduck.model.OrderDetail;
import com.shopduck.config.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class OrderDetailDAO {

    public List<OrderDetail> getByOrderId(int orderId) {

        List<OrderDetail> list = new ArrayList<>();

        String sql = """
            SELECT od.id,
                   od.order_id,
                   od.product_id,
                   p.name AS product_name,
                   p.image AS product_image,
                   od.quantity,
                   od.price,
                   od.subtotal,
                   od.size,
                   od.color
            FROM order_details od
            LEFT JOIN products p ON od.product_id = p.id
            WHERE od.order_id = ?
        """;

        try (
            Connection conn = DBConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)
        ) {

            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderDetail d = new OrderDetail();
                    d.setId(rs.getInt("id"));
                    d.setOrderId(rs.getInt("order_id"));
                    d.setProductId(rs.getInt("product_id"));
                    d.setProductName(rs.getString("product_name"));
                    d.setProductImage(rs.getString("product_image"));
                    d.setQuantity(rs.getInt("quantity"));
                    d.setPrice(rs.getBigDecimal("price"));
                    d.setSubtotal(rs.getBigDecimal("subtotal"));
                    try {
                        String s = rs.getString("size");
                        d.setSize(s != null && !s.isBlank() ? s : "M");
                    } catch (SQLException ignored) {
                        d.setSize("M");
                    }
                    try {
                        String c = rs.getString("color");
                        d.setColor(c != null && !c.isBlank() ? c : "Mặc định");
                    } catch (SQLException ignored) {
                        d.setColor("Mặc định");
                    }
                    list.add(d);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}