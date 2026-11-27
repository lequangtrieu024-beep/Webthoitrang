package com.shopduck.model;

import java.math.BigDecimal;

public class AdminNotification {

    private String id;
    private String type;         // "payment", "order", "system"
    private String title;        // "Nhận tiền chuyển khoản #DH343747"
    private String message;      // "+31,001đ vào MB Bank 40020720059999"
    private String orderCode;    // "DH343747"
    private BigDecimal amount;
    private String bankName;
    private String accountNumber;
    private long timestamp;
    private boolean isRead;

    public AdminNotification() {
    }

    public AdminNotification(String id, String type, String title, String message, String orderCode,
                             BigDecimal amount, String bankName, String accountNumber, long timestamp, boolean isRead) {
        this.id = id;
        this.type = type;
        this.title = title;
        this.message = message;
        this.orderCode = orderCode;
        this.amount = amount;
        this.bankName = bankName;
        this.accountNumber = accountNumber;
        this.timestamp = timestamp;
        this.isRead = isRead;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getOrderCode() {
        return orderCode;
    }

    public void setOrderCode(String orderCode) {
        this.orderCode = orderCode;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public String getBankName() {
        return bankName;
    }

    public void setBankName(String bankName) {
        this.bankName = bankName;
    }

    public String getAccountNumber() {
        return accountNumber;
    }

    public void setAccountNumber(String accountNumber) {
        this.accountNumber = accountNumber;
    }

    public long getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(long timestamp) {
        this.timestamp = timestamp;
    }

    public boolean isRead() {
        return isRead;
    }

    public void setRead(boolean read) {
        isRead = read;
    }
}
