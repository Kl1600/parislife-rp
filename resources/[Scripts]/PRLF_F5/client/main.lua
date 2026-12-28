ESX = exports.es_extended:getSharedObject()

local SpeedZone = {}
open = false
local deleteMode = false
local previewPropMenu = nil
local changeListPapier = 1
local keyIndex = 1
local inputSearch = nil

Objects = {}
RyzeMenu = {
	Keys = {},
	cooldown = true,
	PrDelete = {},
	cross = false,
	Society = {
		Money = 0
	},
	PrevObject = nil,

	PropsData = {},
	PropsCat = nil,
	Billing = {},

	job2Employeesr = {},
	MapActive = not IsRadarHidden(),
	HudActive = true,
	Indexaccesories = 1,
	IndexClothes = 1,
	Indexdoor = 1,
	DoorState = {
		FrontLeft = false,
		FrontRight = false,
		BackLeft = false,
		BackRight = false,
		Hood = false,
		Trunk = false
	},

	vehIndex2 = 1,
	veh2Button = 1,
	WindowState = {
		FrontLeft = false,
		FrontRight = false,
		BackLeft = false,
		BackRight = false,
	},
	vehList2 = {
		"Avant Droite",
		"Arrière Gauche",
		"Arrière Droite",
		"Avant Gauche",
	},

	Props = {
		posed = 0
	},

	cooldown = true,

	PlayerVip = false,

	BillingProps = nil
}




function setAccess(value, plyPed)
	ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
		TriggerEvent('skinchanger:getSkin', function(skina)
			if value == 'mask' then
				if skin.mask_1 ~= skina.mask_1 then
					TriggerEvent('skinchanger:loadClothes', skina, { ['mask_1'] = skin.mask_1, ['mask_2'] = skin.mask_2 })
				else
					TriggerEvent('skinchanger:loadClothes', skina, { ['mask_1'] = 0, ['mask_2'] = 0 })
				end
			elseif value == 'chain' then
				if skin.chain_1 ~= skina.chain_1 then
					TriggerEvent('skinchanger:loadClothes', skina,
						{ ['chain_1'] = skin.chain_1, ['chain_2'] = skin.chain_2 })
				else
					TriggerEvent('skinchanger:loadClothes', skina, { ['chain_1'] = 0, ['chain_2'] = 0 })
				end
			elseif value == 'helmet' then
				if skin.helmet_1 ~= skina.helmet_1 then
					TriggerEvent('skinchanger:loadClothes', skina,
						{ ['helmet_1'] = skin.helmet_1, ['helmet_2'] = skin.helmet_2 })
				else
					TriggerEvent('skinchanger:loadClothes', skina, { ['helmet_1'] = -1, ['helmet_2'] = 0 })
				end
			elseif value == 'glasses' then
				if skin.glasses_1 ~= skina.glasses_1 then
					TriggerEvent('skinchanger:loadClothes', skina,
						{ ['glasses_1'] = skin.glasses_1, ['glasses_2'] = skin.glasses_2 })
				else
					if skin.sex == 0 then
						TriggerEvent('skinchanger:loadClothes', skina, { ['glasses_1'] = 0, ['glasses_2'] = 0 })
					else
						TriggerEvent('skinchanger:loadClothes', skina, { ['glasses_1'] = 5, ['glasses_2'] = 0 })
					end
				end
			elseif value == 'ears' then
				if skin.ears_1 ~= skina.ears_1 then
					TriggerEvent('skinchanger:loadClothes', skina, { ['ears_1'] = skin.ears_1, ['ears_2'] = skin.ears_2 })
				else
					TriggerEvent('skinchanger:loadClothes', skina, { ['ears_1'] = 0, ['ears_2'] = 0 })
				end
			end
		end)
	end)
end

function setPropsAlreadySpawner(cat, props, count)
	if RF5.Props[cat] == nil then
		print("Erreur : La catégorie spécifiée n'existe pas.")
		return
	end

	if type(count) ~= "number" or math.floor(count) ~= count then
		print("Erreur : Le count doit être un nombre entier.")
		return
	end

	for k, v in pairs(RF5.Props[cat].data) do
		if v.prop == props then
			RF5.Props[cat].data[k].spawned = count
		end
	end
end

exports("setPropsAlreadySpawner", setPropsAlreadySpawner)


Citizen.CreateThread(function()
	while ESX == nil do
		Citizen.Wait(0)
	end

	while ESX.GetPlayerData() == nil do
		Citizen.Wait(0)
	end

	-- ryze_chest ne fournit plus getChestCoord : on ne plante plus si l'export est absent
	local okChests, chests = pcall(function() return exports.ryze_chest:getChestCoord() end)
	if not okChests or type(chests) ~= 'table' then return end
	for k, v in pairs(chests) do
		if v.owner then
			if v.owner == ESX.GetPlayerData().identifier then
				setPropsAlreadySpawner("~r~VIP 🌟", "prop_ld_int_safe_01", 1)
				break
			end
		end
	end
end)

function giveBoombox(PropInfo)
	setPropsAlreadySpawner("~r~VIP 🌟", "boombox", 1)
	TriggerServerEvent("ryze:boombox", PropInfo)
end

function setBilling()
	ESX.TriggerServerCallback("esx_billing:getBills", function(bills)
		RyzeMenu.Billing = bills
	end)
end

-- =====================================================================
--  ParislifeRP : MENU F5 (nouveau design, moteur client/lib.lua)
--  Mêmes rubriques et mêmes actions que l'ancien menu RageUI.
-- =====================================================================
local function playerSubtitle()
	local pd = ESX.GetPlayerData() or {}
	return ("%s %s  ·  ID %d"):format(pd.firstName or "", pd.lastName or "", GetPlayerServerId(PlayerId()))
