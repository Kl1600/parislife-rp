DriveSchool = DriveSchool or {}

-- █▀ █▀▄ ▄▀▄ █▄ ▄█ ██▀ █   █ ▄▀▄ █▀▄ █▄▀
-- █▀ █▀▄ █▀█ █ ▀ █ █▄▄ ▀▄▀▄▀ ▀▄▀ █▀▄ █ █
DriveSchool.Core = "ESX" -- "ESX" / "QB-Core"


-- ▀█▀ █▀▄ ▄▀▄ █▄ █ ▄▀▀ █   ▄▀▄ ▀█▀ ██▀
--  █  █▀▄ █▀█ █ ▀█ ▄██ █▄▄ █▀█  █  █▄▄
DriveSchool.Translate = {
    ['open_menu'] = "Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'auto-école",
    ['menu.title'] = { icon = '', label = "Sélectionnez le type d'examen" },
    ['menu.theory_a'] = { icon = 'far fa-file-alt', label = "Théorie moto (%s$)" },
    ['menu.practical_a'] = { icon = 'fas fa-motorcycle', label = "Pratique moto (%s$)" },
    ['menu.theory_b'] = { icon = 'far fa-file-alt', label = "Théorie voiture (%s$)" },
    ['menu.practical_b'] = { icon = 'fas fa-car-side', label = "Pratique voiture (%s$)" },
    ['menu.theory_c'] = { icon = 'far fa-file-alt', label = "Théorie camion (%s$)" },
    ['menu.practical_c'] = { icon = 'fas fa-truck', label = "Pratique camion (%s$)" },

    ['exceeded_speed_limit'] = "Vous avez dépassé la limite de vitesse (%s/%s), la limite de vitesse est de %s kmh",
    ['vehicle_was_damaged'] = "Le véhicule a été endommagé (%s/%s)",
    ['exceeded_error_limit'] = "Vous avez dépassé la limite d'erreur, vous devez retourner à l'auto-école.",
    ['started_practical'] = "Vous avez commencé l'examen pratique, suivez les instructions des examinateurs.",
    ['complete_theory'] = "Appuyez sur ~INPUT_CONTEXT~ pour terminer l'examen pratique.",

    ['success_practical'] = "Félicitations, vous avez obtenu votre permis de conduire.",
    ['failed_practical'] = "Malheureusement, vous n'avez pas réussi à obtenir un permis de conduire.",

    ['the_maneuvering_area_is_occupied'] = "L'aire de manœuvre est occupée.",

    ['not_enough_cash'] = "Vous n'avez pas assez d'argent pour cet examen",
    ['not_enough_cash_and_bank'] =
    "Vous n'avez pas assez de liquidités et d'argent sur votre compte bancaire pour cet examen",
}


-- Position & Model du Ped NPC
DriveSchool.PositionCodePed = { x = 214.0132, y = -1399.648, z = 29.69364, h = 330.0 }
DriveSchool.PedModel = 'a_m_y_business_01'

-- Bulle « E Auto-école » au-dessus du moniteur
DriveSchool.PromptDistance = 15.0
DriveSchool.PromptLabel = "Auto-école"

DriveSchool.UseSoundsUI = true          -- Do you want to use interaction sounds in the UI?
DriveSchool.EnableBlur = true           -- Do you want to blur the background in the game when you have the UI running?

DriveSchool.PossibleChargeByBank = true -- if you set it true, when the player does not have enough cash, it will try to take it from his bank account

DriveSchool.EnableMaxSpeedLoop = true
DriveSchool.MaxSpeedLoopTimeout = 1000              -- if DriveSchool.EnableMaxSpeedLoop = true and exceeds the maximum speed, will have 1 second (1000 milliseconds) to reduce the speed, otherwise another error will be charged
DriveSchool.MaxSpeed = 100                          -- if you don't want a speed limit set nil
DriveSchool.SpeedMultiplier = 3.6                   -- kmh = 3.6 / mph = 2.236936

DriveSchool.MaxDriveErrors = 5                      -- How much maximum a player can get bugs for vehicle damage, on 5 will require going back to driving school and failing the test

