local _ENV = PRLF_Core.Env("tattoo") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("tattoo") then return end

local currentTattoos = {}
local cam = nil
local back = 1
local opacity = 1
local menuOpen = false
local zoneIndex = 1



ESX = exports["es_extended"]:getSharedObject()

Citizen.CreateThread(function()
	AddTextEntry("ParaTattoos", "Magasin de Tatouage")
	for k, v in pairs(Config.Shops) do
		local blip = AddBlipForCoord(v)
		SetBlipSprite(blip, 75)
		SetBlipColour(blip, 1)
		SetBlipScale(blip, 0.8)
		SetBlipAsShortRange(blip, true)
		BeginTextCommandSetBlipName("ParaTattoos")
		EndTextCommandSetBlipName(blip)
	end
end)

-- Rond bleu au sol devant chaque boutique, visible seulement à proximité
Citizen.CreateThread(function()
	while true do
		local sleep = 1000
		local plyCoords = GetEntityCoords(PlayerPedId())
		for k, v in pairs(Config.Shops) do
			local dist = #(plyCoords - v)
			if dist < 15.0 then
				sleep = 0
				DrawMarker(1, v.x, v.y, v.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 0.5, 0, 120, 255, 150, false, true, 2, false, nil, nil, false)
			end
		end
		Citizen.Wait(sleep)
	end
end)

AddEventHandler('skinchanger:modelLoaded', function()
	ESX.TriggerServerCallback('SmallTattoos:GetPlayerTattoos', function(tattooList)
		if tattooList then
			ClearPedDecorations(PlayerPedId())
			for k, v in pairs(tattooList) do
				if v.Count ~= nil then
					for i = 1, v.Count do
						SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
					end
				else
					SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
				end
			end
			currentTattoos = tattooList
		end
	end)
end)

--Citizen.CreateThread(function()
--	while true do
--		Citizen.Wait(300000)
--		if not IsMenuOpen() then
--			ESX.TriggerServerCallback('SmallTattoos:GetPlayerTattoos', function(tattooList)
--				if tattooList then
--					ClearPedDecorations(PlayerPedId())
--					for k, v in pairs(tattooList) do
--						if v.Count ~= nil then
--							for i = 1, v.Count do
--								SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
--							end
--						else
--							SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
--						end
--					end
--					currentTattoos = tattooList
--				end
--			end)
--		end
--	end
--end)

function DrawTattoo(collection, name)
	ClearPedDecorations(PlayerPedId())
	for k, v in pairs(currentTattoos) do
		if v.Count ~= nil then
			for i = 1, v.Count do
				SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
			end
		else
			SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
		end
	end
	for i = 1, opacity do
		SetPedDecoration(PlayerPedId(), collection, name)
	end
end

function GetNaked()
	TriggerEvent('skinchanger:getSkin', function()
		if GetEntityModel(PlayerPedId()) == `mp_m_freemode_01` then
			TriggerEvent('skinchanger:loadSkin', {
				sex      = 0,
				tshirt_1 = 15,
				tshirt_2 = 0,
				arms     = 15,
				torso_1  = 91,
				torso_2  = 0,
				pants_1  = 14,
				pants_2  = 0,
				shoes_1 = 5,
				glasses_1 = 0
			})
		else
			TriggerEvent('skinchanger:loadSkin', {
				sex      = 1,
				tshirt_1 = 34,
				tshirt_2 = 0,
				arms     = 15,
				torso_1  = 101,
				torso_2  = 1,
				pants_1  = 16,
				pants_2  = 0,
				shoes_1 = 5,
				glasses_1 = 5
			})
		end
	end)
end

function ResetSkin()
	ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
		TriggerEvent('skinchanger:loadSkin', skin)
	end)
	ClearPedDecorations(PlayerPedId())
	for k, v in pairs(currentTattoos) do
		if v.Count ~= nil then
			for i = 1, v.Count do
				SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
			end
		else
			SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
		end
	end
end

function ReqTexts(text, slot)
	RequestAdditionalText(text, slot)
	while not HasAdditionalTextLoaded(slot) do
		Citizen.Wait(0)
	end
end

-- =====================================================================
--  BOUTIQUE DE TATOUAGE — menu NUI en verre fumé (remplace RageUI)
-- =====================================================================

