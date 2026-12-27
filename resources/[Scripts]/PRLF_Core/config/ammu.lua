local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)

Config = {}

Config.Locale = "fr" -- "fr" or "en"
Config.Color = "~r~"
Config.ColorRGB = { r = 222, g = 50, b = 50 }
Config.DrawDistance = 2.0      -- distance pour ouvrir le menu (touche E)
Config.PromptDistance = 15.0   -- distance à laquelle la bulle « E Armurerie » apparaît
Config.PromptLabel = "Armurerie"
Config.ShowPed = true
Config.itemWeapon = true
Config.RequirePPA = true
Config.PricePPA = 99990000

Config.Webhook = {
    State = true, 
}

-- true for sale and false for the reverse
Config.Etat = {
    NoLethal = true,
    Lethal = true,
    Ammo = true
}

Config.Type = {
    ["NoLethal"] = {
        label = "Armes Blanche",
        description = "Accessible à tous les citoyens."
    },
    ["Line"] = true,
    ["NoLethalVIP"] = {
        label = "Armes Blanche VIP", 
        description = "Nécessite le VIP: ~y~GOLD~s~, ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+",
        VIP = {"gold", "diamond", "secret", "secrett"}
    },
    ["Line"] = true,
    ["RyzeTest"] = {
        label = "~y~Armes Lourdes Exclusives",
        description = "Nécessite le VIP: ~y~GOLD~s~, ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+", 
        VIP = {"diamond", "secret", "secrett"}
    },
    ["AccsVIP"] = {
        label = "Accessoires Armes",
        description = "Nécessite le VIP: ~y~GOLD~s~, ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+",
        VIP = {"diamond", "secret", "secrett"}
    },
    ["AccsVIP2"] = {
        label = "Objets & Munitions",
        description = "Nécessite le VIP: ~y~GOLD~s~, ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+",
        VIP = {"diamond", "secret", "secrett"}
    },
    ["AccsVIP3"] = {
        label = "Skins & Camouflages Armes",
        description = "Nécessite le VIP: ~y~GOLD~s~, ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+",
        VIP = {"diamond", "secret", "secrett"}
    },
    ["Divers"] = {
        label = "~b~Divers 💣",
        description = "Nécessite le VIP: ~b~DIAMOND~s~, ~r~SECRET ou ~r~SECRET+",
        VIP = {"diamond", "secret", "secrett"}
    },
    ["AccsVIP4"] = {
        label = "~r~Armes Permanentes SECRET 💀",
        description = "Nécessite le VIP: ~r~SECRET ou SECRET+ !",
        VIP = {"secret", "secrett"}
    },
    ["AccsVIP5"] = {
        label = "~r~Armes Permanentes SECRET+ 💀",
        description = "Nécessite le VIP: ~r~SECRET+ uniquement !",
        VIP = {"secrett"}
    },
}

