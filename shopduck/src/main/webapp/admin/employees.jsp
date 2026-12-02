<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.shopduck.model.Admin" %>
<%@ page import="com.shopduck.util.HtmlEscapeUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    String currentRole = (String) session.getAttribute("adminRole");
    if (currentRole == null) currentRole = "admin";
    String currentRoleTitle = (String) session.getAttribute("adminRoleTitle");
    if (currentRoleTitle == null) currentRoleTitle = "Quản trị viên";
    String currentFullName = (String) session.getAttribute("adminFullName");
    if (currentFullName == null) currentFullName = "Quản trị viên";

    @SuppressWarnings("unchecked")
    List<Admin> employees = (List<Admin>) request.getAttribute("employees");
    Long totalCount = (Long) request.getAttribute("totalCount");
    Long adminCount = (Long) request.getAttribute("adminCount");
    Long warehouseCount = (Long) request.getAttribute("warehouseCount");
    Long salesCount = (Long) request.getAttribute("salesCount");

    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý nhân sự & Phân quyền - ShopDuck Admin</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">
    <style>
        .page-title {
            font-size: 24px;
            font-weight: 700;
            color: #ffffff;
            margin: 0 0 6px 0;
            letter-spacing: -0.01em;
        }
        .page-desc {
            color: var(--text-muted);
            margin: 0;
            font-size: 14px;
        }
        .filter-form {
            display: flex;
            gap: 14px;
            align-items: center;
            flex-wrap: wrap;
        }
        .filter-input-wrap {
            flex: 1;
            min-width: 260px;
        }
        .table-action-group {
            display: inline-flex;
            align-items: center;
            justify-content: flex-end;
            gap: 4px;
        }
    </style>
