local _ENV = PRLF_Core.Env("speedzones") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("speedzones") then return end

local Config = ConfigSpeedzones
-- =====================================================================
--  PRLF_Core : limitations de vitesse par zone (client)
--  Zones dessinées point par point (polygones). La vitesse max du véhicule est bridée
--  à la limite de la zone où se trouve le conducteur (la plus basse si plusieurs zones
--  se chevauchent). En dehors des zones : aucune limite.
-- =====================================================================
local zones = {}
local showZones, blips = false, {}
local edit = nil -- { speed, name, points = {} } pendant la création d'une zone

-- Whitelist (config/speedzones.lua) : jamais limités, aucune notification
local exemptModels = {}
for _, m in ipairs(Config.Whitelist or {}) do exemptModels[GetHashKey(m)] = true end
for _, m in ipairs((Config.Exempt and Config.Exempt.models) or {}) do exemptModels[GetHashKey(m)] = true end

local function notify(msg)
    PRLF_Core.Notify(msg, 'Circulation', 4000)
end
RegisterNetEvent('prlf_speedzones:notify', notify)

-- point dans un polygone (2D)
local function inside(points, x, y)
    local inPoly, j = false, #points
    for i = 1, #points do
        local xi, yi, xj, yj = points[i].x, points[i].y, points[j].x, points[j].y
        if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then inPoly = not inPoly end
        j = i
    end
    return inPoly
end

-- ====== Affichage : murs dans le monde + points sur la carte ======
local function drawWall(a, b, r, g, bl, al)
    local h = Config.WallHeight
    -- bord bas, bord haut et poteaux
    DrawLine(a.x, a.y, a.z - 1.0, b.x, b.y, b.z - 1.0, r, g, bl, 255)
    DrawLine(a.x, a.y, a.z + h, b.x, b.y, b.z + h, r, g, bl, 255)
    DrawLine(a.x, a.y, a.z - 1.0, a.x, a.y, a.z + h, r, g, bl, 255)
    -- mur semi-transparent (deux faces)
    DrawPoly(a.x, a.y, a.z - 1.0, b.x, b.y, b.z - 1.0, b.x, b.y, b.z + h, r, g, bl, al)
    DrawPoly(b.x, b.y, b.z + h, a.x, a.y, a.z + h, a.x, a.y, a.z - 1.0, r, g, bl, al)
    DrawPoly(b.x, b.y, b.z - 1.0, a.x, a.y, a.z - 1.0, a.x, a.y, a.z + h, r, g, bl, al)
    DrawPoly(a.x, a.y, a.z + h, b.x, b.y, b.z + h, b.x, b.y, b.z - 1.0, r, g, bl, al)
end

local function near(p, from) return #(vector2(p.x, p.y) - vector2(from.x, from.y)) < Config.DrawDistance end

