<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý nhà cung cấp - ShopDuck</title>

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- Admin CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css?v=20261027_v2">
    <style>
        .supplier-contact {
            display: flex;
            flex-direction: column;
            gap: 2px;
            font-size: 13px;
        }
        .supplier-contact span {
            color: #64748b;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        .supplier-contact strong {
            color: #0f172a;
        }
    </style>
</head>

<body data-context-path="${pageContext.request.contextPath}">
    <div class="admin-wrapper">

        <!-- ================= SIDEBAR ================= -->
        <jsp:include page="/admin/includes/sidebar.jsp">
            <jsp:param name="active" value="suppliers"/>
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
                        <input type="text" id="supplierSearch" placeholder="Tìm kiếm tên, mã, người liên hệ, SĐT...">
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

            <!-- CONTENT -->
            <section class="admin-content">

                <!-- PAGE HEADER -->
                <div class="page-header">
                    <div>
                        <p class="page-subtitle">SHOPDUCK ADMIN</p>
                        <h1>Quản lý nhà cung cấp</h1>
                        <span>Quản lý đối tác cung ứng hàng hóa, thông tin liên hệ và nguồn gốc sản phẩm.</span>
                    </div>

                    <div style="display: flex; align-items: center; gap: 10px;">
                        <a href="${pageContext.request.contextPath}/admin/inventory?openImportModal=true" 
                           class="btn-import-new-header" 
                           style="background: linear-gradient(135deg, #f59e0b, #d97706); color: #fff; text-decoration: none; display: inline-flex; align-items: center; gap: 6px; padding: 10px 18px; border-radius: 8px; font-weight: 600; box-shadow: 0 4px 12px rgba(245, 158, 11, 0.3);">
                            <i class="bi bi-box-seam-fill"></i>
                            Nhập mặt hàng mới từ NCC
                        </a>
                        <button class="btn-add-category" id="openSupplierModal" type="button" style="background:#2563eb; color:#fff; display:inline-flex; align-items:center; gap:6px; padding:10px 18px; border-radius:8px; border:none; font-weight:600; cursor:pointer;">
                            <i class="bi bi-plus-lg"></i>
                            Thêm nhà cung cấp
                        </button>
                    </div>
                </div>

                <!-- ALERTS -->
                <c:if test="${param.msg == 'added'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Thêm nhà cung cấp mới thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.msg == 'updated'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Cập nhật nhà cung cấp thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.msg == 'deleted'}">
                    <div style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                        <span>Đã xóa nhà cung cấp thành công!</span>
                    </div>
                </c:if>
                <c:if test="${param.error == 'code_exists'}">
                    <div style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                        <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                        <span>Mã nhà cung cấp đã tồn tại trong hệ thống!</span>
                    </div>
                </c:if>

                <!-- STATISTICS -->
                <div class="category-statistics" style="grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); margin-bottom: 24px;">
                    <div class="category-stat-card">
                        <div class="category-stat-icon blue">
                            <i class="bi bi-truck"></i>
                        </div>
                        <div>
                            <span>Tổng nhà cung cấp</span>
                            <h3>${totalSuppliers}</h3>
                        </div>
                    </div>

                    <div class="category-stat-card">
                        <div class="category-stat-icon green">
                            <i class="bi bi-patch-check-fill"></i>
                        </div>
                        <div>
                            <span>Đang hợp tác</span>
                            <h3>${activeSuppliers}</h3>
                        </div>
                    </div>

                    <div class="category-stat-card">
                        <div class="category-stat-icon red">
                            <i class="bi bi-pause-circle-fill"></i>
                        </div>
                        <div>
                            <span>Tạm ngưng hợp tác</span>
                            <h3>${inactiveSuppliers}</h3>
                        </div>
                    </div>
                </div>

                <!-- FILTER -->
                <div class="category-filter">
                    <div class="filter-left">
                        <button class="category-filter-btn active" type="button" data-status="all">
                            Tất cả
                        </button>
                        <button class="category-filter-btn" type="button" data-status="active">
                            Đang hợp tác
                        </button>
                        <button class="category-filter-btn" type="button" data-status="inactive">
                            Tạm ngưng
                        </button>
                    </div>
                </div>

                <!-- TABLE -->
                <div class="category-table-wrapper">
                    <table class="category-table">
                        <thead>
                            <tr>
                                <th>Mã NCC</th>
                                <th>Tên nhà cung cấp</th>
                                <th>Người liên hệ</th>
                                <th>Thông tin liên lạc</th>
                                <th>Địa chỉ</th>
                                <th>Số SP</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>

                        <tbody id="supplierTableBody">
                            <c:choose>
                                <c:when test="${not empty suppliers}">
                                    <c:forEach var="s" items="${suppliers}">
                                        <tr data-id="${s.id}"
                                            data-code="${s.code}"
                                            data-name="${s.name}"
                                            data-contact="${s.contactName}"
                                            data-phone="${s.phone}"
                                            data-email="${s.email}"
                                            data-address="${s.address}"
                                            data-notes="${s.notes}"
                                            data-status="${s.status}">

                                            <td>
                                                <strong style="color: #0284c7; font-family: monospace; font-size:13.5px;">
                                                    <c:out value="${s.code}" />
                                                </strong>
                                            </td>

                                            <td>
                                                <div class="table-category">
                                                    <div class="category-icon" style="background:#f0fdf4; color:#16a34a;">
                                                        <i class="bi bi-building"></i>
                                                    </div>
                                                    <div>
                                                        <strong style="display:block; font-size:14px;"><c:out value="${s.name}" /></strong>
                                                        <span style="color:#64748b; font-size:12px;">
                                                            <fmt:formatDate value="${s.createdAt}" pattern="dd/MM/yyyy" />
                                                        </span>
                                                    </div>
                                                </div>
                                            </td>

                                            <td>
                                                <strong><c:out value="${not empty s.contactName ? s.contactName : '---'}" /></strong>
                                            </td>

                                            <td>
                                                <div class="supplier-contact">
                                                    <c:if test="${not empty s.phone}">
                                                        <span><i class="bi bi-telephone-fill" style="color:#10b981; font-size:11px;"></i> <c:out value="${s.phone}" /></span>
                                                    </c:if>
                                                    <c:if test="${not empty s.email}">
                                                        <span><i class="bi bi-envelope-fill" style="color:#3b82f6; font-size:11px;"></i> <c:out value="${s.email}" /></span>
                                                    </c:if>
                                                </div>
                                            </td>

                                            <td>
                                                <span style="font-size:13px; color:#475569;">
                                                    <c:out value="${not empty s.address ? s.address : '---'}" />
                                                </span>
                                            </td>

                                            <td>
                                                <span style="background:#e0f2fe; color:#0369a1; font-weight:700; font-size:12px; padding:3px 9px; border-radius:999px;">
                                                    ${s.productCount} SP
                                                </span>
                                            </td>

                                            <td>
                                                <c:choose>
                                                    <c:when test="${s.status == 'active'}">
                                                        <span class="status active">Đang hợp tác</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="status inactive">Tạm ngưng</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>

                                            <td>
                                                <div class="action-buttons" style="display: flex; align-items: center; gap: 6px; flex-wrap: wrap;">
                                                    <a href="${pageContext.request.contextPath}/admin/inventory?openImportModal=true&supplierId=${s.id}" 
                                                       class="btn-import-ncc" 
                                                       title="Nhập mặt hàng mới riêng từ nhà cung cấp này"
                                                       style="background: #fef3c7; color: #b45309; border: 1px solid #fde68a; padding: 5px 9px; border-radius: 6px; font-size: 12px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 4px;">
                                                        <i class="bi bi-box-arrow-in-down"></i> Nhập hàng mới
                                                    </a>

                                                    <button type="button" class="btn-supplier-color-stock" 
                                                       title="Xem mặt hàng & Nhập thêm số lượng theo từng màu từ NCC này"
                                                       onclick="openSupplierStockModal(${s.id}, '<c:out value="${s.name}" />', '${s.code}')"
                                                       style="background: #e0f2fe; color: #0284c7; border: 1px solid #bae6fd; padding: 5px 9px; border-radius: 6px; font-size: 12px; font-weight: 600; cursor: pointer; display: inline-flex; align-items: center; gap: 4px;">
                                                        <i class="bi bi-boxes"></i> Nhập theo màu
                                                    </button>

                                                    <button class="btn-view view-supplier-btn" type="button" title="Xem chi tiết"
                                                        data-id="${s.id}" data-code="${s.code}" data-name="${s.name}"
                                                        data-contact="${s.contactName}" data-phone="${s.phone}"
                                                        data-email="${s.email}" data-address="${s.address}"
                                                        data-notes="${s.notes}" data-status="${s.status}" data-count="${s.productCount}">
                                                        <i class="bi bi-eye"></i>
                                                    </button>

                                                    <button class="btn-edit edit-supplier-btn" type="button" title="Sửa thông tin"
                                                        data-id="${s.id}" data-code="${s.code}" data-name="${s.name}"
                                                        data-contact="${s.contactName}" data-phone="${s.phone}"
                                                        data-email="${s.email}" data-address="${s.address}"
                                                        data-notes="${s.notes}" data-status="${s.status}">
                                                        <i class="bi bi-pencil"></i>
                                                    </button>

                                                    <button class="btn-delete delete-supplier-btn" type="button" title="Xóa nhà cung cấp"
                                                        data-id="${s.id}" data-name="${s.name}">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="8" style="text-align:center; padding:30px;">
                                            Chưa có nhà cung cấp nào trong hệ thống.
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>

                    <div class="no-result" id="noSupplierResult" style="display:none;">
                        <i class="bi bi-search"></i>
                        <p>Không tìm thấy nhà cung cấp nào phù hợp.</p>
                    </div>
                </div>

            </section>
        </main>
    </div>

    <!-- =====================================
         MODAL THÊM / SỬA NHÀ CUNG CẤP
    ====================================== -->
    <div class="admin-modal" id="supplierModal">
        <div class="modal-content" style="max-width: 540px;">
            <div class="modal-header">
                <h2 id="supplierModalTitle">Thêm nhà cung cấp</h2>
                <button type="button" id="closeSupplierModal">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <form id="supplierForm" method="post" action="${pageContext.request.contextPath}/admin/suppliers">
                <input type="hidden" name="action" id="supplierAction" value="add">
                <input type="hidden" name="id" id="supplierId">

                <div style="display:grid; grid-template-columns: 1fr 2fr; gap:12px;">
                    <div class="form-group">
                        <label>Mã NCC <span style="color:red;">*</span></label>
                        <input type="text" name="code" id="supCode" placeholder="VD: NCC005" required>
                    </div>
                    <div class="form-group">
                        <label>Tên nhà cung cấp <span style="color:red;">*</span></label>
                        <input type="text" name="name" id="supName" placeholder="VD: Xưởng may Hưng Thịnh" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px;">
                    <div class="form-group">
                        <label>Người đại diện liên hệ</label>
                        <input type="text" name="contactName" id="supContact" placeholder="Họ và tên người liên hệ">
                    </div>
                    <div class="form-group">
                        <label>Số điện thoại</label>
                        <input type="text" name="phone" id="supPhone" placeholder="VD: 0912345678">
                    </div>
                </div>

                <div class="form-group">
                    <label>Email liên hệ</label>
                    <input type="email" name="email" id="supEmail" placeholder="VD: supplier@domain.com">
                </div>

                <div class="form-group">
                    <label>Địa chỉ văn phòng / Kho hàng</label>
                    <input type="text" name="address" id="supAddress" placeholder="Số nhà, đường, quận/huyện, tỉnh/TP">
                </div>

                <div class="form-group">
                    <label>Ghi chú / Thỏa thuận</label>
                    <textarea name="notes" id="supNotes" rows="2" placeholder="Ghi chú về mặt hàng cung cấp, chính sách công nợ..."></textarea>
                </div>

                <div class="form-group">
                    <label>Trạng thái</label>
                    <select name="status" id="supStatus" style="width:100%; padding:10px 14px; border:1px solid #cbd5e1; border-radius:8px; font-size:14px; background:#fff;">
                        <option value="active">Đang hợp tác</option>
                        <option value="inactive">Tạm ngưng hợp tác</option>
                    </select>
                </div>

                <div class="modal-actions">
                    <button type="button" class="btn-cancel" id="cancelSupplierBtn">Hủy</button>
                    <button type="submit" class="btn-save" style="background:#2563eb; color:#fff;">
                        <i class="bi bi-check-lg"></i> Lưu nhà cung cấp
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- =====================================
         MODAL XEM CHI TIẾT NHÀ CUNG CẤP
    ====================================== -->
    <div class="admin-modal" id="viewSupplierModal">
        <div class="modal-content" style="max-width: 500px;">
            <div class="modal-header">
                <h2>Chi tiết nhà cung cấp</h2>
                <button type="button" id="closeViewSupplierModal">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <div style="padding: 20px 24px; display:flex; flex-direction:column; gap:12px; font-size:14px;">
                <p><strong>Mã nhà cung cấp:</strong> <span id="vSupCode" style="color:#0284c7; font-family:monospace; font-weight:700;"></span></p>
                <p><strong>Tên nhà cung cấp:</strong> <span id="vSupName" style="font-weight:600;"></span></p>
                <p><strong>Người đại diện:</strong> <span id="vSupContact"></span></p>
                <p><strong>Điện thoại:</strong> <span id="vSupPhone"></span></p>
                <p><strong>Email:</strong> <span id="vSupEmail"></span></p>
                <p><strong>Địa chỉ:</strong> <span id="vSupAddress"></span></p>
                <p><strong>Số SP đang liên kết:</strong> <span id="vSupCount" style="color:#2563eb; font-weight:700;"></span></p>
                <p><strong>Ghi chú:</strong> <span id="vSupNotes"></span></p>
                <p><strong>Trạng thái:</strong> <span id="vSupStatus"></span></p>
            </div>

            <div class="modal-actions">
                <button type="button" class="btn-cancel" id="closeViewSupplierBtn">Đóng</button>
            </div>
        </div>
    </div>

    <!-- =====================================
         MODAL QUẢN LÝ TỒN KHO & NHẬP HÀNG THEO MÀU CỦA NCC
    ====================================== -->
    <div class="admin-modal" id="supplierStockModal">
        <div class="modal-content" style="max-width: 720px; width: 90%;">
            <div class="modal-header">
                <div>
                    <h2 id="supplierStockModalTitle" style="font-size: 18px; display: flex; align-items: center; gap: 8px;">
                        <i class="bi bi-boxes" style="color: #0284c7;"></i> Tồn kho & Nhập hàng theo màu
                    </h2>
                    <span id="supplierStockModalSub" style="font-size: 12.5px; color: #64748b;">Nhà cung cấp: <b></b></span>
                </div>
                <button type="button" onclick="closeSupplierStockModal()" style="background: none; border: none; font-size: 18px; color: #64748b; cursor: pointer;">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <div style="padding: 20px; max-height: 70vh; overflow-y: auto;">
                <div id="supplierStockLoading" style="text-align: center; padding: 30px; color: #64748b;">
                    <i class="bi bi-hourglass-split" style="font-size: 24px; display: block; margin-bottom: 8px;"></i>
                    Đang tải danh sách mặt hàng của nhà cung cấp...
                </div>

                <div id="supplierStockList" style="display: flex; flex-direction: column; gap: 16px;">
                    <!-- Rendered by Javascript -->
                </div>
            </div>

            <div class="modal-actions" style="padding: 14px 20px; border-top: 1px solid #e2e8f0; display: flex; justify-content: flex-end; gap: 10px;">
                <button type="button" class="btn-cancel" onclick="closeSupplierStockModal()">Đóng</button>
            </div>
        </div>
    </div>

    <!-- JAVASCRIPT -->
    <script src="${pageContext.request.contextPath}/js/admin.js"></script>
    <script src="${pageContext.request.contextPath}/js/suppliers.js?v=<%= System.currentTimeMillis() %>"></script>
    <script>
    function openSupplierStockModal(supId, supName, supCode) {
        document.getElementById('supplierStockModalSub').innerHTML = 'Nhà cung cấp: <b style="color:#0284c7;">' + supName + ' (' + supCode + ')</b>';
        const modal = document.getElementById('supplierStockModal');
        const listDiv = document.getElementById('supplierStockList');
        const loadingDiv = document.getElementById('supplierStockLoading');

        modal.classList.add('show');
        loadingDiv.style.display = 'block';
        listDiv.innerHTML = '';

        fetch('${pageContext.request.contextPath}/admin/suppliers?action=getSupplierInventory&supplierId=' + supId)
            .then(res => res.json())
            .then(products => {
                loadingDiv.style.display = 'none';
                if (!products || products.length === 0) {
                    listDiv.innerHTML = '<div style="text-align:center; padding:30px; color:#64748b;"><i class="bi bi-box-seam" style="font-size:32px; display:block; margin-bottom:8px;"></i>Nhà cung cấp này chưa có sản phẩm nào được gán trong kho.<br><a href="${pageContext.request.contextPath}/admin/inventory?openImportModal=true&supplierId=' + supId + '" style="color:#2563eb; font-weight:600; text-decoration:underline; margin-top:8px; display:inline-block;">+ Bấm vào đây để nhập mặt hàng mới từ NCC này</a></div>';
                    return;
                }

                products.forEach(p => {
                    const card = document.createElement('div');
                    card.style.cssText = 'border: 1px solid #e2e8f0; border-radius: 10px; padding: 14px; background: #f8fafc;';

                    let colorsHtml = '';
                    if (p.colors && p.colors.length > 0) {
                        colorsHtml = '<form method="POST" action="${pageContext.request.contextPath}/admin/suppliers" style="margin-top: 10px;">' +
                            '<input type="hidden" name="action" value="restockSupplierColor">' +
                            '<input type="hidden" name="supplierId" value="' + supId + '">' +
                            '<input type="hidden" name="productId" value="' + p.id + '">' +
                            '<div style="font-size: 12px; font-weight: 700; color: #475569; margin-bottom: 8px;">Số lượng theo từng màu:</div>' +
                            '<div style="display: flex; flex-direction: column; gap: 8px;">';

                        p.colors.forEach(c => {
                            colorsHtml +=
                                '<div style="display: grid; grid-template-columns: 24px 120px 100px 140px; gap: 10px; align-items: center; background: #fff; padding: 6px 12px; border-radius: 6px; border: 1px solid #e2e8f0;">' +
                                '  <span style="width: 18px; height: 18px; border-radius: 50%; background: ' + (c.colorCode || '#111827') + '; border: 1px solid rgba(0,0,0,0.2);"></span>' +
                                '  <input type="hidden" name="colorAddName" value="' + c.colorName + '">' +
                                '  <strong style="font-size: 13px; color: #0f172a;">' + c.colorName + '</strong>' +
                                '  <span style="font-size: 12px; color: #64748b;">Tồn kho: <b style="color: #0f172a;">' + c.quantity + '</b></span>' +
                                '  <div style="display: flex; align-items: center; gap: 6px;">' +
                                '    <span style="font-size: 11px; color: #64748b;">+ Nhập:</span>' +
                                '    <input type="number" name="colorAddQty" min="0" placeholder="0" class="form-control" style="width: 70px; height: 30px; font-size: 12.5px; font-weight: 700; padding: 2px 6px; border: 1px solid #cbd5e1; border-radius: 4px;">' +
                                '  </div>' +
                                '</div>';
                        });

                        colorsHtml += '</div>' +
                            '<div style="display: flex; justify-content: flex-end; margin-top: 10px;">' +
                            '  <button type="submit" style="background: #0284c7; color: #fff; border: none; padding: 6px 14px; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 5px;">' +
                            '    <i class="bi bi-box-arrow-in-down"></i> Xác nhận nhập hàng sản phẩm này' +
                            '  </button>' +
                            '</div>' +
                            '</form>';
                    } else {
                        colorsHtml = '<div style="font-size: 12.5px; color: #94a3b8; margin-top: 6px;">Sản phẩm chưa có cấu hình màu sắc chi tiết.</div>';
                    }

                    const imgSrc = p.image ? ('${pageContext.request.contextPath}/images/' + p.image) : '${pageContext.request.contextPath}/images/no-image.png';

                    card.innerHTML =
                        '<div style="display: flex; gap: 12px; align-items: center; border-bottom: 1px solid #e2e8f0; padding-bottom: 10px;">' +
                        '  <img src="' + imgSrc + '" style="width: 44px; height: 44px; object-fit: cover; border-radius: 6px; border: 1px solid #cbd5e1;" onerror="this.src=\'${pageContext.request.contextPath}/images/no-image.png\'">' +
                        '  <div style="flex: 1;">' +
                        '    <div style="font-weight: 700; font-size: 14px; color: #0f172a;">' + p.name + '</div>' +
                        '    <div style="font-size: 12px; color: #64748b; font-family: monospace;">Mã SKU: ' + p.code + ' | Tổng tồn: <b>' + p.stock + '</b> | Giá: <b>' + Number(p.price).toLocaleString() + 'đ</b></div>' +
                        '  </div>' +
                        '</div>' +
                        colorsHtml;

                    listDiv.appendChild(card);
                });
            })
            .catch(err => {
                loadingDiv.style.display = 'none';
                listDiv.innerHTML = '<div style="color:red; text-align:center; padding:20px;">Lỗi khi tải danh sách mặt hàng!</div>';
            });
    }

    function closeSupplierStockModal() {
        document.getElementById('supplierStockModal').classList.remove('show');
    }
    </script>
</body>
</html>

