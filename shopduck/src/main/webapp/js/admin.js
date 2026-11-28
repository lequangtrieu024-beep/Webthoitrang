document.addEventListener("DOMContentLoaded", function () {

    console.log("ADMIN.JS ĐÃ CHẠY");

    /* =====================================
       KHAI BÁO ELEMENT
    ====================================== */

    const sidebarToggle =
        document.getElementById("sidebarToggle");

    const sidebar =
        document.querySelector(".admin-sidebar");


    const addProductButton =
        document.getElementById("addProductButton");

    const productModal =
        document.getElementById("productModal");

    const closeModal =
        document.getElementById("closeModal");

    const cancelModal =
        document.getElementById("cancelModal");

    const productForm =
        document.getElementById("productForm");

    const formAction =
        document.getElementById("formAction");

    const productId =
        document.getElementById("productId");


    const productSearch =
        document.getElementById("productSearch");

    const statusFilter =
        document.getElementById("statusFilter");

    const filterButtons =
        document.querySelectorAll(".filter-btn");


    let currentCategory = "all";


    /* =====================================
       SIDEBAR TOGGLE
    ====================================== */

    if (sidebarToggle && sidebar) {

        sidebarToggle.addEventListener("click", function () {

            sidebar.classList.toggle("collapsed");

        });

    }


    /* =====================================
       HÀM MỞ MODAL
    ====================================== */

    function openModal() {

        if (productModal) {

            productModal.classList.add("show");

        }

    }


    /* =====================================
       HÀM ĐÓNG MODAL
    ====================================== */

    function hideModal() {

        if (productModal) {

            productModal.classList.remove("show");

        }

    }


    /* =====================================
       THÊM SẢN PHẨM
    ====================================== */

    if (addProductButton) {

        addProductButton.addEventListener(
            "click",
            function () {

                console.log("CLICK THÊM SẢN PHẨM");


                if (productForm) {

                    productForm.reset();

                }


                if (formAction) {

                    formAction.value = "add";

                }


                if (productId) {

                    productId.value = "";

                }


                const modalTitle =
    productModal
        ? productModal.querySelector(".modal-header h2")
        : null;


                if (modalTitle) {

                    modalTitle.textContent =
                        "Thêm sản phẩm";

                }


                // Cho phép sửa các input

                setFormReadonly(false);


                // Hiện nút lưu

                const saveButton =
    productModal
        ? productModal.querySelector(".btn-save")
        : null;

                if (saveButton) {

                    saveButton.style.display = "";

                }


                openModal();

            }
        );

    }


    /* =====================================
       ĐÓNG MODAL
    ====================================== */

    if (closeModal) {

        closeModal.addEventListener(
            "click",
            hideModal
        );

    }


    if (cancelModal) {

        cancelModal.addEventListener(
            "click",
            hideModal
        );

    }


    /* CLICK NGOÀI MODAL */

    if (productModal) {

        productModal.addEventListener(
            "click",
            function (event) {

                if (
                    event.target === productModal
                ) {

                    hideModal();

                }

            }
        );

    }


    /* =====================================
       KHÓA / MỞ FORM
       DÙNG CHO CHỨC NĂNG XEM
    ====================================== */

    function setFormReadonly(isReadonly) {

        if (!productForm) {

            return;

        }


        const elements =
            productForm.querySelectorAll(
                "input, select, textarea"
            );


        elements.forEach(function (element) {

            // Không khóa hidden input

            if (
                element.type === "hidden"
            ) {

                return;

            }


            if (
                element.tagName === "SELECT"
            ) {

                element.disabled = isReadonly;

            } else {

                element.readOnly = isReadonly;

            }

        });

    }


    /* =====================================
       CHUẨN HÓA STATUS
    ====================================== */

    function normalizeStatus(status) {

        const value =
            String(status || "")
                .toLowerCase()
                .trim();


        if (
            value === "active" ||
            value === "đang kinh doanh"
        ) {

            return "active";

        }


        if (
            value === "low_stock" ||
            value === "sắp hết hàng"
        ) {

            return "low_stock";

        }


        if (
            value === "inactive" ||
            value === "ngừng kinh doanh"
        ) {

            return "inactive";

        }


        return value;

    }


    /* =====================================
       ĐỔ DỮ LIỆU VÀO FORM
    ====================================== */

    function fillProductForm(button) {

        if (!productForm) {

            return;

        }


        if (productId) {

            productId.value =
                button.dataset.id || "";

        }


        productForm.elements["name"].value =
            button.dataset.name || "";


        productForm.elements["code"].value =
            button.dataset.code || "";


        productForm.elements["categoryId"].value =
            button.dataset.categoryId || "";


        productForm.elements["price"].value =
            button.dataset.price || "";


        productForm.elements["stock"].value =
            button.dataset.stock || "";


        const status =
            normalizeStatus(
                button.dataset.status
            );


        productForm.elements["status"].value =
            status;


        productForm.elements["image"].value =
            button.dataset.image || "";


        productForm.elements["description"].value =
            button.dataset.description || "";

    }


    /* =====================================
       XEM SẢN PHẨM
    ====================================== */

    /* =====================================
   XEM SẢN PHẨM
====================================== */

const viewButtons =
    document.querySelectorAll("#productTableBody .btn-view");


    viewButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function () {

                console.log(
                    "CLICK XEM:",
                    button.dataset.id
                );


                fillProductForm(button);


                const modalTitle =
                    document.querySelector(
                        ".modal-header h2"
                    );


                if (modalTitle) {

                    modalTitle.textContent =
                        "Xem sản phẩm";

                }


                // Khóa form

                setFormReadonly(true);


                // Ẩn nút lưu

                const saveButton =
                    document.querySelector(".btn-save");

                if (saveButton) {

                    saveButton.style.display =
                        "none";

                }


                openModal();

            }
        );

    });


    /* =====================================
       SỬA SẢN PHẨM
    ====================================== */

    /* =====================================
   SỬA SẢN PHẨM
====================================== */

