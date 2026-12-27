CREATE TABLE IF NOT EXISTS `skGangBuilder` (
	`ID` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
	`data` longtext, 
    `permissions` longtext NOT NULL DEFAULT '[]', 
	`clothes` longtext NOT NULL DEFAULT '[]', 
	`timestamp` varchar(255) NOT NULL DEFAULT 0,
	
	PRIMARY KEY (`ID`)
);