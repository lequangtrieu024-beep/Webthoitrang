-- =====================================================================
-- TAO USER MYSQL RIENG VOI QUYEN TOI THIEU CHI TREN SCHEMA shopduck
-- Chay file nay bang tai khoan quan tri MySQL (vi du trong MySQL CLI / phpMyAdmin)
-- Nho doi 'Thay_Mat_Khau_Manh_Tai_Day_2026!' thanh mat khau manh cua ban,
-- sau do dat bien moi truong SHOPDUCK_DB_PASSWORD (hoac db.properties tren may local).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS `shopduck`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'shopduck_app'@'localhost'
  IDENTIFIED BY 'Thay_Mat_Khau_Manh_Tai_Day_2026!';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
  ON `shopduck`.*
  TO 'shopduck_app'@'localhost';

FLUSH PRIVILEGES;
