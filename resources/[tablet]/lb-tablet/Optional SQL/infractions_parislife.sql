-- ============================================================
-- INFRACTIONS PRÉDÉFINIES - PARISLIFE
-- À exécuter dans votre base de données après tablet.sql
-- ============================================================

-- ============================================================
-- 1. CATÉGORIES D'INFRACTIONS
-- ============================================================
INSERT INTO `lbtablet_police_offences_categories` (`title`) VALUES
    ('Code de la Route'),
    ('Atteinte aux Biens'),
    ('Atteinte aux personnes'),
    ('Possession d''arme illégale'),
    ('Possession de Stupéfiants')
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`);

-- ============================================================
-- 2. RÉCUPÉRATION DES IDs DES CATÉGORIES (via variables)
-- ============================================================
SET @cat_route     = (SELECT `id` FROM `lbtablet_police_offences_categories` WHERE `title` = 'Code de la Route');
SET @cat_biens     = (SELECT `id` FROM `lbtablet_police_offences_categories` WHERE `title` = 'Atteinte aux Biens');
SET @cat_personnes = (SELECT `id` FROM `lbtablet_police_offences_categories` WHERE `title` = 'Atteinte aux personnes');
SET @cat_armes     = (SELECT `id` FROM `lbtablet_police_offences_categories` WHERE `title` = 'Possession d''arme illégale');
SET @cat_stupefiants = (SELECT `id` FROM `lbtablet_police_offences_categories` WHERE `title` = 'Possession de Stupéfiants');

-- ============================================================
-- 3. INFRACTIONS - CODE DE LA ROUTE
-- ============================================================
INSERT INTO `lbtablet_police_offences` (`category_id`, `class`, `title`, `description`, `fine`, `jail_time`) VALUES
    (@cat_route, 'INFRACTION', 'Abus de klaxon en centre-ville', 'RAS', 200, 0),
    (@cat_route, 'INFRACTION', 'Conduite sans casque', 'RAS', 300, 0),
    (@cat_route, 'INFRACTION', 'Conduite dangereuse', 'RAS', 500, 0),
    (@cat_route, 'MISDEMEANOR', 'Conduite sans permis', 'Mise en fourrière', 2000, 0),
    (@cat_route, 'MISDEMEANOR', 'Conduite sans assurance', 'Mise en fourrière', 2500, 0),
    (@cat_route, 'MISDEMEANOR', 'Refus d''obtempérer', 'RAS', 2500, 10),
    (@cat_route, 'MISDEMEANOR', 'GO FAST', 'RAS', 8000, 10),
    (@cat_route, 'MISDEMEANOR', 'Délit de fuite', 'RAS', 2000, 10),
    (@cat_route, 'INFRACTION', 'Vitesse excessive', 'RAS', 1000, 0)
ON DUPLICATE KEY UPDATE `fine` = VALUES(`fine`), `jail_time` = VALUES(`jail_time`), `description` = VALUES(`description`);

-- ============================================================
-- 4. INFRACTIONS - ATTEINTE AUX BIENS
-- ============================================================
INSERT INTO `lbtablet_police_offences` (`category_id`, `class`, `title`, `description`, `fine`, `jail_time`) VALUES
    (@cat_biens, 'MISDEMEANOR', 'Acte de vandalisme', 'RAS', 5000, 10),
    (@cat_biens, 'MISDEMEANOR', 'Braquage ATM / Carrefour', 'RAS', 3000, 10),
    (@cat_biens, 'FELONY', 'Braquage de Brinks', 'RAS', 30000, 30),
    (@cat_biens, 'FELONY', 'Braquage de Bijouterie ou Banque', 'RAS', 150000, 25),
    (@cat_biens, 'MISDEMEANOR', 'Cambriolage / Vol de Contenaire', 'RAS', 4000, 10),
    (@cat_biens, 'MISDEMEANOR', 'Intrusion dans un bâtiment public', 'RAS', 5000, 10),
    (@cat_biens, 'MISDEMEANOR', 'Possession de kit de crochetage', '1500/kit', 1500, 10),
    (@cat_biens, 'MISDEMEANOR', 'Possession de boîtier ATM', '1500/boîtier', 1500, 10),
    (@cat_biens, 'INFRACTION', 'Port du masque en ville', 'RAS', 1000, 0),
    (@cat_biens, 'MISDEMEANOR', 'Possession d''argent en espèce +10 000', 'Montant saisi', 0, 10),
    (@cat_biens, 'MISDEMEANOR', 'Possession d''argent sale', 'Montant saisi', 0, 10),
    (@cat_biens, 'MISDEMEANOR', 'Possession de bijoux', '500/bijou', 500, 10),
    (@cat_biens, 'MISDEMEANOR', 'Vol de véhicule', 'RAS', 5000, 10)
ON DUPLICATE KEY UPDATE `fine` = VALUES(`fine`), `jail_time` = VALUES(`jail_time`), `description` = VALUES(`description`);

-- ============================================================
-- 5. INFRACTIONS - ATTEINTE AUX PERSONNES
-- ============================================================
INSERT INTO `lbtablet_police_offences` (`category_id`, `class`, `title`, `description`, `fine`, `jail_time`) VALUES
    (@cat_personnes, 'FELONY', 'Complicité d''émeute', 'RAS', 10000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Canular téléphonique', 'RAS', 5000, 10),
    (@cat_personnes, 'FELONY', 'Enlèvement ou prise d''otage', 'RAS', 15000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Escroquerie ou Arnaque', 'RAS', 5000, 10),
    (@cat_personnes, 'FELONY', 'Évasion', 'RAS', 20000, 20),
    (@cat_personnes, 'FELONY', 'Manifestation non déclarée', 'RAS', 50000, 10),
    (@cat_personnes, 'FELONY', 'Menace de mort', 'RAS', 15000, 10),
    (@cat_personnes, 'FELONY', 'Menace de mort sur agent', 'RAS', 20000, 25),
    (@cat_personnes, 'FELONY', 'Meurtre/tentative', 'RAS', 60000, 25),
    (@cat_personnes, 'FELONY', 'Meurtre/tentative sur agent', 'RAS', 50000, 25),
    (@cat_personnes, 'MISDEMEANOR', 'Rebellion', 'RAS', 5000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Outrage à agent', 'RAS', 10000, 25),
    (@cat_personnes, 'FELONY', 'Propos/injures racistes', 'RAS', 20000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Rébellion', 'RAS', 15000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Refus de procédure', 'RAS', 15000, 25),
    (@cat_personnes, 'FELONY', 'Trouble à l''ordre public', 'RAS', 20000, 10),
    (@cat_personnes, 'FELONY', 'Tentative de corruption', 'RAS', 20000, 10),
    (@cat_personnes, 'FELONY', 'Usurpation d''identité', 'RAS', 20000, 10),
    (@cat_personnes, 'MISDEMEANOR', 'Violence simple', 'RAS', 3000, 10),
    (@cat_personnes, 'FELONY', 'Kidnapping', 'RAS', 3000, 25),
    (@cat_personnes, 'FELONY', 'Violence sur agent', 'RAS', 20000, 15)
ON DUPLICATE KEY UPDATE `fine` = VALUES(`fine`), `jail_time` = VALUES(`jail_time`), `description` = VALUES(`description`);

-- ============================================================
-- 6. INFRACTIONS - POSSESSION D'ARME ILLÉGALE
-- ============================================================
INSERT INTO `lbtablet_police_offences` (`category_id`, `class`, `title`, `description`, `fine`, `jail_time`) VALUES
    (@cat_armes, 'INFRACTION', 'Flare/Fumigène/Mortier', '250/unité (30 min si usage)', 250, 15),
    (@cat_armes, 'MISDEMEANOR', 'Batte de baseball/couteau', '9500, saisie', 9500, 15),
    (@cat_armes, 'FELONY', 'Mousquet', '30 000, saisie', 30000, 25),
    (@cat_armes, 'FELONY', 'Pistolet', '80 000, saisie', 50000, 25),
    (@cat_armes, 'FELONY', 'Mini SMG', '150 000, saisie', 50000, 25),
    (@cat_armes, 'FELONY', 'MP5', '180 000, saisie', 100000, 25),
    (@cat_armes, 'FELONY', 'M4', '200 000, saisie', 150000, 25),
    (@cat_armes, 'FELONY', 'Munitions', '200/munition, saisie', 200, 25),
    (@cat_armes, 'FELONY', 'Cocktail Molotov/Pierres', '300/unité, saisie', 300, 25)
ON DUPLICATE KEY UPDATE `fine` = VALUES(`fine`), `jail_time` = VALUES(`jail_time`), `description` = VALUES(`description`);

-- ============================================================
-- 7. INFRACTIONS - POSSESSION DE STUPÉFIANTS
-- ============================================================
INSERT INTO `lbtablet_police_offences` (`category_id`, `class`, `title`, `description`, `fine`, `jail_time`) VALUES
    (@cat_stupefiants, 'MISDEMEANOR', 'Matières premières (Weed, Meth, Cocaïne)', '150/unité, saisie', 150, 25),
    (@cat_stupefiants, 'MISDEMEANOR', 'Pochons de Weed, Meth, Cocaïne / crack', '400/pochon, saisie', 400, 20),
    (@cat_stupefiants, 'MISDEMEANOR', 'Vente de drogues en flagrant délit', 'RAS', 5000, 20)
ON DUPLICATE KEY UPDATE `fine` = VALUES(`fine`), `jail_time` = VALUES(`jail_time`), `description` = VALUES(`description`);

-- ============================================================
-- FIN DU SCRIPT
-- Total : 5 catégories, 55 infractions
-- ============================================================
