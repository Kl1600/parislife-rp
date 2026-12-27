RegisterServerEvent('animations:requestSynced')
AddEventHandler('animations:requestSynced', function(target)
    local requester = source
    local xPlayer = ESX.GetPlayerFromId(requester)

    local r_coords = GetEntityCoords(GetPlayerPed(requester))
    local t_coords = GetEntityCoords(GetPlayerPed(target))

    if #(r_coords - t_coords) > 5.0 then
        Debug:error('Player is too far to do this animation')
        return
    end

    TriggerClientEvent('animations:syncRequest', target, requester, xPlayer.getName())
end)


RegisterServerEvent('animations:syncAccepted')
AddEventHandler('animations:syncAccepted', function(requester)
    local _src = source

    if type(requester) ~= "number" or not ESX.GetPlayerFromId(requester) then
        Debug:error('Invalid requester ID: ' .. tostring(requester))
        return
    end

    local r_ped = GetPlayerPed(requester)
    local t_ped = GetPlayerPed(_src)

    if r_ped == 0 or t_ped == 0 then
        Debug:error('Player ped not found')
        return
    end

    local r_coords = GetEntityCoords(r_ped)
    local t_coords = GetEntityCoords(t_ped)

    if r_coords.x == 0.0 and r_coords.y == 0.0 or t_coords.x == 0.0 and t_coords.y == 0.0 then
        Debug:error('Invalid coords detected (0,0)')
        return
    end

    if #(r_coords - t_coords) > 5.0 then
        Debug:error('Player is too far to do this animation')
        return
    end

    TriggerClientEvent('animations:playSynced', _src, requester, 'Accepter')
    TriggerClientEvent('animations:playSynced', requester, _src, 'Requester')
end)