end

-- marqueur au-dessus du joueur le plus proche (recruter, prêter ses clés…)
local markerOn = false
local function markerActions(extra)
	extra = extra or {}
	extra.onActive = function() markerOn = true end
	extra.onUnactive = function() markerOn = false end
	return extra
end
CreateThread(function()
	while true do
		if markerOn and open then
			Wait(0)
			local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
			if closestPlayer ~= -1 and closestDistance <= 3.0 then
				local c = GetEntityCoords(GetPlayerPed(closestPlayer))
				DrawMarker(2, c.x, c.y, c.z + 1.5, 0, 0, 0, 180.0, 0.0, 0.0, 0.5, 0.5, 0.5, 47, 86, 214, 170, true, true, 2, true)
			end
		else
			Wait(250)
		end
	end
end)

local function closestOrNotify()
	local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
	if closestPlayer ~= -1 and closestDistance <= 3.0 then return closestPlayer end
	ESX.ShowNotification("Aucun joueur à proximité")
	return nil
end

local function money(n) return ESX.Math.GroupDigits(math.floor(tonumber(n) or 0)) .. " " .. RF5.currency end

-- ---------------------------------------------------------------- menus
local MainMenu        = Lib.CreateMenu("Parislife", "")
local Portefeuille    = Lib.CreateSubMenu(MainMenu, "Portefeuille")
local billing         = Lib.CreateSubMenu(Portefeuille, "Mes factures")
local vehicule        = Lib.CreateSubMenu(MainMenu, "Gestion véhicule")
local key             = Lib.CreateSubMenu(MainMenu, "Vos clés")
local entreprise      = Lib.CreateSubMenu(MainMenu, "Gestion entreprise")
local orga            = Lib.CreateSubMenu(MainMenu, "Gestion illégal")
local job2Employees   = Lib.CreateSubMenu(orga, "Membres du groupe")
local divers          = Lib.CreateSubMenu(MainMenu, "Divers")
local rockstarEditor  = Lib.CreateSubMenu(divers, "Rockstar Editor")
local props           = Lib.CreateSubMenu(MainMenu, "Props")
local supressionProps = Lib.CreateSubMenu(props, "Supprimer mes props")
local openOtherProps  = Lib.CreateSubMenu(props, "Props")
local boutique        = Lib.CreateSubMenu(MainMenu, "Boutique")
local vetement        = Lib.CreateSubMenu(MainMenu, "Vêtements")

local allMenus = { MainMenu, Portefeuille, billing, vehicule, key, entreprise, orga, job2Employees, divers,
	rockstarEditor, props, supressionProps, openOtherProps, boutique, vetement }

Lib.OnClosed(MainMenu, function() open = false; markerOn = false end)
Lib.OnClosed(openOtherProps, function()
	if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end
	inputSearch = nil
end)
-- ---------------------------------------------------------------- terminal de paiement (factures)
-- ParislifeRP : le terminal n'est plus créé dans le rendu du menu (qui pouvait tourner deux
-- fois en même temps pendant le chargement du modèle -> 2 terminaux, dont un orphelin).
local TERMINAL = `bzzz_prop_payment_terminal`
local billingPropToken = 0

local function clearBillingProp()
	billingPropToken = billingPropToken + 1          -- annule une création en cours
	local ped = PlayerPedId()
	if RyzeMenu.BillingProps and DoesEntityExist(RyzeMenu.BillingProps) then
		DetachEntity(RyzeMenu.BillingProps, true, false)
		DeleteEntity(RyzeMenu.BillingProps)
	end
	RyzeMenu.BillingProps = nil
	-- filet de sécurité : supprime tout terminal resté accroché au joueur (anciens orphelins)
	for _, obj in ipairs(GetGamePool('CObject')) do
		if GetEntityModel(obj) == TERMINAL and IsEntityAttachedToEntity(obj, ped) then
			SetEntityAsMissionEntity(obj, true, true)
			DetachEntity(obj, true, false)
			DeleteEntity(obj)
		end
	end
	StopAnimTask(ped, 'cellphone@', 'cellphone_text_read_base', 1.0)
end

local function spawnBillingProp()
	clearBillingProp()
	local token = billingPropToken
	CreateThread(function()
		local okM = pcall(lib.requestModel, TERMINAL, 5000)
		local okA = pcall(lib.requestAnimDict, 'cellphone@', 5000)
		-- le joueur a quitté le menu factures pendant le chargement : on ne crée rien
		if token ~= billingPropToken or not okM or Lib.Current() ~= billing then return end
		local ped = PlayerPedId()
		local coords = GetEntityCoords(ped)
		local obj = CreateObject(TERMINAL, coords.x, coords.y, coords.z, true, true, false)
		SetModelAsNoLongerNeeded(TERMINAL)
		AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0, -54.0, 220.0, 43.0,
			false, false, false, false, 1, true)
		RyzeMenu.BillingProps = obj
		if okA then TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0, false, false, false) end
	end)
end

Lib.OnClosed(billing, function() clearBillingProp() end)

-- si le menu factures n'est plus affiché (fermé autrement, mort, etc.), on range le terminal
CreateThread(function()
	while true do
		Wait(500)
		if RyzeMenu.BillingProps and Lib.Current() ~= billing then clearBillingProp() end
	end
end)

AddEventHandler('onResourceStop', function(res)
	if res == GetCurrentResourceName() then clearBillingProp() end
end)

