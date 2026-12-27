local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)
-- =========================================================
-- Ryze Drugs (server) - version optimisée / corrigée
--  ✅ Pas de GetExtendedPlayers() global pour les alertes
--  ✅ Plus de lecture JSON à chaque create/update (cache mémoire)
--  ✅ Précompilation des zones (coords vector3 + priceTable)
--  ✅ Cache des labels items
--  ✅ Moins d'appels GetPlayerPed/GetEntityCoords
-- =========================================================

local lastPoliceAlert = 0
local POLICE_ALERT_COOLDOWN = 60 * 1000 -- 1 minute

local cachedCopsCount = 0
local lastCopsUpdate = 0

-- Optimisation (profiler) : le métier de chaque joueur est gardé en mémoire (événements ESX)
-- au lieu de copier les fiches de tous les policiers avec ESX.GetExtendedPlayers("job", ...).
local COP_JOBS = { police = true, gn = true }
local jobOf = {}
local function keepJob(src, job)
    src = tonumber(src); if not src then return end
    jobOf[src] = type(job) == 'table' and job.name or nil
end
AddEventHandler('esx:playerLoaded', function(src, xPlayer) if type(xPlayer) == 'table' then keepJob(src, xPlayer.job) end end)
AddEventHandler('esx:setJob', function(src, job) keepJob(src, job) end)
AddEventHandler('esx:playerLogout', function(src) keepJob(src, nil) end)
AddEventHandler('playerDropped', function() jobOf[source] = nil end)

local function updateCopsCache()
    local policeCount = 0
    for _, name in pairs(jobOf) do
        if COP_JOBS[name] then policeCount = policeCount + 1 end
    end
    cachedCopsCount = policeCount
    lastCopsUpdate = GetGameTimer()
end

-- démarrage / restart : 1 joueur par frame, puis 1er calcul
CreateThread(function()
    Wait(3000)
    for _, pid in ipairs(GetPlayers()) do
        local id = tonumber(pid)
        local xPlayer = ESX.GetPlayerFromId(id)
        if xPlayer then keepJob(id, xPlayer.job) end
        Wait(0)
    end
    updateCopsCache()
end)

CreateThread(function()
    while true do
        Wait(15000) -- recalcul (gratuit maintenant : lecture en mémoire)
        updateCopsCache()
    end
end)

-- =========================================================
-- Webhook queue (anti spam / rate limit)
-- =========================================================
local webhookQueue = {}
local webhookRunning = false

