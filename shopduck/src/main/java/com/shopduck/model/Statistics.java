package com.shopduck.model;

public class Statistics {

    private double totalRevenue;
    private int totalOrders;
    private int newCustomers;
    private int totalProductsSold;

    private int pendingOrders;
    private int processingOrders;
    private int shippingOrders;
    private int completedOrders;
    private int completedInPeriod;
    private int returningOrders;
    private int returnedOrders;
    private int cancelledOrders;

    private double pendingPercent;
    private double processingPercent;
    private double shippingPercent;
    private double completedPercent;
    private double returnedPercent;
    private double cancelledPercent;
    private double cancelReturnPercent;

    private double revenueGrowth;
    private double ordersGrowth;
    private double customersGrowth;
    private double productsGrowth;

    private double averageOrderValue;
    private double completionRate;

    public double getAverageOrderValue() {
        return averageOrderValue;
    }

    public void setAverageOrderValue(double averageOrderValue) {
        this.averageOrderValue = averageOrderValue;
    }

    public double getCompletionRate() {
        return completionRate;
    }

    public void setCompletionRate(double completionRate) {
        this.completionRate = completionRate;
    }

    public double getRevenueGrowth() {
        return revenueGrowth;
    }

    public void setRevenueGrowth(double revenueGrowth) {
        this.revenueGrowth = revenueGrowth;
    }

    public double getOrdersGrowth() {
        return ordersGrowth;
    }

    public void setOrdersGrowth(double ordersGrowth) {
        this.ordersGrowth = ordersGrowth;
    }

    public double getCustomersGrowth() {
        return customersGrowth;
    }

    public void setCustomersGrowth(double customersGrowth) {
        this.customersGrowth = customersGrowth;
    }

    public double getProductsGrowth() {
        return productsGrowth;
    }

    public void setProductsGrowth(double productsGrowth) {
        this.productsGrowth = productsGrowth;
    }

    // Giá trị tuyệt đối để hiển thị (dấu +/- đã thể hiện qua icon/class riêng)
    public double getRevenueGrowthAbs() {
        return Math.abs(revenueGrowth);
    }

    public double getOrdersGrowthAbs() {
        return Math.abs(ordersGrowth);
    }

    public double getCustomersGrowthAbs() {
        return Math.abs(customersGrowth);
    }

    public double getProductsGrowthAbs() {
        return Math.abs(productsGrowth);
    }

    public double getPendingPercent() {
        return pendingPercent;
    }

    public void setPendingPercent(double pendingPercent) {
        this.pendingPercent = pendingPercent;
    }

    public double getShippingPercent() {
        return shippingPercent;
    }

    public void setShippingPercent(double shippingPercent) {
        this.shippingPercent = shippingPercent;
    }

    public double getCompletedPercent() {
        return completedPercent;
    }

    public void setCompletedPercent(double completedPercent) {
        this.completedPercent = completedPercent;
    }

    public double getCancelledPercent() {
        return cancelledPercent;
    }

    public void setCancelledPercent(double cancelledPercent) {
        this.cancelledPercent = cancelledPercent;
    }

    public Statistics() {
    }

    public double getTotalRevenue() {
        return totalRevenue;
    }

    public void setTotalRevenue(double totalRevenue) {
        this.totalRevenue = totalRevenue;
    }

    public int getTotalOrders() {
        return totalOrders;
    }

    public void setTotalOrders(int totalOrders) {
        this.totalOrders = totalOrders;
    }

    public int getNewCustomers() {
        return newCustomers;
    }

    public void setNewCustomers(int newCustomers) {
        this.newCustomers = newCustomers;
    }

    public int getTotalProductsSold() {
        return totalProductsSold;
    }

    public void setTotalProductsSold(int totalProductsSold) {
        this.totalProductsSold = totalProductsSold;
    }

    public int getPendingOrders() {
        return pendingOrders;
    }

    public void setPendingOrders(int pendingOrders) {
        this.pendingOrders = pendingOrders;
    }

    public int getShippingOrders() {
        return shippingOrders;
    }

    public void setShippingOrders(int shippingOrders) {
        this.shippingOrders = shippingOrders;
    }

    public int getCompletedOrders() {
        return completedOrders;
    }

    public void setCompletedOrders(int completedOrders) {
        this.completedOrders = completedOrders;
    }

    public int getCancelledOrders() {
        return cancelledOrders;
    }

    public void setCancelledOrders(int cancelledOrders) {
        this.cancelledOrders = cancelledOrders;
    }

    public int getProcessingOrders() {
        return processingOrders;
    }

    public void setProcessingOrders(int processingOrders) {
        this.processingOrders = processingOrders;
    }

    public int getCompletedInPeriod() {
        return completedInPeriod;
    }

    public void setCompletedInPeriod(int completedInPeriod) {
        this.completedInPeriod = completedInPeriod;
    }

    public int getReturningOrders() {
        return returningOrders;
    }

    public void setReturningOrders(int returningOrders) {
        this.returningOrders = returningOrders;
    }

    public int getReturnedOrders() {
        return returnedOrders;
    }

    public void setReturnedOrders(int returnedOrders) {
        this.returnedOrders = returnedOrders;
    }

    public double getProcessingPercent() {
        return processingPercent;
    }

    public void setProcessingPercent(double processingPercent) {
        this.processingPercent = processingPercent;
    }

    public double getReturnedPercent() {
        return returnedPercent;
    }

    public void setReturnedPercent(double returnedPercent) {
        this.returnedPercent = returnedPercent;
    }

    public double getCancelReturnPercent() {
        return cancelReturnPercent;
    }

    public void setCancelReturnPercent(double cancelReturnPercent) {
        this.cancelReturnPercent = cancelReturnPercent;
    }
}