-- ---------------------------------------------------------------- menu principal
Lib.IsVisible(MainMenu, function()
	Lib.Button("Portefeuille", "Mes informations personnelles, argent, factures et documents.",
		{ Icon = "fa-wallet" }, true, { onSelected = function() ESX.PlayerData = ESX.GetPlayerData() end }, Portefeuille)

	Lib.Button("~y~Boutique", "Accède à la boutique officielle de Parislife.", { Icon = "fa-gift" }, true, {}, boutique)

	local inVeh = IsPedSittingInAnyVehicle(PlayerPedId())
	Lib.Button("Gestion véhicule", inVeh and "Moteur, portes, fenêtres et infos du véhicule." or "Monte dans un véhicule pour y accéder.",
		{ Icon = "fa-car" }, inVeh, {}, inVeh and vehicule or nil)

	Lib.Button("Vos clés", "Prêter tes clés à un joueur proche.", { Icon = "fa-key" }, true, {
		onSelected = function()
			ESX.TriggerServerCallback('ddx_vehiclelock:allkey', function(mykey)
				RyzeMenu.Keys = mykey or {}
				Lib.Refresh(key)
			end)
		end }, key)

	Lib.Button("Animations", "La liste des animations.", { Icon = "fa-person-walking" }, true, {
		onSelected = function()
			Lib.CloseMenu()
			ExecuteCommand("emoteui")
		end })

	local pd = ESX.GetPlayerData()
	local isBoss = pd.job and pd.job.grade_name == "boss"
	Lib.Button("Gestion entreprise", isBoss and "Gérer ton entreprise comme un boss." or "Réservé au patron de l'entreprise.",
		{ Icon = "fa-briefcase" }, isBoss, {
			onSelected = function()
				ESX.TriggerServerCallback('esx_society:getSocietyMoney', function(m)
					RyzeMenu.Society.Money = m or 0
					Lib.Refresh(entreprise)
				end, pd.job.name)
			end }, entreprise)

	if RF5.job2 then
		local isBoss2 = pd.job2 and pd.job2.grade_name == "boss"
		Lib.Button("Gestion illégal", isBoss2 and "Gérer l'illégal comme un vrai lead." or "Réservé au chef de la cité / du groupe.",
			{ Icon = "fa-skull" }, isBoss2, {}, orga)
	end

	Lib.Button("Props", "Liste complète des props.", { Icon = "fa-cube" }, true, {}, props)

	Lib.Button("Divers", "Rockstar Editor, caméra libre, mode cinématique,\nradar / HUD, coups de crosse.",
		{ Icon = "fa-gear" }, true, {}, divers)

	Lib.Button("Récompenses Top-Serveurs", "Réclame ta récompense après ton vote.", { Icon = "fa-crown" }, true, {
		onSelected = function() ExecuteCommand("claimvote") end })

end)

-- ---------------------------------------------------------------- boutique
Lib.IsVisible(boutique, function()
	Lib.Button("~y~Boutique", "Découvre notre boutique (véhicules, caisses, argent, armes…).", { Icon = "fa-store" }, true, {
		onSelected = function()
			Lib.CloseMenu()
			ExecuteCommand("boutique")
		end })
	Lib.Button("~y~Abonnements VIP [RSA]",
		"Deviens abonné et découvre une toute nouvelle dimension de plaisir et d'avantages sur Parislife.",
		{ Icon = "fa-gem" }, true, {
			onSelected = function() Lib.OpenLink("https://parisliferp.tebex.io/category/abonnements") end })
end)

-- ---------------------------------------------------------------- clés
Lib.IsVisible(key, function()
	local rVehc = lib.getClosestVehicle(GetEntityCoords(PlayerPedId()), 5.0, false)
	local hasKeys = false
	for _, v in pairs(RyzeMenu.Keys) do if v.got then hasKeys = true break end end

	if not hasKeys then
		Lib.Separator("Aucune clé détectée")
		return
	end
	if rVehc == nil then
		Lib.Separator("Rapproche-toi de ton véhicule !")
		return
	end
	Lib.Separator("Vos clés")
	local plateNear = GetVehicleNumberPlateText(rVehc)
	for _, v in pairs(RyzeMenu.Keys) do
		if v.got and v.plate then
			if v.NB == 1 and v.plate == plateNear then
				Lib.List("Clés [" .. v.plate .. "]", "Prête cette clé au joueur le plus proche (marqueur bleu).",
					{ "Prêter" }, true, markerActions({
						Icon = "fa-key",
						onSelected = function()
							local p = closestOrNotify()
							if p then TriggerServerEvent('ddx_vehiclelock:preterkey', GetPlayerServerId(p), v.plate) end
						end }))
			elseif v.NB == 2 then
				Lib.List("[DOUBLE] Véhicule [" .. v.plate .. "]", nil, { "DOUBLE" }, true, { Icon = "fa-clone" })
			end
		end
	end
end)

-- ---------------------------------------------------------------- gestion illégal (job2)
Lib.IsVisible(orga, function()
	local pd = ESX.GetPlayerData()
	Lib.Separator("Information sur vous")
	Lib.Button("Organisation", nil, { Icon = "fa-users", RightLabel = (pd.job2 and pd.job2.label) or "Aucune" }, true, {})
	Lib.Button("Grade", nil, { Icon = "fa-star", RightLabel = (pd.job2 and pd.job2.grade_label) or "Aucun" }, true, {})
	Lib.Separator("Cité / Groupe")

	Lib.Button("Recruter un membre", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-user-plus" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if not p then return end
			ESX.TriggerServerCallback("ryze:canRecruitJob2", function(canRecruit)
				if canRecruit then
					TriggerServerEvent("ryze:boss2", "recruit", GetPlayerServerId(p))
				else
					ESX.ShowNotification("Vous ne pouvez pas recruter ce joueur (limite de 15 joueurs par groupe/cité)")
				end
			end)
		end }))
	Lib.Button("Virer un membre", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-user-minus" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss2", "kick", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Promouvoir un membre", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-arrow-up" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss2", "upGrade", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Rétrograder un membre", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-arrow-down" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss2", "downGrade", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Liste des membres du groupe", nil, { Icon = "fa-list" }, true, {
		onSelected = function()
			RyzeMenu.job2Employeesr = {}
			ESX.TriggerServerCallback('ryze:getJob2Players', function(players)
				RyzeMenu.job2Employeesr = players or {}
				Lib.Refresh(job2Employees)
			end)
		end }, job2Employees)
