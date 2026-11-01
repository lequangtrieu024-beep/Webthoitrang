package com.shopduck.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Order {

    private int id;
    private String code;
    private int customerId;

    private String customerName;
    private String customerEmail;
    private String customerPhone;

    private BigDecimal totalAmount;
    private String status;
    private String paymentMethod;
    private String shippingAddress;
    private Timestamp createdAt;

    public Order() {
    }

    public Order(int id, String code, int customerId,
            String customerName, String customerEmail, String customerPhone,
            BigDecimal totalAmount, String status,
            String paymentMethod, String shippingAddress,
            Timestamp createdAt) {

        this.id = id;
        this.code = code;
        this.customerId = customerId;
        this.customerName = customerName;
        this.customerEmail = customerEmail;
        this.customerPhone = customerPhone;
        this.totalAmount = totalAmount;
        this.status = status;
        this.paymentMethod = paymentMethod;
        this.shippingAddress = shippingAddress;
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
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

    public BigDecimal getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(BigDecimal totalAmount) {
        this.totalAmount = totalAmount;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getShippingAddress() {
        return shippingAddress;
    }

    public void setShippingAddress(String shippingAddress) {
        this.shippingAddress = shippingAddress;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    private String returnBank;
    private String returnAccountNumber;
    private String returnAccountName;
    private String returnReason;

    public String getReturnBank() {
        return returnBank;
    }

    public void setReturnBank(String returnBank) {
        this.returnBank = returnBank;
    }

    public String getReturnAccountNumber() {
        return returnAccountNumber;
    }

    public void setReturnAccountNumber(String returnAccountNumber) {
        this.returnAccountNumber = returnAccountNumber;
    }

    public String getReturnAccountName() {
        return returnAccountName;
    }

    public void setReturnAccountName(String returnAccountName) {
        this.returnAccountName = returnAccountName;
    }

    public String getReturnReason() {
        return returnReason;
    }

    public void setReturnReason(String returnReason) {
        this.returnReason = returnReason;
    }

    private String couponCode;
    private BigDecimal discountAmount = BigDecimal.ZERO;

    public String getCouponCode() {
        return couponCode;
    }

    public void setCouponCode(String couponCode) {
        this.couponCode = couponCode;
    }

    public BigDecimal getDiscountAmount() {
        return discountAmount != null ? discountAmount : BigDecimal.ZERO;
    }

    public void setDiscountAmount(BigDecimal discountAmount) {
        this.discountAmount = discountAmount;
    }

    private java.util.List<OrderDetail> orderDetails;

    public java.util.List<OrderDetail> getOrderDetails() {
        return orderDetails;
    }

    public void setOrderDetails(java.util.List<OrderDetail> orderDetails) {
        this.orderDetails = orderDetails;
    }
}