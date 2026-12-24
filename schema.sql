-- ====================================================================
-- HOSTINGER MYSQL ENTERPRISE LOGISTICS & OPERATIONAL DATABASE SCHEMA
-- For PT Anugrah Kemasan Kreatif (PT AKK Logistics Banyuwangi DC)
-- Engine: MySQL / MariaDB (Importable via Hostinger phpMyAdmin)
-- ====================================================================

-- NON-DESTRUCTIVE: this file never DROPs or TRUNCATEs application tables.
SET FOREIGN_KEY_CHECKS = 0;

-- 1. USERS & PROFILES (Authentication & Role Based Access Control)
CREATE TABLE IF NOT EXISTS `users` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `email` VARCHAR(191) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `full_name` VARCHAR(255) NOT NULL,
  `role` VARCHAR(50) NOT NULL DEFAULT 'unassigned',
  `department` VARCHAR(100) DEFAULT 'Logistics Operations',
  `phone` VARCHAR(50) NULL,
  `status` VARCHAR(20) DEFAULT 'pending',
  `approved_at` DATETIME NULL,
  `approved_by` VARCHAR(191) NULL,
  `notes` TEXT NULL,
  `permissions_json` JSON NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. FLEETS (Armada Kendaraan Operasional)
CREATE TABLE IF NOT EXISTS `fleets` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `plate_number` VARCHAR(30) NOT NULL UNIQUE,
  `vehicle_type` VARCHAR(100) NOT NULL, -- 'Pick Up Box', 'Engkel STD', 'Engkel Long', 'Double STD'
  `tonnage_capacity` DECIMAL(5,2) NOT NULL DEFAULT 0.00, -- metric tons
  `current_tonnage` DECIMAL(5,2) DEFAULT 0.00,
  `status` ENUM('available', 'on-duty', 'maintenance') DEFAULT 'available',
  `gps_imei` VARCHAR(100) NULL,
  `fuel_level_percent` INT DEFAULT 100,
  `odometer_km` INT DEFAULT 0,
  `year` INT DEFAULT 2024,
  `last_maintenance` DATE NULL,
  `payload_json` JSON NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. CREWS (Supir dan Helper / Kernet)
CREATE TABLE IF NOT EXISTS `crews` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `name` VARCHAR(191) NOT NULL,
  `phone` VARCHAR(50) NOT NULL,
  `role` VARCHAR(50) NOT NULL, -- 'Driver Utama', 'Driver Cadangan', 'Kernet / Helper'
  `license_number` VARCHAR(100) NOT NULL,
  `license_type` VARCHAR(50) NOT NULL, -- 'SIM B2 Umum', 'SIM B1 Umum', 'SIM A'
  `status` ENUM('available', 'on-duty', 'off') DEFAULT 'available',
  `trips_completed` INT DEFAULT 0,
  `rating` DECIMAL(3,2) DEFAULT 5.00,
  `payload_json` JSON NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. STORES (Toko Retail & Outlet Pelanggan)
CREATE TABLE IF NOT EXISTS `stores` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `store_code` VARCHAR(50) NOT NULL UNIQUE,
  `store_name` VARCHAR(191) NOT NULL,
  `island` VARCHAR(100) NOT NULL, -- 'Jawa', 'Bali & Nusa Tenggara', 'Sumatera', etc.
  `province` VARCHAR(100) NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `address` TEXT NOT NULL,
  `latitude` DECIMAL(10, 8) NOT NULL,
  `longitude` DECIMAL(11, 8) NOT NULL,
  `contact_person` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(50) NOT NULL,
  `delivery_window` VARCHAR(50) DEFAULT '08:00 - 17:00',
  `store_category` VARCHAR(50) DEFAULT 'Supermarket',
  `payload_json` JSON NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. SCHEDULES (Jadwal Pengiriman & Penugasan Logistik)
CREATE TABLE IF NOT EXISTS `schedules` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `tracking_number` VARCHAR(100) NOT NULL UNIQUE,
  `origin_name` VARCHAR(191) DEFAULT 'Gudang Pusat Banyuwangi DC',
  `origin_latitude` DECIMAL(10, 8) DEFAULT -8.19060000,
  `origin_longitude` DECIMAL(11, 8) DEFAULT 114.37080000,
  `store_id` VARCHAR(64) NULL,
  `fleet_id` VARCHAR(64) NULL,
  `crew_id` VARCHAR(64) NULL,
  `crew_helper_id` VARCHAR(64) NULL,
  `crew_helper2_id` VARCHAR(64) NULL,
  `status` VARCHAR(30) DEFAULT 'scheduled',
  `departure_date` DATETIME NOT NULL,
  `estimated_arrival` DATETIME NOT NULL,
  `actual_arrival` DATETIME NULL,
  `cargo_description` TEXT NOT NULL,
  `cargo_weight_ton` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `is_inter_island` TINYINT(1) DEFAULT 0,
  `ferry_booking_code` VARCHAR(100) NULL,
  `transit_port` VARCHAR(100) NULL,
  `notes` TEXT NULL,
  `payload_json` JSON NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`store_id`) REFERENCES `stores`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`fleet_id`) REFERENCES `fleets`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`crew_id`) REFERENCES `crews`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. TRACKING_LOGS (Historis GPS & Tracking Operations)
CREATE TABLE IF NOT EXISTS `tracking_logs` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `schedule_id` VARCHAR(64) NOT NULL,
  `timestamp` DATETIME NOT NULL,
  `latitude` DECIMAL(10, 8) NOT NULL,
  `longitude` DECIMAL(11, 8) NOT NULL,
  `speed` DECIMAL(5, 2) DEFAULT 0.00,
  `engine_status` ENUM('RUNNING', 'STOP', 'IDLE') DEFAULT 'IDLE',
  `location_name` VARCHAR(255) NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`schedule_id`) REFERENCES `schedules`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. DATABRIDGE_SYNC_LOGS (Google Sheets & External API Sync Audit)