end)

Lib.IsVisible(job2Employees, function()
	if #RyzeMenu.job2Employeesr == 0 then
		Lib.Separator("Aucun membre à gérer")
		return
	end
	for _, v in pairs(RyzeMenu.job2Employeesr) do
		Lib.Button(v.firstname .. " " .. v.lastname, "Entrée pour virer ce membre du groupe.",
			{ Icon = "fa-user", RightLabel = "Grade " .. tostring(v.job2_grade) }, true, {
				onSelected = function()
					local verification = lib.alertDialog({
						header = 'Vérification',
						content = 'Êtes-vous sûr de vouloir virer ' .. v.firstname .. ' de votre groupe ?',
						cancel = true
					})
					if verification == "confirm" then
						TriggerServerEvent("ryze:virer2", v.identifier)
						Lib.CloseMenu()
					else
						ESX.ShowNotification("~r~Action annulée")
					end
				end })
	end
end)

-- ---------------------------------------------------------------- gestion entreprise (job)
Lib.IsVisible(entreprise, function()
	local pd = ESX.GetPlayerData()
	Lib.Separator("Information sur vous")
	Lib.Button("Métier", nil, { Icon = "fa-briefcase", RightLabel = pd.job.label }, true, {})
	Lib.Button("Grade", nil, { Icon = "fa-star", RightLabel = pd.job.grade_label }, true, {})
	Lib.Button("Argent société", nil, { Icon = "fa-sack-dollar", RightLabel = "~g~" .. money(RyzeMenu.Society.Money) }, true, {})
	Lib.Separator("Entreprise")

	Lib.Button("Recruter un employé", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-user-plus" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss", "recruit", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Virer un employé", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-user-minus" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss", "kick", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Promouvoir un employé", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-arrow-up" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss", "upGrade", GetPlayerServerId(p)) end
		end }))
	Lib.Button("Rétrograder un employé", "Vise le joueur avec le marqueur bleu (3 m max).", { Icon = "fa-arrow-down" }, true,
		markerActions({ onSelected = function()
			local p = closestOrNotify()
			if p then TriggerServerEvent("ryze:boss", "downGrade", GetPlayerServerId(p)) end
		end }))
end)

-- ---------------------------------------------------------------- Rockstar Editor
Lib.IsVisible(rockstarEditor, function()
	Lib.Button("Ouvrir le Rockstar Editor", nil, { Icon = "fa-film" }, true, {
		onSelected = function()
			Lib.CloseMenu()
			ActivateRockstarEditor()
			while IsPauseMenuActive() do Wait(0) end
			DoScreenFadeIn(1)
		end })
	Lib.Button("Lancer l'enregistrement", nil, { Icon = "fa-circle-dot" }, true, {
		onSelected = function()
			if IsRecording() then ESX.ShowNotification("~r~Vous enregistrez déjà") else StartRecording(1) end
		end })
	Lib.Button("Arrêter l'enregistrement", nil, { Icon = "fa-stop" }, true, {
		onSelected = function()
			if not IsRecording() then ESX.ShowNotification("~r~Vous devez d'abord démarrer l'enregistrement")
			else StopRecordingAndSaveClip() end
		end })
end)

-- ---------------------------------------------------------------- divers
Lib.IsVisible(divers, function()
	Lib.Button("Ton ID", nil, { Icon = "fa-id-badge", RightLabel = tostring(GetPlayerServerId(PlayerId())) }, true, {})
	for _, v in pairs(RF5.InfosDivers or {}) do Lib.Separator(v) end

	Lib.Button("Rockstar Editor", nil, { Icon = "fa-video" }, true, {}, rockstarEditor)
	Lib.Button("Caméra libre", "Déplace la caméra librement autour de ton personnage (rayon de "
		.. math.floor((FreeCam and FreeCam.MaxDistance) or 10) .. " m).\nAussi avec la commande /freecam.",
		{ Icon = "fa-camera" }, true, {
			onSelected = function()
				Lib.CloseMenu()
				ExecuteCommand("freecam")
			end })
	Lib.Checkbox("Radar (mini-carte)", "Affiche ou masque la mini-carte.", RyzeMenu.MapActive, true, {
		Icon = "fa-map", onChange = function(state)
			RyzeMenu.MapActive = state
			DisplayRadar(state)
		end })
	Lib.Checkbox("HUD", "Affiche ou masque l'HUD.", RyzeMenu.HudActive, true, {
		Icon = "fa-location-dot", onChange = function(state)
			RyzeMenu.HudActive = state
			ExecuteCommand("toggleui")
		end })
	Lib.Checkbox("Mode cinématique", "Bandes noires, HUD et mini-carte masqués.\nAussi avec la commande /cinema.", CinemaMode, true, {
		Icon = "fa-clapperboard", onChange = function(state) SetCinemaMode(state) end })
	Lib.Checkbox("Désactiver les coups de crosse", nil, RyzeMenu.cross, true, {
		Icon = "fa-hand-fist", onChange = function(state) RyzeMenu.cross = state end })
	Lib.Checkbox("Sons du menu", "Petits sons quand tu navigues dans ce menu.", Lib.Sound(), true, {
		Icon = "fa-volume-high", onChange = function(state) Lib.Sound(state) end })
	local colors = { "Parislife", "Rouge", "Vert", "Bleu", "Orange", "Jaune", "VertFonce", "Rose", "Violet" }
	local ci = 1
	for i, c in ipairs(colors) do if c == Lib.Color() then ci = i end end
	Lib.Slide("Opacité des boutons", "Modifie la transparence de la sélection.", 10, {
		Icon = "fa-sliders", start = Lib.Opacity(), onChange = function(v) Lib.Opacity(v) end })
	Lib.List("Couleur du menu", "Choisis la couleur du menu.", colors, true, {
		Icon = "fa-palette", startIndex = ci, onListChange = function(_, v) Lib.Color(v) end })
end)