-- Notif dNotif « Parislife RP » (logo + sous-titre « Tatouage »)
local function Notify(msg)
    PRLF_Core.Notify(msg, "Tatouage")
end

RegisterNetEvent("SmallTattoos:Notify", Notify)

local function IsMale()
	return GetEntityModel(PlayerPedId()) == `mp_m_freemode_01`
end

local function TattooPrice(tattoo)
	local p = math.ceil((tattoo.Price or 0) / 20)
	return p == 0 and 100 or p
end

local function IsOwned(hash)
	for _, v in pairs(currentTattoos) do
		if v.nameHash == hash then return true end
	end
	return false
end

local function FindTattoo(hash)
	local male = IsMale()
	for _, t in pairs(Config.AllTattooList) do
		if (male and t.HashNameMale or t.HashNameFemale) == hash then return t end
	end
end

local function RedrawOwned()
	ClearPedDecorations(PlayerPedId())
	for _, v in pairs(currentTattoos) do
		for i = 1, (v.Count or 1) do
			SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
		end
	end
end

local function PlaceCamera()
	local cat = Config.TattooCats[zoneIndex]
	if not cat then return end
	local ped = PlayerPedId()
	if not cam or not DoesCamExist(cam) then
		cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
		SetCamActive(cam, true)
		RenderScriptCams(true, true, 400, true, true)
	end
	if back > #cat[3] then back = 1 end
	local camPos = GetOffsetFromEntityInWorldCoords(ped, cat[3][back])
	local target = GetOffsetFromEntityInWorldCoords(ped, cat[4])
	SetCamCoord(cam, camPos)

	-- Le menu est à gauche de l'écran : on vise un peu à gauche du personnage
	-- pour qu'il apparaisse dans la moitié droite, bien visible.
	local dir = target - camPos
	local dist = #dir
	local right = vector3(dir.y, -dir.x, 0.0)
	local len = #right
	if len > 0.001 then
		right = right / len
		target = target - right * (dist * (Config.CameraShift or 0.42))
	end
	PointCamAtCoord(cam, target.x, target.y, target.z)
end

-- Images d'aperçu : hash du tatouage -> image du dépôt public txds-tattoo
local TattooImages = json.decode(LoadResourceFile(GetCurrentResourceName(), 'data/tattoo_images.json') or '{}') or {}

-- Liste envoyée à l'interface
local function BuildData()
	local male = IsMale()
	local zones = {}
	for i, c in ipairs(Config.TattooCats) do
		zones[i] = { key = c[1], label = c[2], count = 0 }
	end

	local tattoos = {}
	for _, t in pairs(Config.AllTattooList) do
		local hash = male and t.HashNameMale or t.HashNameFemale
		if hash and hash ~= "" and t.Zone ~= "ZONE_HAIR" then -- les dégradés sont vendus par le coiffeur
			local label = GetLabelText(t.Name)
			if not label or label == "NULL" then label = t.Name end
			tattoos[#tattoos + 1] = {
				hash = hash,
				zone = t.Zone,
				label = label,
				price = TattooPrice(t),
				owned = IsOwned(hash),
				img = TattooImages[hash],
			}
			for _, z in ipairs(zones) do
				if z.key == t.Zone then z.count = z.count + 1 end
			end
		end
	end
	return zones, tattoos
end

function SendUpdate()
	local zones, tattoos = BuildData()
	SendNUIMessage({ action = "tattooUpdate", zones = zones, tattoos = tattoos })
end

function IsMenuOpen() return menuOpen end

function OpenTattooShop()
	if menuOpen then return end
	menuOpen = true
	back, opacity, zoneIndex = 1, 1, 1

	FreezeEntityPosition(PlayerPedId(), true)
	GetNaked()
	ReqTexts("TAT_MNU", 9)

	local zones, tattoos = BuildData()
	SendNUIMessage({ action = "tattooOpen", zones = zones, tattoos = tattoos, max = Config.MaxPerVisit or 3 })
	SetNuiFocus(true, true)
	PlaceCamera()

	CreateThread(function()
		while menuOpen do
			DisableAllControlActions(0)
			Wait(0)
		end
	end)
end

