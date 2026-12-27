local _ENV = PRLF_Core.Env("pole") -- environnement isolé du module

-- =====================================================================
--  PÔLE EMPLOI
-- =====================================================================
Config = {}

Config.Position = vector3(-262.433044, -905.990112, 32.313538) -- conseillère
Config.Heading = 67.24
Config.PedModel = "ig_drfriedlander"

Config.PromptDistance = 15.0 -- distance à laquelle la bulle « E Pôle Emploi » apparaît
Config.OpenDistance = 1.5    -- distance pour ouvrir le menu (touche E)

Config.Blip = { coords = vector3(-261.489380, -916.796997, 32.309277), sprite = 407, color = 0, scale = 0.7, label = "Pôle Emploi" }

-- Métiers proposés (ajoute un bloc pour ajouter un métier)
-- icon : "trash", "box", "car", "work"
Config.Jobs = {
    {
        id = "garbage", grade = 0,
        label = "Éboueur",
        description = "Ramasse les poubelles de la ville avec ton camion.",
        icon = "trash",
        gps = vector3(-321.560150, -1545.739990, 31.023024),
        gpsLabel = "le dépôt des éboueurs",
    },
    {
        id = "livreur", grade = 0,
        label = "Livreur Intérimaire",
        description = "Livre des colis aux quatre coins de la ville.",
        icon = "box",
        gps = vector3(60.489098, 110.650299, 79.080032),
        gpsLabel = "le dépôt de livraison",
    },
}

-- Métier / cité donnés quand on démissionne
Config.Unemployed = { job = "unemployed", job2 = "unemployed2" }
