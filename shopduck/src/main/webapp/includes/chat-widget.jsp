<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- =====================================================
     SHOPDUCK CUSTOMER LIVE CHAT & FEEDBACK WIDGET
===================================================== -->
<style>
    /* FLOATING CHAT LAUNCHER BUTTON */
    .shopduck-chat-launcher {
        position: fixed;
        bottom: 25px;
        right: 25px;
        z-index: 99999;
        display: flex;
        align-items: center;
        gap: 10px;
        background: #14120f;
        color: #ffc93c;
        border: 2px solid #ffc93c;
        padding: 10px 18px;
        border-radius: 50px;
        cursor: pointer;
        box-shadow: 0 8px 25px rgba(20, 18, 15, 0.25);
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        user-select: none;
        font-family: inherit;
    }
    .shopduck-chat-launcher:hover {
        transform: translateY(-3px) scale(1.03);
        box-shadow: 0 12px 30px rgba(255, 201, 60, 0.35);
        background: #211d17;
    }
    .chat-launcher-icon {
        position: relative;
        font-size: 22px;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    .chat-launcher-label {
        font-size: 13.5px;
        font-weight: 700;
        letter-spacing: 0.2px;
    }
    .chat-unread-badge {
        position: absolute;
        top: -7px;
        right: -9px;
        background: #ef4444;
        color: #ffffff;
        font-size: 11px;
        font-weight: 800;
        width: 18px;
        height: 18px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        border: 2px solid #14120f;
        animation: pulseBadge 1.5s infinite;
    }
    @keyframes pulseBadge {
        0% { transform: scale(1); }
        50% { transform: scale(1.15); }
        100% { transform: scale(1); }
    }

    /* CHAT BOX WINDOW */
    .shopduck-chat-box {
        position: fixed;
        bottom: 85px;
        right: 25px;
        width: 380px;
        max-width: calc(100vw - 30px);
        height: 520px;
        max-height: calc(100vh - 110px);
        background: #ffffff;
        border-radius: 20px;
        box-shadow: 0 15px 45px rgba(0, 0, 0, 0.25);
        border: 1px solid #e8e1d0;
        z-index: 99999;
        display: flex;
        flex-direction: column;
        overflow: hidden;
        transform-origin: bottom right;
        transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
        opacity: 0;
        visibility: hidden;
        transform: scale(0.85) translateY(20px);
    }
    .shopduck-chat-box.open {
        opacity: 1;
        visibility: visible;
        transform: scale(1) translateY(0);
    }

    /* HEADER */
    .chat-box-header {
        background: linear-gradient(135deg, #14120f 0%, #211d17 100%);
        color: #f4ede0;
        padding: 14px 16px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        border-bottom: 2px solid #ffc93c;
    }
    .chat-box-brand {
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .chat-brand-avatar {
        width: 38px;
        height: 38px;
        border-radius: 50%;
        background: #ffc93c;
        color: #14120f;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 19px;
        font-weight: 800;
        box-shadow: 0 2px 8px rgba(255, 201, 60, 0.3);
    }
    .chat-brand-info h4 {
        margin: 0;
        font-size: 14.5px;
        font-weight: 700;
        color: #f4ede0;
    }
    .chat-online-status {
        display: flex;
        align-items: center;
        gap: 5px;
        font-size: 11.5px;
        color: #10b981;
        font-weight: 600;
        margin-top: 1px;
    }
    .status-dot {
        width: 8px;
        height: 8px;
        background: #10b981;
        border-radius: 50%;
        box-shadow: 0 0 6px #10b981;
    }
    .btn-close-chat {
        background: transparent;
        border: none;
        color: #a89d87;
        font-size: 20px;
        cursor: pointer;
        padding: 4px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 6px;
        transition: all 0.15s;
    }
    .btn-close-chat:hover {
        color: #ffffff;
        background: rgba(255, 255, 255, 0.1);
    }

    /* GUEST INFO STRIP */
    .chat-guest-strip {
        background: #fffbeb;
        padding: 8px 14px;
        border-bottom: 1px solid #fef3c7;
        font-size: 12px;
        color: #92400e;
        display: flex;
        align-items: center;
        justify-content: space-between;
    }
    .chat-guest-strip a {
        color: #d97706;
        font-weight: 700;
        text-decoration: underline;
        cursor: pointer;
    }

    /* MESSAGES CONTAINER */
    .chat-box-messages {
        flex: 1;
        overflow-y: auto;
        padding: 14px;
        background: #f8fafc;
        display: flex;
        flex-direction: column;
        gap: 10px;
    }
    .cust-msg-row {
        display: flex;
        flex-direction: column;
        max-width: 82%;
    }
    .cust-msg-row.mine {
        align-self: flex-end;
    }
    .cust-msg-row.theirs {
        align-self: flex-start;
    }
    .cust-msg-bubble {
        padding: 10px 14px;
        border-radius: 14px;
        font-size: 13px;
        line-height: 1.5;
        word-break: break-word;
    }
    .chat-product-link {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        background: #14120f;
        color: #ffc93c !important;
        text-decoration: none !important;
        padding: 6px 12px;
        border-radius: 8px;
        font-size: 12px;
        font-weight: 700;
        margin: 5px 0 2px 0;
        border: 1px solid #ffc93c;
        box-shadow: 0 2px 6px rgba(20, 18, 15, 0.15);
        transition: all 0.2s ease;
        cursor: pointer;
    }
    .chat-product-link:hover {
        background: #ffc93c;
        color: #14120f !important;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(255, 201, 60, 0.4);
    }
    .cust-msg-row.mine .cust-msg-bubble {
        background: #14120f;
        color: #fef08a;
        border-bottom-right-radius: 4px;
    }
    .cust-msg-row.theirs .cust-msg-bubble {
        background: #ffffff;
        color: #1e293b;
        border: 1px solid #e2e8f0;
        border-bottom-left-radius: 4px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.03);
    }
    .cust-msg-time {
        font-size: 10px;
        color: #94a3b8;
        margin-top: 2px;
        padding: 0 4px;
    }
    .cust-msg-row.mine .cust-msg-time {
        text-align: right;
    }
    .cust-msg-sender {
        font-size: 10px;
        font-weight: 700;
        color: #b45309;
        margin-bottom: 2px;
        padding: 0 4px;
        display: flex;
        align-items: center;
        gap: 4px;
    }
    .cust-msg-row.theirs.bot .cust-msg-bubble {
        background: #fffbeb;
        border: 1px solid #fde68a;
    }
    .cust-msg-row.theirs.admin .cust-msg-bubble {
        background: #eff6ff;
        border: 1px solid #bfdbfe;
    }
    .cust-typing-row {
        align-self: flex-start;
        display: flex;
        align-items: center;
        gap: 4px;
        background: #ffffff;
        border: 1px solid #e2e8f0;
        border-radius: 14px;
        padding: 10px 14px;
        font-size: 13px;
        color: #64748b;
    }
    .cust-typing-row .dot {
        width: 6px;
        height: 6px;
        border-radius: 50%;
        background: #f59e0b;
        animation: botTyping 1s infinite;
    }
    .cust-typing-row .dot:nth-child(2) { animation-delay: 0.15s; }
    .cust-typing-row .dot:nth-child(3) { animation-delay: 0.3s; }
    @keyframes botTyping {
        0%, 100% { opacity: 0.3; transform: translateY(0); }
        50% { opacity: 1; transform: translateY(-3px); }
    }

    /* QUICK SUGGESTIONS */
    .chat-quick-suggestions {
        padding: 6px 12px;
        background: #f8fafc;
        border-top: 1px solid #f1f5f9;
        display: flex;
        gap: 6px;
        overflow-x: auto;
        white-space: nowrap;
    }
    .suggestion-chip {
        font-size: 11px;
        background: #ffffff;
        border: 1px solid #e2e8f0;
        padding: 4px 9px;
        border-radius: 12px;
        color: #475569;
        cursor: pointer;
        transition: all 0.15s;
    }
    .suggestion-chip:hover {
        background: #fffbeb;
        border-color: #fde68a;
        color: #b45309;
    }

    /* FOOTER / INPUT */
    .chat-box-footer {
        padding: 10px 14px;
        background: #ffffff;
        border-top: 1px solid #f1f5f9;
    }
    .chat-input-flex {
        display: flex;
        align-items: center;
        gap: 8px;
    }
    .chat-input-text {
        flex: 1;
        height: 40px;
        padding: 0 14px;
        border-radius: 20px;
        border: 1px solid #cbd5e1;
        font-size: 13px;
        outline: none;
        box-sizing: border-box;
        transition: border-color 0.2s;
    }
    .chat-input-text:focus {
        border-color: #ffc93c;
    }
    .btn-chat-send {
        width: 38px;
        height: 38px;
        border-radius: 50%;
        background: #14120f;
        color: #ffc93c;
        border: none;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 15px;
        transition: all 0.15s;
        flex-shrink: 0;
    }
    .btn-chat-send:hover {
        background: #ffc93c;
        color: #14120f;
        transform: scale(1.06);
    }
    .btn-chat-attach {
        width: 36px;
        height: 36px;
        border-radius: 50%;
        background: #f1f5f9;
        color: #475569;
        border: 1px solid #cbd5e1;
        display: flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        font-size: 16px;
        flex-shrink: 0;
        transition: all 0.2s;
    }
    .btn-chat-attach:hover {
        background: #ffc93c;
        color: #14120f;
        border-color: #ffc93c;
        transform: scale(1.06);
    }

    /* GUEST INFO MODAL */
    .guest-info-card {
        padding: 16px;
        background: #ffffff;
        border-radius: 12px;
        margin: 10px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 4px 12px rgba(0,0,0,0.06);
    }
    .guest-info-card h5 {
        margin: 0 0 8px;
        font-size: 13.5px;
        font-weight: 700;
        color: #14120f;
    }
    .guest-info-card input {
        width: 100%;
        height: 34px;
        padding: 0 10px;
        border-radius: 6px;
        border: 1px solid #cbd5e1;
        font-size: 12.5px;
        margin-bottom: 8px;
        box-sizing: border-box;
        outline: none;
    }
    .guest-info-card button {
        width: 100%;
        height: 34px;
        background: #ffc93c;
        color: #14120f;
        font-weight: 700;
        border: none;
        border-radius: 6px;
        font-size: 12.5px;
        cursor: pointer;
    }

    /* TOAST NOTIFICATION KHI ADMIN GỬI THÔNG BÁO HOẶC HỦY ĐƠN */
    .chat-toast-notification {
        position: fixed;
        bottom: 82px;
        right: 25px;
        width: 360px;
        max-width: calc(100vw - 35px);
        background: #ffffff;
        border-radius: 14px;
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.22);
        border: 2px solid #ef4444;
        z-index: 99998;
        padding: 14px 16px;
        display: none;
        animation: slideInChatToast 0.35s cubic-bezier(0.16, 1, 0.3, 1);
        cursor: pointer;
    }
    @keyframes slideInChatToast {
        from { opacity: 0; transform: translateY(15px) scale(0.95); }
        to { opacity: 1; transform: translateY(0) scale(1); }
    }
</style>

<!-- TOAST THÔNG BÁO TỪ SHOPDUCK CHO KHÁCH HÀNG -->
<div id="chatToastNotification" class="chat-toast-notification" onclick="window.openCustomerChat()">
    <div style="display:flex; align-items:flex-start; justify-content:space-between; gap:10px;">
        <div style="display:flex; align-items:flex-start; gap:10px;">
            <div style="width:34px; height:34px; border-radius:50%; background:#fee2e2; color:#dc2626; display:flex; align-items:center; justify-content:center; font-size:17px; flex-shrink:0;">
                <i class="bi bi-bell-fill"></i>
            </div>
            <div>
                <div style="font-size:13.5px; font-weight:800; color:#991b1b; display:flex; align-items:center; gap:6px;">
                    Thông báo đơn hàng từ ShopDuck
                </div>
                <div id="chatToastMessage" style="font-size:12.5px; color:#374151; margin-top:4px; line-height:1.45; max-height:48px; overflow:hidden; text-overflow:ellipsis; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical;">
                </div>
            </div>
        </div>
        <button type="button" onclick="event.stopPropagation(); document.getElementById('chatToastNotification').style.display='none';" style="background:none; border:none; color:#9ca3af; font-size:16px; cursor:pointer; padding:0 2px;">
            <i class="bi bi-x-lg"></i>
        </button>
    </div>
    <div style="margin-top:10px; display:flex; justify-content:flex-end;">
        <span style="font-size:12px; font-weight:700; color:#dc2626; display:inline-flex; align-items:center; gap:4px;">
            Bấm để mở chat và phản hồi <i class="bi bi-arrow-right"></i>
        </span>
    </div>
</div>

<!-- LAUNCHER NỔI -->
<div class="shopduck-chat-launcher" id="chatLauncher" title="Nhắn tin với ShopDuck">
    <div class="chat-launcher-icon">
        <i class="bi bi-chat-dots-fill"></i>
        <span class="chat-unread-badge" id="chatUnreadBadge" style="display:none;">0</span>
    </div>
    <span class="chat-launcher-label">Hỗ trợ & Phản hồi</span>
</div>

<!-- KHUNG CHAT POPUP -->
<div class="shopduck-chat-box" id="chatBox">
    <!-- HEADER -->
    <div class="chat-box-header">
        <div class="chat-box-brand">
            <div class="chat-brand-avatar">
                <i class="bi bi-shop"></i>
            </div>
            <div class="chat-brand-info">
                <h4>Hỗ trợ ShopDuck</h4>
                <div class="chat-online-status">
                    <span class="status-dot"></span> <span id="botStatusText">Bot trực tuyến (Phản hồi ngay)</span>
                </div>
            </div>
        </div>
        <button type="button" class="btn-close-chat" id="btnCloseChat" title="Thu nhỏ">
            <i class="bi bi-x-lg"></i>
        </button>
    </div>

    <!-- STRIP THÔNG TIN KHÁCH -->
    <div class="chat-guest-strip" id="chatGuestStrip">
        <span id="chatUserGreeting">Chào bạn! Nhắn tin để Shop hỗ trợ ngay nhé.</span>
        <a id="btnChangeGuestInfo" style="display:none;">Đổi tên</a>
    </div>

    <!-- KHUNG ĐIỀN TÊN NẾU LÀ KHÁCH VÃNG LAI -->
    <div class="guest-info-card" id="guestInfoCard" style="display:none;">
        <h5>Thông tin liên hệ của bạn</h5>
        <input type="text" id="guestNameInput" placeholder="Tên của bạn (VD: Anh Tuấn, Chị Lan)..." required>
        <input type="text" id="guestPhoneInput" placeholder="Số điện thoại / Zalo để shop liên hệ lại (tùy chọn)">
        <button type="button" id="btnSaveGuestInfo">Bắt đầu trò chuyện</button>
    </div>

    <!-- DANH SÁCH TIN NHẮN -->
    <div class="chat-box-messages" id="chatMessages">
        <!-- Messages rendered here -->
    </div>

    <!-- GỢI Ý NHANH -->
    <div class="chat-quick-suggestions">
        <span class="suggestion-chip" data-text="Shop tư vấn giúp mình áo và đồ đi du lịch đẹp với ạ!">🌴 Đồ đi du lịch</span>
        <span class="suggestion-chip" data-text="Shop tìm giúp mình các mẫu áo thun nam với ạ!">🔍 Tìm áo thun</span>
        <span class="suggestion-chip" data-text="Tư vấn cho mình các mẫu áo sơ mi đẹp với!">👔 Tư vấn áo sơ mi</span>
        <span class="suggestion-chip" data-text="Shop gợi ý các mẫu quần và dép thời trang với!">👖 Quần & Dép</span>
        <span class="suggestion-chip" data-text="Tư vấn sản phẩm giá dưới 250k giúp mình!">💰 Đồ đẹp dưới 250k</span>
        <span class="suggestion-chip" data-text="Shop tư vấn giúp mình chọn size với ạ!">📏 Tư vấn chọn size</span>
        <span class="suggestion-chip" data-text="Kiểm tra giúp mình tình trạng đơn hàng với!">📦 Kiểm tra đơn hàng</span>
        <span class="suggestion-chip" data-text="Shop có mã giảm giá nào không ạ?">🏷️ Mã giảm giá</span>
        <span class="suggestion-chip" data-text="Cho mình gặp nhân viên shop với ạ!">👤 Gặp nhân viên</span>
    </div>

    <!-- PREVIEW ẢNH ĐÍNH KÈM (MÃ QR / HÌNH ẢNH) -->
    <div id="chatImagePreviewWrap" style="display:none; padding: 8px 12px; background: #f8fafc; border-top: 1px dashed #cbd5e1; align-items: center; gap: 10px;">
        <div style="position: relative; display: inline-block;">
            <img id="chatImagePreviewThumb" src="" style="width: 44px; height: 44px; object-fit: cover; border-radius: 6px; border: 1.5px solid #eab308; display: block;" />
            <button type="button" id="btnRemoveChatImage" style="position: absolute; top: -6px; right: -6px; width: 18px; height: 18px; border-radius: 50%; background: #ef4444; color: #fff; border: none; font-size: 11px; cursor: pointer; display: flex; align-items: center; justify-content: center; line-height: 1;" title="Xóa ảnh">&times;</button>
        </div>
        <div style="font-size: 12px; color: #334155; font-weight: 600;">
            <span style="color:#059669; display: flex; align-items: center; gap: 4px;"><i class="bi bi-check-circle-fill"></i> Đã chọn ảnh mã QR</span>
            <div style="font-size: 10.5px; color: #64748b; font-weight: normal;">Bấm nút gửi để chuyển cho Admin</div>
        </div>
    </div>

    <!-- INPUT CHAT -->
    <div class="chat-box-footer">
        <form id="chatForm" class="chat-input-flex" style="display: flex; align-items: center; gap: 6px;">
            <label for="chatFileInput" class="btn-chat-attach" title="Gửi ảnh mã QR / Chuyển khoản">
                <i class="bi bi-qr-code-scan"></i>
                <input type="file" id="chatFileInput" accept="image/*" style="display:none;">
            </label>
            <input type="text" id="chatInputText" class="chat-input-text" placeholder="Nhập tin nhắn hoặc gửi mã QR..." autocomplete="off">
            <button type="submit" class="btn-chat-send" id="btnChatSend" title="Gửi tin nhắn">
                <i class="bi bi-send-fill"></i>
            </button>
        </form>
    </div>
</div>

<script>
(function () {
    const contextPath = "${pageContext.request.contextPath}";

    const chatLauncher = document.getElementById("chatLauncher");
    const chatBox = document.getElementById("chatBox");
    const btnCloseChat = document.getElementById("btnCloseChat");
    const chatMessages = document.getElementById("chatMessages");
    const chatForm = document.getElementById("chatForm");
    const chatInputText = document.getElementById("chatInputText");
    const chatUnreadBadge = document.getElementById("chatUnreadBadge");
    const chatUserGreeting = document.getElementById("chatUserGreeting");
    const guestInfoCard = document.getElementById("guestInfoCard");
    const guestNameInput = document.getElementById("guestNameInput");
    const guestPhoneInput = document.getElementById("guestPhoneInput");
    const btnSaveGuestInfo = document.getElementById("btnSaveGuestInfo");
    const btnChangeGuestInfo = document.getElementById("btnChangeGuestInfo");

    // Dọn dẹp key cũ (nếu có từ phiên bản trước) để tránh xung đột
    try {
        localStorage.removeItem("shopduck_chat_conv_id");
        localStorage.removeItem("shopduck_chat_name");
        localStorage.removeItem("shopduck_chat_phone");
    } catch (e) {}

    let isReady = false;
    let clientConvId = "";
    let clientName = "";
    let clientPhone = "";
    let clientEmail = "";
    let isLoggedIn = false;
    let isOpen = false;
    let pollInterval = null;
    let lastMsgCount = 0;

    // Khởi tạo thông tin khách từ phiên đăng nhập hiện tại
    fetch(contextPath + "/customer-chat?action=init")
        .then(res => res.json())
        .then(data => {
            isReady = true;
            const newSessionKey = data.isLoggedIn ? ("cust_" + data.customerId) : "guest";
            const prevSessionKey = sessionStorage.getItem("shopduck_active_chat_user");

            // Nếu phát hiện đổi tài khoản hoặc đăng nhập / đăng xuất -> xóa giao diện tin nhắn cũ
            if (prevSessionKey !== newSessionKey) {
                sessionStorage.setItem("shopduck_active_chat_user", newSessionKey);
                chatMessages.innerHTML = "";
                lastMsgCount = 0;
                chatUnreadBadge.style.display = "none";
                chatUnreadBadge.textContent = "0";
            }

            if (data.isLoggedIn) {
                isLoggedIn = true;
                clientConvId = data.conversationId;
                clientName = data.customerName;
                clientEmail = data.customerEmail || "";
                clientPhone = data.customerPhone || "";
                if (chatUserGreeting) chatUserGreeting.textContent = "Xin chào, " + clientName + "!";
                if (btnChangeGuestInfo) btnChangeGuestInfo.style.display = "none";
                if (guestInfoCard) guestInfoCard.style.display = "none";
            } else {
                isLoggedIn = false;
                clientEmail = "";
                let guestConvId = localStorage.getItem("shopduck_guest_conv_id") || "";
                if (!guestConvId || !guestConvId.startsWith("conv_guest_")) {
                    guestConvId = "conv_guest_" + Math.random().toString(36).substring(2, 10) + Date.now().toString(36);
                    localStorage.setItem("shopduck_guest_conv_id", guestConvId);
                }
                clientConvId = guestConvId;
                clientName = localStorage.getItem("shopduck_guest_name") || "";
                clientPhone = localStorage.getItem("shopduck_guest_phone") || "";

                if (clientName) {
                    if (chatUserGreeting) chatUserGreeting.textContent = "Chào " + clientName + "! Shop sẵn sàng hỗ trợ bạn.";
                    if (btnChangeGuestInfo) btnChangeGuestInfo.style.display = "inline";
                } else {
                    if (chatUserGreeting) chatUserGreeting.textContent = "Chào bạn! Nhắn tin để Shop hỗ trợ ngay nhé.";
                    if (btnChangeGuestInfo) btnChangeGuestInfo.style.display = "none";
                }
            }

            // Kiểm tra tin nhắn ban đầu
            fetchMessages(false);

            if (isOpen) {
                fetchMessages(true);
                if (!isLoggedIn && !clientName) {
                    guestInfoCard.style.display = "block";
                }
            }
        })
        .catch(err => {
            console.error("Chat init error:", err);
            isReady = true;
        });

    // Đóng / mở khung chat
    function toggleChat() {
        isOpen = !isOpen;
        if (isOpen) {
            chatBox.classList.add("open");
            chatUnreadBadge.style.display = "none";

            if (!isReady) {
                chatMessages.innerHTML = `
                    <div style="text-align: center; color: #94a3b8; font-size: 12.5px; padding: 40px 10px;">
                        <span class="spinner-border spinner-border-sm text-warning me-2" role="status"></span> Đang kết nối hỗ trợ...
                    </div>
                `;
            } else {
                fetchMessages(true);
            }

            // Kiểm tra nếu là khách vãng lai và chưa có tên
            if (isReady && !isLoggedIn && !clientName) {
                guestInfoCard.style.display = "block";
            } else {
                guestInfoCard.style.display = "none";
                setTimeout(() => chatInputText.focus(), 150);
            }

            // Đóng toast notification nếu đang mở
            const toast = document.getElementById("chatToastNotification");
            if (toast) toast.style.display = "none";

            // Bắt đầu poll mỗi 3.5s
            if (pollInterval) clearInterval(pollInterval);
            pollInterval = setInterval(() => fetchMessages(false), 3500);
        } else {
            chatBox.classList.remove("open");
            if (pollInterval) clearInterval(pollInterval);
            // Khi đóng, poll chậm hơn (mỗi 12s) để hiện badge nếu admin trả lời
            pollInterval = setInterval(() => fetchMessages(false), 12000);
        }
    }

    if (chatLauncher) chatLauncher.addEventListener("click", toggleChat);
    if (btnCloseChat) btnCloseChat.addEventListener("click", toggleChat);

    // Xuất hàm điều khiển chat ra toàn cục (window) để các trang (như /contact) có thể gọi trực tiếp
    window.openCustomerChat = function (initialText) {
        const toast = document.getElementById("chatToastNotification");
        if (toast) toast.style.display = "none";

        if (!isOpen) {
            toggleChat();
        }
        if (chatInputText) {
            if (initialText) {
                chatInputText.value = initialText;
            }
            setTimeout(() => {
                try { chatInputText.focus(); } catch(e){}
            }, 250);
        }
        if (chatBox) {
            chatBox.style.boxShadow = "0 0 0 4px rgba(245, 158, 11, 0.45), 0 20px 50px rgba(0,0,0,0.3)";
            setTimeout(() => {
                if (chatBox) chatBox.style.boxShadow = "";
            }, 1400);
        }
    };

    window.closeCustomerChat = function () {
        if (isOpen) {
            toggleChat();
        }
    };

    window.toggleCustomerChat = toggleChat;

    // Lưu thông tin khách vãng lai
    if (btnSaveGuestInfo) {
        btnSaveGuestInfo.addEventListener("click", function () {
            const name = guestNameInput.value.trim();
            if (!name) {
                alert("Vui lòng nhập tên của bạn!");
                return;
            }
            clientName = name;
            clientPhone = guestPhoneInput.value.trim();
            localStorage.setItem("shopduck_guest_name", clientName);
            localStorage.setItem("shopduck_guest_phone", clientPhone);

            guestInfoCard.style.display = "none";
            if (chatUserGreeting) chatUserGreeting.textContent = "Chào " + clientName + "! Shop sẵn sàng hỗ trợ bạn.";
            if (btnChangeGuestInfo) btnChangeGuestInfo.style.display = "inline";
            chatInputText.focus();
        });
    }

    if (btnChangeGuestInfo) {
        btnChangeGuestInfo.addEventListener("click", function () {
            guestInfoCard.style.display = guestInfoCard.style.display === "none" ? "block" : "none";
            guestNameInput.value = clientName || "";
            guestPhoneInput.value = clientPhone || "";
        });
    }

    // Tải tin nhắn
    function fetchMessages(shouldScroll) {
        if (!clientConvId) return;
        const currentReqConvId = clientConvId;

        fetch(contextPath + "/customer-chat?action=get&conversationId=" + encodeURIComponent(currentReqConvId))
            .then(res => res.json())
            .then(messages => {
                // Đảm bảo không render nhầm nếu tài khoản đã đổi trong lúc request đang gửi
                if (currentReqConvId !== clientConvId) return;
                if (!Array.isArray(messages)) return;

                // Nếu có tin nhắn mới từ admin -> hiện badge và toast thông báo nếu khung chat đang đóng
                const unreadAdminList = messages.filter(m => m.senderType === 'admin' && m.status === 'unread');
                if (unreadAdminList.length > 0) {
                    chatUnreadBadge.textContent = unreadAdminList.length;
                    chatUnreadBadge.style.display = "flex";

                    if (!isOpen && messages.length > lastMsgCount) {
                        const lastAdminMsg = unreadAdminList[unreadAdminList.length - 1];
                        const toast = document.getElementById("chatToastNotification");
                        const toastMsg = document.getElementById("chatToastMessage");
                        if (toast && toastMsg) {
                            let preview = lastAdminMsg.message || "";
                            preview = preview.replace(/\r?\n/g, " ");
                            toastMsg.textContent = preview;
                            toast.style.display = "block";
                        }
                    }
                } else if (isOpen) {
                    chatUnreadBadge.style.display = "none";
                }
                lastMsgCount = messages.length;

                if (!isOpen && !shouldScroll) return;

                if (messages.length === 0) {
                    chatMessages.innerHTML = `
                        <div style="text-align: center; color: #94a3b8; font-size: 12.5px; padding: 30px 10px;">
                            <i class="bi bi-chat-heart" style="font-size: 32px; color: #ffc93c; display: block; margin-bottom: 6px;"></i>
                            Chào bạn! Hãy đặt câu hỏi hoặc gửi phản hồi cho ShopDuck tại đây nhé!
                        </div>
                    `;
                    return;
                }

                let html = "";
                messages.forEach(m => {
                    const isMine = m.senderType === "customer";
                    const cls = isMine ? 'mine' : ('theirs ' + (m.senderType === 'bot' ? 'bot' : (m.senderType === 'admin' ? 'admin' : '')));
                    const label = isMine ? '' : (m.senderType === 'bot'
                        ? '<span class="cust-msg-sender"><i class="bi bi-robot"></i> ShopDuck Bot</span>'
                        : (m.senderType === 'admin' ? '<span class="cust-msg-sender" style="color:#1d4ed8;"><i class="bi bi-person-badge"></i> Nhân viên Shop</span>' : ''));
                    html += `
                        <div class="cust-msg-row \${cls}">
                            \${label}
                            <div class="cust-msg-bubble">\${renderMessageBubble(m)}</div>
                            <span class="cust-msg-time">\${m.shortTime || ''}</span>
                        </div>
                    `;
                });
                // Cap nhat trang thai bot/admin dang ho tro: chi hien admin khi admin vua tra loi gan day
                const botStatus = document.getElementById("botStatusText");
                if (botStatus) {
                    const adminTimes = messages.filter(m => m.senderType === 'admin').map(m => m.time || m.shortTime || '');
                    const lastAdmin = [...messages].reverse().find(m => m.senderType === 'admin');
                    if (lastAdmin && messages[messages.length - 1] && messages[messages.length - 1].senderType === 'admin') botStatus.textContent = "Nhân viên đang hỗ trợ bạn";
                    else botStatus.textContent = "Bot trực tuyến (Phản hồi ngay)";
                }

                chatMessages.innerHTML = html;
                if (shouldScroll) {
                    chatMessages.scrollTop = chatMessages.scrollHeight;
                }
            })
            .catch(err => console.error("Lỗi tải tin nhắn:", err));
    }

    // Gửi tin nhắn & upload ảnh QR
    let selectedChatFile = null;
    const chatFileInput = document.getElementById("chatFileInput");
    const chatImagePreviewWrap = document.getElementById("chatImagePreviewWrap");
    const chatImagePreviewThumb = document.getElementById("chatImagePreviewThumb");
    const btnRemoveChatImage = document.getElementById("btnRemoveChatImage");

    if (chatFileInput) {
        chatFileInput.addEventListener("change", function () {
            if (this.files && this.files[0]) {
                const file = this.files[0];
                if (!file.type.startsWith("image/")) {
                    alert("Vui lòng chọn tệp hình ảnh (JPG, PNG, WEBP)!");
                    return;
                }
                selectedChatFile = file;
                const reader = new FileReader();
                reader.onload = function (e) {
                    if (chatImagePreviewThumb) chatImagePreviewThumb.src = e.target.result;
                    if (chatImagePreviewWrap) chatImagePreviewWrap.style.display = "flex";
                };
                reader.readAsDataURL(file);
            }
        });
    }

    if (btnRemoveChatImage) {
        btnRemoveChatImage.addEventListener("click", function () {
            selectedChatFile = null;
            if (chatFileInput) chatFileInput.value = "";
            if (chatImagePreviewWrap) chatImagePreviewWrap.style.display = "none";
            if (chatImagePreviewThumb) chatImagePreviewThumb.src = "";
        });
    }

    // Cho phép dán ảnh trực tiếp (Ctrl+V) vào ô chat
    if (chatInputText) {
        chatInputText.addEventListener("paste", function (e) {
            const items = (e.clipboardData || e.originalEvent.clipboardData).items;
            for (let index in items) {
                const item = items[index];
                if (item.kind === 'file' && item.type.startsWith("image/")) {
                    const blob = item.getAsFile();
                    selectedChatFile = blob;
                    const reader = new FileReader();
                    reader.onload = function (event) {
                        if (chatImagePreviewThumb) chatImagePreviewThumb.src = event.target.result;
                        if (chatImagePreviewWrap) chatImagePreviewWrap.style.display = "flex";
                    };
                    reader.readAsDataURL(blob);
                    break;
                }
            }
        });
    }

    if (chatForm) {
        chatForm.addEventListener("submit", function (e) {
            e.preventDefault();
            const text = chatInputText.value.trim();
            if (!text && !selectedChatFile) return;

            if (!isLoggedIn && !clientName) {
                guestInfoCard.style.display = "block";
                guestNameInput.focus();
                return;
            }

            const currentFileToSend = selectedChatFile;
            selectedChatFile = null;
            if (chatFileInput) chatFileInput.value = "";
            if (chatImagePreviewWrap) chatImagePreviewWrap.style.display = "none";
            if (chatImagePreviewThumb) chatImagePreviewThumb.src = "";
            chatInputText.value = "";

            // Hien ngay tin nhan cua minh + hieu ung bot dang go
            let previewText = text;
            if (currentFileToSend && !previewText) {
                previewText = "[Ảnh mã QR hoàn tiền]";
            }
            const myHtml = `
                <div class="cust-msg-row mine">
                    <div class="cust-msg-bubble">\${escapeHtml(previewText).replace(/\n/g, '<br>')}</div>
                    <span class="cust-msg-time">vừa xong</span>
                </div>
                <div class="cust-typing-row" id="botTypingRow">
                    <span class="dot"></span><span class="dot"></span><span class="dot"></span>
                    <span style="margin-left:4px;">ShopDuck Bot đang kiểm tra & phản hồi...</span>
                </div>`;
            chatMessages.insertAdjacentHTML("beforeend", myHtml);
            chatMessages.scrollTop = chatMessages.scrollHeight;

            let fetchPromise;
            if (currentFileToSend) {
                const formData = new FormData();
                formData.append("action", "send");
                formData.append("conversationId", clientConvId);
                formData.append("customerName", clientName || "Khách hàng");
                formData.append("customerPhone", clientPhone || "");
                formData.append("customerEmail", clientEmail || "");
                formData.append("message", text);
                formData.append("image", currentFileToSend);
                fetchPromise = fetch(contextPath + "/customer-chat", {
                    method: "POST",
                    body: formData
                });
            } else {
                const params = new URLSearchParams();
                params.append("action", "send");
                params.append("conversationId", clientConvId);
                params.append("customerName", clientName || "Khách hàng");
                params.append("customerPhone", clientPhone || "");
                params.append("customerEmail", clientEmail || "");
                params.append("message", text);
                fetchPromise = fetch(contextPath + "/customer-chat", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
                    body: params.toString()
                });
            }

            fetchPromise
            .then(res => res.json())
            .then(data => {
                const typing = document.getElementById("botTypingRow");
                if (typing) typing.remove();
                if (data.success) {
                    if (data.conversationId) {
                        clientConvId = data.conversationId;
                    }
                    fetchMessages(true);
                } else {
                    alert(data.message || "Lỗi gửi tin nhắn!");
                }
            })
            .catch(err => {
                const typing = document.getElementById("botTypingRow");
                if (typing) typing.remove();
                console.error("Lỗi gửi:", err);
            });
        });
    }

    // Gợi ý nhanh -> dien vao input VA TU DONG GUI nhu chatbot that
    document.querySelectorAll(".suggestion-chip").forEach(chip => {
        chip.addEventListener("click", function () {
            const q = this.getAttribute("data-text");
            if (!q) return;
            if (!isLoggedIn && !clientName) {
                guestInfoCard.style.display = "block";
                chatInputText.value = q;
                guestNameInput.focus();
                return;
            }
            chatInputText.value = q;
            // fake submit de chay luong gui + typing giong bot that
            if (chatForm.requestSubmit) chatForm.requestSubmit();
            else chatForm.dispatchEvent(new Event("submit", { cancelable: true }));
        });
    });

    function escapeHtml(text) {
        if (!text) return "";
        return text.replace(/&/g, "&amp;")
                   .replace(/</g, "&lt;")
                   .replace(/>/g, "&gt;")
                   .replace(/"/g, "&quot;")
                   .replace(/'/g, "&#039;");
    }

    function renderMessageBubble(m) {
        if (!m || !m.message) return "";
        let text = m.message;
        let safe = escapeHtml(text);

        // Chuyen doi in dam: *text* hoac **text**
        safe = safe.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
        safe = safe.replace(/\*([^*]+)\*/g, "<strong>$1</strong>");

        // Chuyen doi markdown hinh anh: ![alt](url)
        safe = safe.replace(/!\[([^\]]*)\]\(([^)]+)\)/g, function (match, alt, url) {
            let targetUrl = url.trim();
            if (!targetUrl.startsWith("http://") && !targetUrl.startsWith("https://") && !targetUrl.startsWith("data:")) {
                if (!targetUrl.startsWith("/")) targetUrl = "/" + targetUrl;
                if (!targetUrl.startsWith(contextPath)) targetUrl = contextPath + targetUrl;
            }
            return '<div style="margin: 6px 0;">'
                + '<a href="' + targetUrl + '" target="_blank" title="Bấm để xem ảnh lớn">'
                + '<img src="' + targetUrl + '" alt="' + alt + '" style="max-width: 200px; max-height: 220px; border-radius: 8px; border: 1px solid #e2e8f0; display: block; box-shadow: 0 2px 8px rgba(0,0,0,0.08); background:#fff; cursor:pointer;" />'
                + '</a>'
                + '<span style="font-size:10.5px; color:#64748b; display:inline-flex; align-items:center; gap:3px; margin-top:3px;"><i class="bi bi-zoom-in"></i> ' + (alt || 'Xem ảnh') + '</span>'
                + '</div>';
        });

        // Chuyen doi markdown links sang nut bam xem san pham
        safe = safe.replace(/\[([^\]]+)\]\(([^)]+)\)/g, function (match, title, url) {
            let targetUrl = url.trim();
            if (!targetUrl.startsWith("http://") && !targetUrl.startsWith("https://")) {
                if (!targetUrl.startsWith("/")) {
                    targetUrl = "/" + targetUrl;
                }
                targetUrl = contextPath + targetUrl;
            }
            return '<a href="' + targetUrl + '" class="chat-product-link" target="_blank">'
                + '<i class="bi bi-bag-check-fill"></i> ' + title + ' <i class="bi bi-box-arrow-up-right"></i>'
                + '</a>';
        });

        // Xuong dong
        safe = safe.replace(/\r\n/g, "<br>").replace(/\n/g, "<br>");
        return safe;
    }
})();
</script>
