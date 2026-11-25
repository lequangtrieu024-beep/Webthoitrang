CREATE TABLE IF NOT EXISTS product_color_quantities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    color_name VARCHAR(100) NOT NULL,
    color_code VARCHAR(50) DEFAULT '#111827',
    quantity INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_prod_color (product_id, color_name),
    INDEX idx_pcq_product (product_id),
    CONSTRAINT fk_pcq_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thêm cột quantity vào product_images nếu chưa có (để lưu kèm ảnh)
ALTER TABLE product_images ADD COLUMN IF NOT EXISTS quantity INT NOT NULL DEFAULT 0;
