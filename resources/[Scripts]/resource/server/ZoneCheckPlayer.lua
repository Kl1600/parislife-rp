function ZoneCheckPlayer(revId)
    local r = revendication[revId]
    if not r or r.closed then return {}, "not_enough", {} end

    local MIN_PER_GROUP, MAX_PER_GROUP = 5, 15
    local zone                         = r.zone
    local groupMap                     = r.group or {} -- [jobName] = {}

    local cx, cy, cz                   = zone.x + 0.0, zone.y + 0.0, zone.z + 0.0

    local eligibleByGroup              = {}
    for jobName, _ in pairs(groupMap) do
        eligibleByGroup[jobName] = {}
    end

    for _, playerId in ipairs(ESX.GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer and groupMap[xPlayer[Config.SelectedJob].name] ~= nil then
            local ped = GetPlayerPed(playerId)
            if ped ~= 0 then
                local c = GetEntityCoords(ped)
                local distance = #(vec3(c.x, c.y, c.z) - vec3(cx, cy, cz))
                if distance <= zone.radius * 2 then
                    local dx, dy, dz = c.x - cx, c.y - cy, c.z - cz
                    local d2 = dx * dx + dy * dy + dz * dz
                    table.insert(eligibleByGroup[xPlayer[Config.SelectedJob].name], { id = playerId, dist2 = d2 })
                end
            end
        end
    end

    local selected = {} -- map [playerId] = true
    local counts   = {} -- détails par groupe
    local ok       = true

    for jobName, list in pairs(eligibleByGroup) do
        table.sort(list, function(a, b) return a.dist2 < b.dist2 end)

        local total         = #list
        local selectedCount = math.min(total, MAX_PER_GROUP)

        -- Si on a moins que le minimum requis
        --[[         if total < MIN_PER_GROUP then
            ok = false
        end
 ]]
        for i = 1, selectedCount do
            selected[list[i].id] = true
        end

        counts[jobName] = {
            total    = total,        -- dans la zone (tous)
            selected = selectedCount -- retenus (cap à 15)
        }
    end

    return selected, (ok and "ok" or "not_enough"), counts
end