</head>
<body>
    <div class="admin-wrapper">
        <!-- SIDEBAR -->
        <jsp:include page="/admin/includes/sidebar.jsp">
            <jsp:param name="active" value="employees"/>
        </jsp:include>

        <!-- MAIN -->
        <main class="admin-main">
            <!-- HEADER -->
            <header class="admin-header">
                <div class="header-left">
                    <button type="button" class="sidebar-toggle" id="sidebarToggle" title="Menu">
                        <i class="bi bi-list"></i>
                    </button>
                    <div class="admin-search">
                        <i class="bi bi-search"></i>
                        <input type="text" id="adminSearchInput" placeholder="Tìm kiếm nhân sự...">
                    </div>
                </div>
                <div class="header-right">
                    <div class="admin-profile" style="display: flex; align-items: center; gap: 10px;">
                        <span class="role-badge role-<%= currentRole %>"><%= currentRoleTitle %></span>
                        <strong><%= currentFullName %></strong>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn" title="Đăng xuất khỏi hệ thống">
                        <i class="bi bi-box-arrow-right"></i>
                        <span>Đăng xuất</span>
                    </a>
                </div>
            </header>

            <!-- CONTENT -->
            <div class="admin-content">
                <div class="page-header" style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; flex-wrap: wrap; gap: 16px;">
                    <div>
                        <h1 class="page-title">
                            Quản lý nhân sự & Phân quyền
                        </h1>
                        <p class="page-desc">
                            Kiểm soát tài khoản nhân viên và quyền truy cập các nghiệp vụ của cửa hàng.
                        </p>
                    </div>
                    <button class="btn btn-primary" onclick="openAddModal()" style="display: flex; align-items: center; gap: 8px;">
                        <i class="bi bi-person-plus-fill"></i>
                        <span>Thêm nhân viên mới</span>
                    </button>
                </div>

                <!-- KPI STATS -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(56, 189, 248, 0.14); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.25);">
                            <i class="bi bi-people-fill"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= totalCount != null ? totalCount : 0 %></h3>
                            <p>Tổng nhân sự</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(244, 63, 94, 0.14); color: #f43f5e; border: 1px solid rgba(244, 63, 94, 0.25);">
                            <i class="bi bi-shield-lock-fill"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= adminCount != null ? adminCount : 0 %></h3>
                            <p>Quản trị viên (Chủ shop)</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(245, 158, 11, 0.14); color: #fbbf24; border: 1px solid rgba(245, 158, 11, 0.25);">
                            <i class="bi bi-boxes"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= warehouseCount != null ? warehouseCount : 0 %></h3>
                            <p>Nhân viên kho</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon" style="background: rgba(129, 140, 248, 0.14); color: #818cf8; border: 1px solid rgba(129, 140, 248, 0.25);">
                            <i class="bi bi-bag-check-fill"></i>
                        </div>
                        <div class="stat-info">
                            <h3><%= salesCount != null ? salesCount : 0 %></h3>
                            <p>Nhân viên bán hàng / CSKH</p>
                        </div>
                    </div>
                </div>

                <!-- FILTER BAR (KHUNG LỌC) -->
                <div class="card filter-card">
                    <form method="get" action="${pageContext.request.contextPath}/admin/employees" class="filter-form">
                        <div class="filter-input-wrap">
                            <input type="text" name="search" value="${param.search}" placeholder="Tìm theo họ tên, username, email, SĐT..." class="form-control" style="width: 100%;">
                        </div>
                        <div>
                            <select name="role" class="form-control" onchange="this.form.submit()">
                                <option value="all" ${param.role == null || param.role == 'all' ? 'selected' : ''}>-- Tất cả vai trò --</option>
                                <option value="admin" ${param.role == 'admin' ? 'selected' : ''}>Quản trị viên</option>
                                <option value="warehouse" ${param.role == 'warehouse' ? 'selected' : ''}>Nhân viên kho</option>
                                <option value="sales" ${param.role == 'sales' ? 'selected' : ''}>Nhân viên bán hàng</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-primary" style="padding: 10px 18px; display: inline-flex; align-items: center; gap: 6px;">
                            <i class="bi bi-funnel"></i> Lọc
                        </button>
                        <% if (request.getParameter("search") != null || request.getParameter("role") != null) { %>
                            <a href="${pageContext.request.contextPath}/admin/employees" class="btn btn-outline" style="padding: 10px 18px;">
                                Xóa lọc
                            </a>
                        <% } %>
                    </form>
                </div>

                <!-- TABLE CARD (KHUNG BẢNG DANH SÁCH NHÂN SỰ) -->
                <div class="card card-table">
                    <div class="table-responsive">
                        <table class="admin-table">
                            <thead>
                                <tr>
                                    <th>Nhân viên</th>
                                    <th>Username</th>
                                    <th>Email / SĐT</th>
                                    <th>Vai trò & Quyền hạn</th>
                                    <th>Trạng thái</th>
                                    <th>Ngày tạo</th>
                                    <th style="text-align: right;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (employees != null && !employees.isEmpty()) { 
                                    for (Admin emp : employees) {
                                        String name = emp.getFullName() != null ? emp.getFullName() : "N/A";
                                        String initial = !name.isEmpty() ? name.substring(0, 1).toUpperCase() : "U";
                                %>
                                <tr>
                                    <td>
                                        <div class="emp-user-cell">
                                            <div class="emp-avatar"><%= HtmlEscapeUtil.escapeHtml(initial) %></div>
                                            <div>
                                                <div class="emp-name"><%= HtmlEscapeUtil.escapeHtml(name) %></div>
                                                <div class="emp-sub">ID: #<%= emp.getId() %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <code><%= HtmlEscapeUtil.escapeHtml(emp.getUsername()) %></code>
                                    </td>
                                    <td>
                                        <div style="color: #ffffff;"><i class="bi bi-envelope" style="color: var(--yellow); margin-right: 4px;"></i> <%= emp.getEmail() != null ? HtmlEscapeUtil.escapeHtml(emp.getEmail()) : "-" %></div>
                                        <div class="emp-sub"><i class="bi bi-telephone" style="margin-right: 4px;"></i> <%= emp.getPhone() != null && !emp.getPhone().isEmpty() ? HtmlEscapeUtil.escapeHtml(emp.getPhone()) : "Chưa cập nhật" %></div>
                                    </td>
                                    <td>
                                        <% if (emp.isAdmin()) { %>
                                            <span class="role-badge role-admin"><i class="bi bi-shield-check"></i> Quản trị viên</span>
                                            <div class="emp-sub" style="margin-top: 4px;">Toàn quyền hệ thống</div>
                                        <% } else if (emp.isWarehouse()) { %>
                                            <span class="role-badge role-warehouse"><i class="bi bi-boxes"></i> Nhân viên kho</span>
                                            <div class="emp-sub" style="margin-top: 4px;">Quản lý kho & Nhập hàng</div>
                                        <% } else { %>
                                            <span class="role-badge role-sales"><i class="bi bi-bag-check"></i> Nhân viên bán hàng</span>
                                            <div class="emp-sub" style="margin-top: 4px;">Xử lý đơn & CSKH</div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if ("active".equalsIgnoreCase(emp.getStatus())) { %>
                                            <span class="status-badge status-active"><i class="bi bi-check-circle"></i> Hoạt động</span>
                                        <% } else { %>
                                            <span class="status-badge status-locked"><i class="bi bi-lock"></i> Đã khóa</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span style="color: var(--text-muted); font-size: 13px;"><%= emp.getCreatedAt() != null ? sdf.format(emp.getCreatedAt()) : "-" %></span>
                                    </td>
                                    <td style="text-align: right;">
                                        <div class="table-action-group">
                                            <button class="btn btn-sm" title="Chỉnh sửa thông tin" onclick="openEditModal(<%= emp.getId() %>, '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getUsername()) %>', '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getFullName()) %>', '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getEmail()) %>', '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getPhone()) %>', '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getRole()) %>', '<%= HtmlEscapeUtil.escapeJsInAttr(emp.getStatus()) %>')">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>
                                            
                                            <% if (emp.getId() != 1) { %>
                                                <% if ("active".equalsIgnoreCase(emp.getStatus())) { %>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/employees" style="display:inline;" onsubmit="return confirm('Bạn có chắc muốn khóa tài khoản này?');">
                                                        <input type="hidden" name="action" value="toggleStatus">
                                                        <input type="hidden" name="id" value="<%= emp.getId() %>">
                                                        <input type="hidden" name="status" value="locked">
                                                        <button type="submit" class="btn btn-sm" title="Khóa tài khoản"><i class="bi bi-lock-fill"></i></button>
                                                    </form>
                                                <% } else { %>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/employees" style="display:inline;" onsubmit="return confirm('Mở khóa tài khoản này?');">
                                                        <input type="hidden" name="action" value="toggleStatus">
                                                        <input type="hidden" name="id" value="<%= emp.getId() %>">
                                                        <input type="hidden" name="status" value="active">
                                                        <button type="submit" class="btn btn-sm" title="Kích hoạt lại tài khoản"><i class="bi bi-unlock-fill"></i></button>
                                                    </form>
                                                <% } %>

                                                <form method="post" action="${pageContext.request.contextPath}/admin/employees" style="display:inline;" onsubmit="return confirm('Xóa tài khoản nhân viên này vĩnh viễn?');">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= emp.getId() %>">
                                                    <button type="submit" class="btn btn-sm" title="Xóa nhân viên"><i class="bi bi-trash"></i></button>
                                                </form>
                                            <% } else { %>
                                                <span style="font-size: 12px; color: var(--text-muted); font-style: italic; padding: 0 8px;">Tài khoản gốc</span>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } } else { %>
                                <tr>
                                    <td colspan="7" style="text-align: center; padding: 50px 20px; color: var(--text-muted);">
                                        <i class="bi bi-person-x" style="font-size: 38px; display: block; margin-bottom: 12px; color: var(--yellow);"></i>
                                        Không tìm thấy nhân sự nào phù hợp với bộ lọc.
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <!-- MODAL THÊM NHÂN VIÊN -->
    <div id="addModal" class="custom-modal">
        <div class="modal-card">
            <div class="modal-header-custom">
                <h3><i class="bi bi-person-plus-fill" style="color: var(--yellow);"></i> Thêm tài khoản nhân viên</h3>
                <button class="close-btn" onclick="closeAddModal()">&times;</button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/admin/employees">
                <input type="hidden" name="action" value="add">
                <div class="form-group-custom">
                    <label>Họ và tên <span style="color: var(--yellow);">*</span></label>
                    <input type="text" name="fullName" required placeholder="Ví dụ: Nguyễn Văn A" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Tên đăng nhập (Username) <span style="color: var(--yellow);">*</span></label>
                    <input type="text" name="username" required placeholder="Ví dụ: nva_kho" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Mật khẩu ban đầu <span style="color: var(--yellow);">*</span></label>
                    <input type="password" name="password" required placeholder="Ít nhất 6 ký tự" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Vai trò & Phân quyền <span style="color: var(--yellow);">*</span></label>
                    <select name="role" required class="form-control">
                        <option value="sales">Nhân viên bán hàng & Xử lý đơn</option>
                        <option value="warehouse">Nhân viên kho (Quản lý tồn kho & Nhập hàng)</option>
                        <option value="admin">Quản trị viên (Chủ shop - Toàn quyền)</option>
                    </select>
                </div>
                <div class="form-group-custom">
                    <label>Email</label>
                    <input type="email" name="email" placeholder="email@shopduck.com" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Số điện thoại</label>
                    <input type="tel" name="phone" placeholder="0901234567" class="form-control">
                </div>
                <div class="modal-actions">
                    <button type="button" class="btn btn-outline" onclick="closeAddModal()">Hủy</button>
                    <button type="submit" class="btn btn-primary">Lưu nhân viên</button>
                </div>
            </form>
        </div>
    </div>

    <!-- MODAL SỬA NHÂN VIÊN -->
    <div id="editModal" class="custom-modal">
        <div class="modal-card">
            <div class="modal-header-custom">
                <h3><i class="bi bi-pencil-square" style="color: var(--yellow);"></i> Cập nhật nhân viên</h3>
                <button class="close-btn" onclick="closeEditModal()">&times;</button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/admin/employees">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" id="editId">
                <div class="form-group-custom">
                    <label>Tên đăng nhập</label>
                    <input type="text" id="editUsername" disabled class="form-control" style="opacity: 0.6; cursor: not-allowed;">
                </div>
                <div class="form-group-custom">
                    <label>Họ và tên <span style="color: var(--yellow);">*</span></label>
                    <input type="text" name="fullName" id="editFullName" required class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Đổi mật khẩu mới (để trống nếu giữ nguyên)</label>
                    <input type="password" name="password" placeholder="Nhập mật khẩu mới nếu muốn đổi" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Vai trò & Phân quyền <span style="color: var(--yellow);">*</span></label>
                    <select name="role" id="editRole" required class="form-control">
                        <option value="sales">Nhân viên bán hàng & Xử lý đơn</option>
                        <option value="warehouse">Nhân viên kho (Quản lý tồn kho & Nhập hàng)</option>
                        <option value="admin">Quản trị viên (Chủ shop - Toàn quyền)</option>
                    </select>
                </div>
                <div class="form-group-custom">
                    <label>Email</label>
                    <input type="email" name="email" id="editEmail" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Số điện thoại</label>
                    <input type="tel" name="phone" id="editPhone" class="form-control">
                </div>
                <div class="form-group-custom">
                    <label>Trạng thái</label>
                    <select name="status" id="editStatus" class="form-control">
                        <option value="active">Hoạt động</option>
                        <option value="locked">Bị khóa</option>
                    </select>
                </div>
                <div class="modal-actions">
                    <button type="button" class="btn btn-outline" onclick="closeEditModal()">Hủy</button>
                    <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openAddModal() {
            document.getElementById('addModal').classList.add('show');
        }
        function closeAddModal() {
            document.getElementById('addModal').classList.remove('show');
        }
        function openEditModal(id, username, fullName, email, phone, role, status) {
            document.getElementById('editId').value = id;
            document.getElementById('editUsername').value = username;
            document.getElementById('editFullName').value = fullName;
            document.getElementById('editEmail').value = email;
            document.getElementById('editPhone').value = phone;
            document.getElementById('editRole').value = role;
            document.getElementById('editStatus').value = status;
            document.getElementById('editModal').classList.add('show');
        }
        function closeEditModal() {
            document.getElementById('editModal').classList.remove('show');
        }
        window.onclick = function(e) {
            if (e.target.classList.contains('custom-modal')) {
                e.target.classList.remove('show');
            }
        };

        const toggleBtn = document.getElementById('sidebarToggle');
        const sidebar = document.getElementById('adminSidebar');
        if (toggleBtn && sidebar) {
            toggleBtn.addEventListener('click', () => {
                sidebar.classList.toggle('collapsed');
            });
        }
    </script>
</body>
</html>
