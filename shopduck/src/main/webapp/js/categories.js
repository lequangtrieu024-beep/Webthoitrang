document.addEventListener("DOMContentLoaded", function () {

    /* =====================================
       KHAI BÁO PHẦN TỬ
    ====================================== */
    const searchInput = document.getElementById("categorySearch");
    const filterButtons = document.querySelectorAll(".category-filter-btn");
    const noResult = document.getElementById("noCategoryResult");

    /* =====================================
       MODAL THÊM / SỬA
    ====================================== */
    const categoryModal = document.getElementById("categoryModal");
    const openCategoryModal = document.getElementById("openCategoryModal");
    const closeCategoryModal = document.getElementById("closeCategoryModal");
    const cancelCategory = document.getElementById("cancelCategory");
    const categoryForm = document.getElementById("categoryForm");
    const categoryModalTitle = document.getElementById("categoryModalTitle");

    const categoryAction = document.getElementById("categoryFormAction");
    const categoryId = document.getElementById("categoryId");
    const categoryParentId = document.getElementById("categoryParentId");
    const categoryCode = document.getElementById("categoryCode");
    const categoryName = document.getElementById("categoryName");
    const categoryDescription = document.getElementById("categoryDescription");
    const categoryStatus = document.getElementById("categoryStatus");

    /* =====================================
       MODAL XEM CHI TIẾT
    ====================================== */
    const viewCategoryModal = document.getElementById("viewCategoryModal");
    const closeViewCategoryModal = document.getElementById("closeViewCategoryModal");
    const closeViewCategoryButton = document.getElementById("closeViewCategoryButton");
    const viewCategoryCode = document.getElementById("viewCategoryCode");
    const viewCategoryName = document.getElementById("viewCategoryName");
    const viewCategoryLevel = document.getElementById("viewCategoryLevel");
    const viewCategoryParent = document.getElementById("viewCategoryParent");
    const viewCategoryDescription = document.getElementById("viewCategoryDescription");
    const viewCategoryStatus = document.getElementById("viewCategoryStatus");

    /* =====================================
       FILTER DANH MỤC
    ====================================== */
    let currentFilter = "all";

    function filterCategories() {
        const rows = document.querySelectorAll("#categoryTableBody tr[data-status]");
        const keyword = searchInput ? searchInput.value.toLowerCase().trim() : "";
        let visibleCount = 0;

        rows.forEach(function (row) {
            const text = (row.textContent || "").toLowerCase();
            const status = (row.dataset.status || "").toLowerCase().trim();
            const level = (row.dataset.level || "").toLowerCase().trim(); // 'parent' hoặc 'child'
            const rowId = (row.dataset.id || "").trim();
            const rowParentId = (row.dataset.parentId || "").trim();

            const matchSearch = text.includes(keyword);

            let matchFilter = true;
            if (currentFilter === "all") {
                // Bỏ danh mục lớn bên dưới đi -> Mặc định chỉ hiển thị danh mục con
                matchFilter = (level === "child");
            } else if (currentFilter === "only_parents") {
                // Tab riêng để quản lý các danh mục lớn
                matchFilter = (level === "parent");
            } else if (currentFilter === "active" || currentFilter === "inactive") {
                // Lọc theo trạng thái của danh mục con
                matchFilter = (level === "child" && status === currentFilter);
            } else if (currentFilter.startsWith("parent_")) {
                const targetParentId = currentFilter.replace("parent_", "");
                // Bấm vào danh mục lớn ở trên (VD: Giày) -> bên dưới CHỈ hiện các danh mục con của nó (Giày nam, Giày nữ...)
                matchFilter = (level === "child" && rowParentId === targetParentId);
            } else {
                matchFilter = (level === "child");
            }

            if (matchSearch && matchFilter) {
                row.style.display = "";
                visibleCount++;
            } else {
                row.style.display = "none";
            }
        });

        if (noResult) {
            noResult.style.display = visibleCount === 0 ? "block" : "none";
        }
    }

    if (searchInput) {
        searchInput.addEventListener("input", filterCategories);
    }

    filterButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            filterButtons.forEach(btn => btn.classList.remove("active"));
            button.classList.add("active");
            currentFilter = button.dataset.filter || "all";
            filterCategories();
        });
    });

    // Chạy lọc ngay khi tải trang để ẩn các danh mục lớn bên dưới bảng
    filterCategories();

    /* =====================================
       HÀM MỞ / ĐÓNG MODAL THÊM SỬA
    ====================================== */
    function showCategoryModal() {
        if (categoryModal) {
            categoryModal.classList.add("show");
        }
    }

    function hideCategoryModal() {
        if (categoryModal) {
            categoryModal.classList.remove("show");
        }
    }

    /* =====================================
       THÊM DANH MỤC
    ====================================== */
    if (openCategoryModal) {
        openCategoryModal.addEventListener("click", function () {
            if (categoryForm) categoryForm.reset();
            if (categoryModalTitle) categoryModalTitle.textContent = "Thêm danh mục";
            if (categoryAction) categoryAction.value = "add";
            if (categoryId) categoryId.value = "";
            if (categoryParentId) categoryParentId.value = "";
            showCategoryModal();
        });
    }

    // Nút "+ Thêm con" trên từng dòng danh mục lớn
    const addSubButtons = document.querySelectorAll(".btn-add-sub");
    addSubButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            if (categoryForm) categoryForm.reset();
            const pId = button.dataset.parentId || "";
            const pName = button.dataset.parentName || "";
            if (categoryModalTitle) categoryModalTitle.textContent = "Thêm danh mục con cho: " + pName;
            if (categoryAction) categoryAction.value = "add";
            if (categoryId) categoryId.value = "";
            if (categoryParentId) categoryParentId.value = pId;
            showCategoryModal();
        });
    });

    if (closeCategoryModal) closeCategoryModal.addEventListener("click", hideCategoryModal);
    if (cancelCategory) cancelCategory.addEventListener("click", hideCategoryModal);
    if (categoryModal) {
        categoryModal.addEventListener("click", function (event) {
            if (event.target === categoryModal) hideCategoryModal();
        });
    }

    /* =====================================
       SỬA DANH MỤC
    ====================================== */
    const editButtons = document.querySelectorAll(".btn-edit");
    editButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            if (categoryForm) categoryForm.reset();
            if (categoryModalTitle) categoryModalTitle.textContent = "Sửa danh mục";
            if (categoryAction) categoryAction.value = "update";

            if (categoryId) categoryId.value = button.dataset.id || "";
            if (categoryCode) categoryCode.value = button.dataset.code || "";
            if (categoryName) categoryName.value = button.dataset.name || "";
            if (categoryDescription) categoryDescription.value = button.dataset.description || "";
            if (categoryStatus) categoryStatus.value = button.dataset.status || "active";
            if (categoryParentId) {
                categoryParentId.value = button.dataset.parentId || "";
            }

            showCategoryModal();
        });
    });

    /* =====================================
       XEM CHI TIẾT
    ====================================== */
    const viewButtons = document.querySelectorAll(".btn-view");
    viewButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            if (viewCategoryCode) viewCategoryCode.textContent = button.dataset.code || "";
            if (viewCategoryName) viewCategoryName.textContent = button.dataset.name || "";
            if (viewCategoryDescription) viewCategoryDescription.textContent = button.dataset.description || "Chưa có mô tả";

            const parentName = button.dataset.parentName;
            if (parentName && parentName.trim().length > 0) {
                if (viewCategoryLevel) viewCategoryLevel.innerHTML = '<span class="badge-child">Danh mục con</span>';
                if (viewCategoryParent) viewCategoryParent.textContent = parentName;
            } else {
                if (viewCategoryLevel) viewCategoryLevel.innerHTML = '<span class="badge-parent">Danh mục lớn (Cha)</span>';
                if (viewCategoryParent) viewCategoryParent.textContent = "Không có (Danh mục gốc)";
            }

            if (viewCategoryStatus) {
                const st = button.dataset.status;
                viewCategoryStatus.innerHTML = st === "active"
                    ? '<span class="status active">Hoạt động</span>'
                    : '<span class="status inactive">Ngừng hoạt động</span>';
            }

            if (viewCategoryModal) viewCategoryModal.classList.add("show");
        });
    });

    function hideViewCategoryModal() {
        if (viewCategoryModal) viewCategoryModal.classList.remove("show");
    }
    if (closeViewCategoryModal) closeViewCategoryModal.addEventListener("click", hideViewCategoryModal);
    if (closeViewCategoryButton) closeViewCategoryButton.addEventListener("click", hideViewCategoryModal);
    if (viewCategoryModal) {
        viewCategoryModal.addEventListener("click", function (e) {
            if (e.target === viewCategoryModal) hideViewCategoryModal();
        });
    }

    /* =====================================
       XÓA DANH MỤC
    ====================================== */
    const deleteButtons = document.querySelectorAll(".btn-delete");
    deleteButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            const id = button.dataset.id;
            const name = button.dataset.name || "danh mục";
            if (confirm(`Bạn có chắc chắn muốn xóa danh mục "${name}" không?`)) {
                const form = document.createElement("form");
                form.method = "POST";
                form.action = `${document.body.dataset.contextPath || ""}/admin/categories`;
                form.innerHTML = `
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${id}">
                `;
                document.body.appendChild(form);
                form.submit();
            }
        });
    });
});
