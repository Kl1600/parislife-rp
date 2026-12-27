ac = {
	esx = true,
	newESX = true,
	es_extended_name = "es_extended",
	-- Language 
	locale = 'fr',
	-- Si vous voulez utiliser un export de vos notifications dans client/utils.lua
	useCustomNotify = false,
	-- Utiliser la commande
	useCommand = true, 
	-- Raccourci clavier par défaut pour la commande '/radio'.
	commandKey = 'F7', -- ParislifeRP : même touche que l'ancienne radio (tgiann)
	-- Indique s'il faut se déconnecter de la radio lorsqu'il n'y a pas d'objet radio dans l'inventaire du joueur.
	noRadioDisconnect = true,
	-- Nombre de fréquences
	maximumFrequencies = 1000,
	-- Changement etape par etape
	frequencyStep = 0.01,
	-- Restrictins de jobs pour certains jobs
	RestrictedChannels = {
		-- ParislifeRP : fréquences réservées reprises de l'ancienne radio (tgiann)
		-- [17] = fréquences 17.00 à 17.99
		[15] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[17] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[18] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[19] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[20] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[25] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[90] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
		[99] = { name = { "police", "gn", "municipale", "gruppe6", "gruppe", "gouv", "douane", "ambulance", "pompier", "avocat" } },
	},
	radioEffect = true,
	-- effet lors de prise de parole
	radioAnimation = true,
	-- Touche par défault pour parler a la radio.
	radioKey = 'CAPITAL', -- ParislifeRP : Verr. Maj, comme l'ancienne radio
	-- Besoin d'un item ? 
	needItem = true, -- ParislifeRP : objet radio obligatoire, comme avant
	--Nom de l'item
	itemName = "radio",

	propName = 'prop_cs_hand_radio',

	List = true, --Activer la liste ou non
	RPName = true, -- ParislifeRP : noms RP dans la liste (comme l'ancienne radio) -- true = Afficher le noms des personnages / false = afficher le nom STEAM
	ShowListCommand = "radioliste", -- Command pour afficher ou non la liste
	CanModifyName = true,		-- Les joueurs peuvent modifier manuellement le nom affiché dans la liste ?
	ResetNameOnQuit = false,	-- ParislifeRP : le nom modifié reste après une déco / reco
	ChangeNameCommand = "modifiernom", 	-- Commande pour modifier son nom affiché dans la liste
	logsWebhook = "", --Webhook pour les logs de modif de nom
	CustomNameChannel = {
		-- ParislifeRP : nom affiché pour chaque fréquence réservée
		["15"] = "CHU 🚑",
		["17"] = "POLICE 👮",
		["18"] = "SAPEURS-POMPIERS 🧯",
		["19"] = "GENDARMERIE 👮",
		["20"] = "MUNICIPALE 👮",
		["25"] = "DOUANE 👮",
		["90"] = "GRUPPE 6",
		["99"] = "PRÉFECTURE",
	}
}

local file = LoadResourceFile('lfz_tph', ('locales/%s.lua'):format(ac.locale))
if not file then
	file = LoadResourceFile('lfz_tph', 'locales/fr.lua')
	CreateThread(function()
		error(('Locale file "%s" not found, fallbacking to default "fr".'):format(ac.locale), 0)
	end)
end

local data, err = load(file)
if err then error(err) end

---@diagnostic disable-next-line: need-check-nil
locales = data()

---@param key string
---@return string
function locale(key, ...)
	if locales[key] then
		return locales[key]:format(...)
	end
	return key
end

