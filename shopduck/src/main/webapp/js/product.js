document.addEventListener("DOMContentLoaded", function () {

    const contextPath = document.body.dataset.contextPath || "";
    const categoryButtons = document.querySelectorAll(".category-btn");
    const productCards = document.querySelectorAll(".product-card");
    const searchInput = document.getElementById("productSearch");
    const noProduct = document.getElementById("noProduct");

    let currentCategory = "all";
    let currentPriceRange = "all";
    let currentColor = "all";
    let currentSort = "newest";

    const productGrid = document.getElementById("productGrid");
    const sortSelect = document.getElementById("productSort");
    const resetBtn = document.getElementById("resetFilterBtn");

    const pricePills = document.querySelectorAll(".price-filter .filter-pill");
    const colorPills = document.querySelectorAll(".color-filter .filter-pill");

    // =====================================================
    // HÀM BỎ DẤU TIẾNG VIỆT & TÌM KIẾM THÔNG MINH
    // =====================================================

    function removeVietnameseAccents(str) {
        if (!str) return "";
        return str
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
            .replace(/[đĐ]/g, "d")
            .toLowerCase();
    }

    function calculateCardSearchScore(card, rawKeyword) {
        if (!rawKeyword) return 1;

        const kwLower = rawKeyword.trim().toLowerCase();
        const kwUnaccent = removeVietnameseAccents(kwLower);
        const tokens = kwLower.split(/\s+/).filter(Boolean);
        const tokensUnaccent = kwUnaccent.split(/\s+/).filter(Boolean);

        const name = (card.dataset.name || "").toLowerCase();
        const nameUnaccent = removeVietnameseAccents(name);

        const code = (card.dataset.code || "").toLowerCase();
        const desc = (card.dataset.description || "").toLowerCase();
        const descUnaccent = removeVietnameseAccents(desc);

        const colors = (card.dataset.colors || "").toLowerCase();
        const colorsUnaccent = removeVietnameseAccents(colors);

        const supplier = (card.dataset.supplier || "").toLowerCase();
        const supplierUnaccent = removeVietnameseAccents(supplier);

        const catName = (card.dataset.categoryName || "").toLowerCase();
        const catNameUnaccent = removeVietnameseAccents(catName);

        const subCatName = (card.dataset.subcategoryName || "").toLowerCase();
        const subCatNameUnaccent = removeVietnameseAccents(subCatName);

        let score = 0;

        // 1. Khớp nguyên cụm từ tìm kiếm
        if (name.includes(kwLower)) {
            score += 120;
        } else if (nameUnaccent.includes(kwUnaccent)) {
            score += 90;
        }

        if (code === kwLower) {
            score += 150;
        } else if (code.includes(kwLower)) {
            score += 70;
        }

        if (colors.includes(kwLower) || colorsUnaccent.includes(kwUnaccent)) {
            score += 60;
        }

        if (supplier.includes(kwLower) || supplierUnaccent.includes(kwUnaccent)) {
            score += 50;
        }

        if (catName.includes(kwLower) || catNameUnaccent.includes(kwUnaccent)
                || subCatName.includes(kwLower) || subCatNameUnaccent.includes(kwUnaccent)) {
            score += 40;
        }

        if (desc.includes(kwLower) || descUnaccent.includes(kwUnaccent)) {
            score += 20;
        }

        // 2. Khớp từng từ khóa riêng lẻ
        let matchedTokens = 0;
        for (let i = 0; i < tokens.length; i++) {
            const t = tokens[i];
            const tu = tokensUnaccent[i];
            let tokenMatched = false;

            if (name.includes(t) || nameUnaccent.includes(tu)) {
                score += 35;
                tokenMatched = true;
            }
            if (code.includes(t)) {
                score += 40;
                tokenMatched = true;
            }
            if (colors.includes(t) || colorsUnaccent.includes(tu)) {
                score += 35;
                tokenMatched = true;
            }
            if (supplier.includes(t) || supplierUnaccent.includes(tu)) {
                score += 25;
                tokenMatched = true;
            }
            if (catName.includes(t) || catNameUnaccent.includes(tu)
                    || subCatName.includes(t) || subCatNameUnaccent.includes(tu)) {
                score += 20;
                tokenMatched = true;
            }
            if (desc.includes(t) || descUnaccent.includes(tu)) {
                score += 10;
                tokenMatched = true;
            }

            if (tokenMatched) {
                matchedTokens++;
            }
        }

        if (tokens.length > 1 && matchedTokens < Math.ceil(tokens.length * 0.5)) {
            return 0;
        }

        if (matchedTokens === tokens.length) {
            score += 60;
        }

        return score;
    }

    // =====================================================
    // LỌC ĐA TIÊU CHÍ - Áp dụng đồng thời tất cả điều kiện
    // =====================================================

    function applyFilter() {

        const keyword = searchInput
            ? searchInput.value.trim()
            : "";

        let visibleCount = 0;
        let cardList = Array.from(productCards);

        cardList.forEach(function (card) {

            const cardCategory = card.dataset.category;
            const cardName = card.dataset.name || "";
            const cardPrice = parseFloat(card.dataset.price) || 0;
            const cardColors = (card.dataset.colors || "").toLowerCase();

            // 1. Lọc theo Danh mục
            const matchCategory =
                currentCategory === "all" || cardCategory === currentCategory;

            // 2. Lọc theo Từ khóa tìm kiếm (Smart Scoring)
            const searchScore = calculateCardSearchScore(card, keyword);
            const matchKeyword = keyword === "" || searchScore > 0;
            card._searchScore = searchScore;

            // 3. Lọc theo Khoảng giá
            let matchPrice = true;
            if (currentPriceRange === "under200") {
                matchPrice = cardPrice < 200000;
            } else if (currentPriceRange === "200to500") {
                matchPrice = cardPrice >= 200000 && cardPrice <= 500000;
            } else if (currentPriceRange === "above500") {
                matchPrice = cardPrice > 500000;
            }

            // 4. Lọc theo Màu sắc
            let matchColor = true;
            if (currentColor !== "all") {
                const normC = currentColor.toLowerCase();
                const normCUnaccent = removeVietnameseAccents(normC);
                const colorsUnaccent = removeVietnameseAccents(cardColors);
                matchColor = cardColors.includes(normC) || colorsUnaccent.includes(normCUnaccent)
                    || cardName.includes(normC) || removeVietnameseAccents(cardName).includes(normCUnaccent);
            }

            if (matchCategory && matchKeyword && matchPrice && matchColor) {
                card.style.display = "";
                visibleCount++;
            } else {
                card.style.display = "none";
            }
        });

        // Sắp xếp các sản phẩm đang hiển thị
        if (productGrid) {
            const sortedCards = cardList.slice().sort(function (a, b) {
                // Nếu đang tìm kiếm và đang ở chế độ xem mặc định, ưu tiên xếp theo độ khớp cao nhất
                if (keyword !== "" && currentSort === "newest") {
                    const scoreA = a._searchScore || 0;
                    const scoreB = b._searchScore || 0;
                    if (scoreA !== scoreB) {
                        return scoreB - scoreA;
                    }
                }

                const priceA = parseFloat(a.dataset.price) || 0;
                const priceB = parseFloat(b.dataset.price) || 0;
                const nameA = a.dataset.name || "";
                const nameB = b.dataset.name || "";
                const idA = parseInt(a.dataset.id) || 0;
                const idB = parseInt(b.dataset.id) || 0;

                switch (currentSort) {
                    case "priceAsc":
                        return priceA - priceB;
                    case "priceDesc":
                        return priceB - priceA;
                    case "nameAsc":
                        return nameA.localeCompare(nameB, "vi");
                    case "newest":
                    default:
                        return idB - idA;
                }
            });

            sortedCards.forEach(function (card) {
                productGrid.appendChild(card);
            });
        }

        if (noProduct) {
            noProduct.style.display = visibleCount === 0 ? "flex" : "none";
        }
    }


    // =====================================================
    // CATEGORY - click để lọc
    // =====================================================

    categoryButtons.forEach(function (btn) {

        btn.addEventListener("click", function () {

            categoryButtons.forEach(function (b) {
                b.classList.remove("active");
            });

            btn.classList.add("active");

            currentCategory = btn.dataset.category;

            applyFilter();
        });

    });

    // =====================================================
    // URL PARAMETERS (?category=..., ?color=...)
    // =====================================================
    const urlParams = new URLSearchParams(window.location.search);
    const catParam = urlParams.get("category") || urlParams.get("cat");
    if (catParam) {
        currentCategory = catParam;
        categoryButtons.forEach(function (b) {
            b.classList.toggle("active", b.dataset.category === catParam);
        });
    }

    const colorUrlParam = urlParams.get("color");
    if (colorUrlParam) {
        currentColor = colorUrlParam.toLowerCase();
        colorPills.forEach(function (p) {
            const pVal = (p.dataset.colorVal || "").toLowerCase();
            p.classList.toggle("active", pVal === currentColor);
        });
    }

    // =====================================================
    // COLOR FILTER - click để lọc
    // =====================================================
    colorPills.forEach(function (pill) {
        pill.addEventListener("click", function () {
            colorPills.forEach(p => p.classList.remove("active"));
            pill.classList.add("active");
            currentColor = pill.dataset.colorVal || "all";
            applyFilter();
        });
    });

    // =====================================================
    // PRICE RANGE - click để lọc
    // =====================================================
    pricePills.forEach(function (pill) {
        pill.addEventListener("click", function () {
            pricePills.forEach(p => p.classList.remove("active"));
            pill.classList.add("active");
            currentPriceRange = pill.dataset.priceRange || "all";
            applyFilter();
        });
    });

    // =====================================================
    // SORT
    // =====================================================
    if (sortSelect) {
        sortSelect.addEventListener("change", function () {
            currentSort = sortSelect.value;
            applyFilter();
        });
    }

    // =====================================================
    // RESET FILTERS
    // =====================================================
    if (resetBtn) {
        resetBtn.addEventListener("click", function () {
            currentCategory = "all";
            currentPriceRange = "all";
            currentColor = "all";
            currentSort = "newest";

            categoryButtons.forEach(b => b.classList.toggle("active", b.dataset.category === "all"));
            pricePills.forEach(p => p.classList.toggle("active", p.dataset.priceRange === "all"));
            colorPills.forEach(p => p.classList.toggle("active", (p.dataset.colorVal || "all") === "all"));
            if (sortSelect) sortSelect.value = "newest";
            if (searchInput) searchInput.value = "";

            applyFilter();
            showToast("Đã đặt lại tất cả bộ lọc");
        });
    }

    // =====================================================
    // SEARCH - lọc theo tên khi gõ (client-side, tức thì)
    // =====================================================

    if (searchInput) {

        searchInput.addEventListener("input", function () {
            applyFilter();
        });
    }

    applyFilter();


    // =====================================================
    // TOAST NOTIFICATION
    // =====================================================

    function showToast(message, isSuccess = true) {
        let container = document.getElementById("shopduckToastContainer");
        if (!container) {
            container = document.createElement("div");
            container.id = "shopduckToastContainer";
            container.style.cssText = "position: fixed; bottom: 25px; right: 25px; z-index: 99999; display: flex; flex-direction: column; gap: 10px; pointer-events: none;";
            document.body.appendChild(container);
        }

        const toast = document.createElement("div");
        toast.style.cssText = "pointer-events: auto; background: #111; color: #fff; padding: 14px 20px; border-radius: 8px; font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 12px; box-shadow: 0 8px 30px rgba(0,0,0,0.25); transform: translateY(20px); opacity: 0; transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);";

        const icon = isSuccess ? '<i class="bi bi-bag-check-fill" style="color: #10b981; font-size: 18px;"></i>' : '<i class="bi bi-exclamation-circle-fill" style="color: #ef4444; font-size: 18px;"></i>';
        toast.innerHTML = icon + '<span>' + message + '</span>';

        container.appendChild(toast);

        // Hiệu ứng trượt lên
        setTimeout(function () {
            toast.style.transform = "translateY(0)";
            toast.style.opacity = "1";
        }, 10);

        // Tự biến mất sau 3s
        setTimeout(function () {
            toast.style.transform = "translateY(20px)";
            toast.style.opacity = "0";
            setTimeout(function () {
                toast.remove();
            }, 300);
        }, 3000);
    }


    // =====================================================
    // ADD TO CART BUTTON CLICK (.product-cart)
    // =====================================================

    const cartButtons = document.querySelectorAll(".product-cart");

    cartButtons.forEach(function (btn) {
        btn.addEventListener("click", function (e) {
            e.preventDefault();
            e.stopPropagation();

            if (btn.hasAttribute("disabled")) {
                return;
            }

            const productId = btn.dataset.productId;
            if (!productId) return;

            // Hiệu ứng bấm nút
            const originalHtml = btn.innerHTML;
            btn.innerHTML = '<span class="spinner-border spinner-border-sm" style="width: 14px; height: 14px; border: 2px solid #fff; border-top-color: transparent; border-radius: 50%; display: inline-block; animation: spin 0.6s linear infinite;"></span>';
            btn.disabled = true;

            const formData = new URLSearchParams();
            formData.append("action", "add");
            formData.append("productId", productId);
            formData.append("quantity", 1);

            fetch(contextPath + "/cart", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: formData.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                btn.innerHTML = originalHtml;
                btn.disabled = false;

                if (data.success) {
                    // Cập nhật số lượng trên các badge giỏ hàng
                    document.querySelectorAll(".cart-badge").forEach(function (badge) {
                        badge.textContent = data.cartCount;
                        // Hiệu ứng nảy badge
                        badge.style.transform = "scale(1.3)";
                        setTimeout(function () {
                            badge.style.transform = "scale(1)";
                        }, 200);
                    });

                    showToast("Đã thêm \"" + (data.productName || "Sản phẩm") + "\" vào giỏ hàng!");
                } else if (data.requireLogin) {
                    showToast(data.message || "Vui lòng đăng nhập để thêm vào giỏ hàng!", false);
                    setTimeout(function () {
                        const currentUrl = window.location.pathname + window.location.search;
                        window.location.href = contextPath + "/login?redirect=" + encodeURIComponent(currentUrl) + "&msg=need_login";
                    }, 1200);
                } else {
                    showToast(data.message || "Không thể thêm vào giỏ hàng!", false);
                }
            })
            .catch(function (err) {
                console.error("Lỗi thêm vào giỏ hàng:", err);
                btn.innerHTML = originalHtml;
                btn.disabled = false;
                showToast("Lỗi kết nối máy chủ, vui lòng thử lại!", false);
            });
        });
    });

});