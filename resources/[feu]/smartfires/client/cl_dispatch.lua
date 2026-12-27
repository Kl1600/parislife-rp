local ESX = exports.es_extended:getSharedObject()

local function GetStreetAtCoords(coords)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName               = GetStreetNameFromHashKey(streetHash) or 'Rue inconnue'
    local crossName                = GetStreetNameFromHashKey(crossingHash)
    if crossName and crossName ~= '' then
        return streetName .. ' / ' .. crossName
    end

    return streetName
end

local function GetDistanceToFire(coords)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local dist = #(playerCoords - vector3(coords.x, coords.y, coords.z))
    return math.floor(dist)
end

local function GetZoneName(coords)
    local zoneHash = GetNameOfZone(coords.x, coords.y, coords.z)
    return GetLabelText(zoneHash) or 'Zone inconnue'
end

local function PlayDispatchSound()
    local snd = Config.Alerts.inGame.sound
    if not snd or not snd.enabled then return end

    PlaySoundFrontend(-1, snd.name or 'CONFIRM_BEEP', snd.set or 'HUD_MINI_GAME_SOUNDSET', true)
end

local function BuildDispatchMessage(coords, label)
    local street   = GetStreetAtCoords(coords)
    local zone     = GetZoneName(coords)
    local distance = GetDistanceToFire(coords)

    local lines    = {
        '🚨 ~r~ALERTE INCENDIE~s~',
        '',
        '📋 ~y~Type :~s~ ' .. (label or 'Incendie'),
        '📍 ~y~Rue :~s~ ' .. street,
        '🏘️ ~y~Quartier :~s~ ' .. zone,
        '📏 ~y~Distance :~s~ ' .. tostring(distance) .. 'm',
        '',
        '⚠️ ~o~Rendez-vous sur les lieux rapidement~s~',
    }

    return table.concat(lines, '\n')
end

RegisterNetEvent('smartfires:client:triggerDispatch', function(coords, label)
    if ESX.GetPlayerData().job.name ~= 'pompier' then return end

    local c = vector3(coords.x, coords.y, coords.z)
    PlayDispatchSound()

    local message = BuildDispatchMessage(c, label)
    ESX.ShowNotification(message, 'error', 8000)
end)

RegisterNetEvent('smartfires:client:fetchStreetName', function(reqId, coords)
    local streetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    TriggerServerEvent('smartfires:server:returnStreetName', reqId, streetName)
end)