local function clearBlips()
    for _, b in ipairs(blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    blips = {}
end
local function drawBlips()
    clearBlips()
    if not showZones then return end
    for _, z in ipairs(zones) do
        for i, p in ipairs(z.points) do
            local b = AddBlipForCoord(p.x, p.y, p.z)
            SetBlipSprite(b, 1); SetBlipScale(b, 0.45); SetBlipColour(b, 3); SetBlipAsShortRange(b, false)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(('#%d %s - %d km/h (point %d)'):format(z.id, z.name, z.speed, i))
            EndTextCommandSetBlipName(b)
            blips[#blips + 1] = b
        end
    end
end

RegisterNetEvent('prlf_speedzones:toggleShow', function()
    showZones = not showZones
    drawBlips()
    notify(showZones and "Zones de vitesse affichées (murs bleus + points sur la carte)." or "Zones de vitesse masquées.")
end)

RegisterNetEvent('prlf_speedzones:sync', function(list)
    zones = list or {}
    drawBlips()
end)
CreateThread(function() Wait(3000); TriggerServerEvent('prlf_speedzones:request') end)

-- ====== Création d'une zone point par point ======
local function addPoint()
    local c = GetEntityCoords(PlayerPedId())
    edit.points[#edit.points + 1] = { x = c.x, y = c.y, z = c.z }
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
end

local function removePoint()
    if #edit.points > 0 then
        table.remove(edit.points)
        PlaySoundFrontend(-1, 'BACK', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end

local function saveZone()
    if #edit.points < 3 then return notify("~r~Il faut au moins 3 points.") end
    TriggerServerEvent('prlf_speedzones:save', { speed = edit.speed, name = edit.name, points = edit.points })
end

RegisterNetEvent('prlf_speedzones:editDone', function() edit = nil end)

RegisterNetEvent('prlf_speedzones:edit', function(action)
    if not edit then return notify("~r~Aucune zone en cours. Commence avec ~b~/limitezone create <vitesse> [nom]~s~.") end
    if action == 'point' then addPoint()
    elseif action == 'undo' then removePoint()
    elseif action == 'save' then saveZone()
    elseif action == 'cancel' then edit = nil; notify("Création de zone annulée.") end
end)

RegisterNetEvent('prlf_speedzones:editStart', function(speed, name)
    edit = { speed = speed, name = name ~= '' and name or nil, points = {} }
    notify(("Création d'une zone à ~b~%d km/h~s~.\n~b~E~s~ : ajouter un point - ~b~X~s~ : retirer le dernier\nPuis ~b~/limitezone save~s~ (ou ~b~cancel~s~)."):format(speed))

    CreateThread(function()
        while edit do
            local c = GetEntityCoords(PlayerPedId())
            local pts = edit.points

            -- touches (désactivées dans le jeu pendant la création)
            DisableControlAction(0, Config.Keys.addPoint, true)
            DisableControlAction(0, Config.Keys.removePoint, true)
            if IsDisabledControlJustReleased(0, Config.Keys.addPoint) then addPoint() end
            if IsDisabledControlJustReleased(0, Config.Keys.removePoint) then removePoint() end

            -- tracé : murs entre les points, ligne vers le joueur, fermeture vers le premier point
            for i = 1, #pts - 1 do drawWall(pts[i], pts[i + 1], 15, 90, 255, 70) end
            if #pts >= 1 then
                local last, me = pts[#pts], { x = c.x, y = c.y, z = c.z }
                DrawLine(last.x, last.y, last.z, me.x, me.y, me.z, 255, 255, 255, 255)
                if #pts >= 2 then
                    DrawLine(me.x, me.y, me.z, pts[1].x, pts[1].y, pts[1].z, 255, 200, 0, 200)
                end
            end
            for i, p in ipairs(pts) do
                DrawMarker(28, p.x, p.y, p.z, 0, 0, 0, 0, 0, 0, 0.6, 0.6, 0.6, 15, 90, 255, 200, false, false, 2, false, nil, nil, false)
            end

            -- aide à l'écran
            SetTextFont(4); SetTextScale(0.0, 0.42); SetTextColour(255, 255, 255, 230); SetTextOutline()
            BeginTextCommandDisplayText('STRING')
            AddTextComponentSubstringPlayerName(("Zone %d km/h : ~b~%d point(s)~s~   [E] point   [X] retirer   /limitezone save"):format(edit.speed, #pts))
            EndTextCommandDisplayText(0.015, 0.72)
            Wait(0)
        end
    end)
end)

-- Murs des zones existantes (/limitezone show)
CreateThread(function()
    while true do
        if showZones and #zones > 0 then
            local c = GetEntityCoords(PlayerPedId())
            for _, z in ipairs(zones) do
                local pts, n = z.points, #z.points
                for i = 1, n do
                    local a, b = pts[i], pts[(i % n) + 1]
                    if near(a, c) or near(b, c) then drawWall(a, b, 10, 42, 140, 60) end
                end
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- ====== Bridage de la vitesse ======
-- limite de la zone où se trouve le véhicule (la plus basse si plusieurs), nil = hors zone = aucune limite
local function currentLimit(coords)
    local limit = nil
    for _, z in ipairs(zones) do
        if (not limit or z.speed < limit) and inside(z.points, coords.x, coords.y) then limit = z.speed end
    end
    return limit
end

local function isLimitedVehicle(veh)
    local model = GetEntityModel(veh)
    if exemptModels[model] then return false end
    if not (IsThisModelACar(model) or IsThisModelABike(model) or IsThisModelAQuadbike(model)) then return false end -- pas les avions, bateaux, vélos...
    if GetVehicleClass(veh) == 18 then -- véhicules d'urgence
        if Config.Exempt.emergencyClass then return false end
        if Config.Exempt.emergencyWithSiren and IsVehicleSirenOn(veh) then return false end
    end
    return true
end

-- Blocage de la vitesse : le véhicule ne peut pas dépasser la limite de la zone
local function applyCap(veh, ms)
    SetVehicleMaxSpeed(veh, ms)
    SetEntityMaxSpeed(veh, ms)
end

local function resetMax(veh)
    if DoesEntityExist(veh) then
        SetVehicleMaxSpeed(veh, 500.0) -- plafond très haut = aucune limite
        SetEntityMaxSpeed(veh, 500.0)
    end
end

-- limite actuelle du conducteur (mise à jour toutes les 250 ms)
local activeVeh, activeLimit = nil, nil

CreateThread(function()
    local lastNotified = nil
    while true do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)

        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            local limit = isLimitedVehicle(veh) and currentLimit(GetEntityCoords(veh)) or nil
            if limit then
                applyCap(veh, limit / 3.6) -- km/h -> m/s, réappliqué en continu
                if Config.Notify and limit ~= lastNotified then
                    notify(("Vous entrez dans une zone limitée à ~b~%d km/h~s~."):format(limit))
                end
            elseif activeLimit then
                resetMax(veh)
                if Config.Notify and lastNotified then
                    notify(("Vous quittez la zone limitée à ~b~%d km/h~s~."):format(lastNotified))
                end
            end
            lastNotified = limit
            activeVeh, activeLimit = veh, limit
            Wait(250)
        else
            if activeVeh and activeLimit then resetMax(activeVeh) end
            activeVeh, activeLimit, lastNotified = nil, nil, nil
            Wait(1000)
        end
    end
end)

TriggerEvent('chat:addSuggestion', '/limitezone', 'Limitations de vitesse (admin)', {
    { name = 'action', help = 'create, save, cancel, undo, remove, list, show' },
    { name = 'vitesse', help = 'km/h (create)' },
    { name = 'nom', help = 'nom de la zone (create)' },
})
