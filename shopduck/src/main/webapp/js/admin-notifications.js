/**
 * ShopDuck Admin - Real-time Payment & Refund Notifications
 * Tự động thăm dò thông báo tiền về tài khoản và yêu cầu hoàn tiền khi hủy đơn QR
 */
(function () {
    if (window.__shopDuckAdminNotificationsLoaded) return;
    window.__shopDuckAdminNotificationsLoaded = true;

    const contextPath = (typeof window.APP_CONTEXT_PATH !== 'undefined') 
        ? window.APP_CONTEXT_PATH 
        : (document.body.dataset.contextPath || '/ShopDuck');

    function escapeHtml(str) {
        if (str === null || str === undefined) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    let lastKnownTimestamp = Date.now();
    let isPolling = false;
    const shownToastIds = new Set();

    // Âm thanh chuông báo
    function playNotificationChime(isRefund) {
        try {
            const AudioCtx = window.AudioContext || window.webkitAudioContext;
            if (!AudioCtx) return;
            const ctx = new AudioCtx();

            const osc1 = ctx.createOscillator();
            const osc2 = ctx.createOscillator();
            const gain = ctx.createGain();

            if (isRefund) {
                // Âm thanh cảnh báo hoàn tiền (2 nốt trầm-cao cảnh báo)
                osc1.type = 'triangle';
                osc1.frequency.setValueAtTime(440, ctx.currentTime); // A4
                osc1.frequency.exponentialRampToValueAtTime(330, ctx.currentTime + 0.2); // E4

                osc2.type = 'sine';
                osc2.frequency.setValueAtTime(660, ctx.currentTime + 0.1);
                osc2.frequency.exponentialRampToValueAtTime(880, ctx.currentTime + 0.4);

                gain.gain.setValueAtTime(0.3, ctx.currentTime);
                gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.8);
            } else {
                // Âm thanh ting ting nhận tiền
                osc1.type = 'sine';
                osc1.frequency.setValueAtTime(523.25, ctx.currentTime); // C5
                osc1.frequency.exponentialRampToValueAtTime(659.25, ctx.currentTime + 0.12); // E5

                osc2.type = 'sine';
                osc2.frequency.setValueAtTime(659.25, ctx.currentTime + 0.12);
                osc2.frequency.exponentialRampToValueAtTime(1046.50, ctx.currentTime + 0.35); // C6

                gain.gain.setValueAtTime(0.25, ctx.currentTime);
                gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.8);
            }

            osc1.connect(gain);
            osc2.connect(gain);
            gain.connect(ctx.destination);

            osc1.start(ctx.currentTime);
            osc1.stop(ctx.currentTime + 0.3);
            osc2.start(ctx.currentTime + 0.12);
            osc2.stop(ctx.currentTime + 0.8);
        } catch (e) {
            // Audio context có thể bị chặn nếu chưa tương tác
        }
    }

    // Định dạng số tiền VNĐ
    function formatVND(amount) {
        if (amount === undefined || amount === null) return '';
        const num = Number(amount);
        if (isNaN(num)) return amount;
        return num.toLocaleString('vi-VN') + 'đ';
    }

    // Hiển thị Toast Notification góc phải màn hình
    function showNotificationToast(item) {
        if (!item) return;
        if (item.id && shownToastIds.has(item.id)) return;
        if (item.id) shownToastIds.add(item.id);

        let container = document.getElementById('adminToastContainer');
        if (!container) {
            container = document.createElement('div');
            container.id = 'adminToastContainer';
            container.style.cssText = 'position:fixed; top:24px; right:24px; z-index:99999; display:flex; flex-direction:column; gap:12px; pointer-events:none;';
            document.body.appendChild(container);
        }

        const rawCode = item.orderCode && item.orderCode !== 'SYSTEM' ? item.orderCode.replace(/^#/, '') : '';
        const orderDisplay = rawCode ? '#' + rawCode : '';
        const amountNum = item.amount ? Number(item.amount) : 0;
        const bankTitle = item.bankName || 'Ngân hàng';
        const accountNum = item.accountNumber || '';
        const isRefund = (item.type === 'refund');

        const toast = document.createElement('div');
        if (isRefund) {
            toast.style.cssText = 'pointer-events:auto; background:linear-gradient(135deg, #b91c1c 0%, #dc2626 50%, #ea580c 100%); color:#fff; border-radius:14px; padding:16px 18px; box-shadow:0 12px 28px rgba(220,38,38,0.45); display:flex; align-items:flex-start; gap:14px; min-width:350px; max-width:440px; animation:slideInToast 0.35s cubic-bezier(0.16,1,0.3,1); font-family:inherit; border:1px solid rgba(255,255,255,0.25);';
        } else {
            toast.style.cssText = 'pointer-events:auto; background:linear-gradient(135deg, #059669 0%, #047857 100%); color:#fff; border-radius:14px; padding:16px 18px; box-shadow:0 12px 28px rgba(5,150,105,0.45); display:flex; align-items:flex-start; gap:14px; min-width:340px; max-width:420px; animation:slideInToast 0.35s cubic-bezier(0.16,1,0.3,1); font-family:inherit; border:1px solid rgba(255,255,255,0.2);';
        }

        const tagText = isRefund ? '⚠️ CẦN HOÀN TIỀN (HỦY ĐƠN QR)' : '🔔 TIỀN VỀ TÀI KHOẢN!';
        const iconClass = isRefund ? 'bi bi-arrow-counterclockwise' : 'bi bi-cash-stack';
        const amountDisplay = amountNum > 0 ? (isRefund ? '-' + formatVND(amountNum) : '+' + formatVND(amountNum)) : '';

        toast.innerHTML = `
            <div style="width:42px; height:42px; border-radius:12px; background:rgba(255,255,255,0.22); display:flex; align-items:center; justify-content:center; font-size:22px; flex-shrink:0; box-shadow:0 4px 10px rgba(0,0,0,0.15);">
                <i class="${iconClass}"></i>
            </div>
            <div style="flex:1;">
                <div style="display:flex; align-items:center; justify-content:space-between; gap:6px; margin-bottom:4px;">
                    <span style="font-size:11px; text-transform:uppercase; letter-spacing:0.6px; background:rgba(255,255,255,0.25); padding:2px 8px; border-radius:20px; font-weight:800; display:inline-flex; align-items:center; gap:4px;">
                        ${tagText}
                    </span>
                    <span style="font-size:11px; opacity:0.85;">Vừa xong</span>
                </div>

                ${amountDisplay ? `
                    <div style="font-size:22px; font-weight:800; color:#fef08a; text-shadow:0 2px 6px rgba(0,0,0,0.3); line-height:1.2; margin:4px 0 6px;">
                        ${amountDisplay}
                    </div>
                ` : ''}

                <div style="font-size:14px; font-weight:700; color:#ffffff; margin-bottom:4px; display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                    ${orderDisplay ? `
                        <span>Đơn hàng: <strong style="background:#ffffff; color:${isRefund ? '#b91c1c' : '#047857'}; padding:2px 7px; border-radius:5px; font-weight:800; font-size:13.5px; box-shadow:0 2px 4px rgba(0,0,0,0.1);">${orderDisplay}</strong></span>
                    ` : `<span>${item.title || 'Thông báo'}</span>`}
                </div>

                <div style="font-size:12.5px; opacity:0.95; line-height:1.4; color:#ffffff;">
                    ${item.message || (bankTitle + (accountNum ? ' • STK: ' + accountNum : ''))}
                </div>

                ${rawCode ? `
                    <a href="${contextPath}/admin/orders?search=${encodeURIComponent(rawCode)}" 
                       style="display:inline-flex; align-items:center; gap:6px; margin-top:10px; padding:7px 14px; background:rgba(255,255,255,0.25); color:#ffffff; border-radius:8px; font-size:12px; text-decoration:none; font-weight:800; transition:all 0.2s ease; border:1px solid rgba(255,255,255,0.3);">
                        <i class="bi bi-box-seam"></i> Xem đơn hàng ${orderDisplay} để xử lý ${isRefund ? 'hoàn tiền' : ''} &rarr;
                    </a>
                ` : ''}
            </div>
            <button type="button" title="Đóng" style="background:none; border:none; color:#ffffff; font-size:22px; cursor:pointer; padding:0 2px; line-height:1; opacity:0.8; transition:opacity 0.2s;">&times;</button>
        `;

        const closeBtn = toast.querySelector('button');
        closeBtn.onclick = function () {
            toast.remove();
        };

        container.appendChild(toast);
        playNotificationChime(isRefund);

        setTimeout(function () {
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(60px)';
            toast.style.transition = 'all 0.4s ease';
            setTimeout(function () { toast.remove(); }, 400);
        }, isRefund ? 12000 : 9000);
    }

    function ensureNotificationElements() {
        const btn = document.getElementById('notificationButton')
            || document.querySelector('.notification-button')
            || document.getElementById('btnNotificationCenter');
        if (!btn) return { btn: null, menu: null };

        let wrapper = btn.closest('.notification-wrapper');
        if (!wrapper && btn.parentElement) {
            wrapper = document.createElement('div');
            wrapper.className = 'notification-wrapper';
            btn.parentElement.insertBefore(wrapper, btn);
            wrapper.appendChild(btn);
        }

        let menu = document.getElementById('notificationMenu');
        if (!menu && wrapper) {
            menu = document.createElement('div');
            menu.className = 'notification-menu';
            menu.id = 'notificationMenu';
            wrapper.appendChild(menu);
        }
        return { btn, menu };
    }

    // Cập nhật giao diện menu thông báo trên Header Admin
    function updateNotificationUI(data) {
        const badge = document.querySelector('.notification-badge') || document.getElementById('adminNotificationBadge');
        const { menu } = ensureNotificationElements();

        if (badge) {
            if (data.unreadCount > 0) {
                badge.textContent = data.unreadCount > 99 ? '99+' : data.unreadCount;
                badge.style.display = 'flex';
                badge.style.animation = 'radarPulse 1.2s infinite';
            } else {
                badge.textContent = '0';
                badge.style.display = 'none';
            }
        }

        if (!menu) return;

        if (data.notifications && data.notifications.length > 0) {
            let html = `
                <div class="notification-title" style="display:flex; justify-content:space-between; align-items:center; padding:12px 16px; border-bottom:1px solid #e2e8f0;">
                    <h4 style="margin:0; font-size:14px; font-weight:700; color:#0f172a;">Thông báo (${data.unreadCount || 0} mới)</h4>
                    <a href="javascript:void(0)" onclick="window.markAllAdminNotificationsRead()" style="font-size:12px; color:#2563eb; text-decoration:none; font-weight:600;">Đã đọc tất cả</a>
                </div>
                <div style="max-height:380px; overflow-y:auto;">
            `;

            data.notifications.slice(0, 15).forEach(function (n) {
                const isUnread = !n.isRead;
                const rawCode = n.orderCode && n.orderCode !== 'SYSTEM' && n.orderCode !== 'CHAT'
                    ? String(n.orderCode).replace(/^#/, '')
                    : '';
                const orderDisplay = rawCode ? '#' + escapeHtml(rawCode) : '';
                const amountNum = n.amount ? Number(n.amount) : 0;
                const timeStr = n.timestamp ? new Date(n.timestamp).toLocaleTimeString('vi-VN', { hour: '2-digit', minute: '2-digit', second: '2-digit' }) : '';
                const isRefund = (n.type === 'refund');
                const isMessage = (n.type === 'message');

                const bgItem = isRefund 
                    ? (isUnread ? '#fef2f2' : '#ffffff') 
                    : (isMessage ? (isUnread ? '#eff6ff' : '#ffffff') : (isUnread ? '#f0fdf4' : '#ffffff'));

                const iconBg = isRefund 
                    ? (isUnread ? '#ef4444' : '#fca5a5') 
                    : (isMessage ? (isUnread ? '#2563eb' : '#bfdbfe') : (isUnread ? '#10b981' : '#e2e8f0'));

                const iconColor = isUnread ? '#ffffff' : (isRefund ? '#7f1d1d' : (isMessage ? '#1e40af' : '#64748b'));
                const iconClass = isRefund ? 'bi bi-arrow-counterclockwise' : (isMessage ? 'bi bi-chat-dots-fill' : 'bi bi-cash-stack');
                const notifIdAttr = escapeHtml(n.id || '');
                const titleText = orderDisplay ? ('Đơn hàng ' + orderDisplay) : escapeHtml(n.title || 'Thông báo');

                html += `
                    <div class="notification-item" data-notif-id="${notifIdAttr}" style="padding:12px 16px; border-bottom:1px solid #f1f5f9; background:${bgItem}; display:flex; gap:12px; align-items:flex-start; cursor:pointer;">
                        <div class="notification-icon" style="background:${iconBg}; color:${iconColor}; width:36px; height:36px; border-radius:50%; display:flex; align-items:center; justify-content:center; flex-shrink:0; font-size:16px;">
                            <i class="${iconClass}"></i>
                        </div>
                        <div class="notification-content" style="flex:1;">
                            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:2px; gap:6px;">
                                <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                                    ${isRefund ? `
                                        <span style="background:#fee2e2; color:#b91c1c; font-size:10px; font-weight:800; padding:2px 6px; border-radius:4px; border:1px solid #fecaca;">
                                            CẦN HOÀN TIỀN
                                        </span>
                                    ` : ''}
                                    <strong style="font-size:13px; color:#0f172a;">
                                        ${titleText}
                                    </strong>
                                </div>
                                <span style="font-size:11px; color:#94a3b8; white-space:nowrap;">${escapeHtml(timeStr)}</span>
                            </div>
                            ${amountNum > 0 ? `
                                <div style="font-size:15px; font-weight:800; color:${isRefund ? '#dc2626' : '#059669'}; margin:2px 0;">
                                    ${isRefund ? '-' : '+'}${formatVND(amountNum)}
                                </div>
                            ` : ''}
                            <span style="font-size:12px; color:#475569; display:block; line-height:1.4;">${escapeHtml(n.message || '')}</span>
                            ${rawCode ? `
                                <a href="${contextPath}/admin/orders?search=${encodeURIComponent(rawCode)}" 
                                   style="display:inline-block; margin-top:6px; font-size:11.5px; color:${isRefund ? '#dc2626' : '#2563eb'}; font-weight:700; text-decoration:none;">
                                   ${isRefund ? 'Xử lý chuyển lại tiền cho đơn ' + orderDisplay : 'Xem chi tiết đơn hàng ' + orderDisplay} &rarr;
                                </a>
                            ` : (isMessage ? `
                                <a href="${contextPath}/admin/messages"
                                   style="display:inline-block; margin-top:6px; font-size:11.5px; color:#2563eb; font-weight:700; text-decoration:none;">
                                   Mở hộp thư tin nhắn &rarr;
                                </a>
                            ` : '')}
                        </div>
                    </div>
                `;
            });

            html += `</div>`;
            menu.innerHTML = html;

            menu.querySelectorAll('.notification-item[data-notif-id]').forEach(function (el) {
                el.addEventListener('click', function () {
                    const id = el.getAttribute('data-notif-id');
                    if (id) {
                        window.markOneAdminNotificationRead(id);
                    }
                });
            });
        } else {
            menu.innerHTML = `
                <div class="notification-title" style="display:flex; justify-content:space-between; align-items:center; padding:12px 16px; border-bottom:1px solid #e2e8f0;">
                    <h4 style="margin:0; font-size:14px; font-weight:700; color:#0f172a;">Thông báo</h4>
                </div>
                <div style="padding:24px 16px; text-align:center; color:#64748b; font-size:13px;">
                    <i class="bi bi-bell-slash" style="font-size:22px; display:block; margin-bottom:6px; color:#94a3b8;"></i>
                    Chưa có thông báo mới
                </div>
            `;
        }
    }

    window.markOneAdminNotificationRead = function (id) {
        if (!id) return;
        fetch(contextPath + '/api/admin-notifications', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: 'action=mark-read&id=' + encodeURIComponent(id)
        })
        .then(function () { pollNotifications(); })
        .catch(function () {});
    };

    // Đánh dấu tất cả thông báo là đã đọc
    window.markAllAdminNotificationsRead = function () {
        fetch(contextPath + '/api/admin-notifications', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: 'action=mark-all-read'
        })
        .then(function (res) { return res.json(); })
        .then(function () {
            const badge = document.querySelector('.notification-badge');
            if (badge) badge.style.display = 'none';
            pollNotifications();
        })
        .catch(function () {});
    };

    // Toggle menu thông báo khi click chuông
    function setupNotificationToggle() {
        const { btn, menu } = ensureNotificationElements();
        if (!btn || !menu) return;

        function closeMenu() {
            menu.classList.remove('active', 'show');
            menu.style.display = 'none';
        }

        function openMenu() {
            menu.style.display = 'block';
            menu.classList.add('active', 'show');
        }

        btn.onclick = function (e) {
            e.preventDefault();
            e.stopPropagation();
            const isShowing = menu.classList.contains('active') || menu.classList.contains('show');
            if (isShowing) {
                closeMenu();
            } else {
                openMenu();
                pollNotifications();
            }
        };

        document.addEventListener('click', function (e) {
            if (!btn.contains(e.target) && !menu.contains(e.target)) {
                closeMenu();
            }
        });

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                closeMenu();
            }
        });
    }

    // Quét thông báo định kỳ
    function pollNotifications() {
        if (isPolling) return;
        isPolling = true;

        fetch(contextPath + '/api/admin-notifications')
            .then(function (res) { return res.json(); })
            .then(function (data) {
                isPolling = false;
                if (!data || !data.success) return;

                // Kiểm tra xem có thông báo mới kể từ lần trước không
                if (data.notifications && data.notifications.length > 0) {
                    const newItems = data.notifications.filter(n => n.timestamp > lastKnownTimestamp && !n.isRead);
                    if (newItems.length > 0) {
                        lastKnownTimestamp = Math.max(...newItems.map(n => n.timestamp));
                        // Hiển thị tối đa 2 toast cùng lúc
                        newItems.slice(0, 2).reverse().forEach(item => showNotificationToast(item));
                    }
                }

                updateNotificationUI(data);
            })
            .catch(function () {
                isPolling = false;
            });
    }

    // Thêm CSS hiệu ứng Toast vào trang
    const style = document.createElement('style');
    style.innerHTML = `
        @keyframes slideInToast {
            from { transform: translateX(110%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
    `;
    document.head.appendChild(style);

    // Khởi chạy khi DOM đã sẵn sàng
    document.addEventListener('DOMContentLoaded', function () {
        setupNotificationToggle();
        pollNotifications();
        // Quét thông báo mỗi 3 giây
        setInterval(pollNotifications, 3000);
    });
})();
