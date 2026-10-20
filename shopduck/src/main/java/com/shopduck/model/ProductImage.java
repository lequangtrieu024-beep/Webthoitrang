package com.shopduck.model;

public class ProductImage {

    private int id;
    private int productId;
    private String imageUrl;
    private String colorName;
    private String colorCode;
    private boolean isPrimary;
    private int sortOrder;
    private int quantity;

    public ProductImage() {
    }

    public ProductImage(int id, int productId, String imageUrl, String colorName, String colorCode, boolean isPrimary, int sortOrder) {
        this.id = id;
        this.productId = productId;
        this.imageUrl = imageUrl;
        this.colorName = colorName;
        this.colorCode = colorCode;
        this.isPrimary = isPrimary;
        this.sortOrder = sortOrder;
        this.quantity = 0;
    }

    public ProductImage(int id, int productId, String imageUrl, String colorName, String colorCode, boolean isPrimary, int sortOrder, int quantity) {
        this.id = id;
        this.productId = productId;
        this.imageUrl = imageUrl;
        this.colorName = colorName;
        this.colorCode = colorCode;
        this.isPrimary = isPrimary;
        this.sortOrder = sortOrder;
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

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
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

    public boolean isPrimary() {
        return isPrimary;
    }

    public void setPrimary(boolean primary) {
        isPrimary = primary;
    }

    public int getSortOrder() {
        return sortOrder;
    }

    public void setSortOrder(int sortOrder) {
        this.sortOrder = sortOrder;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }
}