local function enqueueWebhook(url, payload)
    webhookQueue[#webhookQueue + 1] = { url = url, payload = payload }
    if webhookRunning then return end

    webhookRunning = true
    CreateThread(function()
        while #webhookQueue > 0 do
            local job = table.remove(webhookQueue, 1)
            PerformHttpRequest(job.url, function() end, 'POST', json.encode(job.payload), {
                ['Content-Type'] = 'application/json'
            })
            Wait(700) -- ~1.4 req/sec
        end
        webhookRunning = false
    end)
end

-- =========================================================
-- rDrugs core
-- =========================================================
rDrugs = rDrugs or {}
rDrugs.Zone = rDrugs.Zone or {}

rDrugs.Branding = {
    Title  = "Info | Parislife",
    Avatar = nil,
    Logo   = nil,
}

rDrugs.GlobalNotes = {}

-- Cache labels items
local itemLabelCache = {}
local function getItemLabelCached(name)
    local v = itemLabelCache[name]
    if v then return v end
    v = ESX.GetItemLabel(name) or name
    itemLabelCache[name] = v
    return v
end

-- Pré-compile une zone pour éviter recalculs pendant SellItem
local function compileZone(zone)
    if not zone then return end

    -- coords vector3
    if zone.coords and zone.coords.x and zone.coords.y and zone.coords.z then
        zone._coordsVec = vector3(zone.coords.x + 0.0, zone.coords.y + 0.0, zone.coords.z + 0.0)
    else
        zone._coordsVec = nil
    end

    -- price table
    local pt = {}
    if zone.itemSells then
        for i = 1, #zone.itemSells do
            local it = zone.itemSells[i]
            local minP = it.minPrice or it.price or 0
            local maxP = it.maxPrice or it.price or 0
            pt[it.item] = { min = minP, max = maxP }
        end
    end
    zone._priceTable = pt
end

local function compileAllZones()
    for _, z in pairs(rDrugs.Zone) do
        compileZone(z)
    end
end

function rDrugs:Save()
    local data = json.encode(rDrugs.Zone, { indent = true })
    local path = GetResourcePath(GetCurrentResourceName()) .. "/data/drugs.json"
    local file = io.open(path, "w")
    if file then
        file:write(data)
        file:close()
    else
        print("[rDrugs] Failed to open file for writing: " .. tostring(path))
    end
end

function rDrugs:getZones()
    local path = GetResourcePath(GetCurrentResourceName()) .. "/data/drugs.json"
    local file = io.open(path, "r")
    if file then
        local data = file:read("*a")
        file:close()
        return data
    end
    return "{}"
end

function rDrugs:getFreshZones()
    local data = self:getZones()
    return json.decode(data) or {}
end

Citizen.CreateThread(function()
    rDrugs.Zone = rDrugs:getFreshZones()
    compileAllZones()
    print("[rDrugs] Zones loaded from JSON.")
end)

-- =========================================================
-- Webhooks Discord
-- =========================================================
function rDrugs:SendWebhookDiscord(webhookType, data)
    local webhooks = {
        creation    = "https://discord.com/api/webhooks/1270383077142827135/mH5upbK1aEAQ4FKM2kkaJd1fjq-VyecuGCZlnngwdC_CFv8wqOW-dZCNVTFWtuZD7hCd",
        update      = "https://discord.com/api/webhooks/1270383077142827135/mH5upbK1aEAQ4FKM2kkaJd1fjq-VyecuGCZlnngwdC_CFv8wqOW-dZCNVTFWtuZD7hCd",
        transaction = "https://discord.com/api/webhooks/1270383077142827135/mH5upbK1aEAQ4FKM2kkaJd1fjq-VyecuGCZlnngwdC_CFv8wqOW-dZCNVTFWtuZD7hCd",
        police      = "https://discord.com/api/webhooks/1270383077142827135/mH5upbK1aEAQ4FKM2kkaJd1fjq-VyecuGCZlnngwdC_CFv8wqOW-dZCNVTFWtuZD7hCd",
        system      = "https://discord.com/api/webhooks/1270383077142827135/mH5upbK1aEAQ4FKM2kkaJd1fjq-VyecuGCZlnngwdC_CFv8wqOW-dZCNVTFWtuZD7hCd",
    }

    local webhook = webhooks[webhookType] or webhooks.system
    local timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")

    local colors = {
        creation    = 5763719,
        update      = 16776960,
        transaction = 5814783,
        police      = 16711680,
        system      = 10181046,
    }
    local color = colors[webhookType] or colors.system

    local embedData = {
        title = data.title or "Ryze Drugs - Rapport d'activité",
        color = color,
        timestamp = timestamp,
        footer = { text = "RyzeLife Drugs System v1.0" }
    }

    if webhookType == "creation" then
        local xPlayer = ESX.GetPlayerFromId(data.playerId)
        local playerName = xPlayer and xPlayer.getName() or "Inconnu"
        local playerIdentifier = (xPlayer and (xPlayer.getIdentifier and xPlayer:getIdentifier())) or
            (xPlayer and xPlayer.identifier) or "Inconnu"

        embedData.author = { name = playerName }
        embedData.description = "**Une nouvelle zone de drogue a été créée**"
        embedData.fields = {
            { name = "Zone",        value = data.zoneName,                      inline = true },
            { name = "Créateur",    value = playerName,                         inline = true },
            { name = "ID",          value = data.playerId,                      inline = true },
            { name = "Identifiant", value = "```" .. playerIdentifier .. "```", inline = false },
            { name = "Date",        value = os.date("%d/%m/%Y %H:%M:%S"),       inline = true }
        }
        if data.coords then
            embedData.fields[#embedData.fields + 1] = {
                name = "Coordonnées",
                value = string.format("```X: %.2f | Y: %.2f | Z: %.2f```", data.coords.x, data.coords.y, data.coords.z),
                inline = false
            }
        end
        embedData.fields[#embedData.fields + 1] = {
            name = "Configuration",
            value = string.format("Taux de fuite: %d%% | Taux de vente: %d%% | Taux d'alerte: %d%%",
                data.Fuir or 0, data.Sell or 0, data.Cops or 0),
            inline = false
        }

    elseif webhookType == "update" then
        local xPlayer = ESX.GetPlayerFromId(data.playerId)
        local playerName = xPlayer and xPlayer.getName() or "Inconnu"
        embedData.author = { name = playerName }
        embedData.description = "**Modification d'une zone de drogue**"
        embedData.fields = {
            { name = "Ancienne Zone", value = data.oldZoneName,             inline = true },
            { name = "Nouvelle Zone", value = data.newZoneName,             inline = true },
            { name = "Modifié par",   value = playerName,                   inline = true },
            { name = "ID",            value = data.playerId,                inline = true },
            { name = "Date",          value = os.date("%d/%m/%Y %H:%M:%S"), inline = true }
        }
        if data.changes then
            embedData.fields[#embedData.fields + 1] = { name = "Changements", value = data.changes, inline = false }
        end

    elseif webhookType == "transaction" then
        local xPlayer = ESX.GetPlayerFromId(data.playerId)
        local playerName = xPlayer and xPlayer.getName() or "Inconnu"
        local playerIdentifier = (xPlayer and (xPlayer.getIdentifier and xPlayer:getIdentifier())) or
            (xPlayer and xPlayer.identifier) or "Inconnu"

        embedData.author = { name = playerName }
        local itemsDescription, totalPrice = "", 0
        for item, info in pairs(data.items or {}) do
            local formattedPrice = ESX.Math.GroupDigits(info.price or 0)
            itemsDescription = itemsDescription ..
                string.format("• %s: %d × %s$ = %s$\n",
                    info.label or item,
                    info.quantity or 0,
                    ESX.Math.GroupDigits(info.unitPrice or 0),
                    formattedPrice)
            totalPrice = totalPrice + (info.price or 0)
        end
        if itemsDescription == "" then itemsDescription = "Aucun item vendu" end

        embedData.description = "**Transaction de vente de drogue**"
        embedData.fields = {
            { name = "Vendeur", value = playerName, inline = true },
            { name = "ID", value = data.playerId, inline = true },
            { name = "License", value = playerIdentifier, inline = true },
            { name = "Zone", value = data.zoneName, inline = true },
            { name = "Montant total", value = ESX.Math.GroupDigits(totalPrice) .. "€", inline = true },
            { name = "Items vendus", value = "```" .. itemsDescription .. "```", inline = false },
            { name = "Position", value = string.format("```X: %.2f | Y: %.2f | Z: %.2f```", data.position.x, data.position.y, data.position.z), inline = false },
            { name = "Date", value = os.date("%d/%m/%Y %H:%M:%S"), inline = true }
        }

    elseif webhookType == "police" then
        embedData.author = { name = "Système d'alerte" }
        embedData.description = "**🚨 ALERTE: Vente de drogue signalée 🚨**"
        embedData.fields = {
            { name = "Suspect",              value = data.suspectName or "Inconnu", inline = true },
            { name = "ID",                   value = data.suspectId or "Inconnu", inline = true },
            { name = "Zone",                 value = data.zoneName or "Zone inconnue", inline = true },
            { name = "Position",             value = string.format("```X: %.2f | Y: %.2f | Z: %.2f```", data.position.x, data.position.y, data.position.z), inline = false },
            { name = "Heure du signalement", value = os.date("%H:%M:%S"), inline = true },
            { name = "Date",                 value = os.date("%d/%m/%Y"), inline = true }
        }

    elseif webhookType == "system" then
        embedData.description = data.message or "Message système"
        embedData.fields = data.fields or {}
    end

    local payload = {
        username = data.username or "RyzeLife Drugs System",
        embeds = { embedData }
    }

    enqueueWebhook(webhook, payload)
end

-- =========================================================
-- Create / Update zones (cache mémoire + compile)
-- =========================================================
RegisterServerEvent("rDrugs:createZone")
AddEventHandler("rDrugs:createZone", function(data)
    local src = source
    if not data or not data.name then
        print("[rDrugs] Tentative de création zone invalide par " .. tostring(src))
        return
    end

    rDrugs.Zone = rDrugs.Zone or {}
    if rDrugs.Zone[data.name] then
        print("[rDrugs] Zone " .. data.name .. " existe déjà, création annulée.")
        return
    end

    rDrugs.Zone[data.name] = data
    compileZone(rDrugs.Zone[data.name])
    rDrugs:Save()

    rDrugs:SendWebhookDiscord("creation", {
        playerId = src,
        zoneName = data.name,
        coords = data.coords,
        Fuir = data.Fuir,
        Sell = data.Sell,
        Cops = data.Cops,
        title = "Création de zone de drogue"
    })
end)

RegisterServerEvent("rDrugs:updateZone")
AddEventHandler("rDrugs:updateZone", function(oldZoneName, newData)
    local src = source
    if not oldZoneName or not newData or not newData.name then
        print("[rDrugs] updateZone: Données invalides")
        return
    end

    local changes = "Changements: "
    if oldZoneName ~= newData.name then
        changes = changes .. "\n• Nom: " .. oldZoneName .. " → " .. newData.name
    end

    if rDrugs.Zone[oldZoneName] then
        local oldZone = rDrugs.Zone[oldZoneName]
        if oldZone.Fuir ~= newData.Fuir then
            changes = changes .. "\n• Taux de fuite: " .. (oldZone.Fuir or 0) .. "% → " .. (newData.Fuir or 0) .. "%"
        end
        if oldZone.Sell ~= newData.Sell then
            changes = changes .. "\n• Taux de vente: " .. (oldZone.Sell or 0) .. "% → " .. (newData.Sell or 0) .. "%"
        end
        if oldZone.Cops ~= newData.Cops then
            changes = changes .. "\n• Taux d'alerte: " .. (oldZone.Cops or 0) .. "% → " .. (newData.Cops or 0) .. "%"
        end
        if oldZone.radius ~= newData.radius then
            changes = changes .. "\n• Rayon: " .. (oldZone.radius or 100) .. "m → " .. (newData.radius or 100) .. "m"
        end
    end

    -- update en mémoire
    rDrugs.Zone[newData.name] = newData
    if oldZoneName ~= newData.name then
        rDrugs.Zone[oldZoneName] = nil
    end

    compileZone(rDrugs.Zone[newData.name])
    rDrugs:Save()

    rDrugs:SendWebhookDiscord("update", {
        playerId = src,
        oldZoneName = oldZoneName,
        newZoneName = newData.name,
        changes = changes,
        title = "Modification de zone de drogue"
    })
end)

-- =========================================================
-- Admin check callback
-- =========================================================
ESX.RegisterServerCallback('rDrugs:checkLicense', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end

    local group = xPlayer.getGroup and xPlayer.getGroup() or "user"
    local isAdmin = (group == 'admin' or group == 'superadmin')
    cb(isAdmin, rDrugs.Zone)
end)

-- =========================================================
-- Sell callback (opti)
-- =========================================================
ESX.RegisterServerCallback('rDrugs:SellItem', function(source, cb, data, requestClient)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not data or not data.sellZone then
        cb(false)
        return
    end

    local zoneData = rDrugs.Zone[data.sellZone]
    if not zoneData or not zoneData._coordsVec or not zoneData._priceTable then
        cb(false)
        return
    end

    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then
        cb(false)
        return
    end

    local p_coords = GetEntityCoords(ped)
    local distance = #(zoneData._coordsVec - p_coords)
    if distance > (zoneData.radius or 100.0) + 5.0 then
        print(("[rDrugs] Erreur distance: %s > %s"):format(distance, (zoneData.radius or 100.0) + 5.0))
        cb(false)
        return
    end

    -- Check inventaire avant de retirer
    for item, quantity in pairs(requestClient or {}) do
        local itemCount = exports.ox_inventory:GetItemCount(source, item) or 0
        if itemCount < quantity then
            cb(false)
            return
        end
    end

    local totalPrice = 0
    local itemsInfo = {}
    local mainItem = nil

    for item, quantity in pairs(requestClient or {}) do
        local priceData = zoneData._priceTable[item]
        if not priceData then
            cb(false)
            return
        end

        local unitPrice = priceData.min
        if priceData.max and priceData.max > priceData.min then
            unitPrice = math.random(priceData.min, priceData.max)
        end

        local itemPrice = unitPrice * quantity
        totalPrice = totalPrice + itemPrice
        if not mainItem then mainItem = item end

        itemsInfo[item] = {
            label = getItemLabelCached(item),
            quantity = quantity,
            unitPrice = unitPrice,
            price = itemPrice
        }

        exports.ox_inventory:RemoveItem(source, item, quantity)
    end

    -- Paiement
    if xPlayer.addAccountMoney then
        xPlayer.addAccountMoney("black_money", totalPrice)
    else
        xPlayer.addMoney(totalPrice)
    end

    -- Webhook (utilise p_coords déjà calculé)
    rDrugs:SendWebhookDiscord("transaction", {
        playerId = source,
        zoneName = data.sellZone,
        items = itemsInfo,
        mainItem = mainItem,
        position = p_coords,
        title = "Transaction de vente"
    })

    -- Points job2 (si existant)
    if xPlayer.job2 and xPlayer.job2.name ~= "unemployed2" then
        exports.resource:AddPoints(
            xPlayer.job2.name,
            "drug",
            "vente_drogue",
            "Vente de drogue"
        )
    end

    cb(true)
end)

-- =========================================================
-- Cops count callback (utilise cache)
-- =========================================================
ESX.RegisterServerCallback('rDrugs:CheckCops', function(source, cb)
    local now = GetGameTimer()
    if (now - lastCopsUpdate) > 20000 then -- 20s
        updateCopsCache()
    end
    cb(cachedCopsCount)
end)

-- =========================================================
-- Police alerts (opti: pas de boucle tous joueurs)
-- =========================================================
Alerte = Alerte or {}

local function getPolicePlayers()
    local res = {}
    for _, jobName in ipairs({ "police", "gn", "municipale" }) do
        local list = ESX.GetExtendedPlayers("job", jobName)
        for i = 1, #list do
            res[#res + 1] = list[i]
        end
    end
    return res
end

RegisterNetEvent("rDrugs:AlertPolice", function(zoneName, coords)
    local now = GetGameTimer()

    -- ⏱️ Cooldown global (1 alerte / minute)
    if (now - lastPoliceAlert) < POLICE_ALERT_COOLDOWN then return end
    lastPoliceAlert = now

    if type(zoneName) ~= "string" then
        print("[rDrugs] Zone invalide pour alerte police.")
        return
    end

    local zone = rDrugs.Zone and rDrugs.Zone[zoneName]
    if not zone then
        print("[rDrugs] Zone de vente non trouvée pour alerte:", zoneName)
        return
    end

    -- sécuriser coords
    local c = coords
    if type(c) == "vector3" then
        c = { x = c.x, y = c.y, z = c.z }
    elseif type(c) == "table" then
        c = { x = c.x or c[1], y = c.y or c[2], z = c.z or c[3] }
    end
    if not c or not c.x or not c.y or not c.z then
        print("[rDrugs] Coordonnées invalides pour alerte police.")
        return
    end

    for _, jobName in ipairs({"police", "gn"}) do
        exports["lb-tablet"]:AddDispatch({
            job = jobName,
            priority = "medium",
            title = "Vente de stupéfiants",
            description = "Une personne suspecte effectue des échanges sur la zone.",
            code = "10-71",
            location = {
                label = "Zone de vente suspecte",
                coords = vector3(c.x, c.y, c.z)
            },
            time = 600
        })
    end
end)

-- =========================================================
-- Take alert
-- =========================================================
RegisterServerEvent("rDrugs:TakeAlert")
AddEventHandler("rDrugs:TakeAlert", function(id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local jobName = xPlayer.getJob().name
    if jobName ~= "police" and jobName ~= "gn" then
        print("[rDrugs] Tentative prise d'alerte par non policier: " .. tostring(src))
        return
    end

    if not Alerte[id] then return end

    if Alerte[id].job_taking ~= nil then
        TriggerClientEvent("esx:showNotification", src,
            "Alerte déjà prise par la " .. Alerte[id].job_taking .. " - " .. (Alerte[id].name_taking or "Inconnu"))
        return
    end

    Alerte[id].job_taking = xPlayer.getJob().label
    Alerte[id].name_taking = xPlayer.getName()

    TriggerClientEvent("rDrugs:TakeAlert", src, Alerte[id])
end)

PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
