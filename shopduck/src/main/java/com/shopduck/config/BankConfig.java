package com.shopduck.config;

import com.shopduck.dao.BankAccountDAO;
import com.shopduck.model.BankAccount;

import java.io.InputStream;
import java.util.Properties;

public class BankConfig {

    public static String BANK_CODE = "MB";
    public static String BANK_NAME = "MB Bank";
    public static String ACCOUNT_NUMBER = "";
    public static String ACCOUNT_NAME = "";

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
        Properties prop = new Properties();
        try (InputStream input = BankConfig.class.getClassLoader().getResourceAsStream("bank.properties")) {
            if (input != null) {
                prop.load(input);
            }
        } catch (Exception e) {
            System.err.println("[BankConfig] Không thể đọc bank.properties: " + e.getMessage());
        }

        BANK_CODE = resolve("SHOPDUCK_BANK_CODE", prop, "bank.code", BANK_CODE);
        BANK_NAME = resolve("SHOPDUCK_BANK_NAME", prop, "bank.name", BANK_NAME);
        ACCOUNT_NUMBER = resolve("SHOPDUCK_BANK_ACCOUNT_NUMBER", prop, "bank.account.number", ACCOUNT_NUMBER);
        ACCOUNT_NAME = resolve("SHOPDUCK_BANK_ACCOUNT_NAME", prop, "bank.account.name", ACCOUNT_NAME);
        SEPAY_API_TOKEN = resolve("SHOPDUCK_SEPAY_API_TOKEN", prop, "sepay.api.token", SEPAY_API_TOKEN);
        SEPAY_API_URL = resolve("SHOPDUCK_SEPAY_API_URL", prop, "sepay.api.url", SEPAY_API_URL);
        CASSO_API_KEY = resolve("SHOPDUCK_CASSO_API_KEY", prop, "casso.api.key", CASSO_API_KEY);
        CASSO_API_URL = resolve("SHOPDUCK_CASSO_API_URL", prop, "casso.api.url", CASSO_API_URL);
        WEBHOOK_SECRET = resolve("SHOPDUCK_BANK_WEBHOOK_SECRET", prop, "bank.webhook.secret", WEBHOOK_SECRET);
        AUTO_CHECK = Boolean.parseBoolean(resolve("SHOPDUCK_BANK_AUTO_CHECK", prop, "bank.auto.check", "true"));
        DEV_SIMULATE_ENABLED = Boolean.parseBoolean(resolve("SHOPDUCK_BANK_DEV_SIMULATE", prop, "bank.dev.simulate", "false"));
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

    public static synchronized void loadFromDatabase() {
        try {
            BankAccountDAO dao = new BankAccountDAO();
            BankAccount active = dao.getActive();
            if (active != null) {
                if (active.getBankCode() != null && !active.getBankCode().isBlank()) {
                    BANK_CODE = active.getBankCode();
                }
                if (active.getBankName() != null && !active.getBankName().isBlank()) {
                    BANK_NAME = active.getBankName();
                }
                if (active.getAccountNumber() != null && !active.getAccountNumber().isBlank()) {
                    ACCOUNT_NUMBER = active.getAccountNumber();
                }
                if (active.getAccountName() != null && !active.getAccountName().isBlank()) {
                    ACCOUNT_NAME = active.getAccountName();
                }
                if (active.getSepayToken() != null && !active.getSepayToken().isBlank()) {
                    SEPAY_API_TOKEN = active.getSepayToken().trim();
                }
            }
        } catch (Exception e) {
            System.err.println("[BankConfig] Không thể nạp tài khoản ngân hàng từ DB: " + e.getMessage());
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