function CloseTattooShop()
	if not menuOpen then return end
	menuOpen = false
	SetNuiFocus(false, false)
	SendNUIMessage({ action = "tattooClose" })

	if cam and DoesCamExist(cam) then
		RenderScriptCams(false, true, 400, true, true)
		DestroyCam(cam, false)
	end
	cam = nil

	ClearAdditionalText(9, 1)
	FreezeEntityPosition(PlayerPedId(), false)
	back, opacity = 1, 1
	ResetSkin()
	TriggerServerEvent('SmallTattoos:EndService')
end

function BuyTattoo(collection, name, label, price)
	ESX.TriggerServerCallback('SmallTattoos:PurchaseTattoo', function(success)
		if success then
			table.insert(currentTattoos, { collection = collection, nameHash = name, Count = opacity })
			RedrawOwned()
			SendUpdate()
		end
	end, currentTattoos, price, { collection = collection, nameHash = name, Count = opacity }, GetLabelText(label))
end

function RemoveTattoo(name, label)
	for k = #currentTattoos, 1, -1 do
		if currentTattoos[k].nameHash == name then
			table.remove(currentTattoos, k)
		end
	end
	TriggerServerEvent("SmallTattoos:RemoveTattoo", currentTattoos)
	Notify(("~o~Tatouage « %s » retiré~s~."):format(GetLabelText(label)))
	RedrawOwned()
	SendUpdate()
end

-- ---------------------------------------------------------------------
--  Actions de l'interface
-- ---------------------------------------------------------------------
RegisterNUICallback("tattoo_close", function(_, cb)
	cb("ok")
	CloseTattooShop()
end)

RegisterNUICallback("tattoo_zone", function(data, cb)
	cb("ok")
	if not menuOpen then return end
	for i, c in ipairs(Config.TattooCats) do
		if c[1] == data.zone then zoneIndex = i end
	end
	back = 1
	PlaceCamera() -- l'aperçu de la sélection reste affiché
end)

-- Rotation du personnage (cliquer-glisser sur l'écran)
RegisterNUICallback("tattoo_rotate", function(data, cb)
	cb("ok")
	if not menuOpen then return end
	local dx = math.max(-200, math.min(200, tonumber(data and data.dx) or 0))
	local ped = PlayerPedId()
	SetEntityHeading(ped, GetEntityHeading(ped) + dx * 0.5)
end)

RegisterNUICallback("tattoo_view", function(_, cb)
	cb("ok")
	if not menuOpen then return end
	back = back + 1
	PlaceCamera()
	PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
end)

-- Aperçu : tatouages possédés (sauf ceux à retirer) + tatouages sélectionnés
RegisterNUICallback("tattoo_preview_set", function(data, cb)
	cb("ok")
	if not menuOpen or type(data) ~= "table" then return end
	local removeSet = {}
	for _, h in ipairs(data.remove or {}) do removeSet[h] = true end

	local ped = PlayerPedId()
	ClearPedDecorations(ped)
	for _, v in pairs(currentTattoos) do
		if not removeSet[v.nameHash] then
			for i = 1, (v.Count or 1) do SetPedDecoration(ped, v.collection, v.nameHash) end
		end
	end
	local n = 0
	for _, h in ipairs(data.buy or {}) do
		local t = FindTattoo(h)
		if t and not IsOwned(h) then
			n = n + 1
			if n > (Config.MaxPerVisit or 3) then break end
			SetPedDecoration(ped, t.Collection, h)
		end
	end
end)

-- Validation : retire les tatouages marqués, puis achète la sélection
RegisterNUICallback("tattoo_validate", function(data, cb)
	cb("ok")
	if not menuOpen or type(data) ~= "table" then return end

	CreateThread(function()
		-- 1) Retraits (gratuits)
		local removeSet, removed = {}, 0
		for _, h in ipairs(data.remove or {}) do
			if IsOwned(h) then removeSet[h] = true end
		end
		if next(removeSet) then
			for k = #currentTattoos, 1, -1 do
				if removeSet[currentTattoos[k].nameHash] then
					table.remove(currentTattoos, k)
					removed = removed + 1
				end
			end
			TriggerServerEvent("SmallTattoos:RemoveTattoo", currentTattoos)
			Notify(("~o~%d tatouage(s) retiré(s)~s~."):format(removed))
		end

		-- 2) Achats, un par un (le serveur vérifie le prix et l'argent)
		local bought, count = 0, 0
		for _, h in ipairs(data.buy or {}) do
			count = count + 1
			if count > (Config.MaxPerVisit or 3) then break end
			local t = FindTattoo(h)
			if t and not IsOwned(h) then
				local p = promise.new()
				local entry = { collection = t.Collection, nameHash = h, Count = 1 }
				ESX.TriggerServerCallback('SmallTattoos:PurchaseTattoo', function(success)
					p:resolve(success)
				end, currentTattoos, TattooPrice(t), entry, GetLabelText(t.Name))
				if Citizen.Await(p) then
					table.insert(currentTattoos, entry)
					bought = bought + 1
				else
					break -- plus assez d'argent : on s'arrête là
				end
			end
		end

		RedrawOwned()
		if not menuOpen then return end
		SendUpdate()
	end)
end)


