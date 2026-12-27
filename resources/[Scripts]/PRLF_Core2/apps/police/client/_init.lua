local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
ESX = exports["es_extended"]:getSharedObject()

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
    end
    if ESX.IsPlayerLoaded() then
      ESX.PlayerData = ESX.GetPlayerData()
    end

    CreateBlipsSystem()


end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
  CreateBlipsSystem()
end)


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	ESX.PlayerData.job = job
  CreateBlipsSystem()
end)

function CreateBlipsSystem()
  return
end

Citizen.CreateThread(function()
  if Config.Jobs then
    for k,v in pairs(Config.Jobs) do
      if v.blips then
        local dataBlips = v.blips
        local blip = AddBlipForCoord(dataBlips.Position)

        SetBlipSprite (blip, dataBlips.Sprite)
        SetBlipScale  (blip, dataBlips.Scale)
        SetBlipColour (blip, dataBlips.Colour)
        SetBlipAsShortRange(blip, true)

        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(dataBlips.Name)
        EndTextCommandSetBlipName(blip)
      end
    end
  end
end)



PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
