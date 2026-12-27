-- variables gardées dans ce go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_ENV = PRLF_GOFAST_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_ENV

-- =====================================================================
--  GoFast : serveur
--  ParislifeRP : tout est vérifié ici (niveau, récompense, objets, distance, cooldown),
--  le client ne décide plus de rien (avant, il envoyait lui-même le montant à gagner).
-- =====================================================================
ESX = exports['es_extended']:getSharedObject()

local sessions = {} -- [source] = { level, plate, startedAt, loaded, delivered }

local function notify(src, msg)
    TriggerClientEvent('prlf_discordrpc:notify', src, msg)
end

local function trimPlate(p)
    return (tostring(p or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

-- cooldown par joueur (identifiant Rockstar), gardé après une reconnexion ou un redémarrage
local function cooldownLeft(identifier)
    local untilTime = GetResourceKvpInt('gofast_cd:' .. identifier)
    return math.max(0, untilTime - os.time())
end

local function policeCount()
    local n = 0
    for _, job in ipairs(Config.PoliceJobs) do
        n = n + #ESX.GetExtendedPlayers('job', job)
    end
    return n
end

local function formatLeft(s)
    if s >= 3600 then
        return ('%d heures et %d minutes'):format(math.floor(s / 3600), math.floor((s % 3600) / 60))
    elseif s >= 60 then
        return ('%d minutes et %d secondes'):format(math.floor(s / 60), s % 60)
    end
    return ('%d secondes'):format(s)
end

-- 1) le joueur choisit un niveau au point de départ
lib.callback.register('gofast:start', function(src, level)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not Config.Livraison[level] or not Config.Item[level] then return false end

    local start = Config.Position.Marker.Position
    if #(GetEntityCoords(GetPlayerPed(src)) - start) > 10.0 then return false end

    local left = cooldownLeft(xPlayer.identifier)
    if left > 0 then
        notify(src, ('~r~Vous devez attendre encore %s avant de refaire un GoFast.'):format(formatLeft(left)))
        return false
    end

    local cops = policeCount()
    if cops < (Config.PoliceMin or 0) then
        notify(src, ('~r~Il faut au moins %d policiers en service (actuellement : %d).'):format(Config.PoliceMin, cops))
        return false
    end

    SetResourceKvpInt('gofast_cd:' .. xPlayer.identifier, os.time() + math.floor(Config.CooldownGoFast / 1000))
    sessions[src] = { level = level, startedAt = os.time(), loaded = false, delivered = false }

    -- appel police (notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, point GPS)
    for _, job in ipairs(Config.PoliceJobs) do
        PRLF_AddDispatch({
            job = job,
            priority = 'high',
            title = Config.CallTitle,
            description = Config.CallMessage,
            code = '10-70',
            location = { label = 'Départ du GoFast', coords = start },
            time = 600,
        })
    end
    return true
end)

-- 2) chargement de la drogue dans le coffre (une seule fois par go fast)
RegisterNetEvent('gofast:coffreitem', function(plate)
    local src = source
    local s = sessions[src]
    if not s or s.loaded then return end
    s.loaded = true
    s.plate = trimPlate(plate)
    local item = Config.Item[s.level]
    exports.ox_inventory:AddItem('trunk' .. plate, item.name, item.count)
end)

-- 3) livraison
RegisterNetEvent('gofast:deliver', function()
    local src = source
    local s = sessions[src]
    if not s or not s.loaded or s.delivered then return end

    local ped = GetPlayerPed(src)
    local veh = GetVehiclePedIsIn(ped, false)
    local dest = Config.Livraison[s.level].coords
    if veh == 0 or trimPlate(GetVehicleNumberPlateText(veh)) ~= s.plate then
        notify(src, Config.Message[Config.Locales].NotCar)
        return
    end
    if #(GetEntityCoords(ped) - dest) > 15.0 then return end

    local item = Config.Item[s.level]
    local trunk = 'trunk' .. GetVehicleNumberPlateText(veh)
    local count = exports.ox_inventory:GetItemCount(trunk, item.name) or 0
    if count < item.count then
        notify(src, "~r~Vous n'avez pas les objets nécessaires dans le coffre.")
        return
    end

    -- malus selon l'état du véhicule (calculé ici, pas par le client)
    local malus = (100.0 - (GetVehicleBodyHealth(veh) / 1000.0) * 100.0) * (Config.DamageMultiplier or 1.0)
    malus = math.max(0, math.min(100, malus))
    local r = Config.Livraison[s.level].reward
    local base = type(r) == 'table' and math.random(r[1], r[2]) or r
    local reward = math.ceil(base * (1 - malus / 100))

    if exports.ox_inventory:RemoveItem(trunk, item.name, item.count) then
        s.delivered = true
        exports.ox_inventory:AddItem(trunk, Config.ArgentItem, reward)
        TriggerClientEvent('gofast:rprogress', src, s.level)
        Wait(Config.Livraison[s.level].timer)
        notify(src, '~g~Livraison réussie, argent ajouté dans le coffre.')
        sessions[src] = nil
    else
        notify(src, '~r~Erreur lors du retrait des items.')
    end
end)

AddEventHandler('playerDropped', function()
    sessions[source] = nil
end)
