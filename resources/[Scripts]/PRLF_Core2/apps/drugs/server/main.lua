local _ENV = PRLF2_Env('drugs') -- PRLF_Core2 : environnement isolé (PRLF_Drugs)
ESX = exports["es_extended"]:getSharedObject()

local drugs = {}
local Limit = {}

-- cooldown en ms (GetGameTimer) au lieu de bool
local cooldownUntil = {} -- [source] = nextAllowedMs

local function isOnCooldown(source)
    local t = cooldownUntil[source]
    return t and t > GetGameTimer()
end

local function setCooldown(source)
    cooldownUntil[source] = GetGameTimer() + (Config.delayBetweenActions or 500)
end

local function getDrugInfos(drugID)
    return drugs[drugID]
end

-- =========================
-- Items cache (IMPORTANT)
-- =========================
local itemsCache = {}
local itemsCacheReady = false
local itemsCacheLoading = false
local ITEMS_CACHE_REFRESH_MS = 5 * 60 * 1000 -- 5 min

local function loadItemsCache()
    if itemsCacheLoading then return end
    itemsCacheLoading = true

    local rows = MySQL.query.await('SELECT name FROM items', {}) or {}
    local tmp = {}
    for _, row in ipairs(rows) do
        if row.name then tmp[row.name] = true end
    end

    itemsCache = tmp
    itemsCacheReady = true
    itemsCacheLoading = false
end

CreateThread(function()
    loadItemsCache()
    while true do
        Wait(ITEMS_CACHE_REFRESH_MS)
        loadItemsCache()
    end
end)

-- =========================
-- Actions
-- =========================
local actions = {
    Harvest = function(source, drug, xPlayer)
        if not drug then return end

        local harvestItem = drug.rawItem
        local count = tonumber(drug.harvestCount) or 1

        if not harvestItem then return end
        if not xPlayer or not xPlayer.canCarryItem then return end

        if not xPlayer.canCarryItem(harvestItem, count) then
            TriggerClientEvent("esx:showNotification", source, "~r~Vous n'avez plus de place dans votre inventaire")
            return
        end

        Limit[harvestItem] = Limit[harvestItem] or 0
        local limitCfg = Config.limit and Config.limit[harvestItem]

        if limitCfg and Limit[harvestItem] >= limitCfg then
            TriggerClientEvent("esx:showNotification", source, "~r~Vous avez atteint la limite pour cette drogue Aujourd'hui")
            return
        end

        Limit[harvestItem] = Limit[harvestItem] + count

        xPlayer.addInventoryItem(harvestItem, count)

        if Config.messages?.harvest?.enable then
            local label = xPlayer.getInventoryItem(harvestItem).label
            TriggerClientEvent("esx:showNotification", source, (Config.messages.harvest.message):format(label))
        end
    end,

    Transform = function(source, drug, xPlayer)
        if not drug then return end

        local requiredItem = drug.rawItem
        local requiredCount = tonumber(drug.treatmentCount) or 1
        local rewardItem = drug.treatedItem
        local rewardCount = tonumber(drug.treatmentReward) or 1

        if not requiredItem or not rewardItem then return end

        local actualCount = xPlayer.getInventoryItem(requiredItem).count
        if actualCount < requiredCount then
            TriggerClientEvent("esx:showNotification", source,
                (Config.messages.transform.onNoEnough):format(
                    xPlayer.getInventoryItem(requiredItem).label,
                    requiredCount - actualCount,
                    xPlayer.getInventoryItem(requiredItem).label
                )
            )
            return
        end

        if not xPlayer.canSwapItem(requiredItem, requiredCount, rewardItem, rewardCount) then
            TriggerClientEvent("esx:showNotification", source, "~r~Vous avez atteint votre inventaire")
            return
        end

        xPlayer.removeInventoryItem(requiredItem, requiredCount)
        xPlayer.addInventoryItem(rewardItem, rewardCount)

        TriggerClientEvent("esx:showNotification", source,
            (Config.messages.transform.onDone):format(
                requiredCount,
                xPlayer.getInventoryItem(requiredItem).label,
                rewardCount,
                xPlayer.getInventoryItem(rewardItem).label
            )
        )
    end,

    Sell = function(source, drug, xPlayer)
        if not drug then return end

        local requiredCount = tonumber(drug.sellCount) or 1
        local requiredItem = drug.treatedItem
        local reward = tonumber(drug.sellRewardPerCount) or 0

        if not requiredItem then return end

        local actualCount = xPlayer.getInventoryItem(requiredItem).count
        if actualCount < requiredCount then
            TriggerClientEvent("esx:showNotification", source,
                (Config.messages.sell.onNoEnough):format(
                    xPlayer.getInventoryItem(requiredItem).label,
                    requiredCount - actualCount,
                    xPlayer.getInventoryItem(requiredItem).label
                )
            )
            return
        end

        xPlayer.removeInventoryItem(requiredItem, requiredCount)

        if Config.rewardType == 1 then
            xPlayer.addAccountMoney("black_money", reward)
        else
            xPlayer.addMoney(reward)
        end

        TriggerClientEvent("esx:showNotification", source,
            (Config.messages.sell.onDone):format(requiredCount, xPlayer.getInventoryItem(requiredItem).label, reward)
        )
    end
}

