CREATE TABLE IF NOT EXISTS `players` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `cid` INT UNSIGNED NOT NULL DEFAULT 1,
    `license` VARCHAR(80) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT 'Unknown',
    `money` LONGTEXT NOT NULL,
    `charinfo` LONGTEXT NOT NULL,
    `job` LONGTEXT NOT NULL,
    `gang` LONGTEXT NOT NULL,
    `position` LONGTEXT NOT NULL,
    `metadata` LONGTEXT NOT NULL,
    `items` LONGTEXT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_updated` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `players_citizenid_unique` (`citizenid`),
    UNIQUE KEY `players_license_cid_unique` (`license`, `cid`),
    KEY `players_license_index` (`license`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bfr_permissions` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `license` VARCHAR(80) NOT NULL,
    `permission` VARCHAR(50) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `bfr_permissions_license_permission_unique` (`license`, `permission`),
    KEY `bfr_permissions_license_index` (`license`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bfr_bans` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `license` VARCHAR(80) NOT NULL,
    `reason` TEXT NULL,
    `expires_at` DATETIME NULL,
    `banned_by` VARCHAR(80) NOT NULL DEFAULT 'system',
    `active` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `bfr_bans_license_active_index` (`license`, `active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
