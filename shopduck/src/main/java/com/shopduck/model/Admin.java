package com.shopduck.model;

import java.sql.Timestamp;

public class Admin {

    private int id;
    private String username;
    private String password;
    private String fullName;
    private String email;
    private String phone;
    private String role; // 'admin' (Quản trị viên/Chủ shop), 'warehouse' (Nhân viên kho), 'sales' (Nhân viên bán hàng/xử lý đơn)
    private String status; // 'active', 'locked'
    private Timestamp createdAt;

    public Admin() {
        this.role = "admin";
        this.status = "active";
    }

    public Admin(int id, String username, String password,
                 String fullName, String email, String phone, String role,
                 String status, Timestamp createdAt) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.role = (role != null && !role.isBlank()) ? role : "admin";
        this.status = (status != null && !status.isBlank()) ? status : "active";
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getRole() {
        return role != null ? role : "admin";
    }

    public void setRole(String role) {
        this.role = role;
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

    public boolean isAdmin() {
        return "admin".equalsIgnoreCase(this.role);
    }

    public boolean isWarehouse() {
        return "warehouse".equalsIgnoreCase(this.role);
    }

    public boolean isSales() {
        return "sales".equalsIgnoreCase(this.role);
    }

    public String getRoleDisplayName() {
        if ("warehouse".equalsIgnoreCase(this.role)) {
            return "Nhân viên kho";
        } else if ("sales".equalsIgnoreCase(this.role)) {
            return "Nhân viên bán hàng";
        }
        return "Quản trị viên";
    }
}