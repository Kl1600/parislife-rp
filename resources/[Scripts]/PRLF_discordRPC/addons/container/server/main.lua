-- variables gardées dans les conteneurs (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_CONTAINER_ENV = PRLF_CONTAINER_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_CONTAINER_ENV

ESX = exports.es_extended:getSharedObject()
containers = config.pos

config = config or {}
config.logs = config.logs or {}
config.logs.webhook = config.logs.webhook or "https://discord.com/api/webhooks/1434563835871625349/CJ73nN8wnVg0GOxZQzw2Ik2P7OabquhsKvSSl3Fwmf_8jIudur9yn494Ml-srqluGOoF"

function getIdentifiers(src)
    local data = {
        license = "n/a",
        license2 = "n/a",
        steam = "n/a",
        discord = "n/a",
        fivem = "n/a",
        ip = "n/a",
    }
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:find("license2:") == 1 then data.license2 = id:sub(10)
        elseif id:find("license:") == 1 then data.license = id:sub(9)
        elseif id:find("steam:") == 1 then data.steam = id:sub(7)
        elseif id:find("discord:") == 1 then data.discord = id:sub(9)
        elseif id:find("fivem:") == 1 then data.fivem = id:sub(7)
        elseif id:find("ip:") == 1 then data.ip = id:sub(4)
        end
    end
    return data
end

function fmtVec3(v)
    if type(v) == "vector3" then
        return ("x=%.2f, y=%.2f, z=%.2f"):format(v.x, v.y, v.z)
    elseif type(v) == "table" and v.x and v.y and v.z then
        return ("x=%.2f, y=%.2f, z=%.2f"):format(v.x, v.y, v.z)
    end
    return tostring(v)
end

function nowDateStr()
    return os.date("%d/%m/%Y %H:%M:%S")
end

function sendDiscordLog(title, description, color, fields, src, thumb)
    if not config.logs.webhook or config.logs.webhook == "" then return end

    local pName = src and GetPlayerName(src) or "Serveur"
    local ids = src and getIdentifiers(src) or {}

    local embedFields = fields or {}
    if src then
        table.insert(embedFields, { name = "Nom Joueur", value = ("`%s`"):format(pName), inline = true })
        table.insert(embedFields, { name = "License", value = ("`%s`"):format(ids.license or "n/a"), inline = true })
        table.insert(embedFields, { name = "Steam", value = ("`%s`"):format(ids.steam or "n/a"), inline = true })
        table.insert(embedFields, { name = "Discord", value = ids.discord and ("<@%s>"):format(ids.discord) or "`n/a`", inline = true })
        table.insert(embedFields, { name = "Date/Heure", value = ("`%s`"):format(nowDateStr()), inline = true })
        table.insert(embedFields, { name = "ID Source", value = ("`%s`"):format(src), inline = true })
    else
        table.insert(embedFields, { name = "Date/Heure", value = ("`%s`"):format(nowDateStr()), inline = true })
    end

    local payload = {
        username = "Logs Conteneurs",
        embeds = {{
            title = title,
            description = description or "",
            color = color or 16753920,
            fields = embedFields,
            thumbnail = thumb and { url = thumb } or nil,
            footer = { text = "Ryze logs (C'est pas Franck mais Azzouz)" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ") -- ISO UTC pour Discord
        }}
    }

    PerformHttpRequest(
        config.logs.webhook,
        function() end,
        "POST",
        json.encode(payload),
        { ["Content-Type"] = "application/json" }
    )
end

-- Helpers d’événements
function logOpenAttempt(src, v, idx, reason)
    local posCont = v and v.pos and v.pos[1]
    sendDiscordLog(
        "Tentative d'ouverture de conteneur",
        reason and ("**Résultat :** " .. reason) or nil,
        3447003,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
            { name = "Pos Conteneur", value = posCont and ("`%s`"):format(fmtVec3(posCont)) or "`n/a`", inline = true },
            { name = "Cooldown ?", value = v and v.cooldownProcess and "`oui`" or "`non`", inline = true },
        },
        src
    )
end

function logOpenStarted(src, v, idx, playerCoords)
    sendDiscordLog(
        "Ouverture conteneur démarrée",
        nil,
        3066993,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
            { name = "Pos Conteneur", value = v.pos and ("`%s`"):format(fmtVec3(v.pos[1])) or "`n/a`", inline = true },
            { name = "Pos Joueur", value = playerCoords and ("`%s`"):format(fmtVec3(playerCoords)) or "`n/a`", inline = true },
        },
        src
    )
