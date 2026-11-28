document.addEventListener("DOMContentLoaded", function () {

    console.log("STATISTICS.JS ĐÃ CHẠY");

    // =====================================
    // FILTER BUTTONS — GỬI REQUEST THẬT LÊN SERVLET
    // =====================================

    const filterButtons = document.querySelectorAll(
        ".statistics-filter-btn"
    );

    filterButtons.forEach(function (button) {

        button.addEventListener("click", function () {

            const period = this.dataset.period;

            console.log("CHUYỂN KỲ THỐNG KÊ:", period);

            const url = new URL(window.location.href);
            url.searchParams.set("period", period);

            window.location.href = url.toString();

        });

    });

});