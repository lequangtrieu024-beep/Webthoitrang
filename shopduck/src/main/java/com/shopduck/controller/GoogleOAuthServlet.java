package com.shopduck.controller;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.shopduck.config.GoogleConfig;
import com.shopduck.dao.CustomerDAO;
import com.shopduck.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.UUID;

@WebServlet(urlPatterns = {"/auth/google", "/oauth2callback"})
public class GoogleOAuthServlet extends HttpServlet {

    private CustomerDAO customerDAO;
    private HttpClient httpClient;

    @Override
    public void init() throws ServletException {
        customerDAO = new CustomerDAO();
        httpClient = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(10))
                .followRedirects(HttpClient.Redirect.NORMAL)
                .build();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getServletPath();

        if ("/auth/google".equals(path)) {
            handleInitiateGoogleOAuth(req, resp);
        } else if ("/oauth2callback".equals(path)) {
            handleGoogleCallback(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/login");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        if ("save_credentials".equals(action) || "clear_credentials".equals(action)) {
            HttpSession adminSession = req.getSession(false);
            if (adminSession == null
                    || !(adminSession.getAttribute("adminId") instanceof Integer adminId)
                    || adminId <= 0
                    || !"admin".equalsIgnoreCase(String.valueOf(adminSession.getAttribute("adminRole")))) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ quản trị viên mới có quyền cấu hình OAuth.");
                return;
            }

            if ("save_credentials".equals(action)) {
                String clientId = req.getParameter("clientId");
                String clientSecret = req.getParameter("clientSecret");
                String redirectUri = req.getParameter("redirectUri");

                if (clientId != null && clientSecret != null) {
                    GoogleConfig.updateCredentials(clientId, clientSecret, redirectUri);
                }

                resp.sendRedirect(req.getContextPath() + "/auth/google");
                return;
            }

            GoogleConfig.clearCredentials();
            resp.sendRedirect(req.getContextPath() + "/auth/google");
            return;
        }

