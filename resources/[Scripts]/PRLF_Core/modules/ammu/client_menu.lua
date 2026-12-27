local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ammu") then return end

-- =====================================================================
--  ARMURERIE : menu NUI en verre fumé (remplace l'ancien menu RageUI)
--  L'interface est dans html/ (index.html, style.css, script.js : partie « ammu »)
-- =====================================================================

ESX = exports["es_extended"]:getSharedObject()

Menu = {
    SelectCategory = "",
    WeaponLimit = {},
    Jour = {},
}

local CATEGORY_ORDER = { "NoLethal", "NoLethalVIP", "AccsVIP", "AccsVIP2", "AccsVIP3", "RyzeTest", "Divers", "AccsVIP4", "AccsVIP5" }
local PERMS_CATEGORY = { "AccsVIP4", "AccsVIP5" } -- les armes permanentes à déposer s'affichent ici

-- Noms affichés des grades VIP (RSA)
local VIP_LABELS = { gold = "GOLD", diamond = "DIAMOND", secret = "SECRET", secrett = "SECRET+" }

local openAt = nil -- coordonnées du point d'armurerie quand le menu est ouvert

function SexyTime(seconds)
    local days = seconds / 86400
    local hours = (days - math.floor(days)) * 24
    local minutes = (hours - math.floor(hours)) * 60
    return ('%s j %s h %s min'):format(math.floor(days), math.floor(hours), math.floor(minutes))
end

local function Notif(msg)
    PRLF_Core.Notify(msg)
end

local function GetVip()
    local ok, vip = pcall(function() return exports.ryze_vip:GetVIP() end)
    return ok and vip or nil
end

local function HasVip(list, vip)
    if not list then return true end
    for _, v in ipairs(list) do
        if v == vip then return true end
    end
    return false
end

-- ---------------------------------------------------------------------
--  Photos : même source que l'inventaire ox_inventory
--  (convar inventory:imagepath + image propre à l'item si elle existe)
-- ---------------------------------------------------------------------
local oxItems = nil

local function ItemImageUrl(w)
    if w.Image and w.Image ~= "" then
        if w.Image:find("://") then return w.Image end
    end

    local base = GetConvar('inventory:imagepath', 'nui://ox_inventory/web/images')
    local file = w.Image

    if not file then
        if not oxItems then
            local ok, items = pcall(function() return exports.ox_inventory:Items() end)
            oxItems = ok and items or {}
        end
        local name = tostring(w.Name or "")
        local item = oxItems[name] or oxItems[name:lower()] or oxItems[name:upper()]
        if item then
            local img = item.client and item.client.image
            file = img or ((item.name or name) .. ".png")
        end
    end

    if not file then return nil end
    if file:find("://") then return file end
    if not file:find("%.%a+$") then file = file .. ".png" end
    return base .. "/" .. file
end

-- Attend la réponse d'un callback serveur (max 3 s)
local function Await(name)
    local p, done = promise.new(), false
    ESX.TriggerServerCallback(name, function(data)
        if not done then done = true; p:resolve(data) end
    end)
    SetTimeout(3000, function()
        if not done then done = true; p:resolve(nil) end
    end)
    return Citizen.Await(p)
end

-- ---------------------------------------------------------------------
--  Construction des données envoyées à l'interface
-- ---------------------------------------------------------------------
local function BuildPayload()
    local vip = GetVip()
    local categories, items = {}, {}

    for _, key in ipairs(CATEGORY_ORDER) do
        local c = Config.Type[key]
        if type(c) == "table" then
            local vipNames = {}
            for _, v in ipairs(c.VIP or {}) do
                vipNames[#vipNames + 1] = VIP_LABELS[v] or v:upper()
            end
            categories[#categories + 1] = {
                key = key,
                label = c.label,
                description = c.description or "",
                locked = not HasVip(c.VIP, vip),
                vip = c.VIP ~= nil,
                vipNames = vipNames,
            }
        end
    end

    for index, w in pairs(Config.Weapon) do
        local item = {
            index = index,
            category = w.type,
            label = w.Label,
            name = w.Name,
            image = w.Image, -- optionnel : photo personnalisée (URL ou fichier)
            imageUrl = ItemImageUrl(w),
            price = w.Price,
            locked = not HasVip(w.VIP, vip),
            perm = (w.Limit and w.Limit.perms) and true or false,
        }

        -- Grades VIP propres à l'article (ex : SECRET+ uniquement)
        if w.VIP then
            item.vipNames = {}
            for _, v in ipairs(w.VIP) do
                item.vipNames[#item.vipNames + 1] = VIP_LABELS[v] or v:upper()
            end
        end

        if w.Journalier then
            item.daily = w.Journalier
            item.dailyUsed = (Menu.Jour and Menu.Jour[w.Name]) or 0
        end

        if w.Limit and w.Limit.count then
            local have = (Menu.WeaponLimit and Menu.WeaponLimit[w.Name]) or {}
            item.limit = w.Limit.count
            item.used = #have
            if w.Limit.count < 10 then
                item.slots = {}
                for i = 1, w.Limit.count do
                    item.slots[i] = have[i] and SexyTime(have[i].expiration) or false
                end
            end
        end

        items[#items + 1] = item
    end

    table.sort(items, function(a, b) return a.index < b.index end)

    -- Armes permanentes présentes dans l'inventaire (pour les déposer)
    local perms = {}
    local ok, inv = pcall(function() return exports.ox_inventory:GetPlayerItems() end)
    if ok and inv then
        for _, v in pairs(inv) do
            if v.metadata and v.metadata.perms then
                perms[#perms + 1] = { slot = v.slot, label = v.label }
            end
        end
    end

    return {
        title = _U("NameMenu1"),
        subtitle = _U("DescMenu"),
        categories = categories,
        items = items,
        perms = perms,
        permsCategory = PERMS_CATEGORY,
        myVip = vip and (VIP_LABELS[vip] or tostring(vip):upper()) or nil,
        shop = PRLF_Core.IsEnabled("boutique"),
    }
end

local function SendData(action)
    local data = BuildPayload()
    data.action = action
    SendNUIMessage(data)
end

-- ---------------------------------------------------------------------
--  Ouverture / fermeture
-- ---------------------------------------------------------------------
function IsAmmuMenuOpen()
    return openAt ~= nil
end

local function CloseMenu(fromNui)
    if not openAt then return end
    openAt = nil
    SetNuiFocus(false, false)
    if not fromNui then SendNUIMessage({ action = "ammuClose" }) end
end

function LoadMenuAmmu(coords)
    if openAt then return end
    openAt = coords

    Menu.WeaponLimit = Await("ryze:getVIPWeapon") or {}
    Menu.Jour = Await("ryze:getJournalier") or {}
    if not openAt then return end

    SendData("ammuOpen")
    SetNuiFocus(true, true)

    -- Fermeture si le joueur s'éloigne ou meurt
    CreateThread(function()
        while openAt do
            local ped = PlayerPedId()
            if IsEntityDead(ped) or #(openAt - GetEntityCoords(ped)) >= 5.0 then
                Notif("Vous êtes parti trop loin !")
                CloseMenu(false)
                break
            end
            Wait(500)
        end
    end)
end

-- Notifications envoyées par le serveur de l'armurerie -> dNotif
RegisterNetEvent("prlf_core:ammu:notify", function(msg)
    Notif(msg)
end)

-- Rafraîchissement après un achat (événements envoyés par le serveur)
RegisterNetEvent("ryze:refreshWeaponData")
AddEventHandler("ryze:refreshWeaponData", function()
    ESX.TriggerServerCallback('ryze:getVIPWeapon', function(data)
        Menu.WeaponLimit = data
        if openAt then SendData("ammuUpdate") end
    end)
end)

RegisterNetEvent("ryze:refreshJour")
AddEventHandler("ryze:refreshJour", function()
    ESX.TriggerServerCallback('ryze:getJournalier', function(data)
        Menu.Jour = data
        if openAt then SendData("ammuUpdate") end
    end)
end)

-- ---------------------------------------------------------------------
--  Actions de l'interface
-- ---------------------------------------------------------------------
RegisterNUICallback("ammu_close", function(_, cb)
    CloseMenu(true)
    cb("ok")
end)

RegisterNUICallback("ammu_buy", function(data, cb)
    cb("ok")
    if not openAt then return end

    local index = tonumber(data and data.index)
    local w = index and Config.Weapon[index]
    if not w then return end

    if w.Limit and w.Limit.perms then
        TriggerServerEvent("ryze_ammu:buySecuredPerms", index)
    elseif w.Journalier then
        local qty = math.floor(tonumber(data.qty) or 0)
        if qty >= 1 then
            TriggerServerEvent("ryze:buyjournalier", qty, index)
        end
    else
        TriggerServerEvent("ryze_ammu:buySecured", index)
    end
end)

-- « Obtenir le VIP » : ouvre la boutique du core
RegisterNUICallback("ammu_shop", function(_, cb)
    cb("ok")
    CloseMenu(false)
    if PRLF_Core.IsEnabled("boutique") then
        local b = PRLF_Core.Env("boutique").Boutique
        Wait(250)
        ExecuteCommand((b and b.CmdName) or "boutique")
    end
end)

RegisterNUICallback("ammu_drop", function(data, cb)
    cb("ok")
    if not openAt then return end
    local slot = tonumber(data and data.slot)
    if slot then
        TriggerServerEvent("ryze_ammu:dropSecuredPerms", slot)
    end
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() and openAt then
        SetNuiFocus(false, false)
    end
end)

-- /ammuphotos : affiche dans la console F8 l'adresse de la photo de chaque article
-- (pratique pour repérer une image manquante dans ox_inventory/web/images)
RegisterCommand("ammuphotos", function()
    oxItems = nil
    print("^5[Armurerie]^0 Photos des articles :")
    for _, w in ipairs(Config.Weapon) do
        print(("  %-32s %s"):format(tostring(w.Label), tostring(ItemImageUrl(w) or "^1aucune image trouvée^0")))
    end
end, false)