-- Weapon on the Menu (if you use the weapons in item use your db if not use the gta wiki)
-- Photos du menu : prises automatiquement dans ox_inventory (web/images/<Name>.png).
-- Pour une autre photo, ajoute Image = "nom_du_fichier.png" (dans ox_inventory/web/images)
-- ou Image = "https://..." à l'arme concernée.
Config.Weapon = {
    -- ParislifeRP : catégorie Divers (à partir du VIP DIAMOND), 5 achats max par jour
    { Label = "Mortier 8 coups", Name = "WEAPON_MORTIER8", Price = 5000, VIP = {"diamond", "secret", "secrett"}, type = "Divers",
        Journalier = 5,
    },
    { Label = "Mortier 300 coups", Name = "WEAPON_MORTIER300X", Price = 10000, VIP = {"diamond", "secret", "secrett"}, type = "Divers",
        Journalier = 5,
    },
    { Label = "Couteau", Name = "WEAPON_KNIFE", Price = 20000, type = "NoLethal" },
    { Label = "Batte de Baseball", Name = "WEAPON_BAT", Price = 25000, type = "NoLethal" },
    { Label = "Hache", Name = "WEAPON_BATTLEAXE", Price = 25000, type = "NoLethal" },
    { Label = "Poing Américain", Name = "WEAPON_KNUCKLE", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Katana Noir", Name = "WEAPON_BLACKKATANA", Price = 20000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Queue de Billard", Name = "WEAPON_POOLCUE", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" }, 
    { Label = "Clé à Molette", Name = "WEAPON_WRENCH", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" }, 
    { Label = "Poignard", Name = "WEAPON_DAGGER", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" }, 
    { Label = "Bouteille en verre", Name = "WEAPON_BOTTLE", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Pied de Biche", Name = "WEAPON_CROWBAR", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Club de Golf", Name = "WEAPON_GOLFCLUB", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Marteau", Name = "WEAPON_HAMMER", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Machette", Name = "WEAPON_HATCHET", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Hache de Viking", Name = "WEAPON_STONE_HATCHET", Price = 10000, VIP = {"gold", "diamond", "secret", "secrett"}, type = "NoLethalVIP" },
    { Label = "Kevlar", Name = "armour", Price = 50000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",       
        Journalier = 1,
    },
    { Label = "Grenade Fumigène", Name = "WEAPON_SMOK2GRENADE", Price = 500, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",       
        Journalier = 10,
    },
    { Label = "Flare", Name = "WEAPON_FLARE", Price = 100, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",       
        Journalier = 10,
    },
    { Label = "Munitions de 9.mm", Name = "AMMO-9", Price = 20, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",          
        Journalier = 100,
    },
    { Label = "Munitions de Pistolet Lourd", Name = "AMMO-45", Price = 30, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",          
    Journalier = 100,
    },
    { Label = "Munitions de Fusil à Pompe", Name = "AMMO-SHOTGUN", Price = 80, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",          
        Journalier = 100,
    },
    { Label = "Munitions M4/AK..", Name = "AMMO-RIFLE", Price = 100, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP2",  
        Journalier = 100,
    },
    { Label = "Secret+ Munitions Lourdes", Name = "AMMO-RIFLE", Price = 100, VIP = {"secrett"}, type = "AccsVIP2",  
        Journalier = 200,
    },
    { Label = "Secret+ Munitions Sniper", Name = "AMMO-SNIPER", Price = 100, VIP = {"secrett"}, type = "AccsVIP2",  
        Journalier = 200,
    },
    { Label = "Lampe de poche Tactique", Name = "at_flashlight", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP",         Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Lampe de poche Tactique AK47", Name = "flashlight", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP",         Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Silencieux", Name = "at_suppressor_light", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Silencieux M4/AWP", Name = "at_suppressor_heavy", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Silencieux AK47", Name = "suppressor", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Poignée AK47", Name = "grip", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Poignée M4", Name = "at_grip", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Viseur M4", Name = "at_scope_medium", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Viseur MP5", Name = "at_scope_macro", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Viseur 1 AK47", Name = "scope1", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Viseur 2 AK47", Name = "scope2", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Viseur MPK11", Name = "mpk11_diamondsoul_scope2", Price = 1000, VIP = {"secrett"}, type = "AccsVIP", Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Double Chargeur Pistolet", Name = "at_clip_extended_pistol", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", 
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Double Chargeur M4", Name = "at_clip_extended_rifle", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", 
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Double Chargeur SMG", Name = "at_clip_extended_smg", Price = 1000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP", 
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Double Chargeur AK47", Name = "clip_extended", Price = 1000, VIP = {"secret", "secrett"}, type = "AccsVIP", 
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Double Chargeur WOLFRIFLE", Name = "at_clip_default", Price = 1000, VIP = {"secrett"}, type = "AccsVIP", 
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage OR Arme", Name = "at_skin_luxe", Price = 15000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage Gris", Name = "at_skin_camo", Price = 15000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage Vert", Name = "at_skin_woodland", Price = 15000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP3",
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage ++", Name = "at_skin_skull", Price = 15000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage USA", Name = "at_skin_brushstroke", Price = 15000, VIP = {"diamond", "secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage 1 AK47", Name = "camo1", Price = 15000, VIP = {"secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage 2 AK47", Name = "camo2", Price = 15000, VIP = {"secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { Label = "Camouflage 3 AK47", Name = "camo3", Price = 15000, VIP = {"secret", "secrett"}, type = "AccsVIP3" ,
    Limit = {
        count = 1, -- Il peut en acheter 2 armes max
        time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
    }
    },
    { 
        Label = "M4A1", 
        Name = "WEAPON_CARBINERIFLE", 
        Price = 200000, 
        VIP = {"diamond", "secret", "secrett"}, 
        type = "RyzeTest",
        Limit = {
            count = 1, -- Il peut en acheter 2 armes max
            time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
        }
    },
    { 
        Label = "MP5", 
        Name = "WEAPON_SMG", 
        Price = 100000, 
        VIP = {"diamond", "secret", "secrett"}, 
        type = "RyzeTest",
        Limit = {
            count = 1, -- Il peut en acheter 2 armes max
            time = 31 * 24 * 60 * 60 -- Lorsqu'il achète une arme il a un délai de 7 jours avant de pouvoir en racheter une autre (Depend de la limite)
        }
    },
    {
        Label = "AK 47", 
        Name = "WEAPON_AK_47_CHR", 
        Price = 1,
        VIP = {"secret", "secrett"}, 
        type = "AccsVIP4",
        Limit = {
            perms = true
        }
    },
    {
        Label = "AWP SNIPER", 
        Name = "WEAPON_AWP", 
        Image = "nui://PRLF_Core/html/boutique/img/weapons/vip_awp.png", -- photo du menu
        Price = 1, 
        VIP = {"secrett"}, 
        type = "AccsVIP5",
        Limit = {
            perms = true
        }
    },
    {
        Label = "WOLF RIFLE", 
        Name = "WEAPON_WOLFRIFLE_CANDLE", 
        Image = "nui://PRLF_Core/html/boutique/img/weapons/vip_wolfrifle.png", -- photo du menu
        Price = 1, 
        VIP = {"secrett"}, 
        type = "AccsVIP5",
        Limit = {
            perms = true
        }
    },
    {
        Label = "M249", 
        Name = "WEAPON_M249_ALLSTAR", 
        Image = "nui://PRLF_Core/html/boutique/img/weapons/vip_m249.png", -- photo du menu
        Price = 1, 
        VIP = {"secrett"}, 
        type = "AccsVIP5",
        Limit = {
            perms = true
        }
    },
    {
        Label = "SHOTGUN SHARK", 
        Name = "WEAPON_SHOTGUNSHARK", 
        Image = "nui://PRLF_Core/html/boutique/img/weapons/weapon_shotgunshark.png", -- photo du menu (absente d'ox_inventory)
        Price = 1, 
        VIP = {"secrett"}, 
        type = "AccsVIP5",
        Limit = {
            perms = true
        }
    },
    {
        Label = "MPK11", 
        Name = "WEAPON_MPK11_DIAMONDSOUL", 
        Image = "nui://PRLF_Core/html/boutique/img/weapons/WEAPON_MPK11_DIAMONDSOUL", -- photo du menu (absente d'ox_inventory)
        Price = 1, 
        VIP = {"secrett"}, 
        type = "AccsVIP5",
        Limit = {
            perms = true
        }
    }
    
}

-- Info Blips
Config.Blips = {
    Show = true, 
    Name = "Armurerie",
    Modele = 110,
    Color = 1,
    Size = 0.7,
}

Config.Pos = {
    { Ped = "a_m_y_beachvesp_01", Coords = vector3(810.12, -2159.01, 29.62), Heading = 358.68 },
    { Ped = "a_m_y_beachvesp_01", Coords = vector3(22.99, -1105.59, 29.80), Heading = 160.90 },
}

Config.PercentagePannel = 0.0
