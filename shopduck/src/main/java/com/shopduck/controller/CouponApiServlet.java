package com.shopduck.controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.shopduck.dao.CouponDAO;
import com.shopduck.model.Cart;
import com.shopduck.model.Coupon;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.DecimalFormat;
import java.util.List;

@WebServlet("/api/coupon")
public class CouponApiServlet extends HttpServlet {

    private final CouponDAO couponDAO = new CouponDAO();
    private final Gson gson = new Gson();
    private final DecimalFormat currencyFormatter = new DecimalFormat("#,###đ");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        String action = request.getParameter("action");

        // Lấy danh sách mã giảm giá đang hoạt động để hiển thị cho khách
        if ("list".equalsIgnoreCase(action) || action == null) {
            List<Coupon> activeCoupons = couponDAO.getActiveAvailable();
            JsonArray arr = new JsonArray();

            for (Coupon c : activeCoupons) {
                JsonObject item = new JsonObject();
                item.addProperty("id", c.getId());
                item.addProperty("code", c.getCode());
                item.addProperty("title", c.getTitle());
                item.addProperty("description", c.getDescription());
                item.addProperty("discountType", c.getDiscountType());
                item.addProperty("discountValue", c.getDiscountValue());
                item.addProperty("minOrderAmount", c.getMinOrderAmount());
                item.addProperty("maxDiscountAmount", c.getMaxDiscountAmount());
                item.addProperty("formattedExpiry", c.getFormattedExpiry());
                item.addProperty("remainingTimeText", c.getRemainingTimeText());

                // Mô tả tóm tắt mức giảm
                String discountLabel;
                if ("PERCENT".equalsIgnoreCase(c.getDiscountType())) {
                    discountLabel = "Giảm " + (long) c.getDiscountValue() + "%";
                    if (c.getMaxDiscountAmount() > 0) {
                        discountLabel += " (tối đa " + currencyFormatter.format(c.getMaxDiscountAmount()) + ")";
                    }
                } else {
                    discountLabel = "Giảm " + currencyFormatter.format(c.getDiscountValue());
                }
                item.addProperty("discountLabel", discountLabel);

                arr.add(item);
            }

            JsonObject resp = new JsonObject();
            resp.addProperty("success", true);
            resp.add("coupons", arr);
            out.print(gson.toJson(resp));
            return;
        }

        JsonObject resp = new JsonObject();
        resp.addProperty("success", false);
        resp.addProperty("message", "Hành động không hợp lệ");
        out.print(gson.toJson(resp));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        JsonObject resp = new JsonObject();

        String action = request.getParameter("action");
        String code = request.getParameter("code");
        String amountStr = request.getParameter("subtotal");

        HttpSession session = request.getSession(false);
        Cart cart = session != null ? (Cart) session.getAttribute("cart") : null;

        double subtotal = 0;
        if (cart != null && !cart.isEmpty()) {
            subtotal = cart.getTotalAmount();
        } else if (amountStr != null && !amountStr.isBlank()) {
            try {
                subtotal = Double.parseDouble(amountStr.trim());
            } catch (Exception ignored) {}
        }

        // 1. ÁP DỤNG MÃ
        if ("apply".equalsIgnoreCase(action)) {
            if (code == null || code.trim().isEmpty()) {
                resp.addProperty("success", false);
                resp.addProperty("message", "Vui lòng nhập mã giảm giá");
                out.print(gson.toJson(resp));
                return;
            }

            Coupon coupon = couponDAO.getByCode(code.trim());
            if (coupon == null) {
                resp.addProperty("success", false);
                resp.addProperty("message", "Mã giảm giá \"" + code.trim().toUpperCase() + "\" không tồn tại");
                out.print(gson.toJson(resp));
                return;
            }

            // Kiểm tra tính hợp lệ
            String valMsg = coupon.getValidationMessage(subtotal);
            if (valMsg != null) {
                resp.addProperty("success", false);
                resp.addProperty("message", valMsg);
                out.print(gson.toJson(resp));
                return;
            }

            // Tính số tiền giảm
            double discountAmount = coupon.calculateDiscount(subtotal);
            double shippingFee = cart != null ? cart.getShippingFee() : (subtotal >= 500000 ? 0 : 30000);
            double grandTotal = Math.max(0, subtotal + shippingFee - discountAmount);

            // Lưu vào session cart nếu có
            if (cart != null) {
                cart.setCouponCode(coupon.getCode());
            }

            resp.addProperty("success", true);
            resp.addProperty("code", coupon.getCode());
            resp.addProperty("title", coupon.getTitle());
            resp.addProperty("discountAmount", discountAmount);
            resp.addProperty("discountFormatted", "-" + currencyFormatter.format(discountAmount));
            resp.addProperty("subtotal", subtotal);
            resp.addProperty("shippingFee", shippingFee);
            resp.addProperty("grandTotal", grandTotal);
            resp.addProperty("grandTotalFormatted", currencyFormatter.format(grandTotal));
            resp.addProperty("formattedExpiry", coupon.getFormattedExpiry());
            resp.addProperty("remainingTimeText", coupon.getRemainingTimeText());
            resp.addProperty("message", "Áp dụng mã \"" + coupon.getCode() + "\" thành công! Bạn được giảm " + currencyFormatter.format(discountAmount));

            out.print(gson.toJson(resp));
            return;
        }

        // 2. HỦY BỎ MÃ
        if ("remove".equalsIgnoreCase(action)) {
            if (cart != null) {
                cart.setCouponCode("");
            }
            double shippingFee = cart != null ? cart.getShippingFee() : (subtotal >= 500000 ? 0 : 30000);
            double grandTotal = subtotal + shippingFee;

            resp.addProperty("success", true);
            resp.addProperty("discountAmount", 0);
            resp.addProperty("discountFormatted", "-0đ");
            resp.addProperty("grandTotal", grandTotal);
            resp.addProperty("grandTotalFormatted", currencyFormatter.format(grandTotal));
            resp.addProperty("message", "Đã gỡ mã giảm giá");
            out.print(gson.toJson(resp));
            return;
        }

        resp.addProperty("success", false);
        resp.addProperty("message", "Hành động không hợp lệ");
        out.print(gson.toJson(resp));
    }
}
