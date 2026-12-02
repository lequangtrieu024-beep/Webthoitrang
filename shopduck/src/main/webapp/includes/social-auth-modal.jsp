<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<script>
function openSocialOAuth(provider, event) {
    if (event && event.preventDefault) {
        event.preventDefault();
    }
    var w = 500, h = 660;
    var left = (window.screen.width - w) / 2;
    var top = (window.screen.height - h) / 2;
    var contextPath = window.contextPath || '';
    if (!contextPath && typeof document !== 'undefined') {
        var parts = window.location.pathname.split('/');
        contextPath = parts.length > 1 ? '/' + parts[1] : '';
    }
    
    // Gọi trực tiếp đến các Servlet xử lý OAuth thật
    var url = contextPath + '/auth/' + provider + '?popup=true';
    
    var popup = window.open(url, 'ShopDuck_OAuth_' + provider, 'width=' + w + ',height=' + h + ',top=' + top + ',left=' + left + ',scrollbars=yes,resizable=yes');
    if (!popup || popup.closed || typeof popup.closed === 'undefined') {
        // Nếu trình duyệt chặn popup, chuyển hướng trực tiếp
        window.location.href = url;
    }
}

// Lắng nghe tín hiệu khi cửa sổ OAuth hoàn tất đăng nhập -> tự động quay lại app
window.addEventListener('message', function(e) {
    if (e.origin !== window.location.origin) return;
    if (e.data && e.data.type === 'SOCIAL_AUTH_SUCCESS') {
        var contextPath = window.contextPath || '';
        if (!contextPath && typeof document !== 'undefined') {
            var parts = window.location.pathname.split('/');
            contextPath = parts.length > 1 ? '/' + parts[1] : '';
        }
        var redirectInput = document.getElementById('redirectUrl');
        var targetUrl = (redirectInput && redirectInput.value.trim()) ? redirectInput.value.trim() : '';
        if (!targetUrl) {
            var urlParams = new URLSearchParams(window.location.search);
            targetUrl = urlParams.get('redirect') || '';
        }

        if (targetUrl && targetUrl.startsWith('/') && !targetUrl.startsWith('//') && !targetUrl.startsWith('/\\')) {
            window.location.href = targetUrl;
        } else {
            window.location.href = contextPath + '/?welcome=true';
        }
    }
});
</script>
