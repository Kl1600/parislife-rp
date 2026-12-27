if not PRLF_Core.IsEnabled("garage") then return end

ESX = exports["es_extended"]:getSharedObject()

local AllowedJobs = {}

Citizen.CreateThread(function()
    for _, garage in ipairs(ConfigGarage.Garages) do
        if type(garage.job) == "table" then
            for _, j in ipairs(garage.job) do
                AllowedJobs[j] = true
            end
        else
            AllowedJobs[garage.job] = true
        end
    end
end)


local AllowedModels = {}

Citizen.CreateThread(function()
    for _, garage in ipairs(ConfigGarage.Garages) do
        for _, veh in ipairs(garage.vehicles) do
            AllowedModels[string.lower(veh.model)] = true
        end
    end
end)


RegisterNetEvent('PRLF_Garage:spawnVehicle')
AddEventHandler('PRLF_Garage:spawnVehicle', function(plate, modelName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer then return end

    local jobName = xPlayer.job.name
    if not AllowedJobs[jobName] then
        print(("[PRLF_Garage] ^1ANTI-CHEAT^0 : Joueur %s (ID:%d) a tenté de spawn un véhicule sans le bon job (%s)")
            :format(
                xPlayer.getName(), src, jobName))
        return
    end

    if not AllowedModels[string.lower(modelName)] then
        print(("[PRLF_Garage] ^1ANTI-CHEAT^0 : Joueur %s (ID:%d) a tenté de spawn un modèle non autorisé (%s)"):format(
            xPlayer.getName(), src, modelName))
        return
    end

    if GetResourceState('vConcessjob') == 'started' then
        exports.vConcessjob:RegisterKey(plate, src)
    end

    print(("[PRLF_Garage] ^2Spawn Vehicle Job^0 : %s (ID:%d, Job:%s) → %s [%s]"):format(
        xPlayer.getName(), src, jobName, modelName, plate))
end)
