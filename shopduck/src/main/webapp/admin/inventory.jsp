<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.util.List" %>
        <%@ page import="java.util.Map" %>
            <%@ page import="com.shopduck.model.Product" %>
                <%@ page import="com.shopduck.model.Category" %>
                    <%@ page import="com.shopduck.model.Supplier" %>
                        <%@ page import="com.shopduck.model.ProductColorQuantity" %>
                            <%@ page import="java.text.NumberFormat" %>
                                <%@ page import="java.util.Locale" %>
                                    <% request.setCharacterEncoding("UTF-8"); response.setCharacterEncoding("UTF-8");
                                        String currentRole=(String) session.getAttribute("adminRole"); if
                                        (currentRole==null) currentRole="admin" ; String currentRoleTitle=(String)
                                        session.getAttribute("adminRoleTitle"); if (currentRoleTitle==null)
                                        currentRoleTitle="Quản trị viên" ; String currentFullName=(String)
                                        session.getAttribute("adminFullName"); if (currentFullName==null)
                                        currentFullName="Quản trị viên" ; @SuppressWarnings("unchecked") List<Product>
                                        products = (List<Product>) request.getAttribute("products");
                                            @SuppressWarnings("unchecked")
                                            List<Category> categories = (List<Category>)
                                                    request.getAttribute("categories");
                                                    @SuppressWarnings("unchecked")
                                                    List<Supplier> suppliers = (List<Supplier>)
                                                            request.getAttribute("suppliers");
                                                            @SuppressWarnings("unchecked")
                                                            Map<Integer, List<ProductColorQuantity>> productColorMap =
                                                                (Map<Integer, List<ProductColorQuantity>>)
                                                                    request.getAttribute("productColorMap");

                                                                    Long totalProducts = (Long)
                                                                    request.getAttribute("totalProducts");
                                                                    Long totalQuantity = (Long)
                                                                    request.getAttribute("totalQuantity");
                                                                    Long lowStockCount = (Long)
                                                                    request.getAttribute("lowStockCount");
                                                                    Long outOfStockCount = (Long)
                                                                    request.getAttribute("outOfStockCount");
                                                                    Double totalInventoryValue = (Double)
                                                                    request.getAttribute("totalInventoryValue");

                                                                    NumberFormat currencyFormat =
                                                                    NumberFormat.getCurrencyInstance(new Locale("vi",
                                                                    "VN"));
                                                                    %>
                                                                    <!DOCTYPE html>
                                                                    <html lang="vi">

                                                                    <head>
                                                                        <meta charset="UTF-8">
                                                                        <meta name="viewport"
                                                                            content="width=device-width, initial-scale=1.0">
                                                                        <title>Quản lý tồn kho & Xuất nhập hàng -
                                                                            ShopDuck Admin</title>
                                                                        <link rel="stylesheet"
                                                                            href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
                                                                        <link rel="stylesheet"
                                                                            href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">
                                                                        <style>
                                                                            .page-title {
                                                                                font-size: 24px;
                                                                                font-weight: 700;
                                                                                color: var(--text, #0f172a);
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
                                                                                gap: 6px;
                                                                            }

                                                                            /* Fix modal nhập hàng mới gọn gàng, không bị tràn ra ngoài viền */
                                                                            #newProductImportModal .modal-card {
                                                                                max-width: 640px !important;
                                                                                width: 95% !important;
                                                                                box-sizing: border-box !important;
                                                                                padding: 24px 28px !important;
                                                                                border-radius: 16px !important;
                                                                                box-shadow: 0 25px 60px rgba(0, 0, 0, 0.25) !important;
                                                                            }

                                                                            #newProductImportModal form {
                                                                                width: 100% !important;
                                                                                box-sizing: border-box !important;
                                                                            }

                                                                            .form-grid-2 {
                                                                                display: grid !important;
                                                                                grid-template-columns: repeat(2, minmax(0, 1fr)) !important;
                                                                                gap: 14px !important;
                                                                                width: 100% !important;
                                                                                box-sizing: border-box !important;
                                                                            }

                                                                            #newProductImportModal .form-group-custom {
                                                                                min-width: 0 !important;
                                                                                width: 100% !important;
                                                                                box-sizing: border-box !important;
                                                                                margin-bottom: 14px !important;
                                                                            }

                                                                            #newProductImportModal .form-control,
                                                                            #newProductImportModal input,
                                                                            #newProductImportModal select,
                                                                            #newProductImportModal textarea {
                                                                                width: 100% !important;
                                                                                max-width: 100% !important;
                                                                                box-sizing: border-box !important;
                                                                            }

                                                                            #newProductImportModal input[type="file"].form-control {
                                                                                padding: 8px 10px !important;
                                                                                font-size: 13px !important;
                                                                            }

                                                                            #newProductImportModal .modal-actions {
                                                                                width: 100% !important;
                                                                                box-sizing: border-box !important;
                                                                                margin-top: 18px !important;
                                                                                padding-top: 14px !important;
                                                                            }

                                                                            @media (max-width: 640px) {
                                                                                .form-grid-2 {
                                                                                    grid-template-columns: 1fr !important;
                                                                                    gap: 10px !important;
                                                                                }
                                                                            }
                                                                        </style>
                                                                    </head>

                                                                    <body>
                                                                        <div class="admin-wrapper">
                                                                            <!-- SIDEBAR -->
                                                                            <jsp:include
                                                                                page="/admin/includes/sidebar.jsp">
                                                                                <jsp:param name="active"
                                                                                    value="inventory" />
                                                                            </jsp:include>

                                                                            <!-- MAIN -->
                                                                            <main class="admin-main">
                                                                                <!-- HEADER -->
                                                                                <header class="admin-header">
                                                                                    <div class="header-left">
                                                                                        <button type="button"
                                                                                            class="sidebar-toggle"
                                                                                            id="sidebarToggle"
                                                                                            title="Menu">
                                                                                            <i class="bi bi-list"></i>
                                                                                        </button>
                                                                                        <div class="admin-search">
                                                                                            <i class="bi bi-search"></i>
                                                                                            <input type="text"
                                                                                                id="adminSearchInput"
                                                                                                placeholder="Tìm kiếm sản phẩm trong kho...">
                                                                                        </div>
                                                                                    </div>
                                                                                    <div class="header-right">
                                                                                        <div class="admin-profile"
                                                                                            style="display: flex; align-items: center; gap: 10px;">
                                                                                            <span
                                                                                                class="role-badge role-<%= currentRole %>">
                                                                                                <%= currentRoleTitle %>
                                                                                            </span>
                                                                                            <strong>
                                                                                                <%= currentFullName %>
                                                                                            </strong>
                                                                                        </div>
                                                                                        <a href="${pageContext.request.contextPath}/admin/logout"
                                                                                            class="admin-logout-btn"
                                                                                            title="Đăng xuất khỏi hệ thống">
                                                                                            <i
                                                                                                class="bi bi-box-arrow-right"></i>
                                                                                            <span>Đăng xuất</span>
                                                                                        </a>
                                                                                    </div>
                                                                                </header>

                                                                                <!-- CONTENT -->
                                                                                <div class="admin-content">
                                                                                    <div class="page-header"
                                                                                        style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; flex-wrap: wrap; gap: 16px;">
                                                                                        <div>
                                                                                            <h1 class="page-title">
                                                                                                Quản lý tồn kho & Xuất
                                                                                                nhập hàng
                                                                                            </h1>
                                                                                            <p class="page-desc">
                                                                                                Theo dõi số lượng hàng
                                                                                                tồn, tự động cảnh báo
                                                                                                sắp hết và hỗ trợ nhập
                                                                                                hàng nhanh chóng.
                                                                                            </p>
                                                                                        </div>
                                                                                        <div
                                                                                            style="display: flex; align-items: center; gap: 12px;">
                                                                                            <button type="button"
                                                                                                class="btn btn-primary"
                                                                                                onclick="openNewImportModal()"
                                                                                                style="padding: 10px 18px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 4px 14px rgba(245, 158, 11, 0.35); background: linear-gradient(135deg, #f59e0b, #d97706); border: none; color: #fff; cursor: pointer; border-radius: 8px;">
                                                                                                <i class="bi bi-box-seam-fill"
                                                                                                    style="font-size: 16px;"></i>
                                                                                                <span>+ Nhập mặt hàng
                                                                                                    mới từ NCC</span>
                                                                                            </button>
                                                                                        </div>
                                                                                    </div>

                                                                                    <!-- ALERTS THÔNG BÁO -->
                                                                                    <% if
                                                                                        ("import_new_success".equals(request.getParameter("msg")))
                                                                                        { %>
                                                                                        <div
                                                                                            style="background: rgba(16, 185, 129, 0.15); border: 1px solid rgba(16, 185, 129, 0.4); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #34d399; display: flex; align-items: center; gap: 12px;">
                                                                                            <i class="bi bi-check-circle-fill"
                                                                                                style="font-size: 22px;"></i>
                                                                                            <div>
                                                                                                <strong>Nhập hàng mới
                                                                                                    thành công!</strong>
                                                                                                Mặt hàng mới từ Nhà cung
                                                                                                cấp đã được ghi nhận
                                                                                                riêng biệt vào kho với
                                                                                                số lượng ban đầu.
                                                                                            </div>
                                                                                        </div>
                                                                                        <% } else if
                                                                                            ("restock_success".equals(request.getParameter("msg")))
                                                                                            { %>
                                                                                            <div
                                                                                                style="background: rgba(16, 185, 129, 0.15); border: 1px solid rgba(16, 185, 129, 0.4); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #34d399; display: flex; align-items: center; gap: 12px;">
                                                                                                <i class="bi bi-check-circle-fill"
                                                                                                    style="font-size: 22px;"></i>
                                                                                                <div>
                                                                                                    <strong>Bổ sung số
                                                                                                        lượng thành
                                                                                                        công!</strong>
                                                                                                    Đã cộng thêm hàng
                                                                                                    vào sản phẩm cũ
                                                                                                    trong kho.
                                                                                                </div>
                                                                                            </div>
                                                                                            <% } else if
                                                                                                ("update_success".equals(request.getParameter("msg")))
                                                                                                { %>
                                                                                                <div
                                                                                                    style="background: rgba(16, 185, 129, 0.15); border: 1px solid rgba(16, 185, 129, 0.4); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #34d399; display: flex; align-items: center; gap: 12px;">
                                                                                                    <i class="bi bi-check-circle-fill"
                                                                                                        style="font-size: 22px;"></i>
                                                                                                    <div>
                                                                                                        <strong>Cập nhật
                                                                                                            tồn kho
                                                                                                            thành
                                                                                                            công!</strong>
                                                                                                    </div>
                                                                                                </div>
                                                                                                <% } else if
                                                                                                    ("missing_fields".equals(request.getParameter("error")))
                                                                                                    { %>
                                                                                                    <div
                                                                                                        style="background: rgba(239, 68, 68, 0.15); border: 1px solid rgba(239, 68, 68, 0.35); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #f87171; display: flex; align-items: center; gap: 12px;">
                                                                                                        <i class="bi bi-exclamation-triangle-fill"
                                                                                                            style="font-size: 22px;"></i>
                                                                                                        <div>
                                                                                                            <strong>Thiếu
                                                                                                                thông
                                                                                                                tin:</strong>
                                                                                                            Vui lòng
                                                                                                            điền đầy đủ
                                                                                                            tên sản
                                                                                                            phẩm, danh
                                                                                                            mục, giá và
                                                                                                            số lượng
                                                                                                            nhập ban
                                                                                                            đầu.
                                                                                                        </div>
                                                                                                    </div>
                                                                                                    <% } else if
                                                                                                        ("invalid_qty".equals(request.getParameter("error")))
                                                                                                        { %>
                                                                                                        <div
                                                                                                            style="background: rgba(239, 68, 68, 0.15); border: 1px solid rgba(239, 68, 68, 0.35); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #f87171; display: flex; align-items: center; gap: 12px;">
                                                                                                            <i class="bi bi-exclamation-triangle-fill"
                                                                                                                style="font-size: 22px;"></i>
                                                                                                            <div>
                                                                                                                <strong>Số
                                                                                                                    lượng
                                                                                                                    không
                                                                                                                    hợp
                                                                                                                    lệ:</strong>
                                                                                                                Số lượng
                                                                                                                nhập
                                                                                                                thêm
                                                                                                                phải lớn
                                                                                                                hơn 0.
                                                                                                            </div>
                                                                                                        </div>
                                                                                                        <% } %>

                                                                                                            <% if
                                                                                                                ("access_denied".equals(request.getParameter("error")))
                                                                                                                { %>
                                                                                                                <div
                                                                                                                    style="background: rgba(239, 68, 68, 0.12); border: 1px solid rgba(239, 68, 68, 0.3); border-radius: 12px; padding: 14px 18px; margin-bottom: 24px; color: #f87171; display: flex; align-items: center; gap: 12px;">
                                                                                                                    <i class="bi bi-shield-exclamation"
                                                                                                                        style="font-size: 22px;"></i>
                                                                                                                    <div>
                                                                                                                        <strong>Không
                                                                                                                            có
                                                                                                                            quyền
                                                                                                                            truy
                                                                                                                            cập:</strong>
                                                                                                                        Tài
                                                                                                                        khoản
                                                                                                                        của
                                                                                                                        bạn
                                                                                                                        là
                                                                                                                        <b>Nhân
                                                                                                                            viên
                                                                                                                            kho</b>,
                                                                                                                        chỉ
                                                                                                                        được
                                                                                                                        thao
                                                                                                                        tác
                                                                                                                        tại
                                                                                                                        khu
                                                                                                                        vực
                                                                                                                        <b>Quản
                                                                                                                            lý
                                                                                                                            kho
                                                                                                                            &
                                                                                                                            Sản
                                                                                                                            phẩm</b>.
                                                                                                                    </div>
                                                                                                                </div>
                                                                                                                <% } %>

                                                                                                                    <!-- KPI STATS -->
                                                                                                                    <div class="stats-grid"
                                                                                                                        style="grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));">
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(56, 189, 248, 0.14); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-tag-fill"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3>
                                                                                                                                    <%= totalProducts
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        totalProducts
                                                                                                                                        :
                                                                                                                                        0
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Mặt
                                                                                                                                    hàng
                                                                                                                                    (SKU)
                                                                                                                                </p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(16, 185, 129, 0.14); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-layers-fill"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3>
                                                                                                                                    <%= totalQuantity
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        totalQuantity
                                                                                                                                        :
                                                                                                                                        0
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Tổng
                                                                                                                                    tồn
                                                                                                                                    kho
                                                                                                                                    (Cái)
                                                                                                                                </p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(245, 158, 11, 0.14); color: #fbbf24; border: 1px solid rgba(245, 158, 11, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-exclamation-triangle-fill"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3>
                                                                                                                                    <%= lowStockCount
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        lowStockCount
                                                                                                                                        :
                                                                                                                                        0
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Sắp
                                                                                                                                    hết
                                                                                                                                    hàng
                                                                                                                                    (
                                                                                                                                    <=10)<
                                                                                                                                        /p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(244, 63, 94, 0.14); color: #f43f5e; border: 1px solid rgba(244, 63, 94, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-x-circle-fill"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3>
                                                                                                                                    <%= outOfStockCount
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        outOfStockCount
                                                                                                                                        :
                                                                                                                                        0
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Hết
                                                                                                                                    hàng
                                                                                                                                    (=0)
                                                                                                                                </p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(168, 85, 247, 0.14); color: #c084fc; border: 1px solid rgba(168, 85, 247, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-cash-stack"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3
                                                                                                                                    style="font-size: 20px;">
                                                                                                                                    <%= totalInventoryValue
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        currencyFormat.format(totalInventoryValue)
                                                                                                                                        : "0 đ"
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Giá
                                                                                                                                    trị
                                                                                                                                    hàng
                                                                                                                                    tồn
                                                                                                                                </p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                        <div
                                                                                                                            class="stat-card">
                                                                                                                            <div class="stat-icon"
                                                                                                                                style="background: rgba(14, 165, 233, 0.14); color: #0ea5e9; border: 1px solid rgba(14, 165, 233, 0.25);">
                                                                                                                                <i
                                                                                                                                    class="bi bi-truck"></i>
                                                                                                                            </div>
                                                                                                                            <div
                                                                                                                                class="stat-info">
                                                                                                                                <h3>
                                                                                                                                    <%= suppliers
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        suppliers.size()
                                                                                                                                        :
                                                                                                                                        0
                                                                                                                                        %>
                                                                                                                                </h3>
                                                                                                                                <p>Nhà
                                                                                                                                    cung
                                                                                                                                    cấp
                                                                                                                                    hợp
                                                                                                                                    tác
                                                                                                                                </p>
                                                                                                                            </div>
                                                                                                                        </div>
                                                                                                                    </div>

                                                                                                                    <!-- FILTER BAR (KHUNG LỌC KHO) -->
                                                                                                                    <div
                                                                                                                        class="card filter-card">
                                                                                                                        <form
                                                                                                                            method="get"
                                                                                                                            action="${pageContext.request.contextPath}/admin/inventory"
                                                                                                                            class="filter-form">
                                                                                                                            <div
                                                                                                                                class="filter-input-wrap">
                                                                                                                                <input
                                                                                                                                    type="text"
                                                                                                                                    name="search"
                                                                                                                                    value="${param.search}"
                                                                                                                                    placeholder="Tìm theo tên sản phẩm, mã SP (SKU)..."
                                                                                                                                    class="form-control"
                                                                                                                                    style="width: 100%;">
                                                                                                                            </div>
                                                                                                                            <div>
                                                                                                                                <select
                                                                                                                                    name="status"
                                                                                                                                    class="form-control"
                                                                                                                                    onchange="this.form.submit()">
                                                                                                                                    <option
                                                                                                                                        value="all"
                                                                                                                                        ${param.status==null
                                                                                                                                        ||
                                                                                                                                        param.status=='all'
                                                                                                                                        ? 'selected'
                                                                                                                                        : ''
                                                                                                                                        }>
                                                                                                                                        --
                                                                                                                                        Tất
                                                                                                                                        cả
                                                                                                                                        tình
                                                                                                                                        trạng
                                                                                                                                        --
                                                                                                                                    </option>
                                                                                                                                    <option
                                                                                                                                        value="in_stock"
                                                                                                                                        ${param.status=='in_stock'
                                                                                                                                        ? 'selected'
                                                                                                                                        : ''
                                                                                                                                        }>
                                                                                                                                        Còn
                                                                                                                                        hàng
                                                                                                                                        (>10)
                                                                                                                                    </option>
                                                                                                                                    <option
                                                                                                                                        value="low_stock"
                                                                                                                                        ${param.status=='low_stock'
                                                                                                                                        ? 'selected'
                                                                                                                                        : ''
                                                                                                                                        }>
                                                                                                                                        Sắp
                                                                                                                                        hết
                                                                                                                                        hàng
                                                                                                                                        (1-10)
                                                                                                                                    </option>
                                                                                                                                    <option
                                                                                                                                        value="out_of_stock"
                                                                                                                                        ${param.status=='out_of_stock'
                                                                                                                                        ? 'selected'
                                                                                                                                        : ''
                                                                                                                                        }>
                                                                                                                                        Đã
                                                                                                                                        hết
                                                                                                                                        hàng
                                                                                                                                        (0)
                                                                                                                                    </option>
                                                                                                                                </select>
                                                                                                                            </div>
                                                                                                                            <div>
                                                                                                                                <select
                                                                                                                                    name="categoryId"
                                                                                                                                    class="form-control"
                                                                                                                                    onchange="this.form.submit()">
                                                                                                                                    <option
                                                                                                                                        value="all">
                                                                                                                                        --
                                                                                                                                        Tất
                                                                                                                                        cả
                                                                                                                                        danh
                                                                                                                                        mục
                                                                                                                                        --
                                                                                                                                    </option>
                                                                                                                                    <% if
                                                                                                                                        (categories
                                                                                                                                        !=null)
                                                                                                                                        {
                                                                                                                                        for
                                                                                                                                        (Category
                                                                                                                                        c
                                                                                                                                        :
                                                                                                                                        categories)
                                                                                                                                        {
                                                                                                                                        %>
                                                                                                                                        <option
                                                                                                                                            value="<%= c.getId() %>"
                                                                                                                                            ${param.categoryId=='<%= c.getId() %>'
                                                                                                                                            ? 'selected'
                                                                                                                                            : ''
                                                                                                                                            }>
                                                                                                                                            <%= c.getName()
                                                                                                                                                %>
                                                                                                                                        </option>
                                                                                                                                        <% } }
                                                                                                                                            %>
                                                                                                                                </select>
                                                                                                                            </div>
                                                                                                                            <div>
                                                                                                                                <select
                                                                                                                                    name="supplierId"
                                                                                                                                    class="form-control"
                                                                                                                                    onchange="this.form.submit()">
                                                                                                                                    <option
                                                                                                                                        value="all">
                                                                                                                                        --
                                                                                                                                        Tất
                                                                                                                                        cả
                                                                                                                                        nhà
                                                                                                                                        cung
                                                                                                                                        cấp
                                                                                                                                        --
                                                                                                                                    </option>
                                                                                                                                    <% if
                                                                                                                                        (suppliers
                                                                                                                                        !=null)
                                                                                                                                        {
                                                                                                                                        for
                                                                                                                                        (Supplier
                                                                                                                                        s
                                                                                                                                        :
                                                                                                                                        suppliers)
                                                                                                                                        {
                                                                                                                                        %>
                                                                                                                                        <option
                                                                                                                                            value="<%= s.getId() %>"
                                                                                                                                            ${param.supplierId=='<%= s.getId() %>'
                                                                                                                                            ? 'selected'
                                                                                                                                            : ''
                                                                                                                                            }>
                                                                                                                                            <%= s.getName()
                                                                                                                                                %>
                                                                                                                                        </option>
                                                                                                                                        <% } }
                                                                                                                                            %>
                                                                                                                                </select>
                                                                                                                            </div>
                                                                                                                            <button
                                                                                                                                type="submit"
                                                                                                                                class="btn btn-primary"
                                                                                                                                style="padding: 10px 18px; display: inline-flex; align-items: center; gap: 6px;">
                                                                                                                                <i
                                                                                                                                    class="bi bi-funnel"></i>
                                                                                                                                Lọc
                                                                                                                            </button>
                                                                                                                            <% if
                                                                                                                                (request.getParameter("search")
                                                                                                                                !=null
                                                                                                                                ||
                                                                                                                                request.getParameter("status")
                                                                                                                                !=null
                                                                                                                                ||
                                                                                                                                request.getParameter("categoryId")
                                                                                                                                !=null
                                                                                                                                ||
                                                                                                                                request.getParameter("supplierId")
                                                                                                                                !=null)
                                                                                                                                {
                                                                                                                                %>
                                                                                                                                <a href="${pageContext.request.contextPath}/admin/inventory"
                                                                                                                                    class="btn btn-outline"
                                                                                                                                    style="padding: 10px 18px;">
                                                                                                                                    Xóa
                                                                                                                                    lọc
                                                                                                                                </a>
                                                                                                                                <% }
                                                                                                                                    %>
                                                                                                                        </form>
                                                                                                                    </div>

                                                                                                                    <!-- INVENTORY TABLE (KHUNG BẢNG TỒN KHO) -->
                                                                                                                    <div
                                                                                                                        class="card card-table">
                                                                                                                        <div
                                                                                                                            class="table-responsive">
                                                                                                                            <table
                                                                                                                                class="admin-table">
                                                                                                                                <thead>
                                                                                                                                    <tr>
                                                                                                                                        <th>Sản
                                                                                                                                            phẩm
                                                                                                                                        </th>
                                                                                                                                        <th>Mã
                                                                                                                                            SKU
                                                                                                                                        </th>
                                                                                                                                        <th>Danh
                                                                                                                                            mục
                                                                                                                                        </th>
                                                                                                                                        <th>Nhà
                                                                                                                                            cung
                                                                                                                                            cấp
                                                                                                                                        </th>
                                                                                                                                        <th>Đơn
                                                                                                                                            giá
                                                                                                                                        </th>
                                                                                                                                        <th>Số
                                                                                                                                            lượng
                                                                                                                                            tồn
                                                                                                                                            kho
                                                                                                                                        </th>
                                                                                                                                        <th>Trạng
                                                                                                                                            thái
                                                                                                                                            tồn
                                                                                                                                        </th>
                                                                                                                                        <th
                                                                                                                                            style="text-align: right;">
                                                                                                                                            Thao
                                                                                                                                            tác
                                                                                                                                            nhập/sửa
                                                                                                                                            kho
                                                                                                                                        </th>
                                                                                                                                    </tr>
                                                                                                                                </thead>
                                                                                                                                <tbody>
                                                                                                                                    <% if
                                                                                                                                        (products
                                                                                                                                        !=null
                                                                                                                                        &&
                                                                                                                                        !products.isEmpty())
                                                                                                                                        {
                                                                                                                                        for
                                                                                                                                        (Product
                                                                                                                                        p
                                                                                                                                        :
                                                                                                                                        products)
                                                                                                                                        {
                                                                                                                                        String
                                                                                                                                        imgUrl=p.getImage();
                                                                                                                                        if
                                                                                                                                        (imgUrl==null
                                                                                                                                        ||
                                                                                                                                        imgUrl.isBlank())
                                                                                                                                        {
                                                                                                                                        imgUrl=request.getContextPath()
                                                                                                                                        + "/images/no-image.png"
                                                                                                                                        ;
                                                                                                                                        }
                                                                                                                                        else
                                                                                                                                        if
                                                                                                                                        (!imgUrl.startsWith("http")
                                                                                                                                        &&
                                                                                                                                        !imgUrl.startsWith("/"))
                                                                                                                                        {
                                                                                                                                        imgUrl=request.getContextPath()
                                                                                                                                        + "/images/"
                                                                                                                                        +
                                                                                                                                        imgUrl;
                                                                                                                                        }
                                                                                                                                        int
                                                                                                                                        qty=p.getQuantity();
                                                                                                                                        int
                                                                                                                                        supId=p.getSupplierId()
                                                                                                                                        !=null
                                                                                                                                        ?
                                                                                                                                        p.getSupplierId()
                                                                                                                                        :
                                                                                                                                        0;
                                                                                                                                        %>
                                                                                                                                        <tr>
                                                                                                                                            <td>
                                                                                                                                                <div
                                                                                                                                                    class="prod-cell">
                                                                                                                                                    <img src="<%= imgUrl %>"
                                                                                                                                                        class="prod-thumb"
                                                                                                                                                        alt="<%= p.getName() %>"
                                                                                                                                                        onerror="this.src='${pageContext.request.contextPath}/images/no-image.png'">
                                                                                                                                                    <div>
                                                                                                                                                        <div
                                                                                                                                                            class="emp-name">
                                                                                                                                                            <%= p.getName()
                                                                                                                                                                %>
                                                                                                                                                        </div>
                                                                                                                                                        <div
                                                                                                                                                            class="emp-sub">
                                                                                                                                                            Hỗ
                                                                                                                                                            trợ
                                                                                                                                                            các
                                                                                                                                                            biến
                                                                                                                                                            thể
                                                                                                                                                            size
                                                                                                                                                            &
                                                                                                                                                            màu
                                                                                                                                                        </div>
                                                                                                                                                    </div>
                                                                                                                                                </div>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <code><%= p.getCode() %></code>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <span
                                                                                                                                                    style="color: var(--text-muted);">
                                                                                                                                                    <%= p.getCategoryName()
                                                                                                                                                        !=null
                                                                                                                                                        ?
                                                                                                                                                        p.getCategoryName()
                                                                                                                                                        : "Chưa phân loại"
                                                                                                                                                        %>
                                                                                                                                                </span>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <% if
                                                                                                                                                    (p.getSupplierName()
                                                                                                                                                    !=null
                                                                                                                                                    &&
                                                                                                                                                    !p.getSupplierName().isBlank())
                                                                                                                                                    {
                                                                                                                                                    %>
                                                                                                                                                    <span
                                                                                                                                                        style="display: inline-flex; align-items: center; gap: 5px; color: #38bdf8; background: rgba(56, 189, 248, 0.12); padding: 4px 10px; border-radius: 6px; font-size: 13px; font-weight: 500;">
                                                                                                                                                        <i
                                                                                                                                                            class="bi bi-truck"></i>
                                                                                                                                                        <%= p.getSupplierName()
                                                                                                                                                            %>
                                                                                                                                                    </span>
                                                                                                                                                    <% } else
                                                                                                                                                        {
                                                                                                                                                        %>
                                                                                                                                                        <span
                                                                                                                                                            style="color: var(--text-muted); font-size: 13px; font-style: italic;">
                                                                                                                                                            <i
                                                                                                                                                                class="bi bi-dash-circle"></i>
                                                                                                                                                            Chưa
                                                                                                                                                            gán
                                                                                                                                                        </span>
                                                                                                                                                        <% }
                                                                                                                                                            %>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <strong
                                                                                                                                                    style="color: var(--yellow); font-family: var(--font-mono); font-size: 14px;">
                                                                                                                                                    <%= currencyFormat.format(p.getPrice())
                                                                                                                                                        %>
                                                                                                                                                </strong>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <div style="font-size: 15px; font-weight: 700; color: <%= (qty <= 0 ? "#f87171" : (qty <= 10 ? "#fbbf24" : "#34d399")) %>
                                                                                                                                                    ;
                                                                                                                                                    font-family:
                                                                                                                                                    var(--font-mono);">
                                                                                                                                                    <%= qty
                                                                                                                                                        %>
                                                                                                                                                        sản
                                                                                                                                                        phẩm
                                                                                                                                                </div>
                                                                                                                                                <% if
                                                                                                                                                    (productColorMap
                                                                                                                                                    !=null
                                                                                                                                                    &&
                                                                                                                                                    productColorMap.containsKey(p.getId()))
                                                                                                                                                    {
                                                                                                                                                    List<ProductColorQuantity>
                                                                                                                                                    pColors
                                                                                                                                                    =
                                                                                                                                                    productColorMap.get(p.getId());
                                                                                                                                                    if
                                                                                                                                                    (pColors
                                                                                                                                                    !=
                                                                                                                                                    null
                                                                                                                                                    &&
                                                                                                                                                    !pColors.isEmpty())
                                                                                                                                                    {
                                                                                                                                                    %>
                                                                                                                                                    <div
                                                                                                                                                        style="display:flex; flex-wrap:wrap; gap:3px; margin-top:4px; max-width:180px;">
                                                                                                                                                        <% for
                                                                                                                                                            (ProductColorQuantity
                                                                                                                                                            pcq
                                                                                                                                                            :
                                                                                                                                                            pColors)
                                                                                                                                                            {
                                                                                                                                                            %>
                                                                                                                                                            <span
                                                                                                                                                                title="Màu: <%= pcq.getColorName() %> - Tồn kho: <%= pcq.getQuantity() %>"
                                                                                                                                                                style="display:inline-flex; align-items:center; gap:4px; padding:2px 5px; border-radius:4px; font-size:11px; font-weight:600; background:rgba(255,255,255,0.06); color:var(--text-main); border:1px solid rgba(255,255,255,0.1);">
                                                                                                                                                                <span
                                                                                                                                                                    style="display:inline-block; width:7px; height:7px; border-radius:50%; background:<%= pcq.getColorCode() %>; border:1px solid rgba(0,0,0,0.2);"></span>
                                                                                                                                                                <span>
                                                                                                                                                                    <%= pcq.getColorName()
                                                                                                                                                                        %>
                                                                                                                                                                        :
                                                                                                                                                                        <b>
                                                                                                                                                                            <%= pcq.getQuantity()
                                                                                                                                                                                %>
                                                                                                                                                                        </b>
                                                                                                                                                                </span>
                                                                                                                                                            </span>
                                                                                                                                                            <% }
                                                                                                                                                                %>
                                                                                                                                                    </div>
                                                                                                                                                    <% } }
                                                                                                                                                        %>
                                                                                                                                            </td>
                                                                                                                                            <td>
                                                                                                                                                <% if
                                                                                                                                                    (qty
                                                                                                                                                    <=0
                                                                                                                                                    || "out_of_stock"
                                                                                                                                                    .equalsIgnoreCase(p.getStatus()))
                                                                                                                                                    {
                                                                                                                                                    %>
                                                                                                                                                    <span
                                                                                                                                                        class="stock-badge stock-out"><i
                                                                                                                                                            class="bi bi-x-circle-fill"></i>
                                                                                                                                                        Hết
                                                                                                                                                        hàng</span>
                                                                                                                                                    <% } else
                                                                                                                                                        if
                                                                                                                                                        (qty
                                                                                                                                                        <=10)
                                                                                                                                                        {
                                                                                                                                                        %>
                                                                                                                                                        <span
                                                                                                                                                            class="stock-badge stock-low"><i
                                                                                                                                                                class="bi bi-exclamation-triangle-fill"></i>
                                                                                                                                                            Sắp
                                                                                                                                                            hết</span>
                                                                                                                                                        <% } else
                                                                                                                                                            {
                                                                                                                                                            %>
                                                                                                                                                            <span
                                                                                                                                                                class="stock-badge stock-in"><i
                                                                                                                                                                    class="bi bi-check-circle-fill"></i>
                                                                                                                                                                Còn
                                                                                                                                                                hàng</span>
                                                                                                                                                            <% }
                                                                                                                                                                %>
                                                                                                                                            </td>
                                                                                                                                            <td
                                                                                                                                                style="text-align: right;">
                                                                                                                                                <div
                                                                                                                                                    class="table-action-group">
                                                                                                                                                    <button
                                                                                                                                                        class="btn btn-sm btn-primary"
                                                                                                                                                        style="width: auto; padding: 0 12px; gap: 6px; font-weight: 600;"
                                                                                                                                                        title="Bổ sung thêm số lượng vào mặt hàng cũ này"
                                                                                                                                                        onclick="openRestockModal(<%= p.getId() %>, '<%= p.getName().replace("'", "\\'") %>', <%= qty %>, <%= supId %>)">
                                                                                                                                                        <i
                                                                                                                                                            class="bi bi-plus-circle"></i>
                                                                                                                                                        Bổ
                                                                                                                                                        sung
                                                                                                                                                        SL
                                                                                                                                                    </button>
                                                                                                                                                    <button
                                                                                                                                                        class="btn btn-sm"
                                                                                                                                                        title="Chỉnh sửa kho"
                                                                                                                                                        onclick="openDirectEditModal(<%= p.getId() %>, '<%= p.getName().replace("'", "\\'") %>', <%= qty %>, '<%= p.getStatus() %>', <%= supId %>)">
                                                                                                                                                        <i
                                                                                                                                                            class="bi bi-pencil-square"></i>
                                                                                                                                                    </button>
                                                                                                                                                </div>
                                                                                                                                            </td>
                                                                                                                                        </tr>
                                                                                                                                        <% } }
                                                                                                                                            else
                                                                                                                                            {
                                                                                                                                            %>
                                                                                                                                            <tr>
                                                                                                                                                <td colspan="8"
                                                                                                                                                    style="text-align: center; padding: 50px 20px; color: var(--text-muted);">
                                                                                                                                                    <i class="bi bi-box-seam"
                                                                                                                                                        style="font-size: 38px; display: block; margin-bottom: 12px; color: var(--yellow);"></i>
                                                                                                                                                    Không
                                                                                                                                                    tìm
                                                                                                                                                    thấy
                                                                                                                                                    sản
                                                                                                                                                    phẩm
                                                                                                                                                    nào
                                                                                                                                                    trong
                                                                                                                                                    kho.
                                                                                                                                                </td>
                                                                                                                                            </tr>
                                                                                                                                            <% }
                                                                                                                                                %>
                                                                                                                                </tbody>
                                                                                                                            </table>
                                                                                                                        </div>
                                                                                                                    </div>
                                                                                </div>
                                                                            </main>
                                                                        </div>

                                                                        <!-- =====================================================
         MODAL BỔ SUNG SỐ LƯỢNG CHO SẢN PHẨM CŨ (RESTOCK)
    ===================================================== -->
                                                                        <div id="restockModal" class="custom-modal">
                                                                            <div class="modal-card">
                                                                                <div class="modal-header-custom">
                                                                                    <h3><i class="bi bi-arrow-repeat"
                                                                                            style="color: var(--yellow);"></i>
                                                                                        Bổ sung số lượng hàng cũ
                                                                                        (Restock)</h3>
                                                                                    <button class="close-btn"
                                                                                        onclick="closeRestockModal()">&times;</button>
                                                                                </div>

                                                                                <!-- GHI CHÚ PHÂN BIỆT RÕ RÀNG -->
                                                                                <div
                                                                                    style="background: rgba(245, 158, 11, 0.1); border: 1px solid rgba(245, 158, 11, 0.3); border-radius: 8px; padding: 10px 14px; margin-bottom: 16px; font-size: 13px; color: #fbbf24; line-height: 1.5;">
                                                                                    <i
                                                                                        class="bi bi-info-circle-fill"></i>
                                                                                    <strong>Lưu ý:</strong> Bạn đang bổ
                                                                                    sung số lượng cho mặt hàng cũ có sẵn
                                                                                    trong kho. Nếu nhà cung cấp giao
                                                                                    <strong>mặt hàng mới riêng
                                                                                        biệt</strong>, vui lòng đóng cửa
                                                                                    sổ này và bấm nút <strong>[+ Nhập
                                                                                        mặt hàng mới từ NCC]</strong> ở
                                                                                    góc trên bên phải.
                                                                                </div>

                                                                                <form method="post"
                                                                                    action="${pageContext.request.contextPath}/admin/inventory">
                                                                                    <input type="hidden" name="action"
                                                                                        value="restock">
                                                                                    <input type="hidden"
                                                                                        name="productId"
                                                                                        id="restockProductId">

                                                                                    <div class="form-group-custom">
                                                                                        <label>Sản phẩm bổ sung</label>
                                                                                        <input type="text"
                                                                                            id="restockProductName"
                                                                                            disabled
                                                                                            class="form-control"
                                                                                            style="opacity: 0.8; font-weight: 600;">
                                                                                    </div>
                                                                                    <div class="form-group-custom">
                                                                                        <label>Tồn kho hiện tại</label>
                                                                                        <input type="text"
                                                                                            id="restockCurrentQty"
                                                                                            disabled
                                                                                            class="form-control"
                                                                                            style="opacity: 0.8;">
                                                                                    </div>
                                                                                    <div class="form-group-custom">
                                                                                        <label>Nhà cung cấp nhập
                                                                                            hàng</label>
                                                                                        <select name="supplierId"
                                                                                            id="restockSupplierId"
                                                                                            class="form-control">
                                                                                            <option value="0">-- Giữ
                                                                                                nguyên nhà cung cấp hiện
                                                                                                tại --</option>
                                                                                            <% if (suppliers !=null) {
                                                                                                for (Supplier s :
                                                                                                suppliers) { %>
                                                                                                <option
                                                                                                    value="<%= s.getId() %>">
                                                                                                    <%= s.getName() %>
                                                                                                </option>
                                                                                                <% } } %>
                                                                                        </select>
                                                                                    </div>

                                                                                    <div class="form-group-custom"
                                                                                        style="background:rgba(255,255,255,0.03); border:1px dashed rgba(245,158,11,0.3); border-radius:8px; padding:12px; margin-bottom:12px;">
                                                                                        <div
                                                                                            style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                                                                                            <label
                                                                                                style="margin:0; font-size:13px; font-weight:600; color:#fbbf24;">
                                                                                                <i
                                                                                                    class="bi bi-palette"></i>
                                                                                                Bổ sung số lượng theo
                                                                                                từng màu
                                                                                            </label>
                                                                                            <button type="button"
                                                                                                onclick="addRestockColorRow('', '#111827', 0, 0)"
                                                                                                style="background:rgba(245,158,11,0.2); border:1px solid rgba(245,158,11,0.4); color:#fbbf24; padding:3px 8px; border-radius:6px; font-size:11.5px; cursor:pointer; font-weight:600;">
                                                                                                <i
                                                                                                    class="bi bi-plus-lg"></i>
                                                                                                Thêm màu
                                                                                            </button>
                                                                                        </div>
                                                                                        <div id="restockColorContainer"
                                                                                            style="display:flex; flex-direction:column; gap:6px;">
                                                                                            <!-- Dynamic color rows for restock -->
                                                                                        </div>
                                                                                    </div>

                                                                                    <div class="form-group-custom">
                                                                                        <label>Tổng số lượng nhập thêm
                                                                                            <span
                                                                                                style="color: var(--yellow);">*</span></label>
                                                                                        <input type="number"
                                                                                            name="additionalQuantity"
                                                                                            id="restockAdditionalQuantity"
                                                                                            min="1" required
                                                                                            placeholder="Tự động tính từ các màu ở trên"
                                                                                            class="form-control"
                                                                                            style="font-weight:700; color:var(--yellow);">
                                                                                    </div>
                                                                                    <div class="modal-actions">
                                                                                        <button type="button"
                                                                                            class="btn btn-outline"
                                                                                            onclick="closeRestockModal()">Hủy</button>
                                                                                        <button type="submit"
                                                                                            class="btn btn-primary"><i
                                                                                                class="bi bi-check2"></i>
                                                                                            Xác nhận bổ sung</button>
                                                                                    </div>
                                                                                </form>
                                                                            </div>
                                                                        </div>

                                                                        <!-- =====================================================
         MODAL NHẬP MẶT HÀNG MỚI RIÊNG BIỆT TỪ NHÀ CUNG CẤP
    ===================================================== -->
                                                                        <div id="newProductImportModal"
                                                                            class="custom-modal">
                                                                            <div class="modal-card">
                                                                                <div class="modal-header-custom"
                                                                                    style="border-bottom: 1px solid rgba(245, 158, 11, 0.2); padding-bottom: 12px; margin-bottom: 16px;">
                                                                                    <div>
                                                                                        <h3
                                                                                            style="display: flex; align-items: center; gap: 8px; color: #fbbf24; margin: 0; font-size: 17.5px;">
                                                                                            <i
                                                                                                class="bi bi-box-seam-fill"></i>
                                                                                            Nhập mặt hàng mới riêng biệt
                                                                                            từ NCC
                                                                                        </h3>
                                                                                        <p
                                                                                            style="margin: 4px 0 0; font-size: 12.5px; color: var(--text-muted);">
                                                                                            Tạo mã hàng mới độc lập
                                                                                            trong kho — Không bị cộng
                                                                                            dồn vào sản phẩm cũ
                                                                                        </p>
                                                                                    </div>
                                                                                    <button class="close-btn"
                                                                                        type="button"
                                                                                        onclick="closeNewImportModal()">&times;</button>
                                                                                </div>

                                                                                <form method="post"
                                                                                    action="${pageContext.request.contextPath}/admin/inventory"
                                                                                    enctype="multipart/form-data">
                                                                                    <input type="hidden" name="action"
                                                                                        value="importNewProduct">

                                                                                    <!-- HÀNG 1: NCC & DANH MỤC -->
                                                                                    <div class="form-grid-2">
                                                                                        <div class="form-group-custom">
                                                                                            <label>Nhà cung cấp nhập
                                                                                                hàng <span
                                                                                                    style="color: #f87171;">*</span></label>
                                                                                            <select name="supplierId"
                                                                                                id="newImportSupplierId"
                                                                                                class="form-control"
                                                                                                required
                                                                                                style="font-weight: 600;"
                                                                                                onchange="autoGenerateSkuIfEmpty()">
                                                                                                <option value="">-- Chọn
                                                                                                    nhà cung cấp --
                                                                                                </option>
                                                                                                <% if (suppliers !=null)
                                                                                                    { for (Supplier s :
                                                                                                    suppliers) { %>
                                                                                                    <option
                                                                                                        value="<%= s.getId() %>"
                                                                                                        data-code="<%= s.getCode() %>">
                                                                                                        <%= s.getName()
                                                                                                            %> (<%=
                                                                                                                s.getCode()
                                                                                                                %>)
                                                                                                    </option>
                                                                                                    <% } } %>
                                                                                            </select>
                                                                                        </div>

                                                                                        <div class="form-group-custom">
                                                                                            <label>Danh mục sản phẩm
                                                                                                <span
                                                                                                    style="color: #f87171;">*</span></label>
                                                                                            <select name="categoryId"
                                                                                                id="newImportCategoryId"
                                                                                                class="form-control"
                                                                                                required>
                                                                                                <option value="">-- Chọn
                                                                                                    danh mục --</option>
                                                                                                <% if (categories
                                                                                                    !=null) { for
                                                                                                    (Category c :
                                                                                                    categories) { %>
                                                                                                    <option
                                                                                                        value="<%= c.getId() %>">
                                                                                                        <%= c.getName()
                                                                                                            %>
                                                                                                    </option>
                                                                                                    <% } } %>
                                                                                            </select>
                                                                                        </div>
                                                                                    </div>

                                                                                    <!-- HÀNG 2: TÊN SẢN PHẨM -->
                                                                                    <div class="form-group-custom">
                                                                                        <label>Tên mặt hàng mới <span
                                                                                                style="color: #f87171;">*</span></label>
                                                                                        <input type="text" name="name"
                                                                                            id="newImportName" required
                                                                                            placeholder="VD: Áo Polo Nam Phối Viền Cổ Dệt Mới"
                                                                                            class="form-control">
                                                                                    </div>

                                                                                    <!-- HÀNG 3: MÃ SKU & ĐƠN GIÁ -->
                                                                                    <div class="form-grid-2">
                                                                                        <div class="form-group-custom">
                                                                                            <div
                                                                                                style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 6px;">
                                                                                                <label
                                                                                                    style="margin: 0;">Mã
                                                                                                    SKU mặt hàng</label>
                                                                                                <button type="button"
                                                                                                    onclick="generateSkuCode()"
                                                                                                    style="background: none; border: none; color: #38bdf8; font-size: 12px; cursor: pointer; text-decoration: underline; padding: 0;">
                                                                                                    <i
                                                                                                        class="bi bi-magic"></i>
                                                                                                    Tạo mã tự động
                                                                                                </button>
                                                                                            </div>
                                                                                            <input type="text"
                                                                                                name="code"
                                                                                                id="newImportCode"
                                                                                                placeholder="VD: NCC01-PL01"
                                                                                                class="form-control"
                                                                                                style="font-family: monospace; font-weight: 600;">
                                                                                        </div>

                                                                                        <div class="form-group-custom">
                                                                                            <label>Đơn giá bán niêm yết
                                                                                                (₫) <span
                                                                                                    style="color: #f87171;">*</span></label>
                                                                                            <input type="number"
                                                                                                name="price"
                                                                                                id="newImportPrice"
                                                                                                min="0" step="1000"
                                                                                                required
                                                                                                placeholder="VD: 320000"
                                                                                                class="form-control">
                                                                                        </div>
                                                                                    </div>

                                                                                    <!-- HÀNG 4: SỐ LƯỢNG NHẬP & ẢNH ĐẠI DIỆN -->
                                                                                    <!-- PHÂN BỔ MÀU SẮC & SỐ LƯỢNG BAN ĐẦU -->
                                                                                    <div class="form-group-custom"
                                                                                        style="background: rgba(255,255,255,0.02); border: 1px dashed rgba(245, 158, 11, 0.3); border-radius: 8px; padding: 12px; margin-bottom: 14px;">
                                                                                        <div
                                                                                            style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                                                                                            <label
                                                                                                style="margin: 0; color: #fbbf24; font-size: 13px; font-weight: 600;">
                                                                                                <i
                                                                                                    class="bi bi-palette"></i>
                                                                                                Phân loại màu sắc & số
                                                                                                lượng ban đầu
                                                                                            </label>
                                                                                            <button type="button"
                                                                                                onclick="addNewImportColorRow('', '#111827', 0)"
                                                                                                style="background: rgba(245, 158, 11, 0.2); border: 1px solid rgba(245, 158, 11, 0.4); color: #fbbf24; padding: 4px 10px; border-radius: 6px; font-size: 11.5px; cursor: pointer; font-weight: 600;">
                                                                                                <i
                                                                                                    class="bi bi-plus-lg"></i>
                                                                                                Thêm màu
                                                                                            </button>
                                                                                        </div>
                                                                                        <div id="newImportColorContainer"
                                                                                            style="display: flex; flex-direction: column; gap: 8px;">
                                                                                            <!-- Dynamic color rows for new import -->
                                                                                        </div>
                                                                                    </div>

                                                                                    <div class="form-grid-2">
                                                                                        <div class="form-group-custom">
                                                                                            <label>Tổng số lượng nhập
                                                                                                kho ban đầu <span
                                                                                                    style="color: #f87171;">*</span></label>
                                                                                            <input type="number"
                                                                                                name="stock"
                                                                                                id="newImportStock"
                                                                                                min="1" required
                                                                                                placeholder="Tự động tính từ các màu"
                                                                                                class="form-control"
                                                                                                style="font-weight: 700; color: #34d399;">
                                                                                        </div>

                                                                                        <div class="form-group-custom">
                                                                                            <label>Ảnh đại diện sản
                                                                                                phẩm</label>
                                                                                            <input type="file"
                                                                                                name="image"
                                                                                                id="newImportImage"
                                                                                                accept="image/*"
                                                                                                class="form-control"
                                                                                                onchange="previewNewImportImage(this)">
                                                                                        </div>
                                                                                    </div>

                                                                                    <!-- Preview ảnh thumbnail -->
                                                                                    <div id="newImportImgPreviewWrap"
                                                                                        style="display: none; margin-bottom: 12px; align-items: center; gap: 12px; background: rgba(255,255,255,0.03); padding: 8px 12px; border-radius: 8px; border: 1px dashed rgba(255,255,255,0.15);">
                                                                                        <img id="newImportImgPreview"
                                                                                            src=""
                                                                                            style="width: 44px; height: 44px; object-fit: cover; border-radius: 6px; border: 1px solid rgba(255,255,255,0.2);">
                                                                                        <span
                                                                                            style="font-size: 12.5px; color: #94a3b8;"
                                                                                            id="newImportImgName"></span>
                                                                                    </div>

                                                                                    <!-- HÀNG 5: MÔ TẢ -->
                                                                                    <div class="form-group-custom">
                                                                                        <label>Mô tả tóm tắt hàng
                                                                                            mới</label>
                                                                                        <textarea name="description"
                                                                                            rows="2"
                                                                                            placeholder="Ghi chú về chất liệu, nguồn hàng từ nhà cung cấp..."
                                                                                            class="form-control"
                                                                                            style="resize: vertical;"></textarea>
                                                                                    </div>

                                                                                    <!-- HÀNG 6: ACTIONS -->
                                                                                    <div class="modal-actions">
                                                                                        <button type="button"
                                                                                            class="btn btn-outline"
                                                                                            onclick="closeNewImportModal()">Hủy</button>
                                                                                        <button type="submit"
                                                                                            class="btn btn-primary"
                                                                                            style="background: linear-gradient(135deg, #f59e0b, #d97706); border: none; font-weight: 700; display: inline-flex; align-items: center; gap: 6px;">
                                                                                            <i
                                                                                                class="bi bi-check2-circle"></i>
                                                                                            Xác nhận nhập kho hàng mới
                                                                                        </button>
                                                                                    </div>
                                                                                </form>
                                                                            </div>
                                                                        </div>

                                                                        <!-- MODAL CHỈNH SỬA KHO TRỰC TIẾP -->
                                                                        <div id="directEditModal" class="custom-modal">
                                                                            <div class="modal-card">
                                                                                <div class="modal-header-custom">
                                                                                    <h3><i class="bi bi-pencil-square"
                                                                                            style="color: var(--yellow);"></i>
                                                                                        Cập nhật tồn kho trực tiếp</h3>
                                                                                    <button class="close-btn"
                                                                                        onclick="closeDirectEditModal()">&times;</button>
                                                                                </div>
                                                                                <form method="post"
                                                                                    action="${pageContext.request.contextPath}/admin/inventory">
                                                                                    <input type="hidden" name="action"
                                                                                        value="updateStock">
                                                                                    <input type="hidden"
                                                                                        name="productId"
                                                                                        id="editProductId">

                                                                                    <div class="form-group-custom">
                                                                                        <label>Sản phẩm</label>
                                                                                        <input type="text"
                                                                                            id="editProductName"
                                                                                            disabled
                                                                                            class="form-control"
                                                                                            style="opacity: 0.8; font-weight: 600;">
                                                                                    </div>

                                                                                    <!-- CẬP NHẬT TỒN KHO THEO MÀU SẮC -->
                                                                                    <div class="form-group-custom"
                                                                                        style="background:rgba(255,255,255,0.03); border:1px dashed rgba(245,158,11,0.3); border-radius:8px; padding:12px; margin-bottom:12px;">
                                                                                        <div
                                                                                            style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                                                                                            <label
                                                                                                style="margin:0; font-size:13px; font-weight:600; color:#fbbf24;">
                                                                                                <i
                                                                                                    class="bi bi-palette"></i>
                                                                                                Tồn kho theo từng màu
                                                                                            </label>
                                                                                            <button type="button"
                                                                                                onclick="addDirectEditColorRow('', '#111827', 0)"
                                                                                                style="background:rgba(245,158,11,0.2); border:1px solid rgba(245,158,11,0.4); color:#fbbf24; padding:3px 8px; border-radius:6px; font-size:11.5px; cursor:pointer; font-weight:600;">
                                                                                                <i
                                                                                                    class="bi bi-plus-lg"></i>
                                                                                                Thêm màu
                                                                                            </button>
                                                                                        </div>
                                                                                        <div id="directEditColorContainer"
                                                                                            style="display:flex; flex-direction:column; gap:6px;">
                                                                                            <!-- Dynamic color rows for direct edit -->
                                                                                        </div>
                                                                                    </div>

                                                                                    <div class="form-group-custom">
                                                                                        <label>Tổng số lượng tồn mới
                                                                                            <span
                                                                                                style="color: var(--yellow);">*</span></label>
                                                                                        <input type="number"
                                                                                            name="quantity"
                                                                                            id="editQuantity" min="0"
                                                                                            required
                                                                                            class="form-control"
                                                                                            style="font-weight:700; color:#34d399;">
                                                                                    </div>
                                                                                    <div class="form-group-custom">
                                                                                        <label>Nhà cung cấp phụ
                                                                                            trách</label>
                                                                                        <select name="supplierId"
                                                                                            id="editSupplierId"
                                                                                            class="form-control">
                                                                                            <option value="0">-- Chưa
                                                                                                gán nhà cung cấp --
                                                                                            </option>
                                                                                            <% if (suppliers !=null) {
                                                                                                for (Supplier s :
                                                                                                suppliers) { %>
                                                                                                <option
                                                                                                    value="<%= s.getId() %>">
                                                                                                    <%= s.getName() %>
                                                                                                </option>
                                                                                                <% } } %>
                                                                                        </select>
                                                                                    </div>
                                                                                    <div class="form-group-custom">
                                                                                        <label>Trạng thái hiển
                                                                                            thị</label>
                                                                                        <select name="status"
                                                                                            id="editStatus"
                                                                                            class="form-control">
                                                                                            <option value="active">Còn
                                                                                                hàng (Bình thường)
                                                                                            </option>
                                                                                            <option value="low_stock">
                                                                                                Sắp hết hàng</option>
                                                                                            <option
                                                                                                value="out_of_stock">Đã
                                                                                                hết hàng</option>
                                                                                            <option value="inactive">Tạm
                                                                                                ngừng bán</option>
                                                                                        </select>
                                                                                    </div>
                                                                                    <div class="modal-actions">
                                                                                        <button type="button"
                                                                                            class="btn btn-outline"
                                                                                            onclick="closeDirectEditModal()">Hủy</button>
                                                                                        <button type="submit"
                                                                                            class="btn btn-primary"><i
                                                                                                class="bi bi-check2"></i>
                                                                                            Lưu cập nhật</button>
                                                                                    </div>
                                                                                </form>
                                                                            </div>
                                                                        </div>

                                                                        <script>
                                                                            const contextPath = '${pageContext.request.contextPath}';

                                                                            // ==========================================
                                                                            // RESTOCK MODAL: COLOR LOGIC
                                                                            // ==========================================
                                                                            function addRestockColorRow(cName, cCode, currentQty, addQty) {
                                                                                const container = document.getElementById('restockColorContainer');
                                                                                if (!container) return;
                                                                                const row = document.createElement('div');
                                                                                row.className = 'restock-color-row';
                                                                                row.style.cssText = 'display:grid; grid-template-columns: 28px 1fr 100px 110px 32px; gap:8px; align-items:center; background:rgba(255,255,255,0.05); padding:6px 10px; border-radius:6px; border:1px solid rgba(255,255,255,0.1);';

                                                                                const name = cName || '';
                                                                                const code = cCode || '#111827';
                                                                                const curQ = currentQty || 0;
                                                                                const addQ = addQty !== undefined && addQty > 0 ? addQty : '';

                                                                                row.innerHTML =
                                                                                    '<div style="width:20px; height:20px; border-radius:50%; background:' + code + '; border:1px solid rgba(255,255,255,0.3); justify-self:center;"></div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="text" name="colorAddName" value="' + name + '" placeholder="Tên màu" required class="form-control" style="height:32px; font-size:12.5px; padding:0 8px;">' +
                                                                                    '</div>' +
                                                                                    '<div style="font-size:11.5px; color:var(--text-muted); text-align:center;">' +
                                                                                    '  Hiện có: <b>' + curQ + '</b>' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="number" name="colorAddQty" value="' + addQ + '" min="0" placeholder="+ Thêm SL" class="form-control restock-color-add-input" style="height:32px; font-size:12.5px; padding:0 8px; font-weight:700; color:var(--yellow);" oninput="recalcRestockTotal()">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <button type="button" onclick="this.closest(\'.restock-color-row\').remove(); recalcRestockTotal();" style="background:rgba(239,68,68,0.2); color:#f87171; border:none; width:28px; height:28px; border-radius:4px; cursor:pointer;" title="Xóa dòng">' +
                                                                                    '    <i class="bi bi-x"></i>' +
                                                                                    '  </button>' +
                                                                                    '</div>';

                                                                                container.appendChild(row);
                                                                                recalcRestockTotal();
                                                                            }

                                                                            function recalcRestockTotal() {
                                                                                const inputs = document.querySelectorAll('.restock-color-add-input');
                                                                                let sum = 0;
                                                                                inputs.forEach(inp => {
                                                                                    const v = parseInt(inp.value, 10);
                                                                                    if (!isNaN(v) && v > 0) sum += v;
                                                                                });
                                                                                const totalField = document.getElementById('restockAdditionalQuantity');
                                                                                if (totalField && inputs.length > 0) {
                                                                                    totalField.value = sum;
                                                                                }
                                                                            }

                                                                            // ==========================================
                                                                            // DIRECT EDIT MODAL: COLOR LOGIC
                                                                            // ==========================================
                                                                            function addDirectEditColorRow(cName, cCode, qty) {
                                                                                const container = document.getElementById('directEditColorContainer');
                                                                                if (!container) return;
                                                                                const row = document.createElement('div');
                                                                                row.className = 'direct-edit-color-row';
                                                                                row.style.cssText = 'display:grid; grid-template-columns: 32px 1fr 120px 32px; gap:8px; align-items:center; background:rgba(255,255,255,0.05); padding:6px 10px; border-radius:6px; border:1px solid rgba(255,255,255,0.1);';

                                                                                const name = cName || '';
                                                                                const code = cCode || '#111827';
                                                                                const q = (qty !== undefined && qty !== null) ? qty : 0;

                                                                                row.innerHTML =
                                                                                    '<div>' +
                                                                                    '  <input type="color" value="' + code + '" class="form-control" style="width:28px; height:28px; padding:1px; cursor:pointer;" oninput="this.nextElementSibling.value=this.value;">' +
                                                                                    '  <input type="hidden" name="colorUpdateCode" value="' + code + '">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="text" name="colorUpdateName" value="' + name + '" placeholder="Tên màu" required class="form-control" style="height:32px; font-size:12.5px; padding:0 8px;">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="number" name="colorUpdateQty" value="' + q + '" min="0" placeholder="Số lượng" required class="form-control direct-edit-qty-input" style="height:32px; font-size:12.5px; padding:0 8px; font-weight:700; color:#34d399;" oninput="recalcDirectEditTotal()">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <button type="button" onclick="this.closest(\'.direct-edit-color-row\').remove(); recalcDirectEditTotal();" style="background:rgba(239,68,68,0.2); color:#f87171; border:none; width:28px; height:28px; border-radius:4px; cursor:pointer;" title="Xóa dòng">' +
                                                                                    '    <i class="bi bi-x"></i>' +
                                                                                    '  </button>' +
                                                                                    '</div>';

                                                                                container.appendChild(row);
                                                                                recalcDirectEditTotal();
                                                                            }

                                                                            function recalcDirectEditTotal() {
                                                                                const inputs = document.querySelectorAll('.direct-edit-qty-input');
                                                                                let sum = 0;
                                                                                inputs.forEach(inp => {
                                                                                    const v = parseInt(inp.value, 10);
                                                                                    if (!isNaN(v) && v >= 0) sum += v;
                                                                                });
                                                                                const totalField = document.getElementById('editQuantity');
                                                                                if (totalField && inputs.length > 0) {
                                                                                    totalField.value = sum;
                                                                                }
                                                                            }

                                                                            // ==========================================
                                                                            // NEW PRODUCT IMPORT: COLOR LOGIC
                                                                            // ==========================================
                                                                            function addNewImportColorRow(cName, cCode, qty) {
                                                                                const container = document.getElementById('newImportColorContainer');
                                                                                if (!container) return;
                                                                                const row = document.createElement('div');
                                                                                row.className = 'new-import-color-row';
                                                                                row.style.cssText = 'display:grid; grid-template-columns: 32px 1fr 120px 32px; gap:8px; align-items:center; background:rgba(255,255,255,0.05); padding:6px 10px; border-radius:6px; border:1px solid rgba(255,255,255,0.1);';

                                                                                const name = cName || '';
                                                                                const code = cCode || '#111827';
                                                                                const q = (qty !== undefined && qty !== null) ? qty : 0;

                                                                                row.innerHTML =
                                                                                    '<div>' +
                                                                                    '  <input type="color" value="' + code + '" class="form-control" style="width:28px; height:28px; padding:1px; cursor:pointer;" oninput="this.nextElementSibling.value=this.value;">' +
                                                                                    '  <input type="hidden" name="importColorCode" value="' + code + '">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="text" name="importColorName" value="' + name + '" placeholder="Tên màu (Đen, Be...)" required class="form-control" style="height:32px; font-size:12.5px; padding:0 8px;">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <input type="number" name="importColorStock" value="' + q + '" min="0" placeholder="Số lượng" required class="form-control new-import-qty-input" style="height:32px; font-size:12.5px; padding:0 8px; font-weight:700; color:#34d399;" oninput="recalcNewImportTotal()">' +
                                                                                    '</div>' +
                                                                                    '<div>' +
                                                                                    '  <button type="button" onclick="this.closest(\'.new-import-color-row\').remove(); recalcNewImportTotal();" style="background:rgba(239,68,68,0.2); color:#f87171; border:none; width:28px; height:28px; border-radius:4px; cursor:pointer;" title="Xóa dòng">' +
                                                                                    '    <i class="bi bi-x"></i>' +
                                                                                    '  </button>' +
                                                                                    '</div>';

                                                                                container.appendChild(row);
                                                                                recalcNewImportTotal();
                                                                            }

                                                                            function recalcNewImportTotal() {
                                                                                const inputs = document.querySelectorAll('.new-import-qty-input');
                                                                                let sum = 0;
                                                                                inputs.forEach(inp => {
                                                                                    const v = parseInt(inp.value, 10);
                                                                                    if (!isNaN(v) && v >= 0) sum += v;
                                                                                });
                                                                                const stockField = document.getElementById('newImportStock');
                                                                                if (stockField && inputs.length > 0) {
                                                                                    stockField.value = sum;
                                                                                }
                                                                            }

                                                                            // Modal Nhập Hàng Mới Riêng Biệt từ Nhà Cung Cấp
                                                                            function openNewImportModal(supplierId) {
                                                                                if (supplierId) {
                                                                                    const supSelect = document.getElementById('newImportSupplierId');
                                                                                    if (supSelect) supSelect.value = supplierId;
                                                                                }
                                                                                generateSkuCode();
                                                                                const container = document.getElementById('newImportColorContainer');
                                                                                if (container) {
                                                                                    container.innerHTML = '';
                                                                                    addNewImportColorRow('Be', '#fef3c7', 30);
                                                                                    addNewImportColorRow('Đen', '#111827', 20);
                                                                                }
                                                                                document.getElementById('newProductImportModal').classList.add('show');
                                                                            }

                                                                            function closeNewImportModal() {
                                                                                document.getElementById('newProductImportModal').classList.remove('show');
                                                                            }

                                                                            function autoGenerateSkuIfEmpty() {
                                                                                const codeInput = document.getElementById('newImportCode');
                                                                                if (!codeInput.value || codeInput.value.startsWith('SP-') || codeInput.value.startsWith('NCC')) {
                                                                                    generateSkuCode();
                                                                                }
                                                                            }

                                                                            function generateSkuCode() {
                                                                                const supSelect = document.getElementById('newImportSupplierId');
                                                                                let prefix = "SP";
                                                                                if (supSelect && supSelect.selectedIndex > 0) {
                                                                                    const opt = supSelect.options[supSelect.selectedIndex];
                                                                                    const supCode = opt.getAttribute('data-code');
                                                                                    if (supCode) prefix = supCode.replace(/[^A-Za-z0-9]/g, '').toUpperCase();
                                                                                }
                                                                                const rand = Math.floor(1000 + Math.random() * 9000);
                                                                                document.getElementById('newImportCode').value = prefix + "-" + rand;
                                                                            }

                                                                            function previewNewImportImage(input) {
                                                                                const previewWrap = document.getElementById('newImportImgPreviewWrap');
                                                                                const previewImg = document.getElementById('newImportImgPreview');
                                                                                const previewName = document.getElementById('newImportImgName');
                                                                                if (input.files && input.files[0]) {
                                                                                    const file = input.files[0];
                                                                                    const reader = new FileReader();
                                                                                    reader.onload = function (e) {
                                                                                        previewImg.src = e.target.result;
                                                                                        previewName.textContent = file.name + ' (' + Math.round(file.size / 1024) + ' KB)';
                                                                                        previewWrap.style.display = 'flex';
                                                                                    };
                                                                                    reader.readAsDataURL(file);
                                                                                } else {
                                                                                    previewWrap.style.display = 'none';
                                                                                }
                                                                            }

                                                                            // Modal Bổ sung số lượng hàng cũ
                                                                            function openRestockModal(id, name, currentQty, supplierId) {
                                                                                document.getElementById('restockProductId').value = id;
                                                                                document.getElementById('restockProductName').value = name;
                                                                                document.getElementById('restockCurrentQty').value = currentQty + ' cái';
                                                                                if (document.getElementById('restockSupplierId')) {
                                                                                    document.getElementById('restockSupplierId').value = supplierId || 0;
                                                                                }

                                                                                const container = document.getElementById('restockColorContainer');
                                                                                if (container) {
                                                                                    container.innerHTML = '<div style="font-size:12px; color:var(--text-muted);"><i class="bi bi-hourglass-split"></i> Đang tải danh sách màu...</div>';
                                                                                }
                                                                                document.getElementById('restockAdditionalQuantity').value = '';

                                                                                fetch(contextPath + '/admin/inventory?action=getColors&productId=' + id)
                                                                                    .then(res => res.json())
                                                                                    .then(colors => {
                                                                                        if (container) container.innerHTML = '';
                                                                                        if (colors && colors.length > 0) {
                                                                                            colors.forEach(c => addRestockColorRow(c.colorName, c.colorCode, c.quantity, 0));
                                                                                        } else {
                                                                                            addRestockColorRow('Mặc định', '#111827', currentQty, 0);
                                                                                        }
                                                                                    })
                                                                                    .catch(() => {
                                                                                        if (container) container.innerHTML = '';
                                                                                        addRestockColorRow('Mặc định', '#111827', currentQty, 0);
                                                                                    });

                                                                                document.getElementById('restockModal').classList.add('show');
                                                                            }
                                                                            function closeRestockModal() {
                                                                                document.getElementById('restockModal').classList.remove('show');
                                                                            }

                                                                            // Modal Cập nhật trực tiếp
                                                                            function openDirectEditModal(id, name, currentQty, status, supplierId) {
                                                                                document.getElementById('editProductId').value = id;
                                                                                document.getElementById('editProductName').value = name;
                                                                                document.getElementById('editQuantity').value = currentQty;
                                                                                document.getElementById('editStatus').value = status;
                                                                                if (document.getElementById('editSupplierId')) {
                                                                                    document.getElementById('editSupplierId').value = supplierId || 0;
                                                                                }

                                                                                const container = document.getElementById('directEditColorContainer');
                                                                                if (container) {
                                                                                    container.innerHTML = '<div style="font-size:12px; color:var(--text-muted);"><i class="bi bi-hourglass-split"></i> Đang tải danh sách màu...</div>';
                                                                                }

                                                                                fetch(contextPath + '/admin/inventory?action=getColors&productId=' + id)
                                                                                    .then(res => res.json())
                                                                                    .then(colors => {
                                                                                        if (container) container.innerHTML = '';
                                                                                        if (colors && colors.length > 0) {
                                                                                            colors.forEach(c => addDirectEditColorRow(c.colorName, c.colorCode, c.quantity));
                                                                                        } else {
                                                                                            addDirectEditColorRow('Mặc định', '#111827', currentQty);
                                                                                        }
                                                                                    })
                                                                                    .catch(() => {
                                                                                        if (container) container.innerHTML = '';
                                                                                        addDirectEditColorRow('Mặc định', '#111827', currentQty);
                                                                                    });

                                                                                document.getElementById('directEditModal').classList.add('show');
                                                                            }
                                                                            function closeDirectEditModal() {
                                                                                document.getElementById('directEditModal').classList.remove('show');
                                                                            }

                                                                            window.onclick = function (e) {
                                                                                if (e.target.classList.contains('custom-modal')) {
                                                                                    e.target.classList.remove('show');
                                                                                }
                                                                            };

                                                                            // Tự động mở modal nếu có tham số URL
                                                                            document.addEventListener('DOMContentLoaded', function () {
                                                                                const urlParams = new URLSearchParams(window.location.search);
                                                                                if (urlParams.get('openImportModal') === 'true') {
                                                                                    const supId = urlParams.get('supplierId');
                                                                                    openNewImportModal(supId);
                                                                                }
                                                                            });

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