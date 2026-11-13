package com.shopduck.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;

/**
 * Servlet phục vụ ảnh sản phẩm được lưu ở một thư mục THẬT trên ổ đĩa,
 * nằm ngoài project và ngoài thư mục deploy của Tomcat (xem UPLOAD_DIR
 * trong ProductServlet). Nhờ vậy ảnh không bị mất khi build/deploy lại.
 *
 * Ví dụ: request "/images/1699999999_abc123.jpg" sẽ được servlet này
 * đọc từ file "D:/ShopDuck/uploads/images/1699999999_abc123.jpg" và trả về.
 */
@WebServlet(urlPatterns = {"/images/*", "/uploads/images/*", "/uploads/*"})
public class ImageServlet extends HttpServlet {

    private static final String[] CANDIDATE_DIRS = {
            "D:/ShopDuck/uploads/images",
            "d:/Downloads/ShopDuck/uploads/images",
            "uploads/images"
    };

    private static final String SVG_PLACEHOLDER =
            "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 400 400\" width=\"100%\" height=\"100%\">" +
            "<rect width=\"400\" height=\"400\" fill=\"#f8fafc\"/>" +
            "<rect x=\"20\" y=\"20\" width=\"360\" height=\"360\" rx=\"20\" fill=\"#f1f5f9\" stroke=\"#e2e8f0\" stroke-width=\"2\"/>" +
            "<g fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"3\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" +
            "<rect x=\"130\" y=\"140\" width=\"140\" height=\"100\" rx=\"12\"/>" +
            "<circle cx=\"200\" cy=\"190\" r=\"28\"/>" +
            "<circle cx=\"245\" cy=\"165\" r=\"4\" fill=\"#94a3b8\"/>" +
            "<path d=\"M175 140 v-12 a6 6 0 0 1 6 -6 h38 a6 6 0 0 1 6 6 v12\"/>" +
            "</g>" +
            "<text x=\"200\" y=\"280\" text-anchor=\"middle\" fill=\"#475569\" font-family=\"system-ui, -apple-system, sans-serif\" font-size=\"18\" font-weight=\"bold\" letter-spacing=\"1\">SHOPDUCK</text>" +
            "<text x=\"200\" y=\"305\" text-anchor=\"middle\" fill=\"#94a3b8\" font-family=\"system-ui, -apple-system, sans-serif\" font-size=\"13\">Hình ảnh đang cập nhật</text>" +
            "</svg>";

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String fileName = request.getPathInfo(); // dạng "/tenfile.jpg"

        if (fileName == null || fileName.equals("/")) {
            serveFallback(response);
            return;
        }

        // Bỏ dấu "/" ở đầu
        if (fileName.startsWith("/")) {
            fileName = fileName.substring(1);
        }
        if (fileName.startsWith("images/")) {
            fileName = fileName.substring("images/".length());
        }

        // Chặn path traversal (vd: ../../etc/passwd)
        if (fileName.isBlank() || fileName.contains("..")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        File file = resolveFile(fileName);

        if (file == null || !file.exists() || !file.isFile()) {
            // Không tìm thấy ảnh -> Phục vụ ảnh no-image hoặc placeholder SVG
            serveFallback(response);
            return;
        }

        // Xác định content-type dựa theo phần mở rộng file
        String contentType = getServletContext().getMimeType(file.getName());

        if (contentType == null) {
            contentType = Files.probeContentType(file.toPath());
        }

        if (contentType == null) {
            contentType = "application/octet-stream";
        }

        response.setContentType(contentType);
        response.setContentLengthLong(file.length());

        // Cho phép trình duyệt cache ảnh (ảnh sản phẩm ít khi đổi liên tục)
        response.setHeader("Cache-Control", "public, max-age=86400");

        try (
                FileInputStream input = new FileInputStream(file);
                OutputStream output = response.getOutputStream()
        ) {

            byte[] buffer = new byte[8192];
            int bytesRead;

            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }
        }
    }

    private File resolveFile(String fileName) {
        // 1. Thử qua các thư mục uploads trên ổ đĩa
        for (String dirPath : CANDIDATE_DIRS) {
            File f = new File(dirPath, fileName);
            if (f.exists() && f.isFile()) {
                return f;
            }
        }

        // 2. Thử qua real path trong webapp (/images/...)
        String realPath = getServletContext().getRealPath("/images/" + fileName);
        if (realPath != null) {
            File f = new File(realPath);
            if (f.exists() && f.isFile()) {
                return f;
            }
        }

        // 3. Thử qua real path /uploads/images/...
        String uploadRealPath = getServletContext().getRealPath("/uploads/images/" + fileName);
        if (uploadRealPath != null) {
            File f = new File(uploadRealPath);
            if (f.exists() && f.isFile()) {
                return f;
            }
        }

        return null;
    }

    private void serveFallback(HttpServletResponse response) throws IOException {
        File fallbackFile = resolveFile("no-image.png");
        if (fallbackFile != null && fallbackFile.exists() && fallbackFile.isFile()) {
            response.setContentType("image/png");
            response.setContentLengthLong(fallbackFile.length());
            response.setHeader("Cache-Control", "no-cache");
            try (FileInputStream input = new FileInputStream(fallbackFile);
                 OutputStream output = response.getOutputStream()) {
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = input.read(buffer)) != -1) {
                    output.write(buffer, 0, bytesRead);
                }
            }
        } else {
            byte[] svgBytes = SVG_PLACEHOLDER.getBytes(java.nio.charset.StandardCharsets.UTF_8);
            response.setContentType("image/svg+xml;charset=utf-8");
            response.setContentLength(svgBytes.length);
            response.setHeader("Cache-Control", "no-cache");
            try (OutputStream output = response.getOutputStream()) {
                output.write(svgBytes);
            }
        }
    }
}