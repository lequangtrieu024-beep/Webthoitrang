document.addEventListener("DOMContentLoaded", function () {

    const contextPath = document.body.dataset.contextPath || "";
    const ROWS_PER_PAGE = 5;


    // =================================================
    // FORMAT TIỀN
    // =================================================

    function formatMoney(number) {
        return Number(number).toLocaleString("vi-VN") + "đ";
    }


    // =================================================
    // SIDEBAR
    // =================================================

    const sidebarToggle = document.getElementById("sidebarToggle");
    const adminSidebar = document.getElementById("adminSidebar");

    if (sidebarToggle && adminSidebar) {
        sidebarToggle.addEventListener("click", function () {
            adminSidebar.classList.toggle("collapsed");
        });
    }


    // =================================================
    // THÔNG BÁO (Do admin-notifications.js xử lý đồng bộ)
    // =================================================


    // =================================================
    // DỮ LIỆU BẢNG: TÌM KIẾM + LỌC + SẮP XẾP + PHÂN TRANG
    // =================================================

    const allRows = Array.from(document.querySelectorAll("#orderTable tbody tr"));
    const tbody = document.querySelector("#orderTable tbody");

    const orderSearch = document.getElementById("orderSearch");
    const noOrderResult = document.getElementById("noOrderResult");
    const filterButtons = document.querySelectorAll(".order-filter-btn");
    const payFilterButtons = document.querySelectorAll(".order-pay-btn");
    const displayedOrderCount = document.getElementById("displayedOrderCount");
    const orderSort = document.getElementById("orderSort");

    const prevPageBtn = document.getElementById("prevPageBtn");
    const nextPageBtn = document.getElementById("nextPageBtn");
    const paginationNumbers = document.getElementById("paginationNumbers");

    const statCards = {
        pending: document.getElementById("pendingOrders"),
        processing: document.getElementById("processingOrders"),
        shipping: document.getElementById("shippingOrders"),
        completed: document.getElementById("completedOrders")
    };

    const STATUS_LABELS = {
        pending: "Chờ xác nhận",
        processing: "Chờ lấy hàng",
        shipping: "Chờ giao hàng",
        completed: "Hoàn thành (Đã giao / Đánh giá)",
        returning: "Chờ đơn hoàn về",
        returned: "Đã hoàn đơn (Trả hàng)",
        cancelled: "Đã hủy"
    };

    let currentStatus = "all";
    let currentPayment = "all";
    let currentPage = 1;


    function getPrice(row) {
        return parseInt(
            row.querySelector(".order-price").textContent.replace(/\D/g, "")
        ) || 0;
    }


    function getFilteredSortedRows() {

        const keyword = orderSearch ? orderSearch.value.toLowerCase().trim() : "";

        let list = allRows.filter(function (row) {

            const matchStatus =
                currentStatus === "all" || row.dataset.status === currentStatus;

            const rowPayment = (row.dataset.payment || "COD").toUpperCase();
            const matchPayment =
                currentPayment === "all" || rowPayment === currentPayment.toUpperCase();

            const matchSearch =
                row.dataset.search.toLowerCase().includes(keyword);

            return matchStatus && matchPayment && matchSearch;
        });

        const sortType = orderSort ? orderSort.value : "newest";

        if (sortType === "highest") {
            list.sort(function (a, b) { return getPrice(b) - getPrice(a); });
        } else if (sortType === "lowest") {
            list.sort(function (a, b) { return getPrice(a) - getPrice(b); });
        } else if (sortType === "oldest") {
            list = list.slice().reverse();
        }
        // "newest" giữ nguyên thứ tự DB trả về (đã ORDER BY created_at DESC)

        return list;
    }


    function renderTable() {

        const filtered = getFilteredSortedRows();
        const totalPages = Math.max(1, Math.ceil(filtered.length / ROWS_PER_PAGE));

        if (currentPage > totalPages) currentPage = totalPages;

        allRows.forEach(function (row) {
            row.style.display = "none";
        });

        const start = (currentPage - 1) * ROWS_PER_PAGE;
        const pageRows = filtered.slice(start, start + ROWS_PER_PAGE);

        pageRows.forEach(function (row) {
            row.style.display = "";
            tbody.appendChild(row);
        });

        noOrderResult.style.display = filtered.length === 0 ? "block" : "none";
        if (displayedOrderCount) {
            displayedOrderCount.textContent = filtered.length;
        }

        renderPagination(totalPages);
    }


    function renderPagination(totalPages) {

        paginationNumbers.innerHTML = "";
        if (totalPages <= 0) totalPages = 1;

        for (let i = 1; i <= totalPages; i++) {

            const btn = document.createElement("button");
            btn.type = "button";
            btn.textContent = i;
            btn.setAttribute("title", "Chuyển đến trang " + i);

            if (i === currentPage) {
                btn.classList.add("active");
            }

            btn.addEventListener("click", function () {
                currentPage = i;
                renderTable();
            });

            paginationNumbers.appendChild(btn);
        }

        // Nhãn phân biệt trang hiện tại rõ ràng
        const pageIndicator = document.createElement("span");
        pageIndicator.className = "pagination-page-indicator";
        pageIndicator.innerHTML = '<i class="bi bi-receipt"></i> Trang <strong>' + currentPage + '</strong> / <strong>' + totalPages + '</strong>';
        paginationNumbers.appendChild(pageIndicator);

        if (prevPageBtn) prevPageBtn.disabled = currentPage <= 1;
        if (nextPageBtn) nextPageBtn.disabled = currentPage >= totalPages;
    }


    if (orderSearch) {
        orderSearch.addEventListener("input", function () {
            currentPage = 1;
            renderTable();
        });
    }

    filterButtons.forEach(function (button) {
        button.addEventListener("click", function () {

            filterButtons.forEach(function (btn) {
                btn.classList.remove("active");
            });

            button.classList.add("active");
            currentStatus = button.dataset.status;
            currentPage = 1;
            renderTable();
        });
    });

    const paymentFilter = document.getElementById("paymentFilter");
    if (paymentFilter) {
        paymentFilter.addEventListener("change", function () {
            currentPayment = this.value;
            currentPage = 1;
            renderTable();
        });
    }

    payFilterButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            payFilterButtons.forEach(function (btn) {
                btn.classList.remove("active");
            });
            button.classList.add("active");
            currentPayment = button.dataset.payment || "all";
            currentPage = 1;
            renderTable();
        });
    });

    if (orderSort) {
        orderSort.addEventListener("change", function () {
            currentPage = 1;
            renderTable();
        });
    }

    prevPageBtn.addEventListener("click", function () {
        if (currentPage > 1) {
            currentPage--;
            renderTable();
        }
    });

    nextPageBtn.addEventListener("click", function () {
        currentPage++;
        renderTable();
    });

    renderTable(); // hiển thị lần đầu khi load trang

    // Tự động tìm và làm nổi bật đơn hàng nếu được chuyển hướng từ thông báo (URL ?search=DH... hoặc ?code=DH...)
    const urlParams = new URLSearchParams(window.location.search);
    const searchParam = urlParams.get("search") || urlParams.get("code");
    if (searchParam && orderSearch) {
        orderSearch.value = searchParam;
        currentStatus = "all";
        filterButtons.forEach(function (b) {
            b.classList.toggle("active", b.dataset.status === "all");
        });
        currentPage = 1;
        renderTable();

        setTimeout(function () {
            const matchedRow = allRows.find(function (r) { return r.style.display !== "none"; });
            if (matchedRow) {
                matchedRow.scrollIntoView({ behavior: "smooth", block: "center" });
                matchedRow.style.transition = "background-color 0.5s ease";
                matchedRow.style.backgroundColor = "#fef08a";
                setTimeout(function () {
                    matchedRow.style.backgroundColor = "";
                }, 3000);
            }
        }, 200);
    }


    // =================================================
    // MODAL CHI TIẾT ĐƠN HÀNG
    // =================================================

    const orderModal = document.getElementById("orderModal");
    const modalOrderId = document.getElementById("modalOrderId");
    const modalCustomer = document.getElementById("modalCustomer");
    const modalEmail = document.getElementById("modalEmail");
    const modalPhone = document.getElementById("modalPhone");
    const modalPayment = document.getElementById("modalPayment");
    const modalStatusSelect = document.getElementById("modalStatusSelect");
    const modalTotal = document.getElementById("modalTotal");
    const orderDetailBody = document.getElementById("orderDetailBody");
    const saveOrderStatusBtn = document.getElementById("saveOrderStatusBtn");

    const viewButtons = document.querySelectorAll(".view-order");

    let currentOrderId = null;
    let currentOrderData = null;
    let currentOrderDetails = [];

    viewButtons.forEach(function (button) {
        button.addEventListener("click", function () {

            const orderId = button.dataset.id;
            const orderCode = button.dataset.code;
            currentOrderId = orderId;

            currentOrderData = {
                id: orderId,
                code: orderCode,
                customer: button.dataset.customer,
                email: button.dataset.email,
                phone: button.dataset.phone,
                address: button.dataset.address,
                payment: button.dataset.payment,
                date: button.dataset.date,
                total: button.dataset.total,
                rawTotal: button.dataset.rawTotal,
                discount: button.dataset.discount,
                status: button.dataset.statusValue || button.dataset.status
            };
            currentOrderDetails = [];

            modalOrderId.textContent = orderCode || ("#" + orderId);
            modalCustomer.textContent = button.dataset.customer;
            modalEmail.textContent = button.dataset.email;
            modalPhone.textContent = button.dataset.phone;
            modalPayment.textContent = button.dataset.payment;
            modalTotal.textContent = button.dataset.total;

            if (modalStatusSelect) {
                modalStatusSelect.value = button.dataset.statusValue;
            }

            const returnBank = button.dataset.returnBank;
            const returnAcc = button.dataset.returnAcc;
            const returnName = button.dataset.returnName;
            const returnReason = button.dataset.returnReason;
            const statusVal = button.dataset.statusValue;
            const payMethod = button.dataset.payment;
            const modalRefundBox = document.getElementById("modalRefundBox");
            if (modalRefundBox) {
                if (returnBank && returnBank.trim() !== "" && returnBank !== "null") {
                    document.getElementById("modalRefundBank").textContent = returnBank;
                    document.getElementById("modalRefundAcc").textContent = (returnAcc && returnAcc !== "null") ? returnAcc : "-";
                    document.getElementById("modalRefundName").textContent = (returnName && returnName !== "null") ? returnName : "-";
                    document.getElementById("modalRefundReason").textContent = (returnReason && returnReason !== "null") ? returnReason : "Không có";
                    modalRefundBox.style.display = "block";
                } else if (statusVal === 'cancelled' && payMethod && payMethod.toUpperCase() !== 'COD') {
                    // Khách hủy đơn đã thanh toán trước qua QR / Ngân hàng
                    document.getElementById("modalRefundBank").textContent = (payMethod === 'BANK' ? 'Chuyển khoản VietQR' : (payMethod === 'MOMO' ? 'Ví MoMo' : payMethod));
                    document.getElementById("modalRefundAcc").textContent = button.dataset.phone || "Liên hệ khách qua SĐT";
                    document.getElementById("modalRefundName").textContent = button.dataset.customer || "Khách hàng";
                    document.getElementById("modalRefundReason").textContent = (returnReason && returnReason !== "null") ? returnReason : "Khách hủy đơn hàng đã thanh toán trước qua mã QR";
                    modalRefundBox.style.display = "block";
                } else {
                    modalRefundBox.style.display = "none";
                }
            }

            orderDetailBody.innerHTML =
                '<tr><td colspan="6" style="text-align:center;">Đang tải...</td></tr>';

            orderModal.style.display = "flex";

            fetch(contextPath + "/admin/order-details?orderId=" + orderId)
                .then(function (res) {
                    if (!res.ok) {
                        throw new Error("HTTP " + res.status);
                    }
                    return res.json();
                })
                .then(function (details) {

                    currentOrderDetails = details;
                    orderDetailBody.innerHTML = "";

                    if (details.length === 0) {
                        orderDetailBody.innerHTML =
                            '<tr><td colspan="6" style="text-align:center;">Chưa có sản phẩm trong đơn hàng</td></tr>';
                        return;
                    }

                    const displayCode = orderCode || ("#" + orderId);
                    details.forEach(function (detail, index) {
                        const variantBadge = "<div style='margin-top:4px; font-size:12px; color:#4b5563;'><span style='background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe; padding:2px 8px; border-radius:12px; font-weight:600;'>Size: " + (detail.size || "M") + "</span> <span style='background:#fef3c7; color:#b45309; border:1px solid #fde68a; padding:2px 8px; border-radius:12px; font-weight:600; margin-left:6px;'>Màu: " + (detail.color || "Mặc định") + "</span></div>";

                        const row =
                            "<tr>" +
                            "<td>" + (index + 1) + "</td>" +
                            "<td><strong style='font-family:monospace; color:#b45309;'>" + displayCode + "</strong></td>" +
                            "<td>" + (detail.productName || ("SP #" + detail.productId)) + variantBadge + "</td>" +
                            "<td><strong>" + detail.quantity + "</strong></td>" +
                            "<td>" + formatMoney(detail.price) + "</td>" +
                            "<td><strong>" + formatMoney(detail.subtotal) + "</strong></td>" +
                            "</tr>";

                        orderDetailBody.insertAdjacentHTML("beforeend", row);
                    });
                })
                .catch(function (err) {
                    orderDetailBody.innerHTML =
                        '<tr><td colspan="6" style="text-align:center;">Lỗi tải dữ liệu</td></tr>';
                    console.error(err);
                });
        });
    });

    // =================================================
    // XUẤT HÓA ĐƠN RA ẢNH (PNG) TỪ MODAL CHI TIẾT
    // =================================================

    const exportOrderImgBtn = document.getElementById("exportOrderImgBtn");
    const copyOrderImgBtn = document.getElementById("copyOrderImgBtn");
    const printOrderBtn = document.getElementById("printOrderBtn");

    if (exportOrderImgBtn) {
        exportOrderImgBtn.addEventListener("click", function () {
            if (!currentOrderData || !window.ShopDuckInvoice) return;
            exportOrderImgBtn.disabled = true;
            const originalHtml = exportOrderImgBtn.innerHTML;
            exportOrderImgBtn.innerHTML = '<i class="bi bi-arrow-repeat spin-icon"></i> Đang xuất ảnh...';

            window.ShopDuckInvoice.exportInvoiceImage(
                currentOrderData,
                currentOrderDetails,
                null,
                function () {
                    exportOrderImgBtn.disabled = false;
                    exportOrderImgBtn.innerHTML = originalHtml;
                }
            );
        });
    }

    if (copyOrderImgBtn) {
        copyOrderImgBtn.addEventListener("click", function () {
            if (!currentOrderData || !window.ShopDuckInvoice) return;
            copyOrderImgBtn.disabled = true;
            const originalHtml = copyOrderImgBtn.innerHTML;
            copyOrderImgBtn.innerHTML = '<i class="bi bi-arrow-repeat spin-icon"></i> Đang sao chép...';

            window.ShopDuckInvoice.copyInvoiceImage(
                currentOrderData,
                currentOrderDetails,
                null,
                function () {
                    copyOrderImgBtn.disabled = false;
                    copyOrderImgBtn.innerHTML = originalHtml;
                }
            );
        });
    }

    if (printOrderBtn) {
        printOrderBtn.addEventListener("click", function () {
            if (!currentOrderData || !window.ShopDuckInvoice) return;
            window.ShopDuckInvoice.printInvoice(currentOrderData, currentOrderDetails);
        });
    }

    // =================================================
    // XUẤT NHANH HÓA ĐƠN TỪ DANH SÁCH BẢNG
    // =================================================

    document.addEventListener("click", function (event) {
        const quickBtn = event.target.closest(".export-order-img");
        if (!quickBtn || !window.ShopDuckInvoice) return;

        event.preventDefault();
        event.stopPropagation();

        const orderData = {
            id: quickBtn.dataset.id,
            code: quickBtn.dataset.code,
            customer: quickBtn.dataset.customer,
            email: quickBtn.dataset.email,
            phone: quickBtn.dataset.phone,
            address: quickBtn.dataset.address,
            payment: quickBtn.dataset.payment,
            date: quickBtn.dataset.date,
            total: quickBtn.dataset.total,
            rawTotal: quickBtn.dataset.rawTotal,
            discount: quickBtn.dataset.discount,
            status: quickBtn.dataset.statusValue || quickBtn.dataset.status
        };

        window.ShopDuckInvoice.quickExport(orderData, contextPath, quickBtn);
    });

    function closeModal() {
        orderModal.style.display = "none";
        currentOrderId = null;
    }

    document.getElementById("closeOrderModal").addEventListener("click", closeModal);
    document.getElementById("closeOrderModalBottom").addEventListener("click", closeModal);

    orderModal.addEventListener("click", function (event) {
        if (event.target === orderModal) {
            closeModal();
        }
    });


    // =================================================
    // CẬP NHẬT TRẠNG THÁI ĐƠN HÀNG
    // =================================================

    if (saveOrderStatusBtn) {

        saveOrderStatusBtn.addEventListener("click", function () {

            if (!currentOrderId || !modalStatusSelect) return;

            const newStatus = modalStatusSelect.value;

            saveOrderStatusBtn.disabled = true;
            saveOrderStatusBtn.textContent = "Đang cập nhật...";

            fetch(contextPath + "/admin/orders", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded"
                },
                body: "id=" + encodeURIComponent(currentOrderId)
                    + "&status=" + encodeURIComponent(newStatus)
            })
                .then(function (res) {
                    return res.json();
                })
                .then(function (data) {

                    if (data.success) {
                        updateRowStatus(currentOrderId, newStatus);
                        closeModal();
                    } else {
                        alert("Cập nhật trạng thái thất bại. Vui lòng thử lại.");
                    }

                })
                .catch(function () {
                    alert("Có lỗi xảy ra khi cập nhật trạng thái.");
                })
                .finally(function () {
                    saveOrderStatusBtn.disabled = false;
                    saveOrderStatusBtn.textContent = "Cập nhật trạng thái";
                });

        });

    }

    function updateRowStatus(orderId, newStatus) {

        const row = allRows.find(function (r) {
            const btn = r.querySelector(".view-order");
            return btn && btn.dataset.id === String(orderId);
        });

        if (!row) return;

        const oldStatus = row.dataset.status;

        row.dataset.status = newStatus;

        const statusSpan = row.querySelector(".order-status");

        if (statusSpan) {
            statusSpan.className = "order-status " + newStatus;
            statusSpan.textContent = STATUS_LABELS[newStatus] || newStatus;
        }

        const viewBtn = row.querySelector(".view-order");

        if (viewBtn) {
            viewBtn.dataset.statusValue = newStatus;
            viewBtn.dataset.status = STATUS_LABELS[newStatus] || newStatus;
        }

        updateStatCounts(oldStatus, newStatus);
        renderTable();

    }

    function updateStatCounts(oldStatus, newStatus) {

        if (oldStatus === newStatus) return;

        if (statCards[oldStatus]) {
            statCards[oldStatus].textContent =
                Math.max(0, parseInt(statCards[oldStatus].textContent, 10) - 1);
        }

        if (statCards[newStatus]) {
            statCards[newStatus].textContent =
                parseInt(statCards[newStatus].textContent, 10) + 1;
        }

    }

    // =================================================
    // XÓA ĐƠN HÀNG (DÀNH CHO ADMIN)
    // =================================================
    document.querySelectorAll(".delete-order-btn").forEach(function (button) {
        button.addEventListener("click", function (e) {
            e.stopPropagation();
            const orderId = this.dataset.id;
            const orderCode = this.dataset.code || ("#" + orderId);
            if (confirm("Bạn có chắc chắn muốn xóa đơn hàng " + orderCode + " không?\nHành động này sẽ xóa vĩnh viễn đơn hàng và toàn bộ chi tiết đơn hàng khỏi hệ thống!")) {
                fetch(contextPath + "/admin/orders", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
                    body: "id=" + encodeURIComponent(orderId) + "&action=delete"
                })
                    .then(function (res) { return res.json(); })
                    .then(function (data) {
                        if (data && data.success) {
                            alert("Đã xóa vĩnh viễn đơn hàng " + orderCode + " thành công!");
                            window.location.reload();
                        } else {
                            alert("Không thể xóa đơn hàng " + orderCode + "! Vui lòng thử lại sau.");
                        }
                    })
                    .catch(function (err) {
                        alert("Lỗi kết nối khi xóa đơn hàng: " + err);
                    });
            }
        });
    });

}); 