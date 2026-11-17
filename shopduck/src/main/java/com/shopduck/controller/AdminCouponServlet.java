package com.shopduck.controller;

import com.shopduck.dao.CouponDAO;
import com.shopduck.model.Coupon;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet("/admin/coupons")
public class AdminCouponServlet extends HttpServlet {

    private CouponDAO couponDAO;

    @Override
    public void init() {
        couponDAO = new CouponDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Coupon> coupons = couponDAO.getAll();
        request.setAttribute("coupons", coupons);

        // Thống kê nhanh
        long totalCount = coupons.size();
        long activeCount = coupons.stream().filter(Coupon::isValid).count();
        long totalUsed = coupons.stream().mapToInt(Coupon::getUsedCount).sum();

        request.setAttribute("totalCount", totalCount);
        request.setAttribute("activeCount", activeCount);
        request.setAttribute("totalUsed", totalUsed);

        String msg = request.getParameter("msg");
        if (msg != null) {
            switch (msg) {
                case "added" -> request.setAttribute("successMessage", "Đã tạo mã giảm giá mới thành công!");
                case "updated" -> request.setAttribute("successMessage", "Đã cập nhật mã giảm giá thành công!");
                case "deleted" -> request.setAttribute("successMessage", "Đã xóa mã giảm giá thành công!");
                case "toggled" -> request.setAttribute("successMessage", "Đã thay đổi trạng thái mã giảm giá!");
                case "exists" -> request.setAttribute("errorMessage", "Mã giảm giá này đã tồn tại trong hệ thống!");
            }
        }

        request.getRequestDispatcher("/admin/coupons.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("add".equalsIgnoreCase(action)) {
            String code = request.getParameter("code");
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String discountType = request.getParameter("discountType");
            String discountValueStr = request.getParameter("discountValue");
            String minOrderStr = request.getParameter("minOrderAmount");
            String maxDiscountStr = request.getParameter("maxDiscountAmount");
            String usageLimitStr = request.getParameter("usageLimit");
            String startDateStr = request.getParameter("startDate");
            String endDateStr = request.getParameter("endDate");
            boolean isActive = "on".equals(request.getParameter("isActive")) || "true".equals(request.getParameter("isActive"));

            if (code == null || code.isBlank()) {
                response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=error");
                return;
            }

            code = code.trim().toUpperCase();
            if (couponDAO.isCodeExists(code, 0)) {
                response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=exists");
                return;
            }

            Coupon c = new Coupon();
            c.setCode(code);
            c.setTitle(title != null && !title.isBlank() ? title.trim() : "Mã giảm giá " + code);
            c.setDescription(description != null ? description.trim() : "");
            c.setDiscountType("PERCENT".equalsIgnoreCase(discountType) ? "PERCENT" : "FIXED");

            try {
                c.setDiscountValue(Double.parseDouble(discountValueStr.trim()));
            } catch (Exception e) {
                c.setDiscountValue(0);
            }

            try {
                c.setMinOrderAmount(minOrderStr != null && !minOrderStr.isBlank() ? Double.parseDouble(minOrderStr.trim()) : 0);
            } catch (Exception e) {
                c.setMinOrderAmount(0);
            }

            try {
                c.setMaxDiscountAmount(maxDiscountStr != null && !maxDiscountStr.isBlank() ? Double.parseDouble(maxDiscountStr.trim()) : 0);
            } catch (Exception e) {
                c.setMaxDiscountAmount(0);
            }

            try {
                c.setUsageLimit(usageLimitStr != null && !usageLimitStr.isBlank() ? Integer.parseInt(usageLimitStr.trim()) : 0);
            } catch (Exception e) {
                c.setUsageLimit(0);
            }

            c.setStartDate(parseTimestamp(startDateStr, true));
            c.setEndDate(parseTimestamp(endDateStr, false));
            c.setActive(isActive);

            couponDAO.add(c);
            response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=added");
            return;
        }

        if ("edit".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("id");
            String code = request.getParameter("code");
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String discountType = request.getParameter("discountType");
            String discountValueStr = request.getParameter("discountValue");
            String minOrderStr = request.getParameter("minOrderAmount");
            String maxDiscountStr = request.getParameter("maxDiscountAmount");
            String usageLimitStr = request.getParameter("usageLimit");
            String startDateStr = request.getParameter("startDate");
            String endDateStr = request.getParameter("endDate");
            boolean isActive = "on".equals(request.getParameter("isActive")) || "true".equals(request.getParameter("isActive"));

            int id = 0;
            try {
                id = Integer.parseInt(idStr);
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/admin/coupons");
                return;
            }

            Coupon c = couponDAO.getById(id);
            if (c != null) {
                code = code != null ? code.trim().toUpperCase() : c.getCode();
                if (couponDAO.isCodeExists(code, id)) {
                    response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=exists");
                    return;
                }

                c.setCode(code);
                c.setTitle(title != null && !title.isBlank() ? title.trim() : c.getTitle());
                c.setDescription(description != null ? description.trim() : "");
                c.setDiscountType("PERCENT".equalsIgnoreCase(discountType) ? "PERCENT" : "FIXED");

                try {
                    c.setDiscountValue(Double.parseDouble(discountValueStr.trim()));
                } catch (Exception ignored) {}

                try {
                    c.setMinOrderAmount(minOrderStr != null && !minOrderStr.isBlank() ? Double.parseDouble(minOrderStr.trim()) : 0);
                } catch (Exception ignored) {}

                try {
                    c.setMaxDiscountAmount(maxDiscountStr != null && !maxDiscountStr.isBlank() ? Double.parseDouble(maxDiscountStr.trim()) : 0);
                } catch (Exception ignored) {}

                try {
                    c.setUsageLimit(usageLimitStr != null && !usageLimitStr.isBlank() ? Integer.parseInt(usageLimitStr.trim()) : 0);
                } catch (Exception ignored) {}

                if (startDateStr != null && !startDateStr.isBlank()) {
                    c.setStartDate(parseTimestamp(startDateStr, true));
                }
                if (endDateStr != null && !endDateStr.isBlank()) {
                    c.setEndDate(parseTimestamp(endDateStr, false));
                }
                c.setActive(isActive);

                couponDAO.update(c);
            }

            response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=updated");
            return;
        }

        if ("toggle".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                try {
                    couponDAO.toggleStatus(Integer.parseInt(idStr));
                } catch (Exception ignored) {}
            }
            response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=toggled");
            return;
        }

