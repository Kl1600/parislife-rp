-- Pour insérer un nouveau Bar dans la BDD :
--  - CTRL F - Replace NOM par le nom du bar que vous voulez ( tous en minuscule ).
--  - CTRL F - Replace LABEL par le label du bar que vous voulez ( 1ère lettre en MAJUSCULE ).
--  - Au niveau de la ligne 23, vous pouvez ajouter ou modifier les grades, leur nom, leur place.

INSERT INTO `addon_account` (name, label, shared) VALUES
	('society_NOM', 'LABEL', 1)
;

INSERT INTO `datastore` (name, label, shared) VALUES
	('society_NOM', 'LABEL', 1)
;

INSERT INTO `addon_inventory` (name, label, shared) VALUES
	('society_NOM', 'LABEL', 1)
;

INSERT INTO `jobs` (name, label) VALUES
	('NOM', 'LABEL')
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary, skin_male, skin_female) VALUES
	('NOM',0,'recrue','Recrue',10,'{}','{}'),
	('NOM',1,'depanneur','Dépanneur',15,'{}','{}'),
	('NOM',2,'garagiste','Garagiste',30,'{}','{}'),
	('NOM',3,'viceboss','Responsable',60,'{}','{}'),
  	('NOM',4,'boss','Patron',120,'{}','{}')
;


-- A insérer qu'une seule fois --

INSERT INTO `items` (name, label) VALUES
	('blowpipe', 'Chalumeaux'),
	('fixkit', 'Kit réparation'),
	('carokit', 'Kit carosserie')
;
