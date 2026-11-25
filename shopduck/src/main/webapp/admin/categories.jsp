<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý danh mục - ShopDuck</title>

    <!-- BOOTSTRAP ICONS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- ADMIN CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">
    <style>
        /* STATS CARDS */
        .category-stat-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 18px 20px;
            transition: all 0.25s ease;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
            position: relative;
            overflow: hidden;
        }
        .category-stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 24px -4px rgba(15, 23, 42, 0.1);
        }
        .cat-stat-total    { border-top: 4px solid #3b82f6; background: linear-gradient(135deg, #eff6ff 0%, #ffffff 65%); }
        .cat-stat-parent   { border-top: 4px solid #6366f1; background: linear-gradient(135deg, #eef2ff 0%, #ffffff 65%); }
        .cat-stat-child    { border-top: 4px solid #ec4899; background: linear-gradient(135deg, #fdf2f8 0%, #ffffff 65%); }
        .cat-stat-active   { border-top: 4px solid #10b981; background: linear-gradient(135deg, #f0fdf4 0%, #ffffff 65%); }
        .cat-stat-inactive { border-top: 4px solid #f59e0b; background: linear-gradient(135deg, #fffbeb 0%, #ffffff 65%); }

        .cat-stat-total h3    { color: #1d4ed8 !important; }
        .cat-stat-parent h3   { color: #4338ca !important; }
        .cat-stat-child h3    { color: #be185d !important; }
        .cat-stat-active h3   { color: #047857 !important; }
        .cat-stat-inactive h3 { color: #b45309 !important; }

        /* BADGES */
        .badge-parent {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            background: #eff6ff;
            color: #1d4ed8;
            font-size: 11.5px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            border: 1px solid #bfdbfe;
        }
        .badge-child {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            background: #fdf4ff;
            color: #a21caf;
            font-size: 11.5px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            border: 1px solid #f5d0fe;
        }
        .parent-tag {
            color: #64748b;
            font-size: 12px;
            margin-top: 3px;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        /* HIERARCHICAL ROWS */
        tr.row-parent {
            background: #ffffff;
        }
        tr.row-parent td {
            border-top: 2px solid #e2e8f0;
        }
        tr.row-child {
            background: #fafbfe;
        }
        tr.row-child:hover td {
            background: #f1f5f9 !important;
        }
        .child-indent {
            display: flex;
            align-items: center;
            gap: 8px;
            padding-left: 24px;
        }
        .child-elbow {
            color: #94a3b8;
            font-family: monospace;
            font-size: 15px;
            font-weight: bold;
            user-select: none;
        }
        .btn-add-sub {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 5px 10px;
            background: #fdf2f8;
            color: #be185d;
            border: 1px solid #fbcfe8;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-add-sub:hover {
            background: #ec4899;
            color: #ffffff;
            border-color: #ec4899;
            transform: translateY(-1px);
        }
    </style>
</head>

<body>
    <div class="admin-wrapper">

        <!-- ================= SIDEBAR (RBAC) ================= -->
        <jsp:include page="/admin/includes/sidebar.jsp">
            <jsp:param name="active" value="categories"/>
        </jsp:include>

        <!-- ================= MAIN ================= -->
        <main class="admin-main">

            <!-- HEADER -->
            <header class="admin-header">
                <div class="header-left">
                    <button class="sidebar-toggle" id="sidebarToggle" type="button">
                        <i class="bi bi-list"></i>
                    </button>
                    <div class="admin-search">
                        <i class="bi bi-search"></i>
                        <input type="text" id="categorySearch" placeholder="Tìm kiếm tên, mã danh mục...">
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

            <!-- ================= CONTENT ================= -->
            <section class="admin-content">

                <!-- PAGE HEADER -->
                <div class="page-header">
                    <div>
                        <p class="page-subtitle">SHOPDUCK ADMIN</p>
                        <h1>Quản lý danh mục sản phẩm</h1>
                        <span>Phân loại danh mục theo cây phân cấp (Danh mục lớn cha &amp; Danh mục con).</span>
                    </div>

                    <button class="btn-add-category" id="openCategoryModal" type="button">
                        <i class="bi bi-plus-lg"></i>
                        Thêm danh mục
                    </button>
                </div>

                <!-- ================= NOTIFICATIONS ================= -->
                <c:if test="${param.msg == 'added'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Đã thêm danh mục mới thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.msg == 'updated'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Cập nhật danh mục thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.msg == 'deleted'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Đã xóa danh mục thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.error == 'code_exists'}">
                    <div style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                        <span>Mã danh mục đã tồn tại trong hệ thống, vui lòng chọn mã khác!</span>
                    </div>
                </c:if>

                <!-- ================= STATISTICS ================= -->
                <div class="category-statistics" style="grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));">

                    <!-- TỔNG -->
                    <div class="category-stat-card cat-stat-total">
                        <div class="category-stat-icon blue">
                            <i class="bi bi-tags"></i>
                        </div>
                        <div>
                            <span>Tổng danh mục</span>
                            <h3>${categories.size()}</h3>
                        </div>
                    </div>

                    <!-- DANH MỤC LỚN (CHA) -->
                    <div class="category-stat-card cat-stat-parent">
                        <div class="category-stat-icon purple" style="background:#eff6ff; color:#2563eb;">
                            <i class="bi bi-diagram-3-fill"></i>
                        </div>
                        <div>
                            <span>Danh mục lớn (Cha)</span>
                            <h3>${parentCategoryCount}</h3>
                        </div>
                    </div>

                    <!-- DANH MỤC CON -->
                    <div class="category-stat-card cat-stat-child">
                        <div class="category-stat-icon orange" style="background:#fdf4ff; color:#c026d3;">
                            <i class="bi bi-arrow-return-right"></i>
                        </div>
                        <div>
                            <span>Danh mục con</span>
                            <h3>${subCategoryCount}</h3>
                        </div>
                    </div>

                    <!-- ACTIVE -->
                    <div class="category-stat-card cat-stat-active">
                        <div class="category-stat-icon green">
                            <i class="bi bi-check-circle"></i>
                        </div>
                        <div>
                            <span>Đang hoạt động</span>
                            <h3>${activeCategoryCount}</h3>
                        </div>
                    </div>

                    <!-- INACTIVE -->
                    <div class="category-stat-card cat-stat-inactive">
                        <div class="category-stat-icon red">
                            <i class="bi bi-x-circle"></i>
                        </div>
                        <div>
                            <span>Ngừng hoạt động</span>
                            <h3>${inactiveCategoryCount}</h3>
                        </div>
                    </div>

                </div>

                <!-- ================= FILTER ================= -->
                <div class="category-filter" style="margin-bottom: 20px;">
                    <div class="filter-left" style="display: flex; gap: 8px; flex-wrap: wrap; align-items: center; width: 100%;">
                        <button class="category-filter-btn active" type="button" data-filter="all">
                            Tất cả danh mục con
                        </button>

                        <!-- HIỂN THỊ TRỰC TIẾP TÊN CÁC DANH MỤC LỚN (Áo nam, Quần nam, Giày,...) -->
                        <c:forEach var="pCat" items="${parentCategories}">
                            <button class="category-filter-btn" type="button" data-filter="parent_${pCat.id}">
                                <i class="bi bi-folder2-open"></i> <c:out value="${pCat.name}" />
                            </button>
                        </c:forEach>

                        <span style="display:inline-block; width:1px; height:24px; background:#e2e8f0; margin:0 4px;"></span>

                        <button class="category-filter-btn" type="button" data-filter="active">
                            <i class="bi bi-check-circle"></i> Hoạt động
                        </button>
                        <button class="category-filter-btn" type="button" data-filter="inactive">
                            <i class="bi bi-x-circle"></i> Ngừng hoạt động
                        </button>

                        <button class="category-filter-btn" type="button" data-filter="only_parents" style="margin-left: auto; background: #f8fafc; border-color: #cbd5e1; color: #475569;">
                            <i class="bi bi-folder-fill"></i> Quản lý danh mục lớn
                        </button>
                    </div>
                </div>

                <!-- ================= TABLE ================= -->
                <div class="category-table-wrapper">
                    <table class="category-table">
                        <thead>
                            <tr>
                                <th>Mã danh mục</th>
                                <th>Tên danh mục con</th>
                                <th>Thuộc danh mục lớn</th>
                                <th>Mô tả</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>

                        <tbody id="categoryTableBody">
                            <c:choose>
                                <c:when test="${not empty categories}">
                                    <c:forEach var="category" items="${categories}">
                                        <tr class="${category.parentId != null && category.parentId > 0 ? 'row-child' : 'row-parent'}"
                                            style="${category.parentId != null && category.parentId > 0 ? '' : 'display: none;'}"
                                            data-id="<c:out value='${category.id}' />"
                                            data-code="<c:out value='${category.code}' />"
                                            data-name="<c:out value='${category.name}' />"
                                            data-description="<c:out value='${category.description}' />"
                                            data-status="<c:out value='${category.status}' />"
                                            data-parent-id="<c:out value='${category.parentId != null ? category.parentId : ""}' />"
                                            data-parent-name="<c:out value='${category.parentName != null ? category.parentName : ""}' />"
                                            data-level="${category.parentId != null && category.parentId > 0 ? 'child' : 'parent'}">

                                            <td>
                                                <strong style="font-family: monospace; color:#1e293b;">
                                                    <c:out value="${category.code}" />
                                                </strong>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${category.parentId != null && category.parentId > 0}">
                                                        <div class="table-category">
                                                            <div class="category-icon" style="background:#fdf4ff; color:#a21caf; width:36px; height:36px; font-size:16px; border-radius:9px;">
                                                                <i class="bi bi-tag-fill"></i>
                                                            </div>
                                                            <div>
                                                                <strong style="display:block; font-size:14px; color:#0f172a;">
                                                                    <c:out value="${category.name}" />
                                                                </strong>
                                                            </div>
                                                        </div>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="table-category">
                                                            <div class="category-icon" style="background:#eff6ff; color:#2563eb; width:38px; height:38px; font-size:17px; border-radius:10px;">
                                                                <i class="bi bi-folder-fill"></i>
                                                            </div>
                                                            <div>
                                                                <strong style="display:block; font-size:14.5px; color:#0f172a; font-weight:700;">
                                                                    <c:out value="${category.name}" />
                                                                </strong>
                                                            </div>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${category.parentId != null && category.parentId > 0}">
                                                        <span class="badge-parent" style="background:#eff6ff; color:#1d4ed8; font-size:12px; font-weight:700; padding:4px 10px; border-radius:999px; border:1px solid #bfdbfe;">
                                                            <i class="bi bi-folder-fill"></i> <c:out value="${category.parentName}" default="Danh mục lớn" />
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge-parent" style="background:#fef3c7; color:#b45309; border-color:#fde68a;">
                                                            <i class="bi bi-star-fill"></i> Danh mục gốc (Lớn)
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty category.description}">
                                                        <c:out value="${category.description}" />
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span style="color:#94a3b8; font-style:italic;">Chưa có mô tả</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${category.status == 'active'}">
                                                        <span class="status active">Hoạt động</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status inactive">Ngừng hoạt động</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td>
                                                <div class="action-buttons">
                                                    <c:if test="${category.parentId == null || category.parentId == 0}">
                                                        <button class="btn-add-sub" type="button" title="Thêm danh mục con vào đây"
                                                            data-parent-id="<c:out value='${category.id}' />"
                                                            data-parent-name="<c:out value='${category.name}' />">
                                                            <i class="bi bi-plus-circle-fill"></i> + Thêm con
                                                        </button>
                                                    </c:if>

                                                    <button class="btn-view" type="button" title="Xem chi tiết"
                                                        data-id="<c:out value='${category.id}' />"
                                                        data-code="<c:out value='${category.code}' />"
                                                        data-name="<c:out value='${category.name}' />"
                                                        data-description="<c:out value='${category.description}' />"
                                                        data-status="<c:out value='${category.status}' />"
                                                        data-parent-id="<c:out value='${category.parentId != null ? category.parentId : ""}' />"
                                                        data-parent-name="<c:out value='${category.parentName != null ? category.parentName : ""}' />">
                                                        <i class="bi bi-eye"></i>
                                                    </button>

                                                    <button class="btn-edit" type="button" title="Sửa danh mục"
                                                        data-id="<c:out value='${category.id}' />"
                                                        data-code="<c:out value='${category.code}' />"
                                                        data-name="<c:out value='${category.name}' />"
                                                        data-description="<c:out value='${category.description}' />"
                                                        data-status="<c:out value='${category.status}' />"
                                                        data-parent-id="<c:out value='${category.parentId != null ? category.parentId : ""}' />"
                                                        data-parent-name="<c:out value='${category.parentName != null ? category.parentName : ""}' />">
                                                        <i class="bi bi-pencil"></i>
                                                    </button>

                                                    <button class="btn-delete" type="button" title="Xóa"
                                                        data-id="<c:out value='${category.id}' />"
                                                        data-name="<c:out value='${category.name}' />">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr id="emptyCategoryRow">
                                        <td colspan="6" style="text-align:center; padding:30px;">
                                            Chưa có danh mục nào.
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>

                    <!-- KHÔNG TÌM THẤY -->
                    <div class="no-result" id="noCategoryResult" style="display:none;">
                        <i class="bi bi-search"></i>
                        <p>Không tìm thấy danh mục phù hợp.</p>
                    </div>
                </div>

            </section>
        </main>
    </div>

    <!-- =====================================
         MODAL THÊM / SỬA DANH MỤC
    ====================================== -->
    <div class="admin-modal" id="categoryModal">
        <div class="modal-content" style="max-width: 520px;">

            <div class="modal-header">
                <h2 id="categoryModalTitle">Thêm danh mục</h2>
                <button type="button" id="closeCategoryModal">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <form id="categoryForm" method="post" action="${pageContext.request.contextPath}/admin/categories">
                <input type="hidden" name="action" id="categoryFormAction" value="add">
                <input type="hidden" name="id" id="categoryId">

                <!-- CHỌN DANH MỤC CHA (DANH MỤC LỚN) -->
                <div class="form-group">
                    <label for="categoryParentId">
                        Thuộc danh mục lớn (Danh mục cha)
                    </label>
                    <select name="parentId" id="categoryParentId" style="width:100%; padding:10px 14px; border:1px solid #cbd5e1; border-radius:8px; font-size:14px; background:#fff;">
                        <option value="">-- (Không có) Đây là Danh mục lớn (Danh mục gốc) --</option>
                        <c:forEach var="pCat" items="${parentCategories}">
                            <option value="${pCat.id}">Danh mục lớn: ${pCat.name} (${pCat.code})</option>
                        </c:forEach>
                    </select>
                    <small style="display:block; color:#64748b; font-size:12px; margin-top:4px;">
                        Để trống nếu muốn tạo danh mục lớn/cha. Chọn 1 danh mục cha để tạo danh mục con.
                    </small>
                </div>

                <!-- MÃ -->
                <div class="form-group">
                    <label>Mã danh mục <span style="color:red;">*</span></label>
                    <input type="text" name="code" id="categoryCode" placeholder="VD: DM008, AONAM01" required>
                </div>

                <!-- TÊN -->
                <div class="form-group">
                    <label>Tên danh mục <span style="color:red;">*</span></label>
                    <input type="text" name="name" id="categoryName" placeholder="VD: Áo polo, Quần jean, Giày thể thao..." required>
                </div>

                <!-- MÔ TẢ -->
                <div class="form-group">
                    <label>Mô tả danh mục</label>
                    <textarea name="description" id="categoryDescription" rows="3" placeholder="Nhập mô tả ngắn gọn về danh mục..."></textarea>
                </div>

                <!-- TRẠNG THÁI -->
                <div class="form-group">
                    <label>Trạng thái</label>
                    <select name="status" id="categoryStatus" required style="width:100%; padding:10px 14px; border:1px solid #cbd5e1; border-radius:8px; font-size:14px; background:#fff;">
                        <option value="active">Đang hoạt động</option>
                        <option value="inactive">Ngừng hoạt động</option>
                    </select>
                </div>

                <!-- BUTTON -->
                <div class="modal-actions">
                    <button type="button" class="btn-cancel" id="cancelCategory">Hủy</button>
                    <button type="submit" class="btn-save">
                        <i class="bi bi-check-lg"></i> Lưu danh mục
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- =====================================
         MODAL XEM CHI TIẾT
    ====================================== -->
    <div class="admin-modal" id="viewCategoryModal">
        <div class="modal-content" style="max-width: 480px;">
            <div class="modal-header">
                <h2>Chi tiết danh mục</h2>
                <button type="button" id="closeViewCategoryModal">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <div class="category-detail" style="padding: 20px 24px; display:flex; flex-direction:column; gap:12px;">
                <p><strong>Mã danh mục:</strong> <span id="viewCategoryCode" style="font-family:monospace; font-weight:700; color:#b45309;"></span></p>
                <p><strong>Tên danh mục:</strong> <span id="viewCategoryName" style="font-weight:600;"></span></p>
                <p><strong>Phân loại cấp:</strong> <span id="viewCategoryLevel"></span></p>
                <p><strong>Danh mục lớn (Cha):</strong> <span id="viewCategoryParent" style="color:#2563eb; font-weight:600;"></span></p>
                <p><strong>Mô tả:</strong> <span id="viewCategoryDescription"></span></p>
                <p><strong>Trạng thái:</strong> <span id="viewCategoryStatus"></span></p>
            </div>

            <div class="modal-actions">
                <button type="button" class="btn-cancel" id="closeViewCategoryButton">Đóng</button>
            </div>
        </div>
    </div>

    <!-- JAVASCRIPT -->
    <script src="${pageContext.request.contextPath}/js/admin.js"></script>
    <script src="${pageContext.request.contextPath}/js/categories.js?v=<%= System.currentTimeMillis() %>"></script>
</body>
</html>
