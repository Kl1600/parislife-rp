local _ENV = PRLF_Core.Env("tattoo") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("tattoo") then return end

local ESX = exports["es_extended"]:getSharedObject()

-- Prix officiels, calculés côté serveur (le client ne peut plus choisir son prix)
local OfficialPrices = {}
HairFades = {} -- [hash] = collection : dégradés de cheveux (vendus par le coiffeur)
do
    local list = json.decode(LoadResourceFile(GetCurrentResourceName(), 'data/tattoos.json') or '[]') or {}
    for _, t in ipairs(list) do
        local price = math.ceil((t.Price or 0) / 20)
        if price == 0 then price = 100 end
        if t.HashNameMale and t.HashNameMale ~= '' then OfficialPrices[t.HashNameMale] = price end
        if t.HashNameFemale and t.HashNameFemale ~= '' then OfficialPrices[t.HashNameFemale] = price end
        if t.Zone == 'ZONE_HAIR' then
            if t.HashNameMale and t.HashNameMale ~= '' then HairFades[t.HashNameMale] = t.Collection end
            if t.HashNameFemale and t.HashNameFemale ~= '' then HairFades[t.HashNameFemale] = t.Collection end
        end
    end
end

-- ParislifeRP : crée la colonne « tattoos » dans users si elle n'existe pas
-- (sans elle, les tatouages ne peuvent être ni chargés ni enregistrés)
CreateThread(function()
    local exists = MySQL.scalar.await([[
        SELECT COUNT(*) FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'tattoos'
    ]])
    if tonumber(exists) == 0 then
        MySQL.query.await('ALTER TABLE users ADD COLUMN tattoos LONGTEXT NULL')
        print('^2[PRLF_Core] Colonne users.tattoos créée pour le salon de tatouage^0')
    end
end)

-- Cache en mémoire
local TattooCache = {}
local Dirty = {}

local function getIdentifier(xPlayer)
    -- selon ESX, identifier peut être xPlayer.identifier ou xPlayer.getIdentifier()
    return xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier())
end

local function decodeTattoos(str)
    if not str or str == '' then return {} end
    local ok, data = pcall(json.decode, str)
    if ok and type(data) == 'table' then return data end
    return {}
end

local function markDirty(src)
    Dirty[src] = true
end

local function savePlayerTattoos(src, identifier)
    if not Dirty[src] then return end
    Dirty[src] = nil

    local list = TattooCache[src] or {}
    MySQL.Async.execute('UPDATE users SET tattoos = @tattoos WHERE identifier = @identifier', {
        ['@tattoos'] = json.encode(list),
        ['@identifier'] = identifier
    })
end

-- Charge une seule fois au playerLoaded (optionnel mais recommandé)
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    if not xPlayer then return end
    local identifier = getIdentifier(xPlayer)
    if not identifier then return end

    MySQL.Async.fetchScalar('SELECT tattoos FROM users WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(tattoos)
        TattooCache[src] = decodeTattoos(tattoos)
        Dirty[src] = nil
    end)
end)

