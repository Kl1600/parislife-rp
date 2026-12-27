local _ENV = PRLF_Core.Env("tattoo") -- environnement isolé du module (évite les conflits de variables)

Config = {}

Config.PromptDistance = 15.0 -- distance à laquelle la bulle « E Salon de tatouage » apparaît
Config.OpenDistance = 2.0    -- distance pour ouvrir le menu (touche E)
Config.CameraShift = 0.42    -- décale le personnage vers la droite de l'écran (0 = centré)
Config.MaxPerVisit = 3       -- nombre max de tatouages achetés en une seule validation

-- Mode métier (comme la base) : si des tatoueurs sont en ville, c'est eux
-- qui prennent les clients en charge. Désactivé par défaut.
Config.JobMode = {
	Enabled = false,
	Job = "tattoo",                         -- nom du job ESX des tatoueurs
	AllowSelfServiceWhenNoEmployees = true, -- personne en ville = libre-service
	ServiceDistance = 3.0,                  -- distance max du client
	SocietyShare = 1.0,                     -- part du prix versée au coffre « society_<job> » (0 à 1)
	LockedMessage = "Un tatoueur doit vous prendre en charge.",
}

Config.AllTattooList = json.decode(LoadResourceFile(GetCurrentResourceName(), 'data/tattoos.json'))
Config.TattooCats = {
	{"ZONE_HAIR", "Cheveux (dégradés)", {vec(0.0, 0.7, 0.75), vec(0.6, -0.4, 0.75), vec(-0.6, -0.4, 0.75)}, vec(0.0, 0.0, 0.6)},
	{"ZONE_HEAD", "Tête", {vec(0.0, 0.7, 0.7), vec(0.7, 0.0, 0.7), vec(0.0, -0.7, 0.7), vec(-0.7, 0.0, 0.7)}, vec(0.0, 0.0, 0.5)},
	{"ZONE_TORSO", "Torse", {vec(0.0, 0.7, 0.2), vec(0.0, -0.7, 0.2)}, vec(0.0, 0.0, 0.2)},
	{"ZONE_LEFT_LEG", "La jambe gauche", {vec(-0.2, 0.7, -0.7), vec(-0.7, 0.0, -0.7), vec(-0.2, -0.7, -0.7)}, vec(-0.2, 0.0, -0.6)},
	{"ZONE_RIGHT_LEG", "Jambe droite", {vec(0.2, 0.7, -0.7), vec(0.7, 0.0, -0.7), vec(0.2, -0.7, -0.7)}, vec(0.2, 0.0, -0.6)},
	{"ZONE_LEFT_ARM", "Bras gauche", {vec(-0.4, 0.5, 0.2), vec(-0.7, 0.0, 0.2), vec(-0.4, -0.5, 0.2)}, vec(-0.2, 0.0, 0.2)},
	{"ZONE_RIGHT_ARM", "Bras droit", {vec(0.4, 0.5, 0.2), vec(0.7, 0.0, 0.2), vec(0.4, -0.5, 0.2)}, vec(0.2, 0.0, 0.2)},
}

Config.Shops = {
	vec(1322.6, -1651.9, 51.2),
	vec(-1153.6, -1425.6, 4.9),
	vec(322.1, 180.4, 103.5),
	vec(-3170.0, 1075.0, 20.8),
	vec(1864.6, 3747.7, 33.0),
	vec(-293.7, 6200.0, 31.4)
}

-- =====================================================================
--  Options reprises du salon de la base
-- =====================================================================

-- Blip et marqueur au sol
Config.Blip = { Enabled = true, Sprite = 75, Color = 1, Scale = 0.8, Label = "Salon de tatouage" }
Config.Marker = { Enabled = true, Type = 1, Size = vec(1.5, 1.5, 0.5), Color = { r = 15, g = 36, b = 99, a = 150 } }

-- Métier de tatoueur : quand un tatoueur est en ville, c'est lui qui tatoue
-- les clients (il choisit un joueur proche). Sans tatoueur connecté, les
-- joueurs peuvent se servir eux-mêmes (AllowSelfServiceWhenNoEmployees).
Config.Service = {
	Enabled = false,                       -- true pour activer le métier de tatoueur
	Job = "tattoo",                        -- nom du job ESX
	AllowSelfServiceWhenNoEmployees = true,
	ClientDistance = 3.0,                  -- distance max du client
	Society = "society_tattoo",            -- compte d'entreprise qui reçoit l'argent (nil = aucun)
	LockedMessage = "Un tatoueur doit vous prendre en charge.",
}

-- Le staff peut ouvrir le salon gratuitement, n'importe où : /tatouageadmin
Config.AdminCommand = "tatouageadmin"
Config.AdminGroups = { admin = true, superadmin = true }

-- Tatouages uniquement sur les personnages freemode (comme dans la base)
Config.FreemodeOnlyMessage = "Les tatouages ne sont disponibles que sur les personnages freemode."
