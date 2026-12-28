-- =====================================================================
--  ParislifeRP : onglet « Événements » (Fondateur uniquement)
--  Utilise les fonctions exportées par PRLF_Core (module event).
-- =====================================================================
-- ESX peut ne pas encore être prêt quand ce fichier est chargé
ESX = ESX or exports['es_extended']:getSharedObject()

local FOUNDER_GROUPS = { f = true } -- groupes wolf-admin autorisés (f = Fondateur)
local CORE = 'PRLF_Core'

local function IsFounder(src)
    if not Splayer or not Splayer.get then return false end
    local ok, data = pcall(Splayer.get, Splayer, src)
    return ok and data and FOUNDER_GROUPS[data.group] == true
end

-- ParislifeRP : grade staff wolf-admin d'un joueur (ex. 'f' = Fondateur), pour les autres scripts
exports('GetStaffGroup', function(src)
    if not Splayer or not Splayer.get then return nil end
    local ok, data = pcall(Splayer.get, Splayer, src)
    return ok and data and data.group or nil
end)

-- ParislifeRP : le joueur a-t-il cette permission du menu staff ? (ex. 'open.gestion.metier')
exports('HasStaffPermission', function(src, permission)
    if not Splayer or not Splayer.get or not Sperm or not Sperm.get then return false end
    local ok, data = pcall(Splayer.get, Splayer, src)
    if not ok or not data or not data.group then return false end
    local rank = Sperm:get(data.group)
    return rank ~= nil and type(rank.permission) == 'table' and rank.permission[permission] == true
end)

local function Notify(src, msg)
    TriggerClientEvent('WolfAdmin:notify', src, msg)
end

local function CoreReady()
    return GetResourceState(CORE) == 'started'
end

ESX.RegisterServerCallback('WolfAdmin:founderEvents:get', function(source, cb)
    if not IsFounder(source) then
        return cb({ error = "Ton rang n'est pas reconnu comme Fondateur côté serveur." })
    end
    if not CoreReady() then
        return cb({ error = ("La ressource %s n'est pas lancée (état : %s)."):format(CORE, GetResourceState(CORE)) })
    end
    local ok1, presets = pcall(function() return exports[CORE]:EventGetPresets() end)
    if not ok1 then
        print(('^1[WolfAdmin] EventGetPresets introuvable dans %s : %s^0'):format(CORE, tostring(presets)))
        return cb({ error = ("%s n'est pas à jour : installe la dernière version du core."):format(CORE) })
    end
    local ok2, active = pcall(function() return exports[CORE]:EventGetActive() end)
    if type(presets) ~= 'table' or #presets == 0 then
        return cb({ presets = {}, active = ok2 and active or {},
            error = "Aucun événement dans ConfigEvent.Auto.presets (config/event.lua du core)." })
    end
    cb({ presets = presets, active = ok2 and active or {} })
end)

RegisterNetEvent('WolfAdmin:founderEvents:start', function(presetIndex, mode, locIndex)
    local src = source
    if not IsFounder(src) then return end
    if not CoreReady() then return Notify(src, "~r~PRLF_Core n'est pas lancé.") end

    local coords, heading
    if mode == 'coords' then
        local ped = GetPlayerPed(src)
        coords = GetEntityCoords(ped)
        heading = GetEntityHeading(ped)
        coords = { x = coords.x, y = coords.y, z = coords.z }
    elseif mode ~= 'location' then
        mode = 'random'
    end

    local ok, id, err = pcall(function()
        return exports[CORE]:EventStart(tonumber(presetIndex), mode, tonumber(locIndex), coords, heading)
    end)
    if ok and id then
        Notify(src, "~g~Événement lancé !")
        print(('[WolfAdmin] %s a lancé un événement (preset %s, mode %s)'):format(GetPlayerName(src), tostring(presetIndex), mode))
    else
        Notify(src, "~r~" .. tostring((ok and err) or "Erreur lors du lancement."))
    end
end)

RegisterNetEvent('WolfAdmin:founderEvents:stop', function(eventId)
    local src = source
    if not IsFounder(src) or not CoreReady() then return end
    local ok, done = pcall(function() return exports[CORE]:EventStop(eventId) end)
    Notify(src, (ok and done) and "~g~Événement arrêté." or "~r~Aucun événement à arrêter.")
end)