        doGet(req, resp);
    }

    /**
     * BƯỚC 1: Chuyển hướng người dùng sang hệ thống Google thật (accounts.google.com)
     */
    private void handleInitiateGoogleOAuth(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(true);

        String isPopup = req.getParameter("popup");
        if ("true".equalsIgnoreCase(isPopup)) {
            session.setAttribute("oauth_popup", "true");
        } else {
            session.removeAttribute("oauth_popup");
        }

        // Kiểm tra xem đã có Google Client ID & Secret chưa
        if (!GoogleConfig.isConfigured()) {
            HttpSession existingSession = req.getSession(false);
            boolean isAdmin = existingSession != null
                    && existingSession.getAttribute("adminId") instanceof Integer
                    && "admin".equalsIgnoreCase(String.valueOf(existingSession.getAttribute("adminRole")));
            if (isAdmin) {
                showGoogleSetupGuide(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/login?error=google_not_configured");
            }
            return;
        }

        // Tạo chuỗi state bảo mật CSRF
        String state = UUID.randomUUID().toString();
        session.setAttribute("oauth_state", state);

        // Tạo URL chuẩn OAuth 2.0 của Google
        String authUrl = "https://accounts.google.com/o/oauth2/v2/auth?"
                + "client_id=" + URLEncoder.encode(GoogleConfig.CLIENT_ID, StandardCharsets.UTF_8)
                + "&redirect_uri=" + URLEncoder.encode(GoogleConfig.REDIRECT_URI, StandardCharsets.UTF_8)
                + "&response_type=code"
                + "&scope=" + URLEncoder.encode("openid email profile", StandardCharsets.UTF_8)
                + "&access_type=offline"
                + "&prompt=select_account"
                + "&state=" + URLEncoder.encode(state, StandardCharsets.UTF_8);

        // Chuyển hướng sang Google thật!
        resp.sendRedirect(authUrl);
    }

    /**
     * BƯỚC 2: Google chuyển hướng về ứng dụng kèm mã `code`
     */
    private void handleGoogleCallback(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        String code = req.getParameter("code");
        String state = req.getParameter("state");
        String error = req.getParameter("error");

        if (error != null || code == null || code.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/login?error=google_cancelled");
            return;
        }

        // Kiểm tra CSRF state từ OAuth callback
        String expectedState = (session != null) ? (String) session.getAttribute("oauth_state") : null;
        if (session != null) {
            session.removeAttribute("oauth_state");
        }
        if (expectedState == null || state == null
                || !java.security.MessageDigest.isEqual(
                        expectedState.getBytes(StandardCharsets.UTF_8),
                        state.getBytes(StandardCharsets.UTF_8))) {
            resp.sendRedirect(req.getContextPath() + "/login?error=google_invalid_state");
            return;
        }

        try {
            // 1. Đổi code lấy Access Token từ Google
            String tokenUrl = "https://oauth2.googleapis.com/token";
            String formBody = "code=" + URLEncoder.encode(code, StandardCharsets.UTF_8)
                    + "&client_id=" + URLEncoder.encode(GoogleConfig.CLIENT_ID, StandardCharsets.UTF_8)
                    + "&client_secret=" + URLEncoder.encode(GoogleConfig.CLIENT_SECRET, StandardCharsets.UTF_8)
                    + "&redirect_uri=" + URLEncoder.encode(GoogleConfig.REDIRECT_URI, StandardCharsets.UTF_8)
                    + "&grant_type=authorization_code";

            HttpRequest tokenReq = HttpRequest.newBuilder()
                    .uri(URI.create(tokenUrl))
                    .header("Content-Type", "application/x-www-form-urlencoded")
                    .header("Accept", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(formBody))
                    .timeout(Duration.ofSeconds(15))
                    .build();

            HttpResponse<String> tokenResp = httpClient.send(tokenReq, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));

            if (tokenResp.statusCode() != 200) {
                System.err.println("Lỗi đổi token từ Google: " + tokenResp.body());
                resp.sendRedirect(req.getContextPath() + "/login?error=google_token_failed");
                return;
            }

            JsonObject tokenJson = JsonParser.parseString(tokenResp.body()).getAsJsonObject();
            String accessToken = tokenJson.has("access_token") ? tokenJson.get("access_token").getAsString() : null;

            if (accessToken == null || accessToken.isBlank()) {
                resp.sendRedirect(req.getContextPath() + "/login?error=google_no_access_token");
                return;
            }

            // 2. Lấy thông tin tài khoản cá nhân từ Google UserInfo API
            String userInfoUrl = "https://www.googleapis.com/oauth2/v3/userinfo";
            HttpRequest userReq = HttpRequest.newBuilder()
                    .uri(URI.create(userInfoUrl))
                    .header("Authorization", "Bearer " + accessToken)
                    .header("Accept", "application/json")
                    .GET()
                    .timeout(Duration.ofSeconds(15))
                    .build();

            HttpResponse<String> userResp = httpClient.send(userReq, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));

            if (userResp.statusCode() != 200) {
                System.err.println("Lỗi lấy thông tin người dùng từ Google: " + userResp.body());
                resp.sendRedirect(req.getContextPath() + "/login?error=google_userinfo_failed");
                return;
            }

            JsonObject profile = JsonParser.parseString(userResp.body()).getAsJsonObject();
            String email = profile.has("email") ? profile.get("email").getAsString().toLowerCase().trim() : null;
            String name = profile.has("name") ? profile.get("name").getAsString().trim() : "Khách hàng Google";

            if (email == null || email.isBlank()) {
                resp.sendRedirect(req.getContextPath() + "/login?error=google_email_missing");
                return;
            }

            // 3. Đồng bộ tài khoản vào cơ sở dữ liệu MySQL
            Customer customer = customerDAO.getCustomerByEmail(email);
            if (customer == null) {
                customer = new Customer();
                customer.setFullName(name);
                customer.setEmail(email);

                String baseUser = email.contains("@") ? email.substring(0, email.indexOf("@")).replaceAll("[^a-zA-Z0-9_]", "") : "google_user";
                if (baseUser.length() < 3) baseUser = "google_" + baseUser;
                String username = baseUser;
                int suffix = 1;
                while (customerDAO.usernameExists(username)) {
                    username = baseUser + suffix;
                    suffix++;
                }

                customer.setUsername(username);
                customer.setPassword(UUID.randomUUID().toString());
                customer.setPhone("0774329190");
                customer.setAddress("Việt Nam");
                customer.setStatus("active");

                customerDAO.addCustomer(customer);
                customer = customerDAO.getCustomerByEmail(email);
            }

            if (customer != null) {
                // 4. Chống Session Fixation & Thiết lập Session đăng nhập
                req.changeSessionId();
                session.setAttribute("customerId", customer.getId());
                session.setAttribute("fullName", customer.getFullName());
                session.setAttribute("username", customer.getUsername());
                session.setAttribute("email", customer.getEmail());
                session.setAttribute("customer", customer);
                // 5. Quay trở lại ứng dụng ShopDuck
                String isPopup = (String) session.getAttribute("oauth_popup");
                if ("true".equalsIgnoreCase(isPopup)) {
                    resp.setContentType("text/html; charset=UTF-8");
                    String popupSuccessHtml = """
                        <!DOCTYPE html>
                        <html>
                        <head><meta charset="UTF-8"><title>Đăng nhập Google thành công</title></head>
                        <body>
                            <script>
                                if (window.opener && !window.opener.closed) {
                                    window.opener.location.href = "{CONTEXT_PATH}/?welcome=true";
                                    window.close();
                                } else {
                                    window.location.href = "{CONTEXT_PATH}/?welcome=true";
                                }
                            </script>
                        </body>
                        </html>
                    """.replace("{CONTEXT_PATH}", req.getContextPath());
                    resp.getWriter().write(popupSuccessHtml);
                    return;
                }

                resp.sendRedirect(req.getContextPath() + "/?welcome=true");
                return;
            }

            resp.sendRedirect(req.getContextPath() + "/login?error=sync_failed");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/login?error=google_auth_error");
        }
    }

    /**
     * Màn hình hướng dẫn cài đặt Google Client ID khi chưa nhập vào hệ thống
     */
    private void showGoogleSetupGuide(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        resp.setContentType("text/html; charset=UTF-8");
        String contextPath = req.getContextPath();

        boolean hasInvalidId = GoogleConfig.CLIENT_ID != null && !GoogleConfig.CLIENT_ID.isBlank()
                && !GoogleConfig.CLIENT_ID.endsWith(".apps.googleusercontent.com");
        String warningBlock = hasInvalidId ? """
                <div style="background: #fef2f2; border: 1.5px solid #ef4444; border-radius: 12px; padding: 14px 16px; margin-bottom: 20px; color: #991b1b; font-size: 13.5px; line-height: 1.6;">
                    <strong><i class="bi bi-exclamation-triangle-fill"></i> Google từ chối mã Client ID vừa rồi:</strong><br/>
                    Bạn vừa nhập: <code style="background:#fee2e2;color:#b91c1c;padding:2px 6px;border-radius:4px;">{CURRENT_CLIENT_ID}</code>.<br/>
                    Google báo: <em>"The OAuth client was not found (Lỗi 401: invalid_client)"</em> vì đây chưa phải mã do Google Cloud cấp.<br/>
                    👉 Mã thật do Google cấp bắt buộc có đuôi <strong>.apps.googleusercontent.com</strong> (ví dụ: <code>12345678-xxxx.apps.googleusercontent.com</code>).
                </div>
        """.replace("{CURRENT_CLIENT_ID}", GoogleConfig.CLIENT_ID) : "";

        String html = """
        <!DOCTYPE html>
        <html lang="vi">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Cấu hình Đăng nhập Google Thật (Google OAuth 2.0)</title>
            <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
            <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
            <style>
                * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Plus Jakarta Sans', sans-serif; }
                body { background: #f8fafc; color: #0f172a; display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 20px; }
                .setup-card { background: #ffffff; max-width: 580px; width: 100%; border-radius: 20px; box-shadow: 0 20px 45px rgba(15,23,42,0.12); padding: 36px 32px; border: 1px solid #e2e8f0; }
                .badge-google { display: inline-flex; align-items: center; gap: 8px; background: #e8f0fe; color: #1a73e8; padding: 6px 14px; border-radius: 20px; font-size: 13px; font-weight: 700; margin-bottom: 16px; }
                h1 { font-size: 22px; font-weight: 800; color: #0f172a; margin-bottom: 8px; line-height: 1.3; }
                p { font-size: 14px; color: #64748b; line-height: 1.6; margin-bottom: 20px; }
                .step-box { background: #f1f5f9; border-left: 4px solid #1a73e8; border-radius: 10px; padding: 14px 16px; font-size: 13.5px; color: #334155; margin-bottom: 20px; line-height: 1.6; }
                .step-box ol { padding-left: 20px; }
                .step-box li { margin-bottom: 6px; }
                .step-box code { background: #e2e8f0; padding: 2px 6px; border-radius: 4px; color: #0f172a; font-weight: 600; font-family: monospace; font-size: 12.5px; }
                .form-group { margin-bottom: 16px; }
                label { display: block; font-size: 13px; font-weight: 700; color: #334155; margin-bottom: 6px; }
                input { width: 100%; height: 46px; padding: 10px 14px; border: 1.5px solid #cbd5e1; border-radius: 10px; font-size: 14px; outline: none; transition: all 0.2s; }
                input:focus { border-color: #1a73e8; box-shadow: 0 0 0 3px rgba(26,115,232,0.15); }
                .btn-submit { width: 100%; height: 48px; background: #1a73e8; color: #fff; border: none; border-radius: 12px; font-size: 15px; font-weight: 700; cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 8px; transition: background 0.2s; margin-top: 8px; }
                .btn-submit:hover { background: #1557b0; }
                .btn-demo { width: 100%; height: 42px; background: #f8fafc; color: #64748b; border: 1px solid #cbd5e1; border-radius: 12px; font-size: 14px; font-weight: 600; cursor: pointer; margin-top: 10px; display: flex; align-items: center; justify-content: center; gap: 6px; text-decoration: none; }
                .btn-demo:hover { background: #e2e8f0; color: #0f172a; }
            </style>
        </head>
        <body>
            <div class="setup-card">
                <div class="badge-google">
                    <svg viewBox="0 0 48 48" width="18" height="18">
                        <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
                        <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
                        <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.79l7.97-6.2z"/>
                        <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
                    </svg>
                    Google OAuth 2.0 Thật
                </div>

                <h1>Kết nối sang Google Đăng nhập thật</h1>
                <p>
                    Để chuyển hướng người dùng sang hệ thống <strong>accounts.google.com</strong> thật và nhận thông tin tài khoản trả về, Google yêu cầu tạo cặp khóa Client ID miễn phí tại Google Cloud Console.
                </p>

                {WARNING_BLOCK}

                <div class="step-box">
                    <strong>3 bước tạo khóa Google Cloud (2 phút):</strong>
                    <ol>
                        <li>Mở <a href="https://console.cloud.google.com/apis/credentials" target="_blank" style="color:#1a73e8;font-weight:700;text-decoration:underline;">Google Cloud Console &rarr; Credentials</a> (đăng nhập bằng Gmail của bạn).</li>
                        <li>Bấm <strong>Create Credentials &rarr; OAuth Client ID</strong> (chọn Application type: <em>Web Application</em>).</li>
                        <li>Tại mục <strong>Authorized redirect URIs</strong>, dán đường dẫn này:
                            <div style="display:flex;gap:6px;align-items:center;margin-top:6px;">
                                <code id="uriBox" style="flex:1;overflow-x:auto;">{REDIRECT_URI}</code>
                                <button type="button" onclick="navigator.clipboard.writeText('{REDIRECT_URI}');this.innerText='Đã sao chép!';" style="padding:4px 10px;font-size:12px;background:#1a73e8;color:#fff;border:none;border-radius:6px;cursor:pointer;">Sao chép</button>
                            </div>
                        </li>
                    </ol>
                </div>

                <form method="POST" action="{CONTEXT_PATH}/auth/google">
                    <input type="hidden" name="action" value="save_credentials" />
                    <input type="hidden" name="redirectUri" value="{REDIRECT_URI}" />

                    <div class="form-group">
                        <label>Google Client ID:</label>
                        <input type="text" name="clientId" placeholder="ví dụ: 123456789-xxxx.apps.googleusercontent.com" required autofocus />
                    </div>

                    <div class="form-group">
                        <label>Google Client Secret:</label>
                        <input type="password" name="clientSecret" placeholder="ví dụ: GOCSPX-xxxxxx" required />
                    </div>

                    <button type="submit" class="btn-submit">
                        <i class="bi bi-box-arrow-up-right"></i> Lưu & Chuyển sang Google Đăng nhập ngay &rarr;
                    </button>
                </form>


            </div>
        </body>
        </html>
        """.replace("{REDIRECT_URI}", GoogleConfig.REDIRECT_URI)
           .replace("{CONTEXT_PATH}", contextPath)
           .replace("{WARNING_BLOCK}", warningBlock);

        resp.getWriter().write(html);
    }
}
