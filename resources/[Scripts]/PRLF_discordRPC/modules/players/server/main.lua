Core.RegisterModule("players", "server")

local players = {}
local ClockinWebhook = Config.Webhooks.Disconnect

GlobalState.onlineCount = GlobalState.onlineCount or 0

---@param playerId number
local function addPlayer(playerId)
    if not playerId then return end
    if players[playerId] then return end
    players[playerId] = true
    GlobalState.onlineCount = GlobalState.onlineCount + 1
end

---@param playerId number
local function removePlayer(playerId)
    if not playerId then return end
    if not players[playerId] then return end
    players[playerId] = nil
    GlobalState.onlineCount = math.max(GlobalState.onlineCount - 1, 0)
end

---@param playerId number
AddEventHandler("esx:playerLoaded", function(playerId)
    playerId = tonumber(playerId or source)
    addPlayer(playerId)
end)

-- Raison FiveM -> explication claire pour le staff (et pour l'assistant logs du bot)
local function disconnectType(reason)
    local r = tostring(reason or ''):lower()
    if r:find('game crashed', 1, true) or r:find('crash', 1, true) then return 'Crash du jeu' end
    if r:find('timed out', 1, true) or r:find('timeout', 1, true) then return 'Perte de connexion ou jeu fermé de force' end
    if r:find('ban', 1, true) then return 'Banni' end
    if r == 'exiting' or r:find('exiting', 1, true) or r:find('disconnected', 1, true) or r:find('quit', 1, true) then
        return 'Quitté le jeu (fermeture normale ou Alt+F4)'
    end
    if r:find('kick', 1, true) or r:find('expuls', 1, true) then return 'Expulsé (kick)' end
    return 'Autre (voir la raison)'
end

---@param reason string
AddEventHandler("playerDropped", function(reason)
    local playerId = tonumber(source)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local pCoords = GetEntityCoords(GetPlayerPed(playerId))

    removePlayer(playerId)

    if not xPlayer then return end

    local identifier = xPlayer.getIdentifier()
    local discordId = GetPlayerIdentifierByType(playerId, 'discord')
    discordId = discordId and discordId:gsub('^discord:', '') or nil
    local license = GetPlayerIdentifierByType(playerId, 'license') or identifier
    local message = "**Information joueur**\n\n" ..
        "Nom RP: " .. xPlayer.getName() .. "\n" ..
        "Nom FiveM: " .. (GetPlayerName(playerId) or "?") .. "\n" ..
        "Ancien ID: " .. playerId .. "\n" ..
        "Type: " .. disconnectType(reason) .. "\n" ..
        "Raison: " .. tostring(reason or "?") .. "\n" ..
        "License: " .. license .. "\n" ..
        "Identifiant: " .. identifier .. "\n" ..
        "Discord: " .. (discordId and ("<@" .. discordId .. "> `" .. discordId .. "`") or "Pas de Discord lié") .. "\n" ..
        "Position: " .. ("%.1f, %.1f, %.1f"):format(pCoords.x, pCoords.y, pCoords.z)

    Discord.sendLog(ClockinWebhook, "Deconnection d'un joueur", message, 16711680)
    TriggerClientEvent("utils:playerDisconnect", -1, source, { res = reason, name = xPlayer.getName(), pos = pCoords })
end)

---@param resourceName string
AddEventHandler("onResourceStart", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    CreateThread(function()
        players = {}
        GlobalState.onlineCount = 0
        for _, pid in ipairs(GetPlayers()) do
            pid = tonumber(pid)
            players[pid] = true
            GlobalState.onlineCount = GlobalState.onlineCount + 1
        end
    end)
end)
