local pushing = {}
local beingpushed = {}

-- ParislifeRP : tout le monde peut pousser un véhicule (plus de restriction aux métiers mécano)
local MAX_PUSH_DISTANCE = 6.0 -- le joueur doit être à côté du véhicule qu'il pousse

lib.callback.register('OT_pushvehicle:startPushing', function(source, netid, direction)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end

    if netid == nil or direction == nil then return end
    if pushing[source] then return false end
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    -- sécurité : le véhicule doit exister et le joueur doit être juste à côté
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    local ped = GetPlayerPed(source)
    if ped == 0 or #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > MAX_PUSH_DISTANCE then return false end
    if beingpushed[netid] then return false end
    local owner = NetworkGetEntityOwner(vehicle)
    beingpushed[netid] = source
    pushing[source] = owner
    TriggerClientEvent('OT_pushvehicle:startMove', owner, netid, direction, NetworkGetNetworkIdFromEntity(GetPlayerPed(source)))
    return true
end)

RegisterNetEvent('OT_pushvehicle:stopPushing', function(netid)
    local src = source
    if not pushing[src] then return end
    TriggerClientEvent('OT_pushvehicle:stopMove', pushing[src])
    pushing[src] = nil
    beingpushed[netid] = nil
end)

RegisterNetEvent('OT_pushvehicle:startTurn', function(netid, direction)
    local src = source
    if not pushing[src] then return end
    TriggerClientEvent('OT_pushvehicle:startTurn', pushing[src], netid, direction)
end)

RegisterNetEvent('OT_pushvehicle:stopTurn', function(netid)
    local src = source
    if not pushing[src] then return end
    TriggerClientEvent('OT_pushvehicle:stopTurn', pushing[src], netid)
end)

RegisterNetEvent('OT_pushvehicle:updateOwner', function(netid, direction)
    local src = source
    if not beingpushed[netid] then return end
    if not pushing[beingpushed[netid]] then return end
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    local owner = NetworkGetEntityOwner(vehicle)
    pushing[beingpushed[netid]] = owner
    if not pushing[beingpushed[netid]] then return end
    TriggerClientEvent('OT_pushvehicle:startMove', owner, netid, direction)
end)

RegisterNetEvent('OT_pushvehicle:detach', function(netid)
    if not beingpushed[netid] then return end
    if not pushing[beingpushed[netid]] then return end
    TriggerClientEvent('OT_pushvehicle:detach', beingpushed[netid])
end)