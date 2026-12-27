ESX = exports['es_extended']:getSharedObject()

local freecamPlayers = {}

if FreeCam.Command.active then
    RegisterCommand(FreeCam.Command.name, function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)

        if FreeCam.Groups[xPlayer.getGroup()] then
            TriggerClientEvent('admin:toggleCamera', source, true)
        else
            TriggerClientEvent('admin:toggleCamera', source, false)
        end
    end, false)
end

RegisterNetEvent('admin:toggleCameraRequest')
AddEventHandler('admin:toggleCameraRequest', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if FreeCam.Groups[xPlayer.getGroup()] then
        TriggerClientEvent('admin:toggleCamera', src, true)
    else
        TriggerClientEvent('admin:toggleCamera', src, false)
    end
end)

RegisterNetEvent('admin:freecamState')
AddEventHandler('admin:freecamState', function(state)
    local src = source
    if state then
        freecamPlayers[src] = true
    else
        freecamPlayers[src] = nil
    end
    TriggerClientEvent('admin:updateFreecamMarkers', -1, freecamPlayers)
end)
