local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

Ryze = {}
ESX = exports['es_extended']:getSharedObject()

Citizen.CreateThread(function()
    while not ESX do
        Citizen.Wait(100)
    end
    Citizen.Wait(1000)

    -- ParislifeRP : au démarrage, le joueur n'est pas forcément encore chargé
    -- (connexion, création de personnage) -> pas de job tant que ESX n'a pas fini.
    -- Dans ce cas, esx:playerLoaded (plus bas) prendra le relais.
    local playerData = ESX.GetPlayerData()
    if not (playerData and playerData.job and playerData.job.name) then return end

    Ryze:LoadBlips()
    loadJobMarkers(playerData.job.name)
end)

RegisterNetEvent('esx:playerLoaded', function(playerData, jobData)
    Wait(5000)

    Ryze:LoadBlips()
    if playerData and playerData.job then
        loadJobMarkers(playerData.job.name)
    end
end)

RegisterNetEvent('esx:setJob', function(jobData)
    Wait(5000)

    Ryze:LoadBlips()
    if jobData and jobData.name then
        loadJobMarkers(jobData.name)
    end
end)