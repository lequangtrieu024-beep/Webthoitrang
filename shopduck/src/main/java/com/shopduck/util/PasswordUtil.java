package com.shopduck.util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.HexFormat;

/**
 * Tiện ích mã hóa và xác thực mật khẩu an toàn theo chuẩn OWASP (PBKDF2WithHmacSHA256, 600.000 vòng, Salt 16 bytes).
 * Hỗ trợ nâng cấp tự động (rehash) cho các tài khoản PBKDF2 cũ có số vòng lặp thấp hơn.
 * Không chấp nhận mật khẩu dạng plain text hoặc SHA-256 không muối.
 */
public class PasswordUtil {

    private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
    public static final int ITERATIONS = 600_000;
    private static final int MIN_ACCEPTED_ITERATIONS = 1_000;
    private static final int MAX_ACCEPTED_ITERATIONS = 5_000_000;
    private static final int KEY_LENGTH = 256; // 256 bits = 32 bytes
    private static final int SALT_LENGTH = 16;  // 16 bytes

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    /**
     * Luôn băm mật khẩu đầu vào bằng PBKDF2WithHmacSHA256 với Salt ngẫu nhiên 16 bytes.
     * Không bao giờ bỏ qua chuỗi đầu vào dựa trên định dạng.
     *
     * @param plainPassword Mật khẩu gốc dạng plain text
     * @return Chuỗi mã băm định dạng PBKDF2$600000$<saltHex>$<hashHex>
     */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null || plainPassword.isEmpty()) {
            return null;
        }

        byte[] salt = new byte[SALT_LENGTH];
        SECURE_RANDOM.nextBytes(salt);

        byte[] hash = pbkdf2(plainPassword.toCharArray(), salt, ITERATIONS, KEY_LENGTH);

        String saltHex = HexFormat.of().formatHex(salt);
        String hashHex = HexFormat.of().formatHex(hash);

        return "PBKDF2$" + ITERATIONS + "$" + saltHex + "$" + hashHex;
    }

    /**
     * Xác thực mật khẩu người dùng nhập vào so với chuỗi băm PBKDF2 lưu trong CSDL.
     * Chỉ chấp nhận định dạng chuẩn PBKDF2$iterations$saltHex$hashHex (từ chối plain text và SHA-256 thô).
     *
     * @param plainPassword  Mật khẩu người dùng nhập
     * @param storedPassword Chuỗi băm lấy từ cơ sở dữ liệu
     * @return true nếu mật khẩu chính xác
     */
    public static boolean checkPassword(String plainPassword, String storedPassword) {
        if (plainPassword == null || plainPassword.isEmpty() || storedPassword == null) {
            return false;
        }

        if (!storedPassword.startsWith("PBKDF2$")) {
            return false;
        }

        String[] parts = storedPassword.split("\\$");
        if (parts.length != 4) {
            return false;
        }

        try {
            int iterations = Integer.parseInt(parts[1]);
            if (iterations < MIN_ACCEPTED_ITERATIONS || iterations > MAX_ACCEPTED_ITERATIONS) {
                return false;
            }
            byte[] salt = HexFormat.of().parseHex(parts[2]);
            byte[] expectedHash = HexFormat.of().parseHex(parts[3]);
            if (salt.length < 8 || expectedHash.length < 16) {
                return false;
            }

            byte[] actualHash = pbkdf2(plainPassword.toCharArray(), salt, iterations, expectedHash.length * 8);
            return MessageDigest.isEqual(expectedHash, actualHash);
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Kiểm tra chuỗi đọc từ CSDL có đúng định dạng băm PBKDF2 hay chưa.
     * Chỉ dùng để kiểm tra giá trị lưu trong DB, không dùng để bỏ qua bước băm đầu vào người dùng.
     */
    public static boolean isHashed(String storedPassword) {
        if (storedPassword == null || !storedPassword.startsWith("PBKDF2$")) {
            return false;
        }
        String[] parts = storedPassword.split("\\$");
        if (parts.length != 4) {
            return false;
        }
        try {
            int iterations = Integer.parseInt(parts[1]);
            byte[] salt = HexFormat.of().parseHex(parts[2]);
            byte[] hash = HexFormat.of().parseHex(parts[3]);
            return iterations >= MIN_ACCEPTED_ITERATIONS && salt.length >= 8 && hash.length >= 16;
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Kiểm tra mật khẩu trong DB có cần nâng cấp số vòng lặp lên chuẩn hiện tại (600.000) hay không.
     */
    public static boolean needsRehash(String storedPassword) {
        if (storedPassword == null || !storedPassword.startsWith("PBKDF2$")) {
            return true;
        }
        String[] parts = storedPassword.split("\\$");
        if (parts.length != 4) {
            return true;
        }
        try {
            int iterations = Integer.parseInt(parts[1]);
            return iterations < ITERATIONS;
        } catch (NumberFormatException e) {
            return true;
        }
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
