Core.RegisterModule("bmx", "server")

InBMX = {}

ESX.RegisterUsableItem('bmx', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        TriggerClientEvent('bmx:use', source)
    else
        print("Erreur : impossible de trouver le joueur source.")
    end
end)

RegisterServerEvent("bmx:sortirbmx", function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer and InBMX[source] then
        xPlayer.addInventoryItem('bmx', 1)
        InBMX[source] = false
    else
        print("Erreur : impossible de trouver le joueur source.")
    end
end)

RegisterServerEvent('bmx:removeBMX', function()
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer and not InBMX[source] then
        xPlayer.removeInventoryItem('bmx', 1)
        InBMX[source] = true
    else
        print("Erreur : impossible de trouver le joueur source.")
    end
end)