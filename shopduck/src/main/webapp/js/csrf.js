(function () {
    if (typeof window.shopduckEscapeHtml !== 'function') {
        window.shopduckEscapeHtml = function (str) {
            if (str === null || str === undefined) return '';
            return String(str)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#x27;');
        };
    }

    if (window.__shopduckCsrfInstalled) return;
    window.__shopduckCsrfInstalled = true;

    function getCsrfToken() {
        var cookies = document.cookie ? document.cookie.split(';') : [];
        for (var i = 0; i < cookies.length; i++) {
            var part = cookies[i].trim();
            if (part.indexOf('XSRF-TOKEN=') === 0) {
                return decodeURIComponent(part.substring('XSRF-TOKEN='.length));
            }
        }
        var meta = document.querySelector('meta[name="csrf-token"]');
        return meta ? meta.getAttribute('content') : '';
    }

    function injectFormToken(form) {
        if (!form || form.tagName !== 'FORM') return;
        var method = (form.getAttribute('method') || 'GET').toUpperCase();
        if (method !== 'POST') return;
        var token = getCsrfToken();
        if (!token) return;

        var existing = form.querySelector('input[name="_csrf"]');
        if (!existing) {
            existing = document.createElement('input');
            existing.type = 'hidden';
            existing.name = '_csrf';
            form.appendChild(existing);
        }
        existing.value = token;

        // Với multipart/form-data submit thuần, gắn _csrf vào query string của action để Filter đọc được
        var enctype = (form.getAttribute('enctype') || '').toLowerCase();
        if (enctype.indexOf('multipart/form-data') !== -1) {
            var rawAction = form.getAttribute('action') || window.location.pathname;
            if (rawAction.indexOf('_csrf=') === -1) {
                var sep = rawAction.indexOf('?') === -1 ? '?' : '&';
                form.setAttribute('action', rawAction + sep + '_csrf=' + encodeURIComponent(token));
            }
        }
    }

    function injectAllForms() {
        var forms = document.querySelectorAll('form');
        for (var i = 0; i < forms.length; i++) {
            injectFormToken(forms[i]);
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', injectAllForms);
    } else {
        injectAllForms();
    }

    document.addEventListener('submit', function (e) {
        if (e.target && e.target.tagName === 'FORM') {
            injectFormToken(e.target);
        }
    }, true);

    if (typeof window.fetch === 'function') {
        var origFetch = window.fetch;
        window.fetch = function (input, init) {
            init = init || {};
            var method = (init.method || (input && input.method) || 'GET').toUpperCase();
            if (method !== 'GET' && method !== 'HEAD' && method !== 'OPTIONS') {
                var urlStr = (typeof input === 'string') ? input : (input && input.url ? input.url : '');
                var isSameOrigin = !urlStr || urlStr.startsWith('/') || urlStr.startsWith(window.location.origin);
                if (isSameOrigin) {
                    var token = getCsrfToken();
                    if (token) {
                        var headers = new Headers(init.headers || (input && input.headers) || {});
                        if (!headers.has('X-CSRF-Token')) {
                            headers.set('X-CSRF-Token', token);
                        }
                        init.headers = headers;
                    }
                }
            }
            return origFetch.call(this, input, init);
        };
    }
})();
