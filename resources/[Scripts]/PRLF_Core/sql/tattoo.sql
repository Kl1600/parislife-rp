-- Salon de tatouage (PRLF_Core) : colonne qui stocke les tatouages de chaque joueur.
-- Le module la crée tout seul au démarrage ; ce fichier sert seulement si tu préfères le faire à la main.
ALTER TABLE `users` ADD COLUMN `tattoos` LONGTEXT NULL;
