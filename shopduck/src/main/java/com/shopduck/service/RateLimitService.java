package com.shopduck.service;

import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Bộ giới hạn tần suất (rate limiter) theo cửa sổ trượt đơn giản trong bộ nhớ:
 * - Chống brute-force đăng nhập (5 lần sai / 15 phút)
 * - Chống lạm dụng tra cứu đơn hàng & chatbot OpenAI
 */
public final class RateLimitService {

    public static final int LOGIN_MAX_ATTEMPTS = 5;
    public static final long LOGIN_WINDOW_MS = 15 * 60 * 1000L;

    public static final int TRACK_ORDER_MAX_ATTEMPTS = 15;
    public static final long TRACK_ORDER_WINDOW_MS = 5 * 60 * 1000L;

    public static final int CHATBOT_MAX_REQUESTS = 20;
    public static final long CHATBOT_WINDOW_MS = 5 * 60 * 1000L;

    private static final int MAX_ENTRIES = 10_000;

    private static final class WindowCounter {
        long windowStartMs;
        int count;

        WindowCounter(long now) {
            this.windowStartMs = now;
            this.count = 0;
        }
    }

    private static final ConcurrentHashMap<String, WindowCounter> COUNTERS = new ConcurrentHashMap<>();

    private RateLimitService() {
    }

    public static boolean isBlocked(String key, int maxAttempts, long windowMs) {
        return isBlockedAt(key, maxAttempts, windowMs, System.currentTimeMillis());
    }

    static boolean isBlockedAt(String key, int maxAttempts, long windowMs, long nowMs) {
        if (key == null || key.isBlank()) {
            return false;
        }
        WindowCounter counter = COUNTERS.get(key);
        if (counter == null) {
            return false;
        }
        synchronized (counter) {
            if (nowMs - counter.windowStartMs >= windowMs) {
                COUNTERS.remove(key, counter);
                return false;
            }
            return counter.count >= maxAttempts;
        }
    }

    public static void recordFailure(String key, long windowMs) {
        recordFailureAt(key, windowMs, System.currentTimeMillis());
    }

    static void recordFailureAt(String key, long windowMs, long nowMs) {
        if (key == null || key.isBlank()) {
            return;
        }
        evictIfNeeded(nowMs, windowMs);
        WindowCounter counter = COUNTERS.computeIfAbsent(key, k -> new WindowCounter(nowMs));
        synchronized (counter) {
            if (nowMs - counter.windowStartMs >= windowMs) {
                counter.windowStartMs = nowMs;
                counter.count = 1;
            } else {
                counter.count++;
            }
        }
    }

    public static void reset(String key) {
        if (key != null) {
            COUNTERS.remove(key);
        }
    }

    public static boolean tryConsume(String key, int maxRequests, long windowMs) {
        return tryConsumeAt(key, maxRequests, windowMs, System.currentTimeMillis());
    }

    static boolean tryConsumeAt(String key, int maxRequests, long windowMs, long nowMs) {
        if (key == null || key.isBlank()) {
            return false;
        }
        evictIfNeeded(nowMs, windowMs);
        WindowCounter counter = COUNTERS.computeIfAbsent(key, k -> new WindowCounter(nowMs));
        synchronized (counter) {
            if (nowMs - counter.windowStartMs >= windowMs) {
                counter.windowStartMs = nowMs;
                counter.count = 1;
                return true;
            }
            if (counter.count >= maxRequests) {
                return false;
            }
            counter.count++;
            return true;
        }
    }

    static void clearAllForTest() {
        COUNTERS.clear();
    }

    private static void evictIfNeeded(long nowMs, long windowMs) {
        if (COUNTERS.size() < MAX_ENTRIES) {
            return;
        }
        Iterator<Map.Entry<String, WindowCounter>> it = COUNTERS.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, WindowCounter> entry = it.next();
            WindowCounter c = entry.getValue();
            synchronized (c) {
                if (nowMs - c.windowStartMs >= windowMs) {
                    it.remove();
                }
            }
        }
    }
}
