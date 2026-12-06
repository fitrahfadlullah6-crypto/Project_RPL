DROP TABLE IF EXISTS `reports`;
DROP TABLE IF EXISTS `chat_messages`;
DROP TABLE IF EXISTS `claims`;
DROP TABLE IF EXISTS `item_photos`;
DROP TABLE IF EXISTS `items`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `user_id` INT NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `phone_wa` VARCHAR(20) NOT NULL,
  `city_area` VARCHAR(100) NOT NULL,
  `role` ENUM('member', 'admin') NOT NULL DEFAULT 'member',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `categories` (
  `category_id` INT NOT NULL AUTO_INCREMENT,
  `category_name` VARCHAR(50) NOT NULL,
  `requires_hygiene_check` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uk_categories_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `items` (
  `item_id` INT NOT NULL AUTO_INCREMENT,
  `donor_id` INT NOT NULL,
  `category_id` INT NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `offer_type` ENUM('HIBAH', 'TERBUKA_BARTER') NOT NULL DEFAULT 'HIBAH',
  `story_description` TEXT NULL,
  `pros` TEXT NOT NULL,
  `cons` TEXT NOT NULL,
  `usage_age` VARCHAR(50) NOT NULL,
  `is_hygiene_verified` TINYINT(1) NOT NULL DEFAULT 0,
  `handover_method` ENUM('COD', 'EKSPEDISI', 'KEDUANYA') NOT NULL DEFAULT 'COD',
  `pickup_area` VARCHAR(120) NOT NULL,
  `shipping_note` TEXT NULL,
  `status` ENUM('TERSEDIA', 'DIPESAN', 'SUDAH_DIAMBIL', 'DITANGGUHKAN') NOT NULL DEFAULT 'TERSEDIA',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`item_id`),
  KEY `idx_items_donor` (`donor_id`),
  KEY `idx_items_category` (`category_id`),
  CONSTRAINT `fk_items_donor` FOREIGN KEY (`donor_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_items_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `item_photos` (
  `photo_id` INT NOT NULL AUTO_INCREMENT,
  `item_id` INT NOT NULL,
  `photo_url` VARCHAR(255) NOT NULL,
  `is_primary` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`photo_id`),
  KEY `idx_photos_item` (`item_id`),
  CONSTRAINT `fk_photos_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`item_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `claims` (
  `claim_id` INT NOT NULL AUTO_INCREMENT,
  `item_id` INT NOT NULL,
  `claimer_id` INT NOT NULL,
  `barter_proposal` TEXT NULL,
  `agreed_method` ENUM('COD', 'EKSPEDISI') NULL,
  `is_wa_unlocked` TINYINT(1) NOT NULL DEFAULT 0,
  `claim_status` ENUM('NEGOSIASI', 'DISETUJUI', 'SELESAI', 'DIBATALKAN') NOT NULL DEFAULT 'NEGOSIASI',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `completed_at` DATETIME NULL,
  PRIMARY KEY (`claim_id`),
  KEY `idx_claims_item` (`item_id`),
  KEY `idx_claims_claimer` (`claimer_id`),
  CONSTRAINT `fk_claims_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`item_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_claims_claimer` FOREIGN KEY (`claimer_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `chat_messages` (
  `message_id` INT NOT NULL AUTO_INCREMENT,
  `claim_id` INT NOT NULL,
  `sender_id` INT NOT NULL,
  `message_text` TEXT NOT NULL,
  `is_read` TINYINT(1) NOT NULL DEFAULT 0,
  `sent_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`message_id`),
  KEY `idx_messages_claim` (`claim_id`),
  KEY `idx_messages_sender` (`sender_id`),
  CONSTRAINT `fk_messages_claim` FOREIGN KEY (`claim_id`) REFERENCES `claims` (`claim_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `reports` (
  `report_id` INT NOT NULL AUTO_INCREMENT,
  `reporter_id` INT NOT NULL,
  `reported_item_id` INT NULL,
  `reported_user_id` INT NULL,
  `reason_category` VARCHAR(80) NOT NULL,
  `description` TEXT NOT NULL,
  `report_status` ENUM('PENDING', 'DITINDAKLANJUTI', 'DITOLAK') NOT NULL DEFAULT 'PENDING',
  `reviewed_by` INT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`report_id`),
  KEY `idx_reports_reporter` (`reporter_id`),
  KEY `idx_reports_item` (`reported_item_id`),
  KEY `idx_reports_user` (`reported_user_id`),
  KEY `idx_reports_admin` (`reviewed_by`),
  CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_reports_item` FOREIGN KEY (`reported_item_id`) REFERENCES `items` (`item_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_reports_user` FOREIGN KEY (`reported_user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_reports_admin` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `categories` (`category_name`, `requires_hygiene_check`) VALUES
('Pakaian & Alas Kaki', 1),
('Helm & Perlengkapan Berkendara', 1),
('Elektronik & Aksesoris', 0),
('Buku & Perlengkapan Kuliah', 0),
('Perabot & Perlengkapan Kost', 1);

INSERT INTO `users` (`full_name`, `email`, `password_hash`, `phone_wa`, `city_area`, `role`, `is_active`) VALUES
('Admin Gratisin', 'admin@gratisin.id', '$2y$10$examplehashadmin1234567890', '6281200000001', 'Cikarang Pusat', 'admin', 1),
('Raka Pratama', 'raka.donatur@gmail.com', '$2y$10$examplehashmember123456789', '6281200000002', 'Cikarang Selatan', 'member', 1),
('Nadia Putri', 'nadia.klaimer@gmail.com', '$2y$10$examplehashmember987654321', '6281200000003', 'Cikarang Utara', 'member', 1);

INSERT INTO `items` (
  `donor_id`, `category_id`, `title`, `offer_type`, `story_description`, `pros`, `cons`,
  `usage_age`, `is_hygiene_verified`, `handover_method`, `pickup_area`, `shipping_note`, `status`
) VALUES
(
  2, 2, 'Helm Half Face KYT DJ Maru Hitam Doff (Size L)', 'HIBAH',
  'Sudah ganti helm baru, daripada menumpuk di gudang kost lebih baik dipakai mahasiswa lain yang butuh.',
  'Busa dalam masih tebal dan empuk, pengait klik berfungsi normal, cat luar masih mulus 85%.',
  'Kaca visor ada baret halus pemakaian wajar (masih jelas dipakai malam), stiker belakang agak pudar.',
  '1,5 Tahun', 1, 'COD', 'Gerbang Utama Kampus / Area Deltamas Cikarang', NULL, 'TERSEDIA'
),
(
  2, 1, 'Kemeja Flanel Lengan Panjang Uniqlo Motif Kotak Navy (Size M)', 'TERBUKA_BARTER',
  'Ukuran sudah agak sempit di bahu. Boleh hibah gratis atau barter dengan buku pemrograman / kaos polos ukuran L.',
  'Bahan katun flanel adem, kancing lengkap semua, warna navy tidak luntur.',
  'Ada sedikit serat kain berbulu halus di bagian ujung lengan kanan.',
  '1 Tahun', 1, 'KEDUANYA', 'Lippo Cikarang / Sekitaran Kalimalang', 'Bisa kirim J&T/JNE (berat ±350gr, ongkir ditanggung penerima)', 'TERSEDIA'
);

INSERT INTO `item_photos` (`item_id`, `photo_url`, `is_primary`) VALUES
(1, 'uploads/items/helm_kyt_depan.jpg', 1),
(1, 'uploads/items/helm_kyt_minus_visor.jpg', 0),
(2, 'uploads/items/kemeja_flanel_utama.jpg', 1);
