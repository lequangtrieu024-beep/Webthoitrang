<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thông báo hệ thống - ShopDuck</title>
    <style>
        body { font-family: system-ui, -apple-system, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 20px; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 16px; max-width: 480px; width: 100%; padding: 32px; text-align: center; box-shadow: 0 12px 30px rgba(15, 23, 42, 0.08); }
        .code { font-size: 48px; font-weight: 800; color: #0f172a; margin-bottom: 8px; }
        p { color: #64748b; line-height: 1.6; margin-bottom: 24px; }
        a { display: inline-block; padding: 10px 20px; background: #0f172a; color: #fff; text-decoration: none; border-radius: 10px; font-weight: 600; }
    </style>
</head>
<body>
<div class="card">
    <div class="code"><c:out value="${requestScope['jakarta.servlet.error.status_code'] != null ? requestScope['jakarta.servlet.error.status_code'] : 500}" /></div>
    <h2>Đã xảy ra sự cố</h2>
    <p>Yêu cầu không thể xử lý hoặc bạn không có quyền truy cập nội dung này. Vui lòng thử lại sau.</p>
    <a href="${pageContext.request.contextPath}/">Về trang chủ</a>
</div>
</body>
</html>
