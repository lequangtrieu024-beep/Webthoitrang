package com.shopduck.model;

import java.sql.Timestamp;

public class BankAccount {

    private int id;
    private String bankCode;       // MB, VCB, TCB, ACB, VPB, TPB, BIDV, CTG...
    private String bankName;       // MB Bank (Ngân hàng Quân Đội)
    private String accountNumber;  // 40020720059999
    private String accountName;    // MAI THANH CONG
    private String sepayToken;     // SePay API Token
    private boolean isActive;      // true nếu đang dùng nhận tiền
    private Timestamp createdAt;

    public BankAccount() {
    }

    public BankAccount(int id, String bankCode, String bankName, String accountNumber,
                       String accountName, String sepayToken, boolean isActive, Timestamp createdAt) {
        this.id = id;
        this.bankCode = bankCode;
        this.bankName = bankName;
        this.accountNumber = accountNumber;
        this.accountName = accountName;
        this.sepayToken = sepayToken;
        this.isActive = isActive;
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getBankCode() {
        return bankCode != null ? bankCode : "MB";
    }

    public void setBankCode(String bankCode) {
        this.bankCode = bankCode;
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

    public String getAccountName() {
        return accountName;
    }

    public void setAccountName(String accountName) {
        this.accountName = accountName;
    }

    public String getSepayToken() {
        return sepayToken;
    }

    public void setSepayToken(String sepayToken) {
        this.sepayToken = sepayToken;
    }

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
