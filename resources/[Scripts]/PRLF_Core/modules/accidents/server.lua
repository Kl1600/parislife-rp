local _ENV = PRLF_Core.Env("accidents") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("accidents") then return end

-- =====================================================================
--  PRLF_Core : accidents de la route (serveur)
--  Le serveur compte les accidents de chaque véhicule (state bag « prlfAccidents »)
--  et prévient les passagers. Tout est vérifié : le joueur doit être le conducteur.
-- =====================================================================
local Strikes = ConfigAccidents.Strikes
local lastCrash = {} -- [src] = os.time() : anti-spam

local function GetVehicleFromNet(netId)
    netId = tonumber(netId)
    if not netId then return 0 end
    local veh = NetworkGetEntityFromNetworkId(netId)
    if veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return 0 end
    return veh
end

local function IsDriver(src, veh)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and GetPedInVehicleSeat(veh, -1) == ped
end

-- tous les joueurs assis dans le véhicule, sauf le conducteur
local function Passengers(veh, driverSrc)
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        if p ~= driverSrc then
            local ped = GetPlayerPed(p)
            if ped ~= 0 and GetVehiclePedIsIn(ped, false) == veh then
                list[#list + 1] = p
            end
        end
    end
    return list
end

-- airbag : seulement au 3e accident (OnlyOnStrike), sinon selon le niveau
function AirbagNow(L, count)
    local A = ConfigAccidents.Airbag or {}
    if A.OnlyOnStrike ~= false then
        return Strikes.Enabled and count >= Strikes.Limit
    end
    return L.airbag == true
end

RegisterNetEvent('prlf_accidents:crash', function(netId, level)
    local src = source
    level = tonumber(level)
    if not ConfigAccidents.Levels[level] then return end

    -- anti-spam : pas plus d'un accident toutes les (cooldown - 2) secondes
    local now = os.time()
    if lastCrash[src] and now - lastCrash[src] < math.max(2, (ConfigAccidents.Detection.Cooldown or 8) - 2) then return end

    local veh = GetVehicleFromNet(netId)
    if veh == 0 or not IsDriver(src, veh) then return end
    lastCrash[src] = now

    -- compteur du véhicule
    local count = 0
    if Strikes.Enabled and Strikes.CountLevels[level] then
        local state = Entity(veh).state
        count = (tonumber(state.prlfAccidents) or 0) + 1
        state:set('prlfAccidents', count, true)
        -- fumée visible par TOUT LE MONDE (chaque joueur proche l'affiche) :
        -- 1 = un peu de fumée (2e accident), 2 = grosse fumée (3e accident)
        if count >= Strikes.Limit then
            state:set('prlfSmoking', 2, true)
        elseif count >= (ConfigAccidents.Smoke and ConfigAccidents.Smoke.LightFrom or 2) then
            state:set('prlfSmoking', 1, true)
        end
    end

    TriggerClientEvent('prlf_accidents:result', src, netId, level, count)

    -- passagers : mêmes effets (le serveur choisit qui, pas le client)
    for _, p in ipairs(Passengers(veh, src)) do
        TriggerClientEvent('prlf_accidents:passenger', p, level)
    end

    -- son + poudre d'airbag pour tous les joueurs proches (conducteur et passagers compris)
    local L = ConfigAccidents.Levels[level]
    local snd = ConfigAccidents.Sounds or {}
    local airbagNow = AirbagNow(L, count)
    if airbagNow or L.windows then
        local vpos = GetEntityCoords(veh)
        local maxDist = snd.Distance or 30.0
        for _, id in ipairs(GetPlayers()) do
            local p = tonumber(id)
            local ped = GetPlayerPed(p)
            if ped ~= 0 then
                local dist = #(GetEntityCoords(ped) - vpos)
                if dist <= maxDist then
                    TriggerClientEvent('prlf_accidents:fx', p, netId, level, dist, airbagNow)
                end
            end
        end
    end

    -- pour les autres scripts (dispatch EMS, logs...)
    TriggerEvent('prlf_accidents:onAccident', src, level, count, netId)
end)

local function ResetVehicle(veh)
    local state = Entity(veh).state
    state:set('prlfAccidents', 0, true)
    state:set('prlfNoWheels', false, true) -- roues revenues : le véhicule n'est plus figé
    state:set('prlfSmoking', false, true)  -- réparé : plus de fumée
    state:set('prlfRestZ', nil, true)
end

local function IsNear(src, veh, maxDist)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and #(GetEntityCoords(ped) - GetEntityCoords(veh)) <= maxDist
end

-- véhicule réparé : le compteur repart à zéro (le serveur vérifie lui-même l'état du véhicule)
-- (demandé par le conducteur, ou par un joueur à côté : le mécano qui vient de réparer)
RegisterNetEvent('prlf_accidents:repaired', function(netId)
    local src = source
    if not Strikes.ResetOnRepair then return end
    local veh = GetVehicleFromNet(netId)
    if veh == 0 or not (IsDriver(src, veh) or IsNear(src, veh, 10.0)) then return end
    if GetVehicleEngineHealth(veh) >= 990.0 and GetVehicleBodyHealth(veh) >= 990.0 then
        ResetVehicle(veh)
    end
end)

-- roues arrachées : on retient la hauteur à laquelle le véhicule doit rester posé au sol
RegisterNetEvent('prlf_accidents:wheelsOff', function(netId, restZ)
    local src = source
    local veh = GetVehicleFromNet(netId)
    restZ = tonumber(restZ)
    if veh == 0 or not restZ or not IsNear(src, veh, 15.0) then return end
    local state = Entity(veh).state
    if (tonumber(state.prlfAccidents) or 0) < Strikes.Limit then return end -- seulement après le 3e accident
    if math.abs(GetEntityCoords(veh).z - restZ) > 3.0 then return end      -- hauteur cohérente
    state:set('prlfRestZ', restZ, true)
    state:set('prlfNoWheels', true, true)
end)

AddEventHandler('playerDropped', function()
    lastCrash[source] = nil
end)

-- ---------------------------------------------------------------------
--  Staff : « Casser le véhicule » (menu contextuel wolf-admin)
--  Même résultat qu'un 3e accident. Le grade staff est vérifié ici, côté serveur.
-- ---------------------------------------------------------------------
local function IsAccidentAdmin(src)
    local groups = ConfigAccidents.AdminGroups or {}
    if GetResourceState('wolf-admin') == 'started' then
        local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
        if ok and group and groups[group] then return true end
    end
    return IsPlayerAceAllowed(src, 'prlf.accidents.admin')
end

RegisterNetEvent('prlf_accidents:adminBreak', function(netId)
    local src = source
    if not IsAccidentAdmin(src) then
        print(('[^3PRLF_Core/accidents^7] %s (ID %s) a tenté « Casser le véhicule » sans être staff'):format(GetPlayerName(src) or '?', src))
        return
    end
    local veh = GetVehicleFromNet(netId)
    if veh == 0 then return end
    if not IsNear(src, veh, 60.0) then return end

    -- le véhicule passe directement au dernier accident
    local state = Entity(veh).state
    state:set('prlfAccidents', Strikes.Limit, true)
    state:set('prlfSmoking', 2, true)

    -- c'est le joueur qui contrôle le véhicule qui applique la casse (sinon elle ne s'applique pas)
    local owner = NetworkGetEntityOwner(veh)
    local target = (owner and owner > 0) and owner or src
    local level = #ConfigAccidents.Levels
    TriggerClientEvent('prlf_accidents:result', target, netId, level, Strikes.Limit)

    -- son + poudre d'airbag pour les joueurs proches
    local vpos = GetEntityCoords(veh)
    local maxDist = (ConfigAccidents.Sounds or {}).Distance or 30.0
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        local ped = GetPlayerPed(p)
        if ped ~= 0 then
            local dist = #(GetEntityCoords(ped) - vpos)
            if dist <= maxDist then
                TriggerClientEvent('prlf_accidents:fx', p, netId, level, dist, true)
            end
        end
    end
    print(('[PRLF_Core/accidents] %s (ID %s) a cassé un véhicule (staff)'):format(GetPlayerName(src) or '?', src))
end)

-- Pour les autres scripts : nombre d'accidents d'un véhicule / remise à zéro (mécano...)
exports('GetAccidents', function(veh)
    return tonumber(Entity(veh).state.prlfAccidents) or 0
end)
exports('ResetAccidents', function(veh)
    ResetVehicle(veh)
end)
