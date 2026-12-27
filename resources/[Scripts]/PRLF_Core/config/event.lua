ConfigEvent = {
    StaffGroups     = { admin = true, superadmin = true },
    MinDuration     = 5,
    MaxDuration     = 60,
    DurationStep    = 5,
    MaxReward       = 50000,
    BrinksMaxPickups = 10,
}

-- ===================== Sons des zombies (Halloween) =====================
-- Joués avec interact-sound quand un zombie s'approche du joueur. Les fichiers
-- doivent être dans interact-sound/client/html/sounds/ (zombie1.ogg et zombie2.ogg).
ConfigEvent.ZombieSounds = {
    enabled  = true,
    files    = { "zombie1.ogg", "zombie2.ogg" }, -- un des deux au hasard
    distance = 12.0,  -- distance (m) à partir de laquelle le zombie « s'approche »
    volume   = 0.6,   -- 0.0 à 1.0
    cooldown = 10000, -- s'il reste près, le même zombie regrogne après ce délai (ms)
    hearDistance = 30.0, -- les joueurs à moins de X m du zombie entendent aussi le son

    bannerFile   = "zombie3.ogg", -- son joué pendant la notification de début d'Halloween
    bannerVolume = 0.6,
}

-- ===================== Événements automatiques =====================
-- Se déclenchent seuls, à heure fixe (heure de Paris), sans intervention du staff.
-- Image du message Discord de chaque événement (lien direct, ex. https://i.ibb.co/xxxx/image.png).
-- Vide = image commune « Événement en cours ».
ConfigEvent.WebhookImages = {
    brinks    = 'https://i.ibb.co/1f4MkBZf/event-fourgon.png',
    truck     = 'https://i.ibb.co/LhhmJWCF/fd.png',
    halloween = 'https://i.ibb.co/cKhVpwDn/event-halloween.png',
}

ConfigEvent.Auto = {
    enabled = true,

    -- Heures fixes de déclenchement (heure de Paris, 24h). Un événement au
    -- hasard parmi "presets" se lance à chacune de ces heures, une fois par
    -- jour et par horaire.
    fixedTimes = {
        { hour = 19, minute = 0 },   -- plateau de 18 h – 20 h : lance la montée
        { hour = 20, minute = 0 },
        { hour = 22, minute = 0 },
        { hour = 23, minute = 15 },  -- retient les joueurs quand la ville commence à se vider
    },

    -- Si true, attend qu'un événement en cours se termine avant de lancer
    -- celui prévu à l'heure fixe (au lieu de l'annuler).
    onlyIfNoActiveEvent = true,

    -- Liste des événements possibles : un est tiré au sort à chaque
    -- déclenchement automatique, et pour chacun, une position est aussi
    -- tirée au sort parmi "locations" (tu peux en mettre autant que tu veux).
    presets = {
        {
            eventType    = "brinks",
            vehicleModel = "brickade",
            duration     = 25, -- minutes
            reward       = 80000,
            maxPickups   = 10,
            guardCount   = 5,
            locations = {
                { coords = vector3(-317.874207, -1966.209229, 27.755272), heading = 0.0 },
                { coords = vector3(731.171814, -2399.281982, 20.838793), heading = 0.0 },
                { coords = vector3(421.915192, -1667.080811, 29.304359), heading = 48.0 },
                { coords = vector3(3935.803223, -4693.546875, 4.169953), heading = 286.27972412109375 },
                { coords = vector3(2336.235596, 5821.872070, 46.848244), heading = 130.29302978515625 },
                -- Ajoute d'autres positions ici, ex :
                -- { coords = vector3(0.0, 0.0, 0.0), heading = 90.0 },
            },
        },
        {
            eventType    = "truck",
            vehicleModel = "stockade",
            duration     = 20, -- minutes
            reward       = 20000,
            guardCount   = 2,
            locations = {
                { coords = vector3(1380.898438, 6563.794922, 17.142717), heading = 0.0 },
                { coords = vector3(99.559586, 6583.032715, 31.606583), heading = 223.0 }, 
                { coords = vector3(-2174.315918, 4269.931641, 48.941246), heading = 153.4461669921875 }, 
                { coords = vector3(-2193.580322, 3299.308105, 32.798328), heading = 276.3970031738281 }, 
                { coords = vector3(1380.898438, 6563.794922, 17.142717), heading = 0.0 },
                -- Ajoute d'autres positions ici, ex :
                -- { coords = vector3(0.0, 0.0, 0.0), heading = 90.0 },
            },
        },

        -- 🎃 HALLOWEEN : chasse aux citrouilles (+ zombies)
        -- Des citrouilles sont cachées au hasard dans un cercle de "radius"
        -- mètres autour de la position tirée. Chaque citrouille ramassée
        -- rapporte reward / pumpkinCount en espèces, et peut réveiller des
        -- zombies autour du joueur. Le meilleur chasseur est annoncé à la fin.
        {
            eventType       = "halloween",
            duration        = 20,      -- minutes
            reward          = 30000,   -- total partagé entre toutes les citrouilles (ici 2 000€ / citrouille)
            pumpkinCount    = 15,      -- nombre de citrouilles cachées (max 60)
            radius          = 60.0,    -- rayon de la zone de recherche (mètres)
            pumpkinModel    = "prop_veg_crop_03_pump", -- prop de la citrouille
            -- itemReward   = { name = "bonbon", count = 1 }, -- objet ox_inventory donné en plus par citrouille (optionnel)

            zombieChance    = 1.0,     -- chance (0 à 1) de réveiller des zombies à chaque citrouille (1.0 = 100 %)
            zombiesPerSpawn = 2,       -- zombies qui apparaissent à chaque fois
            maxZombies      = 30,      -- maximum de zombies sur tout l'événement (30 max)
            zombieModel     = "u_m_y_zombie_01",
            randomZombiePlayers = 20,  -- au début de l'événement, X joueurs au hasard sur tout le serveur réveillent des zombies autour d'eux (0 = désactivé)

            ambiance        = true,    -- météo « Halloween » (brume, nuit rouge) dans la zone uniquement

            -- Uniquement en octobre : hors de cette période, l'événement Halloween n'est plus tiré au sort
            -- (il revient tout seul le 1er octobre). /testautoevent halloween permet toujours de le forcer.
            activeDates = { from = { month = 10, day = 1 }, to = { month = 10, day = 31 } },

            locations = {
                { coords = vector3(-1680.9, -291.0, 51.9), heading = 0.0 },  -- Église / cimetière de Hill Valley
                { coords = vector3(195.1, -933.8, 30.7), heading = 0.0 },    -- Legion Square
                -- Ajoute d'autres positions ici (au sol, au centre de la zone de recherche)
            },
        },
    },
}
