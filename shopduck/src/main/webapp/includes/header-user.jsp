<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:choose>
    <c:when test="${not empty sessionScope.customerId}">
        <div class="user-dropdown-wrapper" id="headerUserDropdown">
            <button type="button" class="user-dropdown-btn" id="userDropdownTrigger" aria-label="Tài khoản">
                <span class="user-avatar-circle">
                    <i class="bi bi-person-fill"></i>
                </span>
                <span class="user-display-name">
                    <c:out value="${not empty sessionScope.fullName ? sessionScope.fullName : sessionScope.username}" />
                </span>
                <i class="bi bi-chevron-down dropdown-arrow"></i>
            </button>
            <div class="user-dropdown-menu">
                <div class="dropdown-header-info">
                    <span class="dropdown-user-name"><c:out value="${not empty sessionScope.fullName ? sessionScope.fullName : sessionScope.username}" /></span>
                    <span class="dropdown-user-email"><c:out value="${not empty sessionScope.email ? sessionScope.email : sessionScope.username}" /></span>
                </div>
                <a href="${pageContext.request.contextPath}/products" class="dropdown-menu-item">
                    <i class="bi bi-shop"></i>
                    <span>Mua sắm</span>
                </a>
                <a href="${pageContext.request.contextPath}/cart" class="dropdown-menu-item">
                    <i class="bi bi-bag-check"></i>
                    <span>Giỏ hàng</span>
                </a>
                <a href="${pageContext.request.contextPath}/customer/orders" class="dropdown-menu-item">
                    <i class="bi bi-receipt"></i>
                    <span>Đơn hàng của tôi</span>
                </a>
                <a href="${pageContext.request.contextPath}/track-order" class="dropdown-menu-item">
                    <i class="bi bi-geo-alt"></i>
                    <span>Tra cứu đơn hàng</span>
                </a>
                <div class="dropdown-divider"></div>
                <form action="${pageContext.request.contextPath}/logout" method="post" style="margin:0;">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}" />
                    <button type="submit" class="dropdown-menu-item logout-item" style="width:100%;background:none;border:none;text-align:left;cursor:pointer;">
                        <i class="bi bi-box-arrow-right"></i>
                        <span>Đăng xuất</span>
                    </button>
                </form>
            </div>
        </div>
    </c:when>
    <c:otherwise>
        <div style="display: flex; align-items: center; gap: 10px;">
            <a href="${pageContext.request.contextPath}/track-order" class="header-track-btn" style="color: #475569; font-size: 13px; font-weight: 600; display: inline-flex; align-items: center; gap: 4px; text-decoration: none;" title="Tra cứu đơn hàng">
                <i class="bi bi-geo-alt"></i>
                <span>Tra cứu đơn</span>
            </a>
            <a href="${pageContext.request.contextPath}/login" class="header-login-btn" title="Đăng nhập">
                <i class="bi bi-person"></i>
                <span>Đăng nhập</span>
            </a>
        </div>
    </c:otherwise>
</c:choose>
<script src="${pageContext.request.contextPath}/js/csrf.js"></script>
