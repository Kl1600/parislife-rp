local trunkOccupants = {}

RegisterNetEvent('trunk:playerEntered')
AddEventHandler('trunk:playerEntered', function(vehicleNetId)
    local src = source
    if not vehicleNetId then return end

    for vNet, pSrc in pairs(trunkOccupants) do
        if pSrc == src then
            trunkOccupants[vNet] = nil
            break
        end
    end

    trunkOccupants[vehicleNetId] = src
end)

RegisterNetEvent('trunk:playerExited')
AddEventHandler('trunk:playerExited', function(vehicleNetId)
    local src = source
    if not vehicleNetId then return end

    if trunkOccupants[vehicleNetId] == src then
        trunkOccupants[vehicleNetId] = nil
    end
end)

lib.callback.register('trunk:isOccupied', function(source, vehicleNetId)
    if not vehicleNetId then return false end
    return trunkOccupants[vehicleNetId] ~= nil
end)

RegisterNetEvent('trunk:forcePlayerOut')
AddEventHandler('trunk:forcePlayerOut', function(vehicleNetId)
    local src = source
    if not vehicleNetId then return end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local policeJobs = {
        ['police'] = true,
        ['gn']     = true,
        ['pm']     = true,
    }

    if not policeJobs[xPlayer.job.name] then
        TriggerClientEvent('prlf_discordrpc:notify', src, "~r~Vous n'avez pas l'autorisation de faire ça.")
        return
    end

    local targetSrc = trunkOccupants[vehicleNetId]
    if not targetSrc then
        TriggerClientEvent('prlf_discordrpc:notify', src, "~r~Il n'y a personne dans ce coffre.")
        return
    end

    TriggerClientEvent('trunk:forceExit', targetSrc)

    trunkOccupants[vehicleNetId] = nil
end)

AddEventHandler('playerDropped', function()
    local src = source
    for vNet, pSrc in pairs(trunkOccupants) do
        if pSrc == src then
            trunkOccupants[vNet] = nil
            break
        end
    end
end)
