-- Banque (module bank) : la table est créée automatiquement au démarrage.
-- Ce fichier sert seulement si tu veux la créer à la main.
-- Si tu utilisais déjà ryze_banking, ne fais rien : la même table est réutilisée.
CREATE TABLE IF NOT EXISTS `ryze_banking_data` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `uuid` VARCHAR(80) NOT NULL,
    `info` LONGTEXT NULL,
    `transactions` LONGTEXT NULL,
    `savings_balance` INT NOT NULL DEFAULT 0,
    `requests` LONGTEXT NULL,
    `notifications` LONGTEXT NULL,
    `iban` VARCHAR(20) NOT NULL,
    `password` VARCHAR(20) NOT NULL,
    `account_used` LONGTEXT NULL,
    PRIMARY KEY (`id`),
    KEY `uuid` (`uuid`),
    KEY `iban` (`iban`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
