package com.shopduck.service;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.shopduck.config.MoMoConfig;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

public class MoMoService {

    private static final Gson gson = new Gson();
    private static final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public static class MoMoResponse {
        public String partnerCode;
        public String orderId;
        public String requestId;
        public long amount;
        public long responseTime;
        public String message;
        public int resultCode;
        public String payUrl;
        public String deeplink;
        public String qrCodeUrl;
        public String signature;
    }

    public static String hmacSha256(String data, String key) {
        try {
            Mac hmac = Mac.getInstance("HmacSHA256");
            SecretKeySpec secretKey = new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            hmac.init(secretKey);
            byte[] hash = hmac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) {
                String h = Integer.toHexString(0xff & b);
                if (h.length() == 1) hex.append('0');
                hex.append(h);
            }
            return hex.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi mã hóa HMAC-SHA256 cho MoMo: " + e.getMessage(), e);
        }
    }

    public static MoMoResponse createPayment(String orderId, long amount, String orderInfo, String customRedirect) {
        String requestId = orderId + "-" + System.currentTimeMillis();
        String requestType = "captureWallet";
        String extraData = "";
        String redirectUrl = (customRedirect != null && !customRedirect.isBlank()) ? customRedirect : MoMoConfig.REDIRECT_URL;
        String ipnUrl = MoMoConfig.IPN_URL;

        // Chuỗi dữ liệu raw ký HMAC-SHA256 theo thứ tự chữ cái của MoMo v2
        String rawSignature = "accessKey=" + MoMoConfig.ACCESS_KEY +
                "&amount=" + amount +
                "&extraData=" + extraData +
                "&ipnUrl=" + ipnUrl +
                "&orderId=" + orderId +
                "&orderInfo=" + orderInfo +
                "&partnerCode=" + MoMoConfig.PARTNER_CODE +
                "&redirectUrl=" + redirectUrl +
                "&requestId=" + requestId +
                "&requestType=" + requestType;

        String signature = hmacSha256(rawSignature, MoMoConfig.SECRET_KEY);

        JsonObject payload = new JsonObject();
        payload.addProperty("partnerCode", MoMoConfig.PARTNER_CODE);
        payload.addProperty("partnerName", MoMoConfig.PARTNER_NAME);
        payload.addProperty("storeId", MoMoConfig.STORE_ID);
        payload.addProperty("requestId", requestId);
        payload.addProperty("amount", amount);
        payload.addProperty("orderId", orderId);
        payload.addProperty("orderInfo", orderInfo);
        payload.addProperty("redirectUrl", redirectUrl);
        payload.addProperty("ipnUrl", ipnUrl);
        payload.addProperty("lang", "vi");
        payload.addProperty("extraData", extraData);
        payload.addProperty("requestType", requestType);
        payload.addProperty("signature", signature);

        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(MoMoConfig.ENDPOINT))
                    .header("Content-Type", "application/json; charset=UTF-8")
                    .timeout(Duration.ofSeconds(15))
                    .POST(HttpRequest.BodyPublishers.ofString(payload.toString(), StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (response.statusCode() >= 200 && response.statusCode() < 300) {
                return gson.fromJson(response.body(), MoMoResponse.class);
            } else {
                System.err.println("MoMo API trả về lỗi HTTP " + response.statusCode() + ": " + response.body());
                MoMoResponse errResp = new MoMoResponse();
                errResp.resultCode = response.statusCode();
                errResp.message = "MoMo Gateway trả về mã HTTP " + response.statusCode() + ": " + response.body();
                return errResp;
            }
        } catch (Exception e) {
            System.err.println("Lỗi kết nối tới MoMo API: " + e.getMessage());
            e.printStackTrace();
            MoMoResponse errResp = new MoMoResponse();
            errResp.resultCode = -1;
            errResp.message = "Không thể kết nối tới MoMo Payment Gateway: " + e.getMessage();
            return errResp;
        }
    }

    public static boolean verifyCallbackSignature(String accessKey, String amount, String extraData,
                                                 String message, String orderId, String orderInfo,
                                                 String orderType, String partnerCode, String payType,
                                                 String requestId, String responseTime, String resultCode,
                                                 String transId, String receivedSignature) {
        String rawData = "accessKey=" + accessKey +
                "&amount=" + amount +
                "&extraData=" + (extraData != null ? extraData : "") +
                "&message=" + message +
                "&orderId=" + orderId +
                "&orderInfo=" + orderInfo +
                "&orderType=" + orderType +
                "&partnerCode=" + partnerCode +
                "&payType=" + payType +
                "&requestId=" + requestId +
                "&responseTime=" + responseTime +
                "&resultCode=" + resultCode +
                "&transId=" + transId;

        String computed = hmacSha256(rawData, MoMoConfig.SECRET_KEY);
        return computed.equalsIgnoreCase(receivedSignature);
    }

    public static void main(String[] args) {
        System.out.println("Dang gui request test sang MoMo Gateway...");
        MoMoResponse res = createPayment("TEST" + (System.currentTimeMillis() % 1000000), 50000, "Thanh toan don hang test", null);
        System.out.println("ResultCode: " + res.resultCode);
        System.out.println("Message: " + res.message);
        System.out.println("PayUrl: " + res.payUrl);
        System.out.println("QrCodeUrl: " + res.qrCodeUrl);
        System.out.println("Deeplink: " + res.deeplink);
    }
}
