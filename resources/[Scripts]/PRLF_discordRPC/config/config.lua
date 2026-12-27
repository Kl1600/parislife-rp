Config = Config or {}

Config.Inventory = 'ox_inventory'
Config.Discord = {
    Enabled = true,
    AppId = '1546180168714817578',
    Asset = '1024',
    AssetText = '🗼 Parislife RP 🗼',
    SmallAsset = '1024',
    SmallAssetText = 'En ligne',
    UpdateInterval = 60000,
    Buttons = {
        { label = "Rejoindre", url = "https://discord.gg/parislife" },
        { label = "Discord", url = "https://discord.gg/parislife" }, 
    }
}

Config.Notify = {
    Announcements = {
        {
            cron = '0 * * * *',
            subject = "Information",
            message = "Pour suivre toutes les actualités, rejoignez le Discord Officiel.\nDiscord.gg/parislife"
        },
        {
            cron = '15 */2 * * *',
            subject = "Boutique",
            message = "Découvrez une toute nouvelle dimension de plaisir sur notre Boutique.\n[Discord ou F5->Boutique]"
        },
        {
            cron = '45 */3 * * *',
            subject = "Casino",
            message = "N'oubliez pas de tourner votre roue GRATUITE au casino chaque jour \net tentez de remporter jusqu'à 150.000€ !"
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
    "debile", "debiles", "débile",
    "idiot", "idiote", "idiots",
    "imbecile", "imbeciles", "imbécile",
    "cretin", "cretine", "cretins", "crétin",
    "mongol", "mongole", "mongols",
    "taré", "tare", "tarés",
    "malade", "demeuré",
    "pd", "pede", "pedale", "pédé",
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
