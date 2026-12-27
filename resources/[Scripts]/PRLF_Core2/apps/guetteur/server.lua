local _ENV = PRLF2_Env('guetteur') -- PRLF_Core2 : environnement isolé (Noxis_Guetteur)
local ESX = exports.es_extended:getSharedObject()

local ActiveSpotters = {}
local DismissedSpotters = {}

local StaffNoClipGuetteur = {}


local function isStaffInNoClip(src)
    return StaffNoClipGuetteur[src] == true
end

RegisterNetEvent("territories:setStaffNoClip")
AddEventHandler("territories:setStaffNoClip", function(state)
    local src = source
    if state then
        StaffNoClipGuetteur[src] = true
    else
        StaffNoClipGuetteur[src] = nil
    end

    TriggerClientEvent("territories:setStaffNoClip", src, state == true)

    RebuildPoliceList()
end)

AddEventHandler("playerDropped", function()
    StaffNoClipGuetteur[source] = nil
end)

local function tablelength(T)
    local count = 0
    for _ in pairs(T) do count = count + 1 end
    return count
end

local function getPlayerCoords(src)
    local ped = GetPlayerPed(src)
    if ped and DoesEntityExist(ped) then
        return GetEntityCoords(ped)
    end
    return nil
end

local PlayerJobCache = {} -- [src] = { job="xxx", isPolice=bool }
local PoliceSources = {}  -- array de src police (hors staff noclip)

