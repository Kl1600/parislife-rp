-- =====================================================================
--  Addon « afk » de PRLF_discordRPC : zone AFK dans une instance
--  Entrée : UNIQUEMENT par le PNJ « Zone AFK » (touche E). /afk sert seulement à sortir.
--  Gain toutes les 10 min, multiplié à chaque heure passée SANS interruption.
-- =====================================================================
ConfigAfk = {
    Command = 'afk',

    -- ===== Gains (1 000 €/h, +0,25 par heure d'affilée, ×3 maximum, sans plafond journalier) =====
    BaseHourly    = 1000,    -- gain de la 1re heure
    StepPerHour   = 0.25,    -- multiplicateur en plus à chaque heure d'affilée (×1, ×1,25, ×1,5...)
    MaxMultiplier = 3.0,
    PayEveryMinutes = 10,    -- versement toutes les 10 min (le joueur voit l'argent monter)
    MaxHoursPerDay  = 0,     -- 0 = ILLIMITÉ (sinon : heures payées maximum par jour)
    Account = 'bank',

    -- ===== Où se trouve la zone (intérieur calme, dans une instance à part) =====
    Bucket = 4242,           -- numéro d'instance réservé à la zone AFK (tous les AFK ensemble)
    -- mapping de la zone AFK (téléportation directe dans l'instance AFK)
    Spawn  = vector4(7965.2749, 2799.2397, 365.7613, 85.9863),
    Radius = 60.0,           -- limite de secours (sans zone dessinée) : au-delà, retour au point d'arrivée
    FallLimit = 15.0,        -- tombé plus de 15 m sous le point d'arrivée (hors du mapping) : retour au point d'arrivée

    -- ===== Limites de la zone, dessinées en jeu point par point (polyzone) =====
    --   /afkzone create  puis  E = point à ta position, X = retirer le dernier, /afkzone save
    --   /afkzone show (afficher)   /afkzone delete (supprimer : retour à la limite « Radius »)
    ZoneCommand = 'afkzone',
    AdminGroups = { 'admin', 'superadmin', 'owner' },   -- groupes ESX
    AdminWolfGroups = { 'f', 'gs' },                     -- groupes wolf-admin (Fondateur, Gérant Staffs)
    ZoneWallHeight = 6.0,    -- hauteur des murs affichés en mode édition

    -- ===== Points d'entrée dans la ville (bulle « E Zone AFK ») ; vide = commande /afk seulement =====
    EntryPoints = {
        vector3(-288.8499, -884.3745, 31.0815), -- devant le PNJ d'accueil (ci-dessous)
    },
    PromptHeight = 1.15,     -- hauteur de la bulle « E Zone AFK » (au-dessus de la tête du PNJ)

    -- ===== PNJ d'accueil (homme d'affaires en costume, bras croisés) =====
    Ped = {
        Enabled = true,
        Model = 'a_m_y_business_03',                           -- costume classe
        Coords = vector4(-288.8499, -884.3745, 31.0815, 170.1422),
        Anim = { dict = 'anim@heists@heist_corona@single_team', name = 'single_team_loop_boss' }, -- bras croisés
    },
    EntryDistance = 2.0,
    PromptDistance = 15.0,

    -- ===== Garde-fous =====
    -- pas d'entrée si : mort, menotté, en véhicule, ou blessé depuis moins de X secondes (fuite en plein RP)
    DamageCooldown = 60,
    -- faim et soif ne BAISSENT pas en zone AFK (figées au niveau d'entrée, jamais remontées)
    KeepStatus = true,
    -- personne ne peut parler en zone AFK (pma-voice)
    MuteVoice = true,
    -- métiers qui ne peuvent pas entrer EN SERVICE (laisse vide pour ne bloquer personne)
    BlockedJobsOnDuty = { 'police', 'gn', 'municipale', 'ambulance', 'pompier' },
}

-- Notifications : dNotif (style Parislife) si lancé, sinon notifications ESX
ConfigAfk.NotifTitle = 'Zone AFK'

-- =====================================================================
--  Classement de la semaine (lundi → dimanche) + récompenses en GoldCoins (boutique)
-- =====================================================================
ConfigAfk.Weekly = {
    Enabled = true,
    RankBy = 'time',             -- 'time' = temps passé en zone AFK, 'earned' = argent gagné
    Rewards = { 500, 300, 200 }, -- GC pour le 1er, le 2e et le 3e
    PayDay = 1,                  -- jour du versement : 1 = dimanche (os.date wday)
    PayHour = 20,                -- à partir de 20 h le dimanche
    ShowTop = 10,                -- nombre de joueurs affichés dans le tableau
    -- Annonce du podium chaque dimanche sur Discord (avec le bot : set prlf_discord_bot_token "..." dans le server.cfg)
    Discord = {
        Enabled = true,
        ChannelId = '1440864659023597690',   -- salon « giveaway »
        PingRole  = '1185678498552107121',   -- rôle mentionné (les Parisiens)
        Image = '',                          -- vide = bannière fournie (addons/afk/discord/banner_afk.png), ou une URL d'image
    },
}

-- =====================================================================
--  Classement affiché EN GRAND sur l'écran du mapping AFK (en direct)
--  La texture de l'écran (celle qui affichait « CHANGE ME ») est remplacée par le classement.
--  Txd = nom du fichier .ytd SANS l'extension, Texture = nom de la texture dans ce .ytd
--  (visibles dans OpenIV / CodeWalker, là où tu as remplacé l'image)
-- =====================================================================
ConfigAfk.Screen = {
    Enabled = true,
    Txd = 'daddypvp_assettxt', -- fichier daddypvp_assettxt.ytd du mapping AFK (sans « .ytd »)
    Texture = 'mantikbuz', -- texture de l'écran (vue dans OpenIV : 1024x1024, DXT1)
    Size = 1024,       -- taille de la texture (1024 x 1024)
}

-- =====================================================================
--  « Ne pars pas ! » : quand un joueur veut quitter FiveM (écran « Retourner sous Windows »),
--  une incitation à passer en zone AFK s'affiche par-dessus.
-- =====================================================================
ConfigAfk.QuitPromo = {
    Enabled = true,
    NightHours = 13,     -- durée d'une « nuit » AFK pour le montant affiché (13 h = 30 000 € avec 1 000 €/h, ×3 max)
}
