package com.shopduck.config;

import java.io.InputStream;
import java.util.Properties;

public class MoMoConfig {

    public static String PARTNER_CODE = "MOMOLRJZ20181206";
    public static String ACCESS_KEY = "mTCKt9W3eU1m39TW";
    public static String SECRET_KEY = "SetA5RDnLHvt51AULf51DyauxUo3kDU6";
    public static String ENDPOINT = "https://test-payment.momo.vn/v2/gateway/api/create";
    public static String REDIRECT_URL = "http://localhost:8080/ShopDuck/momo-callback";
    public static String IPN_URL = "http://localhost:8080/ShopDuck/momo-ipn";
    public static String PARTNER_NAME = "ShopDuck";
    public static String STORE_ID = "ShopDuckFashion";

    static {
        loadProperties();
    }

    private static void loadProperties() {
        try (InputStream input = MoMoConfig.class.getClassLoader().getResourceAsStream("momo.properties")) {
            if (input != null) {
                Properties prop = new Properties();
                prop.load(input);
                PARTNER_CODE = prop.getProperty("momo.partnerCode", PARTNER_CODE);
                ACCESS_KEY = prop.getProperty("momo.accessKey", ACCESS_KEY);
                SECRET_KEY = prop.getProperty("momo.secretKey", SECRET_KEY);
                ENDPOINT = prop.getProperty("momo.endpoint", ENDPOINT);
                REDIRECT_URL = prop.getProperty("momo.redirectUrl", REDIRECT_URL);
                IPN_URL = prop.getProperty("momo.ipnUrl", IPN_URL);
                PARTNER_NAME = prop.getProperty("momo.partnerName", PARTNER_NAME);
                STORE_ID = prop.getProperty("momo.storeId", STORE_ID);
            }
        } catch (Exception e) {
            System.err.println("Không thể đọc momo.properties, dùng cấu hình mặc định: " + e.getMessage());
        }
    }
}
