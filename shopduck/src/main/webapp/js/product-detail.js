// =====================================================
// SHOPDUCK - PRODUCT DETAIL JAVASCRIPT
// Luxury Vertical Gallery, Interactive Zoom, Variant Sync & Cart
// =====================================================

document.addEventListener("DOMContentLoaded", function () {
    const contextPath = document.body.dataset.contextPath || "";

    // =====================================================
    // 1. GALLERY & COLOR VARIANT SWITCHING (LUXURY VERTICAL)
    // =====================================================

    const mainProductImage = document.getElementById("mainProductImage");
    const mainImageStage = document.getElementById("mainImageStage");
    const mainImageContainer = document.getElementById("mainImageContainer");
    const galleryCounter = document.getElementById("galleryCounter");
    const productThumbnails = document.getElementById("productThumbnails");
    const thumbnailItems = document.querySelectorAll(".thumbnail-item");
    const thumbnailsIndicatorBar = document.getElementById("thumbnailsIndicatorBar");
    const colorButtons = document.querySelectorAll(".color-btn");
    const selectedColorLabel = document.getElementById("selectedColor");
    const galleryPrevBtn = document.getElementById("galleryPrevBtn");
    const galleryNextBtn = document.getElementById("galleryNextBtn");
    const galleryZoomBtn = document.getElementById("galleryZoomBtn");

    let currentIndex = 0;

    // Danh sách thumbnail hiện đang hiển thị theo bộ lọc màu
    function getVisibleThumbs() {
        return Array.from(thumbnailItems).filter(function (t) {
            return !t.classList.contains("thumb-hidden") && t.style.display !== "none";
        });
    }

    // Cập nhật vị trí thanh Indicator dọc
    function updateIndicator(index) {
        const visible = getVisibleThumbs();
        const count = visible.length;
        if (!thumbnailsIndicatorBar || count <= 1) return;
        const barHeight = Math.max(16, 100 / count);
        thumbnailsIndicatorBar.style.height = barHeight + "%";
        const maxTop = 100 - barHeight;

        // Vị trí relative trong danh sách visible
        const posInVisible = Math.max(0, visible.findIndex(function (t) {
            return parseInt(t.dataset.index) === index;
        }));
        const topPercent = (posInVisible / Math.max(1, count - 1)) * maxTop;
        thumbnailsIndicatorBar.style.top = topPercent + "%";
    }

    // Chuyển ảnh chính theo vị trí index
    function setActiveImage(index, syncColor) {
        if (syncColor === undefined) syncColor = true;
        if (thumbnailItems.length === 0) return;

        const targetThumb = thumbnailItems[index];
        if (!targetThumb) return;

        currentIndex = index;
        const newImageUrl = targetThumb.dataset.image;
        const colorName = targetThumb.dataset.color;

        // Reset zoom nếu đang zoom
        if (mainProductImage) {
            mainProductImage.style.transform = "scale(1)";
            mainProductImage.style.transformOrigin = "center center";

            // Hiệu ứng mờ nhẹ đổi ảnh mượt mà
            if (newImageUrl) {
                mainProductImage.style.opacity = "0.35";
                setTimeout(function () {
                    mainProductImage.src = newImageUrl;
                    mainProductImage.style.opacity = "1";
                }, 100);
            }
        }

        // Cập nhật trạng thái thumbnail active & tự động cuộn đến thumbnail
        const visible = getVisibleThumbs();
        thumbnailItems.forEach(function (thumb) {
            if (parseInt(thumb.dataset.index) === currentIndex) {
                thumb.classList.add("active");
                thumb.scrollIntoView({ behavior: "smooth", block: "nearest", inline: "nearest" });
            } else {
                thumb.classList.remove("active");
            }
        });

        // Cập nhật thanh trượt indicator dọc
        updateIndicator(currentIndex);

        // Cập nhật bộ đếm ảnh theo danh sách visible
        if (galleryCounter) {
            const posInVisible = visible.findIndex(function (t) {
                return parseInt(t.dataset.index) === currentIndex;
            });
            const currentCount = (posInVisible >= 0 ? posInVisible + 1 : 1);
            galleryCounter.textContent = currentCount + " / " + (visible.length || 1);
        }

        // Đồng bộ sang nút chọn màu nếu ảnh này gắn với một màu cụ thể
        if (syncColor && colorName) {
            colorButtons.forEach(function (btn) {
                if (btn.dataset.color && btn.dataset.color.trim().toLowerCase() === colorName.trim().toLowerCase()) {
                    btn.classList.add("active");
                    if (selectedColorLabel) {
                        selectedColorLabel.textContent = btn.dataset.color;
                    }
                    updateSelectedColorStock(btn);
                } else {
                    btn.classList.remove("active");
                }
            });
        }
    }

    // Tìm index visible kế tiếp hoặc trước đó
    function stepVisible(delta) {
        const visible = getVisibleThumbs();
        if (visible.length === 0) return;
        const pos = visible.findIndex(function (t) {
            return parseInt(t.dataset.index) === currentIndex;
        });
        let nextPos;
        if (pos === -1) {
            nextPos = 0;
        } else {
            nextPos = (pos + delta + visible.length) % visible.length;
        }
        const nextIdx = parseInt(visible[nextPos].dataset.index);
        setActiveImage(nextIdx, false);
    }

    // Sự kiện click & hover vào Thumbnail
    let thumbHoverTimer = null;
    thumbnailItems.forEach(function (thumb) {
        const idx = parseInt(thumb.dataset.index);
        thumb.addEventListener("click", function () {
            setActiveImage(idx, true);
        });

        thumb.addEventListener("mouseenter", function () {
            clearTimeout(thumbHoverTimer);
            thumbHoverTimer = setTimeout(function () {
                setActiveImage(idx, true);
            }, 120);
        });

        thumb.addEventListener("mouseleave", function () {
            clearTimeout(thumbHoverTimer);
        });
    });

    // Sự kiện click nút Prev / Next trên ảnh chính
    if (galleryPrevBtn) {
        galleryPrevBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            stepVisible(-1);
        });
    }

    if (galleryNextBtn) {
        galleryNextBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            stepVisible(1);
        });
    }

    // =====================================================
    // 2. TƯƠNG TÁC ZOOM SOI CHI TIẾT VẢI (CURSOR MAGNIFIER)
    // =====================================================

    if (mainImageStage && mainProductImage) {
        mainImageStage.addEventListener("mousemove", function (e) {
            const rect = mainImageStage.getBoundingClientRect();
            const x = e.clientX - rect.left;
            const y = e.clientY - rect.top;

            const xPercent = (x / rect.width) * 100;
            const yPercent = (y / rect.height) * 100;

            mainProductImage.style.transformOrigin = xPercent + "% " + yPercent + "%";
            mainProductImage.style.transform = "scale(2.2)";
        });

        mainImageStage.addEventListener("mouseleave", function () {
            mainProductImage.style.transform = "scale(1)";
            mainProductImage.style.transformOrigin = "center center";
        });
    }

    // =====================================================
    // 3. ĐIỀU HƯỚNG BẰNG BÀN PHÍM & VUỐT CẢM ỨNG
    // =====================================================

    document.addEventListener("keydown", function (e) {
        if (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA") return;
        if (e.key === "ArrowLeft") {
            stepVisible(-1);
        } else if (e.key === "ArrowRight") {
            stepVisible(1);
        }
    });

    let touchStartX = 0;
    let touchEndX = 0;
    if (mainImageContainer) {
        mainImageContainer.addEventListener("touchstart", function (e) {
            touchStartX = e.changedTouches[0].screenX;
        }, { passive: true });

        mainImageContainer.addEventListener("touchend", function (e) {
            touchEndX = e.changedTouches[0].screenX;
            const diff = touchEndX - touchStartX;
            if (Math.abs(diff) > 45) {
                if (diff < 0) {
                    stepVisible(1);
                } else {
                    stepVisible(-1);
                }
            }
        }, { passive: true });
    }

    // =====================================================
    // 4. CHỌN MÀU -> CHỈ HIỆN ẢNH CHI TIẾT CỦA MÀU ĐÓ
    // =====================================================

    function filterGalleryByColor(targetColor, targetImageUrl) {
        if (!targetColor) return;
        const normTarget = targetColor.trim().toLowerCase();

        let firstMatchIdx = -1;
        let matchCount = 0;

        thumbnailItems.forEach(function (thumb) {
            const thumbColor = (thumb.dataset.color || "").trim().toLowerCase();
            // Khớp màu đã chọn (chính xác hoặc tiền tố/chứa tên màu)
            const isMatch = thumbColor && (
                thumbColor === normTarget ||
                thumbColor.startsWith(normTarget + " ") ||
                thumbColor.startsWith(normTarget + "-") ||
                thumbColor.startsWith(normTarget + "_") ||
                thumbColor.includes(normTarget)
            );
            if (isMatch) {
                thumb.classList.remove("thumb-hidden");
                thumb.style.removeProperty("display");
                matchCount++;
                const idx = parseInt(thumb.dataset.index);
                if (firstMatchIdx === -1) {
                    firstMatchIdx = idx;
                }
            } else {
                thumb.classList.add("thumb-hidden");
                thumb.style.setProperty("display", "none", "important");
            }
        });

        // Nếu màu này không có thumbnail nào trong gallery thì hiển thị lại tất cả để không trống
        if (matchCount === 0) {
            thumbnailItems.forEach(function (thumb) {
                thumb.classList.remove("thumb-hidden");
                thumb.style.removeProperty("display");
            });
            if (mainProductImage && targetImageUrl) {
                mainProductImage.style.opacity = "0.35";
                setTimeout(function () {
                    mainProductImage.src = targetImageUrl;
                    mainProductImage.style.opacity = "1";
                }, 100);
            }
            if (galleryCounter) {
                galleryCounter.textContent = "1 / " + thumbnailItems.length;
            }
            return;
        }

        // Chuyển ngay ảnh chính sang ảnh chi tiết đầu tiên của màu đấy
        if (firstMatchIdx !== -1) {
            setActiveImage(firstMatchIdx, false);
        } else if (mainProductImage && targetImageUrl) {
            mainProductImage.style.opacity = "0.35";
            setTimeout(function () {
                mainProductImage.src = targetImageUrl;
                mainProductImage.style.opacity = "1";
            }, 100);
        }

        if (galleryCounter) {
            galleryCounter.textContent = "1 / " + matchCount;
        }
        updateIndicator(firstMatchIdx);
    }

    function updateSelectedColorStock(btn) {
        if (!btn) return;
        const colorName = btn.dataset.color || "";
        const rawStock = btn.dataset.stock;
        const stock = (rawStock !== undefined && rawStock !== "") ? parseInt(rawStock) : 99;

        const selectedColorStockLabel = document.getElementById("selectedColorStock");
        const quantityInput = document.getElementById("quantity");
        const addToCartBtn = document.getElementById("addToCartButton");
        const buyNowBtn = document.getElementById("buyNowButton");

        if (selectedColorStockLabel) {
            selectedColorStockLabel.classList.remove("low-stock", "out-stock");
            if (stock > 0) {
                if (stock <= 5) {
                    selectedColorStockLabel.classList.add("low-stock");
                    selectedColorStockLabel.textContent = "(Chỉ còn " + stock + " sản phẩm)";
                } else {
                    selectedColorStockLabel.textContent = "(Còn " + stock + " sản phẩm)";
                }
            } else {
                selectedColorStockLabel.classList.add("out-stock");
                selectedColorStockLabel.textContent = "(Hết hàng)";
            }
        }

        if (quantityInput) {
            if (stock <= 0) {
                quantityInput.max = 0;
                quantityInput.value = 0;
                quantityInput.disabled = true;
            } else {
                quantityInput.disabled = false;
                quantityInput.max = stock;
                let curVal = parseInt(quantityInput.value) || 1;
                if (curVal > stock) {
                    quantityInput.value = stock;
                } else if (curVal < 1) {
                    quantityInput.value = 1;
                }
            }
        }

        if (addToCartBtn) {
            const spanText = addToCartBtn.querySelector("span");
            if (stock <= 0) {
                addToCartBtn.disabled = true;
                addToCartBtn.classList.add("disabled");
                if (spanText) spanText.textContent = "Màu này đã hết hàng";
            } else {
                addToCartBtn.disabled = false;
                addToCartBtn.classList.remove("disabled");
                if (spanText) spanText.textContent = "Thêm vào giỏ hàng";
            }
        }

        if (buyNowBtn) {
            if (stock <= 0) {
                buyNowBtn.disabled = true;
                buyNowBtn.classList.add("disabled");
            } else {
                buyNowBtn.disabled = false;
                buyNowBtn.classList.remove("disabled");
            }
        }
    }

    colorButtons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            const targetColor = btn.dataset.color || "";
            const targetImageUrl = btn.dataset.image || "";

            // Cập nhật giao diện nút màu
            colorButtons.forEach(function (b) {
                b.classList.remove("active");
            });
            btn.classList.add("active");

            if (selectedColorLabel && targetColor) {
                selectedColorLabel.textContent = targetColor;
            }

            // Cập nhật tồn kho theo màu được chọn
            updateSelectedColorStock(btn);

            // Lọc gallery: chỉ hiện ảnh chi tiết của màu đó
            filterGalleryByColor(targetColor, targetImageUrl);
        });
    });

    // Tự động kích hoạt lọc màu theo màu active ban đầu
    const initialActiveColorBtn = document.querySelector(".color-btn.active");
    if (initialActiveColorBtn && initialActiveColorBtn.dataset.color) {
        updateSelectedColorStock(initialActiveColorBtn);
        filterGalleryByColor(initialActiveColorBtn.dataset.color, initialActiveColorBtn.dataset.image);
    } else if (thumbnailItems.length > 0 && thumbnailItems[0].dataset.color) {
        filterGalleryByColor(thumbnailItems[0].dataset.color, thumbnailItems[0].dataset.image);
    } else {
        updateIndicator(0);
    }

    // =====================================================
    // 5. FULLSCREEN LIGHTBOX (Phóng to ảnh toàn màn hình)
    // =====================================================

    const lightboxModal = document.getElementById("lightboxModal");
    const lightboxImage = document.getElementById("lightboxImage");
    const lightboxCloseBtn = document.getElementById("lightboxCloseBtn");
    const lightboxPrevBtn = document.getElementById("lightboxPrevBtn");
    const lightboxNextBtn = document.getElementById("lightboxNextBtn");

    function openLightbox() {
        if (!lightboxModal || !mainProductImage) return;
        if (lightboxImage) {
            lightboxImage.src = mainProductImage.src;
        }
        lightboxModal.classList.add("active");
        document.body.style.overflow = "hidden";
    }

    function closeLightbox() {
        if (!lightboxModal) return;
        lightboxModal.classList.remove("active");
        document.body.style.overflow = "";
    }

    if (galleryZoomBtn) {
        galleryZoomBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            openLightbox();
        });
    }

    if (mainImageStage) {
        mainImageStage.addEventListener("dblclick", function () {
            openLightbox();
        });
    }

    if (lightboxCloseBtn) {
        lightboxCloseBtn.addEventListener("click", closeLightbox);
    }

    if (lightboxModal) {
        lightboxModal.addEventListener("click", function (e) {
            if (e.target === lightboxModal) {
                closeLightbox();
            }
        });
    }

    if (lightboxPrevBtn) {
        lightboxPrevBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            stepVisible(-1);
            if (lightboxImage && mainProductImage) {
                setTimeout(function () { lightboxImage.src = mainProductImage.src; }, 100);
            }
        });
    }

    if (lightboxNextBtn) {
        lightboxNextBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            stepVisible(1);
            if (lightboxImage && mainProductImage) {
                setTimeout(function () { lightboxImage.src = mainProductImage.src; }, 100);
            }
        });
    }

    document.addEventListener("keydown", function (e) {
        if (lightboxModal && lightboxModal.classList.contains("active")) {
            if (e.key === "Escape") {
                closeLightbox();
            } else if (e.key === "ArrowLeft") {
                if (lightboxPrevBtn) lightboxPrevBtn.click();
            } else if (e.key === "ArrowRight") {
                if (lightboxNextBtn) lightboxNextBtn.click();
            }
        }
    });

    // 4. SIZE - CHỌN KÍCH THƯỚC & MODAL HƯỚNG DẪN SIZE CAO CẤP
    // =====================================================

    const sizeGuideModal = document.getElementById("sizeGuideModal");
    const openSizeGuideBtn = document.getElementById("openSizeGuideBtn");
    const closeSizeGuideBtn = document.getElementById("closeSizeGuideBtn");

    function openSizeModal() {
        if (!sizeGuideModal) return;
        sizeGuideModal.classList.add("active");
        document.body.style.overflow = "hidden";

        // Tự động kích hoạt tab phù hợp với loại sản phẩm
        const defaultTab = sizeGuideModal.dataset.defaultTab || "tab-ao";
        switchSizeTab(defaultTab);
    }

    function closeSizeModal() {
        if (!sizeGuideModal) return;
        sizeGuideModal.classList.remove("active");
        document.body.style.overflow = "";
    }

    if (openSizeGuideBtn) {
        openSizeGuideBtn.addEventListener("click", openSizeModal);
    }

    if (closeSizeGuideBtn) {
        closeSizeGuideBtn.addEventListener("click", closeSizeModal);
    }

    if (sizeGuideModal) {
        sizeGuideModal.addEventListener("click", function (e) {
            if (e.target === sizeGuideModal) {
                closeSizeModal();
            }
        });
    }

    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape" && sizeGuideModal && sizeGuideModal.classList.contains("active")) {
            closeSizeModal();
        }
    });

    // Chuyển tab trong modal
    const sizeTabButtons = document.querySelectorAll(".size-tab-btn");
    const sizeTabPanes = document.querySelectorAll(".size-tab-pane");

    function switchSizeTab(targetTabId) {
        sizeTabButtons.forEach(function (btn) {
            if (btn.dataset.target === targetTabId) {
                btn.classList.add("active");
            } else {
                btn.classList.remove("active");
            }
        });

        sizeTabPanes.forEach(function (pane) {
            if (pane.id === targetTabId) {
                pane.classList.add("active");
            } else {
                pane.classList.remove("active");
            }
        });
    }

    sizeTabButtons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            switchSizeTab(btn.dataset.target);
        });
    });

    // Chọn size trực tiếp từ các nút size trên trang
    let sizeButtons = document.querySelectorAll(".size-btn");

    function bindSizeButtons() {
        sizeButtons = document.querySelectorAll(".size-btn");
        sizeButtons.forEach(function (btn) {
            btn.onclick = function () {
                sizeButtons.forEach(b => b.classList.remove("active"));
                btn.classList.add("active");
            };
        });
    }
    bindSizeButtons();

    // Hàm áp dụng size từ modal vào sản phẩm
    function applySelectedSizeToProduct(targetSize) {
        bindSizeButtons();
        let matched = false;
        sizeButtons.forEach(function (b) {
            if (b.textContent.trim().toUpperCase() === targetSize.trim().toUpperCase()) {
                sizeButtons.forEach(x => x.classList.remove("active"));
                b.classList.add("active");
                matched = true;
            }
        });

        closeSizeModal();
        if (matched) {
            showToast("Đã chọn Size " + targetSize + " cho bạn thành công! ✨", true);
        } else {
            showToast("Gợi ý Size " + targetSize + " đã được ghi nhận! ✨", true);
        }
    }

    // 1. Máy tính Size Áo
    const btnCalculateShirt = document.getElementById("btnCalculateShirt");
    const shirtRecommendedSize = document.getElementById("shirtRecommendedSize");
    const shirtRecommendationNote = document.getElementById("shirtRecommendationNote");
    const btnApplyShirtSize = document.getElementById("btnApplyShirtSize");

    if (btnCalculateShirt) {
        btnCalculateShirt.addEventListener("click", function () {
            const h = parseFloat(document.getElementById("calcShirtHeight").value) || 170;
            const w = parseFloat(document.getElementById("calcShirtWeight").value) || 62;
            const fit = document.getElementById("calcShirtFit").value;

            let size = "M";
            let note = "";

            if (w < 54) {
                size = (fit === "loose" && h >= 165) ? "M" : "S";
                note = "Vừa vặn với cân nặng " + w + "kg, tôn dáng người gọn gàng.";
            } else if (w < 65) {
                size = (fit === "loose" || h >= 172) ? "L" : "M";
                note = (size === "L") ? "Mặc form rộng rãi, thoải mái layer." : "Form Regular vừa vặn, chuẩn form nam tính.";
            } else if (w < 75) {
                size = (fit === "loose" || h >= 178) ? "XL" : "L";
                note = (size === "XL") ? "Rộng rãi thoải mái, cử động dễ dàng." : "Form L ôm vai đẹp và vừa vặn chuẩn tỉ lệ.";
            } else if (w < 85) {
                size = (fit === "loose" || h >= 182) ? "XXL" : "XL";
                note = "Form áo XL/XXL rộng rãi, thoải mái vận động cả ngày.";
            } else {
                size = "XXL";
                note = "Form XXL thoáng mát, che khuyết điểm tốt.";
            }

            if (shirtRecommendedSize) shirtRecommendedSize.textContent = "SIZE " + size;
            if (shirtRecommendationNote) shirtRecommendationNote.textContent = note;
            if (btnApplyShirtSize) btnApplyShirtSize.dataset.applySize = size;
        });
    }

    if (btnApplyShirtSize) {
        btnApplyShirtSize.addEventListener("click", function () {
            applySelectedSizeToProduct(btnApplyShirtSize.dataset.applySize || "M");
        });
    }

    // 2. Máy tính Size Quần
    const btnCalculatePant = document.getElementById("btnCalculatePant");
    const pantRecommendedSize = document.getElementById("pantRecommendedSize");
    const pantRecommendationNote = document.getElementById("pantRecommendationNote");
    const btnApplyPantSize = document.getElementById("btnApplyPantSize");

    if (btnCalculatePant) {
        btnCalculatePant.addEventListener("click", function () {
            const h = parseFloat(document.getElementById("calcPantHeight").value) || 172;
            const w = parseFloat(document.getElementById("calcPantWeight").value) || 65;
            const waistInput = document.getElementById("calcPantWaist");
            const waist = waistInput ? parseFloat(waistInput.value) : null;

            let size = "31";
            let note = "";

            if (waist && waist > 0) {
                if (waist <= 74) size = "29";
                else if (waist <= 77) size = "30";
                else if (waist <= 80) size = "31";
                else if (waist <= 83) size = "32";
                else if (waist <= 86) size = "33";
                else size = "34";
                note = "Chuẩn theo số đo vòng bụng/eo " + waist + "cm của bạn.";
            } else {
                if (w < 54) { size = "29"; note = "Vừa vặn vòng lưng 70-74cm, ôm ống gọn."; }
                else if (w < 61) { size = "30"; note = "Vừa vặn vòng lưng 74-77cm, thoải mái đùi."; }
                else if (w < 67) { size = "31"; note = "Vừa vặn vòng lưng 77-80cm, đứng form tôn dáng."; }
                else if (w < 73) { size = "32"; note = "Vừa vặn vòng lưng 80-83cm, thoải mái vận động."; }
                else if (w < 78) { size = "33"; note = "Vòng lưng 83-86cm, chất co giãn nhẹ."; }
                else { size = "34"; note = "Vòng lưng 87-92cm, form rộng rãi êm ái."; }
            }

            if (pantRecommendedSize) pantRecommendedSize.textContent = "SIZE " + size;
            if (pantRecommendationNote) pantRecommendationNote.textContent = note;
            if (btnApplyPantSize) btnApplyPantSize.dataset.applySize = size;
        });
    }

    if (btnApplyPantSize) {
        btnApplyPantSize.addEventListener("click", function () {
            applySelectedSizeToProduct(btnApplyPantSize.dataset.applySize || "31");
        });
    }

    // 3. Máy tính Size Giày
    const btnCalculateShoe = document.getElementById("btnCalculateShoe");
    const shoeRecommendedSize = document.getElementById("shoeRecommendedSize");
    const shoeRecommendationNote = document.getElementById("shoeRecommendationNote");
    const btnApplyShoeSize = document.getElementById("btnApplyShoeSize");

    if (btnCalculateShoe) {
        btnCalculateShoe.addEventListener("click", function () {
            const foot = parseFloat(document.getElementById("calcShoeFootLength").value) || 25.0;
            const shape = document.getElementById("calcShoeShape").value;

            let baseSize = 40;
            if (foot <= 24.0) baseSize = 38;
            else if (foot <= 24.5) baseSize = 39;
            else if (foot <= 25.0) baseSize = 40;
            else if (foot <= 25.5) baseSize = 41;
            else if (foot <= 26.0) baseSize = 42;
            else if (foot <= 26.5) baseSize = 43;
            else baseSize = 44;

            if (shape === "wide" && baseSize < 44) {
                baseSize += 1;
            }

            const note = "Chiều dài chân " + foot + "cm " + (shape === "wide" ? "(dáng bè ngang/mu dày +1 size) " : "") + "đi size " + baseSize + " chuẩn êm ái, bảo vệ ngón chân.";

            if (shoeRecommendedSize) shoeRecommendedSize.textContent = "SIZE " + baseSize;
            if (shoeRecommendationNote) shoeRecommendationNote.textContent = note;
            if (btnApplyShoeSize) btnApplyShoeSize.dataset.applySize = String(baseSize);
        });
    }

    if (btnApplyShoeSize) {
        btnApplyShoeSize.addEventListener("click", function () {
            applySelectedSizeToProduct(btnApplyShoeSize.dataset.applySize || "40");
        });
    }

    // Nút "Chat với Chuyên viên tư vấn" từ Modal Size
    const btnAskBotSize = document.getElementById("btnAskBotSize");
    if (btnAskBotSize) {
        btnAskBotSize.addEventListener("click", function () {
            closeSizeModal();
            const chatLauncher = document.getElementById("chatLauncher");
            if (chatLauncher) {
                chatLauncher.click();
            }
            setTimeout(function () {
                const chatInputText = document.getElementById("chatInputText");
                if (chatInputText) {
                    const prodName = document.querySelector(".detail-info h1") ? document.querySelector(".detail-info h1").textContent.trim() : "sản phẩm này";
                    chatInputText.value = "Shop tư vấn chọn size cho em mẫu " + prodName + " với ạ!";
                    chatInputText.focus();
                }
            }, 300);
        });
    }

    // =====================================================
    // 5. QUANTITY - TĂNG / GIẢM SỐ LƯỢNG
    // =====================================================

    const quantityInput = document.getElementById("quantity");
    const minusButton = document.getElementById("minusButton");
    const plusButton = document.getElementById("plusButton");

    if (quantityInput && minusButton && plusButton) {
        const min = parseInt(quantityInput.min) || 1;

        minusButton.addEventListener("click", function () {
            if (quantityInput.disabled) return;
            let value = parseInt(quantityInput.value) || min;
            if (value > min) {
                quantityInput.value = value - 1;
            }
        });

        plusButton.addEventListener("click", function () {
            if (quantityInput.disabled) return;
            const max = parseInt(quantityInput.max) || 99;
            let value = parseInt(quantityInput.value) || min;
            if (value < max) {
                quantityInput.value = value + 1;
            } else {
                showToast("Số lượng đã đạt giới hạn tồn kho của màu này (" + max + " sản phẩm)!", false);
            }
        });

        quantityInput.addEventListener("input", function () {
            quantityInput.value = quantityInput.value.replace(/[^0-9]/g, "");
        });

        quantityInput.addEventListener("blur", function () {
            if (quantityInput.disabled) return;
            const max = parseInt(quantityInput.max) || 99;
            let value = parseInt(quantityInput.value);
            if (isNaN(value) || value < min) {
                value = min;
            } else if (value > max) {
                value = max;
                showToast("Số lượng đã đạt giới hạn tồn kho của màu này (" + max + " sản phẩm)!", false);
            }
            quantityInput.value = value;
        });
    }

    // =====================================================
    // 6. TOAST NOTIFICATION
    // =====================================================

    function showToast(message, isSuccess = true) {
        let container = document.getElementById("shopduckToastContainer");
        if (!container) {
            container = document.createElement("div");
            container.id = "shopduckToastContainer";
            container.style.cssText = "position: fixed; bottom: 25px; right: 25px; z-index: 999999; display: flex; flex-direction: column; gap: 10px; pointer-events: none;";
            document.body.appendChild(container);
        }

        const toast = document.createElement("div");
        toast.style.cssText = "pointer-events: auto; background: #0f172a; color: #fff; padding: 14px 22px; border-radius: 12px; font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 12px; box-shadow: 0 10px 30px rgba(15, 23, 42, 0.35); border: 1px solid rgba(255, 255, 255, 0.1); transform: translateY(20px); opacity: 0; transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);";

        const icon = isSuccess ? '<i class="bi bi-bag-check-fill" style="color: #10b981; font-size: 20px;"></i>' : '<i class="bi bi-exclamation-circle-fill" style="color: #ef4444; font-size: 20px;"></i>';
        toast.innerHTML = icon + '<span>' + message + '</span>';

        container.appendChild(toast);

        setTimeout(function () {
            toast.style.transform = "translateY(0)";
            toast.style.opacity = "1";
        }, 10);

        setTimeout(function () {
            toast.style.transform = "translateY(20px)";
            toast.style.opacity = "0";
            setTimeout(function () {
                toast.remove();
            }, 300);
        }, 3200);
    }

    // =====================================================
    // 7. THÊM VÀO GIỎ HÀNG & MUA NGAY
    // =====================================================

    const addToCartButton = document.getElementById("addToCartButton");
    const buyNowButton = document.getElementById("buyNowButton");

    function getSelectedOptions() {
        const activeSize = document.querySelector(".size-btn.active");
        const activeColor = document.querySelector(".color-btn.active");

        return {
            productId: (addToCartButton && addToCartButton.dataset.productId) ||
                       (buyNowButton && buyNowButton.dataset.productId),
            size: activeSize ? activeSize.textContent.trim() : "M",
            color: activeColor ? (activeColor.dataset.color || activeColor.title || "Mặc định") : "Mặc định",
            quantity: quantityInput ? parseInt(quantityInput.value) || 1 : 1
        };
    }

    if (addToCartButton) {
        addToCartButton.addEventListener("click", function () {
            if (addToCartButton.hasAttribute("disabled")) return;

            const options = getSelectedOptions();
            if (!options.productId) return;

            const originalHtml = addToCartButton.innerHTML;
            addToCartButton.disabled = true;
            addToCartButton.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Đang thêm...';

            const formData = new URLSearchParams();
            formData.append("action", "add");
            formData.append("productId", options.productId);
            formData.append("quantity", options.quantity);
            formData.append("size", options.size);
            formData.append("color", options.color);

            fetch(contextPath + "/cart", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: formData.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                addToCartButton.disabled = false;
                addToCartButton.innerHTML = originalHtml;

                if (data.success) {
                    document.querySelectorAll(".cart-badge").forEach(function (badge) {
                        badge.textContent = data.cartCount;
                        badge.style.transform = "scale(1.3)";
                        setTimeout(function () { badge.style.transform = "scale(1)"; }, 200);
                    });

                    showToast("Đã thêm " + options.quantity + " sản phẩm (" + options.color + ", Size " + options.size + ") vào giỏ hàng!");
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
                console.error("Lỗi thêm vào giỏ:", err);
                addToCartButton.disabled = false;
                addToCartButton.innerHTML = originalHtml;
                showToast("Lỗi kết nối máy chủ!", false);
            });
        });
    }

    if (buyNowButton) {
        buyNowButton.addEventListener("click", function () {
            if (buyNowButton.hasAttribute("disabled")) return;

            const options = getSelectedOptions();
            if (!options.productId) return;

            buyNowButton.disabled = true;
            buyNowButton.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Đang xử lý...';

            const formData = new URLSearchParams();
            formData.append("action", "buynow");
            formData.append("productId", options.productId);
            formData.append("quantity", options.quantity);
            formData.append("size", options.size);
            formData.append("color", options.color);

            fetch(contextPath + "/cart", {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: formData.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (data.success) {
                    window.location.href = data.redirectUrl || (contextPath + "/checkout?buyNow=true");
                } else if (data.requireLogin) {
                    alert(data.message || "Vui lòng đăng nhập để tiến hành mua hàng!");
                    const targetUrl = window.location.pathname + window.location.search;
                    window.location.href = contextPath + "/login?redirect=" + encodeURIComponent(targetUrl) + "&msg=checkout";
                } else {
                    alert(data.message || "Không thể xử lý yêu cầu mua ngay!");
                    buyNowButton.disabled = false;
                    buyNowButton.innerHTML = "Mua ngay";
                }
            })
            .catch(function (err) {
                console.error("Lỗi mua ngay:", err);
                buyNowButton.disabled = false;
                buyNowButton.innerHTML = "Mua ngay";
            });
        });
    }

    // =====================================================
    // REVIEWS — STAR RATING INPUT, FORM SUBMIT, SHOW MORE
    // =====================================================

    // Star Rating Input
    const starRatingInput = document.getElementById("starRatingInput");
    const ratingHidden = document.getElementById("ratingInput");
    if (starRatingInput) {
        const stars = starRatingInput.querySelectorAll("i");
        let selectedRating = 0;

        stars.forEach(function (star) {
            star.addEventListener("mouseenter", function () {
                const val = parseInt(this.dataset.value);
                stars.forEach(function (s) {
                    const sv = parseInt(s.dataset.value);
                    s.className = sv <= val ? "bi bi-star-fill hover-preview" : "bi bi-star";
                });
            });
            star.addEventListener("click", function () {
                selectedRating = parseInt(this.dataset.value);
                ratingHidden.value = selectedRating;
                stars.forEach(function (s) {
                    const sv = parseInt(s.dataset.value);
                    s.className = sv <= selectedRating ? "bi bi-star-fill active" : "bi bi-star";
                });
            });
        });
        starRatingInput.addEventListener("mouseleave", function () {
            stars.forEach(function (s) {
                const sv = parseInt(s.dataset.value);
                s.className = sv <= selectedRating ? "bi bi-star-fill active" : "bi bi-star";
            });
        });
    }

    // Review Form Preview Helpers
    window.previewDetailReviewImage = function (input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function (e) {
                const previewWrap = document.getElementById("detailReviewImgPreview");
                const imgTag = document.getElementById("detailPreviewImgTag");
                if (imgTag && previewWrap) {
                    imgTag.src = e.target.result;
                    previewWrap.style.display = "block";
                }
            };
            reader.readAsDataURL(input.files[0]);
        }
    };

    window.removeDetailReviewImage = function () {
        const input = document.getElementById("reviewImageInput");
        const previewWrap = document.getElementById("detailReviewImgPreview");
        if (input) input.value = "";
        if (previewWrap) previewWrap.style.display = "none";
    };

    // Review Form Submit (AJAX)
    const reviewForm = document.getElementById("reviewForm");
    if (reviewForm) {
        reviewForm.addEventListener("submit", function (e) {
            e.preventDefault();
            const rating = ratingHidden.value;
            const comment = document.getElementById("reviewComment").value.trim();
            const productId = reviewForm.querySelector("[name='productId']").value;
            const submitBtn = document.getElementById("submitReviewBtn");

            if (rating == 0 || rating === "0") {
                alert("Vui lòng chọn số sao đánh giá!");
                return;
            }
            if (comment.length < 5) {
                alert("Đánh giá cần tối thiểu 5 ký tự!");
                return;
            }

            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="bi bi-hourglass-split"></i> Đang gửi...';

            const formData = new FormData();
            formData.append("productId", productId);
            formData.append("rating", rating);
            formData.append("comment", comment);

            const fileInput = document.getElementById("reviewImageInput");
            if (fileInput && fileInput.files && fileInput.files[0]) {
                formData.append("reviewImage", fileInput.files[0]);
            }

            fetch(contextPath + "/review", {
                method: "POST",
                body: formData
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (data.success) {
                    // Replace form with success message
                    document.getElementById("reviewFormSection").innerHTML =
                        '<div class="review-already-done">' +
                        '<i class="bi bi-check-circle-fill"></i> ' + data.message +
                        '</div>';
                    // Reload page after 1.5s to show the new review
                    setTimeout(function () { location.reload(); }, 1500);
                } else {
                    alert(data.message);
                    submitBtn.disabled = false;
                    submitBtn.innerHTML = '<i class="bi bi-send-fill"></i> Gửi đánh giá';
                }
            })
            .catch(function () {
                alert("Có lỗi kết nối, vui lòng thử lại.");
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="bi bi-send-fill"></i> Gửi đánh giá';
            });
        });
    }

    // Show More Reviews Toggle
    const showMoreBtn = document.getElementById("showMoreReviewsBtn");
    if (showMoreBtn) {
        showMoreBtn.addEventListener("click", function () {
            const hiddenCards = document.querySelectorAll(".review-hidden");
            hiddenCards.forEach(function (card, i) {
                card.classList.remove("review-hidden");
                card.style.animationDelay = (i * 80) + "ms";
            });
            showMoreBtn.parentElement.remove();
        });
    }

    // Lightbox phóng to ảnh đánh giá
    window.openReviewLightbox = function (primarySrc, fallbackSrc) {
        const modal = document.getElementById("reviewLightboxModal");
        const img = document.getElementById("reviewLightboxImg");
        if (!modal || !img) return;
        img.onerror = function () {
            if (fallbackSrc && this.src !== fallbackSrc) {
                this.src = fallbackSrc;
            }
        };
        img.src = primarySrc;
        modal.style.display = "flex";
        document.body.style.overflow = "hidden";
    };
    window.closeReviewLightbox = function () {
        const modal = document.getElementById("reviewLightboxModal");
        if (modal) {
            modal.style.display = "none";
            document.body.style.overflow = "";
        }
    };

    // Bộ lọc đánh giá theo số sao hoặc có ảnh
    const filterPills = document.querySelectorAll(".rev-filter-pill");
    const reviewCards = document.querySelectorAll(".reviews-list .review-card");

    if (filterPills.length > 0 && reviewCards.length > 0) {
        filterPills.forEach(function (pill) {
            pill.addEventListener("click", function () {
                filterPills.forEach(p => p.classList.remove("active"));
                this.classList.add("active");

                const filterVal = this.getAttribute("data-filter");

                reviewCards.forEach(function (card) {
                    const cardRating = card.getAttribute("data-rating");
                    const hasImage = card.getAttribute("data-has-image") === "true";
                    let match = false;

                    if (filterVal === "all") {
                        match = true;
                    } else if (filterVal === "image") {
                        match = hasImage;
                    } else if (filterVal === cardRating) {
                        match = true;
                    }

                    if (match) {
                        card.style.display = "block";
                        card.classList.remove("review-hidden");
                    } else {
                        card.style.display = "none";
                    }
                });

                if (showMoreBtn && showMoreBtn.parentElement) {
                    showMoreBtn.parentElement.style.display = (filterVal === "all") ? "" : "none";
                }
            });
        });
    }

});