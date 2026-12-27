-- =====================================================
-- INSTALLATION SQL POUR TICKETAGRATER - ESX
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
-- Exemple: Si votre base s'appelle 'essentialmode' ou 'es_extended':
--   USE `essentialmode`;

-- Décommentez et modifiez cette ligne si nécessaire:
-- USE `essentialmode`;

-- =====================================================
-- AJOUTER LES ITEMS DE TICKETS
-- =====================================================

INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
('ticket_bronze', 'Ticket Bronze', 1, 0, 1),
('ticket_argent', 'Ticket Argent', 1, 0, 1),
('ticket_or', 'Ticket Or', 1, 0, 1),
('ticket_diamant', 'Ticket Diamant', 1, 0, 1);

-- =====================================================
-- TABLE OPTIONNELLE POUR LES STATISTIQUES
-- =====================================================

CREATE TABLE IF NOT EXISTS `ticketagrater_stats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `ticket_type` varchar(50) NOT NULL,
  `reward_type` varchar(50) NOT NULL,
  `reward_value` varchar(255) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- VÉRIFICATION DES ITEMS
-- =====================================================

-- Exécutez cette requête pour vérifier que les items ont bien été ajoutés
-- SELECT * FROM items WHERE name LIKE 'ticket_%';

-- =====================================================
-- NOTES IMPORTANTES
-- =====================================================

-- 1. Assurez-vous que votre table 'items' existe
-- 2. Si vous utilisez ESX Legacy, la table peut s'appeler différemment
-- 3. Adaptez les noms de colonnes si nécessaire
-- 4. Redémarrez votre serveur après l'installation

-- =====================================================
-- CONFIGURATION DU SCRIPT
-- =====================================================

-- N'oubliez pas de configurer config.lua:
-- Config.Framework = 'ESX'

-- Et d'ajouter dans server.cfg:
-- ensure ticketagrater

-- =====================================================
-- FIN DE L'INSTALLATION ESX
-- =====================================================
