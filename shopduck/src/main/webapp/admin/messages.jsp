<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="vi">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Tin nhắn & Phản hồi khách hàng - ShopDuck Admin</title>

            <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">
            <link rel="stylesheet"
                href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
            <link rel="preconnect" href="https://fonts.googleapis.com">
            <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
            <link
                href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
                rel="stylesheet">

            <style>
                body {
                    font-family: 'Plus Jakarta Sans', sans-serif;
                    background-color: #f8fafc;
                    color: #0f172a;
                }

                /* Sidebar Badge */
                .badge-menu-unread {
                    background: #ef4444;
                    color: #ffffff;
                    font-size: 11px;
                    font-weight: 700;
                    padding: 2px 7px;
                    border-radius: 20px;
                    margin-left: auto;
                }

                /* Chat Layout */
                .chat-desk-container {
                    display: grid;
                    grid-template-columns: 360px 1fr;
                    gap: 20px;
                    height: calc(100vh - 200px);
                    min-height: 600px;
                    margin-top: 15px;
                }

                @media (max-width: 1024px) {
                    .chat-desk-container {
                        grid-template-columns: 1fr;
                        height: auto;
                    }
                }

                /* CỘT TRÁI: DANH SÁCH CUỘC TRÒ CHUYỆN */
                .conversations-card {
                    background: #ffffff;
                    border-radius: 16px;
                    border: 1px solid #e2e8f0;
                    box-shadow: 0 4px 16px rgba(15, 23, 42, 0.04);
                    display: flex;
                    flex-direction: column;
                    overflow: hidden;
                }

                .conversations-header {
                    padding: 16px 18px;
                    border-bottom: 1px solid #f1f5f9;
                }

                .conversations-title-row {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    margin-bottom: 12px;
                }

                .conversations-title-row h3 {
                    font-size: 17px;
                    font-weight: 700;
                    margin: 0;
                    display: flex;
                    align-items: center;
                    gap: 8px;
                }

                .conversations-title-row h3 i {
                    color: #ffc93c;
                }

                .conv-search-box {
                    position: relative;
                }

                .conv-search-box input {
                    width: 100%;
                    height: 38px;
                    padding: 0 12px 0 34px;
                    border-radius: 8px;
                    border: 1px solid #cbd5e1;
                    font-size: 13px;
                    outline: none;
                    box-sizing: border-box;
                    background: #f8fafc;
                    transition: all 0.2s;
                }

                .conv-search-box input:focus {
                    border-color: #ffc93c;
                    background: #ffffff;
                    box-shadow: 0 0 0 3px rgba(255, 201, 60, 0.2);
                }

                .conv-search-box i {
                    position: absolute;
                    left: 11px;
                    top: 50%;
                    transform: translateY(-50%);
                    color: #94a3b8;
                    font-size: 14px;
                }

                .conv-tabs-bar {
                    display: flex;
                    gap: 6px;
                    padding: 8px 18px;
                    background: #f8fafc;
                    border-bottom: 1px solid #f1f5f9;
                }

                .conv-tab-btn {
                    border: none;
                    background: transparent;
                    font-size: 12.5px;
                    font-weight: 600;
                    color: #64748b;
                    padding: 5px 10px;
                    border-radius: 6px;
                    cursor: pointer;
                    transition: all 0.15s;
                }

                .conv-tab-btn.active {
                    background: #0f172a;
                    color: #ffffff;
                }

                .conversations-list {
                    flex: 1;
                    overflow-y: auto;
                    padding: 8px;
                    display: flex;
                    flex-direction: column;
                    gap: 6px;
                }

                .conv-item {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                    padding: 12px 14px;
                    border-radius: 12px;
                    cursor: pointer;
                    transition: all 0.15s;
                    border: 1px solid transparent;
                    position: relative;
                }

                .conv-item:hover {
                    background: #f8fafc;
                    border-color: #e2e8f0;
                }

                .conv-item.active {
                    background: #fffbeb;
                    border-color: #fde68a;
                }

                .conv-avatar {
                    width: 44px;
                    height: 44px;
                    border-radius: 50%;
                    background: linear-gradient(135deg, #f59e0b, #d97706);
                    color: #ffffff;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-weight: 700;
                    font-size: 16px;
                    flex-shrink: 0;
                    box-shadow: 0 2px 6px rgba(245, 158, 11, 0.3);
                }

                .conv-item-body {
                    flex: 1;
                    min-width: 0;
                }

                .conv-item-top {
                    display: flex;
                    justify-content: space-between;
                    align-items: baseline;
                    margin-bottom: 4px;
                }

                .conv-item-name {
                    font-size: 13.5px;
                    font-weight: 700;
                    color: #0f172a;
                    white-space: nowrap;
                    overflow: hidden;
                    text-overflow: ellipsis;
                }

                .conv-item-time {
                    font-size: 11px;
                    color: #94a3b8;
                    flex-shrink: 0;
                }

                .conv-item-snippet {
                    font-size: 12.5px;
                    color: #64748b;
                    white-space: nowrap;
                    overflow: hidden;
                    text-overflow: ellipsis;
                    line-height: 1.3;
                }

                .conv-item.unread .conv-item-name {
                    color: #0f172a;
                }

                .conv-item.unread .conv-item-snippet {
                    font-weight: 700;
                    color: #0f172a;
                }

                .conv-badge-unread {
                    background: #ef4444;
                    color: #ffffff;
                    font-size: 11px;
                    font-weight: 700;
                    padding: 2px 7px;
                    border-radius: 20px;
                    position: absolute;
                    right: 12px;
                    bottom: 12px;
                }

                /* CỘT PHẢI: KHUNG TRÒ CHUYỆN / TRẢ LỜI */
                .chat-view-card {
                    background: #ffffff;
                    border-radius: 16px;
                    border: 1px solid #e2e8f0;
                    box-shadow: 0 4px 16px rgba(15, 23, 42, 0.04);
                    display: flex;
                    flex-direction: column;
                    overflow: hidden;
                }

                .chat-empty-state {
                    flex: 1;
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    justify-content: center;
                    color: #94a3b8;
                    padding: 40px;
                    text-align: center;
                }

                .chat-empty-state i {
                    font-size: 56px;
                    color: #cbd5e1;
                    margin-bottom: 12px;
                }

                .chat-empty-state h4 {
                    font-size: 17px;
                    font-weight: 700;
                    color: #334155;
                    margin: 0 0 6px;
                }

                /* Header Chat */
                .chat-view-header {
                    padding: 14px 20px;
                    border-bottom: 1px solid #f1f5f9;
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    background: #ffffff;
                }

                .chat-header-user {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                }

                .chat-header-info h4 {
                    margin: 0;
                    font-size: 15px;
                    font-weight: 700;
                    color: #0f172a;
                }

                .chat-header-info p {
                    margin: 2px 0 0;
                    font-size: 12px;
                    color: #64748b;
                    display: flex;
                    align-items: center;
                    gap: 8px;
                }

                .chat-header-info p span.tag {
                    background: #e2e8f0;
                    color: #334155;
                    padding: 1px 6px;
                    border-radius: 4px;
                    font-size: 10.5px;
                    font-weight: 600;
                }

                .chat-header-actions {
                    display: flex;
                    align-items: center;
                    gap: 8px;
                }

                .btn-chat-act {
                    border: 1px solid #e2e8f0;
                    background: #f8fafc;
                    color: #475569;
                    height: 34px;
                    padding: 0 12px;
                    border-radius: 8px;
                    font-size: 12.5px;
                    font-weight: 600;
                    cursor: pointer;
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    transition: all 0.15s;
                }

                .btn-chat-act:hover {
                    background: #e2e8f0;
                    color: #0f172a;
                }

                .btn-chat-act.delete:hover {
                    background: #fee2e2;
                    color: #dc2626;
                    border-color: #fca5a5;
                }

                /* Body Chat Messages */
                .chat-view-messages {
                    flex: 1;
                    overflow-y: auto;
                    padding: 20px;
                    background: #f8fafc;
                    display: flex;
                    flex-direction: column;
                    gap: 14px;
                }

                .msg-bubble-wrap {
                    display: flex;
                    flex-direction: column;
                    max-width: 75%;
                }

                .msg-bubble-wrap.customer {
                    align-self: flex-start;
                }

                .msg-bubble-wrap.admin {
                    align-self: flex-end;
                }

                .msg-sender-name {
                    font-size: 11px;
                    font-weight: 600;
                    color: #94a3b8;
                    margin-bottom: 3px;
                    padding: 0 6px;
                }

                .msg-bubble-wrap.admin .msg-sender-name {
                    text-align: right;
                    color: #d97706;
                }

                .msg-bubble {
                    padding: 12px 16px;
                    border-radius: 16px;
                    font-size: 13.5px;
                    line-height: 1.5;
                    word-break: break-word;
                    box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
                    position: relative;
                }

                .msg-bubble-wrap.customer .msg-bubble {
                    background: #ffffff;
                    color: #1e293b;
                    border: 1px solid #e2e8f0;
                    border-top-left-radius: 4px;
                }

                .msg-bubble-wrap.bot {
                    align-self: flex-start;
                }
                .msg-bubble-wrap.bot .msg-bubble {
                    background: #fffbeb;
                    border: 1px solid #fde68a;
                    color: #78350f;
                    border-top-left-radius: 4px;
                }
                .msg-bubble-wrap.bot .msg-sender-name {
                    color: #b45309;
                }

                .msg-bubble-wrap.admin .msg-bubble {
                    background: #14120f;
                    color: #fef08a;
                    border-top-right-radius: 4px;
                }

                .msg-time {
                    font-size: 10px;
                    color: #94a3b8;
                    margin-top: 3px;
                    padding: 0 6px;
                }

                .msg-bubble-wrap.admin .msg-time {
                    text-align: right;
                }

                /* Footer Chat Input */
                .chat-view-footer {
                    padding: 14px 20px;
                    background: #ffffff;
                    border-top: 1px solid #f1f5f9;
                }

                .quick-replies-row {
                    display: flex;
                    align-items: center;
                    gap: 6px;
                    margin-bottom: 10px;
                    overflow-x: auto;
                    padding-bottom: 4px;
                }

                .quick-reply-pill {
                    background: #f8fafc;
                    border: 1px solid #e2e8f0;
                    color: #475569;
                    font-size: 11.5px;
                    font-weight: 600;
                    padding: 4px 10px;
                    border-radius: 20px;
                    cursor: pointer;
                    white-space: nowrap;
                    transition: all 0.15s;
                }

                .quick-reply-pill:hover {
                    background: #fffbeb;
                    border-color: #fde68a;
                    color: #d97706;
                }

                .chat-input-row {
                    display: flex;
                    align-items: flex-end;
                    gap: 10px;
                }

                .chat-textarea {
                    flex: 1;
                    min-height: 44px;
                    max-height: 120px;
                    padding: 10px 14px;
                    border-radius: 10px;
                    border: 1px solid #cbd5e1;
                    font-size: 13.5px;
                    outline: none;
                    resize: none;
                    font-family: inherit;
                    box-sizing: border-box;
                    transition: all 0.2s;
                }

                .chat-textarea:focus {
                    border-color: #ffc93c;
                    box-shadow: 0 0 0 3px rgba(255, 201, 60, 0.25);
                }

                .btn-send-reply {
                    height: 44px;
                    padding: 0 20px;
                    border-radius: 10px;
                    background: #14120f;
                    color: #ffc93c;
                    font-size: 13.5px;
                    font-weight: 700;
                    border: none;
                    cursor: pointer;
                    display: inline-flex;
                    align-items: center;
                    gap: 8px;
                    transition: all 0.2s;
                    flex-shrink: 0;
                }

                .btn-send-reply:hover {
                    background: #26221c;
                    transform: translateY(-1px);
                }

                .btn-send-reply:disabled {
                    opacity: 0.6;
                    cursor: not-allowed;
                    transform: none;
                }
            </style>
        </head>

        <body data-context-path="${pageContext.request.contextPath}">

            <div class="admin-wrapper">

                <!-- ================= SIDEBAR (RBAC) ================= -->
                <jsp:include page="/admin/includes/sidebar.jsp">
                    <jsp:param name="active" value="messages"/>
                </jsp:include>

                <!-- ================= MAIN CONTENT ================= -->
                <main class="admin-main">
                    <header class="admin-header">
                        <div class="header-left">
                            <button class="sidebar-toggle" id="sidebarToggle" type="button">
                                <i class="bi bi-list"></i>
                            </button>
                            <div class="admin-search">
                                <i class="bi bi-search"></i>
                                <input type="text" placeholder="Tìm kiếm...">
                            </div>
                        </div>

                        <div class="header-right">
                            <div class="admin-profile">
                                <div class="admin-avatar">
                                    <%= session.getAttribute("adminFullName") != null ? session.getAttribute("adminFullName").toString().substring(0, 1).toUpperCase() : "A" %>
                                </div>
                                <div class="admin-info">
                                    <strong><%= session.getAttribute("adminFullName") != null ? session.getAttribute("adminFullName") : "Admin" %></strong>
                                    <span><%= session.getAttribute("adminRoleTitle") != null ? session.getAttribute("adminRoleTitle") : "Quản trị viên" %></span>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn" title="Đăng xuất khỏi hệ thống">
                                <i class="bi bi-box-arrow-right"></i>
                                <span>Đăng xuất</span>
                            </a>
                        </div>
                    </header>

                    <div class="admin-content" style="padding-bottom: 20px;">
                        <div class="page-header" style="margin-bottom: 15px;">
                            <div>
                                <p class="page-subtitle">SHOPDUCK ADMIN</p>
                                <h1>Tin nhắn & Phản hồi khách hàng</h1>
                                <span>Hộp thư tư vấn trực tuyến và phản hồi thắc mắc, góp ý từ khách hàng</span>
                            </div>
                        </div>

                        <!-- STATS CARDS -->
                        <div class="product-statistics" style="margin-bottom: 15px;">
                            <div class="product-stat-card">
                                <div class="product-stat-icon blue">
                                    <i class="bi bi-chat-square-dots"></i>
                                </div>
                                <div class="product-stat-info">
                                    <span>Tổng cuộc trò chuyện</span>
                                    <h3 id="statTotalConvs">${conversations != null ? conversations.size() : 0}</h3>
                                </div>
                            </div>

                            <div class="product-stat-card">
                                <div class="product-stat-icon red">
                                    <i class="bi bi-envelope-exclamation"></i>
                                </div>
                                <div class="product-stat-info">
                                    <span>Chưa đọc</span>
                                    <h3 id="statTotalUnread" style="color:#ef4444;">${totalUnread != null ? totalUnread
                                        : 0}</h3>
                                </div>
                            </div>

                            <div class="product-stat-card">
                                <div class="product-stat-icon green">
                                    <i class="bi bi-check-circle"></i>
                                </div>
                                <div class="product-stat-info">
                                    <span>Hỗ trợ trực tuyến</span>
                                    <h3 style="color:#10b981;">Đang hoạt động</h3>
                                </div>
                            </div>
                        </div>

                        <!-- CHAT DESK CONTAINER -->
                        <div class="chat-desk-container">

                            <!-- CỘT TRÁI: DANH SÁCH HỘI THOẠI -->
                            <div class="conversations-card">
                                <div class="conversations-header">
                                    <div class="conversations-title-row">
                                        <h3><i class="bi bi-chat-quote-fill"></i> Cuộc trò chuyện</h3>
                                        <button type="button" class="btn-chat-act" id="btnRefreshList"
                                            title="Tải lại danh sách">
                                            <i class="bi bi-arrow-clockwise"></i>
                                        </button>
                                    </div>

                                    <div class="conv-search-box">
                                        <i class="bi bi-search"></i>
                                        <input type="text" id="convSearchInput" placeholder="Tìm theo tên, tin nhắn...">
                                    </div>
                                </div>

                                <div class="conv-tabs-bar">
                                    <button type="button" class="conv-tab-btn active" data-filter="all">Tất cả</button>
                                    <button type="button" class="conv-tab-btn" data-filter="unread">Chưa đọc</button>
                                </div>

                                <div class="conversations-list" id="conversationsList">
                                    <c:choose>
                                        <c:when test="${not empty conversations}">
                                            <c:forEach var="c" items="${conversations}">
                                                <div class="conv-item ${c.unreadCount > 0 ? 'unread' : ''}"
                                                    data-conv-id="${c.conversationId}"
                                                    data-customer-name="${c.customerName}"
                                                    data-customer-phone="${c.customerPhone}"
                                                    data-customer-email="${c.customerEmail}"
                                                    data-customer-id="${c.customerId}" data-unread="${c.unreadCount}">
                                                    <div class="conv-avatar">
                                                        ${c.customerName != null && c.customerName.length() > 0 ?
                                                        c.customerName.substring(0, 1).toUpperCase() : 'K'}
                                                    </div>
                                                    <div class="conv-item-body">
                                                        <div class="conv-item-top">
                                                            <span class="conv-item-name">
                                                                <c:out value="${c.customerName}" />
                                                            </span>
                                                            <span class="conv-item-time">${c.formattedLastTime}</span>
                                                        </div>
                                                        <div class="conv-item-snippet">
                                                            <c:if test="${c.senderType == 'admin'}"><strong
                                                                    style="color:#d97706;">Shop: </strong></c:if>
                                                            <c:out value="${c.lastMessage}" />
                                                        </div>
                                                    </div>
                                                    <c:if test="${c.unreadCount > 0}">
                                                        <span class="conv-badge-unread">${c.unreadCount}</span>
                                                    </c:if>
                                                </div>
                                            </c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <div
                                                style="text-align: center; padding: 40px 10px; color: #94a3b8; font-size: 13px;">
                                                <i class="bi bi-chat-left-dots"
                                                    style="font-size: 32px; display:block; margin-bottom: 8px;"></i>
                                                Chưa có tin nhắn nào từ khách hàng
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <!-- CỘT PHẢI: CHI TIẾT TRÒ CHUYỆN -->
                            <div class="chat-view-card" id="chatViewCard">
                                <!-- TRẠNG THÁI CHƯA CHỌN -->
                                <div class="chat-empty-state" id="chatEmptyState">
                                    <i class="bi bi-chat-square-text"></i>
                                    <h4>Chọn một cuộc hội thoại</h4>
                                    <p>Nhấp vào bất kỳ cuộc trò chuyện nào ở cột bên trái để xem nội dung và phản hồi
                                        khách hàng.</p>
                                </div>

                                <!-- KHUNG HỘI THOẠI ĐANG CHỌN -->
                                <div id="chatActiveContent"
                                    style="display: none; height: 100%; display: flex; flex-direction: column;">
                                    <!-- HEADER -->
                                    <div class="chat-view-header">
                                        <div class="chat-header-user">
                                            <div class="conv-avatar" id="activeConvAvatar"
                                                style="width:40px; height:40px; font-size:15px;">K</div>
                                            <div class="chat-header-info">
                                                <h4 id="activeConvName">Khách hàng</h4>
                                                <p>
                                                    <span id="activeConvPhone"></span>
                                                    <span id="activeConvEmail"></span>
                                                    <span class="tag" id="activeConvRole">Khách hàng</span>
                                                </p>
                                            </div>
                                        </div>

                                        <div class="chat-header-actions">
                                            <button type="button" class="btn-chat-act delete" id="btnDeleteConv"
                                                title="Xóa cuộc trò chuyện này">
                                                <i class="bi bi-trash"></i> Xóa
                                            </button>
                                        </div>
                                    </div>

                                    <!-- MESSAGES STREAM -->
                                    <div class="chat-view-messages" id="chatMessagesStream">
                                        <!-- Messages rendered by JS -->
                                    </div>

                                    <!-- FOOTER / INPUT -->
                                    <div class="chat-view-footer">
                                        <div class="quick-replies-row">
                                            <span style="font-size:11.5px; color:#94a3b8; margin-right:4px;">Gợi
                                                ý:</span>
                                            <button type="button" class="quick-reply-pill"
                                                data-text="ShopDuck chào bạn, bạn cần tư vấn size hoặc mẫu nào ạ?">Tư
                                                vấn size</button>
                                            <button type="button" class="quick-reply-pill"
                                                data-text="Đơn hàng của bạn đã được đóng gói và bàn giao cho đơn vị vận chuyển rồi ạ!">Tình
                                                trạng đơn</button>
                                            <button type="button" class="quick-reply-pill"
                                                data-text="ShopDuck hỗ trợ đổi size miễn phí trong 7 ngày nếu không vừa bạn nhé!">Chính
                                                sách đổi trả</button>
                                            <button type="button" class="quick-reply-pill"
                                                data-text="Cảm ơn bạn đã tin tưởng mua sắm tại ShopDuck. Chúc bạn một ngày tuyệt vời!">Cảm
                                                ơn khách</button>
                                        </div>

                                        <form id="adminReplyForm" class="chat-input-row">
                                            <textarea id="replyTextarea" class="chat-textarea"
                                                placeholder="Nhập câu trả lời phản hồi cho khách hàng... (Enter để gửi, Shift+Enter xuống dòng)"
                                                required rows="1"></textarea>
                                            <button type="submit" class="btn-send-reply" id="btnSendReply">
                                                <i class="bi bi-send-fill"></i> Gửi
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>

                        </div>
                    </div>
                </main>
            </div>

            <script src="${pageContext.request.contextPath}/js/admin.js"></script>
            <script>
                document.addEventListener("DOMContentLoaded", function () {
                    const contextPath = "${pageContext.request.contextPath}";

                    const conversationsList = document.getElementById("conversationsList");
                    const chatEmptyState = document.getElementById("chatEmptyState");
                    const chatActiveContent = document.getElementById("chatActiveContent");
                    const chatMessagesStream = document.getElementById("chatMessagesStream");
                    const activeConvName = document.getElementById("activeConvName");
                    const activeConvPhone = document.getElementById("activeConvPhone");
                    const activeConvEmail = document.getElementById("activeConvEmail");
                    const activeConvAvatar = document.getElementById("activeConvAvatar");
                    const activeConvRole = document.getElementById("activeConvRole");
                    const btnDeleteConv = document.getElementById("btnDeleteConv");
                    const adminReplyForm = document.getElementById("adminReplyForm");
                    const replyTextarea = document.getElementById("replyTextarea");
                    const btnSendReply = document.getElementById("btnSendReply");
                    const convSearchInput = document.getElementById("convSearchInput");
                    const btnRefreshList = document.getElementById("btnRefreshList");

                    let currentConversationId = null;
                    let pollInterval = null;

                    // Chọn cuộc hội thoại
                    function selectConversation(item) {
                        document.querySelectorAll(".conv-item").forEach(el => el.classList.remove("active"));
                        item.classList.add("active");

                        const convId = item.getAttribute("data-conv-id");
                        const name = item.getAttribute("data-customer-name") || "Khách hàng";
                        const phone = item.getAttribute("data-customer-phone") || "";
                        const email = item.getAttribute("data-customer-email") || "";
                        const custId = item.getAttribute("data-customer-id");

                        currentConversationId = convId;

                        // Cập nhật UI Header
                        activeConvName.textContent = name;
                        activeConvPhone.textContent = phone ? "SĐT: " + phone : "";
                        activeConvEmail.textContent = email ? "Email: " + email : "";
                        activeConvAvatar.textContent = name ? name.charAt(0).toUpperCase() : "K";
                        activeConvRole.textContent = (custId && custId !== "null") ? "Khách đã đăng ký (ID: " + custId + ")" : "Khách vãng lai";

                        // Xóa badge unread trên item
                        const badge = item.querySelector(".conv-badge-unread");
                        if (badge) badge.remove();
                        item.classList.remove("unread");

                        chatEmptyState.style.display = "none";
                        chatActiveContent.style.display = "flex";

                        // Tải tin nhắn
                        loadMessages(convId, true);

                        // Bắt đầu poll tin nhắn mới mỗi 3 giây
                        if (pollInterval) clearInterval(pollInterval);
                        pollInterval = setInterval(function () {
                            if (currentConversationId) {
                                loadMessages(currentConversationId, false);
                            }
                        }, 3500);
                    }

                    // Tải tin nhắn của hội thoại
                    function loadMessages(convId, shouldScrollToBottom) {
                        fetch(contextPath + "/admin/messages?action=messages_json&conversationId=" + encodeURIComponent(convId))
                            .then(res => res.json())
                            .then(messages => {
                                if (!Array.isArray(messages)) return;

                                let html = "";
                                messages.forEach(m => {
                                    const isAdmin = m.senderType === "admin";
                                    const isBot = m.senderType === "bot";
                                    const wrapCls = isAdmin ? 'admin' : (isBot ? 'bot' : 'customer');
                                    const name = isAdmin ? 'ShopDuck (Admin)' : (isBot ? 'ShopDuck Bot' : (m.customerName || 'Khách hàng'));
                                    html += `
                        <div class="msg-bubble-wrap \${wrapCls}">
                            <span class="msg-sender-name">\${escapeHtml(name)}</span>
                            <div class="msg-bubble">\${renderAdminBubble(m.message)}</div>
                            <span class="msg-time">\${escapeHtml(m.time || m.shortTime)}</span>
                        </div>
                    `;
                                });

                                chatMessagesStream.innerHTML = html;

                                if (shouldScrollToBottom) {
                                    chatMessagesStream.scrollTop = chatMessagesStream.scrollHeight;
                                }
                            })
                            .catch(err => console.error("Lỗi tải tin nhắn:", err));
                    }

                    // Event Delegation chọn hội thoại
                    if (conversationsList) {
                        conversationsList.addEventListener("click", function (e) {
                            const item = e.target.closest(".conv-item");
                            if (item) {
                                selectConversation(item);
                            }
                        });
                    }

                    // Gửi phản hồi
                    if (adminReplyForm) {
                        adminReplyForm.addEventListener("submit", function (e) {
                            e.preventDefault();
                            const text = replyTextarea.value.trim();
                            if (!text || !currentConversationId) return;

                            btnSendReply.disabled = true;

                            const params = new URLSearchParams();
                            params.append("action", "reply");
                            params.append("conversationId", currentConversationId);
                            params.append("message", text);

                            fetch(contextPath + "/admin/messages", {
                                method: "POST",
                                headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
                                body: params
                            })
                                .then(res => res.json())
                                .then(data => {
                                    if (data.success) {
                                        replyTextarea.value = "";
                                        loadMessages(currentConversationId, true);
                                        reloadConversationsList();
                                    } else {
                                        alert(data.message || "Lỗi khi gửi phản hồi!");
                                    }
                                })
                                .catch(err => {
                                    console.error("Lỗi gửi:", err);
                                    alert("Đã xảy ra lỗi kết nối!");
                                })
                                .finally(() => {
                                    btnSendReply.disabled = false;
                                    replyTextarea.focus();
                                });
                        });

                        // Enter để gửi (Shift+Enter xuống dòng)
                        replyTextarea.addEventListener("keydown", function (e) {
                            if (e.key === "Enter" && !e.shiftKey) {
                                e.preventDefault();
                                adminReplyForm.dispatchEvent(new Event("submit"));
                            }
                        });
                    }

                    // Gợi ý phản hồi nhanh
                    document.querySelectorAll(".quick-reply-pill").forEach(pill => {
                        pill.addEventListener("click", function () {
                            replyTextarea.value = this.getAttribute("data-text");
                            replyTextarea.focus();
                        });
                    });

                    // Xóa cuộc trò chuyện
                    if (btnDeleteConv) {
                        btnDeleteConv.addEventListener("click", function () {
                            if (!currentConversationId) return;
                            if (!confirm("Bạn có chắc chắn muốn xóa toàn bộ cuộc trò chuyện này không?")) return;

                            const params = new URLSearchParams();
                            params.append("action", "delete");
                            params.append("conversationId", currentConversationId);

                            fetch(contextPath + "/admin/messages", {
                                method: "POST",
                                headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
                                body: params
                            })
                                .then(res => res.json())
                                .then(data => {
                                    if (data.success) {
                                        currentConversationId = null;
                                        chatActiveContent.style.display = "none";
                                        chatEmptyState.style.display = "flex";
                                        reloadConversationsList();
                                    }
                                });
                        });
                    }

                    // Tải lại danh sách cuộc hội thoại định kỳ (5 giây / lần)
                    setInterval(reloadConversationsList, 5000);

                    // Tải lại danh sách cuộc hội thoại qua AJAX
                    function reloadConversationsList() {
                        fetch(contextPath + "/admin/messages?action=list_json")
                            .then(res => res.json())
                            .then(list => {
                                if (!Array.isArray(list)) return;

                                let html = "";
                                let totalUnread = 0;
                                list.forEach(c => {
                                    totalUnread += c.unreadCount;
                                    const isActive = c.conversationId === currentConversationId;
                                    const isUnread = c.unreadCount > 0;
                                    const initial = c.customerName ? c.customerName.charAt(0).toUpperCase() : 'K';

                                    html += `
                        <div class="conv-item \${isUnread ? 'unread' : ''} \${isActive ? 'active' : ''}" 
                             data-conv-id="\${c.conversationId}"
                             data-customer-name="\${escapeHtml(c.customerName)}"
                             data-customer-phone="\${escapeHtml(c.customerPhone || '')}"
                             data-customer-email="\${escapeHtml(c.customerEmail || '')}"
                             data-customer-id="\${c.customerId}"
                             data-unread="\${c.unreadCount}">
                            <div class="conv-avatar">\${initial}</div>
                            <div class="conv-item-body">
                                <div class="conv-item-top">
                                    <span class="conv-item-name">\${escapeHtml(c.customerName)}</span>
                                    <span class="conv-item-time">\${c.lastTime}</span>
                                </div>
                                <div class="conv-item-snippet">
                                    \${c.lastSenderType === 'admin' ? '<strong style="color:#d97706;">Shop: </strong>' : ''}
                                    \${escapeHtml(c.lastMessage)}
                                </div>
                            </div>
                            \${isUnread ? `< span class="conv-badge-unread" >\${ c.unreadCount }</span > ` : ''}
                        </div>
                    `;
                                });

                                if (list.length === 0) {
                                    html = '<div style="text-align: center; padding: 40px 10px; color: #94a3b8; font-size: 13px;"><i class="bi bi-chat-left-dots" style="font-size: 32px; display:block; margin-bottom: 8px;"></i>Chưa có tin nhắn nào từ khách hàng</div>';
                                }

                                conversationsList.innerHTML = html;

                                // Cập nhật thống kê
                                const statConvs = document.getElementById("statTotalConvs");
                                const statUnread = document.getElementById("statTotalUnread");
                                const badgeSide = document.getElementById("sidebarUnreadBadge");

                                if (statConvs) statConvs.textContent = list.length;
                                if (statUnread) statUnread.textContent = totalUnread;
                                if (badgeSide) {
                                    badgeSide.textContent = totalUnread;
                                    badgeSide.style.display = totalUnread > 0 ? "inline-block" : "none";
                                }
                            });
                    }

                    if (btnRefreshList) {
                        btnRefreshList.addEventListener("click", reloadConversationsList);
                    }

                    // Tìm kiếm hội thoại
                    if (convSearchInput) {
                        convSearchInput.addEventListener("input", function () {
                            const kw = this.value.toLowerCase().trim();
                            document.querySelectorAll(".conv-item").forEach(item => {
                                const name = (item.getAttribute("data-customer-name") || "").toLowerCase();
                                const snippet = (item.querySelector(".conv-item-snippet") ? item.querySelector(".conv-item-snippet").textContent : "").toLowerCase();
                                if (name.includes(kw) || snippet.includes(kw)) {
                                    item.style.display = "flex";
                                } else {
                                    item.style.display = "none";
                                }
                            });
                        });
                    }

                    // Tabs filter: Tất cả / Chưa đọc
                    document.querySelectorAll(".conv-tab-btn").forEach(btn => {
                        btn.addEventListener("click", function () {
                            document.querySelectorAll(".conv-tab-btn").forEach(b => b.classList.remove("active"));
                            this.classList.add("active");
                            const filter = this.getAttribute("data-filter");

                            document.querySelectorAll(".conv-item").forEach(item => {
                                if (filter === "unread") {
                                    item.style.display = item.classList.contains("unread") ? "flex" : "none";
                                } else {
                                    item.style.display = "flex";
                                }
                            });
                        });
                    });

                    // Mở tự động cuộc hội thoại đầu tiên nếu có
                    const firstConv = document.querySelector(".conv-item");
                    if (firstConv) {
                        selectConversation(firstConv);
                    }

                    function escapeHtml(text) {
                        if (!text) return "";
                        return text.replace(/&/g, "&amp;")
                            .replace(/</g, "&lt;")
                            .replace(/>/g, "&gt;")
                            .replace(/"/g, "&quot;")
                            .replace(/'/g, "&#039;");
                    }

                    function renderAdminBubble(text) {
                        if (!text) return "";
                        let safe = escapeHtml(text);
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
                                + '<img src="' + targetUrl + '" alt="' + alt + '" style="max-width: 240px; max-height: 260px; border-radius: 8px; border: 1.5px solid #cbd5e1; display: block; box-shadow: 0 4px 12px rgba(0,0,0,0.1); background:#fff; cursor:pointer;" />'
                                + '</a>'
                                + '<span style="font-size:11px; color:#64748b; display:inline-flex; align-items:center; gap:4px; margin-top:4px;"><i class="bi bi-zoom-in"></i> ' + (alt || 'Xem ảnh') + '</span>'
                                + '</div>';
                        });

                        safe = safe.replace(/\[([^\]]+)\]\(([^)]+)\)/g, function (match, title, url) {
                            let targetUrl = url.trim();
                            if (!targetUrl.startsWith("http://") && !targetUrl.startsWith("https://")) {
                                if (!targetUrl.startsWith("/")) targetUrl = "/" + targetUrl;
                                targetUrl = contextPath + targetUrl;
                            }
                            return '<a href="' + targetUrl + '" target="_blank" style="color:#d97706; font-weight:700; text-decoration:underline;">' + title + ' <i class="bi bi-box-arrow-up-right"></i></a>';
                        });
                        safe = safe.replace(/\r\n/g, "<br>").replace(/\n/g, "<br>");
                        return safe;
                    }
                });
            </script>

        </body>

        </html>