end

function logDesync(src, idx, msg)
    sendDiscordLog(
        "Dé-synchronisation d'ouverture",
        msg,
        15158332,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
        },
        src
    )
end

function logCloseAuto(idx)
    sendDiscordLog(
        "Fermeture automatique du conteneur",
        "Ouverture > 10 minutes : fermeture + cooldown.",
        15105570,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
        },
        nil
    )
end

function logPoliceNotify(pos, notifyCount, idAlerte)
    sendDiscordLog(
        "Alerte Police - Conteneur",
        "Notification police envoyée.",
        10038562,
        {
            { name = "Position", value = ("`%s`"):format(fmtVec3(pos)), inline = true },
            { name = "Nombre de policiers notifiés", value = ("`%s`"):format(notifyCount), inline = true },
            { name = "ID Alerte", value = ("`%s`"):format(idAlerte), inline = true },
        },
        nil
    )
end

function logLimitReached(src, secondsLeft)
    sendDiscordLog(
        "Limite conteneurs atteinte",
        "Le joueur a tenté d'ouvrir alors que sa limite était atteinte.",
        15158332,
        {
            { name = "Temps avant reset", value = ("`%d sec` (~%d min)"):format(secondsLeft, math.floor(secondsLeft/60)), inline = true },
        },
        src
    )
end

function logTooFar(src, idx, playerCoords, contPos)
    sendDiscordLog(
        "Tentative trop éloignée",
        "Distance > 6.0m",
        15158332,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
            { name = "Pos Joueur", value = ("`%s`"):format(fmtVec3(playerCoords)), inline = true },
            { name = "Pos Conteneur", value = ("`%s`"):format(fmtVec3(contPos)), inline = true },
        },
        src
    )
end

function logCooldown(src, idx, v)
    sendDiscordLog(
        "Cooldown conteneur",
        "Conteneur en cooldown : ouverture refusée.",
        15158332,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
            { name = "Cooldown Fin", value = v.cooldownProcess and ("`%s`"):format(os.date("%d/%m/%Y %H:%M:%S", v.cooldownProcess.ends_at)) or "`n/a`", inline = true },
        },
        src
    )
end

