--SI VOUS VOULEZ FAIRE UN SYSTEME SOUS CACHE MERCI DE MODIFIER CECI!
function FETCH_FOURRIERE(source, vehType, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE owner = @owner AND Type = @Type AND `state` = @state', {
        ['@owner'] = xPlayer.identifier,
        ['@Type'] = vehType,
        ['@state'] = false
    }, function(data)
        cb(data)
    end)
end

function FETCH_VEHICLE_WITH_PLATE(vPlate, cb)
    MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE plate = @plate', {
        ['@plate'] = vPlate
    }, function(data)
        cb(data)
    end)
end

function UPDATE_STATE(state, vPlate)
    return MySQL.Async.fetchAll("UPDATE owned_vehicles SET state = @state WHERE plate = @plate",
        { ['@state'] = state, ['@plate'] = vPlate })
end

function UPDATE_VEHICLE(vData, vPlate)
    MySQL.Async.fetchAll('SELECT vehicle FROM owned_vehicles WHERE plate = @plate', {
        ['@plate'] = vPlate
    }, function(result)
        if not result or #result == 0 then return end

        local storedData = result[1].vehicle
        if not storedData or storedData == '' then return end

        local success, storedVehicle = pcall(json.decode, storedData)
        if not success or not storedVehicle then return end

        local success2, newVehicle = pcall(json.decode, vData)
        if not success2 or not newVehicle then return end

        local storedModel = tonumber(storedVehicle.model)
        local newModel    = tonumber(newVehicle.model)

        if storedModel and newModel and storedModel ~= newModel then
            print("===== Ryze Alerte =====")
            print(('[FourriereBuilder] ⚠️ SWAP BLOQUÉ ! Plaque: %s | Modèle BDD: %d | Modèle reçu: %d'):format(
                vPlate, storedModel, newModel
            ))
            print("========================")
            return
        end

        MySQL.Async.fetchAll("UPDATE owned_vehicles SET vehicle = @vehicle WHERE plate = @plate", {
            ['@vehicle'] = vData,
            ['@plate'] = vPlate
        })
    end)
end
