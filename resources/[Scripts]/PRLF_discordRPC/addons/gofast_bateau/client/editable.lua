-- variables gardées dans le go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_BATEAU_ENV = PRLF_GOFAST_BATEAU_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_BATEAU_ENV

-- ESX vient de PRLF_discordRPC (ses notifications passent déjà par dNotif)
Framework, PlayerLoaded, PlayerData = 'esx', nil, {}

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    PlayerLoaded = true
end)

RegisterNetEvent('esx:onPlayerSpawn', function()
    TriggerEvent('ryze_bridge:onPlayerSpawn')
end)

AddEventHandler('esx:onPlayerDeath', function(data)
    TriggerEvent('ryze_bridge:onPlayerDeath')
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    table.wipe(PlayerData)
    PlayerLoaded = false
end)

RegisterNetEvent('esx:setJob', function(job)
    PlayerData.job = job
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName or not ESX.PlayerLoaded then return end
    PlayerData = ESX.GetPlayerData()
    PlayerLoaded = true
end)

AddEventHandler('esx:setPlayerData', function(key, value)
    if GetInvokingResource() ~= 'es_extended' then return end
    PlayerData[key] = value
end)

function HasGroup(filter)
    local type = type(filter)

    if type == 'string' then
        if PlayerData.job.name == filter then
            return PlayerData.job.name, PlayerData.job.grade
        end
    else
        local tabletype = table.type(filter)

        if tabletype == 'hash' then
            local grade = filter[PlayerData.job.name]

            if grade and grade <= PlayerData.job.grade then
                return PlayerData.job.name, PlayerData.job.grade
            end
        elseif tabletype == 'array' then
            for i = 1, #filter do
                if PlayerData.job.name == filter[i] then
                    return PlayerData.job.name, PlayerData.job.grade
                end
            end
        end
    end
end

function ShowHelpNotification(msg)
  BeginTextCommandDisplayHelp('STRING')
  AddTextComponentSubstringPlayerName(msg)
  EndTextCommandDisplayHelp(0, false, true, -1)
end

function DrawSub(msg, time)
	ClearPrints()
	BeginTextCommandPrint("STRING")
	AddTextComponentSubstringPlayerName(msg)
	EndTextCommandPrint(time, true)
end

local function createBlip(coords, sprite, color, scale, name, isShortRange)
  local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
  SetBlipSprite(blip, sprite)
  SetBlipDisplay(blip, 4)
  SetBlipScale(blip, scale)
  SetBlipAsShortRange(blip, isShortRange)
  SetBlipColour(blip, color)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentSubstringPlayerName(name)
  EndTextCommandSetBlipName(blip)
  return blip
end

local function createBlipRadius(coords, radius, color, alpha, isShortRange)
  local blip = AddBlipForRadius(coords.x, coords.y, coords.z, radius)
  SetBlipHighDetail(blip, true)
  SetBlipColour(blip, color)
  SetBlipAlpha(blip, alpha)
  SetBlipAsShortRange(blip, isShortRange)
  return blip
end

function createPed(modelHash, coords, heading)
  lib.requestModel(modelHash)

  local npc = CreatePed(4, modelHash, coords.x, coords.y, coords.z, heading, false, true)
  if not DoesEntityExist(npc) then
      return nil
  end
  PlaceObjectOnGroundProperly(npc)
  SetEntityHeading(npc, heading)
  Wait(100)
  FreezeEntityPosition(npc, true)
  SetEntityInvincible(npc, true)
  SetBlockingOfNonTemporaryEvents(npc, true)
  SetModelAsNoLongerNeeded(npc)
  return npc
end

local alert = false
local selected = 1

-- ParislifeRP : l'ancien appel « E prendre / N refuser » est remplacé par le système d'appels
-- de PRLF_discordRPC (notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, point GPS)

-- Passe gofastIndex au serveur pour qu'il le retransmette aux cops
Ryze.PoliceAlert = function(coords, delivery, gofastIndex)
  if Ryze.Cops.dispatch == "default" then
      TriggerServerEvent("ryze_gofast:policeAlert", coords, delivery, gofastIndex)
  end
end

function GetVehicles()
	return GetGamePool('CVehicle')
end

function EnumerateEntitiesWithinDistance(entities, isPlayerEntities, coords, maxDistance)
	local nearbyEntities = {}
	if coords then
		coords = vector3(coords.x, coords.y, coords.z)
	else
		local playerPed = PlayerPedId()
		coords = GetEntityCoords(playerPed)
	end
	for k, entity in pairs(entities) do
		local distance = #(coords - GetEntityCoords(entity))
		if distance <= maxDistance then
			nearbyEntities[#nearbyEntities+1] = isPlayerEntities and k or entity
		end
	end
	return nearbyEntities
end

function GetVehiclesInArea(coords, maxDistance) -- Vehicle inspection in designated area
	return EnumerateEntitiesWithinDistance(GetVehicles(), false, coords, maxDistance) 
end

function IsSpawnPointClear(coords, maxDistance) -- Check the spawn point to see if it's empty or not:
	return #GetVehiclesInArea(coords, maxDistance) == 0 
end



local islandVec = vector3(4840.571, -5174.425, 2.0)
local _isCloseToCayo = false
local _isCayoMinimapLoaded = false


Citizen.CreateThread(function()
    while true do
        local pCoords = GetEntityCoords(GetPlayerPed(-1))
        local isCloseToCayo = #(pCoords - islandVec) < 2000.0

        if _isCloseToCayo ~= isCloseToCayo then
            _isCloseToCayo = isCloseToCayo
            _isCayoMinimapLoaded = isCloseToCayo

            SetIslandEnabled("HeistIsland", isCloseToCayo)
            SetUseIslandMap(isCloseToCayo)
            SetAiGlobalPathNodesType(isCloseToCayo and 1 or 0)
            SetScenarioGroupEnabled('Heist_Island_Peds', isCloseToCayo)
            SetAudioFlag('PlayerOnDLCHeist4Island', isCloseToCayo)
            SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Zones', isCloseToCayo, true)
            SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Disabled_Zones', not isCloseToCayo, true)
            
            SetToggleMinimapHeistIsland(isCloseToCayo)
        end

        Citizen.Wait(5000)
    end
end)

Citizen.CreateThread(function()
    while true do
        local wait = 500

        if IsPauseMenuActive() and not IsMinimapInInterior() then
            if _isCayoMinimapLoaded then
                _isCayoMinimapLoaded = false
                SetToggleMinimapHeistIsland(false)
            end

            SetRadarAsExteriorThisFrame()
            SetRadarAsInteriorThisFrame(GetHashKey("h4_fake_islandx"), 4700.0, -5145.0, 0, 0)
            wait = 0
        elseif not _isCayoMinimapLoaded and _isCloseToCayo then
            _isCayoMinimapLoaded = true
            SetToggleMinimapHeistIsland(true)
        end

        Citizen.Wait(wait)
    end
end)