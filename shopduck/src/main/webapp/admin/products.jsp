<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <!DOCTYPE html>

        <html lang="vi">

        <head>

            <meta charset="UTF-8">

            <meta name="viewport" content="width=device-width, initial-scale=1.0">

            <title>Quản lý sản phẩm - ShopDuck</title>

            <link rel="stylesheet"
                href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

            <link rel="stylesheet"
                href="${pageContext.request.contextPath}/css/admin.css?v=<%= System.currentTimeMillis() %>">

            <style>
                /* Nút quản lý ảnh chi tiết trong bảng */
                .action-buttons {
                    display: flex;
                    align-items: center;
                    gap: 6px;
                }

                .btn-images {
                    width: auto !important;
                    height: 34px;
                    padding: 0 10px !important;
                    border-radius: 7px;
                    background: #fdf4ff !important;
                    color: #9333ea !important;
                    border: 1px solid #f0abfc !important;
                    display: inline-flex !important;
                    align-items: center;
                    gap: 6px;
                    font-size: 13px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s ease;
                }

                .btn-images:hover {
                    background: #9333ea !important;
                    color: #ffffff !important;
                    transform: translateY(-1px);
                    box-shadow: 0 4px 10px rgba(147, 51, 234, 0.25);
                }

                .badge-img-count {
                    display: inline-flex;
                    align-items: center;
                    justify-content: center;
                    min-width: 18px;
                    height: 18px;
                    padding: 0 5px;
                    border-radius: 10px;
                    font-size: 11px;
                    font-weight: 700;
                }

                .badge-img-count.has-images {
                    background: #9333ea;
                    color: #ffffff;
                }

                .btn-images:hover .badge-img-count.has-images {
                    background: #ffffff;
                    color: #9333ea;
                }

                .badge-img-count.no-images {
                    background: #e2e8f0;
                    color: #64748b;
                }

                .btn-storefront {
                    width: 34px;
                    height: 34px;
                    border-radius: 7px;
                    display: inline-flex;
                    align-items: center;
                    justify-content: center;
                    background: #f1f5f9;
                    color: #475569;
                    text-decoration: none;
                    font-size: 14px;
                    transition: all 0.2s;
                    border: 1px solid #e2e8f0;
                }

                .btn-storefront:hover {
                    background: #0f172a;
                    color: #ffffff;
                    transform: translateY(-1px);
                }

                /* Modal Quản Lý Ảnh Chi Tiết */
                .product-images-modal-content {
                    max-width: 920px !important;
                    width: 95% !important;
                    max-height: 90vh;
                    overflow-y: auto;
                    border-radius: 18px !important;
                }

                .images-modal-header {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    padding: 20px 24px;
                    border-bottom: 1px solid #e2e8f0;
                    background: #f8fafc;
                }

                .images-modal-header-left {
                    display: flex;
                    align-items: center;
                    gap: 14px;
                }

                .images-modal-header-icon {
                    width: 44px;
                    height: 44px;
                    border-radius: 12px;
                    background: #fdf4ff;
                    color: #9333ea;
                    border: 1px solid #f0abfc;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 20px;
                }

                .images-modal-header h2 {
                    font-size: 18px;
                    font-weight: 700;
                    margin: 0;
                    color: #0f172a;
                }

                .modal-subtitle {
                    font-size: 13px;
                    color: #64748b;
                    margin: 3px 0 0;
                }

                .modal-sku-tag {
                    background: #e2e8f0;
                    color: #334155;
                    padding: 2px 7px;
                    border-radius: 6px;
                    font-size: 11.5px;
                    font-weight: 600;
                    margin-left: 6px;
                }

                .images-modal-header-right {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                }

                .btn-view-live {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 8px 14px;
                    border-radius: 8px;
                    background: #eff6ff;
                    color: #2563eb;
                    border: 1px solid #bfdbfe;
                    text-decoration: none;
                    font-size: 13px;
                    font-weight: 600;
                    transition: all 0.2s;
                }

                .btn-view-live:hover {
                    background: #2563eb;
                    color: #ffffff;
                }

                .btn-modal-close {
                    background: transparent;
                    border: none;
                    font-size: 18px;
                    color: #94a3b8;
                    cursor: pointer;
                    width: 34px;
                    height: 34px;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    border-radius: 50%;
                    transition: all 0.2s;
                }

                .btn-modal-close:hover {
                    background: #f1f5f9;
                    color: #0f172a;
                }

                /* Body & Cards */
                .images-modal-body {
                    padding: 24px;
                    display: flex;
                    flex-direction: column;
                    gap: 24px;
                }

                .card-section-title {
                    font-size: 15px;
                    font-weight: 700;
                    color: #0f172a;
                    display: flex;
                    align-items: center;
                    gap: 8px;
                    margin-bottom: 14px;
                }

                .card-section-title i {
                    color: #9333ea;
                }

                .add-image-card {
                    background: #fdfefe;
                    border: 1.5px dashed #cbd5e1;
                    border-radius: 14px;
                    padding: 20px;
                    background: linear-gradient(180deg, #fafbfd 0%, #f8fafc 100%);
                }

                .upload-form-grid {
                    display: grid;
                    grid-template-columns: 190px 1fr;
                    gap: 20px;
                    align-items: start;
                }

                .upload-col-file {
                    display: flex;
                    flex-direction: column;
                    gap: 6px;
                }

                .form-label-small {
                    font-size: 12.5px;
                    font-weight: 600;
                    color: #475569;
                    margin-bottom: 4px;
                    display: block;
                }

                .upload-dropzone {
                    height: 185px;
                    border: 2px dashed #9333ea;
                    border-radius: 12px;
                    background: #ffffff;
                    cursor: pointer;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    overflow: hidden;
                    position: relative;
                    transition: all 0.2s;
                }

                .upload-dropzone:hover {
                    background: #faf5ff;
                    border-color: #7e22ce;
                }

                .upload-dropzone img {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                }

                .dropzone-placeholder {
                    text-align: center;
                    padding: 12px;
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    gap: 4px;
                    color: #64748b;
                }

                .dropzone-placeholder i {
                    font-size: 32px;
                    color: #9333ea;
                }

                .dropzone-placeholder span {
                    font-size: 13px;
                    font-weight: 600;
                    color: #0f172a;
                }

                .dropzone-placeholder small {
                    font-size: 11px;
                    color: #94a3b8;
                }

                /* Color Presets & Inputs */
                .upload-col-info {
                    display: flex;
                    flex-direction: column;
                    gap: 14px;
                }

                .quick-color-presets {
                    display: flex;
                    flex-wrap: wrap;
                    gap: 6px;
                }

                .preset-pill {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 4px 10px;
                    border-radius: 20px;
                    border: 1px solid #e2e8f0;
                    background: #ffffff;
                    font-size: 12px;
                    font-weight: 600;
                    color: #334155;
                    cursor: pointer;
                    transition: all 0.15s;
                }

                .preset-pill::before {
                    content: "";
                    width: 10px;
                    height: 10px;
                    border-radius: 50%;
                    background-color: var(--c);
                    border: 1px solid rgba(0, 0, 0, 0.15);
                }

                .preset-pill:hover {
                    border-color: #9333ea;
                    color: #9333ea;
                    transform: scale(1.04);
                }

                .color-inputs-row {
                    display: grid;
                    grid-template-columns: 1.5fr 1fr;
                    gap: 14px;
                }

                .form-control-custom {
                    width: 100%;
                    height: 40px;
                    padding: 0 12px;
                    border-radius: 8px;
                    border: 1px solid #cbd5e1;
                    font-size: 13.5px;
                    outline: none;
                    transition: border-color 0.2s;
                    box-sizing: border-box;
                }

                .form-control-custom:focus {
                    border-color: #9333ea;
                    box-shadow: 0 0 0 3px rgba(147, 51, 234, 0.15);
                }

                .picker-flex {
                    display: flex;
                    align-items: center;
                    gap: 8px;
                }

                .color-picker-input {
                    width: 44px;
                    height: 40px;
                    border: 1px solid #cbd5e1;
                    border-radius: 8px;
                    padding: 2px;
                    cursor: pointer;
                    background: #fff;
                    flex-shrink: 0;
                }

                .upload-options-row {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    gap: 16px;
                    margin-top: 6px;
                }

                .checkbox-label {
                    display: inline-flex;
                    align-items: center;
                    gap: 8px;
                    font-size: 13px;
                    color: #334155;
                    cursor: pointer;
                    user-select: none;
                }

                .btn-submit-upload {
                    display: inline-flex;
                    align-items: center;
                    gap: 8px;
                    height: 42px;
                    padding: 0 20px;
                    border-radius: 8px;
                    background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
                    color: #ffffff;
                    font-size: 13.5px;
                    font-weight: 700;
                    border: none;
                    cursor: pointer;
                    transition: all 0.2s;
                    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.2);
                }

                .btn-submit-upload:hover {
                    background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);
                    transform: translateY(-1px);
                }

                .btn-submit-upload:disabled {
                    opacity: 0.6;
                    cursor: not-allowed;
                }

                /* Danh sách ảnh grid */
                .list-section-header {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    margin-bottom: 14px;
                }

                .list-hint-text {
                    font-size: 12px;
                    color: #64748b;
                }

                .product-images-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fill, minmax(170px, 1fr));
                    gap: 16px;
                }

                .img-card {
                    background: #ffffff;
                    border: 1px solid #e2e8f0;
                    border-radius: 12px;
                    overflow: hidden;
                    box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);
                    display: flex;
                    flex-direction: column;
                    transition: all 0.2s;
                    position: relative;
                }

                .img-card:hover {
                    border-color: #cbd5e1;
                    box-shadow: 0 6px 18px rgba(15, 23, 42, 0.08);
                    transform: translateY(-2px);
                }

                .img-card.is-primary {
                    border: 2px solid #d97706;
                }

                .img-card-thumb-wrap {
                    height: 155px;
                    background: #f8fafc;
                    overflow: hidden;
                    position: relative;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                }

                .img-card-thumb-wrap img {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                }

                .img-primary-badge {
                    position: absolute;
                    top: 8px;
                    left: 8px;
                    background: #d97706;
                    color: #ffffff;
                    font-size: 10.5px;
                    font-weight: 700;
                    padding: 3px 8px;
                    border-radius: 20px;
                    box-shadow: 0 2px 6px rgba(0, 0, 0, 0.2);
                    display: flex;
                    align-items: center;
                    gap: 4px;
                }

                .img-card-body {
                    padding: 12px;
                    display: flex;
                    flex-direction: column;
                    gap: 10px;
                    flex: 1;
                }

                .img-color-pill {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    font-size: 12px;
                    font-weight: 600;
                    color: #0f172a;
                }

                .img-color-circle {
                    width: 14px;
                    height: 14px;
                    border-radius: 50%;
                    border: 1px solid rgba(0, 0, 0, 0.2);
                    flex-shrink: 0;
                }

                .img-card-actions {
                    display: flex;
                    align-items: center;
                    gap: 6px;
                    margin-top: auto;
                    padding-top: 8px;
                    border-top: 1px solid #f1f5f9;
                }

                .btn-card-action {
                    flex: 1;
                    height: 30px;
                    border-radius: 6px;
                    border: 1px solid #e2e8f0;
                    background: #f8fafc;
                    color: #475569;
                    font-size: 11.5px;
                    font-weight: 600;
                    cursor: pointer;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    gap: 4px;
                    transition: all 0.15s;
                }

                .btn-card-action:hover {
                    background: #e2e8f0;
                    color: #0f172a;
                }

                .btn-card-primary:hover {
                    background: #fffbeb;
                    color: #d97706;
                    border-color: #fde68a;
                }

                .btn-card-delete {
                    width: 32px;
                    flex: 0 0 32px;
                    color: #dc2626;
                    background: #fef2f2;
                    border-color: #fee2e2;
                }

                /* =====================================================
                   COLOR TABS & FILTER PILLS FOR IMAGES
                ===================================================== */
                .v-color-tab-btn {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 6px 14px;
                    border-radius: 20px;
                    border: 1.5px solid #cbd5e1;
                    background: #ffffff;
                    color: #334155;
                    font-size: 12.5px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s cubic-bezier(0.16, 1, 0.3, 1);
                    box-shadow: 0 1px 3px rgba(15, 23, 42, 0.04);
                }

                .v-color-tab-btn:hover {
                    border-color: #2563eb;
                    color: #2563eb;
                    transform: translateY(-1px);
                }

                .v-color-tab-btn.active {
                    background: #0f172a;
                    color: #ffffff;
                    border-color: #0f172a;
                    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.25);
                    transform: translateY(-1px);
                }

                .v-color-tab-btn .color-dot {
                    width: 14px;
                    height: 14px;
                    border-radius: 50%;
                    border: 1.5px solid rgba(0, 0, 0, 0.15);
                    flex-shrink: 0;
                }

                .v-color-tab-btn.active .color-dot {
                    border-color: #ffffff;
                }

                .v-color-tab-btn .v-tab-count {
                    font-size: 11px;
                    opacity: 0.8;
                }

                .v-color-tab-btn.active .v-tab-count {
                    color: #fef08a;
                    opacity: 1;
                }

                .img-filter-pill {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 6px 14px;
                    border-radius: 20px;
                    border: 1.5px solid #cbd5e1;
                    background: #ffffff;
                    color: #334155;
                    font-size: 12.5px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s cubic-bezier(0.16, 1, 0.3, 1);
                    box-shadow: 0 1px 3px rgba(15, 23, 42, 0.04);
                }

                .img-filter-pill:hover {
                    border-color: #2563eb;
                    color: #2563eb;
                    transform: translateY(-1px);
                }

                .img-filter-pill.active {
                    background: #0f172a;
                    color: #ffffff;
                    border-color: #0f172a;
                    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.25);
                    transform: translateY(-1px);
                }

                .img-filter-pill .color-dot {
                    width: 13px;
                    height: 13px;
                    border-radius: 50%;
                    border: 1px solid rgba(0, 0, 0, 0.15);
                    flex-shrink: 0;
                }

                .img-filter-pill.active .color-dot {
                    border-color: #ffffff;
                }

                .img-filter-pill .pill-count {
                    font-size: 11px;
                    opacity: 0.85;
                }

                .img-filter-pill.active .pill-count {
                    color: #fef08a;
                    opacity: 1;
                }

                .detail-color-filter-btn {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 5px 12px;
                    border-radius: 18px;
                    border: 1px solid #cbd5e1;
                    background: #ffffff;
                    color: #475569;
                    font-size: 12px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.15s ease;
                }

                .detail-color-filter-btn:hover {
                    border-color: #9333ea;
                    color: #9333ea;
                }

                .detail-color-filter-btn.active {
                    background: #7e22ce;
                    color: #ffffff;
                    border-color: #7e22ce;
                    box-shadow: 0 2px 8px rgba(126, 34, 206, 0.25);
                }

                .detail-color-filter-btn .color-dot {
                    width: 12px;
                    height: 12px;
                    border-radius: 50%;
                    border: 1px solid rgba(0, 0, 0, 0.15);
                }

                .btn-card-delete:hover {
                    background: #dc2626;
                    color: #ffffff;
                    border-color: #dc2626;
                }

                .empty-images-state {
                    text-align: center;
                    padding: 40px 20px;
                    background: #f8fafc;
                    border-radius: 12px;
                    color: #64748b;
                }

                .empty-images-state i {
                    font-size: 40px;
                    color: #cbd5e1;
                    margin-bottom: 10px;
                    display: inline-block;
                }

                .empty-images-state h4 {
                    font-size: 15px;
                    font-weight: 700;
                    color: #0f172a;
                    margin: 0 0 6px;
                }

                .empty-images-state p {
                    font-size: 13px;
                    margin: 0;
                }

                .preset-pill.active {
                    border-color: #9333ea;
                    background: #faf5ff;
                    font-weight: 700;
                    box-shadow: 0 0 0 2px rgba(147, 51, 234, 0.2);
                }

                @keyframes spin {
                    to {
                        transform: rotate(360deg);
                    }
                }

                .spin {
                    animation: spin 1s linear infinite;
                    display: inline-block;
                }

                /* Styling cho Modal Thêm / Sửa sản phẩm hiện đại */
                #productModal .modal-content {
                    max-width: 950px;
                    width: 95%;
                    max-height: 92vh;
                    border-radius: 20px;
                    box-shadow: 0 25px 60px -15px rgba(15, 23, 42, 0.3);
                    padding: 0 !important;
                    overflow: hidden !important;
                    background: #ffffff;
                    display: flex;
                    flex-direction: column;
                }

                .product-modal-flex-form {
                    display: flex;
                    flex-direction: column;
                    height: 100%;
                    max-height: 92vh;
                    overflow: hidden;
                    margin: 0;
                }

                .product-modal-sticky-header {
                    flex-shrink: 0;
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    padding: 18px 26px;
                    background: #ffffff;
                    border-bottom: 1px solid #e2e8f0;
                    z-index: 5;
                }

                .header-title-wrap {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                }

                .header-icon-badge {
                    width: 44px;
                    height: 44px;
                    border-radius: 12px;
                    background: linear-gradient(135deg, #ede9fe 0%, #ddd6fe 100%);
                    color: #7c3aed;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 22px;
                    flex-shrink: 0;
                }

                .header-title-wrap h2 {
                    font-size: 19px;
                    font-weight: 700;
                    color: #0f172a;
                    margin: 0 0 2px;
                }

                .header-sub-desc {
                    font-size: 12.5px;
                    color: #64748b;
                }

                .btn-close-modal-clean {
                    width: 36px;
                    height: 36px;
                    border-radius: 50%;
                    border: none;
                    background: #f1f5f9;
                    color: #64748b;
                    font-size: 15px;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    cursor: pointer;
                    transition: all 0.2s;
                }

                .btn-close-modal-clean:hover {
                    background: #fee2e2;
                    color: #ef4444;
                    transform: rotate(90deg);
                }

                .product-modal-scrollable-body {
                    flex: 1;
                    overflow-y: auto;
                    padding: 24px 28px;
                    scrollbar-width: thin;
                    scrollbar-color: #cbd5e1 transparent;
                }

                .product-modal-scrollable-body::-webkit-scrollbar {
                    width: 6px;
                }

                .product-modal-scrollable-body::-webkit-scrollbar-thumb {
                    background: #cbd5e1;
                    border-radius: 4px;
                }

                .product-modal-sticky-footer {
                    flex-shrink: 0;
                    display: flex;
                    align-items: center;
                    justify-content: flex-end;
                    gap: 12px;
                    padding: 16px 28px;
                    background: #f8fafc;
                    border-top: 1px solid #e2e8f0;
                    z-index: 5;
                }

                .product-form-section {
                    background: #f8fafc;
                    border: 1px solid #e2e8f0;
                    border-radius: 14px;
                    padding: 18px 20px;
                    margin-bottom: 22px;
                    transition: all 0.2s;
                }

                .product-form-section.gallery-form-section {
                    background: linear-gradient(180deg, #fdfefe 0%, #faf8ff 100%);
                    border-color: #e9d5ff;
                    box-shadow: 0 2px 10px rgba(147, 51, 234, 0.04);
                }

                .section-badge-header {
                    display: flex;
                    align-items: center;
                    gap: 10px;
                    margin-bottom: 12px;
                    flex-wrap: wrap;
                }

                .badge-tag {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    font-size: 12px;
                    font-weight: 700;
                    padding: 4px 12px;
                    border-radius: 20px;
                }

                .badge-tag.main {
                    background: #fef3c7;
                    color: #b45309;
                    border: 1px solid #fde68a;
                }

                .badge-tag.multi {
                    background: #f3e8ff;
                    color: #7e22ce;
                    border: 1px solid #e9d5ff;
                }

                .badge-gallery-count {
                    display: inline-flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 11px;
                    font-weight: 700;
                    background: #7e22ce;
                    color: #ffffff;
                    padding: 2px 8px;
                    border-radius: 12px;
                }

                .section-hint {
                    font-size: 12px;
                    color: #64748b;
                    margin-right: auto;
                    width: 100%;
                    margin-top: 2px;
                    margin-bottom: 6px;
                }

                .gallery-header-actions {
                    display: flex;
                    align-items: center;
                    gap: 8px;
                    flex-wrap: wrap;
                    margin-left: auto;
                }

                .btn-add-detail-row {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    height: 34px;
                    padding: 0 14px;
                    border-radius: 8px;
                    background: #ffffff;
                    color: #7e22ce;
                    border: 1.5px solid #d8b4fe;
                    font-size: 12.5px;
                    font-weight: 700;
                    cursor: pointer;
                    transition: all 0.2s;
                }

                .btn-add-detail-row:hover {
                    background: #f3e8ff;
                    border-color: #7e22ce;
                    transform: translateY(-1px);
                }

                .btn-select-multi-files {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    height: 34px;
                    padding: 0 16px;
                    border-radius: 8px;
                    background: linear-gradient(135deg, #9333ea 0%, #7e22ce 100%);
                    color: #ffffff;
                    font-size: 12.5px;
                    font-weight: 700;
                    border: none;
                    cursor: pointer;
                    transition: all 0.2s;
                    box-shadow: 0 3px 8px rgba(147, 51, 234, 0.25);
                }

                .btn-select-multi-files:hover {
                    background: linear-gradient(135deg, #7e22ce 0%, #6b21a8 100%);
                    transform: translateY(-1px);
                    box-shadow: 0 5px 12px rgba(147, 51, 234, 0.35);
                }

                .btn-clear-all-detail {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    height: 34px;
                    padding: 0 12px;
                    border-radius: 8px;
                    background: #fef2f2;
                    color: #ef4444;
                    border: 1px solid #fee2e2;
                    font-size: 12px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s;
                }

                .btn-clear-all-detail:hover {
                    background: #fee2e2;
                    color: #dc2626;
                }

                /* Quick Angle Suggestions bar */
                .quick-angle-suggestions-bar {
                    display: flex;
                    align-items: center;
                    gap: 6px;
                    flex-wrap: wrap;
                    background: #fdf4ff;
                    border: 1px solid #f5d0fe;
                    border-radius: 10px;
                    padding: 8px 12px;
                    margin-bottom: 14px;
                }

                .suggestions-label {
                    font-size: 12px;
                    font-weight: 700;
                    color: #86198f;
                    display: inline-flex;
                    align-items: center;
                    gap: 4px;
                    margin-right: 4px;
                }

                .angle-chip {
                    display: inline-flex;
                    align-items: center;
                    height: 26px;
                    padding: 0 10px;
                    border-radius: 6px;
                    background: #ffffff;
                    border: 1px solid #e879f9;
                    color: #a21caf;
                    font-size: 11.5px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.15s;
                }

                .angle-chip:hover {
                    background: #a21caf;
                    color: #ffffff;
                    transform: translateY(-1px);
                    box-shadow: 0 2px 6px rgba(162, 28, 175, 0.2);
                }

                /* Main Image Upload Card */
                .main-image-upload-card {
                    display: flex;
                    gap: 16px;
                    align-items: flex-start;
                }

                .main-image-preview-box {
                    width: 110px;
                    height: 110px;
                    border-radius: 12px;
                    border: 2px dashed #cbd5e1;
                    background: #ffffff;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    overflow: hidden;
                    flex-shrink: 0;
                    position: relative;
                }

                .main-image-preview-box img {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                }

                .preview-empty-state {
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    gap: 4px;
                    color: #94a3b8;
                    font-size: 11px;
                    text-align: center;
                }

                .preview-empty-state i {
                    font-size: 28px;
                }

                .main-image-meta {
                    flex: 1;
                    display: flex;
                    flex-direction: column;
                    gap: 12px;
                }

                .upload-btn-row {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                }

                .btn-select-file {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    height: 38px;
                    padding: 0 16px;
                    border-radius: 8px;
                    background: #0f172a;
                    color: #ffffff;
                    font-size: 13px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s;
                    user-select: none;
                }

                .btn-select-file:hover {
                    background: #1e293b;
                }

                .file-name-text {
                    font-size: 12.5px;
                    color: #64748b;
                    overflow: hidden;
                    text-overflow: ellipsis;
                    white-space: nowrap;
                    max-width: 260px;
                }

                .main-color-config {
                    display: grid;
                    grid-template-columns: 1.5fr 1fr;
                    gap: 12px;
                    background: #ffffff;
                    padding: 10px 12px;
                    border-radius: 8px;
                    border: 1px solid #e2e8f0;
                }

                .main-color-config label {
                    font-size: 11.5px;
                    color: #475569;
                    font-weight: 600;
                    display: block;
                    margin-bottom: 4px;
                }

                /* Dropzone */
                .detail-dropzone {
                    border: 2px dashed #c084fc;
                    background: #faf5ff;
                    border-radius: 14px;
                    padding: 18px 22px;
                    display: flex;
                    align-items: center;
                    gap: 18px;
                    cursor: pointer;
                    transition: all 0.25s ease;
                    margin-bottom: 16px;
                }

                .detail-dropzone:hover,
                .detail-dropzone.dragover {
                    border-color: #9333ea;
                    background: #f3e8ff;
                    transform: translateY(-2px);
                    box-shadow: 0 6px 18px rgba(147, 51, 234, 0.15);
                }

                .detail-dropzone .dropzone-icon-circle {
                    width: 48px;
                    height: 48px;
                    border-radius: 14px;
                    background: #ede9fe;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 24px;
                    color: #7c3aed;
                    flex-shrink: 0;
                    box-shadow: 0 4px 10px rgba(124, 58, 237, 0.15);
                    transition: transform 0.2s;
                }

                .detail-dropzone:hover .dropzone-icon-circle {
                    transform: scale(1.08);
                }

                .detail-dropzone .dropzone-info {
                    display: flex;
                    flex-direction: column;
                    gap: 4px;
                    flex: 1;
                }

                .detail-dropzone .dropzone-title {
                    font-size: 13.5px;
                    color: #0f172a;
                    font-weight: 700;
                }

                .detail-dropzone .browse-link {
                    color: #9333ea;
                    font-weight: 700;
                    text-decoration: underline;
                }

                .detail-dropzone .dropzone-desc {
                    font-size: 11.5px;
                    color: #64748b;
                }

                .dropzone-file-badges {
                    display: flex;
                    align-items: center;
                    gap: 6px;
                    margin-top: 4px;
                    flex-wrap: wrap;
                }

                .file-badge {
                    font-size: 10.5px;
                    font-weight: 600;
                    padding: 2px 7px;
                    border-radius: 4px;
                    background: #ede9fe;
                    color: #6d28d9;
                }

                .file-badge.highlight {
                    background: #fef08a;
                    color: #854d0e;
                }

                /* Cards Grid/List */
                .detail-images-list {
                    display: flex;
                    flex-direction: column;
                    gap: 16px;
                }

                /* Color Group Box */
                .detail-color-group {
                    background: #ffffff;
                    border: 1.5px solid #e2e8f0;
                    border-radius: 14px;
                    padding: 16px 18px;
                    box-shadow: 0 2px 6px rgba(15, 23, 42, 0.03);
                    transition: all 0.2s ease;
                }

                .detail-color-group:hover {
                    border-color: #cbd5e1;
                    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
                }

                .color-group-header {
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    flex-wrap: wrap;
                    gap: 10px;
                    padding-bottom: 12px;
                    border-bottom: 1.5px solid #f1f5f9;
                    margin-bottom: 14px;
                }

                .color-group-header-left {
                    display: flex;
                    align-items: center;
                    gap: 10px;
                }

                .color-group-swatch {
                    width: 22px;
                    height: 22px;
                    border-radius: 50%;
                    border: 2px solid #cbd5e1;
                    flex-shrink: 0;
                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.12);
                }

                .color-group-title {
                    font-size: 14.5px;
                    font-weight: 700;
                    color: #0f172a;
                }

                .color-group-count-badge {
                    font-size: 11.5px;
                    font-weight: 600;
                    background: #f1f5f9;
                    color: #475569;
                    padding: 2px 9px;
                    border-radius: 12px;
                    border: 1px solid #e2e8f0;
                }

                .color-group-header-right {
                    display: flex;
                    align-items: center;
                    gap: 8px;
                }

                .btn-add-to-color-group {
                    background: linear-gradient(135deg, #f5f3ff 0%, #ede9fe 100%);
                    color: #7c3aed;
                    border: 1px solid #ddd6fe;
                    padding: 6px 14px;
                    border-radius: 8px;
                    font-size: 12.5px;
                    font-weight: 700;
                    cursor: pointer;
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    transition: all 0.2s;
                    box-shadow: 0 1px 2px rgba(124, 58, 237, 0.08);
                }

                .btn-add-to-color-group:hover {
                    background: #7c3aed;
                    color: #ffffff;
                    border-color: #7c3aed;
                    box-shadow: 0 4px 10px rgba(124, 58, 237, 0.25);
                    transform: translateY(-1px);
                }

                .color-group-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fill, minmax(135px, 1fr));
                    gap: 12px;
                }

                .color-group-empty-hint {
                    padding: 18px 14px;
                    text-align: center;
                    border: 1.5px dashed #cbd5e1;
                    border-radius: 10px;
                    background: #f8fafc;
                    color: #64748b;
                    font-size: 12.5px;
                    line-height: 1.5;
                }

                /* Image Card within Color Group */
                .group-img-card {
                    background: #ffffff;
                    border: 1.5px solid #e2e8f0;
                    border-radius: 10px;
                    overflow: hidden;
                    display: flex;
                    flex-direction: column;
                    transition: all 0.2s;
                    position: relative;
                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.03);
                }

                .group-img-card:hover {
                    border-color: #9333ea;
                    box-shadow: 0 4px 14px rgba(147, 51, 234, 0.12);
                    transform: translateY(-2px);
                }

                .group-img-card.is-primary-card {
                    border-color: #f59e0b;
                    box-shadow: 0 0 0 2px rgba(245, 158, 11, 0.35);
                }

                .card-thumb-wrap {
                    width: 100%;
                    height: 130px;
                    position: relative;
                    overflow: hidden;
                    background: #f8fafc;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    cursor: pointer;
                }

                .card-thumb-wrap img {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                    transition: transform 0.25s ease;
                }

                .group-img-card:hover .card-thumb-wrap img {
                    transform: scale(1.06);
                }

                .card-badge-pill {
                    position: absolute;
                    z-index: 2;
                    font-size: 10px;
                    font-weight: 700;
                    padding: 2px 6px;
                    border-radius: 4px;
                    backdrop-filter: blur(2px);
                    display: inline-flex;
                    align-items: center;
                    gap: 3px;
                }

                .card-badge-pill.saved {
                    bottom: 5px;
                    left: 5px;
                    background: rgba(16, 185, 129, 0.92);
                    color: #ffffff;
                }

                .card-badge-pill.primary {
                    top: 5px;
                    left: 5px;
                    background: rgba(245, 158, 11, 0.95);
                    color: #ffffff;
                    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.15);
                }

                .card-badge-pill.draft-num {
                    top: 5px;
                    left: 5px;
                    background: rgba(15, 23, 42, 0.85);
                    color: #ffffff;
                }

                .card-info-wrap {
                    padding: 8px 9px 9px;
                    display: flex;
                    flex-direction: column;
                    gap: 6px;
                    background: #ffffff;
                    border-top: 1px solid #f1f5f9;
                }

                .card-filename-text {
                    font-size: 11px;
                    color: #64748b;
                    white-space: nowrap;
                    overflow: hidden;
                    text-overflow: ellipsis;
                }

                .card-angle-select {
                    width: 100%;
                    font-size: 11px;
                    padding: 3px 6px;
                    border: 1px solid #cbd5e1;
                    border-radius: 6px;
                    background: #f8fafc;
                    color: #334155;
                    outline: none;
                    font-weight: 500;
                }

                .card-angle-select:focus {
                    border-color: #9333ea;
                    background: #fff;
                }

                .card-actions-wrap {
                    display: flex;
                    gap: 5px;
                    align-items: center;
                }

                .btn-card-action {
                    border: none;
                    border-radius: 6px;
                    padding: 4px 6px;
                    font-size: 11px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.15s;
                    display: inline-flex;
                    align-items: center;
                    justify-content: center;
                    gap: 3px;
                }

                .btn-card-action.btn-set-cover {
                    background: #fef3c7;
                    color: #b45309;
                    flex: 1;
                }

                .btn-card-action.btn-set-cover:hover {
                    background: #fde68a;
                    color: #92400e;
                }

                .btn-card-action.btn-set-cover.is-active-cover {
                    background: #f59e0b;
                    color: #ffffff;
                }

                .btn-card-action.btn-del {
                    background: #fee2e2;
                    color: #ef4444;
                    width: 26px;
                    height: 26px;
                    flex-shrink: 0;
                }

                .btn-card-action.btn-del:hover {
                    background: #fecaca;
                    color: #b91c1c;
                }

                /* Color Filter Tab buttons */
                .detail-color-filter-btn {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 6px 13px;
                    border-radius: 20px;
                    border: 1.5px solid #e2e8f0;
                    background: #ffffff;
                    color: #475569;
                    font-size: 12.5px;
                    font-weight: 600;
                    cursor: pointer;
                    transition: all 0.2s;
                }

                .detail-color-filter-btn:hover {
                    border-color: #9333ea;
                    color: #9333ea;
                    background: #faf5ff;
                }

                .detail-color-filter-btn.active {
                    background: #9333ea;
                    border-color: #9333ea;
                    color: #ffffff;
                    box-shadow: 0 2px 6px rgba(147, 51, 234, 0.3);
                }

                .detail-color-filter-btn .filter-dot {
                    width: 11px;
                    height: 11px;
                    border-radius: 50%;
                    border: 1.5px solid rgba(0, 0, 0, 0.15);
                    display: inline-block;
                }

                .btn-add-new-color-group {
                    background: #f0fdf4;
                    color: #16a34a;
                    border: 1.5px dashed #86efac;
                    border-radius: 20px;
                    padding: 5px 13px;
                    font-size: 12px;
                    font-weight: 700;
                    cursor: pointer;
                    display: inline-flex;
                    align-items: center;
                    gap: 5px;
                    transition: all 0.2s;
                }

                .btn-add-new-color-group:hover {
                    background: #16a34a;
                    color: #ffffff;
                    border-color: #16a34a;
                }

                .detail-img-row {
                    display: flex;
                    align-items: center;
                    gap: 14px;
                    background: #ffffff;
                    border: 1px solid #e2e8f0;
                    border-radius: 12px;
                    padding: 12px 14px;
                    transition: all 0.2s;
                    animation: fadeInRow 0.25s ease;
                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
                }

                @keyframes fadeInRow {
                    from {
                        opacity: 0;
                        transform: translateY(-6px);
                    }

                    to {
                        opacity: 1;
                        transform: translateY(0);
                    }
                }

                .detail-img-row:hover {
                    border-color: #cbd5e1;
                    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
                }

                .detail-row-thumb {
                    width: 76px;
                    height: 88px;
                    border-radius: 10px;
                    border: 1.5px dashed #9333ea;
                    background: #faf5ff;
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    justify-content: center;
                    gap: 3px;
                    cursor: pointer;
                    flex-shrink: 0;
                    overflow: hidden;
                    position: relative;
                    transition: all 0.2s;
                }

                .detail-row-thumb:hover {
                    background: #f3e8ff;
                    border-color: #7e22ce;
                }

                .detail-row-thumb img {
                    width: 100%;
                    height: 100%;
                    object-fit: cover;
                    transition: transform 0.2s;
                }

                .detail-row-thumb:hover img {
                    transform: scale(1.06);
                }

                .detail-row-thumb i {
                    font-size: 20px;
                    color: #9333ea;
                }

                .detail-row-thumb span {
                    font-size: 9.5px;
                    font-weight: 600;
                    color: #9333ea;
                }

                .detail-order-badge {
                    position: absolute;
                    top: 4px;
                    left: 4px;
                    background: rgba(15, 23, 42, 0.8);
                    color: #ffffff;
                    font-size: 10px;
                    font-weight: 700;
                    padding: 1px 5px;
                    border-radius: 5px;
                    backdrop-filter: blur(2px);
                    z-index: 2;
                }

                .thumb-change-overlay {
                    position: absolute;
                    bottom: 0;
                    left: 0;
                    right: 0;
                    background: rgba(15, 23, 42, 0.7);
                    color: #fff;
                    font-size: 9px;
                    font-weight: 600;
                    padding: 2px 0;
                    text-align: center;
                    opacity: 0;
                    transition: opacity 0.2s;
                    z-index: 2;
                }

                .detail-row-thumb:hover .thumb-change-overlay {
                    opacity: 1;
                }

                .detail-row-inputs {
                    flex: 1;
                    display: flex;
                    flex-direction: column;
                    gap: 8px;
                    min-width: 0;
                }

                .detail-row-top-fields {
                    display: flex;
                    align-items: center;
                    gap: 10px;
                }

                .detail-name-wrapper {
                    flex: 1;
                    display: flex;
                    flex-direction: column;
                    gap: 4px;
                }

                .detail-quick-tags {
                    display: flex;
                    gap: 4px;
                    flex-wrap: wrap;
                    align-items: center;
                }

                .detail-tag-chip {
                    font-size: 10.5px;
                    padding: 2px 8px;
                    border-radius: 4px;
                    background: #f1f5f9;
                    border: 1px solid #e2e8f0;
                    color: #475569;
                    cursor: pointer;
                    transition: all 0.15s ease;
                    user-select: none;
                    display: inline-flex;
                    align-items: center;
                    gap: 4px;
                    line-height: 1.4;
                }

                .detail-tag-chip:hover {
                    background: #ede9fe;
                    color: #7c3aed;
                    border-color: #ddd6fe;
                }

                .detail-tag-chip.active {
                    background: #9333ea !important;
                    color: #ffffff !important;
                    border-color: #9333ea !important;
                    font-weight: 700 !important;
                    box-shadow: 0 2px 6px rgba(147, 51, 234, 0.25);
                }

                .color-tag-chip::before {
                    content: "";
                    display: inline-block;
                    width: 8px;
                    height: 8px;
                    border-radius: 50%;
                    background: var(--chip-c, #94a3b8);
                    border: 1px solid rgba(0, 0, 0, 0.2);
                    flex-shrink: 0;
                }

                .color-tag-chip.active {
                    background: #7e22ce !important;
                    color: #ffffff !important;
                    border-color: #6b21a8 !important;
                    font-weight: 700 !important;
                    box-shadow: 0 2px 8px rgba(126, 34, 206, 0.35);
                }

                .color-tag-chip.active::before {
                    border-color: #ffffff;
                    box-shadow: 0 0 0 1px #ffffff;
                }

                .btn-sync-color-all {
                    display: inline-flex;
                    align-items: center;
                    gap: 6px;
                    padding: 6px 12px;
                    font-size: 12px;
                    font-weight: 600;
                    color: #7e22ce;
                    background: #faf5ff;
                    border: 1px solid #d8b4fe;
                    border-radius: 8px;
                    cursor: pointer;
                    transition: all 0.2s ease;
                }

                .btn-sync-color-all:hover {
                    background: #9333ea;
                    color: #ffffff;
                    border-color: #9333ea;
                    box-shadow: 0 4px 10px rgba(147, 51, 234, 0.25);
                }

                .file-meta-pill {
                    font-size: 11px;
                    color: #64748b;
                    display: inline-flex;
                    align-items: center;
                    gap: 4px;
                    background: #f8fafc;
                    padding: 2px 8px;
                    border-radius: 6px;
                    border: 1px solid #e2e8f0;
                    max-width: 280px;
                    overflow: hidden;
                    text-overflow: ellipsis;
                    white-space: nowrap;
                }

                .quick-color-presets.mini {
                    gap: 4px;
                    margin-top: 0;
                    flex-wrap: wrap;
                }

                .quick-color-presets.mini .preset-pill {
                    padding: 2px 8px;
                    font-size: 10.5px;
                    height: 22px;
                }

                .detail-row-actions {
                    display: flex;
                    flex-direction: column;
                    gap: 6px;
                    align-items: flex-end;
                    flex-shrink: 0;
                }

                .btn-set-cover-quick {
                    display: inline-flex;
                    align-items: center;
                    gap: 5px;
                    height: 32px;
                    padding: 0 12px;
                    border-radius: 8px;
                    background: #fffbeb;
                    border: 1.5px solid #fde68a;
                    color: #b45309;
                    font-size: 11.5px;
                    font-weight: 700;
                    cursor: pointer;
                    transition: all 0.2s;
                    white-space: nowrap;
                }

                .btn-set-cover-quick:hover {
                    background: #fef08a;
                    color: #78350f;
                    border-color: #facc15;
                    transform: translateY(-1px);
                }

                .btn-set-cover-quick.is-active-cover {
                    background: #dcfce7 !important;
                    border-color: #86efac !important;
                    color: #15803d !important;
                }

                .btn-remove-detail-row {
                    width: 34px;
                    height: 34px;
                    border-radius: 8px;
                    border: 1px solid #fee2e2;
                    background: #fef2f2;
                    color: #ef4444;
                    cursor: pointer;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 15px;
                    transition: all 0.2s;
                    flex-shrink: 0;
                }

                .btn-remove-detail-row:hover {
                    background: #ef4444;
                    color: #ffffff;
                    border-color: #ef4444;
                    transform: translateY(-1px);
                    box-shadow: 0 3px 8px rgba(239, 68, 68, 0.25);
                }

                /* Existing images row styling */
                .existing-img-row {
                    background: #f8fafc;
                    border-left: 4px solid #3b82f6;
                }

                .badge-saved-server {
                    display: inline-flex;
                    align-items: center;
                    gap: 4px;
                    background: #dbeafe;
                    color: #1d4ed8;
                    font-size: 11px;
                    font-weight: 700;
                    padding: 3px 9px;
                    border-radius: 20px;
                }

                .badge-primary-cover {
                    display: inline-flex;
                    align-items: center;
                    gap: 4px;
                    background: #fef3c7;
                    color: #b45309;
                    font-size: 11px;
                    font-weight: 700;
                    padding: 3px 9px;
                    border-radius: 20px;
                    border: 1px solid #fde68a;
                }

                .empty-detail-hint {
                    text-align: center;
                    padding: 24px;
                    color: #64748b;
                    font-size: 13px;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    gap: 14px;
                    border: 2px dashed #e2e8f0;
                    border-radius: 12px;
                    background: #ffffff;
                }

                .empty-detail-hint .empty-icon-circle {
                    width: 44px;
                    height: 44px;
                    border-radius: 50%;
                    background: #faf5ff;
                    color: #9333ea;
                    font-size: 22px;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    flex-shrink: 0;
                }

                .empty-detail-hint .empty-text {
                    text-align: left;
                }

                .empty-detail-hint .empty-text strong {
                    font-size: 14px;
                    color: #1e293b;
                    display: block;
                    margin-bottom: 2px;
                }

                .empty-detail-hint .empty-text p {
                    margin: 0;
                    font-size: 12px;
                    color: #64748b;
                }
            </style>

        </head>

        <body>

            <div class="admin-wrapper">

                <!-- ================= SIDEBAR (RBAC) ================= -->
                <jsp:include page="/admin/includes/sidebar.jsp">
                    <jsp:param name="active" value="products" />
                </jsp:include>


                <main class="admin-main">

                    <header class="admin-header">

                        <div class="header-left">

                            <button class="sidebar-toggle" id="sidebarToggle" type="button">

                                <i class="bi bi-list"></i>

                            </button>


                            <div class="admin-search">

                                <i class="bi bi-search"></i>

                                <input type="text" id="productSearch" placeholder="Tìm kiếm sản phẩm...">

                            </div>

                        </div>


                        <div class="header-right">
                            <div class="admin-profile">
                                <div class="admin-avatar">
                                    <%= session.getAttribute("adminFullName") !=null ?
                                        session.getAttribute("adminFullName").toString().substring(0, 1).toUpperCase()
                                        : "A" %>
                                </div>
                                <div class="admin-info">
                                    <strong>
                                        <%= session.getAttribute("adminFullName") !=null ?
                                            session.getAttribute("adminFullName") : "Quản trị viên" %>
                                    </strong>
                                    <span>
                                        <%= session.getAttribute("adminRoleTitle") !=null ?
                                            session.getAttribute("adminRoleTitle") : "Quản trị viên" %>
                                    </span>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/logout" class="admin-logout-btn"
                                title="Đăng xuất khỏi hệ thống">
                                <i class="bi bi-box-arrow-right"></i>
                                <span>Đăng xuất</span>
                            </a>
                        </div>

                    </header>


                    <div class="admin-content">

                        <div class="page-header">

                            <div>

                                <p class="page-subtitle">
                                    SHOPDUCK ADMIN
                                </p>

                                <h1>
                                    Quản lý sản phẩm
                                </h1>

                                <span>
                                    Quản lý danh sách và thông tin sản phẩm.
                                </span>

                            </div>


                            <button class="btn-add-product" id="addProductButton" type="button">

                                <i class="bi bi-plus-lg"></i>

                                Thêm sản phẩm

                            </button>

                        </div>


                        <!-- ================= NOTIFICATIONS ================= -->
                        <c:if test="${param.msg == 'added'}">
                            <div
                                style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                                <span>Đã thêm sản phẩm mới thành công!</span>
                            </div>
                        </c:if>
                        <c:if test="${param.msg == 'updated'}">
                            <div
                                style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                                <span>Cập nhật sản phẩm thành công!</span>
                            </div>
                        </c:if>
                        <c:if test="${param.msg == 'deleted'}">
                            <div
                                style="background:#ecfdf5; border:1px solid #6ee7b7; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-check-circle-fill" style="font-size:18px;"></i>
                                <span>Đã xóa sản phẩm thành công!</span>
                            </div>
                        </c:if>
                        <c:if test="${param.error == 'code_exists'}">
                            <div
                                style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                <span>Mã sản phẩm đã tồn tại trong hệ thống, vui lòng chọn mã khác!</span>
                            </div>
                        </c:if>
                        <c:if test="${param.error == 'missing_fields'}">
                            <div
                                style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                <span>Vui lòng nhập đầy đủ tên sản phẩm và mã sản phẩm!</span>
                            </div>
                        </c:if>
                        <c:if test="${param.error == 'invalid_id'}">
                            <div
                                style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                <span>ID sản phẩm không hợp lệ!</span>
                            </div>
                        </c:if>
                        <c:if test="${not empty errorMessage}">
                            <div
                                style="background:#fef2f2; border:1px solid #f87171; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; display:flex; align-items:center; gap:8px;">
                                <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                <span>
                                    <c:out value="${errorMessage}" />
                                </span>
                            </div>
                        </c:if>


                        <div class="product-statistics">

                            <div class="product-stat-card">

                                <div class="product-stat-icon blue">

                                    <i class="bi bi-box-seam"></i>

                                </div>


                                <div class="product-stat-info">

                                    <span>
                                        Tổng sản phẩm
                                    </span>

                                    <h3>
                                        ${products.size()}
                                    </h3>

                                </div>

                            </div>


                            <div class="product-stat-card">

                                <div class="product-stat-icon green">

                                    <i class="bi bi-check-circle"></i>

                                </div>


                                <div class="product-stat-info">

                                    <span>
                                        Đang kinh doanh
                                    </span>

                                    <h3>
                                        ${activeProductCount}
                                    </h3>

                                </div>

                            </div>


                            <div class="product-stat-card">

                                <div class="product-stat-icon orange">

                                    <i class="bi bi-exclamation-triangle"></i>

                                </div>


                                <div class="product-stat-info">

                                    <span>
                                        Sắp hết hàng
                                    </span>

                                    <h3>
                                        ${lowStockCount}
                                    </h3>

                                </div>

                            </div>


                            <div class="product-stat-card">

                                <div class="product-stat-icon red">

                                    <i class="bi bi-x-circle"></i>

                                </div>


                                <div class="product-stat-info">

                                    <span>
                                        Ngừng kinh doanh
                                    </span>

                                    <h3>
                                        ${inactiveProductCount}
                                    </h3>

                                </div>

                            </div>

                        </div>

                        <div class="product-filter">
                            <div class="filter-left">

                                <button class="filter-btn active" type="button" data-filter="all">
                                    Tất cả
                                </button>

                                <c:forEach var="cat" items="${parentCategories}">
                                    <button class="filter-btn" type="button" data-filter="${cat.name}">
                                        <c:out value="${cat.name}" />
                                    </button>
                                </c:forEach>

                            </div>


                            <div class="filter-right" style="display: flex; gap: 10px; align-items: center;">

                                <select id="subCategoryFilter"
                                    style="padding: 9px 14px; border: 1px solid var(--border); border-radius: 8px; background: var(--surface); color: var(--text); font-size: 13px; outline: none; cursor: pointer;">
                                    <option value="all">Tất cả danh mục con</option>
                                    <c:forEach var="cat" items="${categories}">
                                        <c:if test="${cat.parentId != null && cat.parentId > 0}">
                                            <option value="${cat.name}" data-parent="${cat.parentName}">
                                                <c:out value="${cat.name}" /> (${cat.parentName})
                                            </option>
                                        </c:if>
                                    </c:forEach>
                                </select>

                                <select id="statusFilter">

                                    <option value="all">
                                        Tất cả trạng thái
                                    </option>

                                    <option value="Đang kinh doanh">
                                        Đang kinh doanh
                                    </option>

                                    <option value="Sắp hết hàng">
                                        Sắp hết hàng
                                    </option>

                                    <option value="Ngừng kinh doanh">
                                        Ngừng kinh doanh
                                    </option>

                                </select>

                            </div>

                        </div>

                        <div class="table-wrapper">

                            <table class="product-table">

                                <thead>

                                    <tr>

                                        <th>Sản phẩm</th>
                                        <th>Danh mục</th>
                                        <th>Giá</th>
                                        <th>Tồn kho</th>
                                        <th>Trạng thái</th>
                                        <th>Thao tác</th>

                                    </tr>

                                </thead>


                                <tbody id="productTableBody">

                                    <c:choose>

                                        <c:when test="${not empty products}">

                                            <c:forEach var="product" items="${products}">

                                                <tr data-category="${product.categoryName}"
                                                    data-category-id="${product.categoryId}"
                                                    data-sub-category="${product.subCategoryName}"
                                                    data-sub-category-id="${product.subCategoryId}"
                                                    data-supplier="${product.supplierName}"
                                                    data-supplier-id="${product.supplierId}"
                                                    data-status="${product.status == 'inactive' ? 'inactive' : (product.stock <= 0 ? 'inactive' : (product.stock <= 10 ? 'low_stock' : 'active'))}"
                                                    data-name="${product.name}" data-code="${product.code}">

                                                    <td>

                                                        <div class="table-product">

                                                            <div class="table-product-image">

                                                                <c:choose>

                                                                    <c:when test="${not empty product.image}">

                                                                        <img src="${pageContext.request.contextPath}/images/${product.image}"
                                                                            alt="${product.name}" width="50"
                                                                            height="50">

                                                                    </c:when>

                                                                    <c:otherwise>

                                                                        <i class="bi bi-image"></i>

                                                                    </c:otherwise>

                                                                </c:choose>

                                                            </div>


                                                            <div>

                                                                <strong>

                                                                    <c:out value="${product.name}" />

                                                                </strong>


                                                                <span>

                                                                    <c:out value="${product.code}" />

                                                                </span>

                                                            </div>

                                                        </div>

                                                    </td>


                                                    <td>
                                                        <div>
                                                            <strong style="color:#0f172a;">
                                                                <c:out
                                                                    value="${not empty product.categoryName ? product.categoryName : 'Chưa phân loại'}" />
                                                            </strong>
                                                            <c:if test="${not empty product.supplierName}">
                                                                <div
                                                                    style="margin-top:3px; font-size:11.5px; color:#0369a1; display:flex; align-items:center; gap:4px;">
                                                                    <i class="bi bi-truck"></i>
                                                                    <c:out value="${product.supplierName}" />
                                                                </div>
                                                            </c:if>
                                                        </div>
                                                    </td>


                                                    <td>

                                                        ${product.price}đ

                                                    </td>


                                                    <td>
                                                        <div style="font-size:14px; font-weight:700; color:#0f172a;">
                                                            ${product.stock}</div>
                                                        <c:if test="${not empty productColorMap[product.id]}">
                                                            <div
                                                                style="display:flex; flex-wrap:wrap; gap:3px; margin-top:4px; max-width: 200px;">
                                                                <c:forEach var="pcq"
                                                                    items="${productColorMap[product.id]}">
                                                                    <span
                                                                        title="Màu: ${pcq.colorName} - Tồn kho: ${pcq.quantity}"
                                                                        style="display:inline-flex; align-items:center; gap:4px; padding:2px 6px; border-radius:4px; font-size:11px; font-weight:600; background:#f1f5f9; color:#1e293b; border:1px solid #e2e8f0;">
                                                                        <span
                                                                            style="display:inline-block; width:8px; height:8px; border-radius:50%; background:${pcq.colorCode}; border:1px solid rgba(0,0,0,0.15);"></span>
                                                                        <span>${pcq.colorName}:
                                                                            <b>${pcq.quantity}</b></span>
                                                                    </span>
                                                                </c:forEach>
                                                            </div>
                                                        </c:if>
                                                    </td>


                                                    <td>

                                                        <c:choose>
                                                            <c:when test="${product.status == 'inactive'}">
                                                                <span class="product-status inactive">
                                                                    Ngừng kinh doanh
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${product.stock <= 0}">
                                                                <span class="product-status inactive"
                                                                    style="background:#fee2e2; color:#dc2626; border:1px solid #fca5a5;">
                                                                    Hết hàng
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${product.stock <= 10}">
                                                                <span class="product-status warning">
                                                                    Sắp hết hàng
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="product-status active">
                                                                    Đang kinh doanh
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>

                                                    </td>


                                                    <td>

                                                        <div class="action-buttons">

                                                            <button class="btn-view" type="button" title="Xem"
                                                                data-id="${product.id}" data-name="${product.name}"
                                                                data-code="${product.code}"
                                                                data-category="${product.categoryName}"
                                                                data-category-id="${product.categoryId}"
                                                                data-sub-category="${product.subCategoryName}"
                                                                data-sub-category-id="${product.subCategoryId}"
                                                                data-supplier="${product.supplierName}"
                                                                data-supplier-id="${product.supplierId}"
                                                                data-price="${product.price}"
                                                                data-stock="${product.stock}"
                                                                data-status="${product.status}"
                                                                data-image="${product.image}"
                                                                data-description="${product.description}">

                                                                <i class="bi bi-eye"></i>

                                                            </button>


                                                            <button class="btn-edit" type="button" title="Sửa"
                                                                data-id="${product.id}"
                                                                data-name="<c:out value='${product.name}' />"
                                                                data-code="${product.code}"
                                                                data-category-id="${product.categoryId}"
                                                                data-sub-category-id="${product.subCategoryId}"
                                                                data-supplier-id="${product.supplierId}"
                                                                data-price="${product.price}"
                                                                data-stock="${product.stock}"
                                                                data-status="${product.status}"
                                                                data-image="${product.image}"
                                                                data-description="<c:out value='${product.description}' />">
                                                                <i class="bi bi-pencil"></i>
                                                            </button>


                                                            <button class="btn-images" type="button"
                                                                title="Quản lý ảnh chi tiết & Màu sắc"
                                                                data-id="${product.id}" data-name="${product.name}"
                                                                data-code="${product.code}">
                                                                <i class="bi bi-images"></i>
                                                                <c:set var="cImg"
                                                                    value="${imageCountMap != null ? imageCountMap[product.id] : 0}" />
                                                                <span
                                                                    class="badge-img-count ${cImg > 0 ? 'has-images' : 'no-images'}">
                                                                    ${cImg > 0 ? cImg : 0}
                                                                </span>
                                                            </button>

                                                            <button class="btn-delete" type="button" title="Xóa"
                                                                data-id="${product.id}">

                                                                <i class="bi bi-trash"></i>

                                                            </button>

                                                            <a href="${pageContext.request.contextPath}/product-detail?id=${product.id}"
                                                                target="_blank" class="btn-storefront"
                                                                title="Xem trang chi tiết trên web (mở tab mới)">
                                                                <i class="bi bi-box-arrow-up-right"></i>
                                                            </a>

                                                        </div>

                                                    </td>

                                                </tr>

                                            </c:forEach>

                                        </c:when>


                                        <c:otherwise>

                                            <tr>

                                                <td colspan="6" style="text-align: center; padding: 30px;">

                                                    Chưa có sản phẩm nào trong cửa hàng.

                                                </td>

                                            </tr>

                                        </c:otherwise>

                                    </c:choose>

                                </tbody>

                            </table>


                            <div class="no-result" id="noResult">

                                <i class="bi bi-search"></i>

                                <p>
                                    Không tìm thấy sản phẩm.
                                </p>

                            </div>

                        </div>


                        <div class="pagination">

                            <button type="button" id="prevPageBtn">
                                <i class="bi bi-chevron-left"></i>
                            </button>

                            <div class="pagination-numbers" id="paginationNumbers">
                                <!-- JS render số trang ở đây -->
                            </div>

                            <button type="button" id="nextPageBtn">
                                <i class="bi bi-chevron-right"></i>
                            </button>

                        </div>

                    </div>

                </main>

            </div>


            <div class="admin-modal" id="productModal">

                <div class="modal-content product-edit-modal-content">

                    <form id="productForm" method="post" action="${pageContext.request.contextPath}/admin/products"
                        enctype="multipart/form-data" class="product-modal-flex-form">

                        <!-- HEADER CỐ ĐỊNH Ở ĐỈNH MODAL -->
                        <div class="product-modal-sticky-header">
                            <div class="header-title-wrap">
                                <div class="header-icon-badge">
                                    <i class="bi bi-box-seam"></i>
                                </div>
                                <div>
                                    <h2 id="modalTitle">Thêm sản phẩm</h2>
                                    <span class="header-sub-desc">Điền thông tin và quản lý thư viện ảnh chi tiết / góc
                                        chụp</span>
                                </div>
                            </div>

                            <button type="button" id="closeModal" class="btn-close-modal-clean" title="Đóng modal">
                                <i class="bi bi-x-lg"></i>
                            </button>
                        </div>

                        <!-- PHẦN THÂN CUỘN MƯỢT MÀ -->
                        <div class="product-modal-scrollable-body">

                            <input type="hidden" name="action" id="formAction" value="add">

                            <input type="hidden" name="id" id="productId">

                            <!-- Giữ lại tên file ảnh cũ khi sửa sản phẩm mà không chọn ảnh mới -->
                            <input type="hidden" name="oldImage" id="oldImage" value="">

                            <div class="form-row">

                                <div class="form-group">

                                    <label>
                                        Tên sản phẩm <span style="color:#ef4444;">*</span>
                                    </label>

                                    <input type="text" name="name" placeholder="Nhập tên sản phẩm..." required>

                                </div>


                                <div class="form-group">

                                    <label>
                                        Mã sản phẩm <span style="color:#ef4444;">*</span>
                                    </label>

                                    <input type="text" name="code" placeholder="VD: SP006" required>

                                </div>

                            </div>


                            <div class="form-row" style="display:grid; grid-template-columns: 1fr 1fr; gap:14px;">
                                <div class="form-group">
                                    <label>Danh mục lớn (Cha) <span style="color:#ef4444;">*</span></label>
                                    <select name="categoryId" id="categoryId" required>
                                        <option value="">-- Chọn danh mục lớn --</option>
                                        <c:forEach var="pCat" items="${parentCategories}">
                                            <option value="${pCat.id}">
                                                <c:out value="${pCat.name}" />
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>

                                <div class="form-group">
                                    <label>Danh mục con</label>
                                    <select name="subCategoryId" id="subCategoryId">
                                        <option value="">-- (Không có) Chỉ danh mục lớn --</option>
                                        <c:forEach var="cat" items="${categories}">
                                            <c:if test="${cat.parentId != null && cat.parentId > 0}">
                                                <option value="${cat.id}" data-parent="${cat.parentId}">
                                                    <c:out value="${cat.name}" /> (thuộc: ${cat.parentName})
                                                </option>
                                            </c:if>
                                        </c:forEach>
                                    </select>
                                </div>
                            </div>

                            <div class="form-row"
                                style="display:grid; grid-template-columns: 1fr 1fr; gap:14px; margin-top:10px;">
                                <div class="form-group">
                                    <label>Nhà cung cấp nguồn hàng</label>
                                    <select name="supplierId" id="supplierId">
                                        <option value="">-- Chọn nhà cung cấp (tùy chọn) --</option>
                                        <c:forEach var="sup" items="${suppliers}">
                                            <option value="${sup.id}">
                                                <c:out value="${sup.name}" /> (${sup.code})
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>

                                <div class="form-group">
                                    <label>Giá sản phẩm (VNĐ) <span style="color:#ef4444;">*</span></label>
                                    <input type="number" name="price" step="any" min="0" placeholder="Nhập giá bán"
                                        required>
                                </div>
                            </div>


                            <div class="form-row">

                                <div class="form-group">

                                    <label>
                                        Số lượng tồn kho <span style="color:#ef4444;">*</span>
                                    </label>

                                    <input type="number" name="stock" min="0" placeholder="Nhập số lượng" required>

                                </div>


                                <div class="form-group">

                                    <label>
                                        Trạng thái
                                    </label>

                                    <select name="status" required>
                                        <option value="active">Đang kinh doanh</option>
                                        <option value="low_stock">Sắp hết hàng</option>
                                        <option value="inactive">Ngừng kinh doanh</option>
                                    </select>

                                </div>

                            </div>

                            <!-- KHU VỰC PHÂN LOẠI MÀU SẮC & SỐ LƯỢNG TỒN KHO THEO MÀU -->
                            <div class="product-form-section color-variants-section"
                                style="background:#f8fafc; border:1.5px dashed #cbd5e1; border-radius:12px; padding:16px; margin: 16px 0;">
                                <div
                                    style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; flex-wrap:wrap; gap:8px;">
                                    <div>
                                        <strong
                                            style="font-size:14px; color:#0f172a; display:flex; align-items:center; gap:6px;">
                                            <i class="bi bi-palette-fill" style="color:#f59e0b;"></i> Phân loại màu sắc
                                            & Tồn kho theo từng màu
                                        </strong>
                                        <span style="font-size:12px; color:#64748b; display:block; margin-top:2px;">
                                            Nhập số lượng cho từng màu. Tổng số lượng sẽ tự động cộng dồn vào ô
                                            <strong>"Số lượng tồn kho"</strong>.
                                        </span>
                                    </div>
                                    <div style="display:flex; gap:8px; align-items:center;">
                                        <button type="button" id="btnSyncColorsFromImages"
                                            style="background:#f1f5f9; color:#334155; border:1px solid #cbd5e1; padding:7px 12px; border-radius:8px; font-size:12px; font-weight:600; cursor:pointer; display:inline-flex; align-items:center; gap:5px;"
                                            title="Tự động lấy tất cả các màu đang có trong ảnh bìa và thư viện ảnh">
                                            <i class="bi bi-magic"></i> Lấy màu từ ảnh
                                        </button>
                                        <button type="button" id="btnAddColorVariant"
                                            style="background:#0f172a; color:#fff; border:none; padding:7px 14px; border-radius:8px; font-size:12.5px; font-weight:600; cursor:pointer; display:inline-flex; align-items:center; gap:6px; box-shadow:0 2px 6px rgba(15,23,42,0.15);">
                                            <i class="bi bi-plus-lg"></i> Thêm màu
                                        </button>
                                    </div>
                                </div>

                                <div id="colorVariantContainer" style="display:flex; flex-direction:column; gap:8px;">
                                    <!-- Dynamic color rows -->
                                </div>
                            </div>

                            <!-- KHU VỰC ẢNH ĐẠI DIỆN CHÍNH -->
                            <div class="product-form-section">
                                <div class="section-badge-header">
                                    <span class="badge-tag main"><i class="bi bi-star-fill"></i> Ảnh đại diện chính (Ảnh
                                        bìa)</span>
                                    <span class="section-hint">Ảnh hiển thị ngoài trang chủ, danh mục sản phẩm và
                                        thumbnail chính</span>
                                </div>

                                <div class="main-image-upload-card">
                                    <div class="main-image-preview-box" id="imagePreview">
                                        <img id="imagePreviewImg" src="" alt="Xem trước ảnh" style="display:none;">
                                        <div id="imagePreviewIcon" class="preview-empty-state">
                                            <i class="bi bi-image"></i>
                                            <span>Chưa chọn ảnh</span>
                                        </div>
                                    </div>

                                    <div class="main-image-meta">
                                        <div class="upload-btn-row">
                                            <label for="imageInput" class="btn-select-file">
                                                <i class="bi bi-cloud-arrow-up-fill"></i> Chọn ảnh bìa
                                            </label>
                                            <input type="file" name="image" id="imageInput"
                                                accept="image/png, image/jpeg, image/jpg, image/webp"
                                                style="display:none;">
                                            <span id="imageFileName" class="file-name-text">Chưa chọn file nào</span>
                                        </div>

                                        <div class="main-color-config">
                                            <div class="color-field">
                                                <label>Tên màu của ảnh này</label>
                                                <input type="text" name="mainColorName" id="mainColorName"
                                                    placeholder="VD: Đen, Trắng, Xanh hoa..."
                                                    class="form-control-custom">
                                            </div>
                                            <div class="color-field-picker">
                                                <label>Mã màu (Hex)</label>
                                                <div class="picker-flex">
                                                    <input type="color" id="mainColorPicker" value="#111827"
                                                        class="color-picker-input" title="Chọn màu trực quan">
                                                    <input type="text" name="mainColorCode" id="mainColorCode"
                                                        value="#111827" class="form-control-custom color-hex-text"
                                                        maxlength="9">
                                                </div>
                                            </div>
                                        </div>
                                        <div class="quick-color-presets mini" id="mainColorPresets"
                                            style="margin-top: 4px;">
                                            <button type="button" class="preset-pill" data-name="Đen"
                                                data-code="#111827" style="--c:#111827">Đen</button>
                                            <button type="button" class="preset-pill" data-name="Trắng"
                                                data-code="#f8fafc" style="--c:#f8fafc; color:#111;">Trắng</button>
                                            <button type="button" class="preset-pill" data-name="Xám"
                                                data-code="#6b7280" style="--c:#6b7280">Xám</button>
                                            <button type="button" class="preset-pill" data-name="Đỏ" data-code="#ef4444"
                                                style="--c:#ef4444">Đỏ</button>
                                            <button type="button" class="preset-pill" data-name="Xanh Navy"
                                                data-code="#1e3a8a" style="--c:#1e3a8a">Xanh</button>
                                            <button type="button" class="preset-pill" data-name="Xanh rêu"
                                                data-code="#15803d" style="--c:#15803d">Rêu</button>
                                            <button type="button" class="preset-pill" data-name="Be" data-code="#fef3c7"
                                                style="--c:#fef3c7; color:#111;">Be</button>
                                            <button type="button" class="preset-pill" data-name="Vàng"
                                                data-code="#f59e0b" style="--c:#f59e0b">Vàng</button>
                                            <button type="button" class="preset-pill" data-name="Hồng"
                                                data-code="#f472b6" style="--c:#f472b6">Hồng</button>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- KHU VỰC THÊM NHIỀU ẢNH CHI TIẾT & GÓC CHỤP (GALLERY) -->
                            <div class="product-form-section gallery-form-section">
                                <div class="section-badge-header">
                                    <div style="display:flex; align-items:center; gap:8px;">
                                        <span class="badge-tag multi"><i class="bi bi-images"></i> Thư viện ảnh chi tiết
                                            & Góc chụp (Gallery)</span>
                                        <span class="badge-gallery-count" id="detailImagesCountBadge"
                                            style="display:none;">0 ảnh</span>
                                    </div>
                                    <span class="section-hint">Tải lên các góc chụp (mặt trước, sau, cận chất vải...)
                                        hoặc ảnh cho từng màu sắc để hiển thị gallery chi tiết ngoài web</span>
                                    <div class="gallery-header-actions">
                                        <input type="file" id="multiFilesInput" multiple
                                            accept="image/png, image/jpeg, image/jpg, image/webp" style="display:none;">
                                        <button type="button" class="btn-select-multi-files" id="btnSelectMultiFiles"
                                            title="Chọn cùng lúc nhiều ảnh từ máy tính">
                                            <i class="bi bi-folder-plus"></i> Chọn nhiều ảnh
                                        </button>
                                        <button type="button" class="btn-sync-color-all" id="btnSyncColorAll"
                                            title="Áp dụng màu áo chính cho toàn bộ ảnh chi tiết">
                                            <i class="bi bi-palette2"></i> Đồng bộ màu áo cho tất cả ảnh
                                        </button>
                                        <button type="button" class="btn-add-detail-row" id="btnAddDetailImage"
                                            title="Thêm 1 ô ảnh riêng lẻ">
                                            <i class="bi bi-plus-lg"></i> Thêm từng ảnh
                                        </button>
                                        <button type="button" class="btn-clear-all-detail" id="btnClearAllDetail"
                                            title="Xóa tất cả ảnh đã chọn" style="display:none;">
                                            <i class="bi bi-trash3"></i> Xóa tất cả
                                        </button>
                                    </div>
                                </div>

                                <!-- Thanh gợi ý nhanh các góc chụp tiêu chuẩn cho ngành thời trang -->
                                <div class="quick-angle-suggestions-bar">
                                    <span class="suggestions-label"><i class="bi bi-stars"></i> Gợi ý góc chụp:</span>
                                    <button type="button" class="angle-chip" data-angle="Mặt trước">+ Mặt trước</button>
                                    <button type="button" class="angle-chip" data-angle="Mặt sau">+ Mặt sau</button>
                                    <button type="button" class="angle-chip" data-angle="Cận chất vải">+ Cận chất
                                        vải</button>
                                    <button type="button" class="angle-chip" data-angle="Bo cổ & Tay">+ Bo cổ /
                                        Tay</button>
                                    <button type="button" class="angle-chip" data-angle="Chi tiết thêu/Logo">+ Cận
                                        Logo</button>
                                    <button type="button" class="angle-chip" data-angle="Tag mác áo">+ Tag mác</button>
                                    <button type="button" class="angle-chip" data-angle="Khóa kéo / Dây rút">+ Khóa
                                        kéo</button>
                                </div>

                                <!-- Khung Kéo & Thả ảnh nhanh -->
                                <div class="detail-dropzone" id="detailDropzone"
                                    title="Kéo thả ảnh hoặc click để chọn nhiều ảnh">
                                    <div class="dropzone-icon-circle">
                                        <i class="bi bi-cloud-arrow-up-fill"></i>
                                    </div>
                                    <div class="dropzone-info">
                                        <strong class="dropzone-title">Kéo & thả nhiều ảnh chi tiết vào đây, hoặc <span
                                                class="browse-link">click để chọn file</span></strong>
                                        <span class="dropzone-desc">Hỗ trợ JPG, JPEG, PNG, WEBP (tối đa 10MB/ảnh). Xem
                                            trước ngay lập tức, tự động nhận diện màu & góc chụp!</span>
                                        <div class="dropzone-file-badges">
                                            <span class="file-badge">JPG / JPEG</span>
                                            <span class="file-badge">PNG</span>
                                            <span class="file-badge">WEBP</span>
                                            <span class="file-badge highlight">Nhiều ảnh cùng lúc</span>
                                        </div>
                                    </div>
                                </div>

                                <!-- BỘ LỌC THEO MÀU SẮC CHO CÁC DÒNG ẢNH CHI TIẾT TRONG FORM -->
                                <div id="detailImagesColorFilterBar"
                                    style="display:none; align-items:center; gap:8px; margin: 12px 0 14px; flex-wrap:wrap; padding: 10px 14px; background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0;">
                                </div>

                                <div id="formDetailImagesContainer" class="detail-images-list">
                                    <!-- Các dòng ảnh theo màu sẽ được tạo động tại đây -->
                                </div>

                                <div id="emptyDetailHint" class="empty-detail-hint">
                                    <div class="empty-icon-circle"><i class="bi bi-images"></i></div>
                                    <div class="empty-text">
                                        <strong>Chưa có ảnh chi tiết nào</strong>
                                        <p>Hãy bấm <strong>"Chọn nhiều ảnh"</strong> hoặc kéo thả ảnh vào khung trên để
                                            thêm các góc chụp (mặt sau, chi tiết vải...) cho sản phẩm.</p>
                                    </div>
                                </div>
                            </div>


                            <div class="form-group">

                                <label>
                                    Mô tả sản phẩm
                                </label>

                                <textarea name="description" rows="4" placeholder="Nhập mô tả sản phẩm..."></textarea>

                            </div>

                        </div>

                        <!-- FOOTER CỐ ĐỊNH Ở ĐÁY MODAL -->
                        <div class="product-modal-sticky-footer">

                            <button type="button" class="btn-cancel" id="cancelModal">
                                Hủy
                            </button>

                            <button type="submit" class="btn-save">
                                <i class="bi bi-check-lg"></i> Lưu sản phẩm
                            </button>

                        </div>

                    </form>

                </div>

            </div>

            <!-- =====================================================
     MODAL: QUẢN LÝ ẢNH CHI TIẾT & MÀU SẮC SẢN PHẨM
===================================================== -->
            <div class="admin-modal" id="productImagesModal">
                <div class="modal-content product-images-modal-content">
                    <div class="images-modal-header">
                        <div class="images-modal-header-left">
                            <div class="images-modal-header-icon">
                                <i class="bi bi-images"></i>
                            </div>
                            <div>
                                <h2 id="imgModalTitle">Quản lý ảnh chi tiết & Màu sắc</h2>
                                <p class="modal-subtitle">
                                    Sản phẩm: <strong id="imgModalProdName"></strong>
                                    <span class="modal-sku-tag" id="imgModalProdCode"></span>
                                </p>
                            </div>
                        </div>
                        <div class="images-modal-header-right">
                            <a id="imgModalLiveLink" href="#" target="_blank" class="btn-view-live"
                                title="Xem ngay trên trang web">
                                <i class="bi bi-eye"></i> Xem trên web
                            </a>
                            <button type="button" class="btn-modal-close" id="closeImagesModal" title="Đóng">
                                <i class="bi bi-x-lg"></i>
                            </button>
                        </div>
                    </div>

                    <div class="images-modal-body">
                        <!-- FORM THÊM ẢNH MỚI THEO MÀU -->
                        <div class="add-image-card">
                            <div class="card-section-title">
                                <i class="bi bi-plus-circle-fill"></i> Thêm ảnh chi tiết mới theo màu
                            </div>

                            <form id="uploadImageForm" enctype="multipart/form-data">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="productId" id="uploadModalProductId">

                                <div class="upload-form-grid">
                                    <!-- CỘT ẢNH -->
                                    <div class="upload-col-file">
                                        <label class="form-label-small">Ảnh sản phẩm <span
                                                style="color:#ef4444;">*</span></label>
                                        <div class="upload-dropzone" id="modalDropzone" title="Nhấp để chọn file ảnh">
                                            <img id="modalImgPreview" src="" alt="Xem trước ảnh" style="display:none;">
                                            <div class="dropzone-placeholder" id="modalDropzonePlaceholder">
                                                <i class="bi bi-cloud-arrow-up"></i>
                                                <span>Chọn ảnh từ máy</span>
                                                <small>PNG, JPG, WEBP (tối đa 10MB)</small>
                                            </div>
                                            <input type="file" name="imageFile" id="modalImageFileInput"
                                                accept="image/*" style="display:none;" required>
                                        </div>
                                    </div>

                                    <!-- CỘT THÔNG TIN MÀU SẮC -->
                                    <div class="upload-col-info">
                                        <div>
                                            <label class="form-label-small">Chọn nhanh màu phổ biến:</label>
                                            <div class="quick-color-presets" id="quickColorPresets">
                                                <button type="button" class="preset-pill" data-name="Đen"
                                                    data-code="#111827" style="--c:#111827">Đen</button>
                                                <button type="button" class="preset-pill" data-name="Trắng"
                                                    data-code="#f8fafc" style="--c:#f8fafc; color:#111;">Trắng</button>
                                                <button type="button" class="preset-pill" data-name="Xám"
                                                    data-code="#6b7280" style="--c:#6b7280">Xám</button>
                                                <button type="button" class="preset-pill" data-name="Xanh Navy"
                                                    data-code="#1e3a8a" style="--c:#1e3a8a">Xanh Navy</button>
                                                <button type="button" class="preset-pill" data-name="Đỏ"
                                                    data-code="#ef4444" style="--c:#ef4444">Đỏ</button>
                                                <button type="button" class="preset-pill" data-name="Be"
                                                    data-code="#fef3c7" style="--c:#fef3c7; color:#111;">Be</button>
                                                <button type="button" class="preset-pill" data-name="Hồng"
                                                    data-code="#f472b6" style="--c:#f472b6">Hồng</button>
                                                <button type="button" class="preset-pill" data-name="Xanh Jean"
                                                    data-code="#2563eb" style="--c:#2563eb">Xanh Jean</button>
                                                <button type="button" class="preset-pill" data-name="Nâu"
                                                    data-code="#78350f" style="--c:#78350f">Nâu</button>
                                            </div>
                                        </div>

                                        <div class="color-inputs-row">
                                            <div class="color-input-group">
                                                <label class="form-label-small">Tên màu / Góc chụp (Tùy chọn)</label>
                                                <input type="text" name="colorName" id="modalColorNameInput"
                                                    placeholder="VD: Mặt sau, Cận cảnh, Xanh Navy, Trắng..."
                                                    class="form-control-custom">
                                            </div>

                                            <div class="color-picker-group">
                                                <label class="form-label-small">Mã màu (Hex)</label>
                                                <div class="picker-flex">
                                                    <input type="color" id="modalColorPicker" value="#111827"
                                                        class="color-picker-input" title="Chọn màu trực quan">
                                                    <input type="text" name="colorCode" id="modalColorCodeInput"
                                                        value="#111827" class="form-control-custom color-hex-text"
                                                        maxlength="9">
                                                </div>
                                            </div>
                                        </div>

                                        <div class="upload-options-row">
                                            <label class="checkbox-label">
                                                <input type="checkbox" name="isPrimary" value="true"
                                                    id="modalIsPrimaryCheckbox">
                                                <span>Đặt làm ảnh đại diện chính của sản phẩm</span>
                                            </label>

                                            <button type="submit" class="btn-submit-upload" id="modalUploadSubmitBtn">
                                                <i class="bi bi-cloud-arrow-up-fill"></i> Tải lên & Thêm ảnh
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </form>
                        </div>

                        <!-- DANH SÁCH ẢNH HIỆN TẠI -->
                        <div class="images-list-section">
                            <div class="list-section-header">
                                <div class="card-section-title" style="margin-bottom:0;">
                                    <i class="bi bi-collection-fill"></i> Các ảnh hiện có của sản phẩm (<span
                                        id="modalImagesCount">0</span>)
                                </div>
                                <span class="list-hint-text">
                                    <i class="bi bi-info-circle"></i> Khách hàng bấm chọn màu nào sẽ tự động nhìn thấy
                                    ảnh màu đó trên web
                                </span>
                            </div>

                            <!-- BỘ LỌC THEO MÀU SẮC CHO CÁC ẢNH CỦA SẢN PHẨM -->
                            <div class="modal-images-filter-bar" id="modalImagesFilterBar"
                                style="display:none; align-items:center; gap:8px; margin: 12px 0 16px; flex-wrap:wrap;">
                            </div>

                            <div class="product-images-grid" id="modalImagesGrid">
                                <!-- JS render danh sách card ảnh ở đây -->
                            </div>

                            <div class="empty-images-state" id="modalEmptyImages" style="display:none;">
                                <i class="bi bi-images"></i>
                                <h4>Chưa có ảnh chi tiết nào</h4>
                                <p>Hãy tải lên các góc chụp hoặc các màu sắc khác nhau của sản phẩm ở khung phía trên.
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>


            <script src="${pageContext.request.contextPath}/js/admin.js"></script>
            <script>
                document.addEventListener("DOMContentLoaded", function () {

                    // ================================
                    // ELEMENT
                    // ================================

                    const searchInput = document.getElementById("productSearch");
                    const statusFilter = document.getElementById("statusFilter");
                    const subCategoryFilter = document.getElementById("subCategoryFilter");
                    const tableBody = document.getElementById("productTableBody");
                    const buttons = document.querySelectorAll(".filter-btn");
                    const noResult = document.getElementById("noResult");

                    const prevPageBtn = document.getElementById("prevPageBtn");
                    const nextPageBtn = document.getElementById("nextPageBtn");
                    const paginationNumbers = document.getElementById("paginationNumbers");

                    const contextPath = "${pageContext.request.contextPath}";

                    // Các phần tử liên quan tới upload ảnh
                    const imageInput = document.getElementById("imageInput");
                    const imagePreviewImg = document.getElementById("imagePreviewImg");
                    const imagePreviewIcon = document.getElementById("imagePreviewIcon");
                    const imageFileName = document.getElementById("imageFileName");
                    const oldImageField = document.getElementById("oldImage");

                    // Các phần tử của modal / form
                    const productModal = document.getElementById("productModal");
                    const productForm = document.getElementById("productForm");
                    const modalTitle = document.getElementById("modalTitle");
                    const formAction = document.getElementById("formAction");
                    const productIdInput = document.getElementById("productId");
                    const categorySelect = document.getElementById("categoryId");

                    const addProductButton = document.getElementById("addProductButton");
                    const closeModalBtn = document.getElementById("closeModal");
                    const cancelModalBtn = document.getElementById("cancelModal");

                    const ROWS_PER_PAGE = 5;

                    let currentCategory = "all";
                    let currentPage = 1;

                    // Lưu toàn bộ các dòng sản phẩm gốc (chỉ lấy 1 lần khi load trang)
                    const allRows = tableBody
                        ? Array.from(tableBody.querySelectorAll("tr[data-name]"))
                        : [];


                    // ================================
                    // BỎ DẤU TIẾNG VIỆT
                    // ================================

                    function normalize(text) {
                        return String(text || "")
                            .normalize("NFD")
                            .replace(/[\u0300-\u036f]/g, "")
                            .replace(/đ/g, "d")
                            .replace(/Đ/g, "D")
                            .toLowerCase()
                            .trim();
                    }


                    // ================================
                    // CHUẨN HÓA STATUS
                    // ================================

                    function getStatus(status) {

                        const value = normalize(status);

                        if (value === "active" || value === "dang kinh doanh") {
                            return "active";
                        }

                        if (
                            value === "low_stock" ||
                            value === "low stock" ||
                            value === "sap het hang"
                        ) {
                            return "low_stock";
                        }

                        if (
                            value === "inactive" ||
                            value === "ngung kinh doanh" ||
                            value === "ngung hoat dong"
                        ) {
                            return "inactive";
                        }

                        return value;
                    }


                    // ================================
                    // LỌC (không đụng tới DOM, chỉ trả về mảng dòng phù hợp)
                    // ================================

                    function getFilteredRows() {

                        const keyword = normalize(searchInput ? searchInput.value : "");
                        const status = statusFilter ? getStatus(statusFilter.value) : "all";

                        return allRows.filter(function (row) {

                            const name = normalize(row.getAttribute("data-name"));
                            const code = normalize(row.getAttribute("data-code"));
                            const category = normalize(row.getAttribute("data-category"));
                            const subCategory = normalize(row.getAttribute("data-sub-category"));
                            const productStatus = getStatus(row.getAttribute("data-status"));
                            const selectedSubCat = subCategoryFilter ? normalize(subCategoryFilter.value) : "all";

                            const searchOK =
                                keyword === "" ||
                                name.includes(keyword) ||
                                code.includes(keyword);

                            let categoryOK = true;
                            if (currentCategory !== "all") {
                                categoryOK = category.includes(normalize(currentCategory));
                            }

                            let subCategoryOK = true;
                            if (selectedSubCat !== "all") {
                                subCategoryOK = subCategory === selectedSubCat;
                            }

                            let statusOK = true;
                            if (status !== "all") {
                                statusOK = productStatus === status;
                            }

                            return searchOK && categoryOK && subCategoryOK && statusOK;
                        });
                    }


                    // ================================
                    // RENDER: ÁP DỤNG LỌC + PHÂN TRANG
                    // ================================

                    function renderProducts() {

                        if (!tableBody) return;

                        const filtered = getFilteredRows();
                        const totalPages = Math.max(1, Math.ceil(filtered.length / ROWS_PER_PAGE));

                        if (currentPage > totalPages) currentPage = totalPages;

                        allRows.forEach(function (row) {
                            row.style.display = "none";
                        });

                        const start = (currentPage - 1) * ROWS_PER_PAGE;
                        const pageRows = filtered.slice(start, start + ROWS_PER_PAGE);

                        pageRows.forEach(function (row) {
                            row.style.display = "";
                            tableBody.appendChild(row);
                        });

                        if (noResult) {
                            noResult.style.display = filtered.length === 0 ? "flex" : "none";
                        }

                        renderPagination(totalPages);
                    }


                    function renderPagination(totalPages) {

                        if (!paginationNumbers) return;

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
                                renderProducts();
                            });

                            paginationNumbers.appendChild(btn);
                        }

                        // Nhãn phân biệt trang hiện tại rõ ràng
                        const pageIndicator = document.createElement("span");
                        pageIndicator.className = "pagination-page-indicator";
                        pageIndicator.innerHTML = '<i class="bi bi-file-earmark-text"></i> Trang <strong>' + currentPage + '</strong> / <strong>' + totalPages + '</strong>';
                        paginationNumbers.appendChild(pageIndicator);

                        if (prevPageBtn) prevPageBtn.disabled = currentPage <= 1;
                        if (nextPageBtn) nextPageBtn.disabled = currentPage >= totalPages;
                    }

                    // ========================================================
                    // XỬ LÝ LỌC DANH MỤC CON THEO DANH MỤC LỚN (CHA)
                    // ========================================================
                    const subCategorySelect = document.getElementById("subCategoryId");
                    const supplierSelect = document.getElementById("supplierId");

                    function updateSubCategories(parentId, preselectedSubId) {
                        if (!subCategorySelect) return;
                        const options = subCategorySelect.querySelectorAll("option");
                        let matchedCount = 0;
                        options.forEach(function (opt) {
                            if (!opt.value) {
                                opt.style.display = "";
                                return;
                            }
                            const pId = opt.getAttribute("data-parent");
                            if (!parentId || pId === String(parentId)) {
                                opt.style.display = "";
                                matchedCount++;
                            } else {
                                opt.style.display = "none";
                            }
                        });
                        if (preselectedSubId) {
                            subCategorySelect.value = preselectedSubId;
                        } else {
                            subCategorySelect.value = "";
                        }
                    }

                    if (categorySelect) {
                        categorySelect.addEventListener("change", function () {
                            updateSubCategories(this.value, null);
                        });
                    }

                    // Khi bấm thêm sản phẩm mới
                    if (addProductButton) {
                        addProductButton.addEventListener("click", function () {
                            if (subCategorySelect) subCategorySelect.value = "";
                            if (supplierSelect) supplierSelect.value = "";
                            updateSubCategories("", null);
                        });
                    }

                    // ========================================================
                    // XỬ LÝ XEM CHI TIẾT SẢN PHẨM (MODAL VIEW)
                    // ========================================================
                    const viewProductModal = document.getElementById("viewProductModal");
                    const closeViewProductModal = document.getElementById("closeViewProductModal");
                    const closeViewProductBtn = document.getElementById("closeViewProductBtn");
                    const vProdImg = document.getElementById("vProdImg");
                    const vProdCode = document.getElementById("vProdCode");
                    const vProdName = document.getElementById("vProdName");
                    const vProdStatus = document.getElementById("vProdStatus");
                    const vProdCat = document.getElementById("vProdCat");
                    const vProdSubCat = document.getElementById("vProdSubCat");
                    const vProdSupplier = document.getElementById("vProdSupplier");
                    const vProdPrice = document.getElementById("vProdPrice");
                    const vProdStock = document.getElementById("vProdStock");
                    const vProdDesc = document.getElementById("vProdDesc");

                    function hideViewModal() {
                        if (viewProductModal) viewProductModal.classList.remove("show");
                    }
                    if (closeViewProductModal) closeViewProductModal.addEventListener("click", hideViewModal);
                    if (closeViewProductBtn) closeViewProductBtn.addEventListener("click", hideViewModal);
                    if (viewProductModal) {
                        viewProductModal.addEventListener("click", function (e) {
                            if (e.target === viewProductModal) hideViewModal();
                        });
                    }

                    document.querySelectorAll(".btn-view").forEach(function (button) {
                        button.addEventListener("click", function () {
                            if (vProdName) vProdName.textContent = this.getAttribute("data-name") || "";
                            if (vProdCode) vProdCode.textContent = this.getAttribute("data-code") || "";
                            if (vProdCat) vProdCat.textContent = this.getAttribute("data-category") || "Chưa phân loại";
                            const subName = this.getAttribute("data-sub-category");
                            if (vProdSubCat) vProdSubCat.textContent = subName ? subName : "(Không có danh mục con)";

                            const supName = this.getAttribute("data-supplier");
                            if (vProdSupplier) {
                                const supSpan = vProdSupplier.querySelector("span");
                                if (supSpan) supSpan.textContent = supName ? supName : "Chưa gắn nhà cung cấp";
                            }

                            const rawPrice = this.getAttribute("data-price") || 0;
                            if (vProdPrice) vProdPrice.textContent = Number(rawPrice).toLocaleString("vi-VN") + "đ";
                            if (vProdStock) vProdStock.textContent = (this.getAttribute("data-stock") || 0) + " sản phẩm";
                            if (vProdDesc) vProdDesc.textContent = this.getAttribute("data-description") || "Chưa có mô tả chi tiết";

                            const st = this.getAttribute("data-status");
                            if (vProdStatus) {
                                if (st === "active") vProdStatus.innerHTML = '<span class="product-status active">Đang kinh doanh</span>';
                                else if (st === "low_stock") vProdStatus.innerHTML = '<span class="product-status warning">Sắp hết hàng</span>';
                                else vProdStatus.innerHTML = '<span class="product-status inactive">Ngừng kinh doanh</span>';
                            }

                            const img = this.getAttribute("data-image");
                            if (vProdImg) {
                                if (img && img.trim().length > 0) {
                                    vProdImg.src = contextPath + "/images/" + img;
                                    vProdImg.style.display = "inline-block";
                                } else {
                                    vProdImg.style.display = "none";
                                }
                            }

                            // Tải toàn bộ ảnh chi tiết của sản phẩm để xem trong modal
                            const pId = this.getAttribute("data-id");
                            const vThumbs = document.getElementById("vProdThumbsContainer");
                            const vColorTabs = document.getElementById("vProdColorTabs");
                            const vActiveColorBadge = document.getElementById("vProdActiveColorBadge");
                            const vLiveBtn = document.getElementById("vProdLiveLink");
                            if (vLiveBtn && pId) {
                                vLiveBtn.href = contextPath + "/product-detail?id=" + pId;
                            }
                            if (vThumbs) {
                                vThumbs.innerHTML = "";
                                if (vColorTabs) vColorTabs.innerHTML = "";
                                if (vActiveColorBadge) vActiveColorBadge.style.display = "none";

                                if (pId) {
                                    fetch(contextPath + "/admin/product-images?productId=" + pId)
                                        .then(res => res.json())
                                        .then(images => {
                                            if (images && images.length > 0) {
                                                // Nhóm ảnh theo từng màu sắc
                                                const colorGroups = new Map();
                                                images.forEach((imgObj) => {
                                                    let cName = (imgObj.colorName || "Mặc định").trim();
                                                    let key = cName.toLowerCase();
                                                    if (!colorGroups.has(key)) {
                                                        colorGroups.set(key, {
                                                            name: cName,
                                                            code: imgObj.colorCode || "#111827",
                                                            items: []
                                                        });
                                                    }
                                                    colorGroups.get(key).items.push(imgObj);
                                                });

                                                function displayColorThumbs(itemList, colorName) {
                                                    vThumbs.innerHTML = "";
                                                    if (!itemList || itemList.length === 0) {
                                                        vThumbs.innerHTML = '<span style="font-size:12px; color:#94a3b8;">Không có ảnh cho màu này</span>';
                                                        return;
                                                    }
                                                    if (vProdImg && itemList[0]) {
                                                        vProdImg.src = contextPath + "/images/" + itemList[0].imageUrl;
                                                    }
                                                    if (vActiveColorBadge) {
                                                        vActiveColorBadge.textContent = (colorName ? (colorName + ": ") : "") + itemList.length + " ảnh";
                                                        vActiveColorBadge.style.display = "inline-block";
                                                    }

                                                    itemList.forEach((imgObj, i) => {
                                                        const thumb = document.createElement("img");
                                                        thumb.src = contextPath + "/images/" + imgObj.imageUrl;
                                                        thumb.style.width = "48px";
                                                        thumb.style.height = "60px";
                                                        thumb.style.objectFit = "cover";
                                                        thumb.style.borderRadius = "8px";
                                                        thumb.style.border = (i === 0) ? "2.5px solid #2563eb" : "1.5px solid #cbd5e1";
                                                        thumb.style.cursor = "pointer";
                                                        thumb.style.transition = "all 0.15s ease";
                                                        thumb.title = (imgObj.colorName ? ("Màu " + imgObj.colorName + " - ") : "") + "Ảnh " + (i + 1);
                                                        thumb.onclick = function () {
                                                            if (vProdImg) vProdImg.src = thumb.src;
                                                            vThumbs.querySelectorAll("img").forEach(t => t.style.border = "1.5px solid #cbd5e1");
                                                            thumb.style.border = "2.5px solid #2563eb";
                                                        };
                                                        vThumbs.appendChild(thumb);
                                                    });
                                                }

                                                // Nếu có nhiều màu, tạo thanh chọn màu
                                                if (vColorTabs && colorGroups.size > 1) {
                                                    vColorTabs.innerHTML = "";
                                                    let firstKey = null;

                                                    colorGroups.forEach((group, key) => {
                                                        if (!firstKey) firstKey = key;

                                                        const tabBtn = document.createElement("button");
                                                        tabBtn.type = "button";
                                                        tabBtn.className = "v-color-tab-btn";
                                                        tabBtn.dataset.colorKey = key;
                                                        tabBtn.innerHTML = '<span class="color-dot" style="background-color: ' + group.code + ';"></span>'
                                                            + '<span>' + group.name + '</span>'
                                                            + '<span class="v-tab-count">(' + group.items.length + ')</span>';

                                                        tabBtn.onclick = function () {
                                                            vColorTabs.querySelectorAll(".v-color-tab-btn").forEach(b => b.classList.remove("active"));
                                                            tabBtn.classList.add("active");
                                                            displayColorThumbs(group.items, group.name);
                                                        };

                                                        vColorTabs.appendChild(tabBtn);
                                                    });

                                                    // Nút Tất cả
                                                    const allBtn = document.createElement("button");
                                                    allBtn.type = "button";
                                                    allBtn.className = "v-color-tab-btn";
                                                    allBtn.dataset.colorKey = "all";
                                                    allBtn.innerHTML = '<i class="bi bi-grid-fill"></i><span>Tất cả</span><span class="v-tab-count">(' + images.length + ')</span>';
                                                    allBtn.onclick = function () {
                                                        vColorTabs.querySelectorAll(".v-color-tab-btn").forEach(b => b.classList.remove("active"));
                                                        allBtn.classList.add("active");
                                                        displayColorThumbs(images, "Tất cả");
                                                    };
                                                    vColorTabs.appendChild(allBtn);

                                                    // Mặc định kích hoạt màu đầu tiên
                                                    const firstBtn = vColorTabs.querySelector('.v-color-tab-btn[data-color-key="' + firstKey + '"]');
                                                    if (firstBtn) {
                                                        firstBtn.classList.add("active");
                                                        displayColorThumbs(colorGroups.get(firstKey).items, colorGroups.get(firstKey).name);
                                                    }
                                                } else {
                                                    displayColorThumbs(images, images[0] ? images[0].colorName : "");
                                                }
                                            } else {
                                                vThumbs.innerHTML = '<span style="font-size:12px; color:#94a3b8;">Chưa có ảnh chi tiết nào</span>';
                                            }
                                        }).catch(err => console.log("Không tải được ảnh chi tiết:", err));
                                }
                            }

                            if (viewProductModal) viewProductModal.classList.add("show");
                        });
                    });


                    // ================================
                    // NÚT DANH MỤC
                    // ================================

                    function updateSubCategoryFilterOptions(catName) {
                        if (!subCategoryFilter) return;
                        const opts = subCategoryFilter.querySelectorAll("option");
                        opts.forEach(function (opt) {
                            if (!opt.value || opt.value === "all") {
                                opt.style.display = "";
                                return;
                            }
                            const parent = opt.getAttribute("data-parent");
                            if (catName === "all" || normalize(parent) === normalize(catName)) {
                                opt.style.display = "";
                            } else {
                                opt.style.display = "none";
                            }
                        });
                        subCategoryFilter.value = "all";
                    }

                    buttons.forEach(function (button) {
                        button.addEventListener("click", function (event) {

                            event.preventDefault();

                            buttons.forEach(function (btn) {
                                btn.classList.remove("active");
                            });

                            this.classList.add("active");

                            currentCategory = this.getAttribute("data-filter");
                            updateSubCategoryFilterOptions(currentCategory);
                            currentPage = 1;
                            renderProducts();
                        });
                    });

                    if (subCategoryFilter) {
                        subCategoryFilter.addEventListener("change", function () {
                            currentPage = 1;
                            renderProducts();
                        });
                    }


                    // ================================
                    // TRẠNG THÁI
                    // ================================

                    if (statusFilter) {
                        statusFilter.addEventListener("change", function () {
                            currentPage = 1;
                            renderProducts();
                        });
                    }


                    // ================================
                    // TÌM KIẾM
                    // ================================

                    if (searchInput) {
                        searchInput.addEventListener("input", function () {
                            currentPage = 1;
                            renderProducts();
                        });
                    }


                    // ================================
                    // PHÂN TRANG: NÚT TRƯỚC / SAU
                    // ================================

                    if (prevPageBtn) {
                        prevPageBtn.addEventListener("click", function () {
                            if (currentPage > 1) {
                                currentPage--;
                                renderProducts();
                            }
                        });
                    }

                    if (nextPageBtn) {
                        nextPageBtn.addEventListener("click", function () {
                            currentPage++;
                            renderProducts();
                        });
                    }


                    // ================================
                    // RESET FORM ẢNH VỀ TRẠNG THÁI BAN ĐẦU
                    // ================================

                    const mainColorName = document.getElementById("mainColorName");
                    const mainColorPicker = document.getElementById("mainColorPicker");
                    const mainColorCode = document.getElementById("mainColorCode");
                    const mainColorPresets = document.getElementById("mainColorPresets");
                    const btnSelectMultiFiles = document.getElementById("btnSelectMultiFiles");
                    const multiFilesInput = document.getElementById("multiFilesInput");
                    const btnAddDetailImage = document.getElementById("btnAddDetailImage");
                    const formDetailImagesContainer = document.getElementById("formDetailImagesContainer");
                    const emptyDetailHint = document.getElementById("emptyDetailHint");
                    const btnClearAllDetail = document.getElementById("btnClearAllDetail");
                    const detailImagesCountBadge = document.getElementById("detailImagesCountBadge");

                    let detailRowIndex = 0;
                    let activeDetailFilterTab = "all";

                    function getOrCreateColorGroup(colorName, colorCode) {
                        if (!formDetailImagesContainer) return null;
                        let name = (colorName || "").trim();
                        if (!name) name = "Mặc định";
                        const key = name.toLowerCase();

                        // Tìm xem nhóm màu này đã tồn tại trong container chưa
                        let group = formDetailImagesContainer.querySelector('.detail-color-group[data-color-key="' + key + '"]');
                        if (group) {
                            return {
                                groupEl: group,
                                gridEl: group.querySelector(".color-group-grid"),
                                emptyHint: group.querySelector(".color-group-empty-hint")
                            };
                        }

                        // Xác định mã màu hex
                        let code = colorCode || "";
                        if (!code) {
                            const found = PRESET_COLORS.find(function (c) { return c.name.toLowerCase() === key; });
                            code = found ? found.code : "#111827";
                        }

                        // Tạo khối nhóm màu mới
                        group = document.createElement("div");
                        group.className = "detail-color-group";
                        group.setAttribute("data-color-key", key);
                        group.setAttribute("data-color-name", name);
                        group.setAttribute("data-color-code", code);

                        group.innerHTML =
                            '<div class="color-group-header">' +
                            '  <div class="color-group-header-left">' +
                            '    <span class="color-group-swatch" style="background-color:' + code + ';"></span>' +
                            '    <span class="color-group-title">Màu: <strong>' + name + '</strong></span>' +
                            '    <span class="color-group-count-badge">0 ảnh</span>' +
                            '  </div>' +
                            '  <div class="color-group-header-right">' +
                            '    <input type="file" multiple accept="image/png, image/jpeg, image/jpg, image/webp" class="group-multi-file-input" style="display:none;">' +
                            '    <button type="button" class="btn-add-to-color-group" title="Tải thêm ảnh cho riêng màu ' + name + '">' +
                            '      <i class="bi bi-plus-circle-fill"></i> Thêm ảnh vào màu ' + name +
                            '    </button>' +
                            '  </div>' +
                            '</div>' +
                            '<div class="color-group-empty-hint">' +
                            '  <i class="bi bi-images" style="font-size:22px; display:block; margin-bottom:4px; opacity:0.6;"></i>' +
                            '  Chưa có ảnh nào cho màu <strong>' + name + '</strong>. Bấm <strong>"+ Thêm ảnh vào màu ' + name + '"</strong> để tải ảnh cho màu này.' +
                            '</div>' +
                            '<div class="color-group-grid"></div>';

                        formDetailImagesContainer.appendChild(group);

                        const fileInput = group.querySelector(".group-multi-file-input");
                        const btnAdd = group.querySelector(".btn-add-to-color-group");
                        const gridEl = group.querySelector(".color-group-grid");
                        const emptyHint = group.querySelector(".color-group-empty-hint");

                        if (btnAdd && fileInput) {
                            btnAdd.addEventListener("click", function () {
                                fileInput.click();
                            });
                            fileInput.addEventListener("change", function () {
                                const files = this.files;
                                if (!files || files.length === 0) return;
                                for (let i = 0; i < files.length; i++) {
                                    addDetailImageRow(files[i], null, name, code);
                                }
                                this.value = "";
                            });
                        }

                        return {
                            groupEl: group,
                            gridEl: gridEl,
                            emptyHint: emptyHint
                        };
                    }

                    function updateDetailImagesCount() {
                        if (!formDetailImagesContainer) return;
                        const allGroups = formDetailImagesContainer.querySelectorAll(".detail-color-group");
                        const allCards = formDetailImagesContainer.querySelectorAll(".detail-img-row");
                        const totalCount = allCards.length;

                        if (detailImagesCountBadge) {
                            detailImagesCountBadge.textContent = totalCount + " ảnh";
                            detailImagesCountBadge.style.display = totalCount > 0 ? "inline-flex" : "none";
                        }
                        if (btnClearAllDetail) {
                            const draftCards = formDetailImagesContainer.querySelectorAll(".detail-img-row:not(.existing-img-row)");
                            btnClearAllDetail.style.display = draftCards.length > 1 ? "inline-flex" : "none";
                        }
                        if (emptyDetailHint) {
                            emptyDetailHint.style.display = allGroups.length === 0 ? "flex" : "none";
                        }

                        // Cập nhật số lượng ảnh trên từng nhóm màu và ẩn/hiện gợi ý rỗng
                        allGroups.forEach(function (group) {
                            const cards = group.querySelectorAll(".detail-img-row");
                            const badge = group.querySelector(".color-group-count-badge");
                            if (badge) badge.textContent = cards.length + " ảnh";
                            const empty = group.querySelector(".color-group-empty-hint");
                            if (empty) empty.style.display = cards.length === 0 ? "block" : "none";
                        });

                        // Đánh lại số thứ tự #1, #2, #3 trên các ô ảnh mới thêm
                        let draftIdx = 1;
                        allCards.forEach(function (card) {
                            const badge = card.querySelector(".detail-order-badge");
                            if (badge && !card.classList.contains("existing-img-row")) {
                                badge.textContent = "#" + (draftIdx++);
                            }
                        });

                        // Cập nhật thanh Tabs bộ lọc theo màu phía trên
                        const detailFilterBar = document.getElementById("detailImagesColorFilterBar");
                        if (detailFilterBar) {
                            if (allGroups.length > 0) {
                                detailFilterBar.innerHTML = "";
                                detailFilterBar.style.display = "flex";

                                // Tab "Tất cả"
                                const allBtn = document.createElement("button");
                                allBtn.type = "button";
                                allBtn.className = "detail-color-filter-btn" + (activeDetailFilterTab === "all" ? " active" : "");
                                allBtn.innerHTML = '<i class="bi bi-grid-fill"></i> Tất cả (' + totalCount + ')';
                                allBtn.onclick = function () {
                                    activeDetailFilterTab = "all";
                                    detailFilterBar.querySelectorAll(".detail-color-filter-btn").forEach(function (b) { b.classList.remove("active"); });
                                    allBtn.classList.add("active");
                                    allGroups.forEach(function (g) { g.style.display = ""; });
                                };
                                detailFilterBar.appendChild(allBtn);

                                // Tab từng màu cụ thể
                                allGroups.forEach(function (group) {
                                    const cKey = group.getAttribute("data-color-key");
                                    const cName = group.getAttribute("data-color-name");
                                    const cCode = group.getAttribute("data-color-code") || "#111827";
                                    const cCount = group.querySelectorAll(".detail-img-row").length;

                                    const colBtn = document.createElement("button");
                                    colBtn.type = "button";
                                    colBtn.className = "detail-color-filter-btn" + (activeDetailFilterTab === cKey ? " active" : "");
                                    colBtn.innerHTML = '<span class="filter-dot" style="background-color:' + cCode + ';"></span> ' + cName + ' (' + cCount + ')';
                                    colBtn.onclick = function () {
                                        activeDetailFilterTab = cKey;
                                        detailFilterBar.querySelectorAll(".detail-color-filter-btn").forEach(function (b) { b.classList.remove("active"); });
                                        colBtn.classList.add("active");
                                        allGroups.forEach(function (g) {
                                            g.style.display = (g.getAttribute("data-color-key") === cKey) ? "" : "none";
                                        });
                                    };
                                    detailFilterBar.appendChild(colBtn);
                                });

                                // Nút: + Thêm nhóm màu mới
                                const addGroupBtn = document.createElement("button");
                                addGroupBtn.type = "button";
                                addGroupBtn.className = "btn-add-new-color-group";
                                addGroupBtn.innerHTML = '<i class="bi bi-plus-lg"></i> Thêm nhóm màu mới';
                                addGroupBtn.onclick = function () {
                                    const newCol = prompt("Nhập tên màu mới (Ví dụ: Đen, Trắng, Vàng, Xám, Be, Xanh Navy, Đỏ, Hồng...):");
                                    if (newCol && newCol.trim()) {
                                        const cleanName = newCol.trim();
                                        const groupInfo = getOrCreateColorGroup(cleanName);
                                        if (groupInfo) {
                                            activeDetailFilterTab = cleanName.toLowerCase();
                                            updateDetailImagesCount();
                                            allGroups.forEach(function (g) {
                                                g.style.display = (g.getAttribute("data-color-key") === activeDetailFilterTab) ? "" : "none";
                                            });
                                            // Đồng bộ luôn sang danh sách tồn kho nếu chưa có
                                            if (colorVariantContainer) {
                                                let foundVariant = false;
                                                colorVariantContainer.querySelectorAll(".color-variant-row input[name='colorVariantName']").forEach(function (inp) {
                                                    if (inp.value.trim().toLowerCase() === cleanName.toLowerCase()) foundVariant = true;
                                                });
                                                if (!foundVariant) {
                                                    const foundPreset = PRESET_COLORS.find(function (c) { return c.name.toLowerCase() === cleanName.toLowerCase(); });
                                                    addColorVariantRow(cleanName, foundPreset ? foundPreset.code : "#111827", 0);
                                                }
                                            }
                                        }
                                    }
                                };
                                detailFilterBar.appendChild(addGroupBtn);

                                // Áp dụng bộ lọc hiện tại
                                if (activeDetailFilterTab !== "all") {
                                    let hasActive = false;
                                    allGroups.forEach(function (g) {
                                        if (g.getAttribute("data-color-key") === activeDetailFilterTab) {
                                            g.style.display = "";
                                            hasActive = true;
                                        } else {
                                            g.style.display = "none";
                                        }
                                    });
                                    if (!hasActive) {
                                        activeDetailFilterTab = "all";
                                        allGroups.forEach(function (g) { g.style.display = ""; });
                                    }
                                } else {
                                    allGroups.forEach(function (g) { g.style.display = ""; });
                                }
                            } else {
                                detailFilterBar.style.display = "none";
                            }
                        }
                    }

                    function resetDetailImages() {
                        if (formDetailImagesContainer) formDetailImagesContainer.innerHTML = "";
                        detailRowIndex = 0;
                        activeDetailFilterTab = "all";
                        updateDetailImagesCount();
                    }

                    function resetImagePreview() {
                        if (imageInput) imageInput.value = "";
                        if (imagePreviewImg) {
                            imagePreviewImg.src = "";
                            imagePreviewImg.style.display = "none";
                        }
                        if (imagePreviewIcon) imagePreviewIcon.style.display = "";
                        if (imageFileName) imageFileName.textContent = "Chưa chọn file nào";
                        if (oldImageField) oldImageField.value = "";
                        if (mainColorName) mainColorName.value = "";
                        if (mainColorPicker) mainColorPicker.value = "#111827";
                        if (mainColorCode) mainColorCode.value = "#111827";
                        if (mainColorPresets) {
                            mainColorPresets.querySelectorAll(".preset-pill").forEach(function (p) { p.classList.remove("active"); });
                        }
                        resetDetailImages();
                    }


                    // ==========================================
                    // HỆ THỐNG MÀU SẮC & TỰ ĐỘNG NHẬN DIỆN MÀU ÁO
                    // ==========================================

                    const PRESET_COLORS = [
                        { name: "Be", code: "#fef3c7", rgb: [254, 243, 199], keys: ["sas", "sand", "be", "beige", "kem", "cream"] },
                        { name: "Đen", code: "#111827", rgb: [17, 24, 39], keys: ["blk", "black", "den", "nero"] },
                        { name: "Trắng", code: "#f8fafc", rgb: [248, 250, 252], keys: ["wht", "white", "trang", "bianco"] },
                        { name: "Xám", code: "#6b7280", rgb: [107, 114, 128], keys: ["gry", "gray", "grey", "xam", "dgr", "lgr"] },
                        { name: "Đỏ", code: "#ef4444", rgb: [239, 68, 68], keys: ["red", "do", "crimson"] },
                        { name: "Xanh Navy", code: "#1e3a8a", rgb: [30, 58, 138], keys: ["nvy", "navy", "blu", "blue", "xanh"] },
                        { name: "Xanh rêu", code: "#15803d", rgb: [21, 128, 61], keys: ["grn", "green", "reu", "olive", "khaki"] },
                        { name: "Vàng", code: "#f59e0b", rgb: [245, 158, 11], keys: ["yel", "yellow", "vang"] },
                        { name: "Hồng", code: "#f472b6", rgb: [244, 114, 182], keys: ["pnk", "pink", "hong"] }
                    ];

                    function getShirtMainColor() {
                        const name = mainColorName ? mainColorName.value.trim() : "";
                        const code = mainColorCode ? mainColorCode.value.trim() : (mainColorPicker ? mainColorPicker.value : "#111827");
                        if (name) {
                            return { name: name, code: code || "#111827" };
                        }
                        if (mainColorPresets) {
                            const act = mainColorPresets.querySelector(".preset-pill.active");
                            if (act) {
                                return {
                                    name: act.getAttribute("data-name") || "",
                                    code: act.getAttribute("data-code") || "#111827"
                                };
                            }
                        }
                        return null;
                    }

                    function setShirtMainColor(colorName, colorCode) {
                        if (!colorName) return;
                        if (mainColorName) mainColorName.value = colorName;
                        if (colorCode) {
                            if (mainColorPicker) mainColorPicker.value = colorCode;
                            if (mainColorCode) mainColorCode.value = colorCode;
                        }
                        if (mainColorPresets) {
                            mainColorPresets.querySelectorAll(".preset-pill").forEach(function (pill) {
                                const pName = pill.getAttribute("data-name");
                                if (pName && pName.trim().toLowerCase() === colorName.trim().toLowerCase()) {
                                    pill.classList.add("active");
                                } else {
                                    pill.classList.remove("active");
                                }
                            });
                        }
                    }

                    function detectColorFromFilename(filename) {
                        if (!filename) return null;
                        const fn = filename.toLowerCase();
                        for (let i = 0; i < PRESET_COLORS.length; i++) {
                            const c = PRESET_COLORS[i];
                            for (let j = 0; j < c.keys.length; j++) {
                                if (fn.includes(c.keys[j])) {
                                    return { name: c.name, code: c.code };
                                }
                            }
                        }
                        return null;
                    }

                    function detectDominantColorFromImage(imgElement, callback) {
                        try {
                            if (!imgElement || !imgElement.naturalWidth) return;
                            const canvas = document.createElement("canvas");
                            const ctx = canvas.getContext("2d");
                            const w = 40;
                            const h = 40;
                            canvas.width = w;
                            canvas.height = h;
                            ctx.drawImage(imgElement, 0, 0, w, h);
                            const imgData = ctx.getImageData(0, 0, w, h).data;
                            let rSum = 0, gSum = 0, bSum = 0, count = 0;
                            for (let i = 0; i < imgData.length; i += 4) {
                                const r = imgData[i];
                                const g = imgData[i + 1];
                                const b = imgData[i + 2];
                                const a = imgData[i + 3];
                                if (a < 80) continue;
                                if (r > 240 && g > 240 && b > 240) continue;
                                rSum += r;
                                gSum += g;
                                bSum += b;
                                count++;
                            }
                            if (count === 0) return;
                            const avgR = rSum / count;
                            const avgG = gSum / count;
                            const avgB = bSum / count;

                            let bestColor = PRESET_COLORS[0];
                            let minDiff = Infinity;
                            for (let i = 0; i < PRESET_COLORS.length; i++) {
                                const c = PRESET_COLORS[i];
                                const dr = avgR - c.rgb[0];
                                const dg = avgG - c.rgb[1];
                                const db = avgB - c.rgb[2];
                                const dist = dr * dr + dg * dg + db * db;
                                if (dist < minDiff) {
                                    minDiff = dist;
                                    bestColor = c;
                                }
                            }
                            if (typeof callback === "function") {
                                callback(bestColor);
                            }
                        } catch (err) {
                            console.warn("Canvas color detection error:", err);
                        }
                    }

                    function applyColorToRow(row, colorName, colorCode) {
                        if (!row || !colorName) return;
                        const colName = row.querySelector("input[name^='detailColorName_']");
                        const colCode = row.querySelector("input[name^='detailColorCode_']");
                        const colPicker = row.querySelector("input[id^='detailColorPicker_']");
                        if (colName) colName.value = colorName;
                        if (colorCode) {
                            if (colCode) colCode.value = colorCode;
                            if (colPicker) colPicker.value = colorCode;
                        }
                        row.querySelectorAll(".color-tag-chip").forEach(function (chip) {
                            const val = chip.getAttribute("data-val");
                            if (val && val.trim().toLowerCase() === colorName.trim().toLowerCase()) {
                                chip.classList.add("active");
                            } else {
                                chip.classList.remove("active");
                            }
                        });
                        row.setAttribute("data-row-color", colorName.trim().toLowerCase());
                        updateDetailImagesCount();
                    }

                    function syncShirtColorToAllRows(colorName, colorCode) {
                        if (!colorName || !formDetailImagesContainer) return;
                        const rows = formDetailImagesContainer.querySelectorAll(".detail-img-row:not(.existing-img-row)");
                        rows.forEach(function (row) {
                            applyColorToRow(row, colorName, colorCode);
                        });
                    }

                    // ================================
                    // ĐỒNG BỘ MÀU ẢNH CHÍNH
                    // ================================

                    if (mainColorPicker && mainColorCode) {
                        mainColorPicker.addEventListener("input", function () {
                            mainColorCode.value = this.value;
                        });
                        mainColorCode.addEventListener("input", function () {
                            if (/^#[0-9A-Fa-f]{6}$/.test(this.value)) {
                                mainColorPicker.value = this.value;
                            }
                        });
                    }

                    if (mainColorPresets) {
                        mainColorPresets.querySelectorAll(".preset-pill").forEach(function (pill) {
                            pill.addEventListener("click", function () {
                                mainColorPresets.querySelectorAll(".preset-pill").forEach(function (p) { p.classList.remove("active"); });
                                this.classList.add("active");
                                const name = this.getAttribute("data-name");
                                const hex = this.getAttribute("data-code");
                                if (mainColorName) mainColorName.value = name;
                                if (mainColorPicker) mainColorPicker.value = hex;
                                if (mainColorCode) mainColorCode.value = hex;
                                // Tự động đồng bộ sang tất cả ảnh chi tiết đã thêm
                                syncShirtColorToAllRows(name, hex);
                            });
                        });
                    }

                    if (mainColorName) {
                        mainColorName.addEventListener("change", function () {
                            const val = this.value.trim();
                            if (val) {
                                const hex = mainColorCode ? mainColorCode.value : (mainColorPicker ? mainColorPicker.value : "#111827");
                                syncShirtColorToAllRows(val, hex);
                            }
                        });
                    }

                    // Nút đồng bộ màu áo cho tất cả ảnh
                    const btnSyncColorAll = document.getElementById("btnSyncColorAll");
                    if (btnSyncColorAll) {
                        btnSyncColorAll.addEventListener("click", function () {
                            const shirtColor = getShirtMainColor();
                            if (!shirtColor || !shirtColor.name) {
                                alert("Vui lòng chọn hoặc nhập màu áo chính ở phần Ảnh đại diện trước khi đồng bộ!");
                                if (mainColorName) mainColorName.focus();
                                return;
                            }
                            syncShirtColorToAllRows(shirtColor.name, shirtColor.code);
                            const origHTML = btnSyncColorAll.innerHTML;
                            btnSyncColorAll.innerHTML = '<i class="bi bi-check-lg"></i> Đã đồng bộ màu: ' + shirtColor.name;
                            btnSyncColorAll.style.background = "#15803d";
                            btnSyncColorAll.style.color = "#ffffff";
                            setTimeout(function () {
                                btnSyncColorAll.innerHTML = origHTML;
                                btnSyncColorAll.style.background = "";
                                btnSyncColorAll.style.color = "";
                            }, 1600);
                        });
                    }


                    // ==========================================
                    // THÊM DÒNG ẢNH CHI TIẾT THEO MÀU & GÓC CHỤP
                    // ==========================================

                    function addDetailImageRow(initialFile, defaultAngleName, targetColorName, targetColorCode) {
                        if (!formDetailImagesContainer) return;
                        if (emptyDetailHint) emptyDetailHint.style.display = "none";

                        // Xác định màu sắc cho ảnh này
                        let rowColorName = targetColorName || "";
                        let rowColorCode = targetColorCode || "";

                        if (!rowColorName && initialFile) {
                            const detected = detectColorFromFilename(initialFile.name);
                            if (detected) {
                                rowColorName = detected.name;
                                rowColorCode = detected.code;
                            }
                        }

                        // Nếu chưa có: kiểm tra tab đang lọc hiện tại
                        if (!rowColorName && activeDetailFilterTab && activeDetailFilterTab !== "all") {
                            const activeGroup = formDetailImagesContainer.querySelector('.detail-color-group[data-color-key="' + activeDetailFilterTab + '"]');
                            if (activeGroup) {
                                rowColorName = activeGroup.getAttribute("data-color-name");
                                rowColorCode = activeGroup.getAttribute("data-color-code");
                            }
                        }

                        // Nếu chưa có: lấy màu chính của sản phẩm
                        if (!rowColorName) {
                            const shirtColor = getShirtMainColor();
                            if (shirtColor && shirtColor.name) {
                                rowColorName = shirtColor.name;
                                rowColorCode = shirtColor.code;
                            }
                        }

                        // Nếu vẫn chưa có: lấy nhóm màu đầu tiên có sẵn
                        if (!rowColorName) {
                            const firstGroup = formDetailImagesContainer.querySelector(".detail-color-group");
                            if (firstGroup) {
                                rowColorName = firstGroup.getAttribute("data-color-name");
                                rowColorCode = firstGroup.getAttribute("data-color-code");
                            }
                        }

                        if (!rowColorName) rowColorName = "Mặc định";
                        if (!rowColorCode) rowColorCode = "#111827";

                        const groupInfo = getOrCreateColorGroup(rowColorName, rowColorCode);
                        if (!groupInfo) return;

                        const idx = detailRowIndex++;
                        const card = document.createElement("div");
                        card.className = "group-img-card detail-img-row";
                        card.id = "detailRow_" + idx;
                        card.setAttribute("data-row-color", rowColorName.trim().toLowerCase());

                        card.innerHTML =
                            '<input type="file" name="detailImage_' + idx + '" id="detailFile_' + idx + '" accept="image/png, image/jpeg, image/jpg, image/webp" style="display:none;">' +
                            '<input type="hidden" name="detailColorName_' + idx + '" id="detailColorName_' + idx + '" value="' + rowColorName + '">' +
                            '<input type="hidden" name="detailColorCode_' + idx + '" id="detailColorCode_' + idx + '" value="' + rowColorCode + '">' +
                            '<div class="card-thumb-wrap" id="detailThumb_' + idx + '" title="Nhấp để chọn hoặc đổi ảnh">' +
                            '  <span class="card-badge-pill draft-num detail-order-badge">#' + (idx + 1) + '</span>' +
                            '  <img id="detailPreview_' + idx + '" src="" style="display:none;" alt="Góc chụp">' +
                            '  <i class="bi bi-camera" id="detailIcon_' + idx + '" style="font-size:26px; color:#9333ea;"></i>' +
                            '  <div class="thumb-change-overlay"><i class="bi bi-arrow-repeat"></i> Đổi ảnh</div>' +
                            '</div>' +
                            '<div class="card-info-wrap">' +
                            '  <span class="card-filename-text" id="detailFileName_' + idx + '"><i class="bi bi-file-earmark-image"></i> Chưa chọn file</span>' +
                            '  <select class="card-angle-select" id="detailAngleSelect_' + idx + '" title="Góc chụp">' +
                            '    <option value="">Góc chụp...</option>' +
                            '    <option value="Mặt trước">Mặt trước</option>' +
                            '    <option value="Mặt sau">Mặt sau</option>' +
                            '    <option value="Cận chất vải">Cận vải</option>' +
                            '    <option value="Bo cổ & Tay">Bo cổ/Tay</option>' +
                            '    <option value="Chi tiết thêu/Logo">Logo</option>' +
                            '    <option value="Tag mác áo">Tag mác</option>' +
                            '    <option value="Khóa kéo / Dây rút">Khóa kéo</option>' +
                            '  </select>' +
                            '  <div class="card-actions-wrap">' +
                            '    <button type="button" class="btn-card-action btn-set-cover btn-set-cover-quick" id="btnSetCover_' + idx + '" title="Đặt ảnh này làm ảnh bìa chính">' +
                            '      <i class="bi bi-star"></i> Đặt bìa' +
                            '    </button>' +
                            '    <button type="button" class="btn-card-action btn-del btn-remove-detail-card" title="Xóa ảnh này">' +
                            '      <i class="bi bi-trash"></i>' +
                            '    </button>' +
                            '  </div>' +
                            '</div>';

                        groupInfo.gridEl.appendChild(card);
                        if (groupInfo.emptyHint) groupInfo.emptyHint.style.display = "none";
                        updateDetailImagesCount();

                        const thumb = card.querySelector("#detailThumb_" + idx);
                        const fileIn = card.querySelector("#detailFile_" + idx);
                        const prevImg = card.querySelector("#detailPreview_" + idx);
                        const icon = card.querySelector("#detailIcon_" + idx);
                        const fileNameSpan = card.querySelector("#detailFileName_" + idx);
                        const angleSelect = card.querySelector("#detailAngleSelect_" + idx);
                        const btnDel = card.querySelector(".btn-remove-detail-card");
                        const btnSetCover = card.querySelector("#btnSetCover_" + idx);

                        if (defaultAngleName && angleSelect) {
                            angleSelect.value = defaultAngleName;
                        }

                        function displayFile(file) {
                            if (!file) return;
                            const reader = new FileReader();
                            reader.onload = function (e) {
                                if (prevImg) {
                                    prevImg.src = e.target.result;
                                    prevImg.style.display = "block";
                                }
                                if (icon) icon.style.display = "none";
                            };
                            reader.readAsDataURL(file);

                            if (fileNameSpan) {
                                fileNameSpan.textContent = file.name;
                                fileNameSpan.title = file.name;
                            }

                            // Tự động nhận diện góc chụp từ tên file nếu chưa chọn
                            if (angleSelect && !angleSelect.value) {
                                const fn = file.name.toLowerCase();
                                if (fn.includes("mat-sau") || fn.includes("matsau") || fn.includes("back")) angleSelect.value = "Mặt sau";
                                else if (fn.includes("mat-truoc") || fn.includes("mattruoc") || fn.includes("front")) angleSelect.value = "Mặt trước";
                                else if (fn.includes("vai") || fn.includes("fabric") || fn.includes("can-canh") || fn.includes("canvai")) angleSelect.value = "Cận chất vải";
                                else if (fn.includes("bo-co") || fn.includes("boco") || fn.includes("cuff") || fn.includes("collar")) angleSelect.value = "Bo cổ & Tay";
                                else if (fn.includes("logo") || fn.includes("theu")) angleSelect.value = "Chi tiết thêu/Logo";
                                else if (fn.includes("tag") || fn.includes("mac") || fn.includes("care")) angleSelect.value = "Tag mác áo";
                                else if (fn.includes("khoa") || fn.includes("zip")) angleSelect.value = "Khóa kéo / Dây rút";
                            }
                        }

                        if (thumb && fileIn) {
                            thumb.addEventListener("click", function () {
                                fileIn.click();
                            });
                            fileIn.addEventListener("change", function () {
                                const f = this.files && this.files[0];
                                if (f) displayFile(f);
                            });
                        }

                        if (initialFile) {
                            try {
                                const dt = new DataTransfer();
                                dt.items.add(initialFile);
                                fileIn.files = dt.files;
                            } catch (e) {
                                console.warn("DataTransfer not supported:", e);
                            }
                            displayFile(initialFile);
                        } else {
                            try {
                                if (fileIn) fileIn.click();
                            } catch (err) {
                                console.warn("Auto click file input:", err);
                            }
                        }

                        if (btnSetCover) {
                            btnSetCover.addEventListener("click", function () {
                                if (fileIn && fileIn.files && fileIn.files[0]) {
                                    try {
                                        const dt = new DataTransfer();
                                        dt.items.add(fileIn.files[0]);
                                        if (imageInput) imageInput.files = dt.files;
                                    } catch (ex) { }
                                    if (imagePreviewImg && prevImg) {
                                        imagePreviewImg.src = prevImg.src;
                                        imagePreviewImg.style.display = "block";
                                    }
                                    if (imagePreviewIcon) imagePreviewIcon.style.display = "none";
                                    if (imageFileName) imageFileName.textContent = fileIn.files[0].name + " (Đặt từ ảnh chi tiết)";

                                    if (rowColorName) {
                                        setShirtMainColor(rowColorName, rowColorCode);
                                    }

                                    if (formDetailImagesContainer) {
                                        formDetailImagesContainer.querySelectorAll(".btn-set-cover-quick").forEach(function (b) {
                                            b.classList.remove("is-active-cover");
                                            b.innerHTML = '<i class="bi bi-star"></i> Đặt bìa';
                                        });
                                    }
                                    btnSetCover.classList.add("is-active-cover");
                                    btnSetCover.innerHTML = '<i class="bi bi-check2"></i> Đang là bìa';
                                } else {
                                    alert("Vui lòng chọn file ảnh trước khi đặt làm ảnh bìa!");
                                }
                            });
                        }

                        if (btnDel) {
                            btnDel.addEventListener("click", function () {
                                card.remove();
                                updateDetailImagesCount();
                            });
                        }
                    }

                    // Kéo thả & Chọn nhiều ảnh
                    const detailDropzone = document.getElementById("detailDropzone");
                    if (detailDropzone) {
                        detailDropzone.addEventListener("click", function () {
                            if (multiFilesInput) multiFilesInput.click();
                        });
                        detailDropzone.addEventListener("dragover", function (e) {
                            e.preventDefault();
                            detailDropzone.classList.add("dragover");
                        });
                        detailDropzone.addEventListener("dragleave", function (e) {
                            e.preventDefault();
                            detailDropzone.classList.remove("dragover");
                        });
                        detailDropzone.addEventListener("drop", function (e) {
                            e.preventDefault();
                            detailDropzone.classList.remove("dragover");
                            const files = e.dataTransfer && e.dataTransfer.files;
                            if (files && files.length > 0) {
                                for (let i = 0; i < files.length; i++) {
                                    addDetailImageRow(files[i]);
                                }
                            }
                        });
                    }

                    if (btnSelectMultiFiles && multiFilesInput) {
                        btnSelectMultiFiles.addEventListener("click", function () {
                            multiFilesInput.click();
                        });
                        multiFilesInput.addEventListener("change", function () {
                            const files = this.files;
                            if (!files || files.length === 0) return;
                            for (let i = 0; i < files.length; i++) {
                                addDetailImageRow(files[i]);
                            }
                            multiFilesInput.value = "";
                        });
                    }

                    if (btnAddDetailImage) {
                        btnAddDetailImage.addEventListener("click", function () {
                            addDetailImageRow(null);
                        });
                    }

                    // Gắn sự kiện thanh gợi ý góc chụp nhanh phía trên dropzone
                    document.querySelectorAll(".quick-angle-suggestions-bar .angle-chip").forEach(function (chip) {
                        chip.addEventListener("click", function () {
                            const angle = this.getAttribute("data-angle");
                            // Tìm xem có ô nào đang rỗng tên góc chụp không
                            const inputs = formDetailImagesContainer ? formDetailImagesContainer.querySelectorAll("input[name^='detailColorName_']") : [];
                            let filled = false;
                            for (let i = 0; i < inputs.length; i++) {
                                if (!inputs[i].value.trim()) {
                                    inputs[i].value = angle;
                                    inputs[i].focus();
                                    filled = true;
                                    break;
                                }
                            }
                            if (!filled) {
                                addDetailImageRow(null, angle);
                            }
                        });
                    });

                    // Nút xóa tất cả ảnh chi tiết vừa chọn (chưa lưu)
                    if (btnClearAllDetail) {
                        btnClearAllDetail.addEventListener("click", function () {
                            if (!confirm("Bạn có chắc chắn muốn xóa tất cả các ảnh chi tiết vừa chọn chưa?")) return;
                            if (formDetailImagesContainer) {
                                const draftRows = formDetailImagesContainer.querySelectorAll(".detail-img-row:not(.existing-img-row)");
                                draftRows.forEach(function (r) { r.remove(); });
                                updateDetailImagesCount();
                            }
                        });
                    }

                    // Tải các ảnh chi tiết đã lưu khi Sửa sản phẩm
                    function loadExistingImagesForForm(productId) {
                        if (!productId) return;
                        fetch(contextPath + "/admin/product-images?productId=" + productId)
                            .then(function (res) { return res.json(); })
                            .then(function (data) {
                                if (Array.isArray(data) && data.length > 0) {
                                    // Đồng bộ lại màu của ảnh bìa chính vào ô màu ảnh chính (nếu có)
                                    const primaryImg = data.find(function (item) { return item.isPrimary; });
                                    if (primaryImg && primaryImg.colorName) {
                                        if (mainColorName) mainColorName.value = primaryImg.colorName;
                                        if (primaryImg.colorCode) {
                                            if (mainColorPicker) mainColorPicker.value = primaryImg.colorCode;
                                            if (mainColorCode) mainColorCode.value = primaryImg.colorCode;
                                        }
                                        if (mainColorPresets) {
                                            mainColorPresets.querySelectorAll(".preset-pill").forEach(function (p) {
                                                if (p.getAttribute("data-name") && p.getAttribute("data-name").trim().toLowerCase() === primaryImg.colorName.trim().toLowerCase()) {
                                                    p.classList.add("active");
                                                } else {
                                                    p.classList.remove("active");
                                                }
                                            });
                                        }
                                    }

                                    // Gom nhóm các ảnh có cùng màu sắc lại với nhau (Ảnh bìa chính lên đầu, sau đó theo màu)
                                    data.sort(function (a, b) {
                                        if (a.isPrimary) return -1;
                                        if (b.isPrimary) return 1;
                                        const cA = (a.colorName || "").trim().toLowerCase();
                                        const cB = (b.colorName || "").trim().toLowerCase();
                                        if (cA !== cB) return cA.localeCompare(cB);
                                        return (a.sortOrder || 0) - (b.sortOrder || 0);
                                    });

                                    if (formDetailImagesContainer) formDetailImagesContainer.innerHTML = "";
                                    activeDetailFilterTab = "all";
                                    data.forEach(function (img) {
                                        addExistingImageRow(img);
                                    });
                                    updateDetailImagesCount();
                                }
                            })
                            .catch(function (err) {
                                console.warn("Lỗi tải ảnh chi tiết đã lưu:", err);
                            });
                    }

                    function addExistingImageRow(img) {
                        if (!formDetailImagesContainer) return;
                        if (emptyDetailHint) emptyDetailHint.style.display = "none";

                        const colorName = img.colorName || "Mặc định";
                        const colorCode = img.colorCode || "#111827";
                        const groupInfo = getOrCreateColorGroup(colorName, colorCode);
                        if (!groupInfo) return;

                        const card = document.createElement("div");
                        card.className = "group-img-card detail-img-row existing-img-row" + (img.isPrimary ? " is-primary-card" : "");
                        card.id = "existingImgRow_" + img.id;
                        card.setAttribute("data-row-color", colorName.trim().toLowerCase());

                        card.innerHTML =
                            '<div class="card-thumb-wrap">' +
                            '  <img src="' + contextPath + '/images/' + img.imageUrl + '" alt="' + colorName + '">' +
                            (img.isPrimary ? '  <span class="card-badge-pill primary"><i class="bi bi-star-fill"></i> Ảnh bìa</span>' : '') +
                            '  <span class="card-badge-pill saved"><i class="bi bi-check-circle-fill"></i> Đã lưu</span>' +
                            '</div>' +
                            '<div class="card-info-wrap">' +
                            '  <span class="card-filename-text" title="' + img.imageUrl + '"><i class="bi bi-file-earmark-image"></i> ' + img.imageUrl + '</span>' +
                            '  <div class="card-actions-wrap">' +
                            (!img.isPrimary ?
                                '    <button type="button" class="btn-card-action btn-set-cover btn-set-primary-existing" data-img-id="' + img.id + '" data-prod-id="' + img.productId + '" title="Đặt làm ảnh bìa chính">' +
                                '      <i class="bi bi-star"></i> Đặt bìa' +
                                '    </button>' : '') +
                            '    <button type="button" class="btn-card-action btn-del btn-remove-existing-img" data-img-id="' + img.id + '" title="Xóa ảnh này khỏi sản phẩm">' +
                            '      <i class="bi bi-trash"></i>' +
                            '    </button>' +
                            '  </div>' +
                            '</div>';

                        groupInfo.gridEl.appendChild(card);
                        if (groupInfo.emptyHint) groupInfo.emptyHint.style.display = "none";
                        updateDetailImagesCount();

                        const btnDel = card.querySelector(".btn-remove-existing-img");
                        if (btnDel) {
                            btnDel.addEventListener("click", function () {
                                if (!confirm("Bạn có chắc chắn muốn xóa ảnh đã lưu này khỏi sản phẩm?")) return;
                                const fd = new FormData();
                                fd.append("action", "delete");
                                fd.append("imageId", img.id);
                                fetch(contextPath + "/admin/product-images", { method: "POST", body: fd })
                                    .then(function (res) { return res.json(); })
                                    .then(function (res) {
                                        if (res.success) {
                                            card.remove();
                                            updateDetailImagesCount();
                                        } else {
                                            alert(res.message || "Xóa ảnh thất bại!");
                                        }
                                    });
                            });
                        }

                        const btnPrimary = card.querySelector(".btn-set-primary-existing");
                        if (btnPrimary) {
                            btnPrimary.addEventListener("click", function () {
                                const fd = new FormData();
                                fd.append("action", "setprimary");
                                fd.append("imageId", img.id);
                                fd.append("productId", img.productId);
                                fetch(contextPath + "/admin/product-images", { method: "POST", body: fd })
                                    .then(function (res) { return res.json(); })
                                    .then(function (res) {
                                        if (res.success) {
                                            if (imagePreviewImg) {
                                                imagePreviewImg.src = contextPath + "/images/" + img.imageUrl;
                                                imagePreviewImg.style.display = "block";
                                            }
                                            if (imagePreviewIcon) imagePreviewIcon.style.display = "none";
                                            if (oldImageField) oldImageField.value = img.imageUrl;
                                            if (imageFileName) imageFileName.textContent = img.imageUrl;
                                            if (formDetailImagesContainer) formDetailImagesContainer.innerHTML = "";
                                            loadExistingImagesForForm(img.productId);
                                        } else {
                                            alert(res.message || "Không thể đặt làm ảnh chính!");
                                        }
                                    });
                            });
                        }
                    }


                    // ================================
                    // XEM TRƯỚC ẢNH KHI CHỌN FILE MỚI TỪ MÁY
                    // ================================

                    if (imageInput) {
                        imageInput.addEventListener("change", function () {

                            const file = this.files && this.files[0];

                            if (!file) {
                                return;
                            }

                            if (imageFileName) imageFileName.textContent = file.name;

                            // Tự động nhận diện màu áo chính từ file ảnh bìa nếu chưa nhập
                            if (!mainColorName || !mainColorName.value.trim()) {
                                const detected = detectColorFromFilename(file.name);
                                if (detected) {
                                    setShirtMainColor(detected.name, detected.code);
                                    syncShirtColorToAllRows(detected.name, detected.code);
                                }
                            }

                            const reader = new FileReader();

                            reader.onload = function (e) {
                                if (imagePreviewImg) {
                                    imagePreviewImg.src = e.target.result;
                                    imagePreviewImg.style.display = "block";
                                }
                                if (imagePreviewIcon) imagePreviewIcon.style.display = "none";

                                // Nhận diện màu sắc qua Canvas cho ảnh bìa nếu vẫn chưa có màu
                                if (!mainColorName || !mainColorName.value.trim()) {
                                    setTimeout(function () {
                                        detectDominantColorFromImage(imagePreviewImg, function (detected) {
                                            if (detected && (!mainColorName || !mainColorName.value.trim())) {
                                                setShirtMainColor(detected.name, detected.code);
                                                syncShirtColorToAllRows(detected.name, detected.code);
                                            }
                                        });
                                    }, 80);
                                }
                            };

                            reader.readAsDataURL(file);
                        });
                    }


                    // ==========================================
                    // QUẢN LÝ PHÂN LOẠI MÀU SẮC & SỐ LƯỢNG TỒN KHO THEO MÀU
                    // ==========================================
                    const colorVariantContainer = document.getElementById("colorVariantContainer");
                    const btnAddColorVariant = document.getElementById("btnAddColorVariant");
                    const btnSyncColorsFromImages = document.getElementById("btnSyncColorsFromImages");

                    function addColorVariantRow(cName, cCode, cQty) {
                        if (!colorVariantContainer) return;
                        const row = document.createElement("div");
                        row.className = "color-variant-row";
                        row.style.cssText = "display:grid; grid-template-columns: 42px 1fr 140px 38px; gap:8px; align-items:center; background:#fff; padding:8px 12px; border:1px solid #e2e8f0; border-radius:8px;";

                        const valName = cName || "";
                        const valCode = cCode || "#111827";
                        const valQty = (cQty !== undefined && cQty !== null) ? cQty : 0;

                        row.innerHTML =
                            '<div style="position:relative;">' +
                            '  <input type="color" value="' + valCode + '" class="color-picker-input variant-color-picker" style="width:36px; height:36px; border:1px solid #cbd5e1; border-radius:6px; cursor:pointer;" title="Chọn mã màu">' +
                            '  <input type="hidden" name="colorVariantCode" value="' + valCode + '">' +
                            '</div>' +
                            '<div>' +
                            '  <input type="text" name="colorVariantName" value="' + valName + '" placeholder="Tên màu (Đen, Be, Hồng, Trắng...)" required class="form-control-custom" style="width:100%; height:36px; padding:0 10px; border:1px solid #cbd5e1; border-radius:6px; font-size:13px;">' +
                            '</div>' +
                            '<div style="display:flex; align-items:center; gap:6px;">' +
                            '  <span style="font-size:12px; color:#64748b; white-space:nowrap;">Tồn kho:</span>' +
                            '  <input type="number" name="colorVariantQty" value="' + valQty + '" min="0" required placeholder="0" class="form-control-custom variant-qty-input" style="width:100%; height:36px; padding:0 8px; border:1px solid #cbd5e1; border-radius:6px; font-weight:700; color:#0f172a; font-size:13px;">' +
                            '</div>' +
                            '<div>' +
                            '  <button type="button" class="btn-remove-color-row" style="background:#fee2e2; color:#ef4444; border:none; width:34px; height:34px; border-radius:6px; cursor:pointer; display:flex; align-items:center; justify-content:center; transition:0.2s;" title="Xóa màu này">' +
                            '    <i class="bi bi-trash"></i>' +
                            '  </button>' +
                            '</div>';

                        colorVariantContainer.appendChild(row);

                        const picker = row.querySelector(".variant-color-picker");
                        const hiddenCode = row.querySelector("input[name='colorVariantCode']");
                        const qtyInput = row.querySelector(".variant-qty-input");
                        const nameInp = row.querySelector("input[name='colorVariantName']");
                        const btnRemove = row.querySelector(".btn-remove-color-row");

                        if (picker && hiddenCode) {
                            picker.addEventListener("input", function () {
                                hiddenCode.value = this.value;
                            });
                        }

                        if (nameInp) {
                            nameInp.addEventListener("change", function () {
                                const n = this.value.trim();
                                if (n) {
                                    getOrCreateColorGroup(n, hiddenCode ? hiddenCode.value : null);
                                    updateDetailImagesCount();
                                }
                            });
                        }

                        if (valName && valName !== "Mặc định") {
                            getOrCreateColorGroup(valName, valCode);
                            updateDetailImagesCount();
                        }

                        if (qtyInput) {
                            qtyInput.addEventListener("input", recalculateTotalStock);
                        }

                        if (btnRemove) {
                            btnRemove.addEventListener("click", function () {
                                row.remove();
                                recalculateTotalStock();
                            });
                        }

                        recalculateTotalStock();
                    }

                    function recalculateTotalStock() {
                        if (!colorVariantContainer) return;
                        const qtyInputs = colorVariantContainer.querySelectorAll(".variant-qty-input");
                        let total = 0;
                        qtyInputs.forEach(function (inp) {
                            const v = parseInt(inp.value, 10);
                            if (!isNaN(v) && v > 0) total += v;
                        });
                        const stockField = productForm ? productForm.elements["stock"] : null;
                        if (stockField && qtyInputs.length > 0) {
                            stockField.value = total;
                        }
                    }

                    function resetColorVariants() {
                        if (colorVariantContainer) {
                            colorVariantContainer.innerHTML = "";
                        }
                    }

                    if (btnAddColorVariant) {
                        btnAddColorVariant.addEventListener("click", function () {
                            addColorVariantRow("", "#111827", 0);
                        });
                    }

                    if (btnSyncColorsFromImages) {
                        btnSyncColorsFromImages.addEventListener("click", function () {
                            syncColorsFromImagesToVariants();
                        });
                    }

                    function syncColorsFromImagesToVariants() {
                        const colorsFound = new Map();
                        // 1. Màu ảnh chính
                        const mName = (mainColorName && mainColorName.value.trim()) ? mainColorName.value.trim() : "";
                        const mCode = (mainColorCode && mainColorCode.value.trim()) ? mainColorCode.value.trim() : "#111827";
                        if (mName) colorsFound.set(mName.toLowerCase(), { name: mName, code: mCode });

                        // 2. Màu các ảnh chi tiết
                        if (formDetailImagesContainer) {
                            formDetailImagesContainer.querySelectorAll("input[name^='detailColorName_']").forEach(function (inp) {
                                const val = inp.value ? inp.value.trim() : "";
                                if (val) {
                                    const lower = val.toLowerCase();
                                    if (!lower.includes("mặt trước") && !lower.includes("mặt sau") && !lower.includes("vải") && !lower.includes("logo") && !lower.includes("tag") && !lower.includes("khóa")) {
                                        const idx = inp.name.replace("detailColorName_", "");
                                        const codeInp = formDetailImagesContainer.querySelector("#detailColorCode_" + idx);
                                        const code = (codeInp && codeInp.value) ? codeInp.value : "#111827";
                                        if (!colorsFound.has(lower)) {
                                            colorsFound.set(lower, { name: val, code: code });
                                        }
                                    }
                                }
                            });
                        }

                        const existingQtys = new Map();
                        if (colorVariantContainer) {
                            colorVariantContainer.querySelectorAll(".color-variant-row").forEach(function (r) {
                                const n = r.querySelector("input[name='colorVariantName']");
                                const q = r.querySelector(".variant-qty-input");
                                if (n && n.value.trim()) {
                                    existingQtys.set(n.value.trim().toLowerCase(), parseInt(q ? q.value : "0", 10) || 0);
                                }
                            });
                        }

                        if (colorsFound.size === 0) {
                            alert("Chưa có màu nào được thiết lập ở ảnh bìa hoặc thư viện ảnh chi tiết.");
                            return;
                        }

                        resetColorVariants();
                        colorsFound.forEach(function (c) {
                            const oldQ = existingQtys.has(c.name.toLowerCase()) ? existingQtys.get(c.name.toLowerCase()) : 0;
                            addColorVariantRow(c.name, c.code, oldQ);
                        });
                        recalculateTotalStock();
                    }

                    // ================================
                    // MỞ MODAL: THÊM SẢN PHẨM
                    // ================================

                    if (addProductButton) {
                        addProductButton.addEventListener("click", function () {

                            if (productForm) productForm.reset();
                            resetImagePreview();
                            resetDetailImages();
                            resetColorVariants();
                            addColorVariantRow("Be", "#fef3c7", 0);
                            getOrCreateColorGroup("Be", "#fef3c7");
                            updateDetailImagesCount();

                            if (modalTitle) modalTitle.textContent = "Thêm sản phẩm";
                            if (formAction) formAction.value = "add";
                            if (productIdInput) productIdInput.value = "";

                            if (productModal) productModal.classList.add("show");
                        });
                    }

                    if (productForm) {
                        productForm.addEventListener("submit", function (e) {
                            const nameInput = productForm.elements["name"];
                            const codeInput = productForm.elements["code"];
                            const nameVal = nameInput ? nameInput.value.trim() : "";
                            const codeVal = codeInput ? codeInput.value.trim() : "";

                            if (!nameVal || !codeVal) {
                                e.preventDefault();
                                alert("Vui lòng nhập đầy đủ tên sản phẩm và mã sản phẩm!");
                                if (!nameVal && nameInput) nameInput.focus();
                                else if (!codeVal && codeInput) codeInput.focus();
                                return false;
                            }

                            // Vô hiệu hóa các ô file chi tiết không có tệp nào để tránh gửi part rỗng
                            if (formDetailImagesContainer) {
                                formDetailImagesContainer.querySelectorAll("input[type='file'][name^='detailImage_']").forEach(function (fi) {
                                    if (!fi.files || fi.files.length === 0) {
                                        fi.disabled = true;
                                    }
                                });
                            }
                        });
                    }


                    // ================================
                    // MỞ MODAL: SỬA SẢN PHẨM (đổ dữ liệu cũ, gồm cả ảnh hiện có)
                    // ================================

                    document.querySelectorAll(".btn-edit").forEach(function (button) {
                        button.addEventListener("click", function () {

                            if (productForm) productForm.reset();
                            resetImagePreview();

                            if (modalTitle) modalTitle.textContent = "Sửa sản phẩm";
                            if (formAction) formAction.value = "edit";

                            if (productIdInput) productIdInput.value = this.getAttribute("data-id");

                            productForm.elements["name"].value = this.getAttribute("data-name") || "";
                            productForm.elements["code"].value = this.getAttribute("data-code") || "";
                            productForm.elements["price"].value = this.getAttribute("data-price") || "";
                            productForm.elements["stock"].value = this.getAttribute("data-stock") || "";
                            productForm.elements["description"].value = this.getAttribute("data-description") || "";

                            if (categorySelect) {
                                const catId = this.getAttribute("data-category-id") || "";
                                categorySelect.value = catId;
                                const subId = this.getAttribute("data-sub-category-id") || "";
                                updateSubCategories(catId, subId);
                            }
                            if (supplierSelect) {
                                supplierSelect.value = this.getAttribute("data-supplier-id") || "";
                            }

                            const statusValue = this.getAttribute("data-status");
                            if (statusValue && productForm.elements["status"]) {
                                productForm.elements["status"].value = statusValue;
                            }

                            // Hiển thị ảnh hiện có của sản phẩm (nếu có) và giữ lại tên file
                            // để backend biết dùng ảnh cũ khi người dùng không chọn ảnh mới.
                            const existingImage = this.getAttribute("data-image");

                            if (existingImage) {
                                if (oldImageField) oldImageField.value = existingImage;
                                if (imagePreviewImg) {
                                    imagePreviewImg.src = contextPath + "/images/" + existingImage;
                                    imagePreviewImg.style.display = "block";
                                }
                                if (imagePreviewIcon) imagePreviewIcon.style.display = "none";
                                if (imageFileName) imageFileName.textContent = existingImage;
                            }

                            const editProdId = this.getAttribute("data-id");
                            const currentStockVal = this.getAttribute("data-stock") || "0";
                            resetColorVariants();
                            if (editProdId) {
                                loadExistingImagesForForm(editProdId);
                                fetch(contextPath + "/admin/products?action=getColors&productId=" + editProdId)
                                    .then(function (res) { return res.json(); })
                                    .then(function (colors) {
                                        if (colors && colors.length > 0) {
                                            colors.forEach(function (c) {
                                                addColorVariantRow(c.colorName, c.colorCode, c.quantity);
                                            });
                                        } else {
                                            const st = parseInt(currentStockVal, 10);
                                            addColorVariantRow("Mặc định", "#111827", isNaN(st) ? 0 : st);
                                        }
                                        recalculateTotalStock();
                                    })
                                    .catch(function (err) {
                                        console.error(err);
                                        const st = parseInt(currentStockVal, 10);
                                        addColorVariantRow("Mặc định", "#111827", isNaN(st) ? 0 : st);
                                        recalculateTotalStock();
                                    });
                            }

                            if (productModal) productModal.classList.add("show");
                        });
                    });


                    // ================================
                    // ĐÓNG MODAL
                    // ================================

                    function closeModal() {
                        if (productModal) productModal.classList.remove("show");
                        if (productForm) productForm.reset();
                        resetImagePreview();
                    }

                    if (closeModalBtn) closeModalBtn.addEventListener("click", closeModal);
                    if (cancelModalBtn) cancelModalBtn.addEventListener("click", closeModal);

                    // ================================
                    // XÓA SẢN PHẨM (POST action=delete)
                    // ================================
                    document.querySelectorAll(".btn-delete").forEach(function (button) {
                        button.addEventListener("click", function () {
                            const prodId = this.getAttribute("data-id");
                            if (!prodId) return;

                            if (!confirm("Bạn có chắc chắn muốn xóa vĩnh viễn sản phẩm này cùng toàn bộ ảnh chi tiết không?")) {
                                return;
                            }

                            const deleteForm = document.createElement("form");
                            deleteForm.method = "POST";
                            deleteForm.action = contextPath + "/admin/products";

                            const actionInput = document.createElement("input");
                            actionInput.type = "hidden";
                            actionInput.name = "action";
                            actionInput.value = "delete";
                            deleteForm.appendChild(actionInput);

                            const idInput = document.createElement("input");
                            idInput.type = "hidden";
                            idInput.name = "id";
                            idInput.value = prodId;
                            deleteForm.appendChild(idInput);

                            document.body.appendChild(deleteForm);
                            deleteForm.submit();
                        });
                    });


                    // ========================================================
                    // QUẢN LÝ ẢNH CHI TIẾT VÀ MÀU SẮC SẢN PHẨM (AJAX)
                    // ========================================================
                    const imgModal = document.getElementById("productImagesModal");
                    const closeImgModalBtn = document.getElementById("closeImagesModal");
                    const uploadImgForm = document.getElementById("uploadImageForm");
                    const uploadModalProductId = document.getElementById("uploadModalProductId");
                    const modalImagesGrid = document.getElementById("modalImagesGrid");
                    const modalEmptyImages = document.getElementById("modalEmptyImages");
                    const modalImagesCount = document.getElementById("modalImagesCount");
                    const modalDropzone = document.getElementById("modalDropzone");
                    const modalImgFileInput = document.getElementById("modalImageFileInput");
                    const modalImgPreview = document.getElementById("modalImgPreview");
                    const modalDropzonePlaceholder = document.getElementById("modalDropzonePlaceholder");
                    const modalColorNameInput = document.getElementById("modalColorNameInput");
                    const modalColorPicker = document.getElementById("modalColorPicker");
                    const modalColorCodeInput = document.getElementById("modalColorCodeInput");
                    const modalIsPrimaryCheckbox = document.getElementById("modalIsPrimaryCheckbox");
                    const modalUploadSubmitBtn = document.getElementById("modalUploadSubmitBtn");
                    const quickColorPresets = document.getElementById("quickColorPresets");

                    let currentActiveProductId = null;

                    // Reset upload form
                    function resetImageUploadForm() {
                        if (uploadImgForm) uploadImgForm.reset();
                        if (modalImgFileInput) modalImgFileInput.value = "";
                        if (modalImgPreview) {
                            modalImgPreview.src = "";
                            modalImgPreview.style.display = "none";
                        }
                        if (modalDropzonePlaceholder) modalDropzonePlaceholder.style.display = "block";
                        if (modalColorNameInput) modalColorNameInput.value = "";
                        if (modalColorPicker) modalColorPicker.value = "#111827";
                        if (modalColorCodeInput) modalColorCodeInput.value = "#111827";
                        if (modalIsPrimaryCheckbox) modalIsPrimaryCheckbox.checked = false;
                        if (quickColorPresets) {
                            quickColorPresets.querySelectorAll(".preset-pill").forEach(function (p) {
                                p.classList.remove("active");
                            });
                        }
                    }

                    // Đóng modal ảnh
                    function closeProductImageModal() {
                        if (imgModal) imgModal.classList.remove("show");
                        resetImageUploadForm();
                        currentActiveProductId = null;
                    }

                    if (closeImgModalBtn) {
                        closeImgModalBtn.addEventListener("click", closeProductImageModal);
                    }
                    if (imgModal) {
                        imgModal.addEventListener("click", function (e) {
                            if (e.target === imgModal) closeProductImageModal();
                        });
                    }
                    document.addEventListener("keydown", function (e) {
                        if (e.key === "Escape" && imgModal && imgModal.classList.contains("show")) {
                            closeProductImageModal();
                        }
                    });

                    // Chọn ảnh xem trước trong dropzone
                    if (modalDropzone && modalImgFileInput) {
                        modalDropzone.addEventListener("click", function () {
                            modalImgFileInput.click();
                        });

                        modalImgFileInput.addEventListener("change", function () {
                            const file = this.files && this.files[0];
                            if (!file) return;
                            const reader = new FileReader();
                            reader.onload = function (e) {
                                if (modalImgPreview) {
                                    modalImgPreview.src = e.target.result;
                                    modalImgPreview.style.display = "block";
                                }
                                if (modalDropzonePlaceholder) {
                                    modalDropzonePlaceholder.style.display = "none";
                                }
                            };
                            reader.readAsDataURL(file);
                        });

                        // Kéo thả file
                        modalDropzone.addEventListener("dragover", function (e) {
                            e.preventDefault();
                            this.style.borderColor = "#9333ea";
                            this.style.background = "#faf5ff";
                        });
                        modalDropzone.addEventListener("dragleave", function (e) {
                            e.preventDefault();
                            this.style.borderColor = "#cbd5e1";
                            this.style.background = "#f8fafc";
                        });
                        modalDropzone.addEventListener("drop", function (e) {
                            e.preventDefault();
                            this.style.borderColor = "#cbd5e1";
                            this.style.background = "#f8fafc";
                            if (e.dataTransfer.files && e.dataTransfer.files.length > 0) {
                                modalImgFileInput.files = e.dataTransfer.files;
                                const event = new Event("change");
                                modalImgFileInput.dispatchEvent(event);
                            }
                        });
                    }

                    // Đồng bộ Color Picker và Hex text
                    if (modalColorPicker && modalColorCodeInput) {
                        modalColorPicker.addEventListener("input", function () {
                            modalColorCodeInput.value = this.value;
                        });
                        modalColorCodeInput.addEventListener("input", function () {
                            if (/^#[0-9A-Fa-f]{6}$/.test(this.value)) {
                                modalColorPicker.value = this.value;
                            }
                        });
                    }

                    // Chọn preset màu nhanh
                    if (quickColorPresets) {
                        quickColorPresets.addEventListener("click", function (e) {
                            const pill = e.target.closest(".preset-pill");
                            if (!pill) return;
                            quickColorPresets.querySelectorAll(".preset-pill").forEach(function (p) {
                                p.classList.remove("active");
                            });
                            pill.classList.add("active");
                            if (modalColorNameInput) modalColorNameInput.value = pill.getAttribute("data-name");
                            const hex = pill.getAttribute("data-code");
                            if (modalColorPicker) modalColorPicker.value = hex;
                            if (modalColorCodeInput) modalColorCodeInput.value = hex;
                        });
                    }

                    // Tải danh sách ảnh của 1 sản phẩm
                    function loadProductImages(productId) {
                        if (!productId) return;
                        if (modalImagesGrid) {
                            modalImagesGrid.innerHTML = '<div style="grid-column: 1/-1; text-align: center; padding: 30px; color: #64748b;"><i class="bi bi-arrow-repeat spin" style="font-size: 26px;"></i><p style="margin-top:8px; font-weight:600;">Đang tải danh sách ảnh...</p></div>';
                        }

                        fetch(contextPath + "/admin/product-images?productId=" + productId)
                            .then(function (res) { return res.json(); })
                            .then(function (data) {
                                const count = Array.isArray(data) ? data.length : 0;
                                if (modalImagesCount) modalImagesCount.textContent = count;

                                // Cập nhật badge ở bảng danh sách sản phẩm
                                const badge = document.querySelector('.btn-images[data-id="' + productId + '"] .badge-img-count');
                                if (badge) {
                                    badge.textContent = count;
                                    if (count > 0) {
                                        badge.classList.remove("no-images");
                                        badge.classList.add("has-images");
                                    } else {
                                        badge.classList.remove("has-images");
                                        badge.classList.add("no-images");
                                    }
                                }

                                if (!Array.isArray(data) || data.length === 0) {
                                    if (modalImagesGrid) modalImagesGrid.innerHTML = "";
                                    if (modalEmptyImages) modalEmptyImages.style.display = "block";
                                    return;
                                }

                                if (modalEmptyImages) modalEmptyImages.style.display = "none";
                                if (!modalImagesGrid) return;

                                const filterBar = document.getElementById("modalImagesFilterBar");
                                const colorCountMap = new Map();
                                data.forEach(function (img) {
                                    const cName = (img.colorName || "Mặc định").trim();
                                    const key = cName.toLowerCase();
                                    if (!colorCountMap.has(key)) {
                                        colorCountMap.set(key, { name: cName, code: img.colorCode || "#64748b", count: 0 });
                                    }
                                    colorCountMap.get(key).count++;
                                });

                                if (filterBar) {
                                    filterBar.innerHTML = "";
                                    if (colorCountMap.size > 1) {
                                        const allPill = document.createElement("button");
                                        allPill.type = "button";
                                        allPill.className = "img-filter-pill active";
                                        allPill.dataset.color = "all";
                                        allPill.innerHTML = '<i class="bi bi-grid-fill"></i> Tất cả (' + count + ')';
                                        allPill.onclick = function () {
                                            filterBar.querySelectorAll(".img-filter-pill").forEach(p => p.classList.remove("active"));
                                            allPill.classList.add("active");
                                            modalImagesGrid.querySelectorAll(".img-card").forEach(c => c.style.display = "");
                                        };
                                        filterBar.appendChild(allPill);

                                        colorCountMap.forEach((info, key) => {
                                            const pill = document.createElement("button");
                                            pill.type = "button";
                                            pill.className = "img-filter-pill";
                                            pill.dataset.color = key;
                                            pill.innerHTML = '<span class="color-dot" style="background-color: ' + info.code + ';"></span>'
                                                + '<span>' + info.name + '</span>'
                                                + '<span class="pill-count">(' + info.count + ')</span>';
                                            pill.onclick = function () {
                                                filterBar.querySelectorAll(".img-filter-pill").forEach(p => p.classList.remove("active"));
                                                pill.classList.add("active");
                                                modalImagesGrid.querySelectorAll(".img-card").forEach(c => {
                                                    const cCol = c.getAttribute("data-color");
                                                    c.style.display = (cCol === key) ? "" : "none";
                                                });
                                                // Tự động điền màu vào form upload ảnh phía trên để admin tải tiếp ảnh màu này
                                                if (modalColorNameInput) modalColorNameInput.value = info.name;
                                                if (modalColorPicker) modalColorPicker.value = info.code;
                                                if (modalColorCodeInput) modalColorCodeInput.value = info.code;
                                            };
                                            filterBar.appendChild(pill);
                                        });
                                        filterBar.style.display = "flex";
                                    } else {
                                        filterBar.style.display = "none";
                                    }
                                }

                                let html = "";
                                data.forEach(function (img) {
                                    const isPrimary = img.isPrimary === true;
                                    const colorName = img.colorName || "Màu mặc định";
                                    const colorCode = img.colorCode || "#64748b";
                                    const colorKey = colorName.trim().toLowerCase();

                                    html += '<div class="img-card ' + (isPrimary ? 'is-primary' : '') + '" data-color="' + colorKey + '">'
                                        + '  <div class="img-card-thumb-wrap">'
                                        + '    <img src="' + contextPath + '/images/' + img.imageUrl + '" alt="' + colorName + '">'
                                        + (isPrimary ? '    <span class="img-primary-badge"><i class="bi bi-star-fill"></i> Ảnh chính</span>' : '')
                                        + '  </div>'
                                        + '  <div class="img-card-body">'
                                        + '    <div class="img-color-pill">'
                                        + '      <span class="img-color-circle" style="background-color: ' + colorCode + ';"></span>'
                                        + '      <span>' + colorName + '</span>'
                                        + '    </div>'
                                        + '    <div class="img-card-actions">'
                                        + (!isPrimary
                                            ? '      <button type="button" class="btn-card-action btn-card-primary btn-set-primary" data-img-id="' + img.id + '" data-prod-id="' + productId + '" title="Đặt làm ảnh đại diện chính">'
                                            + '        <i class="bi bi-star"></i> Đặt chính'
                                            + '      </button>'
                                            : '      <span style="font-size:12px; font-weight:700; color:#d97706; display:flex; align-items:center; gap:4px; margin-right:auto;">'
                                            + '        <i class="bi bi-check-circle-fill"></i> Ảnh chính'
                                            + '      </span>')
                                        + '      <button type="button" class="btn-card-action btn-card-delete btn-delete-img" data-img-id="' + img.id + '" data-prod-id="' + productId + '" title="Xóa ảnh này">'
                                        + '        <i class="bi bi-trash"></i>'
                                        + '      </button>'
                                        + '    </div>'
                                        + '  </div>'
                                        + '</div>';
                                });

                                modalImagesGrid.innerHTML = html;
                            })
                            .catch(function (err) {
                                console.error("Lỗi khi tải ảnh chi tiết:", err);
                                if (modalImagesGrid) {
                                    modalImagesGrid.innerHTML = '<div style="grid-column: 1/-1; color: #ef4444; padding: 20px; text-align: center;">Có lỗi xảy ra khi tải danh sách ảnh!</div>';
                                }
                            });
                    }

                    // Mở modal khi bấm nút Quản lý ảnh trên bảng (Event delegation)
                    document.addEventListener("click", function (e) {
                        const btnImg = e.target.closest(".btn-images");
                        if (btnImg) {
                            e.preventDefault();
                            const prodId = btnImg.getAttribute("data-id");
                            const prodName = btnImg.getAttribute("data-name") || "Sản phẩm";
                            const prodCode = btnImg.getAttribute("data-code") || "";

                            currentActiveProductId = prodId;

                            const nameEl = document.getElementById("imgModalProdName");
                            const codeEl = document.getElementById("imgModalProdCode");
                            const liveLink = document.getElementById("imgModalLiveLink");

                            if (nameEl) nameEl.textContent = prodName;
                            if (codeEl) codeEl.textContent = prodCode;
                            if (liveLink) liveLink.href = contextPath + "/product-detail?id=" + prodId;
                            if (uploadModalProductId) uploadModalProductId.value = prodId;

                            resetImageUploadForm();
                            if (imgModal) imgModal.classList.add("show");
                            loadProductImages(prodId);
                        }
                    });

                    // Xử lý gửi Form tải ảnh lên (AJAX POST)
                    if (uploadImgForm) {
                        uploadImgForm.addEventListener("submit", function (e) {
                            e.preventDefault();
                            if (!currentActiveProductId) {
                                alert("Vui lòng chọn sản phẩm trước!");
                                return;
                            }
                            if (!modalImgFileInput || !modalImgFileInput.files || modalImgFileInput.files.length === 0) {
                                alert("Vui lòng chọn file ảnh để tải lên!");
                                return;
                            }

                            const formData = new FormData(uploadImgForm);
                            formData.set("productId", currentActiveProductId);

                            const origBtnText = modalUploadSubmitBtn ? modalUploadSubmitBtn.innerHTML : "";
                            if (modalUploadSubmitBtn) {
                                modalUploadSubmitBtn.disabled = true;
                                modalUploadSubmitBtn.innerHTML = '<i class="bi bi-arrow-repeat spin"></i> Đang tải lên...';
                            }

                            fetch(contextPath + "/admin/product-images", {
                                method: "POST",
                                body: formData
                            })
                                .then(function (res) { return res.json(); })
                                .then(function (res) {
                                    if (res.success) {
                                        resetImageUploadForm();
                                        loadProductImages(currentActiveProductId);
                                    } else {
                                        alert(res.message || "Không thể thêm ảnh!");
                                    }
                                })
                                .catch(function (err) {
                                    console.error("Lỗi upload ảnh:", err);
                                    alert("Đã xảy ra lỗi trong quá trình tải ảnh lên!");
                                })
                                .finally(function () {
                                    if (modalUploadSubmitBtn) {
                                        modalUploadSubmitBtn.disabled = false;
                                        modalUploadSubmitBtn.innerHTML = origBtnText;
                                    }
                                });
                        });
                    }

                    // Đặt ảnh chính & Xóa ảnh (Event Delegation trong modalImagesGrid)
                    if (modalImagesGrid) {
                        modalImagesGrid.addEventListener("click", function (e) {
                            // Đặt làm ảnh chính
                            const setPrimaryBtn = e.target.closest(".btn-set-primary");
                            if (setPrimaryBtn) {
                                e.preventDefault();
                                const imageId = setPrimaryBtn.getAttribute("data-img-id");
                                const prodId = setPrimaryBtn.getAttribute("data-prod-id");

                                setPrimaryBtn.disabled = true;
                                const fd = new FormData();
                                fd.append("action", "setprimary");
                                fd.append("imageId", imageId);
                                fd.append("productId", prodId);

                                fetch(contextPath + "/admin/product-images", {
                                    method: "POST",
                                    body: fd
                                })
                                    .then(function (res) { return res.json(); })
                                    .then(function (res) {
                                        if (res.success) {
                                            loadProductImages(prodId);
                                        } else {
                                            alert(res.message || "Không thể đặt làm ảnh chính!");
                                        }
                                    })
                                    .catch(function (err) {
                                        console.error("Lỗi đặt ảnh chính:", err);
                                        alert("Có lỗi xảy ra!");
                                    });
                                return;
                            }

                            // Xóa ảnh
                            const deleteImgBtn = e.target.closest(".btn-delete-img");
                            if (deleteImgBtn) {
                                e.preventDefault();
                                const imageId = deleteImgBtn.getAttribute("data-img-id");
                                const prodId = deleteImgBtn.getAttribute("data-prod-id");

                                if (!confirm("Bạn có chắc chắn muốn xóa ảnh chi tiết này không?")) {
                                    return;
                                }

                                deleteImgBtn.disabled = true;
                                const fd = new FormData();
                                fd.append("action", "delete");
                                fd.append("imageId", imageId);

                                fetch(contextPath + "/admin/product-images", {
                                    method: "POST",
                                    body: fd
                                })
                                    .then(function (res) { return res.json(); })
                                    .then(function (res) {
                                        if (res.success) {
                                            loadProductImages(prodId);
                                        } else {
                                            alert(res.message || "Không thể xóa ảnh!");
                                        }
                                    })
                                    .catch(function (err) {
                                        console.error("Lỗi xóa ảnh:", err);
                                        alert("Có lỗi xảy ra khi xóa ảnh!");
                                    });
                            }
                        });
                    }


                    // ================================
                    // CHẠY BAN ĐẦU
                    // ================================

                    renderProducts();

                });

            </script>



            <!-- =====================================================
                 MODAL: XEM CHI TIẾT SẢN PHẨM
            ===================================================== -->
            <div class="admin-modal" id="viewProductModal">
                <div class="modal-content" style="max-width: 580px; border-radius: 16px; padding: 24px;">
                    <div class="modal-header"
                        style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e2e8f0; padding-bottom: 14px; margin-bottom: 18px;">
                        <div style="display:flex; align-items:center; gap:10px;">
                            <div
                                style="width:36px; height:36px; border-radius:8px; background:#eff6ff; color:#2563eb; display:flex; align-items:center; justify-content:center; font-size:18px;">
                                <i class="bi bi-box-seam-fill"></i>
                            </div>
                            <div>
                                <h2 style="font-size: 18px; margin:0; color:#0f172a;">Thông tin chi tiết sản phẩm</h2>
                                <span style="font-size:12px; color:#64748b;">Xem toàn diện phân loại và nguồn
                                    hàng</span>
                            </div>
                        </div>
                        <button type="button" id="closeViewProductModal"
                            style="background:none; border:none; font-size:18px; color:#94a3b8; cursor:pointer;">
                            <i class="bi bi-x-lg"></i>
                        </button>
                    </div>

                    <div style="display:flex; flex-direction:column; gap:14px; font-size:14px;">
                        <div
                            style="text-align:center; padding:16px; background:#f8fafc; border-radius:14px; border:1px solid #e2e8f0;">
                            <div style="position:relative; display:inline-block;">
                                <img id="vProdImg" src="" alt="Ảnh sản phẩm"
                                    style="max-height:220px; max-width:100%; object-fit:contain; border-radius:10px; display:inline-block; box-shadow:0 4px 14px rgba(0,0,0,0.06); background:#fff; padding:4px;">
                                <span id="vProdActiveColorBadge"
                                    style="position:absolute; bottom:10px; left:10px; background:rgba(15,23,42,0.85); color:#fff; font-size:11.5px; font-weight:600; padding:4px 10px; border-radius:20px; backdrop-filter:blur(4px); display:none;"></span>
                            </div>
                            <!-- Nhóm các ảnh theo màu sắc (Tabs chuyển màu) -->
                            <div id="vProdColorTabs"
                                style="display:flex; justify-content:center; gap:8px; margin-top:14px; flex-wrap:wrap;">
                            </div>
                            <!-- Danh sách ảnh chi tiết của màu đang chọn -->
                            <div id="vProdThumbsContainer"
                                style="display:flex; justify-content:center; gap:8px; margin-top:12px; flex-wrap:wrap; min-height:50px;">
                            </div>
                        </div>

                        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px;">
                            <div>
                                <label
                                    style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Mã
                                    sản phẩm</label>
                                <div id="vProdCode"
                                    style="font-family:monospace; font-weight:700; color:#b45309; font-size:15px; margin-top:2px;">
                                </div>
                            </div>
                            <div>
                                <label
                                    style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Trạng
                                    thái</label>
                                <div id="vProdStatus" style="margin-top:2px;"></div>
                            </div>
                        </div>

                        <div>
                            <label
                                style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Tên
                                sản phẩm</label>
                            <div id="vProdName" style="font-weight:700; font-size:15px; color:#0f172a; margin-top:2px;">
                            </div>
                        </div>

                        <div
                            style="display:grid; grid-template-columns: 1fr 1fr; gap:12px; background:#faf5ff; padding:12px; border-radius:10px; border:1px solid #f3e8ff;">
                            <div>
                                <label
                                    style="font-size:11px; text-transform:uppercase; color:#7e22ce; font-weight:700;">Danh
                                    mục lớn (Cha)</label>
                                <div id="vProdCat" style="font-weight:600; color:#1e293b; margin-top:2px;"></div>
                            </div>
                            <div>
                                <label
                                    style="font-size:11px; text-transform:uppercase; color:#7e22ce; font-weight:700;">Danh
                                    mục con</label>
                                <div id="vProdSubCat" style="font-weight:600; color:#a21caf; margin-top:2px;"></div>
                            </div>
                        </div>

                        <div style="background:#f0fdf4; padding:12px; border-radius:10px; border:1px solid #dcfce7;">
                            <label style="font-size:11px; text-transform:uppercase; color:#16a34a; font-weight:700;">Nhà
                                cung cấp nguồn hàng</label>
                            <div id="vProdSupplier"
                                style="font-weight:600; color:#0f172a; margin-top:2px; display:flex; align-items:center; gap:6px;">
                                <i class="bi bi-truck" style="color:#16a34a;"></i> <span></span>
                            </div>
                        </div>

                        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px;">
                            <div>
                                <label
                                    style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Đơn
                                    giá</label>
                                <div id="vProdPrice"
                                    style="color:#dc2626; font-weight:700; font-size:16px; margin-top:2px;"></div>
                            </div>
                            <div>
                                <label
                                    style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Tồn
                                    kho</label>
                                <div id="vProdStock"
                                    style="font-weight:700; font-size:16px; color:#0f172a; margin-top:2px;"></div>
                            </div>
                        </div>

                        <div>
                            <label
                                style="font-size:11.5px; text-transform:uppercase; color:#64748b; font-weight:700;">Mô
                                tả sản phẩm</label>
                            <div id="vProdDesc"
                                style="color:#475569; font-size:13.5px; line-height:1.5; background:#f8fafc; padding:10px; border-radius:8px; border:1px solid #e2e8f0; margin-top:2px;">
                            </div>
                        </div>
                    </div>

                    <div style="margin-top: 20px; display:flex; justify-content:space-between; align-items:center;">
                        <a id="vProdLiveLink" href="#" target="_blank"
                            style="display:inline-flex; align-items:center; gap:6px; font-size:13px; font-weight:600; color:#2563eb; text-decoration:none; padding:8px 14px; background:#eff6ff; border-radius:8px; border:1px solid #bfdbfe; transition:all 0.2s;">
                            <i class="bi bi-box-arrow-up-right"></i> Xem trên Storefront
                        </a>
                        <button type="button" class="btn-cancel" id="closeViewProductBtn"
                            style="padding: 9px 20px; border-radius:8px; border:1px solid #cbd5e1; background:#fff; cursor:pointer;">Đóng</button>
                    </div>
                </div>
            </div>

        </body>

        </html>