-- ---------------------------------------------------------------- vêtements
local clothesList = { "Haut", "Bas", "Chaussures", "Sac", "Gilet pare-balles" }
local accessList  = { "Masque", "Chapeau", "Lunettes", "Boucles d'oreilles", "Chaîne" }
local function toggleClothes(index)
	ESX.TriggerServerCallback("esx_skin:getPlayerSkin", function(skin)
		TriggerEvent("skinchanger:getSkin", function(skina)
			if index == 1 then
				if skin.torso_1 ~= skina.torso_1 then
					TriggerEvent("skinchanger:loadClothes", skina, { torso_1 = skin.torso_1, torso_2 = skin.torso_2,
						tshirt_1 = skin.tshirt_1, tshirt_2 = skin.tshirt_2, arms = skin.arms })
				else
					TriggerEvent("skinchanger:loadClothes", skina, { torso_1 = 15, torso_2 = 0, tshirt_1 = 15, tshirt_2 = 0, arms = 15 })
				end
			elseif index == 2 then
				if skin.pants_1 ~= skina.pants_1 then
					TriggerEvent("skinchanger:loadClothes", skina, { pants_1 = skin.pants_1, pants_2 = skin.pants_2 })
				else
					TriggerEvent("skinchanger:loadClothes", skina, skin.sex == 0 and { pants_1 = 63, pants_2 = 0 } or { pants_1 = 15, pants_2 = 0 })
				end
			elseif index == 3 then
				if skin.shoes_1 ~= skina.shoes_1 then
					TriggerEvent("skinchanger:loadClothes", skina, { shoes_1 = skin.shoes_1, shoes_2 = skin.shoes_2 })
				else
					TriggerEvent("skinchanger:loadClothes", skina, skin.sex == 0 and { shoes_1 = 49, shoes_2 = 0 } or { shoes_1 = 46, shoes_2 = 0 })
				end
			elseif index == 4 then
				if skin.bags_1 ~= skina.bags_1 then
					TriggerEvent("skinchanger:loadClothes", skina, { bags_1 = skin.bags_1, bags_2 = skin.bags_2 })
				else
					TriggerEvent("skinchanger:loadClothes", skina, { bags_1 = 0, bags_2 = 0 })
				end
			elseif index == 5 then
				if skin.bproof_1 ~= skina.bproof_1 then
					TriggerEvent("skinchanger:loadClothes", skina, { bproof_1 = skin.bproof_1, bproof_2 = skin.bproof_2 })
				else
					TriggerEvent("skinchanger:loadClothes", skina, { bproof_1 = 0, bproof_2 = 0 })
				end
			end
		end)
	end)
end
local accessKeys = { 'mask', 'helmet', 'glasses', 'ears', 'chain' }

Lib.IsVisible(vetement, function()
	Lib.Separator("Vêtements")
	Lib.List("Vêtement", "← → pour choisir, Entrée pour retirer / remettre.", clothesList, true, {
		Icon = "fa-shirt", startIndex = RyzeMenu.IndexClothes,
		onListChange = function(i) RyzeMenu.IndexClothes = i end,
		onSelected = function(i) toggleClothes(i) end })
	Lib.Separator("Accessoires")
	Lib.List("Accessoire", "← → pour choisir, Entrée pour retirer / remettre.", accessList, true, {
		Icon = "fa-glasses", startIndex = RyzeMenu.Indexaccesories,
		onListChange = function(i) RyzeMenu.Indexaccesories = i end,
		onSelected = function(i) Wait(250); setAccess(accessKeys[i], PlayerPedId()) end })
end)

-- ---------------------------------------------------------------- véhicule
local doorNames = { "Avant gauche", "Avant droite", "Arrière gauche", "Arrière droite", "Capot", "Coffre" }
local doorKeys  = { "FrontLeft", "FrontRight", "BackLeft", "BackRight", "Hood", "Trunk" }
local winKeys   = { "FrontLeft", "FrontRight", "BackLeft", "BackRight" }
local winIdx    = { 1, 2, 3, 0 }

