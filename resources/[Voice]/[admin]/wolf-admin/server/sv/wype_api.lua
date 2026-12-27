-- =====================================================================
--  ParislifeRP : fonctions utilisées par PRLF_Wype (mélange légal / illégal)
--    exports['wolf-admin']:WypeJail(source, raison)   -> jail « jusqu'au wype »
--    exports['wolf-admin']:WypeClearJail(identifier)  -> lève ce jail (après wype / reset staff)
-- =====================================================================
local WYPE_MINUTES = 999999

function WolfAdmin_WypeJail(targetID, reason)
    targetID = tonumber(targetID)
    if not targetID or not GetPlayerName(targetID) then return false end
    local targetPlayer = Splayer:get(targetID)
    if not targetPlayer then return false end

    local jailTimeSeconds = WYPE_MINUTES * 60
    local serverTime = os.time()
    reason = reason or "Mélange légal / illégal : wype obligatoire"

    Splayer:addLog(targetID, "jail", {
        date = os.date("%Y-%m-%d %H:%M:%S"),
        reason = reason,
        temps = "jusqu'au wype",
        admin = "Système",
    })

    targetPlayer.jail_start = serverTime
    targetPlayer.jail_remaining = jailTimeSeconds
    targetPlayer.reason = reason
    targetPlayer.jail_admin = "Système"
    targetPlayer.jail_admin_grade = "Anti-mélange"
    targetPlayer.jail_end = serverTime + jailTimeSeconds
    targetPlayer.jail = true
    Splayer:update(targetID, targetPlayer)

    SetEntityCoords(GetPlayerPed(targetID), WolfAdmin.JailCoords.enter.x, WolfAdmin.JailCoords.enter.y, WolfAdmin.JailCoords.enter.z)
    TriggerClientEvent("WolfAdmin:TpPrison", targetID, jailTimeSeconds, WolfAdmin.JailCoords.enter, reason,
        targetPlayer.jail_end, serverTime, targetPlayer.jail_admin, targetPlayer.jail_admin_grade)
    return true
end
exports("WypeJail", WolfAdmin_WypeJail)

local function ClearJailData(data)
    data.jail = false
    data.jail_end = 0
    data.jail_remaining = 0
    data.reason = ""
    data.jail_admin = nil
    data.jail_admin_grade = nil
    data.jail_start = 0
end

function WolfAdmin_WypeClearJail(identifier)
    if not identifier then return end
    local data = player_data[identifier]
    if data then
        ClearJailData(data)
        Splayer:save(identifier)
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if xPlayer then
            TriggerClientEvent("WolfAdmin:unJail", xPlayer.source)
            SetEntityCoords(GetPlayerPed(xPlayer.source), WolfAdmin.JailCoords.out.x, WolfAdmin.JailCoords.out.y, WolfAdmin.JailCoords.out.z)
        end
    end
    -- et en base (au cas où le joueur est déconnecté)
    MySQL.update("UPDATE wolfadmin_players SET jail = 0, jail_start = 0, jail_end = 0, jail_remaining = 0, jail_reason = '' WHERE identifier = ?", { identifier })
end
exports("WypeClearJail", WolfAdmin_WypeClearJail)

-- Groupe wolf-admin d'un joueur (ex : "f" pour Fondateur) — utilisé pour les exceptions staff
exports("GetStaffGroup", function(src)
    local data = Splayer:get(tonumber(src) or src)
    return data and data.group or nil
end)
