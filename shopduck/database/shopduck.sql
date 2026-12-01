-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th9 11, 2026 lúc 06:04 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `shopduck`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `admins`
--

CREATE TABLE `admins` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `role` varchar(30) NOT NULL DEFAULT 'admin',
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `admins`
--

INSERT INTO `admins` (`id`, `username`, `password`, `full_name`, `email`, `phone`, `role`, `status`, `created_at`) VALUES
(1, 'admin', 'PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b', 'Quản trị viên ShopDuck', 'admin@shopduck.com', '0901112233', 'admin', 'active', '2026-08-23 04:41:45'),
(2, 'nhanvienkho', 'PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b', 'Nguyễn Văn Kho', 'kho@shopduck.com', '0912345678', 'warehouse', 'active', '2026-10-22 07:00:00'),
(3, 'nhanvienbanhang', 'PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b', 'Trần Thị Bán Hàng', 'banhang@shopduck.com', '0987654321', 'sales', 'active', '2026-10-22 07:00:00');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `parent_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `categories`
--

INSERT INTO `categories` (`id`, `code`, `name`, `description`, `status`, `parent_id`, `created_at`) VALUES
(1, 'DM001', 'Áo nam', 'Các sản phẩm áo dành cho nam', 'active', NULL, '2026-08-23 04:36:22'),
(2, 'DM002', 'Quần nam', 'Các sản phẩm quần dành cho nam', 'active', NULL, '2026-08-23 04:36:22'),
(3, 'DM003', 'Áo nữ', 'Các sản phẩm áo dành cho nữ', 'active', NULL, '2026-08-23 04:36:22'),
(4, 'DM004', 'Phụ kiện', 'Phụ kiện thời trang', 'active', NULL, '2026-08-23 04:36:22'),
(6, 'DM005', 'Giày dép', 'Giày dép thời trang', 'active', NULL, '2026-08-25 11:03:00'),
(7, 'DM006', 'Dép sandal', 'Dép dành cho các bé', 'active', 6, '2026-08-25 11:08:12'),
(8, 'DM007', 'Áo sơ mi nam', 'Áo sơ mi công sở nam', 'active', 1, '2026-09-01 10:00:00'),
(9, 'DM008', 'Áo thun nam', 'Áo thun phong cách basic', 'active', 1, '2026-09-01 10:00:00'),
(10, 'DM009', 'Quần jean nam', 'Quần jean dáng suông thời trang', 'active', 2, '2026-09-01 10:00:00');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `customers`
--

CREATE TABLE `customers` (
  `id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `address` varchar(500) DEFAULT NULL,
  `wallet_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `customers`
--

INSERT INTO `customers` (`id`, `full_name`, `username`, `email`, `phone`, `password`, `address`, `status`, `created_at`) VALUES
(1, 'Nguyễn Văn A', 'user1', 'nguyenvana@gmail.com', '0901234567', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Hà Nội', 'active', '2026-08-23 04:38:41'),
(2, 'Trần Thị B', 'user2', 'tranthib@gmail.com', '0912345678', 'PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b', 'TP Hồ Chí Minh', 'active', '2026-08-23 04:38:41'),
(3, 'Lê Văn C', 'user3', 'levanc@gmail.com', '0987654321', 'PBKDF2$10000$3d512438efa4d76defc8471a700c232b$3b2ef309e3781fa205b7eb02e2f1600ad11d164116726cf4a5dbb3c954586e6b', 'Đà Nẵng', 'active', '2026-08-23 04:38:41'),
(4, 'Lê Văn D', 'user4', 'levand@gmail.com', '0987654321', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Đà Nẵng', 'active', '2026-08-23 04:38:41'),
(5, 'Lê Văn H', 'user5', 'levanh@gmail.com', '0987654321', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Đà Nẵng', 'active', '2026-08-23 04:38:41'),
(6, 'Lê Văn G', 'user6', 'levanG@gmail.com', '0987654321', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Đà Nẵng', 'locked', '2026-08-23 04:38:41'),
(7, 'Lê Văn F', 'user7', 'levanF@gmail.com', '0987654321', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Đà Nẵng', 'locked', '2026-08-23 04:38:41'),
(16, 'Lê Văn A', 'levanA', 'levanA@gmail.com', '0987654321', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', 'Đà Nẵng', 'active', '2026-09-10 06:27:34'),
(17, 'Đào Huy Hoàng', 'Hoang', 'daohuyhoang@gmail.com', '0323232323', 'PBKDF2$10000$4febe5d9b54393938daf521a355bea25$50315212c5aba87ce11d536ffac8088c17ac02519d47d8493c85ca3acd542204', '', 'active', '2026-09-10 06:47:06');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `code` varchar(20) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `total_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `status` varchar(30) NOT NULL DEFAULT 'pending',
  `payment_method` varchar(50) DEFAULT NULL,
  `shipping_address` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `orders`
