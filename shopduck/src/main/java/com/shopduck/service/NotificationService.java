package com.shopduck.service;

import com.shopduck.config.DBConnection;
import com.shopduck.model.AdminNotification;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.NumberFormat;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.CopyOnWriteArrayList;

public class NotificationService {

    private static final List<AdminNotification> NOTIFICATIONS = new CopyOnWriteArrayList<>();
    private static final NumberFormat MONEY_FORMAT = NumberFormat.getInstance(
            new Locale.Builder().setLanguage("vi").setRegion("VN").build());

    static {
        loadFromDb();
        if (NOTIFICATIONS.isEmpty()) {
            AdminNotification init1 = new AdminNotification(
                    "notif-" + System.currentTimeMillis(),
                    "payment",
                    "Hệ thống nhận tiền trực tuyến đã kích hoạt",
                    "Sẵn sàng nhận thông báo chuyển khoản tự động qua VietQR & SePay",
                    "SYSTEM",
                    BigDecimal.ZERO,
                    "MB Bank",
                    "40020720059999",
                    System.currentTimeMillis() - 60000,
                    false);
            NOTIFICATIONS.add(init1);
            saveToDb(init1);
        }
    }

    private static void loadFromDb() {
        String sql = "SELECT id, type, title, message, order_code, amount, bank_name, account_number, timestamp, is_read "
                   + "FROM admin_notifications "
                   + "ORDER BY timestamp DESC LIMIT 50";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                AdminNotification n = new AdminNotification(
                        rs.getString("id"),
                        rs.getString("type"),
                        rs.getString("title"),
                        rs.getString("message"),
                        rs.getString("order_code"),
                        rs.getBigDecimal("amount"),
                        rs.getString("bank_name"),
                        rs.getString("account_number"),
                        rs.getLong("timestamp"),
                        rs.getBoolean("is_read")
                );
                NOTIFICATIONS.add(n);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void saveToDb(AdminNotification n) {
        String sql = "INSERT INTO admin_notifications (id, type, title, message, order_code, amount, bank_name, account_number, timestamp, is_read) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE is_read = VALUES(is_read)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, n.getId());
            ps.setString(2, n.getType());
            ps.setString(3, n.getTitle());
            ps.setString(4, n.getMessage());
            ps.setString(5, n.getOrderCode());
            ps.setBigDecimal(6, n.getAmount() != null ? n.getAmount() : BigDecimal.ZERO);
            ps.setString(7, n.getBankName());
            ps.setString(8, n.getAccountNumber());
            ps.setLong(9, n.getTimestamp());
            ps.setBoolean(10, n.isRead());
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Thông báo nhận tiền thanh toán thành công
     */
    public static AdminNotification addPaymentNotification(String orderCode, BigDecimal amount, String bankName,
            String accountNumber) {
        String formattedMoney = (amount != null ? MONEY_FORMAT.format(amount) : "0") + "đ";
        String id = "pay-" + System.currentTimeMillis() + "-" + (int) (Math.random() * 1000);

        String title = "Nhận tiền chuyển khoản: #" + (orderCode != null ? orderCode : "");
        String message = "+" + formattedMoney + " vào " + (bankName != null ? bankName : "Ngân hàng") + " ("
                + (accountNumber != null ? accountNumber : "") + ")";

        AdminNotification notif = new AdminNotification(
                id,
                "payment",
                title,
                message,
                orderCode,
                amount,
                bankName,
                accountNumber,
                System.currentTimeMillis(),
                false);

        NOTIFICATIONS.add(0, notif);
        while (NOTIFICATIONS.size() > 50) {
            NOTIFICATIONS.remove(NOTIFICATIONS.size() - 1);
        }
        saveToDb(notif);

        return notif;
    }

    /**
     * THÔNG BÁO HOÀN TIỀN KHI KHÁCH HỦY ĐƠN THANH TOÁN BẰNG QR / CHUYỂN KHOẢN
     */
    public static AdminNotification addRefundNotification(String orderCode, BigDecimal amount,
            String customerName, String customerPhone, String paymentMethod, String reason) {

        String formattedMoney = (amount != null ? MONEY_FORMAT.format(amount) : "0") + "đ";
        String id = "refund-" + System.currentTimeMillis() + "-" + (int) (Math.random() * 1000);

        String cleanCode = orderCode != null ? orderCode.replace("#", "").trim() : "";
        String title = "⚠️ CẦN HOÀN TIỀN: Khách hủy đơn #" + cleanCode;

        String methodTitle = "Mã QR / Chuyển khoản";
        if ("BANK".equalsIgnoreCase(paymentMethod)) {
            methodTitle = "VietQR (Ngân hàng)";
        } else if ("MOMO".equalsIgnoreCase(paymentMethod)) {
            methodTitle = "Ví điện tử MoMo";
        } else if ("ZALOPAY".equalsIgnoreCase(paymentMethod)) {
            methodTitle = "ZaloPay";
        } else if ("VNPAY".equalsIgnoreCase(paymentMethod)) {
            methodTitle = "VNPAY";
        } else if (paymentMethod != null && !paymentMethod.isBlank()) {
            methodTitle = paymentMethod;
        }

        String cName = (customerName != null && !customerName.isBlank()) ? customerName : "Khách hàng";
        String cPhone = (customerPhone != null && !customerPhone.isBlank()) ? customerPhone : "Chưa có SĐT";
        String cReason = (reason != null && !reason.isBlank()) ? reason : "Không nêu lý do";

        String message = "Khách " + cName + " (" + cPhone + ") vừa hủy đơn #" + cleanCode
                + " đã thanh toán qua " + methodTitle + " số tiền " + formattedMoney
                + ". Lý do: " + cReason + ". Vui lòng kiểm tra và chuyển khoản hoàn lại tiền cho khách!";

        AdminNotification notif = new AdminNotification(
                id,
                "refund",
                title,
                message,
                cleanCode,
                amount,
                methodTitle,
                cPhone,
                System.currentTimeMillis(),
                false);

        NOTIFICATIONS.add(0, notif);
        while (NOTIFICATIONS.size() > 50) {
            NOTIFICATIONS.remove(NOTIFICATIONS.size() - 1);
        }
        saveToDb(notif);

        return notif;
    }

    public static AdminNotification addCustomerMessageNotification(String customerName, String messageSnippet) {
        String id = "chat-" + System.currentTimeMillis() + "-" + (int) (Math.random() * 1000);
        String title = "Tin nhắn từ: " + (customerName != null ? customerName : "Khách hàng");
        AdminNotification notif = new AdminNotification(
                id,
                "message",
                title,
                messageSnippet != null ? messageSnippet : "Có tin nhắn mới từ khách hàng",
                "CHAT",
                BigDecimal.ZERO,
                "Khách hàng",
                customerName,
                System.currentTimeMillis(),
                false);

        NOTIFICATIONS.add(0, notif);
        while (NOTIFICATIONS.size() > 50) {
            NOTIFICATIONS.remove(NOTIFICATIONS.size() - 1);
        }
        saveToDb(notif);
        return notif;
    }

    public static List<AdminNotification> getRecentNotifications() {
        return Collections.unmodifiableList(NOTIFICATIONS);
    }

    public static int getUnreadCount() {
        int count = 0;
        for (AdminNotification n : NOTIFICATIONS) {
            if (!n.isRead()) {
                count++;
            }
        }
        return count;
    }

    public static void markAllAsRead() {
        for (AdminNotification n : NOTIFICATIONS) {
            n.setRead(true);
        }
        String sql = "UPDATE admin_notifications SET is_read = TRUE WHERE is_read = FALSE";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void markAsRead(String id) {
        if (id == null)
            return;
        for (AdminNotification n : NOTIFICATIONS) {
            if (id.equals(n.getId())) {
                n.setRead(true);
                break;
            }
        }
        String sql = "UPDATE admin_notifications SET is_read = TRUE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