CREATE TABLE IF NOT EXISTS `databridge_sync_logs` (
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `timestamp` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `status` ENUM('success', 'warning', 'error', 'in_progress') DEFAULT 'success',
  `source_type` VARCHAR(100) DEFAULT 'google_sheets_api',
  `sheet_name` VARCHAR(100) NULL,
  `stores_count` INT DEFAULT 0,
  `schedules_count` INT DEFAULT 0,
  `fleets_count` INT DEFAULT 0,
  `crews_count` INT DEFAULT 0,
  `details` JSON NULL,
  `message` TEXT NULL,
  `duration_ms` INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. SPARE_PARTS (Inventaris & Stok Bengkel)
CREATE TABLE IF NOT EXISTS `spare_parts` (
  `payload_json` LONGTEXT NULL,
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `code` VARCHAR(50) NOT NULL UNIQUE,
  `name` VARCHAR(191) NOT NULL,
  `category` VARCHAR(100) NOT NULL,
  `stock` INT DEFAULT 0,
  `min_stock` INT DEFAULT 5,
  `unit_price` DECIMAL(12,2) DEFAULT 0.00,
  `supplier` VARCHAR(191) NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. FUEL_LOGS (Pencatatan Klaim BBM & Efisiensi)
CREATE TABLE IF NOT EXISTS `fuel_logs` (
  `payload_json` LONGTEXT NULL,
  `id` VARCHAR(64) NOT NULL PRIMARY KEY,
  `fleet_id` VARCHAR(64) NOT NULL,
  `driver_name` VARCHAR(191) NOT NULL,
  `fuel_liters` DECIMAL(8,2) NOT NULL,
  `cost_rupiah` DECIMAL(12,2) NOT NULL,
  `odometer_km` INT NOT NULL,
  `spbu_location` VARCHAR(191) NOT NULL,
  `logged_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`fleet_id`) REFERENCES `fleets`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- 10. APP_STATE (Snapshot JSON persisten untuk data kompleks UI seperti jadwal mingguan)
CREATE TABLE IF NOT EXISTS `app_state` (
  `state_key` VARCHAR(100) NOT NULL PRIMARY KEY,
  `state_json` JSON NOT NULL,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. ATTENDANCE (Presensi driver/helper)
CREATE TABLE IF NOT EXISTS `attendance` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `crew_id` VARCHAR(64) NOT NULL,
  `date` DATE NOT NULL,
  `status` VARCHAR(30) NOT NULL DEFAULT 'present',
  `reason` TEXT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_attendance_crew_date` (`crew_id`, `date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ====================================================================
-- SAFE UPGRADE FOR AN EARLIER HOSTINGER SCHEMA (NO DROP / NO TRUNCATE)
-- ====================================================================
-- Hostinger Web/Cloud uses MariaDB, which supports ADD COLUMN IF NOT EXISTS.
ALTER TABLE `users` MODIFY COLUMN `role` VARCHAR(50) NOT NULL DEFAULT 'unassigned';
ALTER TABLE `users` MODIFY COLUMN `status` VARCHAR(20) NOT NULL DEFAULT 'pending';
ALTER TABLE `users` ADD COLUMN IF NOT EXISTS `approved_at` DATETIME NULL AFTER `status`;
ALTER TABLE `users` ADD COLUMN IF NOT EXISTS `approved_by` VARCHAR(191) NULL AFTER `approved_at`;
ALTER TABLE `users` ADD COLUMN IF NOT EXISTS `notes` TEXT NULL AFTER `approved_by`;
ALTER TABLE `users` ADD COLUMN IF NOT EXISTS `permissions_json` JSON NULL AFTER `notes`;

ALTER TABLE `fleets` ADD COLUMN IF NOT EXISTS `payload_json` JSON NULL AFTER `last_maintenance`;
ALTER TABLE `crews` ADD COLUMN IF NOT EXISTS `payload_json` JSON NULL AFTER `rating`;
ALTER TABLE `stores` ADD COLUMN IF NOT EXISTS `payload_json` JSON NULL AFTER `store_category`;
ALTER TABLE `schedules` MODIFY COLUMN `status` VARCHAR(30) NOT NULL DEFAULT 'scheduled';
ALTER TABLE `schedules` ADD COLUMN IF NOT EXISTS `crew_helper_id` VARCHAR(64) NULL AFTER `crew_id`;
ALTER TABLE `schedules` ADD COLUMN IF NOT EXISTS `crew_helper2_id` VARCHAR(64) NULL AFTER `crew_helper_id`;
ALTER TABLE `schedules` ADD COLUMN IF NOT EXISTS `payload_json` JSON NULL AFTER `notes`;

-- ====================================================================
-- BOOTSTRAP USER POLICY (TANPA SEED DATA OPERASIONAL)
-- ====================================================================

-- USERS TIDAK DI-SEED DENGAN PASSWORD DEFAULT.
-- Database existing tetap dipertahankan. Untuk database baru, aplikasi membuat Super Admin awal
-- hanya jika BOOTSTRAP_ADMIN_EMAIL + BOOTSTRAP_ADMIN_PASSWORD diisi pada Environment Variables Hostinger.
-- Setelah login pertama berhasil, hapus BOOTSTRAP_ADMIN_PASSWORD dari Environment Variables.

-- ====================================================================
-- PRODUCTION DATA POLICY
-- ====================================================================
-- Tidak ada seed Armada, Crew, Toko, atau Jadwal pada schema produksi.
-- Data operasional harus berasal dari input/import yang benar di aplikasi.
-- Ini mencegah data contoh/demo tampil seolah-olah data nyata setelah deploy.
-- Super Admin pertama tetap dibuat oleh server melalui BOOTSTRAP_ADMIN_* ENV.


-- ====================================================================
-- RELATIONAL TABLES: MAPPING NAMA SALES & VALIDASI FAKTUR PENGIRIMAN
-- ====================================================================
CREATE TABLE IF NOT EXISTS `sales_mappings` (
  `id` VARCHAR(64) NOT NULL,
  `user_id` VARCHAR(64) NOT NULL,
  `user_full_name` VARCHAR(150) NOT NULL,
  `user_phone` VARCHAR(40) NULL,
  `master_sales_name_1` VARCHAR(150) NOT NULL,
  `master_sales_name_2` VARCHAR(150) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `idx_sales_mappings_user` (`user_id`),
  INDEX `idx_sales_mappings_m1` (`master_sales_name_1`),
  INDEX `idx_sales_mappings_m2` (`master_sales_name_2`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `invoice_validations` (
  `wa_notified_at` DATETIME NULL,
  `invoice_category` VARCHAR(24) NOT NULL DEFAULT 'ARGO',
  `id` VARCHAR(64) NOT NULL,
  `no_invoice` VARCHAR(64) NOT NULL,
  `invoice_date` DATE NULL,
  `delivery_date` DATE NOT NULL,
  `customer_name` VARCHAR(200) NOT NULL,
  `area_name` VARCHAR(120) NULL,
  `payment_category` VARCHAR(20) NOT NULL DEFAULT 'TEMPO',
  `nominal_tagihan` DECIMAL(15,2) NOT NULL DEFAULT 0,
  `item_summary` TEXT NULL,
  `master_sales_name` VARCHAR(150) NOT NULL,
  `sales_user_id` VARCHAR(64) NULL,
  `sales_name` VARCHAR(150) NULL,
  `sales_whatsapp` VARCHAR(40) NULL,
  `validation_status` VARCHAR(40) NOT NULL DEFAULT 'Menunggu Validasi',
  `validated_by` VARCHAR(150) NULL,
  `validated_at` DATETIME NULL,
  `marketing_notes` TEXT NULL,
  `line_items_json` LONGTEXT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoice_validations_no_date` (`no_invoice`, `delivery_date`),
  INDEX `idx_inv_val_delivery` (`delivery_date`),
  INDEX `idx_inv_val_master_sales` (`master_sales_name`),
  INDEX `idx_inv_val_sales_user` (`sales_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `invoice_validation_items` (
  `id` VARCHAR(64) NOT NULL,
  `invoice_id` VARCHAR(64) NOT NULL,
  `no_invoice` VARCHAR(64) NOT NULL,
  `keterangan_barang` VARCHAR(255) NOT NULL,
  `kts_faktur` DECIMAL(12,2) NOT NULL DEFAULT 1,
  `satuan` VARCHAR(24) NOT NULL DEFAULT 'PAK',
  `harga_satuan` DECIMAL(15,2) NOT NULL DEFAULT 0,
  `persen_diskon` DECIMAL(6,2) NOT NULL DEFAULT 0,
  `total_harga` DECIMAL(15,2) NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `idx_inv_items_invoice` (`invoice_id`),
  INDEX `idx_inv_items_no` (`no_invoice`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `item_discrepancies` (
  `id` VARCHAR(160) NOT NULL,
  `report_date` DATE NOT NULL,
  `cabang_id` VARCHAR(64) NOT NULL DEFAULT 'cab-banyuwangi',
  `category` VARCHAR(40) NOT NULL,
  `driver_id` VARCHAR(64) NULL,
  `driver_name` VARCHAR(150) NULL,
  `helper_name` VARCHAR(150) NULL,
  `plate_number` VARCHAR(40) NULL,
  `fleet_initial_code` VARCHAR(40) NULL,
  `area_name` VARCHAR(160) NULL,
  `customer_outlet_name` VARCHAR(255) NULL,
  `invoice_number` VARCHAR(100) NULL,
  `issue_item_code` VARCHAR(100) NULL,
  `issue_item_name` VARCHAR(255) NULL,
  `issue_qty` VARCHAR(80) NULL,
  `issue_item_unit` VARCHAR(40) NULL,
  `notes` TEXT NULL,
  `status` VARCHAR(40) NOT NULL DEFAULT 'pending',
  `validation_decision` VARCHAR(40) NULL,
  `validation_note` TEXT NULL,
  `validated_by` VARCHAR(120) NULL,
  `validated_at` DATETIME NULL,
  `purchasing_validation_status` VARCHAR(50) NOT NULL DEFAULT 'pending',
  `purchasing_return_type` VARCHAR(50) NULL,
  `return_invoice_number` VARCHAR(100) NULL,
  `purchasing_validated_by` VARCHAR(120) NULL,
  `purchasing_validated_at` DATETIME NULL,
  `purchasing_notes` TEXT NULL,
  `payload_json` LONGTEXT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `idx_item_disc_date_cat` (`report_date`, `category`),
  INDEX `idx_item_disc_status` (`status`),
  INDEX `idx_item_disc_purchasing` (`purchasing_validation_status`, `purchasing_return_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `unpaid_invoices` (
  `id` VARCHAR(128) NOT NULL,
  `period_month` VARCHAR(7) NOT NULL,
  `branch` VARCHAR(191) NULL,
  `upload_date` DATE NOT NULL,
  `nama_kota` VARCHAR(120) NOT NULL DEFAULT '-',
  `nama_pelanggan` VARCHAR(200) NOT NULL,
  `no_faktur` VARCHAR(100) NOT NULL,
  `tgl_faktur` DATE NULL,
  `jatuh_tempo` DATE NULL,
  `nilai_faktur` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `jumlah_retur` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `terutang` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `limit_pelanggan` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `keterangan` TEXT NULL,
  `nama_penjual` VARCHAR(150) NOT NULL DEFAULT '-',
  `uploaded_by` VARCHAR(150) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_unpaid_branch_daily` (`branch`, `upload_date`, `period_month`, `no_faktur`),
  INDEX `idx_unpaid_branch_period` (`branch`, `period_month`),
  INDEX `idx_unpaid_period_month` (`period_month`),
  INDEX `idx_unpaid_upload_date` (`upload_date`),
  INDEX `idx_unpaid_jatuh_tempo` (`jatuh_tempo`),
  INDEX `idx_unpaid_pelanggan` (`nama_pelanggan`),
  INDEX `idx_unpaid_kota_penjual` (`nama_kota`, `nama_penjual`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `overdue_receivables` (
  `branch` VARCHAR(64) NULL,
  `id` VARCHAR(128) NOT NULL,
  `period_date` DATE NOT NULL,
  `period_month` VARCHAR(7) NOT NULL,
  `nama_pelanggan` VARCHAR(200) NOT NULL,
  `no_faktur` VARCHAR(100) NOT NULL,
  `tgl_faktur` DATE NULL,
  `net_days` INT NOT NULL DEFAULT 0,
  `net_category` VARCHAR(32) NOT NULL DEFAULT 'C.O.D.',
  `jatuh_tempo` DATE NULL,
  `total_faktur` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `jumlah_pembayaran` DECIMAL(16,2) NOT NULL DEFAULT 0,
  `tgl_terima_payment` DATE NULL,
  `umur_jt_hari` INT NOT NULL DEFAULT 0,
  `status_faktur` VARCHAR(32) NOT NULL DEFAULT 'SESUAI',
  `uploaded_by` VARCHAR(150) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_overdue_branch_daily` (`branch`, `period_date`, `period_month`, `no_faktur`),
  INDEX `idx_overdue_period` (`period_date`, `period_month`),
  INDEX `idx_overdue_pelanggan` (`nama_pelanggan`),
  INDEX `idx_overdue_status_net` (`status_faktur`, `net_category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- Executive Operations Hub: additive migration; run in configured database.
CREATE TABLE IF NOT EXISTS `ops_sop_audits` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `branch` VARCHAR(191) NULL,
  `department` VARCHAR(80) NULL,
  `document` VARCHAR(255) NULL,
  `period` CHAR(7) NULL,
  `status` VARCHAR(40) NULL,
  `score` DECIMAL(5,2) NULL,
  `notes` TEXT NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `ops_capa_actions` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `branch` VARCHAR(191) NULL,
  `department` VARCHAR(80) NULL,
  `finding` TEXT NULL,
  `root_cause` TEXT NULL,
  `action_plan` TEXT NULL,
  `pic` VARCHAR(191) NULL,
  `deadline` DATE NULL,
  `status` VARCHAR(40) NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Validasi Limit & Tempo: existing canonical table, preserve historical requests.
-- If this table already exists with missing columns, run database/credit_limit_tempo_repair.sql separately with DDL privileges.
CREATE TABLE IF NOT EXISTS `customer_limit_tempo_requests` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `customer` VARCHAR(191) NULL,
  `branch` VARCHAR(191) NULL,
  `sales` VARCHAR(191) NULL,
  `current_limit` DECIMAL(18,2) NULL,
  `current_days` INT NULL,
  `requested_limit` DECIMAL(18,2) NULL,
  `requested_days` INT NULL,
  `reason` TEXT NULL,
  `status` VARCHAR(40) NULL,
  `decision_note` TEXT NULL,
  `approved_limit` DECIMAL(18,2) NULL,
  `approved_days` INT NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `warehouse_stock_opname` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `sku` VARCHAR(191) NULL,
  `branch` VARCHAR(191) NULL,
  `period` CHAR(7) NULL,
  `warehouse` VARCHAR(80) NULL,
  `system_qty` DECIMAL(18,2) NULL,
  `physical_qty` DECIMAL(18,2) NULL,
  `unit_cost` DECIMAL(18,2) NULL,
  `status` VARCHAR(40) NULL,
  `notes` TEXT NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `warehouse_slow_moving_actions` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `sku` VARCHAR(191) NULL,
  `branch` VARCHAR(191) NULL,
  `stock_qty` DECIMAL(18,2) NULL,
  `age_days` INT NULL,
  `action_plan` TEXT NULL,
  `progress` DECIMAL(5,2) NULL,
  `status` VARCHAR(40) NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `ops_expense_overtime_logs` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `expense_date` DATE NULL,
  `category` VARCHAR(80) NULL,
  `branch` VARCHAR(191) NULL,
  `budget` DECIMAL(18,2) NULL,
  `actual` DECIMAL(18,2) NULL,
  `notes` TEXT NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `ops_moment_targets` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `branch` VARCHAR(191) NULL,
  `event_id` VARCHAR(191) NULL,
  `sku` VARCHAR(191) NULL,
  `target_stock` DECIMAL(18,2) NULL,
  `target_revenue` DECIMAL(18,2) NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `ops_customer_impact` (
  `id` CHAR(36) NOT NULL PRIMARY KEY,
  `branch` VARCHAR(191) NULL,
  `report_id` VARCHAR(191) NULL,
  `impact` TINYINT NULL,
  `notes` TEXT NULL,
  `created_by` VARCHAR(64) NOT NULL,
  `updated_by` VARCHAR(64) NOT NULL,
  `authorized_by` VARCHAR(64) NULL,
  `authorized_at` DATETIME NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS customer_credit_limit_history (
  id CHAR(36) NOT NULL PRIMARY KEY,
  request_id CHAR(36) NOT NULL,
  customer_id VARCHAR(191) NOT NULL,
  branch VARCHAR(191) NOT NULL,
  old_limit DECIMAL(18,2) NOT NULL,
  old_days INT NOT NULL,
  new_limit DECIMAL(18,2) NOT NULL,
  new_days INT NOT NULL,
  authorized_by VARCHAR(64) NOT NULL,
  authorized_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  decision_note TEXT NOT NULL,
  UNIQUE KEY uq_credit_request (request_id),
  INDEX idx_credit_customer (customer_id, authorized_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS purchase_calendar_events (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        title VARCHAR(191) NOT NULL,
        start_date DATE NOT NULL,
        end_date DATE NOT NULL,
        category VARCHAR(64) NOT NULL DEFAULT 'Moment Tahunan',
        notes TEXT NULL,
        po_status ENUM('belum_po', 'sebagian_po', 'sudah_po') NOT NULL DEFAULT 'belum_po',
        created_by VARCHAR(150) NULL,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_pce_dates (start_date, end_date),
        INDEX idx_pce_status (po_status)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS purchase_calendar_items (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        event_id VARCHAR(64) NOT NULL,
        moment_id VARCHAR(191) NULL,
        item_name VARCHAR(255) NOT NULL,
        specification VARCHAR(255) NULL,
        target_qty VARCHAR(100) NULL,
        supplier_name VARCHAR(191) NULL,
        is_ordered TINYINT(1) NOT NULL DEFAULT 0,
        ordered_at DATETIME NULL,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_pci_event (event_id),
        INDEX idx_purchase_moment (moment_id),
        CONSTRAINT fk_pci_event FOREIGN KEY (event_id) REFERENCES purchase_calendar_events(id) ON DELETE CASCADE
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Runtime tables previously initialized only from server.ts.
CREATE TABLE IF NOT EXISTS scanned_documents (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        document_type VARCHAR(64) NOT NULL,
        document_number VARCHAR(128) NOT NULL,
        doc_date VARCHAR(32) NULL,
        vehicle_plate VARCHAR(32) NULL,
        driver_name VARCHAR(191) NULL,
        status VARCHAR(32) DEFAULT 'pending_review',
        payload_json LONGTEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fleet_maintenance_costs (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        fleet_id VARCHAR(64) NOT NULL,
        plate_number VARCHAR(32) NOT NULL,
        service_date DATE NOT NULL,
        category VARCHAR(64) NOT NULL,
        work_title VARCHAR(255) NOT NULL,
        workshop_name VARCHAR(191) NOT NULL,
        odometer_km INT DEFAULT 0,
        parts_cost DECIMAL(14,2) DEFAULT 0.00,
        labor_cost DECIMAL(14,2) DEFAULT 0.00,
        other_cost DECIMAL(14,2) DEFAULT 0.00,
        total_cost DECIMAL(14,2) DEFAULT 0.00,
        payment_status VARCHAR(64) DEFAULT 'Lunas',
        payload_json LONGTEXT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_fmc_fleet_date (fleet_id, service_date)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wms_surat_jalan (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        no_do VARCHAR(100) NOT NULL UNIQUE,
        tanggal DATE NOT NULL,
        customer VARCHAR(191) NOT NULL,
        status ENUM('OPEN', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'OPEN',
        total_qty INT NOT NULL DEFAULT 0,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_wms_sj_no_do (no_do),
        INDEX idx_wms_sj_status (status)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wms_item_muat (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        surat_jalan_id BIGINT UNSIGNED NOT NULL,
        kode_unik_kemasan VARCHAR(120) NOT NULL,
        nama_barang VARCHAR(255) NOT NULL,
        status_muat ENUM('PENDING', 'LOADED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_wms_item_lookup (kode_unik_kemasan, surat_jalan_id, status_muat),
        CONSTRAINT fk_wms_item_sj FOREIGN KEY (surat_jalan_id) REFERENCES wms_surat_jalan(id) ON DELETE CASCADE
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wms_scan_logs (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        item_id BIGINT UNSIGNED NULL,
        no_do VARCHAR(100) NOT NULL,
        gate_id VARCHAR(50) NOT NULL,
        scan_method ENUM('visual_yolo_ocr', 'rfid_manual') NOT NULL DEFAULT 'visual_yolo_ocr',
        confidence_score DECIMAL(5,4) NOT NULL DEFAULT 0.9500,
        foto_path VARCHAR(255) NULL,
        scanned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_wms_logs_no_do (no_do, scanned_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wms_database_barang (
        id VARCHAR(96) NOT NULL PRIMARY KEY,
        order_index INT NOT NULL DEFAULT 0,
        no_barang VARCHAR(100) NOT NULL,
        deskripsi_barang VARCHAR(500) NOT NULL,
        unit1 VARCHAR(50) DEFAULT 'Pcs',
        unit2 VARCHAR(50) DEFAULT '',
        unit3 VARCHAR(50) DEFAULT '',
        rasio2 VARCHAR(50) DEFAULT '0',
        rasio3 VARCHAR(50) DEFAULT '0',
        panjang_cm DECIMAL(10,2) DEFAULT 0.00,
        lebar_cm DECIMAL(10,2) DEFAULT 0.00,
        tinggi_cm DECIMAL(10,2) DEFAULT 0.00,
        vol_m3 DECIMAL(12,4) DEFAULT 0.0000,
        berat_kg DECIMAL(10,2) DEFAULT 0.00,
        dokumentasi_url LONGTEXT NULL,
        dokumentasi_urls_json LONGTEXT NULL,
        payload_json LONGTEXT NULL,
        updated_at VARCHAR(32) NULL,
        INDEX idx_wms_db_barang_order (order_index),
        INDEX idx_wms_db_barang_code (no_barang)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sessions (
        session_id_hash VARCHAR(64) NOT NULL PRIMARY KEY,
        user_id VARCHAR(64) NOT NULL,
        ip_address VARCHAR(64) NULL,
        user_agent VARCHAR(500) NULL,
        expires_at DATETIME NOT NULL,
        revoked_at DATETIME NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        last_seen_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_sessions_user (user_id, revoked_at, expires_at),
        INDEX idx_sessions_expires (expires_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS portal_schedule_validations (
        id VARCHAR(80) NOT NULL PRIMARY KEY,
        validation_date DATE NOT NULL,
        branch_id VARCHAR(64) NOT NULL DEFAULT 'all',
        cocok_count INT NOT NULL DEFAULT 0,
        tidak_cocok_count INT NOT NULL DEFAULT 0,
        total_count INT NOT NULL DEFAULT 0,
        rows_json LONGTEXT NOT NULL,
        validated_by VARCHAR(120) NULL,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_portal_val_date (validation_date, branch_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS gps_live_trips (
        id VARCHAR(96) NOT NULL PRIMARY KEY,
        trip_date DATE NOT NULL,
        branch_id VARCHAR(64) NOT NULL DEFAULT 'cab-banyuwangi',
        fleet_id VARCHAR(64) NULL,
        plate_number VARCHAR(32) NOT NULL,
        initial_code VARCHAR(32) NULL,
        vehicle_type VARCHAR(64) NULL,
        driver_name VARCHAR(120) NOT NULL,
        helper1_name VARCHAR(120) NULL,
        helper2_name VARCHAR(120) NULL,
        area_name VARCHAR(160) NOT NULL,
        status ENUM('active', 'completed') NOT NULL DEFAULT 'active',
        started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        ended_at DATETIME NULL,
        current_lat DECIMAL(10,6) NULL,
        current_lng DECIMAL(10,6) NULL,
        points_json LONGTEXT NOT NULL,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_gps_trips_date_status (trip_date, status)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS delivery_schedules (
        schedule_id VARCHAR(64) NOT NULL PRIMARY KEY,
        po_code VARCHAR(100) NULL,
        cabang_id VARCHAR(64) NOT NULL,
        schedule_date DATE NOT NULL,
        driver_id VARCHAR(64) NULL,
        driver_name VARCHAR(150) NULL,
        helper_id VARCHAR(64) NULL,
        helper_name VARCHAR(150) NULL,
        fleet_id VARCHAR(64) NULL,
        fleet_code_snapshot VARCHAR(80) NULL,
        plate_number_snapshot VARCHAR(40) NULL,
        area_tujuan VARCHAR(255) NULL,
        target_depart_time VARCHAR(16) DEFAULT '07:30',
        km_awal VARCHAR(32) NULL,
        km_akhir VARCHAR(32) NULL,
        trip_status VARCHAR(32) NOT NULL DEFAULT 'scheduled',
        actual_departure DATETIME NULL,
        actual_arrival DATETIME NULL,
        inspection_done TINYINT(1) NOT NULL DEFAULT 0,
        waybill_validated TINYINT(1) NOT NULL DEFAULT 0,
        has_photo TINYINT(1) NOT NULL DEFAULT 0,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_delivery_schedules_date_branch_crew (schedule_date, cabang_id, driver_id, helper_id),
        INDEX idx_delivery_schedules_status_date (trip_status, schedule_date)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS password_reset_tokens (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        user_id VARCHAR(64) NOT NULL,
        otp_hash VARCHAR(128) NOT NULL,
        target_phone VARCHAR(32) NOT NULL,
        attempts INT NOT NULL DEFAULT 0,
        expires_at DATETIME NOT NULL,
        used_at DATETIME NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_prt_user_active (user_id, used_at, expires_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS official_fuel_stations (
        id VARCHAR(64) NOT NULL PRIMARY KEY,
        station_key VARCHAR(64) NOT NULL UNIQUE,
        station_name VARCHAR(191) NOT NULL,
        latitude DECIMAL(10,7) NOT NULL,
        longitude DECIMAL(10,7) NOT NULL,
        google_maps_url VARCHAR(512) NOT NULL,
        geofence_radius_meters INT NOT NULL DEFAULT 250,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS spare_part_usages (
          id VARCHAR(64) NOT NULL PRIMARY KEY,
          spare_part_id VARCHAR(64) NOT NULL,
          fleet_id VARCHAR(64) NOT NULL,
          quantity INT NOT NULL DEFAULT 1,
          usage_date VARCHAR(32) NOT NULL,
          payload_json LONGTEXT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          INDEX idx_spu_part (spare_part_id),
          INDEX idx_spu_fleet (fleet_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS marketing_slow_moving_items (
 id VARCHAR(64) PRIMARY KEY, branch VARCHAR(64) NOT NULL, item_no VARCHAR(191) NOT NULL, description VARCHAR(512) NOT NULL, unit VARCHAR(64) NOT NULL,
 opening_qty DECIMAL(18,4) NOT NULL, incoming_qty DECIMAL(18,4) NOT NULL, outgoing_qty DECIMAL(18,4) NOT NULL, quantity DECIMAL(18,4) NOT NULL, unit_price DECIMAL(18,2) NOT NULL,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, UNIQUE KEY uq_slow_item (branch,item_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS marketing_slow_moving_promos (
 id VARCHAR(64) PRIMARY KEY, item_id VARCHAR(64) NOT NULL, promo_type VARCHAR(32) NOT NULL, offer VARCHAR(512) NOT NULL, target_qty DECIMAL(18,4) NOT NULL, start_date DATE NOT NULL, end_date DATE NOT NULL, notes TEXT,
 status ENUM('Diajukan','Disetujui','Ditolak') NOT NULL DEFAULT 'Diajukan', initial_qty DECIMAL(18,4) NOT NULL, sold_qty DECIMAL(18,4) NOT NULL DEFAULT 0, revenue DECIMAL(18,2) NOT NULL DEFAULT 0, remaining_qty DECIMAL(18,4) NULL,
 submitted_by VARCHAR(191) NOT NULL, decided_by VARCHAR(191) NULL, decision_note TEXT, evaluated_by VARCHAR(191) NULL, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_slow_promo_item FOREIGN KEY (item_id) REFERENCES marketing_slow_moving_items(id) ON DELETE RESTRICT, INDEX idx_slow_promo_item (item_id,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE IF NOT EXISTS sales_daily_tovoro_logs (
 id VARCHAR(64) PRIMARY KEY, branch VARCHAR(64) NOT NULL, sales_name VARCHAR(150) NOT NULL, log_date DATE NOT NULL,
 day_status VARCHAR(24) NOT NULL DEFAULT 'KERJA', area VARCHAR(255) NOT NULL DEFAULT '', customer_count INT UNSIGNED NOT NULL DEFAULT 0,
 target_orders INT UNSIGNED NOT NULL DEFAULT 0, visits INT UNSIGNED NOT NULL DEFAULT 0, rov INT UNSIGNED NOT NULL DEFAULT 0, roc INT UNSIGNED NOT NULL DEFAULT 0,
 other_count INT UNSIGNED NOT NULL DEFAULT 0, other_area VARCHAR(255) NOT NULL DEFAULT '', other_customers TEXT, last_so TIME NULL, notes TEXT,
 updated_by VARCHAR(64) NOT NULL, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE KEY uq_sales_daily (branch,sales_name,log_date), INDEX idx_sales_daily_date (branch,log_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE IF NOT EXISTS finance_marketing_travel (
 id VARCHAR(64) PRIMARY KEY, branch VARCHAR(64) NOT NULL, expense_date DATE NOT NULL,
 person VARCHAR(191) NOT NULL, area VARCHAR(255) NOT NULL, vehicle VARCHAR(191) NOT NULL DEFAULT '', plate VARCHAR(64) NOT NULL DEFAULT '', helper VARCHAR(191) NOT NULL DEFAULT '', schedule_ref VARCHAR(191) NOT NULL DEFAULT '',
 fuel DECIMAL(18,2) NOT NULL DEFAULT 0, hotel DECIMAL(18,2) NOT NULL DEFAULT 0, meal DECIMAL(18,2) NOT NULL DEFAULT 0, toll DECIMAL(18,2) NOT NULL DEFAULT 0,
 notes TEXT, proof_name VARCHAR(255) NULL, proof_mime VARCHAR(64) NULL, proof_data MEDIUMBLOB NULL,
 status ENUM('Menunggu','Disetujui','Ditolak') NOT NULL DEFAULT 'Menunggu', created_by VARCHAR(191) NOT NULL, validated_by VARCHAR(191) NULL, validated_at DATETIME NULL, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 INDEX idx_cost_branch_date (branch,expense_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS finance_fleet_delivery_cost (
 id VARCHAR(64) PRIMARY KEY, branch VARCHAR(64) NOT NULL, expense_date DATE NOT NULL,
 person VARCHAR(191) NOT NULL, area VARCHAR(255) NOT NULL, vehicle VARCHAR(191) NOT NULL DEFAULT '', plate VARCHAR(64) NOT NULL DEFAULT '', helper VARCHAR(191) NOT NULL DEFAULT '', schedule_ref VARCHAR(191) NOT NULL DEFAULT '',
 toll DECIMAL(18,2) NOT NULL DEFAULT 0, parking DECIMAL(18,2) NOT NULL DEFAULT 0, unloading DECIMAL(18,2) NOT NULL DEFAULT 0, meal DECIMAL(18,2) NOT NULL DEFAULT 0, other DECIMAL(18,2) NOT NULL DEFAULT 0, retribution DECIMAL(18,2) NOT NULL DEFAULT 0,
 notes TEXT, proof_name VARCHAR(255) NULL, proof_mime VARCHAR(64) NULL, proof_data MEDIUMBLOB NULL,
 status ENUM('Menunggu','Disetujui','Ditolak') NOT NULL DEFAULT 'Menunggu', created_by VARCHAR(191) NOT NULL, validated_by VARCHAR(191) NULL, validated_at DATETIME NULL, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 INDEX idx_cost_branch_date (branch,expense_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS accurate_cost_entries (
 id CHAR(36) PRIMARY KEY, menu_key VARCHAR(64) NOT NULL, branch VARCHAR(64) NOT NULL,
 expense_date DATE NOT NULL, source_type VARCHAR(191) NOT NULL, source_no VARCHAR(191) NOT NULL,
 account_name VARCHAR(255) NOT NULL, description TEXT NOT NULL, debit DECIMAL(18,2) NOT NULL, credit DECIMAL(18,2) NOT NULL,
 fingerprint CHAR(64) NOT NULL, created_by VARCHAR(191) NOT NULL,
 UNIQUE KEY uq_accurate_cost (menu_key,branch,fingerprint), INDEX idx_accurate_period(menu_key,branch,expense_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Absensi Tim Harian Kepala Operasional
CREATE TABLE IF NOT EXISTS ops_attendance_manual_employees (
 id VARCHAR(64) PRIMARY KEY, branch VARCHAR(64) NOT NULL, full_name VARCHAR(255) NOT NULL, department VARCHAR(64) NOT NULL, created_by VARCHAR(64) NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_attendance_employee (branch,full_name,department)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS ops_team_attendance (
 branch VARCHAR(64) NOT NULL, employee_id VARCHAR(80) NOT NULL, attendance_date DATE NOT NULL, full_name VARCHAR(255) NOT NULL, department VARCHAR(64) NOT NULL, present TINYINT(1) NOT NULL, updated_by VARCHAR(64) NOT NULL, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 PRIMARY KEY (branch,employee_id,attendance_date), INDEX idx_attendance_month (branch,attendance_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS accurate_customers (
  branch_id VARCHAR(64) NOT NULL, customer_code VARCHAR(100) NOT NULL,
  customer_name VARCHAR(255) NOT NULL, address TEXT NOT NULL, city VARCHAR(191) NOT NULL,
  credit_limit DECIMAL(18,2) NOT NULL DEFAULT 0, net_days INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (branch_id, customer_code), KEY idx_accurate_customer_name (branch_id, customer_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Executive transaction registers CP1 (non-destructive)
CREATE TABLE IF NOT EXISTS warehouse_item_movements (
 id VARCHAR(64) NOT NULL PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NOT NULL,
 movement_date DATE NOT NULL, movement_type ENUM('MASUK','KELUAR') NOT NULL,
 reference_no VARCHAR(191) NOT NULL, item_code VARCHAR(191) NOT NULL, item_name VARCHAR(255) NOT NULL, unit VARCHAR(64) NOT NULL, qty DECIMAL(18,4) NOT NULL, notes TEXT NULL,
 created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_register_branch_date (branch,movement_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS finance_cash_vouchers (
 id VARCHAR(64) NOT NULL PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NOT NULL,
 voucher_date DATE NOT NULL, voucher_type ENUM('BKM','BKK') NOT NULL,
 voucher_no VARCHAR(191) NOT NULL, account_name VARCHAR(255) NOT NULL, description TEXT NOT NULL, amount DECIMAL(18,2) NOT NULL, status ENUM('Draft','Tervalidasi') NOT NULL DEFAULT 'Draft', UNIQUE KEY uq_cash_voucher (branch,voucher_type,voucher_no),
 created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_register_branch_date (branch,voucher_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS purchasing_internal_procurements (
 id VARCHAR(64) NOT NULL PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NOT NULL,
 request_date DATE NOT NULL, request_no VARCHAR(191) NOT NULL, department VARCHAR(191) NOT NULL, item_name VARCHAR(255) NOT NULL, qty DECIMAL(18,4) NOT NULL, unit VARCHAR(64) NOT NULL, estimated_amount DECIMAL(18,2) NOT NULL, actual_amount DECIMAL(18,2) NULL, status ENUM('Diajukan','Disetujui','Selesai') NOT NULL DEFAULT 'Diajukan' ,
 created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_register_branch_date (branch,request_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- GA Asset Register
CREATE TABLE IF NOT EXISTS ga_assets (
 id VARCHAR(64) PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NULL DEFAULT NULL,
 sbu_aset VARCHAR(255) NOT NULL DEFAULT '', lokasi VARCHAR(255) NOT NULL DEFAULT '',
 nama_aset VARCHAR(255) NOT NULL, nomor_aset VARCHAR(191) NOT NULL DEFAULT '',
 nama_aset_accurate TEXT NOT NULL, sub_rak_qty TEXT NOT NULL,
 qty_text TEXT NOT NULL, qty DECIMAL(18,4) NOT NULL DEFAULT 0,
 lokasi_user VARCHAR(255) NOT NULL DEFAULT '', keterangan TEXT NOT NULL,
 foto_urls JSON NOT NULL, mutation_history JSON NOT NULL, created_by VARCHAR(64) NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 INDEX idx_ga_sbu (sbu_aset), INDEX idx_ga_lokasi (lokasi), INDEX idx_ga_number (nomor_aset)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- GA Aset 005: atomic import receipts; existing assets are not modified.
CREATE TABLE IF NOT EXISTS ga_asset_import_batches (
 id VARCHAR(64) PRIMARY KEY, created_by VARCHAR(64) NOT NULL,
 payload_hash CHAR(64) NOT NULL, mode VARCHAR(8) NOT NULL,
 inserted_count INT UNSIGNED NOT NULL DEFAULT 0, replaced_count INT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- GA Aset operational tabs (non-destructive).
CREATE TABLE IF NOT EXISTS ga_asset_loans (
 id VARCHAR(64) PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NOT NULL,
 asset_id VARCHAR(64) NOT NULL, asset_code VARCHAR(191) NOT NULL DEFAULT '', asset_name VARCHAR(255) NOT NULL,
 borrower VARCHAR(255) NOT NULL, loan_date DATE NOT NULL, due_date DATE NOT NULL, returned_date DATE NULL,
 notes TEXT NOT NULL, created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 INDEX idx_ga_loan_branch (branch,returned_date,due_date), INDEX idx_ga_loan_asset (asset_id,returned_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS ga_asset_maintenances (
 id VARCHAR(64) PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo') NOT NULL,
 asset_id VARCHAR(64) NOT NULL, asset_code VARCHAR(191) NOT NULL DEFAULT '', asset_name VARCHAR(255) NOT NULL,
 kind ENUM('Servis berkala','Perbaikan') NOT NULL, scheduled_date DATE NOT NULL, vendor VARCHAR(255) NOT NULL DEFAULT '',
 cost DECIMAL(18,2) NOT NULL DEFAULT 0, notes TEXT NOT NULL, status ENUM('Terjadwal','Menunggu','Selesai') NOT NULL,
 created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, INDEX idx_ga_maint_branch (branch,status,scheduled_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS ga_asset_opname_sessions (
 id VARCHAR(64) PRIMARY KEY, branch ENUM('Nusantara','Sidoarjo','Semua Cabang') NOT NULL, title VARCHAR(255) NOT NULL,
 start_date DATE NOT NULL, officer VARCHAR(255) NOT NULL, status ENUM('Sedang Berjalan','Selesai') NOT NULL DEFAULT 'Sedang Berjalan',
 created_by VARCHAR(64) NOT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, INDEX idx_ga_opname_branch (branch,start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS ga_asset_opname_items (
 id VARCHAR(64) PRIMARY KEY, session_id VARCHAR(64) NOT NULL, asset_id VARCHAR(64) NULL,
 asset_code VARCHAR(191) NOT NULL DEFAULT '', asset_name VARCHAR(255) NOT NULL, recorded_location VARCHAR(255) NOT NULL DEFAULT '',
 actual_location VARCHAR(255) NOT NULL DEFAULT '', actual_condition ENUM('Baik','Sangat baik','Perlu perbaikan','Rusak') NULL,
 result ENUM('Ditemukan','Belum diperiksa','Tidak ditemukan','Pindah lokasi','Belum terdaftar') NOT NULL DEFAULT 'Belum diperiksa',
 notes TEXT NOT NULL, updated_by VARCHAR(64) NULL, updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE KEY uq_ga_opname_asset (session_id,asset_id), INDEX idx_ga_opname_session (session_id,result), INDEX idx_ga_opname_history (asset_id,updated_at),
 CONSTRAINT fk_ga_opname_session FOREIGN KEY (session_id) REFERENCES ga_asset_opname_sessions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