--

INSERT INTO `orders` (`id`, `code`, `customer_id`, `total_amount`, `status`, `payment_method`, `shipping_address`, `created_at`) VALUES
(1, 'DH001', 1, 549000.00, 'completed', 'COD', 'Hà Nội', '2026-08-23 04:39:53'),
(2, 'DH002', 2, 800000.00, 'shipping', 'COD', 'TP Hồ Chí Minh', '2026-08-23 04:39:53'),
(3, 'DH003', 3, 420000.00, 'pending', 'COD', 'Đà Nẵng', '2026-08-23 04:39:53'),
(4, 'DH004', 4, 420000.00, 'pending', 'COD', 'Đà Nẵng', '2026-08-23 04:39:53'),
(5, 'DH005', 5, 420000.00, 'pending', 'COD', 'Đà Nẵng', '2026-08-23 04:39:53'),
(6, 'DH006', 6, 800000.00, 'shipping', 'COD', 'TP Hồ Chí Minh', '2026-08-23 04:39:53'),
(7, 'DH007', 7, 800000.00, 'completed', 'COD', 'TP Hồ Chí Minh', '2026-08-23 04:39:53');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `order_details`
--

CREATE TABLE `order_details` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `size` varchar(20) DEFAULT 'M',
  `color` varchar(50) DEFAULT 'Mặc định',
  `price` decimal(15,2) NOT NULL,
  `subtotal` decimal(15,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `order_details`
--

INSERT INTO `order_details` (`id`, `order_id`, `product_id`, `quantity`, `price`, `subtotal`) VALUES
(1, 1, 1, 1, 199000.00, 199000.00),
(2, 1, 3, 1, 350000.00, 350000.00),
(3, 2, 2, 2, 350000.00, 700000.00),
(4, 2, 5, 1, 100000.00, 100000.00),
(5, 3, 4, 1, 220000.00, 220000.00),
(6, 3, 1, 1, 200000.00, 200000.00),
(7, 4, 3, 2, 200000.00, 400000.00),
(8, 6, 6, 2, 200000.00, 400000.00),
(9, 4, 4, 1, 220000.00, 220000.00),
(10, 7, 1, 2, 200000.00, 400000.00),
(11, 7, 3, 1, 400000.00, 400000.00);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(255) NOT NULL,
  `category_id` int(11) NOT NULL,
  `sub_category_id` int(11) DEFAULT NULL,
  `supplier_id` int(11) DEFAULT NULL,
  `price` decimal(15,2) NOT NULL DEFAULT 0.00,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `image` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `products`
--

INSERT INTO `products` (`id`, `code`, `name`, `category_id`, `sub_category_id`, `supplier_id`, `price`, `quantity`, `image`, `description`, `status`, `created_at`) VALUES
(1, 'SP001', 'Áo thun nam Basic', 1, 9, 1, 199000.00, 50, '1789025698548_9adf00db.png', 'Áo thun nam phong cách Basic', 'active', '2026-08-23 04:37:32'),
(2, 'SP002', 'Áo sơ mi nam công sở', 1, 8, 1, 350000.00, 30, '1789025689375_b00d1c09.png', 'Áo sơ mi nam lịch lãm', 'active', '2026-08-23 04:37:32'),
(3, 'SP003', 'Quần jean nam ống suông', 2, 10, 2, 450000.00, 25, '1789025680777_84b4c46b.png', 'Quần jean nam thời trang', 'active', '2026-08-23 04:37:32'),
(4, 'SP004', 'Áo thun nữ Duck Chic', 3, NULL, 4, 220000.00, 45, '1789025673101_c9da5536.png', 'Áo thun nữ trẻ trung', 'active', '2026-08-23 04:37:32'),
(5, 'SP005', 'Dép sandal đi biển', 6, 7, 3, 650000.00, 15, '1789025664855_bb4186e0.png', 'Giày sneaker thời trang', 'low_stock', '2026-08-23 04:37:32'),
(6, 'SP006', 'Giày thể thao nam', 6, NULL, 3, 100000.00, 8, '1789025657595_8e71252e.png', '', 'low_stock', '2026-08-25 11:03:38'),
(18, 'SP007', 'Áo dài truyền thống', 1, NULL, 1, 199000.00, 50, '1789025617200_673b4881.png', '', 'active', '2026-09-10 07:28:26');

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Chỉ mục cho bảng `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Chỉ mục cho bảng `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Chỉ mục cho bảng `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`),
  ADD KEY `customer_id` (`customer_id`);

