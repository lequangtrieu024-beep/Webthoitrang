package com.shopduck.config;

import java.io.InputStream;
import java.util.Properties;

public class MoMoConfig {

    public static String PARTNER_CODE = "";
    public static String ACCESS_KEY = "";
    public static String SECRET_KEY = "";
    public static String ENDPOINT = "https://test-payment.momo.vn/v2/gateway/api/create";
    public static String REDIRECT_URL = "http://localhost:8080/ShopDuck/momo-callback";
    public static String IPN_URL = "http://localhost:8080/ShopDuck/momo-ipn";
    public static String PARTNER_NAME = "ShopDuck";
    public static String STORE_ID = "ShopDuckFashion";

    static {
        loadProperties();
    }

    private static void loadProperties() {
        Properties prop = new Properties();
        try (InputStream input = MoMoConfig.class.getClassLoader().getResourceAsStream("momo.properties")) {
            if (input != null) {
                prop.load(input);
            }
        } catch (Exception e) {
            System.err.println("[MoMoConfig] Không thể đọc momo.properties: " + e.getMessage());
        }

        PARTNER_CODE = resolve("MOMO_PARTNER_CODE", prop, "momo.partnerCode", PARTNER_CODE);
        ACCESS_KEY = resolve("MOMO_ACCESS_KEY", prop, "momo.accessKey", ACCESS_KEY);
        SECRET_KEY = resolve("MOMO_SECRET_KEY", prop, "momo.secretKey", SECRET_KEY);
        ENDPOINT = resolve("MOMO_ENDPOINT", prop, "momo.endpoint", ENDPOINT);
        REDIRECT_URL = resolve("MOMO_REDIRECT_URL", prop, "momo.redirectUrl", REDIRECT_URL);
        IPN_URL = resolve("MOMO_IPN_URL", prop, "momo.ipnUrl", IPN_URL);
        PARTNER_NAME = resolve("MOMO_PARTNER_NAME", prop, "momo.partnerName", PARTNER_NAME);
        STORE_ID = resolve("MOMO_STORE_ID", prop, "momo.storeId", STORE_ID);
    }

    private static String resolve(String envKey, Properties prop, String propKey, String defaultVal) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.isBlank()) {
            return envVal.trim();
        }
        String propVal = prop.getProperty(propKey);
        if (propVal != null && !propVal.isBlank() && !propVal.trim().startsWith("YOUR_")) {
            return propVal.trim();
        }
        return defaultVal;
    }

    public static boolean isConfigured() {
        return PARTNER_CODE != null && !PARTNER_CODE.isBlank()
                && ACCESS_KEY != null && !ACCESS_KEY.isBlank()
                && SECRET_KEY != null && !SECRET_KEY.isBlank();
    }
}
