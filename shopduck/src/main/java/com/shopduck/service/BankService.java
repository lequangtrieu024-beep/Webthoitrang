package com.shopduck.service;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.shopduck.config.BankConfig;
import com.shopduck.dao.OrderDAO;
import com.shopduck.model.Order;

import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class BankService {

    private static final Gson gson = new Gson();
    private static final OrderDAO orderDAO = new OrderDAO();
    private static final Pattern ORDER_CODE_PATTERN = Pattern.compile("(DH[0-9A-Za-z]+)", Pattern.CASE_INSENSITIVE);

    private static final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(6))
            .build();

    // Cache kết quả SePay 2.5 giây để tránh spam API khi người dùng poll liên tục
    private static volatile long lastSepayFetchTime = 0;
    private static volatile String cachedSepayJson = null;

    public static class BankCheckResult {
        public boolean success;
        public boolean isPaid;
        public boolean autoDetected;
        public boolean sepayConfigured;
        public String orderCode;
        public String status;
        public String message;
        public String transactionId;
        public BigDecimal amount;
        public String transactionDate;

        public BankCheckResult() {
        }
    }

    /**
     * Kiểm tra trạng thái thanh toán của đơn hàng qua MB Bank:
     * 1. Kiểm tra trong DB xem đơn hàng đã được cập nhật chưa (shipping, delivered, completed)
     * 2. Nếu chưa, tự động gọi SePay / Casso API để quét biến động số dư thực tế của MB Bank 40020720059999
     * 3. Nếu tìm thấy tiền vào khớp mã đơn hàng -> Cập nhật DB sang "shipping" ngay lập tức!
     */
    public static BankCheckResult checkOrderPayment(String rawCode) {
        BankCheckResult result = new BankCheckResult();
        result.success = true;
        result.sepayConfigured = BankConfig.isSepayConfigured();

        if (rawCode == null || rawCode.trim().isEmpty()) {
            result.success = false;
            result.message = "Thiếu mã đơn hàng";
            return result;
        }

        String orderCode = rawCode.trim().toUpperCase();
        result.orderCode = orderCode;

        Order order = orderDAO.getOrderByCode(orderCode);
        if (order == null) {
            result.success = false;
            result.message = "Không tìm thấy đơn hàng #" + orderCode;
            return result;
        }

        String currentStatus = order.getStatus() != null ? order.getStatus().toLowerCase() : "pending";
        result.status = currentStatus;

        // Nếu đã được đánh dấu là đã thanh toán (processing, shipping, delivered, completed)
        if ("processing".equals(currentStatus) || "shipping".equals(currentStatus) || "delivered".equals(currentStatus) || "completed".equals(currentStatus)) {
            result.isPaid = true;
            result.status = currentStatus;
            result.message = "Đơn hàng đã được xác nhận thanh toán thành công!";
            return result;
        }

        // TỰ ĐỘNG QUÉT GIAO DỊCH MB BANK QUA SEPAY API NẾU ĐƯỢC CẤU HÌNH
        if (BankConfig.AUTO_CHECK && BankConfig.isSepayConfigured()) {
            BankCheckResult sepayResult = checkSepayTransactions(orderCode, order.getTotalAmount());
            if (sepayResult != null && sepayResult.isPaid) {
                // Đã tìm thấy giao dịch ngân hàng thực tế!
                boolean updated = orderDAO.updateOrderStatusByCode(orderCode, "processing");
                if (updated) {
                    NotificationService.addPaymentNotification(orderCode, order.getTotalAmount(), BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER);
                    sepayResult.status = "processing";
                    sepayResult.orderCode = orderCode;
                    sepayResult.sepayConfigured = true;
                    return sepayResult;
                }
            }
        }

        // TỰ ĐỘNG QUÉT QUA CASSO NẾU CÓ CẤU HÌNH
        if (BankConfig.AUTO_CHECK && BankConfig.isCassoConfigured()) {
            BankCheckResult cassoResult = checkCassoTransactions(orderCode, order.getTotalAmount());
            if (cassoResult != null && cassoResult.isPaid) {
                boolean updated = orderDAO.updateOrderStatusByCode(orderCode, "processing");
                if (updated) {
                    NotificationService.addPaymentNotification(orderCode, order.getTotalAmount(), BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER);
                    cassoResult.status = "processing";
                    cassoResult.orderCode = orderCode;
                    cassoResult.sepayConfigured = true;
                    return cassoResult;
                }
            }
        }

        // Chưa nhận được tiền hoặc chưa cấu hình SePay
        result.isPaid = false;
        if (BankConfig.isSepayConfigured()) {
            result.message = "Đang chờ ngân hàng MB Bank ghi nhận biến động số dư...";
        } else {
            result.message = "Chưa nhận được giao dịch chuyển khoản cho đơn hàng #" + orderCode;
        }

        return result;
    }

    /**
     * Kiểm tra kết nối SePay bằng token nhập vào
     */
    public static JsonObject testSepayConnection(String token) {
        JsonObject result = new JsonObject();
        if (token == null || token.trim().isEmpty()) {
            result.addProperty("success", false);
            result.addProperty("message", "Chưa nhập API Token. Vui lòng lấy token từ my.sepay.vn");
            return result;
        }

        try {
            String cleanToken = token.trim();
            String authHeader = cleanToken;
            if (!authHeader.toLowerCase().startsWith("bearer ")) {
                authHeader = "Bearer " + authHeader;
            }

            String[] testUrls = new String[]{
                    "https://my.sepay.vn/userapi/transactions/list?limit=5",
                    "https://userapi.sepay.vn/v2/transactions?per_page=5"
            };

            for (String url : testUrls) {
                try {
                    HttpRequest req = HttpRequest.newBuilder()
                            .uri(URI.create(url))
                            .timeout(Duration.ofSeconds(6))
                            .header("Authorization", authHeader)
                            .header("Accept", "application/json")
                            .GET()
                            .build();

                    HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
                    if (res.statusCode() == 200) {
                        JsonObject root = gson.fromJson(res.body(), JsonObject.class);
                        int count = 0;
                        if (root != null) {
                            if (root.has("transactions") && root.get("transactions").isJsonArray()) {
                                count = root.getAsJsonArray("transactions").size();
                            } else if (root.has("data") && root.get("data").isJsonArray()) {
                                count = root.getAsJsonArray("data").size();
                            }
                        }
                        result.addProperty("success", true);
                        result.addProperty("transactionCount", count);
                        result.addProperty("message", "Kết nối SePay thành công! Hệ thống đã đọc được " + count + " giao dịch gần nhất từ tài khoản ngân hàng.");
                        return result;
                    } else if (res.statusCode() == 401 || res.statusCode() == 403) {
                        result.addProperty("success", false);
                        result.addProperty("message", "Token không đúng hoặc chưa có quyền truy cập (Mã lỗi " + res.statusCode() + "). Vui lòng kiểm tra lại token trên my.sepay.vn.");
                        return result;
                    }
                } catch (Exception e) {
                    // Thử URL tiếp theo
                }
            }

            result.addProperty("success", false);
            result.addProperty("message", "Không thể kết nối đến máy chủ SePay. Vui lòng kiểm tra lại kết nối mạng hoặc thử lại sau.");
        } catch (Exception e) {
            result.addProperty("success", false);
            result.addProperty("message", "Lỗi kiểm tra SePay: " + e.getMessage());
        }
        return result;
    }

    /**
     * Gọi SePay API để lấy 20 giao dịch mới nhất của tài khoản MB Bank và so khớp mã đơn hàng
     */
    private static BankCheckResult checkSepayTransactions(String targetOrderCode, BigDecimal expectedAmount) {
        try {
            long now = System.currentTimeMillis();
            String jsonResponse = null;

            // Kiểm tra cache 2.5s
            if (now - lastSepayFetchTime < 2500 && cachedSepayJson != null) {
                jsonResponse = cachedSepayJson;
            } else {
                String authHeader = BankConfig.SEPAY_API_TOKEN != null ? BankConfig.SEPAY_API_TOKEN.trim() : "";
                if (authHeader.isEmpty()) {
                    return null;
                }
                if (!authHeader.toLowerCase().startsWith("bearer ")) {
                    authHeader = "Bearer " + authHeader;
                }

                String[] endpoints = new String[]{
                        BankConfig.SEPAY_API_URL,
                        "https://userapi.sepay.vn/v2/transactions?per_page=20"
                };

                for (String endpoint : endpoints) {
                    try {
                        String apiUrl = endpoint;
                        if (!apiUrl.contains("?")) {
                            apiUrl += "?limit=20";
                        } else if (!apiUrl.contains("limit=") && !apiUrl.contains("per_page=")) {
                            apiUrl += "&limit=20";
                        }
                        if (BankConfig.ACCOUNT_NUMBER != null && !BankConfig.ACCOUNT_NUMBER.isEmpty() && !apiUrl.contains("account_number=")) {
                            apiUrl += "&account_number=" + BankConfig.ACCOUNT_NUMBER;
                        }

                        HttpRequest req = HttpRequest.newBuilder()
                                .uri(URI.create(apiUrl))
                                .timeout(Duration.ofSeconds(5))
                                .header("Authorization", authHeader)
                                .header("Accept", "application/json")
                                .GET()
                                .build();

                        HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
                        if (res.statusCode() == 200) {
                            jsonResponse = res.body();
                            cachedSepayJson = jsonResponse;
                            lastSepayFetchTime = now;
                            break;
                        } else {
                            System.err.println("SePay API HTTP " + res.statusCode() + " (" + apiUrl + "): " + res.body());
                        }
                    } catch (Exception ignored) {
                    }
                }
            }

            if (jsonResponse == null || jsonResponse.isEmpty()) {
                return null;
            }

            JsonObject root = gson.fromJson(jsonResponse, JsonObject.class);
            if (root == null) {
                return null;
            }

            JsonArray txArray = null;
            if (root.has("transactions") && root.get("transactions").isJsonArray()) {
                txArray = root.getAsJsonArray("transactions");
            } else if (root.has("data") && root.get("data").isJsonArray()) {
                txArray = root.getAsJsonArray("data");
            }

            if (txArray == null || txArray.size() == 0) {
                return null;
            }

            String searchCode = targetOrderCode.toUpperCase();
            String digitsOnly = searchCode.startsWith("DH") ? searchCode.substring(2) : "";

            for (JsonElement el : txArray) {
                if (!el.isJsonObject()) continue;
                JsonObject tx = el.getAsJsonObject();

                // Lấy nội dung giao dịch
                String content = "";
                if (tx.has("transaction_content") && !tx.get("transaction_content").isJsonNull()) {
                    content = tx.get("transaction_content").getAsString();
                } else if (tx.has("content") && !tx.get("content").isJsonNull()) {
                    content = tx.get("content").getAsString();
                } else if (tx.has("description") && !tx.get("description").isJsonNull()) {
                    content = tx.get("description").getAsString();
                }

                // Lấy số tiền nhận được
                BigDecimal amountIn = BigDecimal.ZERO;
                if (tx.has("amount_in") && !tx.get("amount_in").isJsonNull()) {
                    try {
                        amountIn = new BigDecimal(tx.get("amount_in").getAsString());
                    } catch (Exception ignored) {
                    }
                } else if (tx.has("transferAmount") && !tx.get("transferAmount").isJsonNull()) {
                    try {
                        amountIn = new BigDecimal(tx.get("transferAmount").getAsString());
                    } catch (Exception ignored) {
                    }
                }

                String upperContent = content.toUpperCase().replaceAll("\\s+", "");
                String cleanSearch = searchCode.replaceAll("\\s+", "");

                // Kiểm tra nội dung chứa mã đơn hàng (ví dụ DH100234 hoặc 100234)
                boolean matchesCode = upperContent.contains(cleanSearch);
                if (!matchesCode && !digitsOnly.isEmpty() && digitsOnly.length() >= 4) {
                    matchesCode = upperContent.contains(digitsOnly);
                }

                if (matchesCode) {
                    // Kiểm tra số tiền: nếu số tiền chuyển >= số tiền đơn hàng (cho phép sai số 100đ nếu có)
                    if (expectedAmount == null || amountIn.compareTo(expectedAmount.subtract(new BigDecimal("100"))) >= 0) {
                        BankCheckResult match = new BankCheckResult();
                        match.success = true;
                        match.isPaid = true;
                        match.autoDetected = true;
                        match.amount = amountIn;
                        if (tx.has("id") && !tx.get("id").isJsonNull()) {
                            match.transactionId = tx.get("id").getAsString();
                        } else if (tx.has("reference_number") && !tx.get("reference_number").isJsonNull()) {
                            match.transactionId = tx.get("reference_number").getAsString();
                        }
                        if (tx.has("transaction_date") && !tx.get("transaction_date").isJsonNull()) {
                            match.transactionDate = tx.get("transaction_date").getAsString();
                        }
                        match.message = "Đã tự động xác nhận giao dịch MB Bank #" + match.transactionId + " thành công!";
                        return match;
                    }
                }
            }

        } catch (Exception e) {
            System.err.println("Lỗi quét giao dịch SePay: " + e.getMessage());
        }
        return null;
    }

    /**
     * Quét giao dịch Casso
     */
    private static BankCheckResult checkCassoTransactions(String targetOrderCode, BigDecimal expectedAmount) {
        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(BankConfig.CASSO_API_URL + "?pageSize=20"))
                    .timeout(Duration.ofSeconds(5))
                    .header("secure-token", BankConfig.CASSO_API_KEY.trim())
                    .header("Accept", "application/json")
                    .GET()
                    .build();

            HttpResponse<String> res = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
            if (res.statusCode() == 200) {
                JsonObject root = gson.fromJson(res.body(), JsonObject.class);
                if (root != null && root.has("data")) {
                    JsonObject data = root.getAsJsonObject("data");
                    if (data != null && data.has("records")) {
                        JsonArray records = data.getAsJsonArray("records");
                        String searchCode = targetOrderCode.toUpperCase();
                        for (JsonElement el : records) {
                            if (!el.isJsonObject()) continue;
                            JsonObject r = el.getAsJsonObject();
                            String desc = r.has("description") ? r.get("description").getAsString() : "";
                            BigDecimal amt = r.has("amount") ? new BigDecimal(r.get("amount").getAsString()) : BigDecimal.ZERO;
                            if (desc.toUpperCase().contains(searchCode)) {
                                if (expectedAmount == null || amt.compareTo(expectedAmount.subtract(new BigDecimal("100"))) >= 0) {
                                    BankCheckResult match = new BankCheckResult();
                                    match.success = true;
                                    match.isPaid = true;
                                    match.autoDetected = true;
                                    match.amount = amt;
                                    if (r.has("tid")) match.transactionId = r.get("tid").getAsString();
                                    if (r.has("when")) match.transactionDate = r.get("when").getAsString();
                                    match.message = "Đã tự động xác nhận giao dịch Casso MB Bank thành công!";
                                    return match;
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Lỗi quét giao dịch Casso: " + e.getMessage());
        }
        return null;
    }

    /**
     * Xử lý Webhook gửi tự động từ SePay, Casso hoặc MB Bank
     */
    public static BankCheckResult processWebhook(String rawBody, String paramCode) {
        BankCheckResult result = new BankCheckResult();
        String detectedCode = null;

        if (rawBody != null && !rawBody.isEmpty()) {
            Matcher m = ORDER_CODE_PATTERN.matcher(rawBody);
            if (m.find()) {
                detectedCode = m.group(1).toUpperCase();
            }
        }

        if (detectedCode == null && paramCode != null && !paramCode.trim().isEmpty()) {
            detectedCode = paramCode.trim().toUpperCase();
        }

        if (detectedCode != null) {
            Order order = orderDAO.getOrderByCode(detectedCode);
            if (order != null) {
                boolean ok = orderDAO.updateOrderStatusByCode(detectedCode, "processing");
                if (ok) {
                    NotificationService.addPaymentNotification(detectedCode, order.getTotalAmount(), BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER);
                }
                result.success = ok;
                result.isPaid = true;
                result.autoDetected = true;
                result.orderCode = detectedCode;
                result.status = "processing";
                result.message = "Webhook MB Bank: Đã tự động cập nhật đơn hàng #" + detectedCode + " sang ĐÃ THANH TOÁN (processing)!";
                return result;
            }
        }

        result.success = false;
        result.message = "Không tìm thấy mã đơn hàng phù hợp trong dữ liệu webhook";
        return result;
    }

    /**
     * Xác nhận đơn hàng thủ công hoặc giả lập
     */
    public static BankCheckResult confirmOrder(String rawCode) {
        BankCheckResult result = new BankCheckResult();
        if (rawCode == null || rawCode.trim().isEmpty()) {
            result.success = false;
            result.message = "Thiếu mã đơn hàng";
            return result;
        }

        String orderCode = rawCode.trim().toUpperCase();
        Order order = orderDAO.getOrderByCode(orderCode);
        if (order == null) {
            result.success = false;
            result.message = "Không tìm thấy đơn hàng #" + orderCode;
            return result;
        }

        boolean ok = orderDAO.updateOrderStatusByCode(orderCode, "processing");
        if (ok) {
            NotificationService.addPaymentNotification(orderCode, order.getTotalAmount(), BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER);
        }
        result.success = ok;
        result.orderCode = orderCode;
        result.status = "processing";
        result.isPaid = true;
        result.message = "Đã xác nhận chuyển khoản ngân hàng thành công! Đơn hàng đã chuyển sang trạng thái Đang xử lý.";
        return result;
    }
}
