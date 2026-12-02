package com.shopduck.model;

import java.io.Serializable;
import java.math.BigDecimal;

public class CartItem implements Serializable {

    private static final long serialVersionUID = 1L;

    private Product product;
    private int quantity;
    private String size;
    private String color;

    public CartItem() {
    }

    public CartItem(Product product, int quantity, String size, String color) {
        this.product = product;
        this.quantity = quantity;
        this.size = (size != null && !size.trim().isEmpty()) ? size.trim() : "M";
        this.color = (color != null && !color.trim().isEmpty()) ? color.trim() : "Mặc định";
    }

    public static String toSafeKey(String str) {
        if (str == null || str.trim().isEmpty()) return "default";
        String s = str.trim().toLowerCase();
        s = s.replace("đ", "d");
        String nfd = java.text.Normalizer.normalize(s, java.text.Normalizer.Form.NFD);
        String cleaned = nfd.replaceAll("\\p{InCombiningDiacriticalMarks}+", "");
        return cleaned.replaceAll("[^a-z0-9]", "_").replaceAll("_+", "_");
    }

    public String getItemKey() {
        if (product == null) {
            return "";
        }
        return product.getId() + "_" + toSafeKey(size) + "_" + toSafeKey(color);
    }

    public double getSubtotal() {
        return getSubtotalBigDecimal().doubleValue();
    }

    public BigDecimal getSubtotalBigDecimal() {
        if (product == null) {
            return BigDecimal.ZERO;
        }
        return BigDecimal.valueOf(product.getPrice()).multiply(BigDecimal.valueOf(quantity));
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public String getSize() {
        return size;
    }

    public void setSize(String size) {
        this.size = size;
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }
}
