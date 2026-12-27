Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Citizen.Wait(10)
    end

    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end

    ESX.PlayerData = ESX.GetPlayerData()
end)

-- Pont pour déclencher une notif dNotif depuis le serveur (dNotif n'a pas
-- de code serveur, seulement des exports côté client).
RegisterNetEvent('vconcessjob:dNotifIcon')
AddEventHandler('vconcessjob:dNotifIcon', function(message, icon, time, color)
    ConcessNotify(message)
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	ESX.PlayerData.job = job
end)