Lib.IsVisible(vehicule, function()
	local pPed = PlayerPedId()
	local pVeh = GetVehiclePedIsUsing(pPed)
	if pVeh == 0 then
		Lib.Separator("Véhicule inconnu")
		return
	end
	local vName = GetDisplayNameFromVehicleModel(GetEntityModel(pVeh))
	local vPlate = GetVehicleNumberPlateText(pVeh)
	local engine = math.floor(GetVehicleEngineHealth(pVeh) / 10 + 0.5)
	local fuel = math.floor(GetVehicleFuelLevel(pVeh) + 0.5)

	Lib.Separator("Informations")
	Lib.Button("Modèle", nil, { Icon = "fa-car-side", RightLabel = vName }, true, {})
	Lib.Button("Plaque", nil, { Icon = "fa-id-card", RightLabel = vPlate }, true, {})
	Lib.Button("Essence", nil, { Icon = "fa-gas-pump", RightLabel = fuel .. " %" }, true, {})
	Lib.Button("État du moteur", nil, { Icon = "fa-oil-can", RightLabel = engine .. " %" }, true, {})

	Lib.Separator("Actions")
	local vip = RyzeMenu.PlayerVip
	Lib.Button("Mettre de la musique ~r~(VIP)", "Réservé aux VIP Gold et Diamond.", { Icon = "fa-music" }, true, {
		onSelected = function()
			if vip and (vip == "diamond" or vip == "gold" or vip == "secret" or vip == "secrett") then
				Lib.CloseMenu()
				ExecuteCommand("radiocar")
			else
				ESX.ShowNotification("~r~Vous n'êtes pas VIP !")
			end
		end })
	Lib.Button(GetIsVehicleEngineRunning(pVeh) and "Éteindre le moteur" or "Allumer le moteur", nil, { Icon = "fa-power-off" }, true, {
		onSelected = function()
			if GetIsVehicleEngineRunning(pVeh) then
				SetVehicleEngineOn(pVeh, false, false, true)
				SetVehicleUndriveable(pVeh, true)
			else
				SetVehicleEngineOn(pVeh, true, false, true)
				SetVehicleUndriveable(pVeh, false)
			end
		end })
	Lib.List("Ouvrir / fermer une porte", "← → pour choisir la porte, Entrée pour ouvrir / fermer.", doorNames, true, {
		Icon = "fa-door-open", startIndex = RyzeMenu.Indexdoor,
		onListChange = function(i) RyzeMenu.Indexdoor = i end,
		onSelected = function(i)
			local k = doorKeys[i]
			RyzeMenu.DoorState[k] = not RyzeMenu.DoorState[k]
			if RyzeMenu.DoorState[k] then SetVehicleDoorOpen(pVeh, i - 1, false, false) else SetVehicleDoorShut(pVeh, i - 1, false, false) end
		end })
	Lib.List("Monter / descendre une vitre", "← → pour choisir la vitre, Entrée pour la monter / descendre.", RyzeMenu.vehList2, true, {
		Icon = "fa-window-maximize", startIndex = RyzeMenu.vehIndex2,
		onListChange = function(i) RyzeMenu.vehIndex2 = i; RyzeMenu.veh2Button = i end,
		onSelected = function(i)
			local k = winKeys[i]
			RyzeMenu.WindowState[k] = not RyzeMenu.WindowState[k]
			if RyzeMenu.WindowState[k] then RollUpWindow(pVeh, winIdx[i]) else RollDownWindow(pVeh, winIdx[i]) end
		end })
end)

-- ---------------------------------------------------------------- portefeuille
local function showDoc(index, docType)
	if index == 1 then
		TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(PlayerId()), docType)
	else
		local p = closestOrNotify()
		if p then TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(p), docType) end
	end
end

Lib.IsVisible(Portefeuille, function()
	local pd = ESX.GetPlayerData()
	Lib.Separator("Mes informations")
	Lib.Button("Métier", nil, { Icon = "fa-briefcase", RightLabel = pd.job.label .. " | " .. pd.job.grade_label }, true, {})
	if RF5.job2 and pd.job2 then
		Lib.Button("Cité / Groupe", nil, { Icon = "fa-users", RightLabel = pd.job2.label .. " | " .. pd.job2.grade_label }, true, {})
	end

	Lib.Separator("Mon argent")
	local acc = {}
	for _, a in ipairs(pd.accounts or {}) do acc[a.name] = a.money end
	Lib.Button("Banque", nil, { Icon = "fa-building-columns", RightLabel = "~y~" .. money(acc.bank) }, true, {})
	Lib.Button("Espèces", nil, { Icon = "fa-money-bill-wave", RightLabel = "~g~" .. money(acc.money) }, true, {})
	Lib.Button("Argent sale", nil, { Icon = "fa-sack-xmark", RightLabel = "~r~" .. money(acc.black_money) }, true, {})

	Lib.Button("Mes factures", "Voir et payer tes factures.", { Icon = "fa-receipt" }, true, {
		onSelected = function()
			spawnBillingProp()
			ESX.TriggerServerCallback('esx_billing:getBills', function(bills)
				RyzeMenu.Billing = bills or {}
				Lib.Refresh(billing)
			end)
		end }, billing)

	Lib.Separator("Mes documents")
	Lib.List("Carte d'identité", "Regarder ta carte, ou la montrer au joueur le plus proche.", { "Regarder", "Montrer" }, true, {
		Icon = "fa-id-card", startIndex = changeListPapier,
		onListChange = function(i) changeListPapier = i end,
		onSelected = function(i) showDoc(i, nil) end })
	Lib.List("Permis de conduire", "Regarder ton permis, ou le montrer au joueur le plus proche.", { "Regarder", "Montrer" }, true, {
		Icon = "fa-car", startIndex = changeListPapier,
		onListChange = function(i) changeListPapier = i end,
		onSelected = function(i) showDoc(i, RF5.typeConduire) end })
	Lib.List("Permis de port d'arme", "Regarder ton permis, ou le montrer au joueur le plus proche.", { "Regarder", "Montrer" }, true, {
		Icon = "fa-gun", startIndex = changeListPapier,
		onListChange = function(i) changeListPapier = i end,
		onSelected = function(i) showDoc(i, RF5.typePPA) end })
end)

-- ---------------------------------------------------------------- factures
local payingBills = {}   -- factures en cours de paiement (anti double paiement)

