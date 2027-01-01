local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)

Config = {}

Config.General = {
    ActionKey = 38,          -- touche E (ParislifeRP : avant 74 = H)
    StopKey   = 73,          -- ParislifeRP : X = arrêter le traitement automatique
    -- ParislifeRP : durée minimum d'une action, par type (ms)
    MinTime = {
        havrest   = 5000,      -- récolte : 5 s minimum
        transform = 5000,      -- traitement : 5 s minimum
    },
}

-- ParislifeRP : rond bleu foncé au sol, visible de loin (même couleur pour tous les points)
Config.Marker = {
    Type         = 1,                                  -- cylindre aplati = rond au sol
    Scale        = 1.6,                                -- diamètre (un point peut avoir MarkerScale)
    Height       = 0.25,                               -- épaisseur du rond
    ZOffset      = 0.97,                               -- descend le rond au niveau du sol
    Color        = { r = 15, g = 36, b = 99, a = 190 }, -- bleu foncé Parislife
    DrawDistance = 60.0,                               -- distance d'affichage (m)
    ShowLabel    = true
}

-- ParislifeRP : animation jouée pendant toute l'action, selon le type de point
-- (remplace l'animation « Animation » des points ; supprime une ligne pour garder celle du point)
Config.Animations = {
    havrest   = { dict = "amb@world_human_gardener_plant@male@base", name = "base", flag = 1 },  -- accroupi, cueille
    transform = { dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", name = "machinic_loop_mechandplayer", flag = 1 }, -- travaille debout sur la table
    sell      = { dict = "mp_common", name = "givetake1_a", flag = 49 },                           -- tend la marchandise
}

-- ParislifeRP : blips des points de récolte / traitement / vente sur la carte
-- (false = aucun ; le blip de la société dans Config.Jobs[...].Blips reste affiché)
Config.PointBlips = false

-- ParislifeRP : rotation des points (un seul point visible à la fois par champ)
-- Un point de la config + ses copies (/farmpoint add) forment un champ : le joueur ne voit
-- que le point actif ; une fois utilisé il disparaît et un autre, proche, apparaît.
Config.Rotation = {
    Types         = { havrest = true },   -- types concernés (ajoute transform = true pour le traitement)
    PickAmong     = 3,                    -- prochain point tiré parmi les 3 plus proches
    AvoidLast     = 3,                    -- ne revient pas sur les 3 derniers points utilisés
    Route         = true,                 -- itinéraire GPS vers le prochain point
    RouteDistance = 300.0,                -- itinéraire seulement à moins de 300 m (en train de farmer)
    ArrowDistance = 150.0,                -- flèche visible au-dessus du prochain point jusqu'à 150 m
    ArrowColor    = { r = 79, g = 134, b = 255, a = 210 },
    Blip          = true,                 -- point sur la carte / minimap
    BlipSprite    = 1,
    BlipColor     = 3,                    -- bleu
    BlipScale     = 0.75,
}

-- ParislifeRP : répartition du prix de vente (en %, prix = champ price du point de vente)
-- Ex. price = 300 et 50 / 50  =>  150 € en espèces pour l'employé, 150 € sur le compte de la société.
-- Un point de vente peut avoir sa propre répartition : Share = { Employee = 40, Society = 60 },
Config.SellShare = {
    Employee = 50,  -- part versée en espèces à l'employé
    Society  = 50,  -- part versée sur le compte de la société (society_<job>)
}

-- ParislifeRP : actions qui s'enchaînent toutes seules tant qu'il reste des objets
-- (le joueur appuie une fois sur E ; X pour arrêter, ou s'éloigner du point)
Config.AutoRepeat = {
    transform = true,   -- traitement automatique jusqu'à ne plus avoir de feuilles
    sell      = true,   -- vente automatique jusqu'à ne plus rien avoir à vendre
}

-- ParislifeRP : commande /farmpoint (ajouter / retirer des points en jeu)
Config.PointsAdmin = {
    Groups      = { "admin", "superadmin", "owner" }, -- groupes ESX autorisés
    RemoveRange = 5.0,                                -- /farmpoint remove : distance max du point à retirer
}

Config.Notification = {
    stop      = "Appuyez sur ~INPUT_VEH_SHUFFLE~ pour stopper l'action",
    sell      = "Appuyez sur ~INPUT_VEH_SHUFFLE~ pour vendre %s",
    havrest   = "Appuyez sur ~INPUT_VEH_SHUFFLE~ pour récolter %s",
    transform = "Appuyez sur ~INPUT_VEH_SHUFFLE~ pour transformer %s",
    error     = "Erreur : Type de marker inconnu",
    too_far   = "~r~Vous êtes trop loin, action annulée.",
    collect   = "Appuyez sur ~INPUT_VEH_SHUFFLE~ pour collecter le sac de billets",
    new_point = "~b~Nouveau point de collecte disponible !",
    cooldown  = "~r~Vous devez attendre %s secondes avant de pouvoir %s la mission.",
    mission_started = "~g~Mission démarrée ! Allez au point de collecte pour récupérer des sacs de billets",
    mission_stopped = "~r~Mission arrêtée."
}

Config.MoneyBags = {
    enabled = true,
    itemName = "sacbillets",
    moneyPerBag = 75,
    respawnTime = 0,
    missionCooldown = 30000, -- Cooldown de 30 secondes pour start/stop mission (30000)
    
    collectPoints = {
    { coords = vector3(-386.733, 6045.953, 31.501), label = "Point de collecte 1", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1153.756, -326.805, 69.205), label = "Point de collecte 2", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-56.917, -1752.175, 29.421), label = "Point de collecte 3", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-717.614, -915.880, 19.215), label = "Point de collecte 4", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-526.566, -1222.904, 18.455), label = "Point de collecte 5", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-846.304, -340.402, 38.687), label = "Point de collecte 6", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-2072.484, -317.190, 13.315), label = "Point de collecte 7", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-254.292, -692.464, 33.616), label = "Point de collecte 8", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(313.471, -280.089, 54.164), label = "Point de collecte 9", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(296.477, -894.072, 29.232), label = "Point de collecte 10", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },

    { coords = vector3(147.645, -1035.758, 29.343), label = "Point de collecte 11", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(146.933, -1035.215, 29.344), label = "Point de collecte 12", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(527.265, -160.715, 57.086), label = "Point de collecte 13", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-165.165, 232.731, 94.919), label = "Point de collecte 14", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-867.102, -186.992, 37.844), label = "Point de collecte 15", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-821.631, -1081.884, 11.132), label = "Point de collecte 16", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(5.134, -919.949, 29.558), label = "Point de collecte 17", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-1315.416, -835.921, 16.963), label = "Point de collecte 18", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-1314.466, -835.829, 16.963), label = "Point de collecte 19", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-1570.197, -546.651, 34.955), label = "Point de collecte 20", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },

    { coords = vector3(-710.016, -819.898, 23.730), label = "Point de collecte 21", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-717.705, -915.514, 19.215), label = "Point de collecte 22", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(289.012, -1256.545, 29.440), label = "Point de collecte 23", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(288.848, -1282.321, 29.641), label = "Point de collecte 24", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-30.243, -723.117, 44.228), label = "Point de collecte 25", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-867.513, -186.464, 37.844), label = "Point de collecte 26", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-821.382, -1073.246, 11.133), label = "Point de collecte 27", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1686.753, 4815.809, 42.008), label = "Point de collecte 28", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1701.207, 6426.569, 32.764), label = "Point de collecte 29", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1968.094, 3743.005, 32.272), label = "Point de collecte 30", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },

    { coords = vector3(1821.917, 3681.930, 34.244), label = "Point de collecte 31", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1171.523, 2702.448, 38.175), label = "Point de collecte 32", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(540.221, 2671.080, 42.156), label = "Point de collecte 33", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(2564.399, 2586.380, 38.016), label = "Point de collecte 34", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(2558.041, 349.049, 108.622), label = "Point de collecte 35", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(2558.050, 389.481, 108.623), label = "Point de collecte 36", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1077.692, -775.796, 58.218), label = "Point de collecte 37", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1138.018, -468.883, 66.732), label = "Point de collecte 38", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(1166.976, -456.388, 66.714), label = "Point de collecte 39", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(285.202, 143.569, 104.170), label = "Point de collecte 40", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },

    { coords = vector3(-1205.352, -324.110, 37.858), label = "Point de collecte 41", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-1205.618, -325.743, 37.858), label = "Point de collecte 42", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-2975.205, 380.141, 15.000), label = "Point de collecte 43", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-2956.876, 487.726, 15.462), label = "Point de collecte 44", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-2958.915, 487.705, 15.462), label = "Point de collecte 45", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-3144.112, 1127.415, 20.868), label = "Point de collecte 46", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-1305.378, -706.240, 25.322), label = "Point de collecte 47", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-717.614, -915.880, 19.215), label = "Point de collecte 48", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(-526.566, -1222.904, 18.455), label = "Point de collecte 49", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } },
    { coords = vector3(24.45, -945.97, 29.36), label = "Point de collecte 50", blip = { sprite = 500, color = 2, scale = 0.8, name = "Sac de billets" } }
}

}

