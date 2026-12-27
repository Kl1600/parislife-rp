-- =====================================================================
--  Vocaux staff (ancien PRLF_StaffVocal), intégré à PRLF_discordRPC
--  Quand un membre du staff se connecte au serveur Parislife, le bot lui donne
--  son rôle « en jeu » : « Support en jeu » (vocaux S) ou « Modération en jeu » (vocaux M).
--  Quand il quitte le jeu, le rôle est retiré et il est sorti du vocal staff.
--  Les vocaux n'acceptent que ces rôles : impossible d'y entrer hors jeu.
--  (aucune lecture des 20 000 membres : le bot ne regarde que le joueur qui se connecte)
--
--  Token du bot (server.cfg, jamais dans ce fichier) :
--      set prlf_staffvocal_bot_token "TON_TOKEN"
--  (si absent, le bot de PRLF_Core est utilisé : prlf_discord_bot_token)
--
--  Sur ton Discord :
--      * rôles « Support en jeu » et « Modération en jeu » sans aucune permission
--      * rôle du bot (Gérer les rôles + Déplacer des membres) AU-DESSUS de ces deux rôles
--      * catégorie S : Support en jeu ✅ ; catégorie M : Modération en jeu ✅
--        (Voir le salon, Se connecter, Parler, Vidéo, Déplacer des membres)
--        Support / Modérateur : Se connecter ❌
-- =====================================================================
StaffVocal = {
    GuildId = '1185677572768542791',   -- ID de ton serveur Discord

    -- Rôles concernés (clic droit sur le rôle > Copier l'identifiant)
    -- inGame = rôle donné quand il est en jeu (ouvre les vocaux correspondants)
    Roles = {
        -- notice = salon où poster le message quand il est sorti du vocal ('' = aucun)
        -- rank   = s'il a plusieurs de ces rôles, celui avec le rang le plus haut choisit le salon
        ['1185678497839075418'] = { label = 'Support',    rank = 1, inGame = '1562717705558163607', notice = '1578909598063140864' },
        ['1185678496169742397'] = { label = 'Modérateur', rank = 2, inGame = '1562727173436084265', notice = '1578909598063140864' },
    },

    -- Rôles jamais contrôlés, même s'ils ont aussi un rôle au-dessus
    ExemptRoles = {
        '1346893661052604490', -- Gérant Staffs
        '1185678492038336596', -- Fondateur
        '1578545087929917440', -- Administrateur
        '1185678494139691069', -- Gérant
    },

    -- Vocaux d'où le staff est sorti en quittant le jeu : mets l'ID des CATÉGORIES (tous les vocaux dedans sont contrôlés)
    -- et/ou l'ID de vocaux précis. Si les deux listes sont vides : TOUS les vocaux du Discord.
    Categories = {
        -- '000000000000000100', -- catégorie des vocaux S
        -- '000000000000000200', -- catégorie des vocaux M
    },
    Channels = {
        '1579136650389364777', -- BDA 1
        '1579136844103290980', -- BDA 2
        '1579136870749573263', -- BDA 3
        '1579136897689714738', -- BDA 4
        '1579136930287976600', -- BDA 5
        '1579136962994901032', -- BDA 6
        '1579136993005404240', -- BDA 7
        '1579137032540790926', -- BDA 8
        '1579137067856830644', -- BDA 9
        '1579137103227523112', -- BDA 10
    },
    -- Vocaux toujours autorisés, même dans une catégorie contrôlée (ex. « Attente staff »)
    AllowedChannels = {
        -- '000000000000000012',
    },

    CheckSeconds       = 10,  -- contrôle des vocaux S / M (staff hors jeu déplacé dedans) toutes les X secondes
    GraceSeconds       = 10,  -- délai (en secondes) après avoir quitté le jeu avant d'être sorti du vocal
    StartupGraceMinutes = 5,  -- après un reboot : on laisse le temps au staff de se reconnecter

    -- Heures des reboots (heure de Paris). Autour de ces heures, le staff n'est pas sorti du vocal
    -- quand le serveur le déconnecte : il a StartupGraceMinutes pour revenir en jeu.
    RebootTimes = { '06:00', '16:30' },
    RebootWindowMinutes = 5, -- de 5 min avant à 5 min après chaque reboot

    -- Message posté dans un salon quand un membre est sorti du vocal (il est mentionné)
    Notice = {
        ChannelId = '1578909598063140864',   -- salon par défaut si le rôle n'a pas de « notice » (vide = pas de message)
        Text = "{mention} tu as été retiré du vocal staff : tu dois être **connecté sur Parislife RP** pour utiliser les vocaux staff.\nConnecte-toi en jeu puis rejoins le vocal.",
        Color = 1052771,
    },

    -- Salon Discord des logs (vide = pas de log). Le bot doit pouvoir écrire dedans.
    LogChannelId = '1579144178787684434',
}