local actionCoordsMap = {
    ["Harvest"] = "harvest",
    ["Transform"] = "treatement",
    ["Sell"] = "vendor"
}

for actionName, execute in pairs(actions) do
    RegisterNetEvent("drugsbuilder_on" .. actionName)
    AddEventHandler("drugsbuilder_on" .. actionName, function(drugID)
        local src = source
        if isOnCooldown(src) then return end

        local drug = getDrugInfos(drugID)
        if not drug then return end

        local coordField = actionCoordsMap[actionName]
        if coordField and drug[coordField] then
            local targetPos = drug[coordField]
            local playerPed = GetPlayerPed(src)
            local playerCoords = GetEntityCoords(playerPed)
            local distance = #(playerCoords - vector3(targetPos.x, targetPos.y, targetPos.z))

            if distance > 15.0 then
                print(("^1[DrugsBuilder] [Sécurité] Tentative d'exploitation par %s (%s). Action: %s, Distance: %.2f^7"):format(GetPlayerName(src), GetPlayerIdentifiers(src)[1], actionName, distance))
                TriggerClientEvent("esx:showNotification", src, "~r~Erreur de synchronisation (Position invalide)")
                return
            end
        end

        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end

        execute(src, drug, xPlayer)
        setCooldown(src)
    end)
end

AddEventHandler('playerDropped', function()
    local src = source
    cooldownUntil[src] = nil
end)

local function updateDrugs()
    local rows = MySQL.query.await('SELECT id, drugsInfos FROM drugs', {}) or {}

    local tmp = {}
    for _, row in ipairs(rows) do
        local id = row.id
        if id and row.drugsInfos then
            local ok, decoded = pcall(json.decode, row.drugsInfos)
            if ok and type(decoded) == 'table' then
                tmp[id] = decoded
            end
        end
    end

    drugs = tmp
    TriggerClientEvent("drugsbuilder_updateDrugs", -1, drugs)
end

CreateThread(function()
    updateDrugs()
end)

-- License util (identique)
local function getLicense(source)
    for _, v in pairs(GetPlayerIdentifiers(source)) do
        if string.sub(v, 1, string.len("license:")) == "license:" then
            return v
        end
    end
    return ""
end

-- =========================
-- Admin menu / CRUD
-- =========================
RegisterCommand("drugsbuilder", function(source)
    if source == 0 then return end
    local license = getLicense(source)
    if not Config.allowedLicense[license] then
        return
    end
    TriggerClientEvent("drugsbuilder_openMenu", source, drugs)
end, false)

RegisterNetEvent("drugsbuilder_deletedrug")
AddEventHandler("drugsbuilder_deletedrug", function(drugID)
    local src = source
    local license = getLicense(src)
    if not Config.allowedLicense[license] then
        print(("^1[DrugsBuilder]^7 Delete attempt without permission: %s / %s"):format(GetPlayerName(src) or "?", license))
        return
    end

    if not drugs[drugID] then
        TriggerClientEvent("esx:showNotification", src, "~r~Cette drogue n'existe plus")
        return
    end

    MySQL.update.await("DELETE FROM drugs WHERE id = ?", { drugID })
    updateDrugs()
    TriggerClientEvent("esx:showNotification", src, "~g~Drogue supprimée avec succès")
end)

RegisterNetEvent("drugsbuilder_create")
AddEventHandler("drugsbuilder_create", function(builderInfos)
    local src = source
    local license = getLicense(src)
    if not Config.allowedLicense[license] then
        print(("^1[DrugsBuilder]^7 Create attempt without permission: %s / %s"):format(GetPlayerName(src) or "?", license))
        return
    end

    if type(builderInfos) ~= 'table' then return end
    if not builderInfos.rawItem or not builderInfos.treatedItem or not builderInfos.name then
        TriggerClientEvent("esx:showNotification", src, "~r~Données invalides")
        return
    end

    -- assure items cache prêt (sinon charge)
    if not itemsCacheReady then loadItemsCache() end

    if not itemsCache[builderInfos.rawItem] or not itemsCache[builderInfos.treatedItem] then
        TriggerClientEvent("esx:showNotification", src, "~r~Un des items du drugsbuilder est invalide, création abandonnée")
        return
    end

    MySQL.insert.await(
        "INSERT INTO drugs (createdBy, createdAt, label, drugsInfos) VALUES (?, ?, ?, ?)",
        { "none", "none", builderInfos.name, json.encode(builderInfos) }
    )

    updateDrugs()
    TriggerClientEvent("esx:showNotification", src, "~g~Drogue ajoutée avec succès")
end)

RegisterNetEvent("drugsbuilder_requestDrugs")
AddEventHandler("drugsbuilder_requestDrugs", function()
    local src = source
    TriggerClientEvent("drugsbuilder_updateDrugs", src, drugs)
end)

PRLF2_Done('drugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