DriveSchool.CheckIsManeuveringAreaIsOccupied = true -- If the maneuvering area is occupied, the practical exam will not start and the player will receive notification about it

DriveSchool.Examiner = {
    Enabled = true,            -- Do you want to use a ped as an examiner who sits with the player in the vehicle?
    SpokenCommands = true,
    SpokenLanguage = "FR",     -- "EN", "DE", "BG", "ES", "FR", "PT"
    PedModel = 'ig_fbisuit_01' -- https://wiki.rage.mp/index.php?title=Peds
}

DriveSchool.Licenses = {
    Theory = {
        ['A'] = { name = 'dmv', price = 150, enabled = true },
        ['B'] = { name = 'dmv', price = 100, enabled = true },
        ['C'] = { name = 'dmv', price = 500, enabled = true }
    },
    Practical = {
        ['A'] = { name = 'drive_bike', price = 450, enabled = true },
        ['B'] = { name = 'drive', price = 400, enabled = true },
        ['C'] = { name = 'drive_truck', price = 1500, enabled = true }
    }
}

DriveSchool.Questions = {
    ['A'] = {
        QuestionsCount = 18,   -- Number of all questions for the draw pool
        QuestionToAnswer = 18, -- Questions the player will have to answer
        NeedAnswersToPass = 1, -- Number of questions a player must answer correctly to pass the theory exam
    },
    ['B'] = {
        QuestionsCount = 17,
        QuestionToAnswer = 17,
        NeedAnswersToPass = 1,
    },
    ['C'] = {
        QuestionsCount = 5,
        QuestionToAnswer = 5,
        NeedAnswersToPass = 3,
    },
}

DriveSchool.Tasks = {
    { label = "Démarrer le moteur",                        id = 1 },
    { label = "Allume les phares",                         id = 2 },
    { label = "Avance tout droit",                         id = 3 },
    { label = "Gare toi en biais arrière",                 id = 4 },
    { label = "Quitte la zone de manœuvre",                id = 8 },
    { label = "Emprunte une route publique",               id = 9 },
    { label = "Arrête-toi avant le passage piéton",        id = 10 },
    { label = "Balade libre <span>0,00</span>km / 2,00km", id = 11 },
    { label = "Retourne à l'école de conduite",            id = 12 },
}

DriveSchool.Zones = {
    ["menu"] = {
        coords = vector3(214.7519, -1398.438, 30.58354),
        blip = { -- https://docs.fivem.net/docs/game-references/blips/
            sprite = 315,
            display = 4,
            scale = 0.8,
            color = 46,
            name = "Auto école"
        }
    },

    ["return_vehicle"] = {
        coords = vector3(214.4666, -1363.6554, 30.5875),
        marker = {
            id = 1,                     -- https://docs.fivem.net/docs/game-references/markers/
            color = { 255, 0, 0, 120 }, -- R(ed), G(reen), B(lue), A(lpha)
            scale = vec(1.5, 1.5, 0.75),
            bobUpAndDown = false,       -- jumping marker
            rotate = true               -- rotating marker
        },
        blip = {                        -- https://docs.fivem.net/docs/game-references/blips/
            sprite = 467,
            display = 4,
            scale = 0.7,
            color = 2,
            routeColor = 2,
            name = "Retour à l'auto-école"
        }
    }
}

DriveSchool.Practical = {
    ['Vehicles'] = { -- https://docs.fivem.net/docs/game-references/vehicle-models/
        A = 'pcj',
        B = 'autoek',
        C = 'boxville',
    },

    ['Marker'] = { -- https://docs.fivem.net/docs/game-references/markers/
        id = 20,
        size = vec(0.35, 0.35, 0.35),
        rotate = { 0.0, 180.0, 0.0 },
        rgba = { 255, 255, 0, 140 },
        rotataing = true
    },

    ['Blip'] = { -- https://docs.fivem.net/docs/game-references/blips/
        sprite = 270,
        display = 4,
        scale = 0.8,
        color = 28,
        routeColor = 28,
        name = "Point"
    },

    ['SpawnPoint'] = vector4(241.3974, -1412.8580, 30.4890, 315.6506),
}
