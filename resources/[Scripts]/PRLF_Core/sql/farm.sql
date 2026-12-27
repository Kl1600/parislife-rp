-- =====================================================================
--  PRLF_Core : tables du module farm (menu F6 + points ajoutés en jeu)
--  Ces tables sont aussi créées automatiquement au démarrage de PRLF_Core.
--  Importer ce fichier n'est donc pas obligatoire, mais sans risque
--  (IF NOT EXISTS : rien n'est écrasé si elles existent déjà).
-- =====================================================================

-- Points ajoutés en jeu avec /farmpoint add <job> <numéro>
CREATE TABLE IF NOT EXISTS `prlf_farm_points` (
    `id`         INT          NOT NULL AUTO_INCREMENT,
    `job`        VARCHAR(50)  NOT NULL,             -- nom du métier (tabac, fruitik...)
    `template`   INT          NOT NULL,             -- numéro du point modèle dans config/farm.lua
    `x`          FLOAT        NOT NULL,
    `y`          FLOAT        NOT NULL,
    `z`          FLOAT        NOT NULL,
    `heading`    FLOAT        NULL,                 -- orientation du joueur (vers la table)
    `created_by` VARCHAR(100) NULL,                 -- identifiant de l'admin
    PRIMARY KEY (`id`),
    KEY `job` (`job`)
);

-- Graphique revenus / dépenses de l'onglet Société
CREATE TABLE IF NOT EXISTS `prlf_farm_society` (
    `society` VARCHAR(60) NOT NULL,
    `day`     DATE        NOT NULL,
    `income`  INT         NOT NULL DEFAULT 0,
    `expense` INT         NOT NULL DEFAULT 0,
    `balance` INT         NOT NULL DEFAULT 0,
    PRIMARY KEY (`society`, `day`)
);

-- Onglet Employés : ce que chaque employé a rapporté
CREATE TABLE IF NOT EXISTS `prlf_farm_employee_stats` (
    `society`    VARCHAR(60)  NOT NULL,
    `identifier` VARCHAR(80)  NOT NULL,
    `day`        DATE         NOT NULL,
    `name`       VARCHAR(100) NOT NULL DEFAULT '',
    `sales`      INT          NOT NULL DEFAULT 0,
    `bills`      INT          NOT NULL DEFAULT 0,
    PRIMARY KEY (`society`, `identifier`, `day`)
);

-- Comptes de société (esx_addonaccount) des métiers farm, si absents
INSERT IGNORE INTO `addon_account` (`name`, `label`, `shared`) VALUES
    ('society_gruppe',  'Gruppe 6', 1),
    ('society_tabac',   'Tabac',    1),
    ('society_fruitik', 'Fruitik',  1),
    ('society_metaux',  'Métaux',   1);

-- Pour voir les points ajoutés en jeu :
-- SELECT job, template, COUNT(*) AS nb FROM prlf_farm_points GROUP BY job, template;