-- ---------------------------------------------------------------------
--  Liste rechargée par le serveur (ex. : dégradé acheté chez le coiffeur)
-- ---------------------------------------------------------------------
RegisterNetEvent("PRLF:tattoo:reload", function(list)
	if type(list) ~= "table" then return end
	currentTattoos = list
	if not menuOpen then RedrawOwned() end
end)

-- ---------------------------------------------------------------------
--  Mode métier : un tatoueur prend un client en charge
-- ---------------------------------------------------------------------
RegisterNetEvent("SmallTattoos:ServiceOpen", function(employeeName)
	if menuOpen then return end
	Notify(("Tu es pris en charge par ~b~%s~s~."):format(employeeName or "un tatoueur"))
	OpenTattooShop()
end)

local function NearestPlayer(maxDist)
	local myPos = GetEntityCoords(PlayerPedId())
	local best, bestDist = nil, maxDist
	for _, pl in ipairs(GetActivePlayers()) do
		if pl ~= PlayerId() then
			local d = #(GetEntityCoords(GetPlayerPed(pl)) - myPos)
			if d <= bestDist then best, bestDist = GetPlayerServerId(pl), d end
		end
	end
	return best
end

function Interact()
	ESX.TriggerServerCallback("SmallTattoos:State", function(state)
		state = state or { mode = "self" }
		if state.mode == "locked" then
			Notify("~r~" .. (state.message or Config.JobMode.LockedMessage))
		elseif state.mode == "service" then
			local target = NearestPlayer(Config.JobMode.ServiceDistance or 3.0)
			if not target then
				Notify("~r~Aucun client proche à tatouer.")
			else
				TriggerServerEvent("SmallTattoos:StartService", target)
			end
		else
			OpenTattooShop()
		end
	end)
end

-- ---------------------------------------------------------------------
--  Bulle « E Salon de tatouage » au-dessus du point
-- ---------------------------------------------------------------------
local promptVisible = false

local function HidePrompt()
	if promptVisible then
		SendNUIMessage({ action = "hidePrompt", id = "tattoo" })
		promptVisible = false
	end
end

local function ShowPrompt(pos)
	HidePrompt()
	PRLF_Core.DrawPill(pos + vector3(0.0, 0.0, 1.15), 'E', 'Salon de tatouage')
end

Citizen.CreateThread(function()
	while true do
		local sleep = 750
		local ped = PlayerPedId()
		local pos = GetEntityCoords(ped)
		local nearest, nearestDist = nil, 9999.0

		for _, v in pairs(Config.Shops) do
			local d = #(pos - v)
			if d < nearestDist then nearest, nearestDist = v, d end
		end

		if nearest and nearestDist <= (Config.PromptDistance or 15.0) and not menuOpen and not IsPedInAnyVehicle(ped, false) then
			sleep = 0
			ShowPrompt(nearest)
			if nearestDist <= (Config.OpenDistance or 2.0) and IsControlJustPressed(0, 38) then
				HidePrompt()
				Interact()
			end
		else
			HidePrompt()
		end

		Citizen.Wait(sleep)
	end
end)

AddEventHandler("onResourceStop", function(res)
	if res == GetCurrentResourceName() and menuOpen then
		CloseTattooShop()
	end
end)
