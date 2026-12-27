CREATE TABLE `WolfAdmin` (
  `token` longtext COLLATE utf8mb4_bin,
  `license` varchar(50) COLLATE utf8mb4_bin DEFAULT NULL,
  `identifier` varchar(25) COLLATE utf8mb4_bin DEFAULT NULL,
  `liveid` varchar(21) COLLATE utf8mb4_bin DEFAULT NULL,
  `xblid` varchar(21) COLLATE utf8mb4_bin DEFAULT NULL,
  `targetplayername` varchar(50) COLLATE utf8mb4_bin DEFAULT NULL,
  `discord` varchar(30) COLLATE utf8mb4_bin DEFAULT NULL,
  `playerip` varchar(25) COLLATE utf8mb4_bin DEFAULT NULL,
  `sourcename` varchar(32) COLLATE utf8mb4_bin DEFAULT NULL,
  `reason` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL,
  `timeat` varchar(50) COLLATE utf8mb4_bin DEFAULT NULL,
  `expiration` varchar(50) COLLATE utf8mb4_bin DEFAULT NULL,
  `permanent` int(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

ALTER TABLE `WolfAdmin`
  ADD PRIMARY KEY (`license`) USING BTREE;
COMMIT;

CREATE TABLE IF NOT EXISTS `wolfadmin_players` (
  `identifier` varchar(64) COLLATE utf8mb4_bin NOT NULL,
  `name` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL,
  `group_name` varchar(32) COLLATE utf8mb4_bin DEFAULT NULL,
  `data` longtext COLLATE utf8mb4_bin,
  `last_connection` datetime DEFAULT NULL,
  `first_connection` datetime DEFAULT NULL,
  `last_id` int DEFAULT NULL,
  `jail` tinyint(1) NOT NULL DEFAULT 0,
  `jail_start` int unsigned DEFAULT 0,
  `jail_end` int unsigned DEFAULT 0,
  `jail_remaining` int unsigned DEFAULT 0,
  `jail_reason` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;


CREATE TABLE IF NOT EXISTS `wolfadmin_blips` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(64) COLLATE utf8mb4_bin NOT NULL,
  `sprite` INT NOT NULL DEFAULT 1,
  `colour` INT NOT NULL DEFAULT 0,
  `scale` FLOAT NOT NULL DEFAULT 1.0,
  `short_range` TINYINT(1) NOT NULL DEFAULT 0,
  `x` DOUBLE NOT NULL,
  `y` DOUBLE NOT NULL,
  `z` DOUBLE NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `wolfadmin_teleports` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(64) COLLATE utf8mb4_bin NOT NULL,
  `x` DOUBLE NOT NULL,
  `y` DOUBLE NOT NULL,
  `z` DOUBLE NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;


CREATE TABLE IF NOT EXISTS `wolfadmin_logs` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `identifier` varchar(64) COLLATE utf8mb4_bin NOT NULL,
  `type` varchar(32) NOT NULL,
  `admin` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL,
  `date` datetime NOT NULL,
  `content` text COLLATE utf8mb4_bin,
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `wolfadmin_ranks` (
  `name` varchar(32) COLLATE utf8mb4_bin NOT NULL,
  `label` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL,
  `color` varchar(32) COLLATE utf8mb4_bin DEFAULT NULL,
  `permissions` longtext COLLATE utf8mb4_bin,
  `skin` longtext COLLATE utf8mb4_bin,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;


CREATE TABLE IF NOT EXISTS `wolfadmin_staff_ratings` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `staff_identifier` VARCHAR(60) NOT NULL,
  `staff_name` VARCHAR(100) DEFAULT '',
  `player_identifier` VARCHAR(60) NOT NULL,
  `player_name` VARCHAR(100) DEFAULT '',
  `stars` TINYINT NOT NULL,
  `comment` VARCHAR(255) DEFAULT NULL,
  `report_reason` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `staff_identifier` (`staff_identifier`)
) ENGINE=InnoDB;
