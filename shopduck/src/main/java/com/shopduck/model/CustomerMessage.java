package com.shopduck.model;

import java.sql.Timestamp;
import java.text.SimpleDateFormat;

public class CustomerMessage {
    private int id;
    private String conversationId;
    private Integer customerId;
    private String customerName;
    private String customerEmail;
    private String customerPhone;
    private String senderType; // "customer" or "admin"
    private String message;
    private String status; // "unread", "read", "replied"
    private Timestamp createdAt;

    // Các trường hỗ trợ hiển thị tóm tắt cuộc hội thoại
    private int unreadCount;
    private String lastMessage;
    private Timestamp lastMessageTime;

    public CustomerMessage() {
    }

    public CustomerMessage(String conversationId, Integer customerId, String customerName, 
                           String customerEmail, String customerPhone, String senderType, 
                           String message, String status) {
        this.conversationId = conversationId;
        this.customerId = customerId;
        this.customerName = customerName;
        this.customerEmail = customerEmail;
        this.customerPhone = customerPhone;
        this.senderType = senderType;
        this.message = message;
        this.status = status;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getConversationId() {
        return conversationId;
    }

    public void setConversationId(String conversationId) {
        this.conversationId = conversationId;
    }

    public Integer getCustomerId() {
        return customerId;
    }

    public void setCustomerId(Integer customerId) {
        this.customerId = customerId;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getCustomerEmail() {
        return customerEmail;
    }

    public void setCustomerEmail(String customerEmail) {
        this.customerEmail = customerEmail;
    }

    public String getCustomerPhone() {
        return customerPhone;
    }

    public void setCustomerPhone(String customerPhone) {
        this.customerPhone = customerPhone;
    }

    public String getSenderType() {
        return senderType;
    }

    public void setSenderType(String senderType) {
        this.senderType = senderType;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getFormattedTime() {
        if (createdAt == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm - dd/MM/yyyy");
        return sdf.format(createdAt);
    }

    public String getShortTime() {
        if (createdAt == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
        return sdf.format(createdAt);
    }

    public int getUnreadCount() {
        return unreadCount;
    }

    public void setUnreadCount(int unreadCount) {
        this.unreadCount = unreadCount;
    }

    public String getLastMessage() {
        return lastMessage;
    }

    public void setLastMessage(String lastMessage) {
        this.lastMessage = lastMessage;
    }

    public Timestamp getLastMessageTime() {
        return lastMessageTime;
    }

    public void setLastMessageTime(Timestamp lastMessageTime) {
        this.lastMessageTime = lastMessageTime;
    }

    public String getFormattedLastTime() {
        if (lastMessageTime == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm dd/MM");
        return sdf.format(lastMessageTime);
    }
}
