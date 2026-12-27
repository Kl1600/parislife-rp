local _ENV = PRLF2_Env('prlfcontext') -- PRLF_Core2 : environnement isolé (PRLF_Context)
-- Le client demande s'il est staff (pour afficher le sous-menu Admin). Les commandes
-- /revive et /heal vérifient de toute façon leurs propres droits.
RegisterNetEvent('prlf_context:isStaff', function()
    local src = source
    TriggerClientEvent('prlf_context:isStaff', src, IsPlayerAceAllowed(src, ContextCfg.StaffAce))
end)

-- Ouvrir/fermer une portière d'un véhicule qu'on ne contrôle pas : on relaie au propriétaire
RegisterNetEvent('prlf_context:toggleDoor', function(netId, door)
    local src = source
    door = tonumber(door)
    if not door or door < 0 or door > 5 then return end
    local veh = NetworkGetEntityFromNetworkId(netId)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(veh)) > 8.0 then return end
    local owner = NetworkGetEntityOwner(veh)
    if owner and owner > 0 then TriggerClientEvent('prlf_context:toggleDoor', owner, netId, door) end
end)

PRLF2_Done('prlfcontext') -- PRLF_Core2 : fichier chargé jusqu'au bout
