-- =====================================================================
--  PRLF_Arrivee : protection des nouveaux joueurs (pas de coups pendant 1 h)
--  Le temps est compté en temps de jeu et sauvegardé (KVP de la ressource).
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local cfg = GuideConfig.NoFight or {}
local remaining = {} -- [source] = secondes restantes

local function Identifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.identifier then return xPlayer.identifier end
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id end
    end
end

local function Key(identifier) return 'nofight:' .. identifier end

local function Save(src)
    local id = Identifier(src)
    if id and remaining[src] then
        SetResourceKvpInt(Key(id), math.max(0, math.floor(remaining[src])))
    end
end

local function Send(src)
    TriggerClientEvent('prlf_arrivee:noFight', src, remaining[src] or 0)
end

-- Début de la protection : à la fin de la création du personnage (une seule fois par personnage)
RegisterNetEvent('prlf_arrivee:startNoFight', function()
    local src = source
    if not cfg.Enabled then return end
    local id = Identifier(src)
    if not id then return end
    if GetResourceKvpString(Key(id) .. ':done') then return end -- déjà eu sa protection
    SetResourceKvp(Key(id) .. ':done', '1')
    remaining[src] = (cfg.Minutes or 30) * 60
    Save(src)
    Send(src)
end)

-- À la connexion : reprend le temps restant
local function Restore(src)
    local id = Identifier(src)
    if not id then return end
    local left = GetResourceKvpInt(Key(id))
    if left and left > 0 then
        remaining[src] = left
        Send(src)
    end
end

AddEventHandler('esx:playerLoaded', function(src) Restore(src) end)
RegisterNetEvent('prlf_arrivee:requestNoFight', function() Restore(source) end)

-- Décompte en temps de jeu
CreateThread(function()
    while true do
        Wait(60 * 1000)
        for src, left in pairs(remaining) do
            if GetPlayerPing(src) > 0 then
                left = left - 60
                if left <= 0 then
                    remaining[src] = 0
                    Save(src)
                    remaining[src] = nil
                    TriggerClientEvent('prlf_arrivee:noFight', src, 0)
                else
                    remaining[src] = left
                    Save(src)
                    Send(src)
                end
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    if remaining[src] then Save(src) end
    remaining[src] = nil
end)


-- =====================================================================
--  CADEAU DE BIENVENUE (une seule fois par personnage)
-- =====================================================================
local giftPending = {} -- [source] = identifier, rempli seulement juste après une création de personnage

AddEventHandler('prlf:characterCreatedServer', function(src, identifier)
    giftPending[src] = identifier
end)

local function GiftSummary(g, cash)
    local parts = {}
    if cash then parts[#parts + 1] = ('%d€ en liquide'):format(cash) end
    if (g.money or 0) > 0 then parts[#parts + 1] = ('%d€ en liquide'):format(g.money) end
    if (g.bank or 0) > 0 then parts[#parts + 1] = ('%d€ en banque'):format(g.bank) end
    for _, it in ipairs(g.items or {}) do
        parts[#parts + 1] = ('%dx %s'):format(it.count or 1, it.label or it.name)
    end
    return table.concat(parts, ', ')
end

RegisterNetEvent('prlf_arrivee:claimGift', function()
    local src = source
    local g = GuideConfig.Gift
    if not g or not g.Enabled then return end
    local id = giftPending[src]
    giftPending[src] = nil
    if not id then return end                                  -- pas de création juste avant : refusé
    if GetResourceKvpString('gift:' .. id) then return end     -- déjà reçu
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    SetResourceKvp('gift:' .. id, '1')

    if (g.money or 0) > 0 then xPlayer.addMoney(g.money) end
    local cash
    if g.moneyItem and g.moneyItem.name then
        local mi = g.moneyItem
        cash = math.random(mi.min or 5000, mi.max or mi.min or 5000)
        local ok, err = pcall(function() xPlayer.addInventoryItem(mi.name, cash) end)
        if not ok then cash = nil; print(('[PRLF_Arrivee] Objet argent introuvable : %s (%s)'):format(mi.name, tostring(err))) end
    end
    if (g.bank or 0) > 0 then xPlayer.addAccountMoney('bank', g.bank) end
    for _, it in ipairs(g.items or {}) do
        local ok, err = pcall(function() xPlayer.addInventoryItem(it.name, it.count or 1) end)
        if not ok then print(('[PRLF_Arrivee] Objet cadeau introuvable : %s (%s)'):format(it.name, tostring(err))) end
    end
    TriggerClientEvent('prlf_arrivee:giftReceived', src, GiftSummary(g, cash))
end)

AddEventHandler('playerDropped', function() giftPending[source] = nil end)
