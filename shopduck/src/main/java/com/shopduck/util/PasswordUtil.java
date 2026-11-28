package com.shopduck.util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.HexFormat;

/**
 * Tiện ích mã hóa và xác thực mật khẩu an toàn theo tiêu chuẩn Java Cryptography (JCA).
 * Sử dụng thuật toán PBKDF2 với HMAC-SHA256 và Salt ngẫu nhiên chống tấn công Rainbow Table / Brute Force.
 * Hỗ trợ tương thích ngược với mật khẩu dạng plain text cũ trong CSDL và tự động nâng cấp sang mã băm an toàn.
 */
public class PasswordUtil {

    private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int ITERATIONS = 10000;
    private static final int KEY_LENGTH = 256; // 256 bits = 32 bytes
    private static final int SALT_LENGTH = 16;  // 16 bytes

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    /**
     * Băm mật khẩu bằng thuật toán PBKDF2WithHmacSHA256 với Salt ngẫu nhiên 16 bytes.
     * Định dạng trả về: PBKDF2$10000$<saltHex>$<hashHex>
     *
     * @param plainPassword Mật khẩu gốc dạng plain text
     * @return Chuỗi mã băm an toàn lưu vào CSDL
     */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null || plainPassword.isEmpty()) {
            return null;
        }

        // Nếu đã được băm thì không băm lại
        if (isHashed(plainPassword)) {
            return plainPassword;
        }

        byte[] salt = new byte[SALT_LENGTH];
        SECURE_RANDOM.nextBytes(salt);

        byte[] hash = pbkdf2(plainPassword.toCharArray(), salt, ITERATIONS, KEY_LENGTH);

        String saltHex = HexFormat.of().formatHex(salt);
        String hashHex = HexFormat.of().formatHex(hash);

        return "PBKDF2$" + ITERATIONS + "$" + saltHex + "$" + hashHex;
    }

    /**
     * Xác thực mật khẩu người dùng nhập vào so với mật khẩu lưu trong cơ sở dữ liệu.
     * Hỗ trợ:
     * 1. Định dạng chuẩn PBKDF2$iterations$saltHex$hashHex
     * 2. Định dạng SHA256$saltHex$hashHex hoặc SHA-256 thô (64 ký tự hex)
     * 3. Tương thích ngược: Mật khẩu cũ chưa mã hóa (plain text)
     *
     * @param plainPassword Mật khẩu người dùng nhập
     * @param storedPassword Mật khẩu lấy từ cơ sở dữ liệu
     * @return true nếu mật khẩu chính xác
     */
    public static boolean checkPassword(String plainPassword, String storedPassword) {
        if (plainPassword == null || storedPassword == null) {
            return false;
        }

        // 1. Kiểm tra định dạng chuẩn PBKDF2
        if (storedPassword.startsWith("PBKDF2$")) {
            String[] parts = storedPassword.split("\\$");
            if (parts.length == 4) {
                try {
                    int iterations = Integer.parseInt(parts[1]);
                    byte[] salt = HexFormat.of().parseHex(parts[2]);
                    byte[] expectedHash = HexFormat.of().parseHex(parts[3]);

                    byte[] actualHash = pbkdf2(plainPassword.toCharArray(), salt, iterations, expectedHash.length * 8);
                    return MessageDigest.isEqual(expectedHash, actualHash);
                } catch (Exception e) {
                    return false;
                }
            }
        }

        // 2. Kiểm tra định dạng SHA256 có Salt
        if (storedPassword.startsWith("SHA256$")) {
            String[] parts = storedPassword.split("\\$");
            if (parts.length == 3) {
                try {
                    byte[] salt = HexFormat.of().parseHex(parts[1]);
                    byte[] expectedHash = HexFormat.of().parseHex(parts[2]);

                    MessageDigest md = MessageDigest.getInstance("SHA-256");
                    md.update(salt);
                    byte[] actualHash = md.digest(plainPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8));
                    return MessageDigest.isEqual(expectedHash, actualHash);
                } catch (Exception e) {
                    return false;
                }
            }
        }

        // 3. Kiểm tra định dạng SHA-256 hex thuần (64 ký tự)
        if (storedPassword.length() == 64 && storedPassword.matches("^[0-9a-fA-F]{64}$")) {
            try {
                MessageDigest md = MessageDigest.getInstance("SHA-256");
                byte[] actualHash = md.digest(plainPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8));
                String actualHex = HexFormat.of().formatHex(actualHash);
                return actualHex.equalsIgnoreCase(storedPassword);
            } catch (Exception e) {
                return false;
            }
        }

        // 4. Tương thích ngược: Tài khoản cũ lưu mật khẩu plain text
        return plainPassword.equals(storedPassword);
    }

    /**
     * Kiểm tra xem chuỗi có phải là mật khẩu đã được mã hóa hay chưa.
     */
    public static boolean isHashed(String password) {
        if (password == null) {
            return false;
        }
        if (password.startsWith("PBKDF2$") || password.startsWith("SHA256$")) {
            return true;
        }
        return password.length() == 64 && password.matches("^[0-9a-fA-F]{64}$");
    }

    /**
     * Kiểm tra xem mật khẩu này có phải là mật khẩu cũ dạng plain text cần được tự động băm lại vào DB hay không.
     */
    public static boolean needsRehash(String storedPassword) {
        return storedPassword != null && !isHashed(storedPassword);
    }

    private static byte[] pbkdf2(char[] password, byte[] salt, int iterations, int keyLength) {
        try {
            SecretKeyFactory skf = SecretKeyFactory.getInstance(ALGORITHM);
            PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, keyLength);
            return skf.generateSecret(spec).getEncoded();
        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new RuntimeException("Lỗi thuật toán mã hóa PBKDF2: " + e.getMessage(), e);
        }
    }
}