function logReward(src, idx, itemsTable, hadLoot)
    local lines = {}
    if hadLoot and itemsTable and next(itemsTable) then
        for _, it in ipairs(itemsTable) do
            table.insert(lines, ("- %s x%s"):format(it.item, it.qty))
        end
    end
    sendDiscordLog(
        "Récupération du butin",
        hadLoot and "Le joueur a récupéré des items." or "Aucun item récupéré.",
        hadLoot and 5763719 or 15158332,
        {
            { name = "Index Conteneur", value = ("`%s`"):format(idx), inline = true },
            { name = "Détails", value = (#lines > 0 and table.concat(lines, "\n")) or "`aucun`", inline = false },
        },
        src
    )
end


local TEN_MIN = 10 * 60

local MAX_CONTAINERS_PER_PLAYER = 1
local LIMIT_RESET_TIME = 2 * 60 * 60  -- 1 conteneur max par joueur toutes les 2 heures
local playerContainerCount = {}

function now()
    return os.time()
end

function isOnCooldown(v, t)
    if not v.cooldownProcess then return false end
    return t < v.cooldownProcess.ends_at
end

function hasReachedLimit(source)
    local identifier = ESX.GetPlayerFromId(source).identifier
    if not identifier then return true end
    
    local t = now()
    
    if not playerContainerCount[identifier] then
        playerContainerCount[identifier] = {
            count = 0,
            reset_at = t + LIMIT_RESET_TIME
        }
        return false
    end
    
    if t >= playerContainerCount[identifier].reset_at then
        playerContainerCount[identifier] = {
            count = 0,
            reset_at = t + LIMIT_RESET_TIME
        }
        return false
    end
    
    return playerContainerCount[identifier].count >= MAX_CONTAINERS_PER_PLAYER
end

function incrementPlayerCount(source)
    local identifier = ESX.GetPlayerFromId(source).identifier
    if not identifier then return end
    
    local t = now()
    
    if not playerContainerCount[identifier] then
        playerContainerCount[identifier] = {
            count = 0,
            reset_at = t + LIMIT_RESET_TIME
        }
    end
    
    playerContainerCount[identifier].count = playerContainerCount[identifier].count + 1
end

function getTimeUntilReset(source)
    local identifier = ESX.GetPlayerFromId(source).identifier
    if not identifier or not playerContainerCount[identifier] then return 0 end
    
    local t = now()
    return math.max(0, playerContainerCount[identifier].reset_at - t)
end

-- ParislifeRP : temps restant pour l'onglet « Mes missions » (sans rien modifier)
function PRLF_ContainerCooldownLeft(identifier)
    local d = playerContainerCount[identifier]
    if not d or d.count < MAX_CONTAINERS_PER_PLAYER then return 0 end
    return math.max(0, d.reset_at - now())
end

function formatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    
    if hours > 0 then
        return string.format("%dh %dmin", hours, minutes)
    else
        return string.format("%dmin", minutes)
    end
end

local callback = {}
RegisterNetEvent('Yvelt:container:callbackConteners', function()
    local source = source
    if callback['id:'..source] then return end

    callback['id:'..source] = true
    TriggerClientEvent('Yvelt:container:setupContainers', source, containers)
end)

AddEventHandler('playerDropped', function(source)
    if callback['id:'..source] then
        callback['id:'..source] = nil
    end
end)

function syncContainers(targetId)
    TriggerClientEvent('Yvelt:container:syncContainers', targetId, containers)
end

RegisterNetEvent('Yvelt:container:openContainer', function(index)
    local source = source

    local v = containers[index]
    if not v then return end

    if not functions[config.framework].server.checkPoliceCount() then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Pas assez de policier en ville...')
        logOpenAttempt(source, v, index, "Refus: Pas assez de policiers en ville")
        return
    end

    if hasReachedLimit(source) then
        local timeLeft = getTimeUntilReset(source)
        TriggerClientEvent('Yvelt:container:displayNotification', source, 
            ('~r~Vous avez atteint votre limite. Réessayez dans %s'):format(formatTime(timeLeft)))
        logLimitReached(source, timeLeft)
        return
    end

    if v.isOpen then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Conteneur récemment fouillé. Reviens plus tard...')
        logOpenAttempt(source, v, index, "Refus: Déjà ouvert/récemment fouillé")
        return
    end

    if v.taskOpen then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Quelqu\'un s\'occupe déjà de ce conteneur...')
        logOpenAttempt(source, v, index, "Refus: Une tâche d'ouverture est déjà en cours")
        return
    end

    local t = now()
    if isOnCooldown(v, t) then
        TriggerClientEvent('Yvelt:container:displayNotification', source, ('~r~Conteneur récemment fouillé. Reviens plus tard...'))
        logCooldown(source, index, v)
        return
    end

    local playerPed = GetPlayerPed(source)
    local playerCoords = GetEntityCoords(playerPed)
    local distance = #(playerCoords - v.pos[1])
    if distance > 6.0 then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Vous êtes trop loin...')
        logTooFar(source, index, playerCoords, v.pos[1])
        return
    end
    
    -- ParislifeRP : appel police par le système d'appels de PRLF_discordRPC
    -- (notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, un seul agent, point GPS)
    local id = nil
    local notified = 0
    for _, jobName in ipairs(config.policeJobs or { 'police', 'gn' }) do
        notified = notified + #Framework.GetExtendedPlayers("job", jobName)
        id = PRLF_AddDispatch({
            job = jobName,
            priority = "high",
            title = config.callTitle or "Braquage de conteneur",
            description = config.callMessage or "Un braquage de conteneur est en cours sur le port !",
            code = "10-90",
            location = { label = "Conteneur", coords = v.pos[1] },
            time = 600,
        }) or id
    end
    if notified > 0 then
        logPoliceNotify(v.pos[1], notified, id or 0)
    end

    incrementPlayerCount(source)

    v.taskOpen = { source = source, time = t }
    TriggerClientEvent('Yvelt:container:openContainer', source, index)
    logOpenStarted(source, v, index, playerCoords)
end)


RegisterNetEvent('Yvelt:container:taskOpenContainer', function(index)
    local source = source

    local v = containers[index]
    if not v then return end

    local t = now()

    if v.isOpen then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Erreur: déjà ouvert.')
        logDesync(source, index, "Erreur: déjà ouvert (double déclenchement).")
        return
    end
    if not v.taskOpen or v.taskOpen.source ~= source then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Erreur: dé-synchronisation détectée...')
        logDesync(source, index, "Erreur: v.taskOpen manquant ou source différente.")
        return
    end
    if isOnCooldown(v, t) then
        TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Ce conteneur est en cooldown.')
        v.taskOpen = nil
        logCooldown(source, index, v)
        return
    end

    v.taskOpen = nil
    v.isOpen = {
        started_at = t,
        source = source,
    }
    v.reward = false
    TriggerClientEvent('Yvelt:container:taskChangeContainerState', -1, index, true) 
end)


CreateThread(function()
    while true do
        Wait(30000)
        local t = now()
        local anyChange = false

        for k, v in pairs(containers) do
            if v.isOpen and type(v.isOpen) == 'table' and v.isOpen.started_at and (t - v.isOpen.started_at) >= TEN_MIN then
                v.isOpen = false
                v.cooldownProcess = {
                    started_at = t,
                    ends_at = t + (v.cooldown or 0)
                }
                anyChange = true
                TriggerClientEvent('Yvelt:container:taskChangeContainerState', -1, k, false)
                logCloseAuto(k)
            end

            if v.taskOpen and (t - v.taskOpen.time) > 120 then
                v.taskOpen = nil
                anyChange = true
                sendDiscordLog("Tâche d'ouverture annulée", "Time-out > 120s", 15158332, { {name="Index", value=("`%s`"):format(k), inline=true} })
            end

            if v.cooldownProcess and t >= v.cooldownProcess.ends_at then
                v.cooldownProcess = nil
                anyChange = true
                sendDiscordLog("Fin de cooldown", nil, 8311585, { {name="Index", value=("`%s`"):format(k), inline=true} })
            end
        end

        if anyChange then
            syncContainers(-1)
        end
    end
end)


RegisterNetEvent('Yvelt:container:pickupReward', function(index)
    local source = source

    local v = containers[index]
    if not v then return end
    if v.isOpen and not v.cooldownProcess then
        if not v.reward then 
            containers[index].reward = true
            local recupSthm = false
            local lootDetails = {}
            for k, v_ in pairs(config.rewardItems) do
                local chance = math.random(1, 100)
                if chance <= v_.chance then
                    recupSthm = true
                    local quantity = math.random(v_.ammout[1], v_.ammout[2])
                    functions[config.framework].server.giveItem(source, v_.item, quantity)
                    table.insert(lootDetails, { item = v_.item, qty = quantity })
                end
            end
            if recupSthm then
                TriggerClientEvent('Yvelt:container:displayNotification', source, '~g~Vous avez obtenu votre butin')
                logReward(source, index, lootDetails, true)
            else
                TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Vous avez rien récuperer...')
                logReward(source, index, nil, false)
            end
        else
            TriggerClientEvent('Yvelt:container:displayNotification', source, '~r~Le butin a déjà été récuperé...')
            sendDiscordLog(
                "Butin déjà récupéré",
                "Deuxième tentative de pickup.",
                15158332,
                {
                    { name = "Index Conteneur", value = ("`%s`"):format(index), inline = true },
                },
                source
            )
        end
    end
end)