-- Sauvegarde au drop + cleanup cache
AddEventHandler('esx:playerDropped', function(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        TattooCache[src] = nil
        Dirty[src] = nil
        return
    end

    local identifier = getIdentifier(xPlayer)
    if identifier then
        savePlayerTattoos(src, identifier)
    end

    TattooCache[src] = nil
    Dirty[src] = nil
end)

-- Callback: renvoie depuis le cache (plus de SELECT à chaque fois)
ESX.RegisterServerCallback('SmallTattoos:GetPlayerTattoos', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({}) end

    -- Si pas encore chargé (rare), fallback DB une fois
    if TattooCache[source] == nil then
        local identifier = getIdentifier(xPlayer)
        if not identifier then return cb({}) end

        MySQL.Async.fetchScalar('SELECT tattoos FROM users WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(tattoos)
            TattooCache[source] = decodeTattoos(tattoos)
            Dirty[source] = nil
            cb(TattooCache[source])
        end)
        return
    end

    cb(TattooCache[source])
end)

ESX.RegisterServerCallback('SmallTattoos:PurchaseTattoo', function(source, cb, tattooList, price, tattoo, tattooName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end

    -- Mode métier : pas d'achat en libre-service si un tatoueur doit s'en charger
    if GetStateFn and GetStateFn(source).mode == "locked" then
        TriggerClientEvent('SmallTattoos:Notify', source, "~r~" .. (Config.JobMode.LockedMessage or "Un tatoueur doit vous prendre en charge."))
        return cb(false)
    end

    -- Le prix envoyé par le client est ignoré : on prend le prix officiel
    if type(tattoo) ~= 'table' or not tattoo.nameHash then return cb(false) end
    price = OfficialPrices[tattoo.nameHash]
    if not price then return cb(false) end
    tattoo.Count = math.max(1, math.min(10, math.floor(tonumber(tattoo.Count) or 1)))

    -- Paiement uniquement par carte (compte bancaire)
    local bank = xPlayer.getAccount('bank')
    if bank and bank.money >= price then
        xPlayer.removeAccountMoney('bank', price)

        -- On prend la source de vérité = cache serveur
        local list = TattooCache[source]
        if list == nil then list = {} TattooCache[source] = list end

        list[#list + 1] = tattoo
        markDirty(source)

        -- Mode métier : part du prix versée à l'entreprise du tatoueur
        local s = Served[source]
        if s and (Config.JobMode.SocietyShare or 0) > 0 then
            local amount = math.floor(price * Config.JobMode.SocietyShare)
            TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. s.job, function(account)
                if account then account.addMoney(amount) end
            end)
            TriggerClientEvent('SmallTattoos:Notify', s.employee, ("~g~%s €~s~ versés à l'entreprise."):format(amount))
        end

        TriggerClientEvent('SmallTattoos:Notify', source,
            ("~g~Tatouage « %s » acheté~s~ (%d € débités de ton compte) !"):format(tattooName or "?", price)
        )
        cb(true)
    else
        TriggerClientEvent('SmallTattoos:Notify', source, ("~r~Paiement refusé~s~ : solde bancaire insuffisant (%d € requis)."):format(price))
        cb(false)
    end
end)

RegisterNetEvent('SmallTattoos:RemoveTattoo', function(tattooList)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    -- Normalise input
    if type(tattooList) ~= 'table' then tattooList = {} end

    if TattooCache[src] == nil then return end -- liste pas encore chargée : on ne touche à rien

    -- On accepte seulement de RETIRER des tatouages : impossible d'en ajouter
    -- gratuitement en envoyant une fausse liste.
    local keep = {}
    for _, v in pairs(tattooList) do
        if type(v) == 'table' and v.nameHash then keep[v.nameHash] = true end
    end

    local newList = {}
    for _, v in ipairs(TattooCache[src] or {}) do
        if keep[v.nameHash] then newList[#newList + 1] = v end
    end

    TattooCache[src] = newList
    markDirty(src)
end)

-- (Optionnel) autosave toutes les 2 minutes uniquement pour les joueurs "dirty"
CreateThread(function()
    while true do
        Wait(120000)
        for src, _ in pairs(Dirty) do
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then
                local identifier = getIdentifier(xPlayer)
                if identifier then
                    savePlayerTattoos(src, identifier)
                end
            else
                TattooCache[src] = nil
                Dirty[src] = nil
            end
        end
    end
end)


-- =====================================================================
--  Dégradés de cheveux (appelé par le coiffeur, côté serveur uniquement)
-- =====================================================================
AddEventHandler('PRLF:tattoo:setFade', function(src, fadeHash)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local list = TattooCache[src]
    if list == nil then list = {} TattooCache[src] = list end

    local newList = {}
    for _, v in ipairs(list) do
        if not HairFades[v.nameHash] then newList[#newList + 1] = v end
    end
    if fadeHash and HairFades[fadeHash] then
        newList[#newList + 1] = { collection = HairFades[fadeHash], nameHash = fadeHash, Count = 1 }
    end
    TattooCache[src] = newList
    markDirty(src)

    local identifier = getIdentifier(xPlayer)
    if identifier then savePlayerTattoos(src, identifier) end
    TriggerClientEvent('PRLF:tattoo:reload', src, newList)
end)

-- =====================================================================
--  Mode métier (comme la base) : un tatoueur prend un client en charge
-- =====================================================================
Served = {} -- [client] = { employee = src, job = "tattoo" }

local function CountEmployees(job)
    local n = 0
    for _, id in ipairs(ESX.GetPlayers()) do
        local x = ESX.GetPlayerFromId(id)
        if x and x.job and x.job.name == job then n = n + 1 end
    end
    return n
end

local function GetState(src)
    local jm = Config.JobMode or {}
    if not jm.Enabled then return { mode = "self" } end
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job and xPlayer.job.name == jm.Job then return { mode = "service" } end
    if jm.AllowSelfServiceWhenNoEmployees ~= false and CountEmployees(jm.Job) == 0 then return { mode = "self" } end
    if Served[src] then return { mode = "self" } end
    return { mode = "locked", message = jm.LockedMessage }
end

GetStateFn = GetState

ESX.RegisterServerCallback('SmallTattoos:State', function(src, cb)
    cb(GetState(src))
end)

RegisterNetEvent('SmallTattoos:StartService', function(target)
    local src = source
    target = tonumber(target)
    if GetState(src).mode ~= "service" or not target or not GetPlayerName(target) then return end
    local dist = #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(target)))
    if dist > ((Config.JobMode.ServiceDistance or 3.0) + 2.0) then
        return TriggerClientEvent('SmallTattoos:Notify', src, "~r~Le client est trop loin.")
    end
    Served[target] = { employee = src, job = Config.JobMode.Job }
    TriggerClientEvent('SmallTattoos:Notify', src, ("Tu prends en charge ~b~%s~s~."):format(GetPlayerName(target)))
    TriggerClientEvent('SmallTattoos:ServiceOpen', target, GetPlayerName(src))
end)

RegisterNetEvent('SmallTattoos:EndService', function()
    Served[source] = nil
end)

AddEventHandler('playerDropped', function()
    Served[source] = nil
end)
