-- variables gardées dans le go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_BATEAU_ENV = PRLF_GOFAST_BATEAU_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_BATEAU_ENV

local mission_blip = nil

-- ──────────────────────────────────────────────────────────────
--  Menu contextuel : liste tous les gofasts disponibles
-- ──────────────────────────────────────────────────────────────
function openGofastMenu(gofastIndex)
  -- ParislifeRP : plus de menu ox_lib, le go fast démarre directement
  local gf = Ryze.gofasts[gofastIndex]
  if not gf then return end
  local carData = gf.spawnVeh
  if IsSpawnPointClear(vector3(carData.coords.x, carData.coords.y, carData.coords.z), 2.5) then
    TriggerServerEvent("ryze:startingGoFast", gofastIndex)
  else
    TriggerEvent("Ryze:Notify", "Gofast", getLang('point_not_clear', gofastIndex), "error")
  end
end

local startedLivraison = false

function loadModel(model)
  if type(model) == 'number' then
      model = model
  else
      model = GetHashKey(model)
  end
  while not HasModelLoaded(model) do
      RequestModel(model)
      Citizen.Wait(0)
  end
end


RegisterNetEvent("ryze:startGofastClient")
AddEventHandler("ryze:startGofastClient", function(gofastIndex)
  startedLivraison = true
  local TimerBar = nil
  local startingTime = GetGameTimer()
  local gf = Ryze.gofasts[gofastIndex]
  if not gf then return end

  local selectedDelivery = gf.Delivery
  local selectedPoints = math.random(1, #gf.Delivery.position)
  local carData = gf.spawnVeh

  RequestModel(carData.model)
  while not HasModelLoaded(carData.model) do
    Citizen.Wait(0)
  end

  local veh = CreateVehicle(carData.model, carData.coords.x, carData.coords.y, carData.coords.z, carData.coords.w, true, true)

  if DoesEntityExist(veh) then
    if carData.spawnInVeh then
      TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    end

    if carData.plate then
      SetVehicleNumberPlateText(veh, carData.plate)
    end

    if carData.fuel then
      SetVehicleFuel(veh)
    end
  end

  SetNewWaypoint(carData.coords.x, carData.coords.y)

  local netId = NetworkGetNetworkIdFromEntity(veh)
  SetNetworkIdCanMigrate(netId, false)
  TriggerServerEvent("Ryze:setVehicleData", netId, gofastIndex)

  mission_blip = AddBlipForCoord(selectedDelivery.position[selectedPoints])
  SetBlipRoute(mission_blip, true)
  SetBlipSprite(mission_blip, 1)
  SetBlipColour(mission_blip, 5)
  SetBlipAsShortRange(mission_blip, false)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentString(selectedDelivery.BlipName)
  EndTextCommandSetBlipName(mission_blip)
  SetBlipRoute(mission_blip, true)

  Ryze.PoliceAlert(GetEntityCoords(PlayerPedId()), selectedDelivery.position[selectedPoints], gofastIndex)
  TimerBar = AddTimerBar("Temps restants", {endTime=GetGameTimer() + Ryze.cooldown.timeDoingGofast})

  PlaySoundFrontend(-1, Ryze.MissionSound, Ryze.Soundset, true)

  while startedLivraison and DoesEntityExist(veh) do
    local pVehicle = GetVehiclePedIsUsing(PlayerPedId())
    local vehEngine = GetVehicleEngineHealth(veh)

    local remainingTime = (startingTime + Ryze.cooldown.timeDoingGofast) - GetGameTimer()

    if remainingTime <= 500 then
        SetVehicleEngineHealth(veh, GetVehicleEngineHealth(veh) - 10)
        SetVehicleSteeringScale(veh, 0.7)
        ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.1)
    end

    if remainingTime <= 0 then
        RemoveBlip(mission_blip)
        TriggerServerEvent("Ryze:gofastFail", gofastIndex)
        RemoveTimerBar()
        AddExplosion(GetEntityCoords(veh), 15, 0.50, true, false, 1.00)
        TriggerEvent("Ryze:Notify", "Gofast", getLang('fail_time', gofastIndex), "error")
        startedLivraison = false
    end

    if vehEngine < gf.spawnVeh.engineFail then
      Wait(1000)
      TriggerServerEvent("Ryze:gofastFail", gofastIndex)
      RemoveTimerBar()
      TriggerEvent("Ryze:Notify", "Gofast", getLang('fail_engine', gofastIndex), "error")
      startedLivraison = false
    end

    -- Vérifie que le joueur est dans le bon type de véhicule (bateau, voiture, etc.)
    if gf.vehicleCheck(veh) and pVehicle == veh then
      if selectedPoints then
        local distance = #(GetEntityCoords(PlayerPedId()) - vector3(selectedDelivery.position[selectedPoints]))

        if distance < 20.0 then
          DrawMarker(1, vector3(
            selectedDelivery.position[selectedPoints]),
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            selectedDelivery.MarkerSize,
            selectedDelivery.MarkerSize,
            2.0,
            selectedDelivery.MarkerColor.r,
            selectedDelivery.MarkerColor.g, selectedDelivery.MarkerColor.b, selectedDelivery.MarkerColor.a, false, true, 2, false, false, false, false)
        end

        if distance < selectedDelivery.MarkerSize then
          ShowHelpNotification(getLang("delivery", gofastIndex))
          if IsControlJustPressed(1, 51) then
            RemoveTimerBar()
            TriggerServerEvent("Ryze:gofastReward", selectedPoints, gofastIndex)
            RemoveBlip(mission_blip)
            startedLivraison = false
          end
        else
          DrawSub(getLang("go_to_deliveryPoint", gofastIndex) or "", 1500)
        end
      end
    else
      local coordsVeh = GetEntityCoords(veh)
      DrawMarker(1, coordsVeh.x, coordsVeh.y, coordsVeh.z - 1.0, 0.0, 0.0, 0.0, 0, 0, 0, 1.0, 1.0, 100.0, 255, 255, 0, 255, false, false, false, false)
      DrawSub(getLang("take_vehicle", gofastIndex), 1)
    end

    Wait(0)
  end

  RemoveTimerBar()
end)


