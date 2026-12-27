INSERT INTO `addon_account` (name, label, shared) VALUES
	('society_LTD', 'LTD', 1)
;

INSERT INTO `addon_inventory` (name, label, shared) VALUES
	('society_LTD', 'LTD', 1)
;

INSERT INTO `datastore` (name, label, shared) VALUES
	('society_LTD', 'LTD', 1)
;

INSERT INTO `jobs` (name, label) VALUES
	('LTD', 'LTD')
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary, skin_male, skin_female) VALUES
	('LTD',0,'recrue','Recrue',12,'{}','{}'),
	('LTD',1,'commis',"Vendeur",24,'{}','{}'),
	('LTD',2,'LTD','LTD',36,'{}','{}'),
	('LTD',3,'boss',"Patron",48,'{}','{}')
;

CREATE TABLE IF NOT EXISTS `ltd_stock_history` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `shop_id` VARCHAR(50) NOT NULL,
    `player_name` VARCHAR(100) NOT NULL,
    `player_identifier` VARCHAR(60) NOT NULL,
    `item_name` VARCHAR(100) NOT NULL,
    `item_label` VARCHAR(100) NOT NULL,
    `price` INT NOT NULL DEFAULT 0,
    `quantity` INT NOT NULL DEFAULT 1,
    `date` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
