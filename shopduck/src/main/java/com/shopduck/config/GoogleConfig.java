package com.shopduck.config;

import java.io.InputStream;
import java.io.OutputStream;
import java.io.FileOutputStream;
import java.io.File;
import java.util.Properties;

public class GoogleConfig {

    public static String CLIENT_ID = "";
    public static String CLIENT_SECRET = "";
    public static String REDIRECT_URI = "http://localhost:8080/ShopDuck/oauth2callback";

    static {
        loadProperties();
    }

    public static void loadProperties() {
        try (InputStream input = GoogleConfig.class.getClassLoader().getResourceAsStream("google.properties")) {
            if (input != null) {
                Properties prop = new Properties();
                prop.load(input);
                CLIENT_ID = prop.getProperty("google.client.id", CLIENT_ID).trim();
                CLIENT_SECRET = prop.getProperty("google.client.secret", CLIENT_SECRET).trim();
                REDIRECT_URI = prop.getProperty("google.redirect.uri", REDIRECT_URI).trim();
            }
        } catch (Exception e) {
            System.err.println("Không thể đọc google.properties: " + e.getMessage());
        }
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

            // Ghi vào file trong classpath classes
            java.net.URL resource = GoogleConfig.class.getClassLoader().getResource("google.properties");
            if (resource != null) {
                File file = new File(resource.toURI());
                try (OutputStream out = new FileOutputStream(file)) {
                    prop.store(out, "Updated Google OAuth Credentials");
                }
            }

            // Ghi vào source project nếu có
            File srcFile = new File("d:/ShopDuck/shopduck/src/main/resources/google.properties");
            if (srcFile.exists()) {
                try (OutputStream out = new FileOutputStream(srcFile)) {
                    prop.store(out, "Updated Google OAuth Credentials");
                }
            }
        } catch (Exception e) {
            System.err.println("Không thể ghi google.properties: " + e.getMessage());
        }
    }

    public static synchronized void clearCredentials() {
        updateCredentials("", "", "http://localhost:8080/ShopDuck/oauth2callback");
    }
}
