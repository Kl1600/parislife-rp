local displayOnscreenKeyboard = DisplayOnscreenKeyboard
function DisplayOnscreenKeyboard(p0, windowTitle, p2, defaultText, defaultConcat1, defaultConcat2, defaultConcat3, maxInputLength)
    return displayOnscreenKeyboard(p0 or false, windowTitle or "FMMC_KEY_TIP8", p2 or "", defaultText or "", defaultConcat1 or "", defaultConcat2 or "", defaultConcat3 or "", maxInputLength or 100)
end

Clothes = Clothes or {}

-- Prix du magasin (payés avec le compte ci-dessous)
Clothes.Account = 'bank'
Clothes.Currency = '€'
Clothes.Prices = {
    item = 50,       -- un article acheté seul (bouton « Valider »)
    outfit = 100,    -- une tenue complète (bouton « Créer »)
    duplicate = 100, -- dupliquer la tenue portée
}

-- Bulle « E » au-dessus du point
Clothes.PromptDistance = 15.0 -- distance d'affichage de la bulle
Clothes.OpenDistance = 2.5    -- distance pour pouvoir appuyer sur E
Clothes.PromptHeight = 1.5    -- hauteur de la bulle au-dessus du point

-- Notifications (dNotif, style Parislife RP)
Clothes.NotifTime = 5000
Clothes.NotifSubtitle = "Général"

if not IsDuplicityVersion() then
    function Clothes.Notify(msg)
        exports.dNotif:SendBrandNotif(tostring(msg or ""), Clothes.NotifTime, Clothes.NotifSubtitle)
    end
end

Clothes.Pos = {
    {name = "clothes", pos = vector3(10.835128, 6514.613281, 31.877850 -0.9),},
    {name = "clothes", pos = vector3(1695.7196, 4829.3579, 42.0631 -0.9),},
    {name = "clothes", pos = vector3(-1107.780640, 2708.360352, 19.107870 -0.9),},
    {name = "clothes", pos = vector3(1190.396851, 2713.033936, 38.222641 -0.9),},
    {name = "clothes", pos = vector3(-3173.419678, 1039.313843, 20.863211 -0.9),},
    {name = "clothes", pos = vector3(-1456.024292, -242.196457, 49.808498 -0.9),},
    {name = "clothes", pos = vector3(-707.039246, -159.385132, 37.415138 -0.9),},
    {name = "clothes", pos = vector3(-160.464890, -296.423859, 39.733276 -0.9),},
    {name = "clothes", pos = vector3(-1188.551636, -765.615173, 17.320229 -0.9),},
    {name = "clothes", pos = vector3(-829.304199, -1074.263306, 11.328112 -0.9),},
    {name = "clothes", pos = vector3(428.072906, -800.252441, 29.491138 -0.9),},
	{name = "clothes", pos = vector3(4489.720215, -4453.452148, 4.366461 -0.9)},
    {name = "mask", pos = vector3(-1337.2, -1277.13, 4.88 - 0.9)},
} 

Clothes.Blacklist = {
    ears_1 = {},
    watches_1 = {},
    bproof_1 = {},
    bracelets_1 = {},
    torso_1 = {
        m = {
            [6] = false,
            [636] = false,
            [334] = false,
            [308] = false,
            [298] = false,
            [297] = false,
            [296] = false,
            [191] = false,
            [603] = false,
            [614] = false,
            [686] = false,
            [684] = false,
            [688] = false,
            [683] = false,
            [690] = false,
            [655] = false,
            [654] = false,
            [638] = false,
            [685] = false,
        },
        f = {
            [584] = false, 
        },
    },
    tshirt_1 = {
        m = {
            [23] = false, 
        },
        f = {
            [4] = false, 
        },
    },
    arms = {},
    pants_1 = { 
        m = {
            [2] = false, 
            [116] = false, 
        },
        f = {
            [5] = false, 
        },
    },
    shoes_1 = {
        m = {
            [156] = false, 
            [199] = false,
            [194] = false,
            [191] = false,
            [192] = false,
            [186] = false,
            [159] = false,
            [148] = false,
            [123] = false,
            [92] = false,
            [31] = false,
            [28] = false,
            [176] = false,
            [187] = false,
            [165] = false,
            [170] = false,
            [172] = false,
            [151] = false,
            [198] = false,
            [150] = false,
            [147] = false,
            [183] = false,
            [181] = false,
            [179] = false,
            [149] = false,
            [153] = false,
            [185] = false,
        },
        f = {
            [4] = false, 
        },
    },
    helmet_1 = {
        m = {
            [4] = false, 
        },
        f = {
            [3] = false, 
        },
    },
    chain_1 = {
        m = {
            [188] = false,
        },
        f = {
            [15] = false, 
        },
    },
    --bproof_1 = {
    --    [0] = true, 
    --},
    decals_1 = {
        m = {
            [9] = false, 
        },
        f = {
            [9] = false, 
        },
    },
    bags_1 = {
        m = {
            [23] = false,
            [117] = false, 
        },
        f = {
            [23] = false, 
        },
    },
    mask_1 = {},
    glasses_1 = {}
}