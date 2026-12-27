RegisterCommand("car", function(src, args)
    if not (staffOnline and staffOnline[src]) then return end
    local name = args[1]; if not name then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /car <model>")
        return
    end

    local ped = GetPlayerPed(src); if ped == 0 then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur introuvable.")
        return
    end

    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local hash = tonumber(name) or joaat(name)

    ESX.OneSync.SpawnVehicle(hash, coords, heading, {}, function(netId)
        if not netId then
            TriggerClientEvent('WolfAdmin:notify', src,
                ("~r~Échec du spawn (modèle/DLC ?) : ~w~%s"):format(name))
            return
        end
        local veh = NetworkGetEntityFromNetworkId(netId)
        if not DoesEntityExist(veh) then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Échec du spawn (entité nulle).")
            return
        end

        SetPedIntoVehicle(ped, veh, -1)
        SetVehicleNumberPlateText(veh, ("STAFF%03d"):format(math.random(0, 999)))
        TriggerClientEvent('WolfAdmin:notify', src, "~g~Véhicule spawné !")
    end)
end)
