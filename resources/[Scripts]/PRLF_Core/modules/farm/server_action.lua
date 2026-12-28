local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

local ESX = exports['es_extended']:getSharedObject()

TriggerEvent('esx_society:registerSociety', 'tabac', 'tabac', 'society_tabac', 'society_tabac', 'society_tabac',
    { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'fruitik', 'fruitik', 'society_fruitik', 'society_fruitik', 'society_fruitik',
    { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'metaux', 'metaux', 'society_metaux', 'society_metaux', 'society_metaux',
    { type = 'public' })

-- =========================
-- TWEAKS
-- =========================
local MAX_ACTION_DIST        = 6.0
local STOP_MSG_COOLDOWN_MS   = 1500
local MONEYBAG_COOLDOWN_MS   = 2000
local MONEYBAG_WEBHOOK_EVERY = 0 -- 0 = désactivé, sinon 1 webhook / N sacs
local SOCIETY_FLUSH_MS       = 2000

-- =========================
-- State
-- =========================
local playerCooldowns        = {} -- [src][key] = nextAllowedMs
local bagCooldowns           = {} -- [src] = nextAllowedMs
local playerBags             = {} -- [src] = count session
local stopMsgCd              = {} -- [src] = nextAllowedMs
local Limit                  = {} -- Limit[src][item] = count (session)

-- Society batching
local societyAccountCache    = {} -- [societyName] = account | false
local societyPendingAdd      = {} -- [societyName] = amount
local societyFlushScheduled  = false

-- =========================
-- Utils
-- =========================
local function getSocietyAccount(societyName, cb)
    local cached = societyAccountCache[societyName]
    if cached ~= nil then
        return cb(cached)
    end

    TriggerEvent("esx_addonaccount:getSharedAccount", societyName, function(account)
        societyAccountCache[societyName] = account or false
        cb(societyAccountCache[societyName])
    end)
end

local function flushSocieties()
    societyFlushScheduled = false

    for societyName, amount in pairs(societyPendingAdd) do
        societyPendingAdd[societyName] = nil

        getSocietyAccount(societyName, function(account)
            if account and amount and amount > 0 then
                account.addMoney(amount)
            end
        end)
    end
end

local function addSocietyMoneyBatched(societyName, amount)
    if not societyName or not amount or amount <= 0 then return end

    societyPendingAdd[societyName] = (societyPendingAdd[societyName] or 0) + amount

    if societyFlushScheduled then return end
    societyFlushScheduled = true
    SetTimeout(SOCIETY_FLUSH_MS, flushSocieties)
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    flushSocieties()
end)

local function isNearPoint(src, pointCoords, maxDist)
    if not pointCoords then return false end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end

    local p = GetEntityCoords(ped)
    local dx = p.x - pointCoords.x
    local dy = p.y - pointCoords.y
    local dz = p.z - pointCoords.z
    return (dx * dx + dy * dy + dz * dz) <= (maxDist * maxDist)
end

local function stopWithMsg(src, msg)
    local now = GetGameTimer()
    if stopMsgCd[src] and stopMsgCd[src] > now then return end
    stopMsgCd[src] = now + STOP_MSG_COOLDOWN_MS
    TriggerClientEvent('ryze_action:stop', src, msg)
end

-- =========================
-- WEBHOOK (optionnel)
-- =========================
local WebhookURL = 'metier_farm' -- ParislifeRP : salon du Discord de logs (PRLF_Logs)
local webhookQueue = {}
local webhookRunning = false

local function enqueueWebhook(url, payload)
    if not url or url == "" or url == "CHANGE_ME_REGEN_WEBHOOK" then return end
    webhookQueue[#webhookQueue + 1] = { url = url, payload = payload }

    if webhookRunning then return end
    webhookRunning = true

    CreateThread(function()
        while #webhookQueue > 0 do
            local job = table.remove(webhookQueue, 1)
            exports.PRLF_Logs:Post(job.url, function() end, 'POST', json.encode(job.payload), {
                ['Content-Type'] = 'application/json'
            })
            Wait(800)
        end
        webhookRunning = false
    end)
end

local function SendWebhook(playerName, itemName, itemCount, totalMoney)
    local embeds = {
        {
            title = "Nouvelle Vente Effectuée",
            description = string.format("**%s** a vendu **%s %s** pour un total de **%s€**.", playerName, itemCount,
                itemName, totalMoney),
            color = 15277667,
            footer = { text = "ParisLife Farm - " .. os.date("%d/%m/%Y %H:%M:%S") }
        }
    }
    enqueueWebhook(WebhookURL, { username = "ParisLife Farm", embeds = embeds })
end

local function SendMoneyBagWebhook(playerName, pointIndex, totalBags)
    local embeds = {
        {
            title = "Sac de Billets Collecté",
            description = string.format("**%s** a collecté un sac de billets au point **%d**.", playerName, pointIndex),
            color = 16776960,
            footer = { text = "ParisLife Farm - " .. os.date("%d/%m/%Y %H:%M:%S") }
        }
    }
    enqueueWebhook(WebhookURL, { username = "ParisLife Farm - Argent", embeds = embeds })
end

-- =========================
-- ox_inventory helpers (cached export)
-- =========================
local ox = exports.ox_inventory
local ox_inventory = exports.ox_inventory

local function canCarry(src, item, count)
    return ox:CanCarryItem(src, item, count)
end
local function addItem(src, item, count, metadata)
    return ox:AddItem(src, item, count, metadata)
end
local function removeItem(src, item, count)
    return ox:RemoveItem(src, item, count)
end
local function getCount(src, item)
    return ox:Search(src, 'count', item) or 0
end

-- =========================================================
-- Main farm action
-- =========================================================
RegisterNetEvent('ryze:action')
AddEventHandler('ryze:action', function(pointId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.job
    if not job or not job.name then return end

    local jobData = Config and Config.Jobs and Config.Jobs[job.name]
    if not jobData or not jobData.Position then return end

    -- ParislifeRP : prise de service obligatoire
    if IsFarmOnDuty and not IsFarmOnDuty(src, job.name) then
        stopWithMsg(src, "Vous devez ~r~prendre votre service~s~ (F6) pour travailler.")
        return
    end

    pointId = tonumber(pointId)
    if not pointId then return end

    local data = jobData.Position[pointId]
    if not data or not data.type then return end

    if data.coords and not isNearPoint(src, data.coords, MAX_ACTION_DIST) then
        stopWithMsg(src, Config.Notification and Config.Notification.too_far or "~r~Trop loin.")
        return
    end

    local now = GetGameTimer()
    local cd = tonumber(data.WaitPerItem) or 1000

    playerCooldowns[src] = playerCooldowns[src] or {}
    local key = tostring(pointId) .. ":" .. tostring(data.type)
    -- ParislifeRP : durée minimum par type (Config.General.MinTime), par joueur et tous points
    -- confondus (les points de récolte tournent, un délai par point serait contournable)
    local minTimes = (Config.General and Config.General.MinTime) or {}
    local minTime = minTimes[data.type] or (data.type == 'havrest' and Config.General and Config.General.HarvestMinTime)
    if minTime then
        cd = math.max(cd, minTime - 500) -- 0,5 s de tolérance réseau
        key = data.type .. ':any'
    end
    if playerCooldowns[src][key] and playerCooldowns[src][key] > now then return end
    playerCooldowns[src][key] = now + cd

    if data.type == 'havrest' then
        local item = data.itemName
        local count = tonumber(data.itemPerItem) or 1

        if Config.limit and Config.limit[item] then
            Limit[src] = Limit[src] or {}
            local newLimit = (Limit[src][item] or 0) + count
            if newLimit > Config.limit[item] then
                Limit[src][item] = Config.limit[item]
                stopWithMsg(src, "~r~Vous avez atteint la limite pour cet item.")
                return
            end
            Limit[src][item] = newLimit
        end

        if canCarry(src, item, count) then
            addItem(src, item, count)
        else
            stopWithMsg(src, "Inventaire plein.")
        end
    elseif data.type == 'transform' then
              local removeItemName = data.removeItem
        local giveItemName = data.giveItem
        local countRemove = tonumber(data.countRemove) or 1
        local countGive = tonumber(data.countGive) or 1

        
        if ox_inventory:CanCarryItem(src, giveItemName, countGive) then
            local success = ox_inventory:RemoveItem(src, removeItemName, countRemove)
            if success then
                ox_inventory:AddItem(src, giveItemName, countGive)
            else
                stopWithMsg(src, "Pas assez d'ingrédients.")
            end
        else
            stopWithMsg(src, "Inventaire plein (Place insuffisante pour le produit fini).")
        end
    elseif data.type == 'sell' then
        local sellItem = data.sellItem
        local countSell = tonumber(data.count) or 1
        local price = tonumber(data.price) or 0

        local success = ox_inventory:RemoveItem(src, sellItem, countSell)
        
        if success then
            -- ParislifeRP : répartition employé / société (Config.SellShare ou Share du point)
            local share = data.Share or Config.SellShare or { Employee = 50, Society = 50 }
            local total = math.max(0, price * countSell)
            -- ParislifeRP : Happy hour (config/retour.lua > HappyHour) : prix de vente multiplié
            if PRLF_Core.HappyHourMult then total = math.floor(total * PRLF_Core.HappyHourMult()) end
            local employeeMoney = math.floor(total * (tonumber(share.Employee) or 0) / 100 + 0.5)
            local societyMoney  = math.floor(total * (tonumber(share.Society) or 0) / 100 + 0.5)

            if employeeMoney > 0 then xPlayer.addAccountMoney('money', employeeMoney) end
            if employeeMoney > 0 then TriggerEvent('prlf:mission:progress', src, 'farm', employeeMoney) end -- missions de la semaine

            if addSocietyMoneyBatched and societyMoney > 0 then
                addSocietyMoneyBatched(GetFarmSociety and GetFarmSociety(job.name) or ("society_" .. job.name), societyMoney)
            end

            -- ParislifeRP : onglet Employés (ce que chaque employé rapporte à la société)
            if RecordFarmEarning then RecordFarmEarning(xPlayer, 'sales', societyMoney) end
        else
            stopWithMsg(src, "Rien à vendre.")
        end
    end
end)

-- =========================================================
-- Money bags
-- =========================================================
RegisterNetEvent('ryze_farm:collectMoneyBag')
AddEventHandler('ryze_farm:collectMoneyBag', function(pointIndex)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.job
    if not job or job.name ~= "gruppe" then
        print(("[PL-Farm] CHEAT: ID %s a essayé de récolter sans être gruppe"):format(src))
        return
    end

    -- ParislifeRP : prise de service obligatoire
    if IsFarmOnDuty and not IsFarmOnDuty(src, job.name) then return end

    local now = GetGameTimer()
    if bagCooldowns[src] and now < bagCooldowns[src] then return end
    bagCooldowns[src] = now + MONEYBAG_COOLDOWN_MS

    pointIndex = tonumber(pointIndex) or 0

    local itemName = Config and Config.MoneyBags and Config.MoneyBags.itemName
    if type(itemName) ~= "string" or itemName == "" then return end

    if canCarry(src, itemName, 1) then
        playerBags[src] = (playerBags[src] or 0) + 1
        addItem(src, itemName, 1)

        if MONEYBAG_WEBHOOK_EVERY > 0 and (playerBags[src] % MONEYBAG_WEBHOOK_EVERY) == 0 then
            SendMoneyBagWebhook(xPlayer.getName(), pointIndex, playerBags[src])
        end
    else
        PRLF_Core.NotifyPlayer(src, "~r~Votre inventaire est plein !")
    end
end)

-- =========================================================
-- Cleanup
-- =========================================================
AddEventHandler('playerDropped', function()
    local src = source
    playerCooldowns[src] = nil
    bagCooldowns[src] = nil
    playerBags[src] = nil
    Limit[src] = nil
    stopMsgCd[src] = nil
end)

-- =========================================================
-- Admin command
-- =========================================================
RegisterCommand('resetbags', function(source, args)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer or xPlayer.getGroup() ~= 'admin' then
        return PRLF_Core.NotifyPlayer(src, "~r~Permissions insuffisantes.")
    end

    if args[1] then
        local targetId = tonumber(args[1])
        if targetId then
            playerBags[targetId] = 0
            PRLF_Core.NotifyPlayer(src, "Sacs réinitialisés pour l'ID " .. targetId)
        else
            PRLF_Core.NotifyPlayer(src, "ID invalide.")
        end
    else
        playerBags = {}
        PRLF_Core.NotifyPlayer(src, "Tous les compteurs de sacs ont été reset.")
    end
end, false)