function RebuildPoliceList()
    local newPolice = {}
    for src, entry in pairs(PlayerJobCache) do
        if entry and entry.isPolice and (not isStaffInNoClip(src)) then
            newPolice[#newPolice + 1] = src
        end
    end
    PoliceSources = newPolice
end

local function setJobCache(src, jobName)
    local isPolice = (jobName and Config.PoliceJobs[jobName]) and true or false
    PlayerJobCache[src] = { job = jobName, isPolice = isPolice }
end

AddEventHandler("esx:playerLoaded", function(playerId, xPlayer)
    local jobName = xPlayer.job and xPlayer.job.name
    setJobCache(playerId, jobName)
    RebuildPoliceList()
end)

AddEventHandler("esx:setJob", function(playerId, job, lastJob)
    local jobName = job and job.name
    setJobCache(playerId, jobName)
    RebuildPoliceList()
end)

AddEventHandler("playerDropped", function()
    local src = source
    PlayerJobCache[src] = nil
    StaffNoClipGuetteur[src] = nil
    RebuildPoliceList()
end)


local GRID_SIZE = 120.0
local GRID_TICK_MS = 1500

local Grid = {}           -- ["gx:gy"] = { [src]=true, ... }
local PlayerCell = {}     -- [src] = "gx:gy"

local function cellKeyFromCoords(c)
    local gx = math.floor(c.x / GRID_SIZE)
    local gy = math.floor(c.y / GRID_SIZE)
    return gx .. ":" .. gy, gx, gy
end

local function gridAdd(src, key)
    Grid[key] = Grid[key] or {}
    Grid[key][src] = true
    PlayerCell[src] = key
end

local function gridRemove(src)
    local key = PlayerCell[src]
    if key and Grid[key] then
        Grid[key][src] = nil
        if next(Grid[key]) == nil then
            Grid[key] = nil
        end
    end
    PlayerCell[src] = nil
end

CreateThread(function()
    while true do
        Wait(GRID_TICK_MS)

        if next(ActiveSpotters) == nil then
            Wait(2000)
        end

        local players = GetPlayers()
        for i = 1, #players do
            local src = tonumber(players[i])
            if src then
                local c = getPlayerCoords(src)
                if c then
                    local key = cellKeyFromCoords(c)
                    if PlayerCell[src] ~= key then
                        gridRemove(src)
                        gridAdd(src, key)
                    end
                else
                    if PlayerCell[src] then gridRemove(src) end
                end
            end
        end
    end
end)

AddEventHandler("playerDropped", function()
    gridRemove(source)
end)

local function getNearbyPlayersByCoords(centerCoords)
    local _, gx, gy = cellKeyFromCoords(centerCoords)
    local list = {}

    for dx = -1, 1 do
        for dy = -1, 1 do
            local k = (gx + dx) .. ":" .. (gy + dy)
            local cell = Grid[k]
            if cell then
                for src in pairs(cell) do
                    list[#list + 1] = src
                end
            end
        end
    end

    return list
end

RegisterNetEvent('gemini_guetteur:requestSync', function()
    TriggerClientEvent('gemini_guetteur:syncSpotters', source, ActiveSpotters)
end)

ESX.RegisterServerCallback('gemini_guetteur:getNbGuetteurs', function(source, cb)
    local count = 0
    for _, owners in pairs(ActiveSpotters) do
        if owners and owners[source] then
            count = count + 1
        end
    end
    cb(count)
end)

function SendLog(title, message, color)
    if Config.Webhook and Config.Webhook ~= "" then
        local embed = { {
            ["color"] = color,
            ["title"] = "**" .. title .. "**",
            ["description"] = message,
            ["footer"] = { ["text"] = os.date("%H:%M:%S") }
        } }

        PerformHttpRequest(
            Config.Webhook,
            function(err, text, headers) end,
            'POST',
            json.encode({ username = "Guetteur", embeds = embed }),
            { ['Content-Type'] = 'application/json' }
        )
    end
end

RegisterNetEvent('gemini_guetteur:manualAlert', function()
    local src = source
    if isStaffInNoClip(src) then return end

    local myCoords = getPlayerCoords(src)
    if not myCoords then return end

    local radius = (Config.AlertSettings and Config.AlertSettings.PlayerRadius) or 100.0
    SendLog("📢 ALERTE JOUEUR", ("Joueur: %s"):format(GetPlayerName(src)), 15158332)

    local candidates = getNearbyPlayersByCoords(myCoords)
    
    for i = 1, #candidates do
        local tSrc = candidates[i]
        if tSrc ~= src then
            local entry = PlayerJobCache[tSrc]
            if entry and (not entry.isPolice) then
                local c = getPlayerCoords(tSrc)
                if c and #(myCoords - c) <= radius then
                    TriggerClientEvent('gemini_guetteur:policeAlert', tSrc, 'joueur')
                end
            end
        end
    end
end)

RegisterNetEvent('gemini_guetteur:pay', function(spotterId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if DismissedSpotters[spotterId] then
        xPlayer.showNotification('~r~Guetteur absent.')
        return
    end

    local spotterData = nil
    for _, v in pairs(Config.Guetteurs) do
        if v.id == spotterId then
            spotterData = v
            break
        end
    end
    if not spotterData then return end

    ActiveSpotters[spotterId] = ActiveSpotters[spotterId] or {}

    if ActiveSpotters[spotterId][src] then
        xPlayer.showNotification('~r~Vous avez déjà engagé ce guetteur.')
        return
    end

    if xPlayer.getMoney() >= spotterData.price then
        xPlayer.removeMoney(spotterData.price)
        SendLog("💰 GUETTEUR ENGAGÉ", ("Joueur: %s\nID: %s"):format(GetPlayerName(src), spotterId), 3066993)

        ActiveSpotters[spotterId][src] = true

        TriggerClientEvent('gemini_guetteur:activateClient', src, spotterId)
        TriggerClientEvent('gemini_guetteur:syncSpotters', -1, ActiveSpotters)

        -- Lance le monitoring uniquement si c'est le 1er qui engage ce guetteur
        if tablelength(ActiveSpotters[spotterId]) == 1 then
            StartMonitoring(spotterId, spotterData)
        end
    else
        xPlayer.showNotification('~r~Pas assez d\'argent.')
    end
end)

RegisterNetEvent('gemini_guetteur:dismissNPC', function(spotterId, isForce)
    local src = source

    DismissedSpotters[spotterId] = true
    ActiveSpotters[spotterId] = nil -- reset complet

    TriggerClientEvent('gemini_guetteur:syncSpotters', -1, ActiveSpotters)
    TriggerClientEvent('gemini_guetteur:clientDismiss', -1, spotterId, src, isForce)

    local time = (Config.AlertSettings and Config.AlertSettings.DisappearTime or 600) * 1000
    SetTimeout(time, function()
        if DismissedSpotters[spotterId] then
            DismissedSpotters[spotterId] = nil
            TriggerClientEvent('gemini_guetteur:clientRespawn', -1, spotterId)
        end
    end)
end)

RegisterNetEvent('gemini_guetteur:restoreNPC', function(spotterId)
    if DismissedSpotters[spotterId] then
        DismissedSpotters[spotterId] = nil
        TriggerClientEvent('gemini_guetteur:clientRespawn', -1, spotterId)
    end
end)

function StartMonitoring(id, data)
    CreateThread(function()
        local surveillanceTime = 15 * 60 * 1000
        local endTime = GetGameTimer() + surveillanceTime

        local spotterId = data.id
        local npcCoords = vector3(data.coords.x, data.coords.y, data.coords.z)

        local radius = data.radius or 80.0
        local alertRadius = (Config.AlertSettings and Config.AlertSettings.NPCRadius) or 80.0

        local lastAlert = 0
        local alertCooldown = 30000

        while GetGameTimer() < endTime do
            if DismissedSpotters[spotterId] or not ActiveSpotters[spotterId] then
                break
            end

            Wait(1500)

            local now = GetGameTimer()
            if (now - lastAlert) < alertCooldown then
                goto continue
            end

            local candidates = getNearbyPlayersByCoords(npcCoords)
            local policeSeen = false

            for i = 1, #candidates do
                local pSrc = candidates[i]
                local entry = PlayerJobCache[pSrc]
                
                if entry and entry.isPolice and (not isStaffInNoClip(pSrc)) then
                    local c = getPlayerCoords(pSrc)
                    if c and #(npcCoords - c) <= radius then
                        policeSeen = true
                        break 
                    end
                end
            end

            if policeSeen then
                lastAlert = now
                SendLog("🚨 ALERTE PNJ", ("Guetteur %s a vu la police !"):format(spotterId), 15158332)

                for i = 1, #candidates do
                    local tSrc = candidates[i]
                    local c = getPlayerCoords(tSrc)
                    
                    if c and #(npcCoords - c) <= alertRadius then
                        local entry = PlayerJobCache[tSrc]
                        -- Son différent si c'est un policier qui entend (optionnel)
                        if entry and entry.isPolice then
                            TriggerClientEvent('InteractSound_CL:PlayOnOne', tSrc, 'hara', 1.0)
                        else
                            -- Les joueurs normaux reçoivent l'alerte visuelle/sonore
                            TriggerClientEvent('gemini_guetteur:policeAlert', tSrc, 'pnj', spotterId)
                        end
                    end
                end
            end

            ::continue::
        end

        ActiveSpotters[spotterId] = nil
        TriggerClientEvent('gemini_guetteur:syncSpotters', -1, ActiveSpotters)
    end)
end
PRLF2_Done('guetteur') -- PRLF_Core2 : fichier chargé jusqu'au bout
