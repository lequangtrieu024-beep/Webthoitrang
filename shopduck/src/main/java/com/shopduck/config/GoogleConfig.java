package com.shopduck.config;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.Properties;

public class GoogleConfig {

    public static String CLIENT_ID = "";
    public static String CLIENT_SECRET = "";
    public static String REDIRECT_URI = "http://localhost:8080/ShopDuck/oauth2callback";

    static {
        loadProperties();
    }

    public static void loadProperties() {
        Properties prop = new Properties();
        try (InputStream input = GoogleConfig.class.getClassLoader().getResourceAsStream("google.properties")) {
            if (input != null) {
                prop.load(input);
            }
        } catch (Exception e) {
            System.err.println("[GoogleConfig] Không thể đọc google.properties: " + e.getMessage());
        }

        CLIENT_ID = resolve("GOOGLE_CLIENT_ID", prop, "google.client.id", CLIENT_ID);
        CLIENT_SECRET = resolve("GOOGLE_CLIENT_SECRET", prop, "google.client.secret", CLIENT_SECRET);
        REDIRECT_URI = resolve("GOOGLE_REDIRECT_URI", prop, "google.redirect.uri", REDIRECT_URI);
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
        return CLIENT_ID != null && !CLIENT_ID.isBlank() && !CLIENT_ID.startsWith("YOUR_")
                && CLIENT_ID.trim().endsWith(".apps.googleusercontent.com")
                && CLIENT_SECRET != null && !CLIENT_SECRET.isBlank() && !CLIENT_SECRET.startsWith("YOUR_");
    }

    public static synchronized void updateCredentials(String clientId, String clientSecret, String redirectUri) {
        if (clientId != null) CLIENT_ID = clientId.trim();
        if (clientSecret != null) CLIENT_SECRET = clientSecret.trim();
        if (redirectUri != null && !redirectUri.isBlank()) REDIRECT_URI = redirectUri.trim();

        try {
            Properties prop = new Properties();
            prop.setProperty("google.client.id", CLIENT_ID);
            prop.setProperty("google.client.secret", CLIENT_SECRET);
            prop.setProperty("google.redirect.uri", REDIRECT_URI);

            java.net.URL resource = GoogleConfig.class.getClassLoader().getResource("google.properties");
            if (resource != null && "file".equalsIgnoreCase(resource.getProtocol())) {
                File file = new File(resource.toURI());
                try (OutputStream out = new FileOutputStream(file)) {
                    prop.store(out, "Updated Google OAuth Credentials");
                }
            }
        } catch (Exception e) {
            System.err.println("[GoogleConfig] Không thể ghi google.properties: " + e.getMessage());
        }
    }

    public static synchronized void clearCredentials() {
        updateCredentials("", "", "http://localhost:8080/ShopDuck/oauth2callback");
    }
}
