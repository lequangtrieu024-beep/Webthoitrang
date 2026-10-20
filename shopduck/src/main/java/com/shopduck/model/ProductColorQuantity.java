package com.shopduck.model;

import java.io.Serializable;

public class ProductColorQuantity implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int productId;
    private String colorName;
    private String colorCode;
    private int quantity;

    public ProductColorQuantity() {
    }

    public ProductColorQuantity(int productId, String colorName, String colorCode, int quantity) {
        this.productId = productId;
        this.colorName = colorName;
        this.colorCode = colorCode;
        this.quantity = quantity;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getColorName() {
        return colorName;
    }

    public void setColorName(String colorName) {
        this.colorName = colorName;
    }

    public String getColorCode() {
        return colorCode;
    }

    public void setColorCode(String colorCode) {
        this.colorCode = colorCode;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }
}
