package com.shopduck.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Coupon implements Serializable {

    private static final long serialVersionUID = 1L;

    private int id;
    private String code;                  // Mã giảm giá viết hoa (VD: DUCK20K, SHOP10)
    private String title;                 // Tiêu đề khuyến mãi (VD: Giảm 20K cho đơn từ 100K)
    private String description;           // Mô tả chi tiết
    private String discountType;          // FIXED (VNĐ) hoặc PERCENT (%)
    private double discountValue;         // Giá trị giảm (VD: 20000 hoặc 10)
    private double minOrderAmount;        // Giá trị đơn hàng tối thiểu
    private double maxDiscountAmount;     // Mức giảm tối đa (dành cho PERCENT, 0 là không giới hạn)
    private int usageLimit;               // Số lượt sử dụng tối đa (0 là không giới hạn)
    private int usedCount;                // Số lượt đã dùng
    private Timestamp startDate;          // Ngày bắt đầu hiệu lực
    private Timestamp endDate;            // Ngày hết hạn hiệu lực
    private boolean active;               // Trạng thái bật / tắt
    private Timestamp createdAt;

    public Coupon() {
        this.discountType = "FIXED";
        this.active = true;
    }

    public Coupon(String code, String title, String description, String discountType, double discountValue,
                  double minOrderAmount, double maxDiscountAmount, int usageLimit, Timestamp startDate, Timestamp endDate) {
        this.code = code != null ? code.trim().toUpperCase() : "";
        this.title = title;
        this.description = description;
        this.discountType = discountType != null ? discountType.toUpperCase() : "FIXED";
        this.discountValue = discountValue;
        this.minOrderAmount = minOrderAmount;
        this.maxDiscountAmount = maxDiscountAmount;
        this.usageLimit = usageLimit;
        this.usedCount = 0;
        this.startDate = startDate;
        this.endDate = endDate;
        this.active = true;
    }

    /**
     * Kiểm tra mã có đang còn hiệu lực không
     */
    public boolean isValid() {
        if (!active) return false;
        long now = System.currentTimeMillis();
        if (startDate != null && now < startDate.getTime()) return false;
        if (endDate != null && now > endDate.getTime()) return false;
        if (usageLimit > 0 && usedCount >= usageLimit) return false;
        return true;
    }

    /**
     * Kiểm tra tính hợp lệ kèm lý do
     */
    public String getValidationMessage(double orderAmount) {
        if (!active) {
            return "Mã giảm giá đã bị tạm dừng.";
        }
        long now = System.currentTimeMillis();
        if (startDate != null && now < startDate.getTime()) {
            return "Mã giảm giá chưa đến ngày sử dụng.";
        }
        if (endDate != null && now > endDate.getTime()) {
            return "Mã giảm giá đã hết hạn sử dụng.";
        }
        if (usageLimit > 0 && usedCount >= usageLimit) {
            return "Mã giảm giá đã hết lượt sử dụng.";
        }
        if (minOrderAmount > 0 && orderAmount < minOrderAmount) {
            double missing = minOrderAmount - orderAmount;
            return String.format("Đơn hàng chưa đạt mức tối thiểu %,.0fđ (còn thiếu %,.0fđ).", minOrderAmount, missing);
        }
        return null; // Hợp lệ
    }

    /**
     * Tính toán số tiền được giảm theo giá trị đơn hàng bằng BigDecimal (tránh sai số dấu phẩy động).
     */
    public BigDecimal calculateDiscount(BigDecimal orderAmount) {
        if (orderAmount == null || orderAmount.compareTo(BigDecimal.ZERO) <= 0 || !isValid()) {
            return BigDecimal.ZERO;
        }
        BigDecimal minOrder = BigDecimal.valueOf(minOrderAmount);
        if (minOrderAmount > 0 && orderAmount.compareTo(minOrder) < 0) {
            return BigDecimal.ZERO;
        }

        BigDecimal discount;
        if ("PERCENT".equalsIgnoreCase(discountType)) {
            BigDecimal rate = BigDecimal.valueOf(discountValue).divide(new BigDecimal("100"), 6, RoundingMode.HALF_UP);
            discount = orderAmount.multiply(rate).setScale(0, RoundingMode.HALF_UP);
            if (maxDiscountAmount > 0) {
                BigDecimal maxCap = BigDecimal.valueOf(maxDiscountAmount).setScale(0, RoundingMode.HALF_UP);
                if (discount.compareTo(maxCap) > 0) {
                    discount = maxCap;
                }
            }
        } else {
            discount = BigDecimal.valueOf(discountValue).setScale(0, RoundingMode.HALF_UP);
        }

        if (discount.compareTo(BigDecimal.ZERO) < 0) {
            return BigDecimal.ZERO;
        }
        return discount.min(orderAmount);
    }

    /**
     * Tính toán số tiền được giảm theo giá trị đơn hàng
     */
    public double calculateDiscount(double orderAmount) {
        return calculateDiscount(BigDecimal.valueOf(orderAmount)).doubleValue();
    }

    /**
     * Định dạng hạn dùng hiển thị cho khách hàng (VD: "23:59 20/09/2026")
     */
    public String getFormattedExpiry() {
        if (endDate == null) return "Vô thời hạn";
        LocalDateTime ldt = endDate.toLocalDateTime();
        return ldt.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
    }

    /**
     * Tính số ngày hoặc giờ còn lại
     */
    public String getRemainingTimeText() {
        if (endDate == null) return "Vô thời hạn";
        long now = System.currentTimeMillis();
        long diff = endDate.getTime() - now;
        if (diff <= 0) return "Đã hết hạn";
        long hours = diff / (1000 * 60 * 60);
        long days = hours / 24;
        if (days > 0) {
            return "Còn " + days + " ngày";
        } else if (hours > 0) {
            return "Còn " + hours + " giờ";
        } else {
            long mins = Math.max(1, diff / (1000 * 60));
            return "Còn " + mins + " phút";
        }
    }

    // Getters & Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code != null ? code.trim().toUpperCase() : ""; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getDiscountType() { return discountType; }
    public void setDiscountType(String discountType) { this.discountType = discountType; }

    public double getDiscountValue() { return discountValue; }
    public void setDiscountValue(double discountValue) { this.discountValue = discountValue; }

    public double getMinOrderAmount() { return minOrderAmount; }
    public void setMinOrderAmount(double minOrderAmount) { this.minOrderAmount = minOrderAmount; }

    public double getMaxDiscountAmount() { return maxDiscountAmount; }
    public void setMaxDiscountAmount(double maxDiscountAmount) { this.maxDiscountAmount = maxDiscountAmount; }

    public int getUsageLimit() { return usageLimit; }
    public void setUsageLimit(int usageLimit) { this.usageLimit = usageLimit; }

    public int getUsedCount() { return usedCount; }
    public void setUsedCount(int usedCount) { this.usedCount = usedCount; }

    public Timestamp getStartDate() { return startDate; }
    public void setStartDate(Timestamp startDate) { this.startDate = startDate; }

    public Timestamp getEndDate() { return endDate; }
    public void setEndDate(Timestamp endDate) { this.endDate = endDate; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
