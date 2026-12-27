-- ==========================================================
--  Attaque de zone : véhicules interdits pour les participants
--  (Parislife RP)
-- ==========================================================

local Zones = {} -- [revId] = { center = vector3, radius = number }

local function toVec3(c)
    if type(c) == "vector3" then return c end
    return vector3((c.x or 0) + 0.0, (c.y or 0) + 0.0, (c.z or 0) + 0.0)
end

local function addZone(revId, data)
    if not Config.NoVehicle or not Config.NoVehicle.Enabled then return end
    if not data or not data.center then return end
    Zones[revId] = {
        center = toVec3(data.center),
        radius = (data.radius or (Config.Rev and Config.Rev.DefaultRadius) or 60.0) + 0.0,
    }
end

local function removeZone(revId)
    Zones[revId] = nil
end

-- Mêmes événements que le script d'attaque (on écoute en plus, sans rien modifier)
RegisterNetEvent("revendication:createZoneV2", addZone)
RegisterNetEvent("revendication:startGF", addZone)
RegisterNetEvent("revendication:removeZone", removeZone)
RegisterNetEvent("revendication:youEliminated", removeZone)

local function notify(msg)
    IllegalNotify(msg)
end

-- Distance horizontale (on ignore l'altitude : toits, ponts, mapping)
local function isInsideAnyZone(coords)
    local extra = Config.NoVehicle.ExtraRadius or 0.0
    for _, z in pairs(Zones) do
        local dx, dy = coords.x - z.center.x, coords.y - z.center.y
        if (dx * dx + dy * dy) <= (z.radius + extra) ^ 2 then
            return true
        end
    end
    return false
end

local function isAircraft(veh)
    local model = GetEntityModel(veh)
    return IsThisModelAHeli(model) or IsThisModelAPlane(model)
end

CreateThread(function()
    local lastWarn = 0
    while true do
        if next(Zones) == nil then
            Wait(1000)
        else
            local ped = PlayerPedId()
            local inside = isInsideAnyZone(GetEntityCoords(ped))

            if not inside then
                Wait(500)
            else
                Wait(0)

                -- Impossible de monter dans un véhicule dans la zone
                DisableControlAction(0, 23, true)  -- F / entrer dans un véhicule
                DisableControlAction(0, 75, true)  -- sortir/entrer (évite le spam)

                local veh = GetVehiclePedIsIn(ped, false)
                if veh ~= 0 then
                    local now = GetGameTimer()

                    if isAircraft(veh) and GetEntityHeightAboveGround(veh) > 3.0 then
                        -- Hélico/avion en vol : on n'éjecte pas (sinon chute mortelle)
                        if now - lastWarn > 3000 then
                            lastWarn = now
                            notify(Config.NoVehicle.AirMessage)
                        end
                    else
                        if now - lastWarn > 3000 then
                            lastWarn = now
                            notify(Config.NoVehicle.Message)
                        end

                        -- Seul le conducteur freine le véhicule
                        if GetPedInVehicleSeat(veh, -1) == ped then
                            BringVehicleToHalt(veh, 3.0, (Config.NoVehicle.StopSeconds or 2), false)
                        end

                        EnableControlAction(0, 75, true)
                        TaskLeaveVehicle(ped, veh, 0)
                        Wait((Config.NoVehicle.StopSeconds or 2) * 1000)

                        -- Si le joueur est encore dedans (bloqué), sortie forcée
                        if GetVehiclePedIsIn(ped, false) == veh then
                            TaskLeaveVehicle(ped, veh, 16)
                        end
                    end
                end
            end
        end
    end
end)
