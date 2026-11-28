document.addEventListener("DOMContentLoaded", function () {
    const searchInput = document.getElementById("supplierSearch");
    const filterButtons = document.querySelectorAll(".category-filter-btn");
    const noResult = document.getElementById("noSupplierResult");

    const supplierModal = document.getElementById("supplierModal");
    const openSupplierModal = document.getElementById("openSupplierModal");
    const closeSupplierModal = document.getElementById("closeSupplierModal");
    const cancelSupplierBtn = document.getElementById("cancelSupplierBtn");
    const supplierForm = document.getElementById("supplierForm");
    const supplierModalTitle = document.getElementById("supplierModalTitle");

    const supplierAction = document.getElementById("supplierAction");
    const supplierId = document.getElementById("supplierId");
    const supCode = document.getElementById("supCode");
    const supName = document.getElementById("supName");
    const supContact = document.getElementById("supContact");
    const supPhone = document.getElementById("supPhone");
    const supEmail = document.getElementById("supEmail");
    const supAddress = document.getElementById("supAddress");
    const supNotes = document.getElementById("supNotes");
    const supStatus = document.getElementById("supStatus");

    // Modal view
    const viewSupplierModal = document.getElementById("viewSupplierModal");
    const closeViewSupplierModal = document.getElementById("closeViewSupplierModal");
    const closeViewSupplierBtn = document.getElementById("closeViewSupplierBtn");
    const vSupCode = document.getElementById("vSupCode");
    const vSupName = document.getElementById("vSupName");
    const vSupContact = document.getElementById("vSupContact");
    const vSupPhone = document.getElementById("vSupPhone");
    const vSupEmail = document.getElementById("vSupEmail");
    const vSupAddress = document.getElementById("vSupAddress");
    const vSupCount = document.getElementById("vSupCount");
    const vSupNotes = document.getElementById("vSupNotes");
    const vSupStatus = document.getElementById("vSupStatus");

    let currentFilter = "all";

    function filterSuppliers() {
        const rows = document.querySelectorAll("#supplierTableBody tr[data-status]");
        const keyword = searchInput ? searchInput.value.toLowerCase().trim() : "";
        let visibleCount = 0;

        rows.forEach(function (row) {
            const text = (row.textContent || "").toLowerCase();
            const status = (row.dataset.status || "").toLowerCase().trim();

            const matchSearch = text.includes(keyword);
            const matchFilter = (currentFilter === "all" || status === currentFilter);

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
        searchInput.addEventListener("input", filterSuppliers);
    }

    filterButtons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            filterButtons.forEach(b => b.classList.remove("active"));
            btn.classList.add("active");
            currentFilter = btn.dataset.status || "all";
            filterSuppliers();
        });
    });

    function showModal() {
        if (supplierModal) supplierModal.classList.add("show");
    }
    function hideModal() {
        if (supplierModal) supplierModal.classList.remove("show");
    }

    if (openSupplierModal) {
        openSupplierModal.addEventListener("click", function () {
            if (supplierForm) supplierForm.reset();
            if (supplierModalTitle) supplierModalTitle.textContent = "Thêm nhà cung cấp";
            if (supplierAction) supplierAction.value = "add";
            if (supplierId) supplierId.value = "";
            if (supCode) supCode.readOnly = false;
            showModal();
        });
    }

    if (closeSupplierModal) closeSupplierModal.addEventListener("click", hideModal);
    if (cancelSupplierBtn) cancelSupplierBtn.addEventListener("click", hideModal);
    if (supplierModal) {
        supplierModal.addEventListener("click", function (e) {
            if (e.target === supplierModal) hideModal();
        });
    }

    // Sửa
    const editBtns = document.querySelectorAll(".edit-supplier-btn");
    editBtns.forEach(function (btn) {
        btn.addEventListener("click", function () {
            if (supplierForm) supplierForm.reset();
            if (supplierModalTitle) supplierModalTitle.textContent = "Sửa thông tin nhà cung cấp";
            if (supplierAction) supplierAction.value = "update";

            if (supplierId) supplierId.value = btn.dataset.id || "";
            if (supCode) {
                supCode.value = btn.dataset.code || "";
                supCode.readOnly = true; // Không sửa mã để đảm bảo tính nhất quán
            }
            if (supName) supName.value = btn.dataset.name || "";
            if (supContact) supContact.value = btn.dataset.contact || "";
            if (supPhone) supPhone.value = btn.dataset.phone || "";
            if (supEmail) supEmail.value = btn.dataset.email || "";
            if (supAddress) supAddress.value = btn.dataset.address || "";
            if (supNotes) supNotes.value = btn.dataset.notes || "";
            if (supStatus) supStatus.value = btn.dataset.status || "active";

            showModal();
        });
    });

    // Xem
    const viewBtns = document.querySelectorAll(".view-supplier-btn");
    viewBtns.forEach(function (btn) {
        btn.addEventListener("click", function () {
            if (vSupCode) vSupCode.textContent = btn.dataset.code || "";
            if (vSupName) vSupName.textContent = btn.dataset.name || "";
            if (vSupContact) vSupContact.textContent = btn.dataset.contact || "Chưa có";
            if (vSupPhone) vSupPhone.textContent = btn.dataset.phone || "Chưa có";
            if (vSupEmail) vSupEmail.textContent = btn.dataset.email || "Chưa có";
            if (vSupAddress) vSupAddress.textContent = btn.dataset.address || "Chưa có";
            if (vSupCount) vSupCount.textContent = (btn.dataset.count || 0) + " sản phẩm";
            if (vSupNotes) vSupNotes.textContent = btn.dataset.notes || "Không có ghi chú";

            if (vSupStatus) {
                const st = btn.dataset.status;
                vSupStatus.innerHTML = st === "active"
                    ? '<span class="status active">Đang hợp tác</span>'
                    : '<span class="status inactive">Tạm ngưng hợp tác</span>';
            }

            if (viewSupplierModal) viewSupplierModal.classList.add("show");
        });
    });

    function hideViewModal() {
        if (viewSupplierModal) viewSupplierModal.classList.remove("show");
    }
    if (closeViewSupplierModal) closeViewSupplierModal.addEventListener("click", hideViewModal);
    if (closeViewSupplierBtn) closeViewSupplierBtn.addEventListener("click", hideViewModal);
    if (viewSupplierModal) {
        viewSupplierModal.addEventListener("click", function (e) {
            if (e.target === viewSupplierModal) hideViewModal();
        });
    }

    // Xóa
    const deleteBtns = document.querySelectorAll(".delete-supplier-btn");
    deleteBtns.forEach(function (btn) {
        btn.addEventListener("click", function () {
            const id = btn.dataset.id;
            const name = btn.dataset.name || "nhà cung cấp";
            if (confirm(`Bạn có chắc chắn muốn xóa nhà cung cấp "${name}" không?`)) {
                const form = document.createElement("form");
                form.method = "POST";
                form.action = `${document.body.dataset.contextPath || ""}/admin/suppliers`;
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