        if ("delete".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                try {
                    couponDAO.delete(Integer.parseInt(idStr));
                } catch (Exception ignored) {}
            }
            response.sendRedirect(request.getContextPath() + "/admin/coupons?msg=deleted");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/admin/coupons");
    }

    private Timestamp parseTimestamp(String str, boolean isStart) {
        if (str == null || str.isBlank()) {
            if (isStart) {
                return new Timestamp(System.currentTimeMillis());
            } else {
                // Mặc định hết hạn sau 30 ngày
                return new Timestamp(System.currentTimeMillis() + (30L * 24 * 60 * 60 * 1000L));
            }
        }
        try {
            // Hỗ trợ dạng: yyyy-MM-ddTHH:mm hoặc yyyy-MM-dd
            if (str.contains("T")) {
                LocalDateTime ldt = LocalDateTime.parse(str, DateTimeFormatter.ISO_LOCAL_DATE_TIME);
                return Timestamp.valueOf(ldt);
            } else {
                String full = isStart ? str + " 00:00:00" : str + " 23:59:59";
                return Timestamp.valueOf(full);
            }
        } catch (Exception e) {
            return isStart ? new Timestamp(System.currentTimeMillis()) : new Timestamp(System.currentTimeMillis() + (30L * 24 * 60 * 60 * 1000L));
        }
    }
}
