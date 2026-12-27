Config = Config or {}

Config.Inventory = 'ox_inventory'

Config.Notify = {
    Title = "~h~~b~Parislife RP",
    Icon = "CHAR_PARISLIFE",

    -- Annonces automatiques en notification Weazel News (dNotif).
    -- image : fichier dans web/shared/ (affiche avec le logo Parislife en haut à gauche)
    -- cron  : minute heure jour mois jour-de-semaine
    Weazel = {
        time = 10000,     -- durée d'affichage (ms)
        color = "BLEU",   -- couleur de la barre de temps
    },

    Announcements = {
        {
            cron = '0 * * * *',
            subject = "Information",
            image = "annonce_discord.png",
            message = "Pour suivre toutes les actualités, rejoignez le Discord Officiel.\ndiscord.gg/parislife"
        },
        {
            cron = '15 */2 * * *',
            subject = "Boutique",
            image = "annonce_boutique.png",
            message = "Découvrez une toute nouvelle dimension de plaisir sur notre Boutique.\nDiscord ou F5 > Boutique"
        },
        {
            cron = '45 */3 * * *',
            subject = "Casino",
            image = "annonce_casino.png",
            message = "N'oubliez pas de tourner votre roue GRATUITE au casino chaque jour\net tentez de remporter jusqu'à 150.000€ !"
        }
    }
}


Config.bannedWords = {
    "con", "conne", "cons", "connes",
    "connard", "connasse", "connards", "connasses",
    "fdp", "filsdepute", "fils2pute",
    "pute", "putain", "putes", "putasse",
    "salope", "salopes",
    "merde", "merdique", "merdeux",
    "encule", "enculé", "enculee", "encules", "enculés",
    "nique", "niquer", "niquez", "niqueur",
    "batard", "batarde", "batards", "bâtard",
    "abruti", "abrutie", "abrutis",
    "debile", "debiles", "dÃ©bile",
    "idiot", "idiote", "idiots",
    "imbecile", "imbeciles", "imbÃ©cile",
    "cretin", "cretine", "cretins", "créțin",
    "mongol", "mongole", "mongols",
    "taré", "tare", "tarés",
    "malade", "demeuré",
    "pd", "pede", "pedale", "pédédé",
    "tafiole", "sousmerde",
    "chien", "chiens",
    "porc", "porcs",
    "ordure", "ordures",
    "clochard", "clodo",
    "rat", "rats",
    "bouffon", "bouffonne",
    "branleur", "branleuse",
    "crevard", "crevards",
    "glandeur", "glandeuse",
    "sale", "crasseux",
    "boloss", "bolosse",
    "boulet", "boulets",
    "rageux", "rageuse",
    "noob", "newbie",
    "tocard", "tocards",
    "looser", "loser", "losers",
    "cassos", "casos",
    "tryhard", "camper",
    "cheater", "cheat", "cheats",
    "hacker", "hack",
    "afk",
    "freekill", "metagaming", "powergaming",
    "bite", "bites",
    "queue", "queues",
    "couille", "couilles", "couillon",
    "cul", "culs",
    "chatte", "chattes",
    "teub", "zboub", "zizi",
    "suce", "sucer", "suceur",
    "baise", "baiser", "baiseur",
    "porno", "porn", "pornhub",
    "nazi", "hitler", "reich",
    "negro", "nègre",
    "salejuif", "juifde merde",
    "salearabe", "arabe de merde",
    "bougnoule", "terroriste",
    "raciste", "racisme",
    "homophobe", "homophobie",
    "fuck", "fucking", "fucker",
    "shit", "bullshit",
    "bitch", "bitches",
    "ass", "asshole",
    "motherfucker",
    "retard", "retarded",
    "dumb", "stupid",
    "gay", "faggot",
    "tg", "ta gueule",
    "ntm", "nique ta mere",
    "mdrfdp",
    "ez", "easy",
    "trash", "toxic", "ragequit"
}




-- =====================================================================
--  Appels police (remplace la tablette lb-tablet)
--  Notification « Appuyez sur E pour prendre l'appel » + point GPS
-- =====================================================================
Config.Dispatch = {
    AcceptKey     = 38,     -- 38 = E (INPUT_CONTEXT)
    AcceptSeconds = 20,     -- temps pour prendre l'appel
    Sound         = true,   -- petit son à la réception
    NotifTime     = 10000,  -- durée de la notif dNotif (ms)
    -- logo dNotif selon le métier (fichiers du dossier de dNotif)
    Logos = { police = 'Char_pn.png', gn = 'Char_gn.png', municipale = 'Char_pn.png' },
    DefaultLogo = 'Char_pn.png',
    -- titre de la notif selon le métier
    Services = { police = 'Police', gn = 'Gendarmerie', municipale = 'Police Municipale' },
    -- ParislifeRP : métiers qui reçoivent AUSSI les appels d'un autre métier
    -- (un seul appel partagé : le premier qui appuie sur E le prend pour tout le monde)
    AlsoNotify = {
        police = { 'municipale' },
        gn     = { 'municipale' },
    },
    Blip = {
        Sprite         = 161,   -- cercle qui pulse
        Scale          = 1.2,
        Route          = true,  -- trace l'itinéraire GPS
        RemoveDistance = 40.0,  -- le point disparaît quand tu arrives sur place
        Colors = { high = 1, medium = 47, low = 3 }, -- rouge / orange / bleu
    },
}

-- =====================================================================
--  « Mes missions » du menu illégal (F7)
-- =====================================================================
Config.Missions = {
    Bonus = 30000,                -- bonus quand le joueur a fait TOUTES ses missions (puis le défi recommence)
    BonusAccount = 'black_money', -- compte du bonus : argent sale
    LoginNotifMinutes = 5,        -- notif « tu as des missions disponibles » X minutes après la connexion
    CheckSeconds = 30,            -- vérification des missions (fin de cooldown, mission faite)
    BlacklistJob2 = { 'unemployed2' }, -- job2 sans groupe illégal : pas de notifications
    NotifLogo = 'parislife.png',  -- logo de la notif dNotif
}
