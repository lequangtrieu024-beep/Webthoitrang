package com.shopduck.service;

import com.shopduck.model.Coupon;
import com.shopduck.util.HtmlEscapeUtil;
import com.shopduck.util.ValidationUtil;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.HashSet;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class BusinessLogicAndValidationTest {

    @Test
    void couponCalculateDiscountUsesBigDecimalAndRespectsCaps() {
        Coupon percentCoupon = new Coupon(
                "SAVE10", "Giảm 10%", "", "PERCENT", 10.0,
                100_000, 50_000, 100,
                new Timestamp(System.currentTimeMillis() - 60_000),
                new Timestamp(System.currentTimeMillis() + 600_000)
        );

        assertEquals(new BigDecimal("20000"), percentCoupon.calculateDiscount(new BigDecimal("200000")));
        assertEquals(new BigDecimal("50000"), percentCoupon.calculateDiscount(new BigDecimal("1000000")));
        assertEquals(BigDecimal.ZERO, percentCoupon.calculateDiscount(new BigDecimal("50000")));

        Coupon fixedCoupon = new Coupon(
                "FIX50", "Giảm 50K", "", "FIXED", 50_000,
                0, 0, 10, null, null
        );
        assertEquals(new BigDecimal("30000"), fixedCoupon.calculateDiscount(new BigDecimal("30000")));
    }

    @Test
    void orderCodeGeneratorCreatesHighEntropyUniqueCodes() {
        Set<String> codes = new HashSet<>();
        for (int i = 0; i < 500; i++) {
            String code = OrderService.generateSecureOrderCode();
            assertTrue(code.matches("^DH[0-9A-Z]{10}$"), "Unexpected code format: " + code);
            codes.add(code);
        }
        assertEquals(500, codes.size());
    }

    @Test
    void orderStateMachineAllowsValidAndBlocksInvalidTransitions() {
        assertTrue(OrderService.isValidTransition("pending", "processing"));
        assertTrue(OrderService.isValidTransition("processing", "shipping"));
        assertTrue(OrderService.isValidTransition("shipping", "completed"));
        assertTrue(OrderService.isValidTransition("completed", "returning"));
        assertTrue(OrderService.isValidTransition("returning", "returned"));

        assertFalse(OrderService.isValidTransition("shipping", "cancelled"));
        assertFalse(OrderService.isValidTransition("cancelled", "processing"));
        assertFalse(OrderService.isValidTransition("returned", "completed"));
    }

    @Test
    void validationUtilEnforcesEmailPhonePasswordAndEmployeeRole() {
        assertTrue(ValidationUtil.isValidEmail("user@shopduck.vn"));
        assertFalse(ValidationUtil.isValidEmail("not-an-email"));

        assertTrue(ValidationUtil.isValidPhone("0901234567"));
        assertFalse(ValidationUtil.isValidPhone("abc123"));
        assertFalse(ValidationUtil.isValidPhone("090123"));

        assertTrue(ValidationUtil.isValidPassword("StrongPass1"));
        assertFalse(ValidationUtil.isValidPassword("123456"));

        assertEquals("sales", ValidationUtil.normalizeEmployeeRole("SALES"));
        assertNull(ValidationUtil.normalizeEmployeeRole("superadmin"));
    }

    @Test
    void rateLimitServiceLocksAfterMaxAttempts() {
        RateLimitService.clearAllForTest();
        String key = "login:cust:127.0.0.1:tester";
        for (int i = 0; i < RateLimitService.LOGIN_MAX_ATTEMPTS; i++) {
            assertFalse(RateLimitService.isBlocked(key, RateLimitService.LOGIN_MAX_ATTEMPTS, RateLimitService.LOGIN_WINDOW_MS));
            RateLimitService.recordFailure(key, RateLimitService.LOGIN_WINDOW_MS);
        }
        assertTrue(RateLimitService.isBlocked(key, RateLimitService.LOGIN_MAX_ATTEMPTS, RateLimitService.LOGIN_WINDOW_MS));
        RateLimitService.reset(key);
        assertFalse(RateLimitService.isBlocked(key, RateLimitService.LOGIN_MAX_ATTEMPTS, RateLimitService.LOGIN_WINDOW_MS));
    }

    @Test
    void htmlEscapeUtilNeutralizesXssPayloads() {
        String escaped = HtmlEscapeUtil.escapeHtml("<script>alert('xss')</script>");
        assertFalse(escaped.contains("<"));
        assertFalse(escaped.contains(">"));
        assertTrue(escaped.contains("&lt;script&gt;"));
    }
}
