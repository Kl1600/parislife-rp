Config = {}

Config.PlayerPed = {
    Animation = {
        PlayAnimation = true,
        dict = 'anim@amb@nightclub@peds@',
        anim = "rcmme_amanda1_stand_loop_cop",
    },
    ClothsSpawn = {
        male = {
            pants = 14,
            arms = 15,
            torse = 15,
            hands = 0,
            shoes = 34,
            accessories = 15,
            hair = -1
        },
        female = {
            pants = 15,
            arms = 15,
            torse = 15,
            hands = 0,
            shoes = 35,
            accessories = 15,
            hair = -1
        }
    }
}

Config.Utils = { -- https://forum.cfx.re/t/instructional-buttons/53283 (pour récupéré les numéros des touches)
    Scaleforms = {
        UseScaleForm = true,
        scaleforms = {
            -- { -- Futur maj
            --     controls = { 188, 187 },
            --     message = "Changer de caméra"
            -- },
            {
                controls = { 198, 225 },
                message = "Zoomer la caméra"
            },
            {
                controls = { 239, 225 },
                message = "Tourner le personnage"
            },
        }
    },
    -- ParislifeRP : studio de création de personnage de GTA Online (pièce fermée, toujours chargée).
    -- L'ancien emplacement (maison de Michael) était remplacé par une map custom et s'affichait mal.
    Coords = vec4(402.86, -996.55, -99.0, 180.0),

    -- ParislifeRP : où le joueur apparaît une fois son personnage créé (aéroport de Paris)
    SpawnAfterCreation = vec4(-1086.318726, -2813.168457, 26.114584, 328.659943), -- face à l'aéroport
    DefaultHeight = 180, -- taille enregistrée dans la base (la création ne la demande pas)
}

Config.UI = { -- Ne pas toucher pour ne rien cassé
    Fathers = {
        { name = "Benjamin", value = "benjamin" },
        { name = "Daniel",   value = "daniel" },
        { name = "Joshua",   value = "joshua" },
        { name = "Noah",     value = "noah" },
        { name = "Andrew",   value = "andrew" },
        { name = "Joan",     value = "joan" },
        { name = "Alex",     value = "alex" },
        { name = "Isaac",    value = "isaac" },
        { name = "Evan",     value = "evan" },
        { name = "Ethan",    value = "ethan" },
        { name = "Vincent",  value = "vincent" },
        { name = "Angel",    value = "angel" },
        { name = "Diego",    value = "diego" },
        { name = "Adrian",   value = "adrian" },
        { name = "Gabriel",  value = "gabriel" },
        { name = "Michael",  value = "michael" },
        { name = "Santiago", value = "santiago" },
        { name = "Kevin",    value = "kevin" },
        { name = "Louis",    value = "louis" },
        { name = "Samuel",   value = "samuel" },
        { name = "Anthony",  value = "anthony" },
        { name = "John",     value = "john" },
        { name = "Niko",     value = "niko" },
        { name = "Claude",   value = "claude" }
    },
    Mothers = {
        { name = "Hannah",    value = "hannah" },
        { name = "Audrey",    value = "audrey" },
        { name = "Jasmine",   value = "jasmine" },
        { name = "Giselle",   value = "giselle" },
        { name = "Amelia",    value = "amelia" },
        { name = "Isabella",  value = "isabella" },
        { name = "Zoe",       value = "zoe" },
        { name = "Ava",       value = "ava" },
        { name = "Camilla",   value = "camilla" },
        { name = "Violet",    value = "violet" },
        { name = "Sophia",    value = "sophia" },
        { name = "Eveline",   value = "eveline" },
        { name = "Nicole",    value = "nicole" },
        { name = "Ashley",    value = "ashley" },
        { name = "Grace",     value = "grace" },
        { name = "Brianna",   value = "brianna" },
        { name = "Natalie",   value = "natalie" },
        { name = "Olivia",    value = "olivia" },
        { name = "Elizabeth", value = "elizabeth" },
        { name = "Charlotte", value = "charlotte" },
        { name = "Emma",      value = "emma" },
        { name = "Misty",     value = "misty" }
    },
    -- ParislifeRP : tenues reprises de sotek_charcreator (config_outfit.lua)
    -- top / pants / shoes = numéros utilisés pour les miniatures de la liste
    -- les autres champs (format skinchanger) sont appliqués sur le personnage
    Cloths = {
        male = {
            {
                name = "Détente",
                top = 57, pants = 105, shoes = 9,
                tshirt_1 = 15, tshirt_2 = 0, torso_1 = 57, torso_2 = 0, decals_1 = 0, decals_2 = 0,
                arms = 6, pants_1 = 105, pants_2 = 0, shoes_1 = 9, shoes_2 = 0,
                helmet_1 = -1, helmet_2 = 0, ears_1 = -1, ears_2 = 0, bproof_1 = 0, bproof_2 = 0,
                bags_1 = 0, bags_2 = 0, glasses_1 = -1, glasses_2 = 0, chain_1 = 0, chain_2 = 0,
                mask_1 = 0, mask_2 = 0,
            },
            {
                name = "Street",
                top = 740, pants = 326, shoes = 30,
                tshirt_1 = 15, tshirt_2 = 0, torso_1 = 740, torso_2 = 0, arms = 6,
                pants_1 = 326, pants_2 = 0, shoes_1 = 30, shoes_2 = 0,
                glasses_1 = 5, helmet_1 = -1,
            },
            {
                name = "Business",
                top = 348, pants = 335, shoes = 150,
                tshirt_1 = 15, tshirt_2 = 0, torso_1 = 348, torso_2 = 0, arms = 1,
                pants_1 = 335, pants_2 = 1, shoes_1 = 150, shoes_2 = 0,
                chain_1 = 0, chain_2 = 0, helmet_1 = -1, glasses_1 = 5,
            },
        },
        female = {
            {
                name = "Détente",
                top = 73, pants = 0, shoes = 3,
                tshirt_1 = 15, tshirt_2 = 0, torso_1 = 73, torso_2 = 0, decals_1 = 0, decals_2 = 0,
                arms = 14, pants_1 = 0, pants_2 = 0, shoes_1 = 3, shoes_2 = 0,
                helmet_1 = -1, helmet_2 = 0, ears_1 = -1, ears_2 = 0, bproof_1 = 0, bproof_2 = 0,
                bags_1 = 0, bags_2 = 0, glasses_1 = -1, glasses_2 = 0, chain_1 = 0, chain_2 = 0,
                mask_1 = 0, mask_2 = 0,
            },
            {
                name = "Street",
                top = 75, pants = 41, shoes = 12,
                tshirt_1 = 3, tshirt_2 = 0, torso_1 = 75, torso_2 = 0, arms = 14,
                pants_1 = 41, pants_2 = 0, shoes_1 = 12, helmet_1 = -1,
            },
            {
                name = "Business",
                top = 77, pants = 6, shoes = 3,
                tshirt_1 = 14, tshirt_2 = 0, torso_1 = 77, torso_2 = 0, arms = 5,
                pants_1 = 6, pants_2 = 0, shoes_1 = 3, helmet_1 = -1, glasses_1 = 3,
            },
        }
    }
}