-- ParislifeRP : plus d'ox_target, bulle « E Démarrer le gofast » au-dessus du PNJ
Citizen.CreateThread(function()
  local npcs = {}
  for gofastIndex, gf in ipairs(Ryze.gofasts) do
    local npc = createPed(gf.ped, vector3(gf.coords.x, gf.coords.y, gf.coords.z), gf.coords.w)
    if npc then npcs[#npcs + 1] = { ped = npc, index = gofastIndex, label = gf.target.label } end
  end

  local lockedUntil = 0
  while true do
    local sleep = 750
    local pos = GetEntityCoords(PlayerPedId())
    for _, n in ipairs(npcs) do
      if DoesEntityExist(n.ped) then
        local dist = #(pos - GetEntityCoords(n.ped))
        if dist < 15.0 then sleep = 0 end
        if dist < 2.5 and not startedLivraison and not IsPedInAnyVehicle(PlayerPedId(), false) then
          PRLF_DrawPill(GetOffsetFromEntityInWorldCoords(n.ped, 0.0, 0.0, 1.15), 'E', n.label)
          if IsControlJustReleased(0, 38) and GetGameTimer() > lockedUntil then
            lockedUntil = GetGameTimer() + 3000
            openGofastMenu(n.index)
          end
        end
      end
    end
    Wait(sleep)
  end
end)


-- ──────────────────────────────────────────────────────────────
--  Timer bars (inchangé)
-- ──────────────────────────────────────────────────────────────
local ScreenCoords = { baseX = 0.918, baseY = 0.984, titleOffsetX = 0.012, titleOffsetY = -0.012, valueOffsetX = 0.0785, valueOffsetY = -0.0165, pbarOffsetX = 0.047, pbarOffsetY = 0.0015 }
local Sizes = {	timerBarWidth = 0.165, timerBarHeight = 0.035, timerBarMargin = 0.038, pbarWidth = 0.0616, pbarHeight = 0.0105 }

local activeBars = {}

AddTimerBar = function(title, itemData)
	if not itemData then return end
	RequestStreamedTextureDict("timerbars", true)

	local barIndex = #activeBars + 1
	activeBars[barIndex] = {
		title = title,
		text = itemData.text,
		textColor = itemData.color or { 255, 255, 255, 255 },
		percentage = itemData.percentage,
		endTime = itemData.endTime,
		pbarBgColor = itemData.bg or { 155, 155, 155, 255 },
		pbarFgColor = itemData.fg or { 255, 255, 255, 255 }
	}

	return barIndex
end

RemoveTimerBar = function()
	activeBars = {}
	SetStreamedTextureDictAsNoLongerNeeded("timerbars")
end

UpdateTimerBar = function(barIndex, itemData)
	if not activeBars[barIndex] or not itemData then return end
	for k,v in pairs(itemData) do
		activeBars[barIndex][k] = v
	end
end

local HideHudComponentThisFrame = HideHudComponentThisFrame
local GetSafeZoneSize = GetSafeZoneSize
local DrawSprite = DrawSprite
local DrawText2 = DrawText2
local DrawRect = DrawRect
local SecondsToClock = SecondsToClock
local GetGameTimer = GetGameTimer
local textColor = { 200, 100, 100 }
local math = math

function SecondsToClock1(seconds)
	seconds = tonumber(seconds)

	if seconds <= 0 then
		return "00:00"
	else
		mins = string.format("%02.f", math.floor(seconds / 60))
		secs = string.format("%02.f", math.floor(seconds - mins * 60))
		return string.format("%s:%s", mins, secs)
	end
end

Citizen.CreateThread(function()
	while true do
		local attente = 250

		local safeZone = GetSafeZoneSize()
		local safeZoneX = (1.0 - safeZone) * 0.5
		local safeZoneY = (1.0 - safeZone) * 0.5

		if #activeBars > 0 then
			attente = 1
			HideHudComponentThisFrame(6)
			HideHudComponentThisFrame(7)
			HideHudComponentThisFrame(8)
			HideHudComponentThisFrame(9)

			for i,v in pairs(activeBars) do
				local drawY = (ScreenCoords.baseY - safeZoneY) - (i * Sizes.timerBarMargin);
				DrawSprite("timerbars", "all_black_bg", ScreenCoords.baseX - safeZoneX, drawY, Sizes.timerBarWidth, Sizes.timerBarHeight, 0.0, 255, 255, 255, 160)
				DrawText2(0, v.title, 0.3, (ScreenCoords.baseX - safeZoneX) + ScreenCoords.titleOffsetX, drawY + ScreenCoords.titleOffsetY, v.textColor, false, 2)

				if v.percentage then
					local pbarX = (ScreenCoords.baseX - safeZoneX) + ScreenCoords.pbarOffsetX;
					local pbarY = drawY + ScreenCoords.pbarOffsetY;
					local width = Sizes.pbarWidth * v.percentage;

					DrawRect(pbarX, pbarY, Sizes.pbarWidth, Sizes.pbarHeight, v.pbarBgColor[1], v.pbarBgColor[2], v.pbarBgColor[3], v.pbarBgColor[4])
					DrawRect((pbarX - Sizes.pbarWidth / 2) + width / 2, pbarY, width, Sizes.pbarHeight, v.pbarFgColor[1], v.pbarFgColor[2], v.pbarFgColor[3], v.pbarFgColor[4])
				elseif v.text then
					DrawText2(0, v.text, 0.425, (ScreenCoords.baseX - safeZoneX) + ScreenCoords.valueOffsetX, drawY + ScreenCoords.valueOffsetY, v.textColor, false, 2)
				elseif v.endTime then
					local remainingTime = math.floor(v.endTime - GetGameTimer())
					DrawText2(0, SecondsToClock1(remainingTime / 1000), 0.425, (ScreenCoords.baseX - safeZoneX) + ScreenCoords.valueOffsetX, drawY + ScreenCoords.valueOffsetY, remainingTime <= 0 and textColor or v.textColor, false, 2)
				end
			end
		end
		Wait(attente)
	end
end)

function DrawText2(intFont, strText, floatScale, intPosX, intPosY, color, boolShadow, intAlign, addWarp)
	SetTextFont(intFont)
	SetTextScale(floatScale, floatScale)

	if boolShadow then
		SetTextDropShadow(0, 0, 0, 0, 0)
		SetTextEdge(0, 0, 0, 0, 0)
	end

	SetTextColour(color[1], color[2], color[3], 255)
	if intAlign == 0 then
		SetTextCentre(true)
	else
		SetTextJustification(intAlign or 1)
		if intAlign == 2 then
			SetTextWrap(.0, addWarp or intPosX)
		end
	end

	SetTextEntry("jamyfafi")
	AddLongString(strText)

	DrawText(intPosX, intPosY)
end

function AddLongString(txt)
	local maxLen = 100
	for i = 0, string.len(txt), maxLen do
		local sub = string.sub(txt, i, math.min(i + maxLen, string.len(txt)))
		AddTextComponentString(sub)
	end
end
