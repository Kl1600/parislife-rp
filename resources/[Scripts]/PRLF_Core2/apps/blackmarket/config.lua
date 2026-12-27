local _ENV = PRLF2_Env('blackmarket') -- PRLF_Core2 : environnement isolé (ryze_blackmarket)
Ryze = {}
Ryze.Framework = "esx"
Ryze.Points = {
    {
        id = "bm_ped_1",
        type = "ped",
        position = vec4(5194.831055, -5135.014160, 3.348825, 77.60079956054688),
        showNotification = "Appuyez sur ~INPUT_CONTEXT~ pour ouvrir ~r~le marché noir",
        ped = {
            model = "a_f_m_bodybuild_01",
            scenario = "",
            animDict = "missfbi_s4mop",
            animName = "guard_beatup_kickidle",
            animFlag = 1,
            freeze = true,
            invincible = true,
            blockEvents = true,
            canRagdoll = false,
        },
    }
}

Ryze.DrawDistance = 3
Ryze.CompleteText = "Operation effectuee avec succes ! Verifie ton sac !"

Ryze.Items = {
    ["lockpick"] = {
        label         = "200 x Kit de Crochetage",
        price         = 50000,
        imageSrc      = "lockpick",
        type          = "other",
        quantity      = 200,
        revendication = "rich_district",
        cooldownDays  = 7,
    },

    ["weapon_pistol"] = {
        label         = "2 x Pistolet",
        price         = 400000,
        imageSrc      = "weapon_pistol",
        type          = "weapon",
        quantity      = 2,
        revendication = "rev_pistolet",
        cooldownDays  = 7,
    },

    ["weapon_snspistol"] = {
        label         = "2 x SNS",
        price         = 200000,
        imageSrc      = "weapon_snspistol",
        type          = "weapon",
        quantity      = 2,
        revendication = "rev_sns",
        cooldownDays  = 7,
    },

    ["ammo-9"] = {
        label         = "300 x Munitions 9",
        price         = 50000,
        imageSrc      = "ammo-9",
        type          = "ammo",
        quantity      = 200,
        revendication = "ammo_pistolet",
        cooldownDays  = 7,
    },

    ["ammo-rifle"] = {
        label         = "300 x Munitions 7.62",
        price         = 60000,
        imageSrc      = "ammo-rifle",
        type          = "ammo",
        quantity      = 200,
        revendication = "ammo_lourdes",
        cooldownDays  = 7,
    },

    ["ammo-45"] = {
        label         = "300 x Munitions 45",
        price         = 55000,
        imageSrc      = "ammo-45",
        type          = "ammo",
        quantity      = 200,
        revendication = "ammo_lourdes",
        cooldownDays  = 7,
    },

    ["telhack"] = {
        label         = "200 x Boitier ATM",
        price         = 50000,
        imageSrc      = "telhack",
        type          = "other",
        quantity      = 200,
        revendication = "bank_atm",
        cooldownDays  = 7,
    },

    ["weapon_flare"] = {
        label        = "200 x Flare",
        price        = 10000,
        imageSrc     = "weapon_flare",
        type         = "weapon",
        quantity     = 200,
        cooldownDays = 7,
    },

    ["weapon_molotov"] = {
        label        = "200 x Molotov",
        price        = 30000,
        imageSrc     = "weapon_molotov",
        type         = "weapon",
        quantity     = 200,
        cooldownDays = 7,
    },

    ["weapon_stickybomb"] = {
        label         = "1 x C4",
        price         = 200000,
        imageSrc      = "weapon_stickybomb",
        type          = "weapon",
        quantity      = 2,
        cooldownDays  = 7,
        revendication = "rev_c4"
    }
}

PRLF2_Done('blackmarket') -- PRLF_Core2 : fichier chargé jusqu'au bout
