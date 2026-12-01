package com.shopduck.config;

import com.shopduck.dao.BankAccountDAO;
import com.shopduck.model.BankAccount;

import java.io.InputStream;
import java.util.Properties;

public class BankConfig {

    public static String BANK_CODE = "MB";
    public static String BANK_NAME = "MB Bank (Ngân hàng TMCP Quân Đội)";
    public static String ACCOUNT_NUMBER = "40020720059999";
    public static String ACCOUNT_NAME = "MAI THANH CONG";

    public static String SEPAY_API_TOKEN = "";
    public static String SEPAY_API_URL = "https://my.sepay.vn/userapi/transactions/list";

    public static String CASSO_API_KEY = "";
    public static String CASSO_API_URL = "https://oauth.casso.vn/v2/transactions";

    public static boolean AUTO_CHECK = true;

    private static String WEBHOOK_SECRET = "";
    private static boolean DEV_SIMULATE_ENABLED = false;

    static {
        loadProperties();
        loadFromDatabase();
    }

    public static synchronized void loadProperties() {
        try (InputStream input = BankConfig.class.getClassLoader().getResourceAsStream("bank.properties")) {
            if (input != null) {
                Properties prop = new Properties();
                prop.load(input);
                BANK_CODE = prop.getProperty("bank.code", BANK_CODE);
                BANK_NAME = prop.getProperty("bank.name", BANK_NAME);
                ACCOUNT_NUMBER = prop.getProperty("bank.account.number", ACCOUNT_NUMBER);
                ACCOUNT_NAME = prop.getProperty("bank.account.name", ACCOUNT_NAME);
                SEPAY_API_TOKEN = prop.getProperty("sepay.api.token", SEPAY_API_TOKEN);
                SEPAY_API_URL = prop.getProperty("sepay.api.url", SEPAY_API_URL);
                CASSO_API_KEY = prop.getProperty("casso.api.key", CASSO_API_KEY);
                CASSO_API_URL = prop.getProperty("casso.api.url", CASSO_API_URL);
                AUTO_CHECK = Boolean.parseBoolean(prop.getProperty("bank.auto.check", "true"));
                WEBHOOK_SECRET = prop.getProperty("bank.webhook.secret", WEBHOOK_SECRET).trim();
                DEV_SIMULATE_ENABLED = Boolean.parseBoolean(prop.getProperty("bank.dev.simulate", "false"));
            }
        } catch (Exception e) {
            System.err.println("Không thể đọc bank.properties, dùng cấu hình mặc định: " + e.getMessage());
        }
    }

    public static synchronized void loadFromDatabase() {
        try {
            BankAccountDAO dao = new BankAccountDAO();
            BankAccount active = dao.getActive();
            if (active != null) {
                BANK_CODE = active.getBankCode();
                BANK_NAME = active.getBankName();
                ACCOUNT_NUMBER = active.getAccountNumber();
                ACCOUNT_NAME = active.getAccountName();
                if (active.getSepayToken() != null && !active.getSepayToken().isBlank()) {
                    SEPAY_API_TOKEN = active.getSepayToken().trim();
                }
            }
        } catch (Exception e) {
            System.err.println("Không thể nạp tài khoản ngân hàng từ DB: " + e.getMessage());
        }
    }

    public static synchronized void setActiveAccount(String bankCode, String bankName, String accNumber, String accName, String sepayToken) {
        if (bankCode != null && !bankCode.isBlank()) BANK_CODE = bankCode.trim().toUpperCase();
        if (bankName != null && !bankName.isBlank()) BANK_NAME = bankName.trim();
        if (accNumber != null && !accNumber.isBlank()) ACCOUNT_NUMBER = accNumber.trim();
        if (accName != null && !accName.isBlank()) ACCOUNT_NAME = accName.trim();
        if (sepayToken != null) SEPAY_API_TOKEN = sepayToken.trim();
    }

    public static boolean isSepayConfigured() {
        return SEPAY_API_TOKEN != null && !SEPAY_API_TOKEN.trim().isEmpty();
    }

    public static boolean isCassoConfigured() {
        return CASSO_API_KEY != null && !CASSO_API_KEY.trim().isEmpty();
    }

    public static boolean isAutoGatewayConfigured() {
        return isSepayConfigured() || isCassoConfigured();
    }

    public static String getWebhookSecret() {
        String envSecret = System.getenv("SHOPDUCK_BANK_WEBHOOK_SECRET");
        if (envSecret != null && !envSecret.isBlank()) {
            return envSecret.trim();
        }
        return WEBHOOK_SECRET != null ? WEBHOOK_SECRET.trim() : "";
    }

    public static boolean isDevSimulateEnabled() {
        String envDev = System.getenv("SHOPDUCK_BANK_DEV_SIMULATE");
        if (envDev != null && !envDev.isBlank()) {
            return "true".equalsIgnoreCase(envDev.trim());
        }
        return DEV_SIMULATE_ENABLED;
    }
}
