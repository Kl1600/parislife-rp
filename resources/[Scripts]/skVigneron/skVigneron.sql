INSERT INTO `addon_account` (`name`, `label`, `shared`) VALUES
	('society_vigne', 'Vigneron', 1)
;

INSERT INTO `jobs`(`name`, `label`, `whitelisted`) VALUES
	('vigne', 'Vigneron', 1)
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary, skin_male, skin_female) VALUES
	('vigne', 0, 'recrue', 'Intérimaire', 500, '{}', '{}'),
	('vigne', 1, 'novice', 'Vigneron', 750, '{}', '{}'),
	('vigne', 2, 'cdisenior', 'Chef de chai', 1200, '{}', '{}'),
	('vigne', 3, 'boss', 'Patron', 1600, '{}', '{}')
;

INSERT INTO `items` (`name`, `label`) VALUES
	('grappe_raisin', 'Grappe de raisin'),
    ('caisse_raisin', "Caisse de raisin"),
	('jus_raisin', 'Jus de raisin')
;