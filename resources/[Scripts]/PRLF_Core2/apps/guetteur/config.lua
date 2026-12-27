local _ENV = PRLF2_Env('guetteur') -- PRLF_Core2 : environnement isolé (Noxis_Guetteur)
Config = {}
Config.Webhook = "https://discordapp.com/api/webhooks"

Config.PoliceJobs = {
    ['police'] = true,
    ['gn'] = true,
    ['municipale'] = true
}

Config.AlertSettings = {
    PlayerRadius = 300.0, -- Distance : Jusqu'où on entend le "HARA" quand un VRAI JOUEUR crie (en mètres)
    NPCRadius = 300.0,    -- Distance : Jusqu'où on entend le "HARA" quand le PNJ crie (en mètres)
    Cooldown = 20000,     -- Temps d'attente entre deux cris (en ms)
    DisappearTime = 600   -- Temps de disparition si chassé (en secondes)
}

Config.Guetteurs = {
    {
        id = 'ballas_spotter',                                       -- ID Unique  vec3(833.862244, -266.053070, 65.743729)
        model = 'g_m_y_ballaeast_01',                                -- Modèle du PNJ
        coords = vector4(833.862244, -266.053070, 65.743729, 35.24), -- Position (x, y, z, h)
        price = 50,                                                  -- Prix pour activer
        radius = 50.0,                                               -- Rayon de détection des flics
        animDict = 'amb@world_human_smoking@male@male_a@base',       -- Animation (optionnel)
        animName = 'base'
    },
    -- Tu peux ajouter d'autres guetteurs ici
    {
        id = 'families_spotter',
        model = 'g_m_y_famca_01',
        coords = vector4(896.032471, -320.876465, 68.425194, 200.94),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'goutteor',
        model = 'g_m_y_famca_01',
        coords = vector4(-1100.387329, -1636.767944, 4.447733, 311.240),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'goutteorr',
        model = 'g_m_y_famca_01',
        coords = vector4(-1126.240234, -1585.000854, 4.389112, 33.52),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'barbes',
        model = 'g_m_y_famca_01',
        coords = vector4(-254.793335, -1583.878174, 35.991386, 236.348),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'barbes2',
        model = 'g_m_y_famca_01',
        coords = vector4(-181.302658, -1500.222412, 32.469440, 323.05),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'belleville',
        model = 'g_m_y_famca_01',
        coords = vector4(104.524475, -1955.122803, 20.712111, 3.19),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'bellevillee',
        model = 'g_m_y_famca_01',
        coords = vector4(60.403416, -1911.710205, 21.646685, 314.50),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'athena',
        model = 'g_m_y_famca_01',
        coords = vector4(-2382.148682, 168.525940, 174.630173, 3.41),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'athenaa',
        model = 'g_m_y_famca_01',
        coords = vector4(-2322.656250, 360.125366, 174.630371, 291.99),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'chapelle',
        model = 'g_m_y_famca_01',
        coords = vector4(-793.566101, -820.960083, 20.743298, 176.98),
        price = 50,
        radius = 3.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'chapellee',
        model = 'g_m_y_famca_01',
        coords = vector4(-808.882935, -757.567810, 20.878212, 89.16),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'clignancourt',
        model = 'g_m_y_famca_01',
        coords = vector4(839.812561, -2322.258789, 23.467903, 264.70),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'clignancourtt',
        model = 'g_m_y_famca_01',
        coords = vector4(770.268494, -2384.911865, 21.907475, 86.41),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'sarcelles',
        model = 'g_m_y_famca_01',
        coords = vector4(1368.693359, 6588.405762, 17.266582, 260.13),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },

    {
        id = 'sarcelless',
        model = 'g_m_y_famca_01',
        coords = vector4(1368.044067, 6526.884277, 21.922825, 168.34),
        price = 50,
        radius = 50.0,
        animDict = 'amb@world_human_stand_impatient@male@no_sign@base',
        animName = 'base'
    },
}

PRLF2_Done('guetteur') -- PRLF_Core2 : fichier chargé jusqu'au bout