const editButtons =
    document.querySelectorAll("#productTableBody .btn-edit");


    editButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function () {

                console.log(
                    "CLICK SỬA:",
                    button.dataset.id
                );


                // Mở khóa form

                setFormReadonly(false);


                // Action update

                if (formAction) {

                    formAction.value =
                        "update";

                }


                // Đổ dữ liệu

                fillProductForm(button);


                const modalTitle =
                    document.querySelector(
                        ".modal-header h2"
                    );


                if (modalTitle) {

                    modalTitle.textContent =
                        "Sửa sản phẩm";

                }


                // Hiện nút lưu

                const saveButton =
                    document.querySelector(".btn-save");

                if (saveButton) {

                    saveButton.style.display = "";

                }


                openModal();

            }
        );

    });


    /* =====================================
       XÓA SẢN PHẨM
    ====================================== */

    /* =====================================
   XÓA SẢN PHẨM
====================================== */

const deleteButtons =
    document.querySelectorAll("#productTableBody .btn-delete");


    deleteButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function () {

                const id =
                    button.dataset.id;


                console.log(
                    "CLICK XÓA:",
                    id
                );


                if (!id) {

                    alert(
                        "Không tìm thấy ID sản phẩm!"
                    );

                    return;

                }


                const row =
                    button.closest("tr");


                const name =
                    row
                        ? row.dataset.name
                        : "sản phẩm này";


                const confirmDelete =
                    confirm(
                        "Bạn có chắc chắn muốn xóa sản phẩm:\n\n"
                        + name
                        + "?"
                    );


                if (!confirmDelete) {

                    return;

                }


                const deleteForm =
                    document.createElement("form");


                deleteForm.method = "POST";


                // Gửi đúng đến Servlet

                deleteForm.action =
                    window.location.origin
                    + window.location.pathname;


                // ACTION

                const actionInput =
                    document.createElement("input");


                actionInput.type = "hidden";

                actionInput.name = "action";

                actionInput.value = "delete";


                // ID

                const idInput =
                    document.createElement("input");


                idInput.type = "hidden";

                idInput.name = "id";

                idInput.value = id;


                deleteForm.appendChild(
                    actionInput
                );


                deleteForm.appendChild(
                    idInput
                );


                document.body.appendChild(
                    deleteForm
                );


                console.log(
                    "GỬI XÓA SẢN PHẨM ID:",
                    id
                );


                deleteForm.submit();

            }
        );

    });


    /* =====================================
       FILTER SẢN PHẨM
    ====================================== */

    function normalizeText(text) {

        return String(text || "")
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
            .replace(/đ/g, "d")
            .replace(/Đ/g, "D")
            .toLowerCase()
            .trim();

    }


    function filterProducts() {

        const rows =
            document.querySelectorAll(
                "#productTableBody tr[data-name]"
            );


        const searchText =
            normalizeText(
                productSearch
                    ? productSearch.value
                    : ""
            );


        const selectedStatus =
            statusFilter
                ? normalizeStatus(
                    statusFilter.value
                )
                : "all";


        let visibleCount = 0;


        rows.forEach(function (row) {

            const name =
                normalizeText(
                    row.dataset.name
                );


            const code =
                normalizeText(
                    row.dataset.code
                );


            const category =
                normalizeText(
                    row.dataset.category
                );


            const productStatus =
                normalizeStatus(
                    row.dataset.status
                );


            /* DANH MỤC */

            const matchCategory =
                currentCategory === "all"
                ||
                category.includes(
                    normalizeText(
                        currentCategory
                    )
                );


            /* TRẠNG THÁI */

            const matchStatus =
                selectedStatus === "all"
                ||
                productStatus === selectedStatus;


            /* TÌM KIẾM */

            const matchSearch =
                searchText === ""
                ||
                name.includes(searchText)
                ||
                code.includes(searchText);


            if (
                matchCategory
                &&
                matchStatus
                &&
                matchSearch
            ) {

                row.style.display = "";

                visibleCount++;

            } else {

                row.style.display = "none";

            }

        });


        const noResult =
            document.getElementById(
                "noResult"
            );


        if (noResult) {

            if (visibleCount === 0) {

                noResult.style.display =
                    "block";

            } else {

                noResult.style.display =
                    "none";

            }

        }

    }


    /* =====================================
       FILTER DANH MỤC
    ====================================== */

    filterButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function () {

                filterButtons.forEach(
                    function (btn) {

                        btn.classList.remove(
                            "active"
                        );

                    }
                );


                button.classList.add(
                    "active"
                );


                currentCategory =
                    button.dataset.filter
                    || "all";


                console.log(
                    "DANH MỤC:",
                    currentCategory
                );


                filterProducts();

            }
        );

    });


    /* =====================================
       FILTER TRẠNG THÁI
    ====================================== */

    if (statusFilter) {

        statusFilter.addEventListener(
            "change",
            function () {

                filterProducts();

            }
        );

    }


    /* =====================================
       TÌM KIẾM
    ====================================== */

    if (productSearch) {

        productSearch.addEventListener(
            "input",
            function () {

                filterProducts();

            }
        );

    }


    /* =====================================
       CHẠY FILTER LẦN ĐẦU
    ====================================== */

    filterProducts();


    console.log(
        "ADMIN.JS KHỞI ĐỘNG THÀNH CÔNG"
    );

});