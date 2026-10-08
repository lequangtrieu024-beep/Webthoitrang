package com.shopduck.model;

public class Product {

    private int id;
    private String code;
    private String name;
    private int categoryId;             // Danh mục lớn (Cha)
    private String categoryName;
    private Integer subCategoryId;      // Danh mục con (null nếu không có)
    private String subCategoryName;
    private Integer supplierId;         // Nhà cung cấp
    private String supplierName;
    private double price;
    private int stock;
    private String status;
    private String image;
    private String description;
    private java.util.List<ProductColorQuantity> colorQuantities = new java.util.ArrayList<>();

    public Product() {
    }

    public Product(int id, String code, String name, int categoryId,
                   String categoryName, double price, int stock,
                   String status, String image, String description) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.price = price;
        this.stock = stock;
        this.status = status;
        this.image = image;
        this.description = description;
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

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public Integer getSubCategoryId() {
        return subCategoryId;
    }

    public void setSubCategoryId(Integer subCategoryId) {
        this.subCategoryId = subCategoryId;
    }

    public String getSubCategoryName() {
        return subCategoryName;
    }

    public void setSubCategoryName(String subCategoryName) {
        this.subCategoryName = subCategoryName;
    }

    public Integer getSupplierId() {
        return supplierId;
    }

    public void setSupplierId(Integer supplierId) {
        this.supplierId = supplierId;
    }

    public String getSupplierName() {
        return supplierName;
    }

    public void setSupplierName(String supplierName) {
        this.supplierName = supplierName;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public int getQuantity() {
        return stock;
    }

    public void setQuantity(int quantity) {
        this.stock = quantity;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public java.util.List<ProductColorQuantity> getColorQuantities() {
        return colorQuantities;
    }

    public void setColorQuantities(java.util.List<ProductColorQuantity> colorQuantities) {
        this.colorQuantities = colorQuantities != null ? colorQuantities : new java.util.ArrayList<>();
    }
}