--
-- Chỉ mục cho bảng `order_details`
--
ALTER TABLE `order_details`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Chỉ mục cho bảng `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`),
  ADD KEY `category_id` (`category_id`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT cho bảng `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT cho bảng `customers`
--
ALTER TABLE `customers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT cho bảng `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT cho bảng `order_details`
--
ALTER TABLE `order_details`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT cho bảng `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `order_details`
--
ALTER TABLE `order_details`
  ADD CONSTRAINT `order_details_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `order_details_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON UPDATE CASCADE;

--
-- Cấu trúc bảng cho bảng `product_images`
--

CREATE TABLE IF NOT EXISTS `product_images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `image_url` varchar(255) NOT NULL,
  `color_name` varchar(50) DEFAULT NULL,
  `color_code` varchar(30) DEFAULT NULL,
  `is_primary` tinyint(1) DEFAULT 0,
  `sort_order` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `fk_product_images_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Cấu trúc bảng cho bảng `customer_messages` (Tin nhắn / phản hồi của khách hàng & Admin)
--

CREATE TABLE IF NOT EXISTS `customer_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `conversation_id` varchar(64) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `customer_name` varchar(100) NOT NULL,
  `customer_email` varchar(100) DEFAULT NULL,
  `customer_phone` varchar(20) DEFAULT NULL,
  `sender_type` varchar(20) NOT NULL DEFAULT 'customer',
  `message` text NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'unread',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_conversation` (`conversation_id`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `suppliers` (Quản lý nhà cung cấp)
--

CREATE TABLE IF NOT EXISTS `suppliers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `code` varchar(50) NOT NULL UNIQUE,
  `name` varchar(150) NOT NULL,
  `contact_name` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `suppliers` (`id`, `code`, `name`, `contact_name`, `phone`, `email`, `address`, `status`, `notes`) VALUES
(1, 'NCC001', 'Tổng kho May Mặc An Phước', 'Nguyễn Thị Loan', '0903123456', 'anphuoc.textile@gmail.com', '120 Hoàng Hoa Thám, Ba Đình, Hà Nội', 'active', 'Cung cấp áo sơ mi nam, áo thun cao cấp'),
(2, 'NCC002', 'Công ty TNHH Dệt May Duck Cotton', 'Trần Văn Hải', '0912888999', 'duckcotton@shopduck.vn', '45 Lê Duẩn, Hải Châu, Đà Nẵng', 'active', 'Chuyên cung cấp quần jeans, kaki nam'),
(3, 'NCC003', 'Xưởng Giày Dép & Phụ Kiện Sài Gòn', 'Phạm Quốc Bảo', '0988776655', 'giaydepsaigon@gmail.com', '78 CMT8, Quận 3, TP. Hồ Chí Minh', 'active', 'Cung cấp giày sneaker, dép thời trang'),
(4, 'NCC004', 'Thời Trang Trẻ Nữ Duck Chic', 'Lê Mai Anh', '0933445566', 'duckchic@gmail.com', '24 Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', 'active', 'Cung cấp đầm, áo thun nữ cao cấp');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `product_reviews` (Đánh giá sản phẩm từ khách hàng)
--

CREATE TABLE IF NOT EXISTS `product_reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `rating` int(11) NOT NULL,
  `comment` text NOT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `admin_reply` text DEFAULT NULL,
  `reply_at` timestamp NULL DEFAULT NULL,
  `status` varchar(20) DEFAULT 'approved',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `customer_id` (`customer_id`),
  KEY `order_id` (`order_id`),
  CONSTRAINT `fk_reviews_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `used_bank_transactions` (
  `tx_id` varchar(128) NOT NULL,
  `order_code` varchar(50) NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `gateway` varchar(30) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`tx_id`),
  KEY `idx_used_tx_order_code` (`order_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `wallet_transactions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `customer_id` int(11) NOT NULL,
  `entry_type` varchar(20) NOT NULL,
  `tx_category` varchar(30) NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `balance_before` decimal(14,2) NOT NULL,
  `balance_after` decimal(14,2) NOT NULL,
  `reference_id` varchar(128) NOT NULL,
  `order_code` varchar(50) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_wallet_tx_ref` (`reference_id`),
  KEY `idx_wallet_tx_customer` (`customer_id`),
  KEY `idx_wallet_tx_order` (`order_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
