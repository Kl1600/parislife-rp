local ESX = exports.es_extended:getSharedObject()
local propsList = {}

Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports.es_extended:getSharedObject()
        Citizen.Wait(100)
    end

    local policeCat = RF5.Props["POLICE/GN 👮"]
    if policeCat and policeCat.data then
        for _, v in pairs(policeCat.data) do
            if v.prop then
                propsList[GetHashKey(v.prop)] = true
                propsList[v.prop] = true
            end
        end
    end

    local emsCat = RF5.Props["EMS 👨‍🚒👩‍🚒"]
    if emsCat and emsCat.data then
        for _, v in pairs(emsCat.data) do
            if v.prop then
                propsList[GetHashKey(v.prop)] = true
                propsList[v.prop] = true
            end
        end
    end

    local models = {}
    for k, v in pairs(propsList) do
        table.insert(models, k)
    end

    exports.ox_target:addModel(models, {
        {
            name = 'ryze_delete_prop',
            label = 'Supprimer le prop',
            icon = 'fa-solid fa-trash',
            distance = 2.0,
            canInteract = function(entity, distance, coords, name, bone)
                local playerData = ESX.GetPlayerData()
                if playerData and playerData.job then
                    local job = playerData.job.name
                    return job == 'police' or job == 'gn' or job == 'municipale'
                        or job == 'ambulance' or job == 'pompier'
                end
                return false
            end,
            onSelect = function(data)
                local entity = data.entity
                if DoesEntityExist(entity) then
                    SetEntityAsMissionEntity(entity, false, true)
                    DeleteEntity(entity)

                    local netId = NetworkGetNetworkIdFromEntity(entity)
                    if netId and netId > 0 then
                        TriggerServerEvent("ryze:deletePropTarget", netId)
                    end
                end
            end
        }
    })
end)
