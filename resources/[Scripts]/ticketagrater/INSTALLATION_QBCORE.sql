-- =====================================================
-- INSTALLATION SQL POUR TICKETAGRATER - QBCORE
-- Créé par: kilian0023
-- =====================================================

-- ⚠️ IMPORTANT: SÉLECTIONNEZ VOTRE BASE DE DONNÉES D'ABORD !
-- 
-- Méthode 1: Dans phpMyAdmin/HeidiSQL
--   → Cliquez sur votre base de données dans le menu de gauche
--   → PUIS exécutez ce script
--
-- Méthode 2: Décommentez la ligne ci-dessous et remplacez 'votre_base' par le nom de votre base
--   USE `votre_base`;
--
-- Exemple: Si votre base s'appelle 'qbcore':
--   USE `qbcore`;

-- Décommentez et modifiez cette ligne si nécessaire:
-- USE `qbcore`;

-- =====================================================
-- IMPORTANT: ITEMS À AJOUTER DANS qb-core/shared/items.lua
-- =====================================================

-- Copiez et collez ce code dans votre fichier qb-core/shared/items.lua
-- dans la section QBShared.Items = { ... }

--[[

['ticket_bronze'] = {
    ['name'] = 'ticket_bronze',
    ['label'] = 'Ticket Bronze',
    ['weight'] = 100,
    ['type'] = 'item',
    ['image'] = 'ticket_bronze.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Un ticket à gratter de niveau Bronze. Tentez votre chance pour gagner des récompenses !'
},

['ticket_argent'] = {
    ['name'] = 'ticket_argent',
    ['label'] = 'Ticket Argent',
    ['weight'] = 100,
    ['type'] = 'item',
    ['image'] = 'ticket_argent.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Un ticket à gratter de niveau Argent. De meilleures récompenses vous attendent !'
},

['ticket_or'] = {
    ['name'] = 'ticket_or',
    ['label'] = 'Ticket Or',
    ['weight'] = 100,
    ['type'] = 'item',
    ['image'] = 'ticket_or.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Un ticket à gratter de niveau Or. Gros gains possibles !'
},

['ticket_diamant'] = {
    ['name'] = 'ticket_diamant',
    ['label'] = 'Ticket Diamant',
    ['weight'] = 100,
    ['type'] = 'item',
    ['image'] = 'ticket_diamant.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Un ticket à gratter de niveau Diamant. Le jackpot vous attend !'
},

]]

-- =====================================================
-- TABLE OPTIONNELLE POUR LES STATISTIQUES
-- =====================================================

CREATE TABLE IF NOT EXISTS `ticketagrater_stats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `citizenid` varchar(50) NOT NULL,
  `ticket_type` varchar(50) NOT NULL,
  `reward_type` varchar(50) NOT NULL,
  `reward_value` varchar(255) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`),
  KEY `citizenid` (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- IMAGES DES TICKETS (OPTIONNEL)
-- =====================================================

-- Pour ajouter des images personnalisées pour les tickets:
-- 
-- 1. Créez des images PNG (512x512 recommandé):
--    - ticket_bronze.png
--    - ticket_argent.png
--    - ticket_or.png
--    - ticket_diamant.png
--
-- 2. Placez-les dans: qb-inventory/html/images/
--    (ou le dossier images de votre inventaire)
--
-- 3. Assurez-vous que les noms correspondent exactement
--    aux noms définis dans items.lua

-- =====================================================
-- ALTERNATIVE: AJOUT MANUEL DANS LA BASE DE DONNÉES
-- =====================================================

-- Si vous préférez ajouter les items dans la base de données
-- au lieu de items.lua, vous pouvez créer une table items:

-- CREATE TABLE IF NOT EXISTS `items` (
--   `name` varchar(50) NOT NULL,
--   `label` varchar(50) NOT NULL,
--   `weight` int(11) NOT NULL DEFAULT 1,
--   `type` varchar(50) NOT NULL DEFAULT 'item',
--   `useable` tinyint(1) NOT NULL DEFAULT 0,
--   `unique` tinyint(1) NOT NULL DEFAULT 0,
--   `image` varchar(50) DEFAULT NULL,
--   `description` text DEFAULT NULL,
--   PRIMARY KEY (`name`)
-- ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- INSERT INTO `items` (`name`, `label`, `weight`, `type`, `useable`, `unique`, `image`, `description`) VALUES
-- ('ticket_bronze', 'Ticket Bronze', 100, 'item', 1, 0, 'ticket_bronze.png', 'Un ticket à gratter de niveau Bronze'),
-- ('ticket_argent', 'Ticket Argent', 100, 'item', 1, 0, 'ticket_argent.png', 'Un ticket à gratter de niveau Argent'),
-- ('ticket_or', 'Ticket Or', 100, 'item', 1, 0, 'ticket_or.png', 'Un ticket à gratter de niveau Or'),
-- ('ticket_diamant', 'Ticket Diamant', 100, 'item', 1, 0, 'ticket_diamant.png', 'Un ticket à gratter de niveau Diamant');

-- ⚠️ ATTENTION: Cette méthode dépend de votre version de QBCore

-- =====================================================
-- CONFIGURATION DU SCRIPT
-- =====================================================

-- N'oubliez pas de configurer config.lua:
-- Config.Framework = 'QB'

-- Et d'ajouter dans server.cfg:
-- ensure ticketagrater

-- =====================================================
-- VÉRIFICATION
-- =====================================================

-- Après avoir ajouté les items dans items.lua:
-- 1. Redémarrez qb-core: /restart qb-core
-- 2. Redémarrez ticketagrater: /restart ticketagrater
-- 3. Testez: /acheterticket bronze

-- Pour vérifier la table stats:
-- SELECT * FROM ticketagrater_stats ORDER BY timestamp DESC LIMIT 10;

-- =====================================================
-- NOTES IMPORTANTES
-- =====================================================

-- 1. MÉTHODE RECOMMANDÉE: Ajouter les items dans items.lua
-- 2. Les images sont OPTIONNELLES mais recommandées
-- 3. Adaptez selon votre version de QBCore
-- 4. Testez sur un serveur de développement d'abord

-- =====================================================
-- SUPPORT
-- =====================================================

-- Si vous rencontrez des problèmes:
-- 1. Vérifiez que QBCore est à jour
-- 2. Consultez TROUBLESHOOTING.md
-- 3. Vérifiez les logs serveur
-- 4. Contactez kilian0023

-- =====================================================
-- FIN DE L'INSTALLATION QBCORE
-- =====================================================

