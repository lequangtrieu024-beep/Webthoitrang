// SHOPDUCK - HEADER USER DROPDOWN SCRIPT

document.addEventListener("DOMContentLoaded", function () {
    const dropdownWrapper = document.getElementById("headerUserDropdown");
    const dropdownTrigger = document.getElementById("userDropdownTrigger");

    if (dropdownWrapper && dropdownTrigger) {
        dropdownTrigger.addEventListener("click", function (e) {
            e.stopPropagation();
            dropdownWrapper.classList.toggle("active");
        });

        document.addEventListener("click", function (e) {
            if (!dropdownWrapper.contains(e.target)) {
                dropdownWrapper.classList.remove("active");
            }
        });
    }
});
