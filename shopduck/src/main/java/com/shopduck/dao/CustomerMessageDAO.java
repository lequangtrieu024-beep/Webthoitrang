package com.shopduck.dao;

import com.shopduck.config.DBConnection;
import com.shopduck.model.CustomerMessage;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CustomerMessageDAO {

    // ==========================================
    // THÊM TIN NHẮN MỚI
    // ==========================================
    public boolean addMessage(CustomerMessage msg) {
        String sql = """
                INSERT INTO customer_messages 
                (conversation_id, customer_id, customer_name, customer_email, customer_phone, sender_type, message, status)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, msg.getConversationId());
            if (msg.getCustomerId() != null && msg.getCustomerId() > 0) {
                ps.setInt(2, msg.getCustomerId());
            } else {
                ps.setNull(2, Types.INTEGER);
            }
            ps.setString(3, msg.getCustomerName());
            ps.setString(4, msg.getCustomerEmail());
            ps.setString(5, msg.getCustomerPhone());
            ps.setString(6, msg.getSenderType() != null ? msg.getSenderType() : "customer");
            ps.setString(7, msg.getMessage());
            ps.setString(8, msg.getStatus() != null ? msg.getStatus() : "unread");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        msg.setId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ==========================================
    // LẤY TOÀN BỘ TIN NHẮN CỦA 1 CUỘC HỘI THOẠI
    // ==========================================
    public List<CustomerMessage> getMessagesByConversation(String conversationId) {
        List<CustomerMessage> list = new ArrayList<>();
        String sql = """
                SELECT * FROM customer_messages
                WHERE conversation_id = ?
                ORDER BY created_at ASC, id ASC
                """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, conversationId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CustomerMessage m = new CustomerMessage();
                    m.setId(rs.getInt("id"));
                    m.setConversationId(rs.getString("conversation_id"));
                    int cId = rs.getInt("customer_id");
                    m.setCustomerId(rs.wasNull() ? null : cId);
                    m.setCustomerName(rs.getString("customer_name"));
                    m.setCustomerEmail(rs.getString("customer_email"));
                    m.setCustomerPhone(rs.getString("customer_phone"));
                    m.setSenderType(rs.getString("sender_type"));
                    m.setMessage(rs.getString("message"));
                    m.setStatus(rs.getString("status"));
                    m.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(m);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ==========================================
    // LẤY DANH SÁCH CÁC CUỘC HỘI THOẠI CHO ADMIN
    // ==========================================
    public List<CustomerMessage> getAllConversations() {
        List<CustomerMessage> list = new ArrayList<>();
        // Query lấy tin nhắn mới nhất của mỗi cuộc hội thoại và đếm số tin nhắn chưa đọc
        String sql = """
                SELECT 
                    m.conversation_id,
                    m.customer_id,
                    m.customer_name,
                    m.customer_email,
                    m.customer_phone,
                    m.message AS last_message,
                    m.created_at AS last_message_time,
                    m.sender_type AS last_sender_type,
                    m.status AS last_status,
                    COALESCE(unread.unread_count, 0) AS unread_count
                FROM customer_messages m
                INNER JOIN (
                    SELECT conversation_id, MAX(id) AS max_id
                    FROM customer_messages
                    GROUP BY conversation_id
                ) latest ON m.id = latest.max_id
                LEFT JOIN (
                    SELECT 
                        conversation_id,
                        COUNT(*) AS unread_count
                    FROM customer_messages
                    WHERE sender_type = 'customer' AND status = 'unread'
                    GROUP BY conversation_id
                ) unread ON m.conversation_id = unread.conversation_id
                ORDER BY m.created_at DESC, m.id DESC
                """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                CustomerMessage item = new CustomerMessage();
                item.setConversationId(rs.getString("conversation_id"));
                int cId = rs.getInt("customer_id");
                item.setCustomerId(rs.wasNull() ? null : cId);
                item.setCustomerName(rs.getString("customer_name"));
                item.setCustomerEmail(rs.getString("customer_email"));
                item.setCustomerPhone(rs.getString("customer_phone"));
                item.setLastMessage(rs.getString("last_message"));
                item.setLastMessageTime(rs.getTimestamp("last_message_time"));
                item.setSenderType(rs.getString("last_sender_type"));
                item.setStatus(rs.getString("last_status"));
                item.setUnreadCount(rs.getInt("unread_count"));
                list.add(item);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ==========================================
    // ĐẾM TỔNG SỐ TIN NHẮN CHƯA ĐỌC TỪ KHÁCH HÀNG
    // ==========================================
    public int getTotalUnreadCount() {
        String sql = "SELECT COUNT(*) FROM customer_messages WHERE sender_type = 'customer' AND status = 'unread'";
        try (Connection conn = DBConnection.getConnection();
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

    // ==========================================
    // ĐÁNH DẤU TIN NHẮN ĐÃ ĐỌC KHI MỞ HỘI THOẠI
    // ==========================================
    public boolean markConversationAsRead(String conversationId, String readerType) {
        String targetSender = "admin".equalsIgnoreCase(readerType) ? "customer" : "admin";
        String sql = """
                UPDATE customer_messages 
                SET status = 'read' 
                WHERE conversation_id = ? AND sender_type = ? AND status = 'unread'
                """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, conversationId);
            ps.setString(2, targetSender);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ==========================================
    // XÓA CUỘC HỘI THOẠI
    // ==========================================
    public boolean deleteConversation(String conversationId) {
        String sql = "DELETE FROM customer_messages WHERE conversation_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, conversationId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
