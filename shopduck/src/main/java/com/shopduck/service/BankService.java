package com.shopduck.service;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.shopduck.config.BankConfig;
import com.shopduck.dao.OrderDAO;
import com.shopduck.dao.OrderDAO.PaymentConfirmOutcome;
import com.shopduck.dao.OrderDAO.PaymentConfirmStatus;
import com.shopduck.model.Order;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class BankService {

    private static final Gson gson = new Gson();
    private static final OrderDAO orderDAO = new OrderDAO();

    // Chỉ bắt mã đơn hàng đúng định dạng với ranh giới từ (không khớp chuỗi con bên trong chuỗi chữ/số khác)
    private static final Pattern ORDER_CODE_PATTERN = Pattern.compile(
            "(?<![A-Za-z0-9])(DH[0-9A-Za-z]{6,20})(?![A-Za-z0-9])",
            Pattern.CASE_INSENSITIVE
    );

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
        public int httpStatus = 200;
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
     * Xác thực secret của Webhook bằng so sánh hằng thời gian (MessageDigest.isEqual).
     * Fail-closed: nếu chưa cấu hình bank.webhook.secret trên server hoặc thiếu header -> từ chối (false).
     */
    public static boolean verifyWebhookAuth(String authorizationHeader, String secureTokenHeader) {
        String configuredSecret = BankConfig.getWebhookSecret();
        if (configuredSecret == null || configuredSecret.isBlank()) {
            return false;
        }
        byte[] expectedBytes = configuredSecret.trim().getBytes(StandardCharsets.UTF_8);

        if (authorizationHeader != null && !authorizationHeader.isBlank()) {
            String raw = authorizationHeader.trim();
            String stripped = raw;
            if (stripped.regionMatches(true, 0, "Apikey ", 0, 7)) {
                stripped = stripped.substring(7).trim();
            } else if (stripped.regionMatches(true, 0, "Bearer ", 0, 7)) {
                stripped = stripped.substring(7).trim();
            }
            if (MessageDigest.isEqual(stripped.getBytes(StandardCharsets.UTF_8), expectedBytes)
                    || MessageDigest.isEqual(raw.getBytes(StandardCharsets.UTF_8), expectedBytes)) {
                return true;
            }
        }

        if (secureTokenHeader != null && !secureTokenHeader.isBlank()) {
            byte[] tokenBytes = secureTokenHeader.trim().getBytes(StandardCharsets.UTF_8);
            if (MessageDigest.isEqual(tokenBytes, expectedBytes)) {
                return true;
            }
        }

        return false;
    }

    public static BankCheckResult checkOrderPayment(Order order) {
        BankCheckResult result = new BankCheckResult();
        result.sepayConfigured = BankConfig.isSepayConfigured();

        if (order == null || order.getCode() == null || order.getCode().isBlank()) {
            result.success = false;
            result.httpStatus = 404;
            result.message = "Không tìm thấy đơn hàng";
            return result;
        }

        String orderCode = order.getCode().trim().toUpperCase();
        result.success = true;
        result.orderCode = orderCode;

        String currentStatus = order.getStatus() != null ? order.getStatus().trim().toLowerCase() : "pending";
        result.status = currentStatus;

        if ("processing".equals(currentStatus)
                || "shipping".equals(currentStatus)
                || "delivered".equals(currentStatus)
                || "completed".equals(currentStatus)) {
            result.isPaid = true;
            result.message = "Đơn hàng đã được xác nhận thanh toán thành công!";
            return result;
        }

        if (!"pending".equals(currentStatus)) {
            result.isPaid = false;
            result.message = "Đơn hàng không còn ở trạng thái chờ thanh toán.";
            return result;
        }

        // 1. Tự động đối soát qua SePay API nếu được cấu hình
        if (BankConfig.AUTO_CHECK && BankConfig.isSepayConfigured()) {
            BankCheckResult sepayMatch = checkSepayTransactions(orderCode, order.getTotalAmount());
            if (sepayMatch != null && sepayMatch.isPaid) {
                return sepayMatch;
            }
        }

        // 2. Tự động đối soát qua Casso API nếu được cấu hình
        if (BankConfig.AUTO_CHECK && BankConfig.isCassoConfigured()) {
            BankCheckResult cassoMatch = checkCassoTransactions(orderCode, order.getTotalAmount());
            if (cassoMatch != null && cassoMatch.isPaid) {
                return cassoMatch;
            }
        }

        result.isPaid = false;
        if (BankConfig.isAutoGatewayConfigured()) {
            result.message = "Đang chờ ngân hàng ghi nhận giao dịch đúng số tiền và nội dung #" + orderCode + "...";
        } else {
            result.message = "Chưa ghi nhận giao dịch chuyển khoản cho đơn hàng #" + orderCode;
        }
        return result;
    }

    /**
     * Kiểm tra kết nối SePay (chỉ được gọi từ trang quản trị đã xác thực quyền Admin).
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
            String authHeader = cleanToken.toLowerCase().startsWith("bearer ")
                    ? cleanToken
                    : "Bearer " + cleanToken;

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
                        result.addProperty("message", "Kết nối SePay thành công! Đã đọc được " + count + " giao dịch gần nhất.");
                        return result;
                    } else if (res.statusCode() == 401 || res.statusCode() == 403) {
                        result.addProperty("success", false);
                        result.addProperty("message", "Token không đúng hoặc chưa có quyền truy cập (HTTP " + res.statusCode() + ").");
                        return result;
                    }
                } catch (Exception ignored) {
                }
            }

            result.addProperty("success", false);
            result.addProperty("message", "Không thể kết nối đến máy chủ SePay. Vui lòng thử lại sau.");
        } catch (Exception e) {
            result.addProperty("success", false);
            result.addProperty("message", "Lỗi kiểm tra SePay: " + e.getMessage());
        }
        return result;
    }

    /**
     * Quét 20 giao dịch mới nhất từ SePay, kiểm tra khớp đúng mã đơn hàng + đúng số tiền + idempotent tx_id.
     */
    private static BankCheckResult checkSepayTransactions(String targetOrderCode, BigDecimal expectedAmount) {
        if (expectedAmount == null || expectedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return null;
        }
        try {
            long now = System.currentTimeMillis();
            String jsonResponse = null;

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

            if (txArray == null || txArray.isEmpty()) {
                return null;
            }

            for (JsonElement el : txArray) {
                if (!el.isJsonObject()) continue;
                JsonObject tx = el.getAsJsonObject();

                String transferType = getJsonString(tx, "transferType");
                if (!transferType.isEmpty() && !"in".equalsIgnoreCase(transferType)) {
                    continue;
                }

                String accNum = getJsonString(tx, "account_number");
                if (accNum.isEmpty()) {
                    accNum = getJsonString(tx, "accountNumber");
                }
                if (!accNum.isEmpty() && BankConfig.ACCOUNT_NUMBER != null && !BankConfig.ACCOUNT_NUMBER.isBlank()
                        && !accNum.trim().equals(BankConfig.ACCOUNT_NUMBER.trim())) {
                    continue;
                }

                String content = firstNonBlank(
                        getJsonString(tx, "code"),
                        getJsonString(tx, "transaction_content"),
                        getJsonString(tx, "content"),
                        getJsonString(tx, "description")
                );

                if (!containsExactOrderCode(content, targetOrderCode)) {
                    continue;
                }

                BigDecimal amountIn = parsePositiveDecimal(
                        firstNonBlank(getJsonString(tx, "amount_in"), getJsonString(tx, "transferAmount"))
                );
                if (!isExactAmount(expectedAmount, amountIn)) {
                    continue;
                }

                String rawTxId = firstNonBlank(
                        getJsonString(tx, "id"),
                        getJsonString(tx, "reference_number"),
                        getJsonString(tx, "referenceCode")
                );
                if (rawTxId.isEmpty()) {
                    continue;
                }

                String scopedTxId = "SEPAY:" + rawTxId;
                if (orderDAO.isTransactionUsedForOtherOrder(scopedTxId, targetOrderCode)) {
                    continue;
                }

                PaymentConfirmOutcome outcome = orderDAO.confirmOrderPaymentAtomic(
                        targetOrderCode, scopedTxId, amountIn, "SEPAY"
                );
                if (outcome.isPaid()) {
                    if (outcome.isNewlyConfirmed()) {
                        NotificationService.addPaymentNotification(
                                targetOrderCode, outcome.orderTotal, BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER
                        );
                    }
                    BankCheckResult match = new BankCheckResult();
                    match.success = true;
                    match.isPaid = true;
                    match.autoDetected = true;
                    match.sepayConfigured = true;
                    match.orderCode = targetOrderCode;
                    match.status = "processing";
                    match.amount = amountIn;
                    match.transactionId = rawTxId;
                    match.transactionDate = getJsonString(tx, "transaction_date");
                    match.message = "Đã xác nhận giao dịch ngân hàng #" + rawTxId + " thành công!";
                    return match;
                }
            }
        } catch (Exception e) {
            System.err.println("Lỗi quét giao dịch SePay: " + e.getMessage());
        }
        return null;
    }

    /**
     * Quét giao dịch Casso với kiểm tra đúng mã đơn, đúng số tiền, và idempotent tx_id.
     */
    private static BankCheckResult checkCassoTransactions(String targetOrderCode, BigDecimal expectedAmount) {
        if (expectedAmount == null || expectedAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return null;
        }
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
                if (root != null && root.has("data") && root.get("data").isJsonObject()) {
                    JsonObject data = root.getAsJsonObject("data");
                    if (data.has("records") && data.get("records").isJsonArray()) {
                        JsonArray records = data.getAsJsonArray("records");
                        for (JsonElement el : records) {
                            if (!el.isJsonObject()) continue;
                            JsonObject r = el.getAsJsonObject();

                            String desc = getJsonString(r, "description");
                            if (!containsExactOrderCode(desc, targetOrderCode)) {
                                continue;
                            }

                            BigDecimal amt = parsePositiveDecimal(getJsonString(r, "amount"));
                            if (!isExactAmount(expectedAmount, amt)) {
                                continue;
                            }

                            String rawTxId = firstNonBlank(getJsonString(r, "tid"), getJsonString(r, "id"));
                            if (rawTxId.isEmpty()) {
                                continue;
                            }

                            String scopedTxId = "CASSO:" + rawTxId;
                            if (orderDAO.isTransactionUsedForOtherOrder(scopedTxId, targetOrderCode)) {
                                continue;
                            }

                            PaymentConfirmOutcome outcome = orderDAO.confirmOrderPaymentAtomic(
                                    targetOrderCode, scopedTxId, amt, "CASSO"
                            );
                            if (outcome.isPaid()) {
                                if (outcome.isNewlyConfirmed()) {
                                    NotificationService.addPaymentNotification(
                                            targetOrderCode, outcome.orderTotal, BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER
                                    );
                                }
                                BankCheckResult match = new BankCheckResult();
                                match.success = true;
                                match.isPaid = true;
                                match.autoDetected = true;
                                match.sepayConfigured = true;
                                match.orderCode = targetOrderCode;
                                match.status = "processing";
                                match.amount = amt;
                                match.transactionId = rawTxId;
                                match.transactionDate = getJsonString(r, "when");
                                match.message = "Đã xác nhận giao dịch Casso #" + rawTxId + " thành công!";
                                return match;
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
     * Xử lý Webhook từ SePay / Casso sau khi đã xác thực chữ ký/secret:
     * - Không nhận mã đơn từ query string
     * - Kiểm tra chiều tiền vào (in), số tài khoản nhận, mã giao dịch duy nhất (tx_id)
     * - So khớp chính xác số tiền với đơn hàng và đảm bảo idempotency qua bảng used_bank_transactions
     */
    public static BankCheckResult processWebhook(String rawBody) {
        BankCheckResult result = new BankCheckResult();
        if (rawBody == null || rawBody.isBlank()) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Payload webhook rỗng";
            return result;
        }

        JsonElement parsed;
        try {
            parsed = JsonParser.parseString(rawBody);
        } catch (Exception e) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Payload webhook không đúng định dạng JSON";
            return result;
        }

        if (!parsed.isJsonObject()) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Payload webhook không hợp lệ";
            return result;
        }

        JsonObject root = parsed.getAsJsonObject();
        List<JsonObject> txObjects = new ArrayList<>();
        String defaultGatewayPrefix = "SEPAY";

        // Hỗ trợ định dạng Casso {"error": 0, "data": [ ... ]} và SePay single object
        if (root.has("data") && root.get("data").isJsonArray()) {
            defaultGatewayPrefix = "CASSO";
            for (JsonElement item : root.getAsJsonArray("data")) {
                if (item.isJsonObject()) {
                    txObjects.add(item.getAsJsonObject());
                }
            }
        } else {
            txObjects.add(root);
        }

        if (txObjects.isEmpty()) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Không có giao dịch nào trong webhook";
            return result;
        }

        BankCheckResult lastFailure = null;

        for (JsonObject tx : txObjects) {
            BankCheckResult singleResult = processSingleWebhookTransaction(tx, defaultGatewayPrefix);
            if (singleResult.success && singleResult.isPaid) {
                return singleResult;
            }
            lastFailure = singleResult;
        }

        if (lastFailure != null) {
            return lastFailure;
        }

        result.success = false;
        result.httpStatus = 422;
        result.message = "Không có giao dịch hợp lệ để xác nhận đơn hàng";
        return result;
    }

    private static BankCheckResult processSingleWebhookTransaction(JsonObject tx, String gatewayPrefix) {
        BankCheckResult result = new BankCheckResult();

        String transferType = getJsonString(tx, "transferType");
        if (!transferType.isEmpty() && !"in".equalsIgnoreCase(transferType)) {
            result.success = false;
            result.httpStatus = 200;
            result.message = "Bỏ qua giao dịch tiền ra (out)";
            return result;
        }

        String accountNumber = firstNonBlank(
                getJsonString(tx, "accountNumber"),
                getJsonString(tx, "account_number"),
                getJsonString(tx, "subAccId")
        );
        if (!accountNumber.isEmpty()
                && BankConfig.ACCOUNT_NUMBER != null
                && !BankConfig.ACCOUNT_NUMBER.isBlank()
                && !accountNumber.trim().equals(BankConfig.ACCOUNT_NUMBER.trim())) {
            result.success = false;
            result.httpStatus = 422;
            result.message = "Số tài khoản thụ hưởng không khớp";
            return result;
        }

        String rawTxId = firstNonBlank(
                getJsonString(tx, "id"),
                getJsonString(tx, "tid"),
                getJsonString(tx, "referenceCode"),
                getJsonString(tx, "reference_number")
        );
        if (rawTxId.isEmpty()) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Thiếu mã giao dịch ngân hàng (tx_id)";
            return result;
        }

        BigDecimal txAmount = parsePositiveDecimal(firstNonBlank(
                getJsonString(tx, "transferAmount"),
                getJsonString(tx, "amount_in"),
                getJsonString(tx, "amount")
        ));
        if (txAmount == null || txAmount.compareTo(BigDecimal.ZERO) <= 0) {
            result.success = false;
            result.httpStatus = 400;
            result.message = "Số tiền giao dịch không hợp lệ";
            return result;
        }

        String detectedCode = extractOrderCodeFromFields(
                getJsonString(tx, "code"),
                getJsonString(tx, "content"),
                getJsonString(tx, "transaction_content"),
                getJsonString(tx, "description")
        );
        if (detectedCode == null) {
            result.success = false;
            result.httpStatus = 422;
            result.message = "Không tìm thấy mã đơn hàng trong nội dung giao dịch";
            return result;
        }

        String scopedTxId = gatewayPrefix + ":" + rawTxId;
        PaymentConfirmOutcome outcome = orderDAO.confirmOrderPaymentAtomic(
                detectedCode, scopedTxId, txAmount, gatewayPrefix
        );

        switch (outcome.status) {
            case CONFIRMED_NEW -> {
                NotificationService.addPaymentNotification(
                        detectedCode, outcome.orderTotal, BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER
                );
                result.success = true;
                result.isPaid = true;
                result.autoDetected = true;
                result.httpStatus = 200;
                result.orderCode = detectedCode;
                result.status = "processing";
                result.transactionId = rawTxId;
                result.amount = txAmount;
                result.message = "Đã xác nhận thanh toán đơn hàng #" + detectedCode;
            }
            case ALREADY_PROCESSED, ORDER_ALREADY_PAID -> {
                result.success = true;
                result.isPaid = true;
                result.autoDetected = true;
                result.httpStatus = 200;
                result.orderCode = detectedCode;
                result.status = "processing";
                result.transactionId = rawTxId;
                result.amount = txAmount;
                result.message = "Giao dịch đã được xử lý trước đó (idempotent)";
            }
            case AMOUNT_MISMATCH -> {
                result.success = false;
                result.isPaid = false;
                result.httpStatus = 422;
                result.orderCode = detectedCode;
                result.message = "Số tiền chuyển khoản không khớp chính xác với tổng tiền đơn hàng";
            }
            case TX_ALREADY_USED -> {
                result.success = false;
                result.isPaid = false;
                result.httpStatus = 409;
                result.orderCode = detectedCode;
                result.message = "Mã giao dịch ngân hàng này đã được sử dụng cho đơn hàng khác";
            }
            case ORDER_NOT_FOUND -> {
                result.success = false;
                result.isPaid = false;
                result.httpStatus = 404;
                result.orderCode = detectedCode;
                result.message = "Không tìm thấy đơn hàng #" + detectedCode;
            }
            default -> {
                result.success = false;
                result.isPaid = false;
                result.httpStatus = 422;
                result.orderCode = detectedCode;
                result.message = "Trạng thái đơn hàng không hợp lệ để xác nhận thanh toán";
            }
        }
        return result;
    }

    /**
     * Chỉ khả dụng khi cờ cấu hình dev (bank.dev.simulate=true) được bật rõ ràng ở môi trường phát triển.
     * Tuyệt đối bị vô hiệu hóa trên production (mặc định false).
     */
    public static BankCheckResult simulateOrderInDevMode(Order order) {
        BankCheckResult result = new BankCheckResult();
        if (!BankConfig.isDevSimulateEnabled()) {
            result.success = false;
            result.httpStatus = 403;
            result.message = "Chức năng giả lập thanh toán đã bị tắt trên môi trường chạy thật.";
            return result;
        }
        if (order == null || order.getCode() == null || order.getTotalAmount() == null) {
            result.success = false;
            result.httpStatus = 404;
            result.message = "Không tìm thấy đơn hàng";
            return result;
        }

        String orderCode = order.getCode().trim().toUpperCase();
        String devTxId = "DEV-SIM:" + UUID.randomUUID();
        PaymentConfirmOutcome outcome = orderDAO.confirmOrderPaymentAtomic(
                orderCode, devTxId, order.getTotalAmount(), "DEV_SIMULATE"
        );
        if (outcome.isPaid()) {
            if (outcome.isNewlyConfirmed()) {
                NotificationService.addPaymentNotification(
                        orderCode, outcome.orderTotal, BankConfig.BANK_NAME, BankConfig.ACCOUNT_NUMBER
                );
            }
            result.success = true;
            result.isPaid = true;
            result.autoDetected = true;
            result.orderCode = orderCode;
            result.status = "processing";
            result.amount = order.getTotalAmount();
            result.message = "[DEV] Đã giả lập thanh toán cho đơn #" + orderCode;
            return result;
        }

        result.success = false;
        result.httpStatus = 422;
        result.message = "Không thể giả lập thanh toán cho đơn hàng ở trạng thái hiện tại.";
        return result;
    }

    private static boolean isExactAmount(BigDecimal expected, BigDecimal actual) {
        if (expected == null || actual == null) {
            return false;
        }
        BigDecimal expectedVnd = expected.setScale(0, RoundingMode.HALF_UP);
        BigDecimal actualVnd = actual.setScale(0, RoundingMode.HALF_UP);
        return expectedVnd.compareTo(BigDecimal.ZERO) > 0 && actualVnd.compareTo(expectedVnd) == 0;
    }

    private static boolean containsExactOrderCode(String content, String targetOrderCode) {
        if (content == null || content.isBlank() || targetOrderCode == null || targetOrderCode.isBlank()) {
            return false;
        }
        Pattern exactPattern = Pattern.compile(
                "(?<![A-Za-z0-9])" + Pattern.quote(targetOrderCode.trim()) + "(?![A-Za-z0-9])",
                Pattern.CASE_INSENSITIVE
        );
        return exactPattern.matcher(content).find();
    }

    private static String extractOrderCodeFromFields(String... fields) {
        for (String field : fields) {
            if (field == null || field.isBlank()) {
                continue;
            }
            Matcher m = ORDER_CODE_PATTERN.matcher(field);
            if (m.find()) {
                return m.group(1).toUpperCase();
            }
        }
        return null;
    }

    private static String getJsonString(JsonObject obj, String key) {
        if (obj == null || !obj.has(key) || obj.get(key).isJsonNull()) {
            return "";
        }
        JsonElement el = obj.get(key);
        if (el.isJsonPrimitive()) {
            return el.getAsString().trim();
        }
        return "";
    }

    private static BigDecimal parsePositiveDecimal(String val) {
        if (val == null || val.isBlank()) {
            return null;
        }
        try {
            BigDecimal bd = new BigDecimal(val.trim());
            return bd.compareTo(BigDecimal.ZERO) > 0 ? bd : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static String firstNonBlank(String... values) {
        for (String v : values) {
            if (v != null && !v.isBlank()) {
                return v.trim();
            }
        }
        return "";
    }
}
