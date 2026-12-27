-- =====================================================================
--  ParislifeRP : bouton « Braquer » de « Mes missions » (menu illégal)
--  Place un point GPS sur le lieu de la mission le plus proche.
--  Appel (depuis la ressource du menu) : TriggerEvent('prlf:missions:gps', label, gps)
-- =====================================================================
local ATM_MODELS = { `prop_fleeca_atm`, `prop_atm_01`, `prop_atm_02`, `prop_atm_03` }

local function notify(msg)
    PRLF_Notify({ title = 'Mes missions', description = msg })
end

local function nearestAtm()
    local pos = GetEntityCoords(PlayerPedId())
    local models = {}
    for _, m in ipairs(ATM_MODELS) do models[m] = true end
    if AtmRobbery and AtmRobbery.AtmModels then
        for _, m in ipairs(AtmRobbery.AtmModels) do models[joaat(m)] = true end
    end
    local best, bestDist
    for _, obj in ipairs(GetGamePool('CObject')) do
        if models[GetEntityModel(obj)] then
            local c = GetEntityCoords(obj)
            local d = #(pos - c)
            if not bestDist or d < bestDist then best, bestDist = c, d end
        end
    end
    return best
end

local function nearestPoint(points)
    local pos = GetEntityCoords(PlayerPedId())
    local best, bestDist
    for _, p in ipairs(points or {}) do
        local c = vector3(p.x, p.y, p.z)
        local d = #(pos - c)
        if not bestDist or d < bestDist then best, bestDist = c, d end
    end
    return best
end

AddEventHandler('prlf:missions:gps', function(label, gps)
    if type(gps) ~= 'table' then return end
    local target
    if gps.kind == 'nearestAtm' then
        target = nearestAtm()
        if not target then
            return notify("~r~Aucun distributeur repéré autour de toi.~s~ Rapproche-toi de la ville et réessaie.")
        end
    else
        target = nearestPoint(gps.points)
        if not target then
            return notify("~r~Aucun lieu disponible pour cette mission en ce moment.")
        end
    end
    SetNewWaypoint(target.x, target.y)
    PlaySoundFrontend(-1, 'WAYPOINT_SET', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    notify(('~b~%s~s~ : le point GPS a été placé sur ta carte.'):format(gps.label or label or 'Mission'))
end)
