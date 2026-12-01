package com.shopduck.service;

import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.Properties;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Dịch vụ gửi email qua SMTP (hỗ trợ STARTTLS và SSL/TLS) bằng JDK chuẩn.
 * Cấu hình đọc từ mail.properties hoặc biến môi trường SHOPDUCK_SMTP_*.
 */
public class EmailService {

    private static final int CONNECT_TIMEOUT_MS = 10_000;
    private static final int READ_TIMEOUT_MS = 10_000;

    private static final ExecutorService MAIL_EXECUTOR = Executors.newCachedThreadPool(runnable -> {
        Thread t = new Thread(runnable, "shopduck-mail-sender");
        t.setDaemon(true);
        return t;
    });

    private static final Properties MAIL_PROPS = loadProperties();

    private static Properties loadProperties() {
        Properties props = new Properties();
        try (InputStream is = EmailService.class.getClassLoader().getResourceAsStream("mail.properties")) {
            if (is != null) {
                props.load(is);
            }
        } catch (IOException e) {
            System.err.println("[EmailService] Không thể đọc mail.properties: " + e.getMessage());
        }
        return props;
    }

    private static String getConfig(String propKey, String envKey, String defaultValue) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.isBlank()) {
            return envVal.trim();
        }
        String propVal = MAIL_PROPS.getProperty(propKey);
        if (propVal != null && !propVal.isBlank()) {
            return propVal.trim();
        }
        return defaultValue;
    }

    private static boolean getBoolConfig(String propKey, String envKey, boolean defaultValue) {
        String val = getConfig(propKey, envKey, String.valueOf(defaultValue));
        return "true".equalsIgnoreCase(val) || "1".equals(val);
    }

    public static boolean isConfigured() {
        String host = getConfig("mail.smtp.host", "SHOPDUCK_SMTP_HOST", "");
        String username = getConfig("mail.smtp.username", "SHOPDUCK_SMTP_USERNAME", "");
        String password = getConfig("mail.smtp.password", "SHOPDUCK_SMTP_PASSWORD", "");
        boolean auth = getBoolConfig("mail.smtp.auth", "SHOPDUCK_SMTP_AUTH", true);
        if (host.isEmpty()) {
            return false;
        }
        if (auth) {
            return !username.isEmpty() && !password.isEmpty()
                    && !username.startsWith("YOUR_") && !password.startsWith("YOUR_");
        }
        return true;
    }

    /**
     * Gửi mã OTP đặt lại mật khẩu bất đồng bộ để tránh chênh lệch thời gian phản hồi (timing side-channel).
     */
    public static void sendPasswordResetOtpAsync(String toEmail, String fullName, String otp) {
        if (toEmail == null || toEmail.isBlank() || otp == null || otp.isBlank()) {
            return;
        }
        MAIL_EXECUTOR.submit(() -> {
            String greetingName = (fullName != null && !fullName.isBlank()) ? sanitizeHeader(fullName) : "Quý khách";
            String subject = "[ShopDuck] Mã xác thực OTP đặt lại mật khẩu";
            String body = "Xin chào " + greetingName + ",\n\n"
                    + "Bạn vừa yêu cầu đặt lại mật khẩu cho tài khoản ShopDuck.\n"
                    + "Mã xác thực OTP của bạn là: " + otp + "\n\n"
                    + "Mã có hiệu lực trong vòng 10 phút và tối đa 5 lần nhập sai.\n"
                    + "Nếu bạn không thực hiện yêu cầu này, vui lòng bỏ qua email và không chia sẻ mã cho bất kỳ ai.\n\n"
                    + "Trân trọng,\nShopDuck";
            try {
                sendEmail(toEmail, subject, body);
            } catch (Exception e) {
                System.err.println("[EmailService] Gửi email OTP thất bại: " + e.getMessage());
            }
        });
    }

    public static void sendEmail(String toEmail, String subject, String body) throws IOException {
        if (!isConfigured()) {
            System.err.println("[EmailService] SMTP chưa được cấu hình trong mail.properties, không thể gửi email.");
            return;
        }

        String host = getConfig("mail.smtp.host", "SHOPDUCK_SMTP_HOST", "");
        int port = Integer.parseInt(getConfig("mail.smtp.port", "SHOPDUCK_SMTP_PORT", "587"));
        String username = getConfig("mail.smtp.username", "SHOPDUCK_SMTP_USERNAME", "");
        String password = getConfig("mail.smtp.password", "SHOPDUCK_SMTP_PASSWORD", "");
        String fromEmail = sanitizeHeader(getConfig("mail.smtp.from", "SHOPDUCK_SMTP_FROM", username));
        String fromName = sanitizeHeader(getConfig("mail.smtp.fromName", "SHOPDUCK_SMTP_FROM_NAME", "ShopDuck"));
        boolean auth = getBoolConfig("mail.smtp.auth", "SHOPDUCK_SMTP_AUTH", true);
        boolean starttls = getBoolConfig("mail.smtp.starttls", "SHOPDUCK_SMTP_STARTTLS", true);
        boolean ssl = getBoolConfig("mail.smtp.ssl", "SHOPDUCK_SMTP_SSL", false);

        String cleanTo = sanitizeHeader(toEmail);
        String cleanSubject = sanitizeHeader(subject);
        if (cleanTo.isEmpty() || fromEmail.isEmpty()) {
            throw new IllegalArgumentException("Địa chỉ email gửi hoặc nhận không hợp lệ.");
        }

        Socket rawSocket = new Socket();
        rawSocket.connect(new InetSocketAddress(host, port), CONNECT_TIMEOUT_MS);
        rawSocket.setSoTimeout(READ_TIMEOUT_MS);

        Socket activeSocket = rawSocket;
        if (ssl) {
            activeSocket = upgradeToTls(rawSocket, host, port);
        }

        try (Socket closeableSocket = activeSocket;
             BufferedReader reader = new BufferedReader(new InputStreamReader(closeableSocket.getInputStream(), StandardCharsets.UTF_8));
             BufferedWriter writer = new BufferedWriter(new OutputStreamWriter(closeableSocket.getOutputStream(), StandardCharsets.UTF_8))) {

            expectCode(reader, 220);
            sendCommand(writer, "EHLO shopduck.local");
            expectCode(reader, 250);

            if (!ssl && starttls) {
                sendCommand(writer, "STARTTLS");
                expectCode(reader, 220);

                Socket tlsSocket = upgradeToTls(closeableSocket, host, port);
                BufferedReader tlsReader = new BufferedReader(new InputStreamReader(tlsSocket.getInputStream(), StandardCharsets.UTF_8));
                BufferedWriter tlsWriter = new BufferedWriter(new OutputStreamWriter(tlsSocket.getOutputStream(), StandardCharsets.UTF_8));
                try {
                    sendCommand(tlsWriter, "EHLO shopduck.local");
                    expectCode(tlsReader, 250);
                    sendSmtpPayload(tlsReader, tlsWriter, host, auth, username, password, fromEmail, fromName, cleanTo, cleanSubject, body);
                } finally {
                    try {
                        tlsSocket.close();
                    } catch (IOException ignored) {
                    }
                }
                return;
            }

            sendSmtpPayload(reader, writer, host, auth, username, password, fromEmail, fromName, cleanTo, cleanSubject, body);
        }
    }

    private static void sendSmtpPayload(
            BufferedReader reader,
            BufferedWriter writer,
            String host,
            boolean auth,
            String username,
            String password,
            String fromEmail,
            String fromName,
            String toEmail,
            String subject,
            String body
    ) throws IOException {

        if (auth) {
            sendCommand(writer, "AUTH LOGIN");
            expectCode(reader, 334);
            sendCommand(writer, Base64.getEncoder().encodeToString(username.getBytes(StandardCharsets.UTF_8)));
            expectCode(reader, 334);
            sendCommand(writer, Base64.getEncoder().encodeToString(password.getBytes(StandardCharsets.UTF_8)));
            expectCode(reader, 235);
        }

        sendCommand(writer, "MAIL FROM:<" + fromEmail + ">");
        expectCode(reader, 250);

        sendCommand(writer, "RCPT TO:<" + toEmail + ">");
        expectCode(reader, 250);

        sendCommand(writer, "DATA");
        expectCode(reader, 354);

        String encodedSubject = "=?UTF-8?B?" + Base64.getEncoder().encodeToString(subject.getBytes(StandardCharsets.UTF_8)) + "?=";
        String encodedFromName = "=?UTF-8?B?" + Base64.getEncoder().encodeToString(fromName.getBytes(StandardCharsets.UTF_8)) + "?=";
        String encodedBody = Base64.getMimeEncoder(76, new byte[]{'\r', '\n'})
                .encodeToString(body.getBytes(StandardCharsets.UTF_8));

        StringBuilder msg = new StringBuilder();
        msg.append("From: ").append(encodedFromName).append(" <").append(fromEmail).append(">\r\n");
        msg.append("To: <").append(toEmail).append(">\r\n");
        msg.append("Subject: ").append(encodedSubject).append("\r\n");
        msg.append("Message-ID: <").append(UUID.randomUUID()).append("@").append(host).append(">\r\n");
        msg.append("MIME-Version: 1.0\r\n");
        msg.append("Content-Type: text/plain; charset=UTF-8\r\n");
        msg.append("Content-Transfer-Encoding: base64\r\n");
        msg.append("\r\n");
        msg.append(encodedBody).append("\r\n.\r\n");

        writer.write(msg.toString());
        writer.flush();
        expectCode(reader, 250);

        sendCommand(writer, "QUIT");
        expectCode(reader, 221);
    }

    private static SSLSocket upgradeToTls(Socket baseSocket, String host, int port) throws IOException {
        SSLSocketFactory factory = (SSLSocketFactory) SSLSocketFactory.getDefault();
        SSLSocket sslSocket = (SSLSocket) factory.createSocket(baseSocket, host, port, true);
        SSLParameters params = sslSocket.getSSLParameters();
        params.setEndpointIdentificationAlgorithm("HTTPS");
        sslSocket.setSSLParameters(params);
        sslSocket.startHandshake();
        return sslSocket;
    }

    private static void sendCommand(BufferedWriter writer, String command) throws IOException {
        writer.write(command);
        writer.write("\r\n");
        writer.flush();
    }

    private static void expectCode(BufferedReader reader, int expectedCode) throws IOException {
        String line;
        String lastLine = null;
        while ((line = reader.readLine()) != null) {
            lastLine = line;
            if (line.length() < 4 || line.charAt(3) != '-') {
                break;
            }
        }
        if (lastLine == null || lastLine.length() < 3) {
            throw new IOException("Phản hồi SMTP không hợp lệ: " + lastLine);
        }
        int actualCode;
        try {
            actualCode = Integer.parseInt(lastLine.substring(0, 3));
        } catch (NumberFormatException e) {
            throw new IOException("Mã phản hồi SMTP không hợp lệ: " + lastLine, e);
        }
        if (actualCode != expectedCode && !(expectedCode == 250 && actualCode == 251)) {
            throw new IOException("Lỗi SMTP (kỳ vọng " + expectedCode + ", nhận " + actualCode + "): " + lastLine);
        }
    }

    private static String sanitizeHeader(String input) {
        if (input == null) {
            return "";
        }
        return input.replace("\r", "").replace("\n", "").trim();
    }
}
