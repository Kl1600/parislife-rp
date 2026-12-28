ESX = exports["es_extended"]:getSharedObject()

-- =====================================================================
--  ParislifeRP : toutes les notifications de ce script passent par dNotif
--  (ESX.ShowNotification, lib.notify et les messages envoyés par le serveur)
-- =====================================================================
--  Style « Parislife RP » de dNotif (logo, titre, sous-titre, mots colorés).
--  Codes couleur gardés : ~g~ vert, ~r~ rouge, ~b~ bleu, ~o~ orange, ~y~ jaune, ~s~/~w~ blanc
PRLF_NotifTime = 5000
PRLF_NotifSubtitle = "Général"

-- Titre / sous-titre : texte simple (sans codes couleur)
local function CleanLabel(text)
    if text == nil then return nil end
    text = tostring(text):gsub('~[%a]~', ''):gsub('^%s+', ''):gsub('%s+$', '')
    if text == '' then return nil end
    return text
end

local function CleanMessage(msg)
    return (tostring(msg or ''):gsub('~n~', '\n'))
end

if IsDuplicityVersion() then
    -- Serveur : notif simple à un joueur (ou -1 pour tout le monde)
    function PRLF_NotifyPlayer(target, msg, subtitle, time)
        TriggerClientEvent('dNotif:SendBrandNotif', target, CleanMessage(msg),
            time or PRLF_NotifTime, CleanLabel(subtitle) or PRLF_NotifSubtitle)
    end

    -- Serveur : notif avec titre et logo (annonces /twt, métiers...)
    function PRLF_NotifyAdvanced(target, title, subtitle, msg, logo, time)
        TriggerClientEvent('dNotif:SendBrandNotif', target, CleanMessage(msg),
            time or 8000, CleanLabel(subtitle) or PRLF_NotifSubtitle, CleanLabel(title), logo)
    end
else
    function PRLF_Notify(msg, ...)
        local subtitle
        if type(msg) == 'table' then -- format lib.notify { title, description }
            subtitle = msg.title
            msg = msg.description or msg.title
        end
        msg = CleanMessage(msg)
        if msg:gsub('~[%a]~', ''):gsub('%s', '') == '' then return end
        if GetResourceState('dNotif') == 'started' then
            exports['dNotif']:SendBrandNotif(msg, PRLF_NotifTime, CleanLabel(subtitle) or PRLF_NotifSubtitle)
        else
            BeginTextCommandThefeedPost('STRING')
            AddTextComponentSubstringPlayerName(msg)
            EndTextCommandThefeedPostTicker(false, true)
        end
    end

    ESX.ShowNotification = function(msg) PRLF_Notify(msg) end
    RegisterNetEvent('prlf_discordrpc:notify', function(msg) PRLF_Notify(msg) end)
end


local SafeValue = {
    IS_DEV = GetResourceState('waveshield') ~= 'started'
}

Shared = setmetatable({}, {
    __index = function(t, k)
        return SafeValue[k]
    end,
    __newindex = function(t, k, v)
        error(("Tentative de modification de la table en lecture seule (%s)"):format(tostring(k)), 2)
    end,
    __metatable = false
})


Core           = {}
Discord        = {}
Debug          = {}
PlayerManager  = {}
Notify         = {}
Dispatch       = {}
Jobs           = {} 

Core._modules = {}
Core._addons  = {}
Core._resourceName = GetCurrentResourceName()

function Core.RegisterModule(name, side)
    side = side or "shared"
    Core._modules[name] = {
        name    = name,
        side    = side,
        loaded  = true,
        loadedAt = GetGameTimer()
    }
end

function Core.RegisterAddon(name, side)
    side = side or "shared"
    Core._addons[name] = {
        name    = name,
        side    = side,
        loaded  = true,
        loadedAt = GetGameTimer()
    }
end

function Core.IsModuleLoaded(name)
    return Core._modules[name] ~= nil and Core._modules[name].loaded == true
end

function Core.IsAddonLoaded(name)
    return Core._addons[name] ~= nil and Core._addons[name].loaded == true
end

local SIDE = IsDuplicityVersion() and "SERVER" or "CLIENT"

function Core.PrintStatus()
    local modules, addons = {}, {}
    for name in pairs(Core._modules) do modules[#modules + 1] = name end
    for name in pairs(Core._addons)  do addons[#addons + 1] = name end
    table.sort(modules)
    table.sort(addons)

    print("")
    print("^5[ParisLife]^0 ParisLife RP ^8|^0 ^7" .. SIDE .. "^0 ^8|^0 ^7v2.0.0^0")
    print("")

    for _, name in ipairs(modules) do
        print("^5[ParisLife]^0 ^2✓^0 ^3Module^0  ^8»^0 ^7" .. name .. "^0")
    end

    if #modules == 0 then
        print("^5[ParisLife]^0 ^1✗^0 ^3Module^0  ^8»^0 ^8aucun^0")
    end

    if Core.IsModuleLoaded("discord") then
        for k,v in pairs(Config.Webhooks) do
            if string.find(v, "https://discord.com/api/webhooks") then
                print("^5[ParisLife]^0 ^1✓^0 ^3Webhook "..k.." ^0  ^8»^0 ^8Correct^0")
            else
                print("^5[ParisLife]^0 ^1✗^0 ^3Webhook "..k.." ^0  ^8»^0 ^8Manquant^0")
            end
        end
    end

    print("")

    for _, name in ipairs(addons) do
        print("^5[ParisLife]^0 ^2✓^0 ^6Addon^0   ^8»^0 ^7" .. name .. "^0")
    end

    if #addons == 0 then
        print("^5[ParisLife]^0 ^1✗^0 ^6Addon^0   ^8»^0 ^8aucun^0")
    end

    print("")
    print("^5[ParisLife]^0 ^2■^0 ^7" .. #modules .. " modules^0 ^8+^0 ^7" .. #addons .. " addons chargés^0")
    print("")
end

CreateThread(function()
    Wait(500)
    Core.PrintStatus()
    Debug:log('IS_DEV: ' .. tostring(Shared.IS_DEV))
end)

