package com.shopduck.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class Cart implements Serializable {

    private static final long serialVersionUID = 1L;

    private Map<String, CartItem> items = new LinkedHashMap<>();
    private String couponCode = "";

    public Cart() {
    }

    public synchronized void addItem(Product product, int quantity, String size, String color) {
        if (product == null || quantity <= 0) {
            return;
        }

        CartItem newItem = new CartItem(product, quantity, size, color);
        String key = newItem.getItemKey();

        if (items.containsKey(key)) {
            CartItem existing = items.get(key);
            int newQty = existing.getQuantity() + quantity;
            int maxStock = product.getStock();
            if (maxStock > 0 && newQty > maxStock) {
                newQty = maxStock;
            }
            existing.setQuantity(newQty);
        } else {
            int maxStock = product.getStock();
            if (maxStock > 0 && quantity > maxStock) {
                newItem.setQuantity(maxStock);
            }
            items.put(key, newItem);
        }
    }

    private String findMatchingKey(String inputKey) {
        if (inputKey == null || inputKey.trim().isEmpty()) {
            return items.size() == 1 ? items.keySet().iterator().next() : null;
        }
        String keyTrim = inputKey.trim();

        // 1. Khớp chính xác
        if (items.containsKey(keyTrim)) {
            return keyTrim;
        }

        // 2. Khớp không phân biệt hoa thường
        for (String k : items.keySet()) {
            if (k.equalsIgnoreCase(keyTrim)) {
                return k;
            }
        }

        // 3. Khớp qua productId
        for (Map.Entry<String, CartItem> entry : items.entrySet()) {
            CartItem ci = entry.getValue();
            if (ci.getProduct() != null) {
                String pidStr = String.valueOf(ci.getProduct().getId());
                if (keyTrim.equals(pidStr) || keyTrim.startsWith(pidStr + "_")) {
                    return entry.getKey();
                }
            }
        }

        // 4. Nếu giỏ hàng chỉ có đúng 1 món thì khớp luôn món đó
        if (items.size() == 1) {
            return items.keySet().iterator().next();
        }

        return null;
    }

    public synchronized boolean updateQuantity(String itemKey, int quantity) {
        String matchedKey = findMatchingKey(itemKey);
        if (matchedKey == null) {
            return false;
        }

        if (quantity <= 0) {
            items.remove(matchedKey);
            return true;
        }

        CartItem item = items.get(matchedKey);
        if (item == null) return false;

        int maxStock = item.getProduct() != null ? item.getProduct().getStock() : 99;
        if (maxStock > 0 && quantity > maxStock) {
            quantity = maxStock;
        }
        item.setQuantity(quantity);
        return true;
    }

    public synchronized boolean removeItem(String itemKey) {
        String matchedKey = findMatchingKey(itemKey);
        if (matchedKey != null) {
            items.remove(matchedKey);
            return true;
        }
        return false;
    }

    public synchronized void clear() {
        items.clear();
        couponCode = "";
    }

    public List<CartItem> getItems() {
        return new ArrayList<>(items.values());
    }

    public int getItemCount() {
        return items.size();
    }

    public int getTotalQuantity() {
        int total = 0;
        for (CartItem item : items.values()) {
            total += item.getQuantity();
        }
        return total;
    }

    public double getTotalAmount() {
        double total = 0.0;
        for (CartItem item : items.values()) {
            total += item.getSubtotal();
        }
        return total;
    }

    public BigDecimal getTotalAmountBigDecimal() {
        return BigDecimal.valueOf(getTotalAmount());
    }

    public double getShippingFee() {
        if (items.isEmpty()) {
            return 0.0;
        }
        // Miễn phí vận chuyển cho đơn hàng từ 500.000đ trở lên
        return getTotalAmount() >= 500000.0 ? 0.0 : 30000.0;
    }

    public BigDecimal getShippingFeeBigDecimal() {
        return BigDecimal.valueOf(getShippingFee());
    }

    public double getDiscountAmount() {
        return getDiscountAmount(this.couponCode);
    }

    public double getDiscountAmount(String coupon) {
        if (coupon == null || coupon.trim().isEmpty()) {
            return 0.0;
        }
        try {
            com.shopduck.dao.CouponDAO dao = new com.shopduck.dao.CouponDAO();
            com.shopduck.model.Coupon c = dao.getByCode(coupon.trim());
            if (c != null && c.isValid()) {
                return c.calculateDiscount(getTotalAmount());
            }
        } catch (Exception e) {
            if ("SHOPDUCK10".equalsIgnoreCase(coupon.trim())) {
                return getTotalAmount() * 0.10;
            }
        }
        return 0.0;
    }

    public BigDecimal getDiscountAmountBigDecimal() {
        return BigDecimal.valueOf(getDiscountAmount());
    }

    public double getGrandTotal() {
        return getGrandTotal(this.couponCode);
    }

    public double getGrandTotal(String coupon) {
        if (items.isEmpty()) {
            return 0.0;
        }
        double total = getTotalAmount() + getShippingFee() - getDiscountAmount(coupon);
        return Math.max(total, 0.0);
    }

    public BigDecimal getGrandTotalBigDecimal() {
        return BigDecimal.valueOf(getGrandTotal());
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }

    public String getCouponCode() {
        return couponCode;
    }

    public void setCouponCode(String couponCode) {
        this.couponCode = couponCode != null ? couponCode.trim() : "";
    }
}