Lib.IsVisible(billing, function()
	if #RyzeMenu.Billing == 0 then
		Lib.Separator("Tu n'as aucune facture")
		return
	end
	local seen = {}
	for _, v in pairs(RyzeMenu.Billing) do
		if not seen[v.id] then
			seen[v.id] = true
			local paying = payingBills[v.id]
			Lib.Button(v.label, paying and "Paiement en cours…" or "Entrée pour payer cette facture.",
				{ Icon = "fa-file-invoice", RightLabel = paying and "~o~..." or "~r~" .. money(v.amount) }, not paying, {
				onSelected = function()
					if payingBills[v.id] then return end
					payingBills[v.id] = true
					ESX.TriggerServerCallback("esx_billing:payBill", function()
						Wait(800)
						ESX.TriggerServerCallback('esx_billing:getBills', function(bills)
							payingBills[v.id] = nil
							RyzeMenu.Billing = bills or {}
							Lib.Refresh(billing)
						end)
					end, v.id)
					-- si le serveur ne répond pas (pas assez d'argent…), on débloque au bout de 5 s
					SetTimeout(5000, function()
						if payingBills[v.id] then payingBills[v.id] = nil; Lib.Refresh(billing) end
					end)
				end })
		end
	end
end)

-- ---------------------------------------------------------------- props
local function canSeeCat(v, pd)
	if not v.job and not v.job2 then return true end
	if v.job then for _, j in pairs(v.job) do if pd.job and j == pd.job.name then return true end end end
	if v.job2 then for _, j in pairs(v.job2) do if pd.job2 and j == pd.job2.name then return true end end end
	return false
end

local function openCat(name)
	return { onSelected = function()
		RyzeMenu.PropsData = RF5.Props[name].data
		RyzeMenu.PropsCat = name
		openOtherProps.title = name:gsub("~%a~", "")
	end }
end

Lib.IsVisible(props, function()
	local dataVip = RyzeMenu.PlayerVip or "Default"
	local pd = ESX.GetPlayerData()
	Lib.Button("Props posés", nil, { Icon = "fa-cubes", RightLabel = RyzeMenu.Props.posed .. " / " .. (RF5.LimitProps[dataVip] or 0) }, true, {})
	Lib.Button("Mode suppression", "Supprimer les props que tu as posés.", { Icon = "fa-trash" }, true, {
		onSelected = function()
			lib.callback("ryze:getPropsById", false, function(data)
				RyzeMenu.PrDelete = data or {}
				Lib.Refresh(supressionProps)
			end)
		end }, supressionProps)

	local cats, others = {}, {}
	for k, v in pairs(RF5.Props) do
		if v.isCategory then cats[#cats + 1] = k else others[#others + 1] = k end
	end
	table.sort(cats); table.sort(others)

	local vipCategory = "~r~VIP 🌟"
	Lib.Separator("Catégories")
	if RF5.Props[vipCategory] and RF5.Props[vipCategory].isCategory then
		Lib.Button(vipCategory, nil, { Icon = "fa-crown" }, true, openCat(vipCategory), openOtherProps)
	end
	for _, k in ipairs(cats) do
		if k ~= vipCategory and canSeeCat(RF5.Props[k], pd) then
			Lib.Button(k, nil, { Icon = "fa-folder" }, true, openCat(k), openOtherProps)
		end
	end
	if #others > 0 then Lib.Separator("Autres") end
	for _, k in ipairs(others) do
		if canSeeCat(RF5.Props[k], pd) then
			Lib.Button(k, nil, { Icon = "fa-folder" }, true, openCat(k), openOtherProps)
		end
	end
end)

Lib.IsVisible(openOtherProps, function()
	if inputSearch == "" or inputSearch == nil then
		Lib.Button("Rechercher", "Chercher un prop par son nom.", { Icon = "fa-magnifying-glass" }, true, {
			onActive = function() if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end end,
			onSelected = function()
				inputSearch = KeyboardInput("searchBar", "Votre recherche : ", "", 100)
			end })
	else
		Lib.Button("Supprimer la recherche", nil, { Icon = "fa-xmark", RightLabel = inputSearch }, true, {
			onActive = function() if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end end,
			onSelected = function() inputSearch = nil end })
	end
	Lib.Separator("")

	local keys = {}
	for k in pairs(RyzeMenu.PropsData) do keys[#keys + 1] = k end
	table.sort(keys, function(a, b) return RyzeMenu.PropsData[a].nom:lower() < RyzeMenu.PropsData[b].nom:lower() end)

	for _, k in ipairs(keys) do
		local v = RyzeMenu.PropsData[k]
		if inputSearch == nil or string.find(v.nom:lower(), inputSearch:lower(), 1, true) then
			local acces = true
			if v.Vip then
				acces = false
				for _, z in pairs(v.Vip) do if z == RyzeMenu.PlayerVip then acces = true end end
			end
			Lib.Button(v.nom, acces and "Entrée pour poser ce prop (aperçu devant toi)." or "Réservé à un abonnement VIP.",
				{ Icon = "fa-cube", RightLabel = v.spawned .. " / " .. v.limit }, acces, {
					onActive = function()
						if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end
						local ped = PlayerPedId()
						local objectCoords = GetEntityCoords(ped) + GetEntityForwardVector(ped) * 4.0
						ESX.Streaming.RequestModel(v.prop)
						previewPropMenu = CreateObjectNoOffset(v.prop, objectCoords.x, objectCoords.y, objectCoords.z - 0.2, false, false, false)
						SetEntityHeading(previewPropMenu, GetEntityHeading(ped) + 0.5)
						SetEntityCollision(previewPropMenu, false, false)
						SetCanClimbOnEntity(previewPropMenu, false)
						FreezeEntityPosition(previewPropMenu, true)
					end,
					onUnactive = function()
						if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end
					end,
					onSelected = function()
						if not v.prop then return end
						if DoesEntityExist(previewPropMenu) then DeleteEntity(previewPropMenu) end
						if v.prop == "boombox" then
							giveBoombox()
						else
							-- le menu se ferme pendant la pose (les flèches servent à placer l'objet)
							local cat = RyzeMenu.PropsCat
							Lib.Visible(openOtherProps, false)
							open = false
							CreateThread(function()
								Ryze:SetPropsObject(v.prop, cat)
								open = true
								Lib.Visible(openOtherProps, true)
							end)
						end
					end })
		end
	end
end)

Lib.IsVisible(supressionProps, function()
	if RyzeMenu.Props.posed == 0 then
		Lib.Separator("Aucun objet à supprimer")
		return
	end
	for _, v in pairs(RyzeMenu.PrDelete) do
		if DoesEntityExist(v.id) then
			Lib.Button(v.model, "Entrée pour supprimer cet objet (marqueur bleu).", { Icon = "fa-cube", RightLabel = "~r~Supprimer" }, RyzeMenu.cooldown, {
				onActive = function()
					CreateThread(function()
						local id = v.id
						RyzeMenu.markProp = id
						while RyzeMenu.markProp == id and open do
							Wait(0)
							DrawMarker(2, v.coords.x, v.coords.y, v.coords.z + 1.5, 0, 0, 0, 180.0, 0.0, 0.0, 0.5, 0.5, 0.5, 47, 86, 214, 170, true, true, 2, true)
						end
					end)
				end,
				onUnactive = function() RyzeMenu.markProp = nil end,
				onSelected = function()
					RyzeMenu.markProp = nil
					DeleteEntity(v.id)
					DeleteObject(v.id)
					RyzeMenu.cooldown = false
					lib.callback("ryze:removeProps", false, function(data)
						if data then
							RyzeMenu.PrDelete = data
							Ryze:DeletePropsData(v.model, v.cat)
						end
						SetTimeout(500, function()
							RyzeMenu.cooldown = true
							Lib.Refresh(supressionProps)
						end)
					end, v.id)
				end })
		end
	end
end)

-- ---------------------------------------------------------------- ouverture / fermeture
function openMainMenu()
	if open then
		Lib.CloseMenu()
		open = false
		return
	end
	open = true
	local sub = playerSubtitle()
	for _, m in ipairs(allMenus) do m.subtitle = sub end

	ESX.TriggerServerCallback("esx_billing:getBills", function(bills) RyzeMenu.Billing = bills or {} end)
	ESX.TriggerServerCallback('ddx_vehiclelock:allkey', function(mykey) RyzeMenu.Keys = mykey or {} end)
	local pd = ESX.GetPlayerData()
	if pd.job then
		ESX.TriggerServerCallback('esx_society:getSocietyMoney', function(m) RyzeMenu.Society.Money = m or 0 end, pd.job.name)
	end
	local ok, vip = pcall(function() return exports.ryze_vip:GetVIP() end)
	RyzeMenu.PlayerVip = (ok and vip) or false

	Lib.Visible(MainMenu, true)
end

-- même nom de commande que l'ancien menu : la touche choisie par les joueurs est conservée
RegisterKeyMapping('rageui-F5', 'Ouvrir le menu F5', 'keyboard', 'F5')
RegisterCommand('rageui-F5', function() openMainMenu() end, false)

-- si le menu a été fermé par « Retour » sur le menu principal
CreateThread(function()
	while true do
		Wait(300)
		if open and not Lib.IsOpen() and not Lib.Current() then open = false; markerOn = false end
	end
end)


Citizen.CreateThread(function()
	while true do
		local isArmed = IsPedArmed(PlayerPedId(), 6)
		if isArmed then
			Wait(0)
			DisableControlAction(1, 140, true)
			DisableControlAction(1, 141, true)
			DisableControlAction(1, 142, true)
		else
			Wait(500)
		end
	end
end)

RegisterNetEvent('ryze:decrementPropCount')
AddEventHandler('ryze:decrementPropCount', function(modelHash)
	for catName, catData in pairs(RF5.Props) do
		if catData.data then
			for k, v in pairs(catData.data) do
				local propHash = GetHashKey(v.prop)
				if propHash == modelHash then
					if v.spawned > 0 then
						v.spawned = v.spawned - 1
						RF5.Props[catName].data[k] = v

						if RyzeMenu.Props.posed > 0 then
							RyzeMenu.Props.posed = RyzeMenu.Props.posed - 1
						end
					end
				end
			end
		end
	end
end)

local recruitPromptActive = false

RegisterNetEvent('ryze:showRecruit2Prompt')
AddEventHandler('ryze:showRecruit2Prompt', function(bossName, jobName, bossId)
	if recruitPromptActive then return end
	recruitPromptActive = true

	ESX.ShowNotification(("~b~%s~w~ souhaite vous recruter dans le groupe ~y~%s~w~.\nAppuyez sur ~g~Y~w~ pour accepter.")
		:format(bossName, jobName))

	Citizen.CreateThread(function()
		local timer = 1500

		while timer > 0 and recruitPromptActive do
			Citizen.Wait(10)
			timer = timer - 1

			if IsControlJustReleased(0, 246) then
				recruitPromptActive = false
				TriggerServerEvent('ryze:acceptRecruit2', bossId)
				return
			end
		end

		if recruitPromptActive then
			recruitPromptActive = false
			ESX.ShowNotification("~r~La proposition de recrutement a expirée.")
		end
	end)
end)
