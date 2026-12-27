local _ENV = PRLF2_Env('justice') -- PRLF_Core2 : environnement isolé (PRLF_Justice)
Config = {}
Config.Armu = {
    Position = {
        vector3(1777.461670, 3646.785889, 35.640591),
    },

    Weapons = {
        {
            label = "→ Pistolet",
            grade = { "all" },
            items = {
                { Items = "WEAPON_PISTOL", Count = 1 }
            }
        },
        {
            label = "→ Tazer",
            grade = { "all" },
            items = {
                { Items = "WEAPON_STUNGUN", Count = 1 }
            }
        },
        {
            label = "→ Matraque",
            grade = { "all" },
            items = {
                { Items = "WEAPON_NIGHTSTICK", Count = 1 }
            }
        },
        {
            label = "→ Munitions",
            grade = { "all" },
            items = {
                { Items = "AMMO-9", Count = 30 }
            }
        },
    }

}

PRLF2_Done('justice') -- PRLF_Core2 : fichier chargé jusqu'au bout
