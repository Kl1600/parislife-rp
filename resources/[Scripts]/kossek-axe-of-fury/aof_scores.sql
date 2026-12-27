CREATE TABLE IF NOT EXISTS `aof_scores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `machine` varchar(50) NOT NULL DEFAULT '0',
  `identifier` varchar(100) NOT NULL DEFAULT '0',
  `name` varchar(200) DEFAULT NULL,
  `score` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;