Config.Jobs = {

    gruppe = {
        Logo = "Char_Gruppe6.png", -- ParislifeRP : logo de la notif d'annonce (dossier de dNotif)
        MissionSystem = true,
        Label = "Gruppe 6",
        Blips = {
            Position   = vector3(-1046.520874, -1351.041138, 5.621685),
            Sprite     = 477,
            Scale      = 0.8,
            Color      = 18,
            Name       = "Gruppe 6",
            Display    = 4,
            ShortRange = true
        },

        Announce = {
            open = {
                Title = "🛡️ Gruppe 6 🛡️",
                Subtitle = "~b~Annonce",
                Message = "Gruppe 6 est actuellement ouvert. ✅",
                Char = "CHAR_GRUPPE6"
            },

            close = {
                Title = "🛡️ Gruppe 6 🛡️",
                Subtitle = "~b~Annonce",
                Message = "Gruppe 6 est actuellement fermer. ❌",
                Char = "CHAR_GRUPPE6"
            },

            recruit = {
                Title = "🛡️ Gruppe 6 🛡️",
                Subtitle = "~b~Annonce",
                Message = "Gruppe 6 recrute ! \n\n🙋‍♂️ Postuler dès maintenant en nous contactant par telephone ou bien Radio D.",
                Char = "CHAR_GRUPPE6"
            },
        },

        Position = {
            [1] = {
                LabelBlips   = "Vente – Sac de billets",
                type         = "sell",
                SizeZone     = 1.5,
                coords       = vector3(-2947.680420, 483.390167, 15.452772),
                sellItem     = "sacbillets",
                count        = 1,
                price        = 400,   -- ParislifeRP : prix du sac de billets (avant 350)
                Share        = { Employee = 0, Society = 100 }, -- ParislifeRP : tout va à la société, rien à l'employé
                WaitPerItem  = 750,
                MarkerColor  = { r = 0,   g = 200, b = 255, a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },
        }
    },

    tabac = {
        Logo = "Char_paristabac.png", -- ParislifeRP : logo de la notif d'annonce (dossier de dNotif)
        Label = "Tabac",
        Blips = {
            Position   = vector3(5329.070312, -5263.334473, 32.744652),
            Sprite     = 369,
            Scale      = 0.9,   -- ParislifeRP : plus gros (avant 0.6)
            Color      = 2,     -- ParislifeRP : vert (avant blanc)
            Name       = "Tabac",
            Display    = 4,
            ShortRange = false  -- ParislifeRP : visible de partout sur la carte
        },

        Announce = {
            open = {
                Title = "👨‍🌾 Tabac",
                Subtitle = "~b~Annonce",
                Message = "Paris Tabac est actuellement ouvert. ✅",
                Char = "CHAR_PARISTABAC"
            },

            close = {
                Title = "👨‍🌾 Tabac",
                Subtitle = "~b~Annonce",
                Message = "Paris Tabac est actuellement fermé. ❌",
                Char = "CHAR_PARISTABAC"
            },

            recruit = {
                Title = "👨‍🌾 Tabac",
                Subtitle = "~b~Annonce",
                Message = "Paris Tabac recrute ! \n\n🙋‍♂️ Postuler dès maintenant en nous contactant par telephone ou bien Intra.",
                Char = "CHAR_PARISTABAC"
            },
        },

        Position = {
            [1] = {
                LabelBlips   = "Récolte – Feuilles de Tabac",
                type         = "havrest",
                SizeZone     = 1.5,
                coords       = vector3(5351.782227, -5262.975098, 33.442032),
                itemName     = "feuillestabac",
                itemPerItem  = 1,
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
                WaitPerItem  = 1000,
                MarkerColor  = { r = 200, g = 50,  b = 50,  a = 140 },
            },

            [2] = {
                LabelBlips   = "Traitement – Feuilles de Tabac",
                -- Heading = 0.0,  -- ParislifeRP : orientation face à la table (place-toi face à la table et fais /farmpoint heading)
                type         = "transform",
                SizeZone     = 1.5,
                coords       = vector3(5214.131348, -5128.177246, 6.214582),
                removeItem   = "feuillestabac",
                countRemove  = 2, 
                giveItem     = "tabac",
                countGive    = 1,
                WaitPerItem  = 1500,
                MarkerColor  = { r = 255, g = 150, b = 0,   a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },

            [3] = {
                LabelBlips   = "Vente – Tabac",
                type         = "sell",
                SizeZone     = 1.5,
                coords       = vector3(-765.635071, -916.896057, 21.078192),
                sellItem     = "tabac",
                count        = 1,
                price        = 300,   -- ParislifeRP : 150 € employé + 150 € société (voir Config.SellShare)
                WaitPerItem  = 750,
                MarkerColor  = { r = 0,   g = 200, b = 255, a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },
        }
    },
    fruitik = {
        Logo = "Char_fruitikcergy.png", -- ParislifeRP : logo de la notif d'annonce (dossier de dNotif)
        Label = "Fruitik",
        Blips = {
            Position   = vector3(189.938309, 6483.929688, 31.698915),
            Sprite     = 369,
            Scale      = 0.6,
            Color      = 0,
            Name       = "Fruitik",
            Display    = 4,
            ShortRange = true
        },

        Announce = {
            open = {
                Title = "🍏 Fruitik Cergy",
                Subtitle = "~b~Annonce",
                Message = "Fruitik Cergy est actuellement ouvert. ✅",
                Char = "CHAR_FRUITIKCERGY"
            },

            close = {
                Title = "🍏 Fruitik Cergy",
                Subtitle = "~b~Annonce",
                Message = "Fruitik Cergy est actuellement fermer. ❌",
                Char = "CHAR_FRUITIKCERGY"
            },

            recruit = {
                Title = "🍏 Fruitik Cergy",
                Subtitle = "~b~Annonce",
                Message = "Fruitik Cergy recrute ! \n\n🙋‍♂️ Postule dès maintenant en nous contactant par telephone ou Intra.",
                Char = "CHAR_FRUITIKCERGY"
            },
        },

        Position = {
            [1] = {
                LabelBlips   = "Récolte – Pommes",
                type         = "havrest",
                SizeZone     = 1.5,
                coords       = vector3(185.971756, 6495.524902, 31.537752),
                itemName     = "pommes",
                itemPerItem  = 1,
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
                WaitPerItem  = 750,
                MarkerColor  = { r = 200, g = 50,  b = 50,  a = 140 },
            },

            [2] = {
                LabelBlips   = "Traitement – Caisses de Pommes",
                type         = "transform",
                SizeZone     = 1.5,
                coords       = vector3(436.224640, 6454.110840, 28.745304),
                removeItem   = "pommes",
                countRemove  = 2, 
                giveItem     = "caissespommes",
                countGive    = 1,
                WaitPerItem  = 1500,
                MarkerColor  = { r = 255, g = 150, b = 0,   a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },

            [3] = {
                LabelBlips   = "Vente – Caisses de Pommes",
                type         = "sell",
                SizeZone     = 1.5,
                coords       = vector3(-765.635071, -916.896057, 21.078192),
                sellItem     = "caissespommes", 
                count        = 1,
                price        = 300,   -- ParislifeRP : 150 € employé + 150 € société (voir Config.SellShare)
                WaitPerItem  = 750,
                MarkerColor  = { r = 0,   g = 200, b = 255, a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },
        }
    },
    metaux = {
        Logo = "Char_metauxcergy.png", -- ParislifeRP : logo de la notif d'annonce (dossier de dNotif)
        Label = "Metaux",
        Blips = {
            Position   = vector3(1431.145264, 6345.729980, 23.985018),
            Sprite     = 369,
            Scale      = 0.6,
            Color      = 0,
            Name       = "Metaux Cergy",
            Display    = 4,
            ShortRange = true
        },

        Announce = {
            open = {
                Title = "🛠️ Metaux Cergy",
                Subtitle = "~b~Annonce",
                Message = "Metaux Cergy est actuellement ouvert. ✅",
                Char = "CHAR_METAUXCERGY"
            },

            close = {
                Title = "🛠️ Metaux Cergy",
                Subtitle = "~b~Annonce",
                Message = "Metaux Cergy est actuellement fermer. ❌",
                Char = "CHAR_METAUXCERGY"
            },

            recruit = {
                Title = "🛠️ Metaux Cergy",
                Subtitle = "~b~Annonce",
                Message = "Metaux Cergy recrute ! \n\n🙋‍♂️ Postule dès maintenant en nous contactant par telephone ou Intra.",
                Char = "CHAR_METAUXCERGY"
            },
        },

        Position = {
            [1] = {
                LabelBlips   = "Récolte – Fer",
                type         = "havrest",
                SizeZone     = 1.5,
                coords       = vector3(1418.054077, 6350.557617, 24.260973),
                itemName     = "fer",
                itemPerItem  = 1,
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
                WaitPerItem  = 1000,
                MarkerColor  = { r = 200, g = 50,  b = 50,  a = 140 },
            },

            [2] = {
                LabelBlips   = "Traitement – Ferailles",
                type         = "transform",
                SizeZone     = 1.5,
                coords       = vector3(92.598396, 6358.348145, 31.375860),
                removeItem   = "fer",
                countRemove  = 2, 
                giveItem     = "ferailles",
                countGive    = 1,
                WaitPerItem  = 1500,
                MarkerColor  = { r = 255, g = 150, b = 0,   a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },

            [3] = {
                LabelBlips   = "Vente – Ferailles",
                type         = "sell",
                SizeZone     = 1.5,
                coords       = vector3(-765.635071, -916.896057, 21.078192),
                sellItem     = "ferailles",
                count        = 1,
                price        = 300,   -- ParislifeRP : 150 € employé + 150 € société (voir Config.SellShare)
                WaitPerItem  = 750,
                MarkerColor  = { r = 0,   g = 200, b = 255, a = 140 },
                Animation = { dict = "pickup_object", name = "pickup_low", flag = 0, duration = 1500 },
            },
        }
    },

}

    Config.Armu = 
    
    {
    Position = { 
        vector3(-1021.396912, -1393.768188, 7.405401),
    },

    Weapons = {
        {
            label = "→ Pistolet",
            grade = {"all"},
            items = {
                { Items = "WEAPON_PISTOL", Count = 1 }
            }
        },
        {
            label = "→ Matraque",
            grade = {"all"},
            items = {
                { Items = "WEAPON_NIGHTSTICK", Count = 1 }
            }
        },
        {
            label = "→ Munitions",
            grade = {"all"},
            items = {
                { Items = "AMMO-9", Count = 30 }
            }
        },
    }
    
}

-- =====================================================================
--  ParislifeRP : compte de la société (menu F6)
-- =====================================================================
Config.Society = {
    -- Compte de la société : par défaut "society_<nom du job>" (ex. society_tabac).
    -- Pour un métier précis, ajoute  Society = "society_xxx"  dans son bloc Config.Jobs.

    BossGrades       = { "boss" },  -- noms de grade (job_grades.name) qui ont accès au patron
    ShowBalanceToAll = false,       -- true = tous les employés voient le solde (sinon : patron seulement)
    ShowEmployeesToAll = false,     -- true = tous les employés voient l'onglet Employés (sinon : patron seulement)

    HistoryDays      = 56,          -- jours d'historique gardés pour le graphique (8 semaines)
    PollMinutes      = 2,           -- fréquence de relevé du solde pour le graphique (minutes)
}
