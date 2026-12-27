DELETE FROM items WHERE name = 'notepad';
DELETE FROM items WHERE name = 'notepadpage';


INSERT INTO `items` (`name`, `label`, `weight`) VALUES
	('notepad', 'Notepad', 1),
	('notepadpage', 'Notepad Page', 1),
;