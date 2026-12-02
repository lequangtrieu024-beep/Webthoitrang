package com.shopduck.util;

import jakarta.servlet.http.Part;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * Tiện ích lưu trữ và xác thực ảnh upload an toàn:
 * - Đường dẫn lưu trữ duy nhất từ biến môi trường SHOPDUCK_UPLOAD_DIR (không viết cứng ổ đĩa Windows).
 * - Whitelist đuôi file (jpg, jpeg, png, webp), giới hạn kích thước <= 5 MB.
 * - Kiểm tra magic bytes và giải mã ảnh thật (ImageIO / RIFF-WEBP) để chặn file giả mạo (.svg, .html, script).
 */
public final class UploadUtil {

    public static final long MAX_FILE_SIZE_BYTES = 5L * 1024 * 1024; // 5 MB
    public static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");

    public static class BadUploadException extends IOException {
        public BadUploadException(String message) {
            super(message);
        }
    }

    private UploadUtil() {
    }

    public static Path resolveUploadDir() {
        String envDir = System.getenv("SHOPDUCK_UPLOAD_DIR");
        if (envDir != null && !envDir.isBlank()) {
            return Paths.get(envDir.trim()).toAbsolutePath().normalize();
        }
        String sysProp = System.getProperty("shopduck.upload.dir");
        if (sysProp != null && !sysProp.isBlank()) {
            return Paths.get(sysProp.trim()).toAbsolutePath().normalize();
        }
        String userHome = System.getProperty("user.home");
        if (userHome != null && !userHome.isBlank()) {
            return Paths.get(userHome, "shopduck", "uploads", "images").toAbsolutePath().normalize();
        }
        return Paths.get("uploads", "images").toAbsolutePath().normalize();
    }

    public static String saveImage(Part part, String prefix) throws IOException {
        if (part == null || part.getSize() <= 0) {
            return null;
        }
        if (part.getSize() > MAX_FILE_SIZE_BYTES) {
            throw new BadUploadException("Kích thước ảnh vượt quá giới hạn tối đa 5 MB.");
        }

        String submittedName = extractSubmittedFileName(part);
        String ext = extractAllowedExtension(submittedName);
        if (ext == null) {
            throw new BadUploadException("Chỉ chấp nhận định dạng ảnh JPG, JPEG, PNG hoặc WEBP.");
        }

        byte[] data;
        try (InputStream in = part.getInputStream()) {
            data = readBounded(in, MAX_FILE_SIZE_BYTES);
        }
        if (data.length == 0) {
            throw new BadUploadException("File ảnh rỗng.");
        }
        if (!isValidImageContent(data, ext)) {
            throw new BadUploadException("Nội dung file không phải là ảnh hợp lệ (" + ext + ").");
        }

        Path uploadDir = resolveUploadDir();
        Files.createDirectories(uploadDir);

        String safePrefix = (prefix != null) ? prefix : "";
        String newFileName = safePrefix + System.currentTimeMillis() + "_"
                + UUID.randomUUID().toString().substring(0, 8) + "." + ext;
        Path target = uploadDir.resolve(newFileName).normalize();
        if (!target.startsWith(uploadDir)) {
            throw new BadUploadException("Đường dẫn lưu file không hợp lệ.");
        }

        Files.write(target, data);
        return newFileName;
    }

    public static String extractAllowedExtension(String fileName) {
        if (fileName == null || fileName.isBlank()) {
            return null;
        }
        String baseName = Paths.get(fileName.trim()).getFileName().toString();
        int dotIndex = baseName.lastIndexOf('.');
        if (dotIndex < 0 || dotIndex == baseName.length() - 1) {
            return null;
        }
        String ext = baseName.substring(dotIndex + 1).toLowerCase(Locale.ROOT);
        return ALLOWED_EXTENSIONS.contains(ext) ? ext : null;
    }

    public static boolean isValidImageContent(byte[] data, String ext) {
        if (data == null || data.length < 12 || ext == null) {
            return false;
        }
        String normalizedExt = ext.toLowerCase(Locale.ROOT);
        if (!ALLOWED_EXTENSIONS.contains(normalizedExt)) {
            return false;
        }

        if ("jpg".equals(normalizedExt) || "jpeg".equals(normalizedExt)) {
            if (!hasJpegMagic(data)) {
                return false;
            }
            return canDecodeImageIO(data);
        }

        if ("png".equals(normalizedExt)) {
            if (!hasPngMagic(data)) {
                return false;
            }
            return canDecodeImageIO(data);
        }

        if ("webp".equals(normalizedExt)) {
            return hasWebpMagic(data);
        }

        return false;
    }

    private static boolean hasJpegMagic(byte[] data) {
        return data.length >= 3
                && (data[0] & 0xFF) == 0xFF
                && (data[1] & 0xFF) == 0xD8
                && (data[2] & 0xFF) == 0xFF;
    }

    private static boolean hasPngMagic(byte[] data) {
        return data.length >= 8
                && (data[0] & 0xFF) == 0x89
                && data[1] == 0x50
                && data[2] == 0x4E
                && data[3] == 0x47
                && data[4] == 0x0D
                && data[5] == 0x0A
                && data[6] == 0x1A
                && data[7] == 0x0A;
    }

    private static boolean hasWebpMagic(byte[] data) {
        if (data.length < 16) {
            return false;
        }
        String riff = new String(data, 0, 4, StandardCharsets.US_ASCII);
        String webp = new String(data, 8, 4, StandardCharsets.US_ASCII);
        if (!"RIFF".equals(riff) || !"WEBP".equals(webp)) {
            return false;
        }
        String chunk = new String(data, 12, 4, StandardCharsets.US_ASCII);
        return "VP8 ".equals(chunk) || "VP8L".equals(chunk) || "VP8X".equals(chunk);
    }

    private static boolean canDecodeImageIO(byte[] data) {
        try {
            BufferedImage img = ImageIO.read(new ByteArrayInputStream(data));
            return img != null && img.getWidth() > 0 && img.getHeight() > 0;
        } catch (IOException e) {
            return false;
        }
    }

    private static byte[] readBounded(InputStream in, long maxBytes) throws IOException {
        byte[] buffer = new byte[8192];
        java.io.ByteArrayOutputStream baos = new java.io.ByteArrayOutputStream();
        long total = 0;
        int n;
        while ((n = in.read(buffer)) != -1) {
            total += n;
            if (total > maxBytes) {
                throw new BadUploadException("Kích thước ảnh vượt quá giới hạn tối đa 5 MB.");
            }
            baos.write(buffer, 0, n);
        }
        return baos.toByteArray();
    }

    private static String extractSubmittedFileName(Part part) {
        String submitted = part.getSubmittedFileName();
        if (submitted != null && !submitted.isBlank()) {
            return Paths.get(submitted).getFileName().toString();
        }
        String header = part.getHeader("content-disposition");
        if (header == null) {
            return null;
        }
        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                if (!name.isEmpty()) {
                    return Paths.get(name).getFileName().toString();
                }
            }
        }
        return null;
    }
}
