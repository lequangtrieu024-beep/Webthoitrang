<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@page import="java.util.List" %>
        <%@page import="com.shopduck.model.Customer" %>
        <%@page import="com.shopduck.util.HtmlEscapeUtil" %>
            <% String currentAdminRole=(String) session.getAttribute("adminRole"); if (currentAdminRole==null)
                currentAdminRole="admin" ; String currentAdminRoleTitle=(String) session.getAttribute("adminRoleTitle");
                if (currentAdminRoleTitle==null) currentAdminRoleTitle="Quản trị viên" ; String
                currentAdminFullName=(String) session.getAttribute("adminFullName"); if (currentAdminFullName==null)
                currentAdminFullName="Admin" ; %>

                <!DOCTYPE html>
                <html lang="vi">

                <head>

                    <meta charset="UTF-8">

                    <meta name="viewport" content="width=device-width, initial-scale=1.0">

                    <title>Quản lý khách hàng - ShopDuck Admin</title>


                    <!-- Bootstrap Icons -->
                    <link rel="stylesheet"
                        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">


                    <!-- ADMIN CSS -->
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">

                </head>


                <body>


                    <div class="admin-wrapper">


                        <!-- SIDEBAR (RBAC) -->
                        <jsp:include page="/admin/includes/sidebar.jsp">
                            <jsp:param name="active" value="customers" />
                        </jsp:include>


                        <!-- MAIN -->

                        <main class="admin-main">

                            <header class="admin-header">
                                <div class="header-left">
                                    <button class="sidebar-toggle" id="sidebarToggle">
                                        <i class="bi bi-list"></i>
                                    </button>
                                    <div class="admin-search">
                                        <i class="bi bi-search"></i>
                                        <input type="text" id="customerSearch" placeholder="Tìm kiếm khách hàng...">
                                    </div>
                                </div>
                                <div class="header-right">
                                    <div class="notification-wrapper">
                                        <button type="button" class="notification-button" id="notificationButton"
                                            title="Thông báo">
                                            <i class="bi bi-bell"></i>
                                            <span class="notification-badge" style="display:none;">0</span>
                                        </button>
                                        <div class="notification-menu" id="notificationMenu"></div>
                                    </div>
                                    <div class="admin-profile">
                                        <div class="admin-avatar">
                                            <%= (currentAdminFullName !=null && !currentAdminFullName.isBlank()) ?
                                                currentAdminFullName.substring(0, 1).toUpperCase() : "A" %>
                                        </div>
                                        <div class="admin-info">
                                            <strong>
                                                <%= currentAdminFullName %>
                                            </strong>
                                            <span>
                                                <%= currentAdminRoleTitle %>
                                            </span>
                                        </div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn"
                                        title="Đăng xuất khỏi hệ thống">
                                        <i class="bi bi-box-arrow-right"></i>
                                        <span>Đăng xuất</span>
                                    </a>
                                </div>
                            </header>


                            <section class="admin-content">

                                <div class="page-header">
                                    <div>
                                        <p class="page-subtitle">SHOPDUCK ADMIN</p>
                                        <h1>Quản lý khách hàng</h1>
                                        <span>Quản lý thông tin và hoạt động của khách hàng.</span>
                                    </div>
                                    <button class="btn-add-customer" id="openCustomerModal">
                                        <i class="bi bi-person-plus"></i>
                                        Thêm khách hàng
                                    </button>
                                </div>

                                <% String msg=request.getParameter("msg"); String err=request.getParameter("error"); if
                                    ("add_success".equals(msg)) { %>
                                    <div
                                        style="background:#ecfdf5;color:#065f46;border:1px solid #a7f3d0;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                        <i class="bi bi-check-circle-fill"></i> Thêm khách hàng mới thành công.
                                    </div>
                                    <% } else if ("update_success".equals(msg)) { %>
                                        <div
                                            style="background:#ecfdf5;color:#065f46;border:1px solid #a7f3d0;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                            <i class="bi bi-check-circle-fill"></i> Cập nhật thông tin khách hàng thành
                                            công.
                                        </div>
                                        <% } else if ("delete_success".equals(msg)) { %>
                                            <div
                                                style="background:#ecfdf5;color:#065f46;border:1px solid #a7f3d0;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                                <i class="bi bi-check-circle-fill"></i> Đã xóa khách hàng thành công.
                                            </div>
                                            <% } else if ("delete_failed".equals(err)) { %>
                                                <div
                                                    style="background:#fdecea;color:#611a15;border:1px solid #fca5a5;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                                    <i class="bi bi-exclamation-triangle-fill"></i> Không thể xóa khách
                                                    hàng này — có thể khách hàng đang có đơn hàng liên kết.
                                                </div>
                                                <% } else if ("add_failed".equals(err)) { %>
                                                    <div
                                                        style="background:#fdecea;color:#611a15;border:1px solid #fca5a5;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                                        <i class="bi bi-exclamation-triangle-fill"></i> Không thể thêm
                                                        khách hàng — email hoặc tên đăng nhập có thể đã tồn tại.
                                                    </div>
                                                    <% } else if ("update_failed".equals(err)) { %>
                                                        <div
                                                            style="background:#fdecea;color:#611a15;border:1px solid #fca5a5;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                                            <i class="bi bi-exclamation-triangle-fill"></i> Cập nhật
                                                            thất bại. Vui lòng kiểm tra lại thông tin.
                                                        </div>
                                                        <% } else if (err !=null && !err.isBlank()) { %>
                                                            <div
                                                                style="background:#fdecea;color:#611a15;border:1px solid #fca5a5;padding:12px 16px;border-radius:8px;margin-bottom:16px;display:flex;align-items:center;gap:8px;">
                                                                <i class="bi bi-exclamation-triangle-fill"></i> Có lỗi
                                                                xảy ra trong quá trình thao tác.
                                                            </div>
                                                            <% } %>

                                                                <!-- STATISTICS -->

                                                                <div class="customer-statistics">

                                                                    <div class="customer-stat-card">
                                                                        <div class="customer-stat-icon blue"><i
                                                                                class="bi bi-people"></i></div>
                                                                        <div>
                                                                            <span>Tổng khách hàng</span>
                                                                            <h3>${totalCustomers}</h3>
                                                                        </div>
                                                                    </div>

                                                                    <div class="customer-stat-card">
                                                                        <div class="customer-stat-icon green"><i
                                                                                class="bi bi-person-check"></i>
                                                                        </div>
                                                                        <div>
                                                                            <span>Đang hoạt động</span>
                                                                            <h3>${activeCustomers}</h3>
                                                                        </div>
                                                                    </div>


                                                                    <div class="customer-stat-card">
                                                                        <div class="customer-stat-icon red"><i
                                                                                class="bi bi-person-x"></i></div>
                                                                        <div>
                                                                            <span>Đã khóa</span>
                                                                            <h3>${lockedCustomers}</h3>
                                                                        </div>
                                                                    </div>

                                                                </div>


                                                                <!-- FILTER -->

                                                                <div class="customer-filter">

                                                                    <div class="filter-left">
                                                                        <button class="customer-filter-btn active"
                                                                            data-status="all">Tất cả</button>
                                                                        <button class="customer-filter-btn"
                                                                            data-status="active">Hoạt động</button>
                                                                        <button class="customer-filter-btn"
                                                                            data-status="locked">Đã khóa</button>
                                                                    </div>

                                                                    <div class="filter-right">
                                                                        <select id="customerSort">
                                                                            <option value="newest">Mới nhất</option>
                                                                            <option value="oldest">Cũ nhất</option>
                                                                            <option value="name">Tên A-Z</option>
                                                                        </select>
                                                                    </div>

                                                                </div>


                                                                <!-- CUSTOMER TABLE -->

                                                                <div class="customer-table-wrapper">

                                                                    <table class="customer-table">

                                                                        <thead>
                                                                            <tr>
                                                                                <th>Khách hàng</th>
                                                                                <th>Email</th>
                                                                                <th>Số điện thoại</th>
                                                                                <th>Đơn hàng</th>
                                                                                <th>Ngày tham gia</th>
                                                                                <th>Trạng thái</th>
                                                                                <th>Thao tác</th>
                                                                            </tr>
                                                                        </thead>

                                                                        <tbody id="customerTableBody">

                                                                            <% List<Customer> customers =
                                                                                (List<Customer>)
                                                                                    request.getAttribute("customers");

                                                                                    if (customers != null &&
                                                                                    !customers.isEmpty()) {

                                                                                    for (Customer customer : customers)
                                                                                    {
                                                                                    %>

                                                                                    <tr
                                                                                        data-status="<%= customer.getStatus() %>">

                                                                                        <td>
                                                                                            <div class="table-customer">
                                                                                                <div
                                                                                                    class="customer-avatar">
                                                                                                    <%= (customer.getFullName()
                                                                                                        !=null &&
                                                                                                        !customer.getFullName().trim().isEmpty())
                                                                                                        ?
                                                                                                        customer.getFullName().trim().substring(0,
                                                                                                        1).toUpperCase()
                                                                                                        : "K" %>
                                                                                                </div>
                                                                                                <div>
                                                                                                    <strong>
                                                                                                        <%= HtmlEscapeUtil.escapeHtml(customer.getFullName() != null ? customer.getFullName() : "Khách hàng") %>
                                                                                                    </strong>
                                                                                                    <span>
                                                                                                        <%= HtmlEscapeUtil.escapeHtml(customer.getEmail()) %>
                                                                                                    </span>
                                                                                                </div>
                                                                                            </div>
                                                                                        </td>

                                                                                        <td>
                                                                                            <%= HtmlEscapeUtil.escapeHtml(customer.getEmail()) %>
                                                                                        </td>
                                                                                        <td>
                                                                                            <%= HtmlEscapeUtil.escapeHtml(customer.getPhone()) %>
                                                                                        </td>
                                                                                        <td>
                                                                                            <button type="button"
                                                                                                class="btn-view-customer-orders"
                                                                                                data-id="<%= customer.getId() %>"
                                                                                                data-name="<%= HtmlEscapeUtil.escapeHtml(customer.getFullName()) %>"
                                                                                                title="Xem đơn hàng & sản phẩm đã mua"
                                                                                                style="background:#f3f4f6; border:1px solid #e5e7eb; color:#2563eb; font-weight:700; cursor:pointer; padding:4px 10px; border-radius:6px;">
                                                                                                <i
                                                                                                    class="bi bi-box-seam"></i>
                                                                                                <%= customer.getOrdersCount()
                                                                                                    %> đơn
                                                                                            </button>
                                                                                        </td>
                                                                                        <td>
                                                                                            <%= customer.getCreatedAt()
                                                                                                %>
                                                                                        </td>

                                                                                        <td>
                                                                                            <span
                                                                                                class="status <%= HtmlEscapeUtil.escapeHtml(customer.getStatus()) %>">
                                                                                                <%= HtmlEscapeUtil.escapeHtml(customer.getStatus()) %>
                                                                                            </span>
                                                                                        </td>

                                                                                        <td>
                                                                                            <div class="action-buttons">

                                                                                                <button type="button"
                                                                                                    class="btn-view-customer-orders"
                                                                                                    data-id="<%= customer.getId() %>"
                                                                                                    data-name="<%= HtmlEscapeUtil.escapeHtml(customer.getFullName()) %>"
                                                                                                    title="Xem đơn hàng & sản phẩm đã mua"
                                                                                                    style="background:#f0fdf4; color:#16a34a; border:1px solid #bbf7d0;">
                                                                                                    <i
                                                                                                        class="bi bi-bag-check"></i>
                                                                                                </button>

                                                                                                <button type="button"
                                                                                                    class="btn-view"
                                                                                                    data-id="<%= customer.getId() %>"
                                                                                                    data-name="<%= HtmlEscapeUtil.escapeHtml(customer.getFullName()) %>"
                                                                                                    data-email="<%= HtmlEscapeUtil.escapeHtml(customer.getEmail()) %>"
                                                                                                    data-phone="<%= HtmlEscapeUtil.escapeHtml(customer.getPhone()) %>"
                                                                                                    data-address="<%= HtmlEscapeUtil.escapeHtml(customer.getAddress()) %>"
                                                                                                    data-status="<%= HtmlEscapeUtil.escapeHtml(customer.getStatus()) %>"
                                                                                                    title="Xem">
                                                                                                    <i
                                                                                                        class="bi bi-eye"></i>
                                                                                                </button>

                                                                                                <button type="button"
                                                                                                    class="btn-edit"
                                                                                                    data-id="<%= customer.getId() %>"
                                                                                                    data-name="<%= HtmlEscapeUtil.escapeHtml(customer.getFullName()) %>"
                                                                                                    data-email="<%= HtmlEscapeUtil.escapeHtml(customer.getEmail()) %>"
                                                                                                    data-phone="<%= HtmlEscapeUtil.escapeHtml(customer.getPhone()) %>"
                                                                                                    data-address="<%= HtmlEscapeUtil.escapeHtml(customer.getAddress()) %>"
                                                                                                    data-status="<%= HtmlEscapeUtil.escapeHtml(customer.getStatus()) %>"
                                                                                                    title="Sửa">
                                                                                                    <i
                                                                                                        class="bi bi-pencil"></i>
                                                                                                </button>

                                                                                                <form method="post" action="<%= request.getContextPath() %>/admin/customers" style="display:inline;" onsubmit="return confirm('Bạn có chắc muốn xóa khách hàng này?')">
                                                                                                    <input type="hidden" name="action" value="delete">
                                                                                                    <input type="hidden" name="id" value="<%= customer.getId() %>">
                                                                                                    <button type="submit" class="btn-delete" title="Xóa" style="border:none;cursor:pointer;">
                                                                                                        <i class="bi bi-trash"></i>
                                                                                                    </button>
                                                                                                </form>

                                                                                            </div>
                                                                                        </td>

                                                                                    </tr>

                                                                                    <% } } else { %>

                                                                                        <tr>
                                                                                            <td colspan="7"
                                                                                                style="text-align: center;">
                                                                                                Chưa có
                                                                                                khách hàng nào</td>
                                                                                        </tr>

                                                                                        <% } %>

                                                                        </tbody>

                                                                    </table>

                                                                    <div class="no-result" id="noCustomerResult">
                                                                        <i class="bi bi-search"></i>
                                                                        <p>Không tìm thấy khách hàng.</p>
                                                                    </div>

                                                                </div>


                                                                <!-- PAGINATION -->

                                                                <div class="pagination">

                                                                    <button type="button" id="prevCustomerPage">
                                                                        <i class="bi bi-chevron-left"></i>
                                                                    </button>

                                                                    <div class="pagination-numbers"
                                                                        id="customerPaginationNumbers">
                                                                        <!-- JS render số trang ở đây -->
                                                                    </div>

                                                                    <button type="button" id="nextCustomerPage">
                                                                        <i class="bi bi-chevron-right"></i>
                                                                    </button>

                                                                </div>
                            </section>

                        </main>

                    </div>


                    <!-- ADD / EDIT / VIEW CUSTOMER MODAL -->

                    <div class="admin-modal" id="customerModal">

                        <div class="modal-content">

                            <div class="modal-header">
                                <h2 id="customerModalTitle">Thêm khách hàng</h2>
                                <button id="closeCustomerModal"><i class="bi bi-x-lg"></i></button>
                            </div>

                            <form id="customerForm" method="post"
                                action="${pageContext.request.contextPath}/admin/customers">

                                <input type="hidden" name="action" id="customerFormAction" value="add">
                                <input type="hidden" name="id" id="customerFormId" value="">

                                <div class="form-row">

                                    <div class="form-group">
                                        <label>Họ và tên</label>
                                        <input type="text" name="fullName" placeholder="Nhập họ và tên" required>
                                    </div>

                                    <div class="form-group">
                                        <label>Số điện thoại</label>
                                        <input type="text" name="phone" placeholder="Nhập số điện thoại" required>
                                    </div>

                                </div>

                                <div class="form-group">
                                    <label>Email</label>
                                    <input type="email" name="email" placeholder="Nhập email" required>
                                </div>

                                <div class="form-group" id="passwordGroup">
                                    <label>Mật khẩu</label>
                                    <input type="password" name="password"
                                        placeholder="Để trống nếu không đổi mật khẩu">
                                </div>

                                <div class="form-group">
                                    <label>Địa chỉ</label>
                                    <input type="text" name="address" placeholder="Nhập địa chỉ">
                                </div>

                                <div class="form-group">
                                    <label>Trạng thái</label>
                                    <select name="status">
                                        <option value="active">Hoạt động</option>
                                        <option value="locked">Đã khóa</option>
                                    </select>
                                </div>

                                <div class="modal-actions">
                                    <button type="button" class="btn-cancel" id="cancelCustomer">Hủy</button>
                                    <button type="submit" class="btn-save">Lưu khách hàng</button>
                                </div>

                            </form>

                        </div>

                    </div>


                    <!-- VIEW CUSTOMER ORDERS & PRODUCTS MODAL -->
                    <div class="admin-modal" id="customerOrdersModal">

                        <div class="modal-content"
                            style="max-width: 860px; max-height: 85vh; display: flex; flex-direction: column;">

                            <div class="modal-header">
                                <div>
                                    <p class="page-subtitle">SHOPDUCK ADMIN</p>
                                    <h2 id="customerOrdersModalTitle">Sản phẩm & Đơn hàng đã đặt</h2>
                                </div>
                                <button type="button" id="closeCustomerOrdersModal"><i class="bi bi-x-lg"></i></button>
                            </div>

                            <div id="customerOrdersBody" style="overflow-y: auto; padding: 20px; flex: 1;">
                                <!-- Rendered by JS -->
                            </div>

                            <div class="modal-actions"
                                style="border-top: 1px solid #eee; padding: 14px 20px; display: flex; justify-content: flex-end;">
                                <button type="button" class="btn-cancel" id="btnCancelCustomerOrders">Đóng</button>
                            </div>

                        </div>

                    </div>


                    <!-- ADMIN JS -->

                    <script src="${pageContext.request.contextPath}/js/admin.js"></script>
                    <script>
                        document.addEventListener("DOMContentLoaded", function () {

                            /* =====================================
                               GET ELEMENTS
                            ===================================== */

                            const searchInput = document.getElementById("customerSearch");
                            const filterButtons = document.querySelectorAll(".customer-filter-btn");
                            const sortSelect = document.getElementById("customerSort");
                            const tableBody = document.getElementById("customerTableBody");
                            const noResult = document.getElementById("noCustomerResult");

                            const customerModal = document.getElementById("customerModal");
                            const openModalButton = document.getElementById("openCustomerModal");
                            const closeModalButton = document.getElementById("closeCustomerModal");
                            const cancelButton = document.getElementById("cancelCustomer");
                            const customerForm = document.getElementById("customerForm");

                            const modalTitle = document.getElementById("customerModalTitle");
                            const formAction = document.getElementById("customerFormAction");
                            const formId = document.getElementById("customerFormId");
                            const saveButton = customerModal.querySelector(".btn-save");
                            const passwordInput = customerForm.elements["password"];

                            // Các phần tử phục vụ phân trang
                            const prevPageBtn = document.getElementById("prevCustomerPage");
                            const nextPageBtn = document.getElementById("nextCustomerPage");
                            const paginationNumbers = document.getElementById("customerPaginationNumbers");

                            const ROWS_PER_PAGE = 5;

                            let currentStatus = "all";
                            let currentPage = 1;

                            // Lưu lại toàn bộ dòng khách hàng gốc (chỉ lấy 1 lần khi load trang).
                            // Thứ tự trong mảng này được coi là "cũ nhất -> mới nhất" theo thứ tự server trả về.
                            const allRows = Array.from(tableBody.querySelectorAll("tr[data-status]"));


                            /* =====================================
                               LỌC + SẮP XẾP (chưa phân trang)
                            ===================================== */

                            function getFilteredSortedRows() {

                                const keyword = searchInput.value.toLowerCase().trim();

                                let rows = allRows.filter(function (row) {

                                    const rowText = row.innerText.toLowerCase();
                                    const status = row.dataset.status;

                                    const matchSearch = rowText.includes(keyword);
                                    const matchStatus =
                                        currentStatus === "all" ||
                                        status === currentStatus;

                                    return matchSearch && matchStatus;
                                });

                                const type = sortSelect.value;

                                if (type === "name") {

                                    rows = rows.slice().sort(function (a, b) {
                                        const nameA = a.querySelector(".table-customer strong").innerText.toLowerCase();
                                        const nameB = b.querySelector(".table-customer strong").innerText.toLowerCase();
                                        return nameA.localeCompare(nameB, "vi");
                                    });

                                } else if (type === "oldest") {

                                    // Giữ nguyên thứ tự gốc
                                    rows = rows.slice();

                                } else {

                                    // "newest" (mặc định): đảo ngược thứ tự gốc
                                    rows = rows.slice().reverse();
                                }

                                return rows;
                            }


                            /* =====================================
                               RENDER: ÁP DỤNG LỌC + SẮP XẾP + PHÂN TRANG
                            ===================================== */

                            function renderCustomers() {

                                const filtered = getFilteredSortedRows();
                                const totalPages = Math.max(1, Math.ceil(filtered.length / ROWS_PER_PAGE));

                                if (currentPage > totalPages) currentPage = totalPages;
                                if (currentPage < 1) currentPage = 1;

                                // Ẩn hết tất cả các dòng trước
                                allRows.forEach(function (row) {
                                    row.style.display = "none";
                                });

                                const start = (currentPage - 1) * ROWS_PER_PAGE;
                                const pageRows = filtered.slice(start, start + ROWS_PER_PAGE);

                                // Hiện đúng các dòng của trang hiện tại, theo đúng thứ tự đã lọc/sắp xếp
                                pageRows.forEach(function (row) {
                                    row.style.display = "";
                                    tableBody.appendChild(row);
                                });

                                noResult.style.display = filtered.length === 0 ? "block" : "none";

                                renderPagination(totalPages);
                            }


                            function renderPagination(totalPages) {

                                if (!paginationNumbers) return;

                                paginationNumbers.innerHTML = "";

                                for (let i = 1; i <= totalPages; i++) {
                                    if (totalPages <= 0) totalPages = 1;

                                    const btn = document.createElement("button");
                                    btn.type = "button";
                                    btn.textContent = i;

                                    if (i === currentPage) {
                                        btn.classList.add("active");
                                    }
                                    btn.setAttribute("title", "Chuyển đến trang " + i);

                                    btn.addEventListener("click", function () {
                                        currentPage = i;
                                        renderCustomers();
                                    });

                                    paginationNumbers.appendChild(btn);
                                }

                                if (prevPageBtn) prevPageBtn.disabled = currentPage === 1;
                                if (nextPageBtn) nextPageBtn.disabled = currentPage === totalPages;
                            }

                            // Nhãn phân biệt trang hiện tại rõ ràng
                            const pageIndicator = document.createElement("span");
                            pageIndicator.className = "pagination-page-indicator";
                            pageIndicator.innerHTML = '<i class="bi bi-people"></i> Trang <strong>' + currentPage + '</strong> / <strong>' + totalPages + '</strong>';
                            paginationNumbers.appendChild(pageIndicator);

                            if (prevPageBtn) prevPageBtn.disabled = currentPage <= 1;
                            if (nextPageBtn) nextPageBtn.disabled = currentPage >= totalPages;
                        }

                            /* =====================================
                               SEARCH / FILTER / SORT
                               (mỗi khi thay đổi, quay về trang 1 rồi render lại)
                            ===================================== */

                            searchInput.addEventListener("input", function () {
                            currentPage = 1;
                            renderCustomers();
                        });


                        filterButtons.forEach(function (button) {
                            button.addEventListener("click", function () {
                                filterButtons.forEach(function (btn) {
                                    btn.classList.remove("active");
                                });
                                button.classList.add("active");
                                currentStatus = button.dataset.status;
                                currentPage = 1;
                                renderCustomers();
                            });
                        });


                        sortSelect.addEventListener("change", function () {
                            currentPage = 1;
                            renderCustomers();
                        });


                        /* =====================================
                           PHÂN TRANG: NÚT TRƯỚC / SAU
                        ===================================== */

                        if (prevPageBtn) {
                            prevPageBtn.addEventListener("click", function () {
                                if (currentPage > 1) {
                                    currentPage--;
                                    renderCustomers();
                                }
                            });
                        }

                        if (nextPageBtn) {
                            nextPageBtn.addEventListener("click", function () {
                                currentPage++;
                                renderCustomers();
                            });
                        }


                        /* =====================================
                           FORM HELPERS
                        ===================================== */

                        function setFormReadonly(isReadonly) {

                            const elements = customerForm.querySelectorAll("input, select");

                            elements.forEach(function (el) {
                                if (el.type === "hidden") return;
                                if (el.tagName === "SELECT") {
                                    el.disabled = isReadonly;
                                } else {
                                    el.readOnly = isReadonly;
                                }
                            });

                        }

                        function fillCustomerForm(button) {

                            formId.value = button.dataset.id || "";
                            customerForm.elements["fullName"].value = button.dataset.name || "";
                            customerForm.elements["email"].value = button.dataset.email || "";
                            customerForm.elements["phone"].value = button.dataset.phone || "";
                            customerForm.elements["address"].value = button.dataset.address || "";
                            customerForm.elements["status"].value = button.dataset.status || "active";
                            passwordInput.value = "";

                        }


                        /* =====================================
                           OPEN MODAL: THÊM
                        ===================================== */

                        openModalButton.addEventListener("click", function () {

                            customerForm.reset();
                            formAction.value = "add";
                            formId.value = "";
                            modalTitle.textContent = "Thêm khách hàng";
                            passwordInput.required = true;
                            setFormReadonly(false);
                            saveButton.style.display = "";
                            customerModal.classList.add("show");

                        });


                        /* =====================================
                           OPEN MODAL: XEM
                        ===================================== */

                        document.querySelectorAll(".btn-view").forEach(function (button) {

                            button.addEventListener("click", function () {

                                fillCustomerForm(button);
                                formAction.value = "update";
                                modalTitle.textContent = "Xem khách hàng";
                                passwordInput.required = false;
                                setFormReadonly(true);
                                saveButton.style.display = "none";
                                customerModal.classList.add("show");

                            });

                        });


                        /* =====================================
                           OPEN MODAL: SỬA
                        ===================================== */

                        document.querySelectorAll(".btn-edit").forEach(function (button) {

                            button.addEventListener("click", function () {

                                fillCustomerForm(button);
                                formAction.value = "update";
                                modalTitle.textContent = "Sửa khách hàng";
                                passwordInput.required = false;
                                setFormReadonly(false);
                                saveButton.style.display = "";
                                customerModal.classList.add("show");

                            });

                        });


                        /* =====================================
                           CLOSE MODAL
                        ===================================== */

                        function closeCustomerModal() {
                            customerModal.classList.remove("show");
                        }

                        closeModalButton.addEventListener("click", closeCustomerModal);
                        cancelButton.addEventListener("click", closeCustomerModal);

                        customerModal.addEventListener("click", function (event) {
                            if (event.target === customerModal) {
                                closeCustomerModal();
                            }
                        });


                        /* =====================================
                           XEM ĐƠN HÀNG & SẢN PHẨM CỦA KHÁCH HÀNG
                        ===================================== */
                        const ordersModal = document.getElementById("customerOrdersModal");
                        const closeOrdersModalBtn = document.getElementById("closeCustomerOrdersModal");
                        const cancelOrdersBtn = document.getElementById("btnCancelCustomerOrders");
                        const ordersModalTitle = document.getElementById("customerOrdersModalTitle");
                        const ordersModalBody = document.getElementById("customerOrdersBody");

                        function closeOrdersModal() {
                            if (ordersModal) ordersModal.classList.remove("show");
                        }

                        if (closeOrdersModalBtn) closeOrdersModalBtn.addEventListener("click", closeOrdersModal);
                        if (cancelOrdersBtn) cancelOrdersBtn.addEventListener("click", closeOrdersModal);
                        if (ordersModal) {
                            ordersModal.addEventListener("click", function (e) {
                                if (e.target === ordersModal) closeOrdersModal();
                            });
                        }

                        document.addEventListener("click", function (event) {
                            const btn = event.target.closest(".btn-view-customer-orders");
                            if (!btn) return;

                            const customerId = btn.dataset.id;
                            const customerName = btn.dataset.name || "Khách hàng";

                            if (ordersModalTitle) {
                                ordersModalTitle.textContent = "Đơn hàng & Sản phẩm của: " + customerName;
                            }

                            if (ordersModalBody) {
                                ordersModalBody.innerHTML = '<div style="text-align:center; padding: 40px; color:#666;"><i class="bi bi-arrow-repeat" style="font-size:28px; display:inline-block; animation:spin 1s linear infinite;"></i><p style="margin-top:10px;">Đang tải danh sách đơn hàng & sản phẩm...</p></div>';
                            }

                            if (ordersModal) ordersModal.classList.add("show");

                            fetch("${pageContext.request.contextPath}/admin/customers?action=orders&customerId=" + customerId)
                                .then(function (res) { return res.json(); })
                                .then(function (orders) {
                                    if (!orders || orders.length === 0) {
                                        ordersModalBody.innerHTML =
                                            '<div style="text-align:center; padding: 50px 20px; color:#888;">' +
                                            '  <i class="bi bi-bag-x" style="font-size: 48px; color:#cbd5e1; margin-bottom: 12px; display:block;"></i>' +
                                            '  <h3 style="font-size:18px; color:#333; margin-bottom: 6px;">Chưa có đơn hàng nào</h3>' +
                                            '  <p style="font-size:14px;">Khách hàng này chưa phát sinh đơn hàng hoặc sản phẩm nào.</p>' +
                                            '</div>';
                                        return;
                                    }

                                    let html = '<div style="display:flex; flex-direction:column; gap:20px;">';

                                    orders.forEach(function (order) {
                                        let statusText = order.status;
                                        let statusBg = "background:#f3f4f6; color:#374151;";

                                        if (order.status === "pending") {
                                            statusText = "Chờ xử lý";
                                            statusBg = "background:#fef3c7; color:#b45309;";
                                        } else if (order.status === "shipping") {
                                            statusText = "Đang giao";
                                            statusBg = "background:#dbeafe; color:#1d4ed8;";
                                        } else if (order.status === "completed") {
                                            statusText = "Hoàn thành";
                                            statusBg = "background:#dcfce7; color:#15803d;";
                                        } else if (order.status === "cancelled") {
                                            statusText = "Đã hủy";
                                            statusBg = "background:#fee2e2; color:#b91c1c;";
                                        }

                                        const totalFormatted = Number(order.totalAmount).toLocaleString('vi-VN');

                                        html += '<div style="border: 1px solid #e5e7eb; border-radius: 10px; overflow: hidden; background: #fff; box-shadow: 0 1px 4px rgba(0,0,0,0.04);">' +
                                            '  <div style="display:flex; justify-content:space-between; align-items:center; background:#f9fafb; padding:12px 16px; border-bottom:1px solid #eee; flex-wrap:wrap; gap:8px;">' +
                                            '    <div>' +
                                            '      <span style="font-weight:700; color:#111; font-size:15px; margin-right:10px;">Mã đơn: #' + (order.code || '') + '</span>' +
                                            '      <span style="color:#666; font-size:13px;"><i class="bi bi-clock"></i> ' + (order.createdAt || '') + '</span>' +
                                            '    </div>' +
                                            '    <div style="display:flex; align-items:center; gap:10px;">' +
                                            '      <span style="display:inline-block; padding:3px 10px; border-radius:20px; font-size:12px; font-weight:700; ' + statusBg + '">' +
                                            statusText +
                                            '      </span>' +
                                            '      <span style="font-weight:800; color:#e11d48; font-size:15px;">' +
                                            totalFormatted + '₫' +
                                            '      </span>' +
                                            '    </div>' +
                                            '  </div>' +
                                            '  <div style="padding:12px 16px;">' +
                                            '    <table style="width:100%; border-collapse:collapse; font-size:13px;">' +
                                            '      <thead>' +
                                            '        <tr style="border-bottom:1px solid #eee; color:#6b7280; text-align:left;">' +
                                            '          <th style="padding:8px; width:60px;">Ảnh</th>' +
                                            '          <th style="padding:8px;">Sản phẩm</th>' +
                                            '          <th style="padding:8px; text-align:center;">Số lượng</th>' +
                                            '          <th style="padding:8px; text-align:right;">Đơn giá</th>' +
                                            '          <th style="padding:8px; text-align:right;">Thành tiền</th>' +
                                            '        </tr>' +
                                            '      </thead>' +
                                            '      <tbody>';

                                        if (order.items && order.items.length > 0) {
                                            order.items.forEach(function (item) {
                                                const imgSrc = item.productImage
                                                    ? "${pageContext.request.contextPath}/images/" + item.productImage
                                                    : "${pageContext.request.contextPath}/images/no-image.png";

                                                const priceFormatted = Number(item.price).toLocaleString('vi-VN');
                                                const subtotalFormatted = Number(item.subtotal).toLocaleString('vi-VN');

                                                html += '<tr style="border-bottom:1px dashed #f3f4f6;">' +
                                                    '  <td style="padding:8px;">' +
                                                    '    <img src="' + shopduckEscapeHtml(imgSrc) + '" alt="" style="width:48px; height:48px; object-fit:cover; border-radius:6px; border:1px solid #eee;" onerror="this.onerror=null;this.src=\'${pageContext.request.contextPath}/images/no-image.png\';">' +
                                                    '  </td>' +
                                                    '  <td style="padding:8px;">' +
                                                    '    <strong style="color:#111;">' + shopduckEscapeHtml(item.productName || '') + '</strong>' +
                                                    '  </td>' +
                                                    '  <td style="padding:8px; text-align:center;">' + Number(item.quantity || 0) + '</td>' +
                                                    '  <td style="padding:8px; text-align:right; color:#666;">' + priceFormatted + '₫</td>' +
                                                    '  <td style="padding:8px; text-align:right; font-weight:700; color:#111;">' + subtotalFormatted + '₫</td>' +
                                                    '</tr>';
                                            });
                                        }

                                        html += '      </tbody>' +
                                            '    </table>' +
                                            '    <div style="margin-top:10px; font-size:12px; color:#555; background:#fafafa; padding:8px 12px; border-radius:6px; display:flex; justify-content:space-between; flex-wrap:wrap; gap:6px;">' +
                                            '      <span><i class="bi bi-geo-alt"></i> Giao đến: ' + shopduckEscapeHtml(order.shippingAddress || 'Theo tài khoản') + '</span>' +
                                            '      <span><i class="bi bi-wallet2"></i> PT thanh toán: ' + shopduckEscapeHtml(order.paymentMethod || 'COD') + '</span>' +
                                            '    </div>' +
                                            '  </div>' +
                                            '</div>';
                                    });

                                    html += '</div>';
                                    ordersModalBody.innerHTML = html;
                                })
                                .catch(function (err) {
                                    console.error("Lỗi khi tải đơn hàng khách hàng:", err);
                                    ordersModalBody.innerHTML = '<div style="color:red; text-align:center; padding:30px;">Không thể tải dữ liệu đơn hàng. Vui lòng thử lại sau.</div>';
                                });
                        });


                        /* =====================================
                           CHẠY LẦN ĐẦU
                        ===================================== */

                        renderCustomers();

                        });</script>
                    <script
                        src="${pageContext.request.contextPath}/js/admin-notifications.js?v=<%= System.currentTimeMillis() %>"></script>

                </body>

                </html>