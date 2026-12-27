local _ENV = PRLF2_Env('radar') -- PRLF_Core2 : environnement isolé (PRLF_Radar)
ESX = exports['es_extended']:getSharedObject()
local activeCalls = {}

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local radarList = {}

function initializeRadarList()
    for radarId, radarData in pairs(Config.Locations) do
        radarList[radarId] = {
            status = "clean", -- Default status
            flash_prop_model_neuf = radarData.flash_prop_model_neuf,
            flash_prop_model_tag = radarData.flash_prop_model_tag,
            flash_prop_position = radarData.flash_prop_position,
            flash_position = radarData.flash_position,
            flash_position_distance = radarData.flash_position_distance,
            alert_position_distance = radarData.alert_position_distance,
            flash_price = radarData.flash_price,
            flash_speed = radarData.flash_speed
        }
    end

    TriggerClientEvent('fs:radar-system:cl:sync', -1, radarList)
end

---------------------------------------------------------------

local function syncRadarForPlayer(playerId)
    TriggerClientEvent('fs:radar-system:cl:sync', playerId, radarList)
end

RegisterNetEvent('playerSpawned')
AddEventHandler('playerSpawned', function()
    local src = source
    syncRadarForPlayer(src)
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerId)
    syncRadarForPlayer(playerId)
end)

RegisterNetEvent('esx:onPlayerSpawn')
AddEventHandler('esx:onPlayerSpawn', function()
    local src = source
    syncRadarForPlayer(src)
end)

AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
    local src = source
    syncRadarForPlayer(src)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then initializeRadarList() end
end)

Citizen.CreateThread(function()
    Wait(1000)
    TriggerClientEvent('fs:radar-system:cl:sync', -1, radarList)
end)


local taggedRadars = {}

RegisterNetEvent('fs:radar-system:sv:tagRadar')
AddEventHandler('fs:radar-system:sv:tagRadar', function(radarId)
    local src = source
    local currentTime = os.time()

    if taggedRadars[radarId] and currentTime < taggedRadars[radarId] then
        local remainingTime = math.ceil((taggedRadars[radarId] - currentTime) / 60)
        TriggerClientEvent('fs:radar-system:cl:notification', src,
            'Ce radar a déjà été tagué. Veuillez réessayer dans ' .. remainingTime .. ' minutes.')
    else
        if radarList[radarId] then
            radarList[radarId].status = "tagged"
            taggedRadars[radarId] = currentTime + Config.TagTime * 60
            TriggerClientEvent('fs:radar-system:cl:sync', -1, radarList)
            TriggerClientEvent('fs:radar-system:cl:notification', src, 'Vous avez tagué le radar.')

            local radarData = Config.Locations[radarId]
            if radarData then
                local coords = vector3(radarData.flash_prop_position[1], radarData.flash_prop_position[2],
                    radarData.flash_prop_position[3])
                local xPlayers = ESX.GetPlayers()

                for i = 1, #xPlayers, 1 do
                    local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
                    if xPlayer and (xPlayer.job.name == 'police' or xPlayer.job.name == 'municipale' or xPlayer.job.name == 'gn') then
                        TriggerClientEvent('fs:radar-system:cl:notifyPolice', xPlayers[i], coords, radarId)
                    end
                end
            end
        end
    end
end)

RegisterNetEvent('fs:radar-system:sv:cleanRadar')
AddEventHandler('fs:radar-system:sv:cleanRadar', function(radarId)
    local src = source
    if radarList[radarId] then
        radarList[radarId].status = "clean"
        activeCalls[radarId] = nil
        TriggerClientEvent('fs:radar-system:cl:sync', -1, radarList)
        TriggerClientEvent('fs:radar-system:cl:notification', src, 'Vous avez nettoyé le radar.')
    end
end)

ESX.RegisterServerCallback('fs:radar-system:sv:getCall', function(source, cb, id)
    cb(activeCalls[id])
end)

RegisterNetEvent('fs:radar-system:sv:takeCall')
AddEventHandler('fs:radar-system:sv:takeCall', function(id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        activeCalls[id] = xPlayer.getName()
    end
end)

PRLF2_Done('radar') -- PRLF_Core2 : fichier chargé jusqu'au bout
