CREATE TABLE IF NOT EXISTS `owned_vehicles` (
  `owner` varchar(40) NOT NULL,
  `state` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'etat du véhicule',
  `plate` varchar(12) NOT NULL,
  `name` varchar(30) DEFAULT NULL,
  `vehicle` longtext,
  `type` varchar(20) NOT NULL DEFAULT 'car',
  PRIMARY KEY (`plate`),
  KEY `owner` (`owner`),
  KEY `name` (`name`),
  KEY `vehicle` (`vehicle`(767)),
  KEY `type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;