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

---@param reason string
AddEventHandler("playerDropped", function(reason)
    local playerId = tonumber(source)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local pCoords = GetEntityCoords(GetPlayerPed(playerId))

    removePlayer(playerId)

    if not xPlayer then return end

    local identifier = xPlayer.getIdentifier()
    local message = "**Information joueur**\n\n Nom: " .. xPlayer.getName() .. " - " .. GetPlayerName(source) .." \nLicense: " .. identifier .. "\n\nAncien ID: " .. source .. " \n Raison de deconnection: **" .. reason .. " **"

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
