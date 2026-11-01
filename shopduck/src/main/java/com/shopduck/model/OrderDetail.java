package com.shopduck.model;

import java.math.BigDecimal;

public class OrderDetail {

    private int id;
    private int orderId;
    private int productId;
    private String productName;
    private String productImage;
    private String size;
    private String color;
    private int quantity;
    private BigDecimal price;
    private BigDecimal subtotal;

    public OrderDetail() {
        this.size = "M";
        this.color = "Mặc định";
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getProductImage() { return productImage; }
    public void setProductImage(String productImage) { this.productImage = productImage; }

    public String getSize() { return size != null ? size : "M"; }
    public void setSize(String size) { this.size = size; }

    public String getColor() { return color != null ? color : "Mặc định"; }
    public void setColor(String color) { this.color = color; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
}