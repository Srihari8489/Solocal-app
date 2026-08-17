-- SouLocal Database Schema for MySQL

CREATE DATABASE IF NOT EXISTS `soulocal` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `soulocal`;

-- Device Tokens Table (Section 27)
CREATE TABLE IF NOT EXISTS `device_tokens` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `token` VARCHAR(512) NOT NULL UNIQUE,
  `device_type` VARCHAR(50) DEFAULT 'android',
  `user_id` VARCHAR(100) DEFAULT 'default_customer',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Orders Table
CREATE TABLE IF NOT EXISTS `orders` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` VARCHAR(50) NOT NULL UNIQUE,
  `customer_name` VARCHAR(150),
  `customer_phone` VARCHAR(30),
  `delivery_address` TEXT,
  `landmark` VARCHAR(255),
  `delivery_instructions` TEXT,
  `payment_method` VARCHAR(50),
  `store_id` VARCHAR(50),
  `store_name` VARCHAR(150),
  `items_json` LONGTEXT,
  `subtotal` DECIMAL(10,2) DEFAULT 0.00,
  `product_discount` DECIMAL(10,2) DEFAULT 0.00,
  `coupon_code` VARCHAR(50),
  `coupon_discount` DECIMAL(10,2) DEFAULT 0.00,
  `delivery_charge` DECIMAL(10,2) DEFAULT 0.00,
  `delivery_tip` DECIMAL(10,2) DEFAULT 0.00,
  `final_total` DECIMAL(10,2) DEFAULT 0.00,
  `status` VARCHAR(50) NOT NULL,
  `expected_delivery` VARCHAR(100),
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Order Status History Table
CREATE TABLE IF NOT EXISTS `order_status_history` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` VARCHAR(50) NOT NULL,
  `status` VARCHAR(50) NOT NULL,
  `note` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
