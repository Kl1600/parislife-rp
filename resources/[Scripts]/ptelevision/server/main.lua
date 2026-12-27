local Televisions = {}
local Channels = {}
ESX = exports.es_extended:getSharedObject()

-- Fonction pour gérer la télévision
function SetTelevision(coords, key, value, update)
    local index, data = GetTelevision(coords)
    
    -- Vérification et création d'un index unique
    if not index then 
        index = os.time()
        while Televisions[index] do 
            index = index + 1
        end
        Televisions[index] = {coords = coords, update_time = os.time()}
    end
    
    -- Mise à jour des données
    Televisions[index][key] = value
    Televisions[index].update_time = os.time()

    -- Synchronisation client si nécessaire
    if update then
        TriggerClientEvent("ptelevision:event", -1, Televisions, index, key, value)
    end
    return index
end

-- Gestion des chaînes de télévision
function SetChannel(source, data)
    if data then 
        for k, v in pairs(Channels) do 
            if v.source == source then 
                return -- Évite les doublons
            end
        end
        local index = #Channels + 1
        Channels[index] = data
        Channels[index].source = source
        TriggerClientEvent("ptelevision:broadcast", -1, Channels, index)
    else
        for k, v in pairs(Channels) do 
            if v.source == source then 
                Channels[k] = nil
                TriggerClientEvent("ptelevision:broadcast", -1, Channels, k)
                return
            end
        end
    end
end

-- Synchronisation des télévisions pour un client spécifique
RegisterNetEvent("ptelevision:requestSync", function(coords) 
    local _source = source
    local index, data = GetTelevision(coords)
    TriggerClientEvent("ptelevision:requestSync", _source, coords, {current_time = os.time()})
end)

-- Gestion des interactions avec la TV
RegisterNetEvent("ptelevision:event", function(data, key, value) 
    local _source = source
    Config.Events.ScreenInteract(_source, data, key, value, function()
        SetTelevision(data.coords, key, value, true)
    end)
end)

-- Gestion de la diffusion de chaînes
RegisterNetEvent("ptelevision:broadcast", function(data)
    local _source = source
    Config.Events.Broadcast(_source, data, function()
        SetChannel(_source, data)
    end)
end)

-- Mise à jour de toutes les télévisions et chaînes
RegisterNetEvent("ptelevision:requestUpdate", function()
    local _source = source
    TriggerClientEvent("ptelevision:requestUpdate", _source, {
        Televisions = Televisions,
        Channels = Channels
    })
end)

-- Suppression des chaînes quand un joueur quitte
AddEventHandler('playerDropped', function(reason)
    local _source = source
    SetChannel(_source, nil)
end)

-- Optimisation de la suppression des boombox dans les inventaires
RegisterCommand("deleteBoomboxCouille", function(source)
    local xPlayers = ESX.GetPlayers()
    for _, playerId in ipairs(xPlayers) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
            local item = exports.ox_inventory:GetItem(xPlayer.source, 'boombox')
            if item and item.count >= 1 then
                xPlayer.removeInventoryItem("boombox", item.count)
            end
        end
    end
end)
