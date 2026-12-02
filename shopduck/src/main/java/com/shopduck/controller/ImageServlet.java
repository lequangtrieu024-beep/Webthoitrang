package com.shopduck.controller;

import com.shopduck.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Map;

/**
 * Servlet phục vụ ảnh sản phẩm từ một thư mục cấu hình duy nhất (UploadUtil.resolveUploadDir())
 * và tài nguyên tĩnh có sẵn trong webapp (/images).
 */
@WebServlet(urlPatterns = {"/images/*", "/uploads/images/*", "/uploads/*"})
public class ImageServlet extends HttpServlet {

    private static final Map<String, String> SAFE_UPLOAD_MIME = Map.of(
            "jpg", "image/jpeg",
            "jpeg", "image/jpeg",
            "png", "image/png",
            "webp", "image/webp"
    );

    private static final Map<String, String> SAFE_STATIC_MIME = Map.of(
            "jpg", "image/jpeg",
            "jpeg", "image/jpeg",
            "png", "image/png",
            "webp", "image/webp",
            "gif", "image/gif",
            "svg", "image/svg+xml"
    );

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

    private static class ResolvedImage {
        final File file;
        final String contentType;

        ResolvedImage(File file, String contentType) {
            this.file = file;
            this.contentType = contentType;
        }
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        response.setHeader("X-Content-Type-Options", "nosniff");

        String fileName = request.getPathInfo();
        if (fileName == null || fileName.equals("/")) {
            serveFallback(response);
            return;
        }

        if (fileName.startsWith("/")) {
            fileName = fileName.substring(1);
        }
        if (fileName.startsWith("images/")) {
            fileName = fileName.substring("images/".length());
        }

        if (fileName.isBlank() || fileName.contains("..") || fileName.contains("\\")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        ResolvedImage resolved = resolveImage(fileName);
        if (resolved == null) {
            serveFallback(response);
            return;
        }

        response.setContentType(resolved.contentType);
        response.setContentLengthLong(resolved.file.length());
        response.setHeader("Cache-Control", "public, max-age=86400");

        try (FileInputStream input = new FileInputStream(resolved.file);
             OutputStream output = response.getOutputStream()) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }
        }
    }

    private ResolvedImage resolveImage(String relativePath) {
        String ext = getExtension(relativePath);
        if (ext == null) {
            return null;
        }

        // 1. Thư mục upload duy nhất ngoài webroot: CHỈ cho phép jpg/jpeg/png/webp (chặn svg/html)
        if (SAFE_UPLOAD_MIME.containsKey(ext)) {
            Path uploadBase = UploadUtil.resolveUploadDir();
            Path candidate = uploadBase.resolve(relativePath).normalize();
            if (candidate.startsWith(uploadBase)) {
                File f = candidate.toFile();
                if (f.exists() && f.isFile()) {
                    return new ResolvedImage(f, SAFE_UPLOAD_MIME.get(ext));
                }
            }

            Path localFallback = Paths.get("uploads", "images").toAbsolutePath().normalize();
            Path localCandidate = localFallback.resolve(relativePath).normalize();
            if (localCandidate.startsWith(localFallback)) {
                File f = localCandidate.toFile();
                if (f.exists() && f.isFile()) {
                    return new ResolvedImage(f, SAFE_UPLOAD_MIME.get(ext));
                }
            }
        }

        // 2. Tài nguyên ảnh tĩnh có sẵn trong webapp (/images/...)
        if (SAFE_STATIC_MIME.containsKey(ext)) {
            String realBase = getServletContext().getRealPath("/images");
            if (realBase != null) {
                Path basePath = Paths.get(realBase).toAbsolutePath().normalize();
                Path candidate = basePath.resolve(relativePath).normalize();
                if (candidate.startsWith(basePath)) {
                    File f = candidate.toFile();
                    if (f.exists() && f.isFile()) {
                        return new ResolvedImage(f, SAFE_STATIC_MIME.get(ext));
                    }
                }
            }
        }

        return null;
    }

    private static String getExtension(String name) {
        int dot = name.lastIndexOf('.');
        if (dot < 0 || dot == name.length() - 1) {
            return null;
        }
        return name.substring(dot + 1).toLowerCase(Locale.ROOT);
    }

    private void serveFallback(HttpServletResponse response) throws IOException {
        ResolvedImage fallback = resolveImage("no-image.png");
        if (fallback != null) {
            response.setContentType("image/png");
            response.setContentLengthLong(fallback.file.length());
            response.setHeader("Cache-Control", "no-cache");
            try (FileInputStream input = new FileInputStream(fallback.file);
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