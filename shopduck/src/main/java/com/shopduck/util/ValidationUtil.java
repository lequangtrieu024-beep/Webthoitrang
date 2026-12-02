package com.shopduck.util;

import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Tiện ích kiểm tra hợp lệ dữ liệu đầu vào dùng chung cho Đăng ký, Quản lý nhân sự, Khách hàng.
 */
public final class ValidationUtil {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );
    private static final Pattern PHONE_VN_PATTERN = Pattern.compile("^0\\d{9}$");
    private static final Pattern USERNAME_PATTERN = Pattern.compile("^[a-zA-Z0-9_]{3,30}$");

    public static final int MIN_PASSWORD_LENGTH = 8;
    public static final Set<String> VALID_EMPLOYEE_ROLES = Set.of("admin", "sales", "warehouse");

    private ValidationUtil() {
    }

    public static boolean isValidEmail(String email) {
        if (email == null) {
            return false;
        }
        String trimmed = email.trim();
        return trimmed.length() <= 100 && EMAIL_PATTERN.matcher(trimmed).matches();
    }

    public static boolean isValidPhone(String phone) {
        if (phone == null) {
            return false;
        }
        String digits = phone.replaceAll("[\\s.-]", "");
        return PHONE_VN_PATTERN.matcher(digits).matches();
    }

    public static String normalizePhone(String phone) {
        if (phone == null) {
            return "";
        }
        return phone.replaceAll("[\\s.-]", "").trim();
    }

    public static boolean isValidUsername(String username) {
        if (username == null) {
            return false;
        }
        return USERNAME_PATTERN.matcher(username.trim()).matches();
    }

    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= MIN_PASSWORD_LENGTH && password.length() <= 128;
    }

    public static boolean isValidEmployeeRole(String role) {
        if (role == null || role.isBlank()) {
            return false;
        }
        return VALID_EMPLOYEE_ROLES.contains(role.trim().toLowerCase(Locale.ROOT));
    }

    public static String normalizeEmployeeRole(String role) {
        if (!isValidEmployeeRole(role)) {
            return null;
        }
        return role.trim().toLowerCase(Locale.ROOT);
    }
}
