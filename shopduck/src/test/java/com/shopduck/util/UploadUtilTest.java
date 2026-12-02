package com.shopduck.util;

import com.shopduck.testutil.ServletTestDoubles;
import jakarta.servlet.http.Part;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;

class UploadUtilTest {

    @Test
    void rejectsDangerousExtensions() {
        assertNull(UploadUtil.extractAllowedExtension("evil.svg"));
        assertNull(UploadUtil.extractAllowedExtension("payload.html"));
        assertNull(UploadUtil.extractAllowedExtension("shell.jsp"));
        assertNull(UploadUtil.extractAllowedExtension("photo.gif"));
        assertEquals("png", UploadUtil.extractAllowedExtension("../../avatar.PNG"));
        assertEquals("webp", UploadUtil.extractAllowedExtension("pic.webp"));
    }

    @Test
    void rejectsSpoofedImageContainingScript() {
        byte[] fakePng = "<svg onload=alert(1)></svg>".getBytes(StandardCharsets.UTF_8);
        assertFalse(UploadUtil.isValidImageContent(fakePng, "png"));
        assertFalse(UploadUtil.isValidImageContent(fakePng, "jpg"));
        assertFalse(UploadUtil.isValidImageContent(fakePng, "webp"));
    }

    @Test
    void acceptsValidPngAndWritesToConfiguredDir(@TempDir Path tempDir) throws Exception {
        BufferedImage img = new BufferedImage(10, 10, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(img, "png", baos);
        byte[] pngBytes = baos.toByteArray();

        assertTrue(UploadUtil.isValidImageContent(pngBytes, "png"));

        Part part = ServletTestDoubles.stubPart("test.png", pngBytes.length, pngBytes);

        String oldProp = System.getProperty("shopduck.upload.dir");
        try {
            System.setProperty("shopduck.upload.dir", tempDir.toString());
            String savedName = UploadUtil.saveImage(part, "unit_");
            assertNotNull(savedName);
            assertTrue(savedName.startsWith("unit_"));
            assertTrue(savedName.endsWith(".png"));
            assertTrue(Files.exists(tempDir.resolve(savedName)));
        } finally {
            if (oldProp != null) {
                System.setProperty("shopduck.upload.dir", oldProp);
            } else {
                System.clearProperty("shopduck.upload.dir");
            }
        }
    }

    @Test
    void rejectsOversizedUpload() {
        Part part = ServletTestDoubles.stubPart("big.png", UploadUtil.MAX_FILE_SIZE_BYTES + 1, new byte[0]);
        assertThrows(UploadUtil.BadUploadException.class, () -> UploadUtil.saveImage(part, ""));
    }

    @Test
    void defaultUploadDirIsPortableWithoutHardcodedWindowsDrives() {
        String oldProp = System.getProperty("shopduck.upload.dir");
        System.clearProperty("shopduck.upload.dir");
        try {
            String dir = UploadUtil.resolveUploadDir().toString();
            assertFalse(dir.contains("D:\\ShopDuck\\uploads"), "Should not use author's hardcoded D:/ path");
        } finally {
            if (oldProp != null) {
                System.setProperty("shopduck.upload.dir", oldProp);
            }
        }
    }
}
