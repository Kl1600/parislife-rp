local _ENV = PRLF2_Env('drugs') -- PRLF_Core2 : environnement isolé (PRLF_Drugs)
ESX = nil

Citizen.CreateThread(function()
	while ESX == nil do
		ESX = exports["es_extended"]:getSharedObject()
		Citizen.Wait(0)
	end
	TriggerServerEvent("drugsbuilder_requestDrugs")
	startMakerLoop()
end)

RegisterNetEvent("drugsbuilder_openMenu")
AddEventHandler("drugsbuilder_openMenu", function(drugs)
	if not menuOpened then openMenu(drugs) end
end)

RegisterNetEvent("drugsbuilder_updateDrugs")
AddEventHandler("drugsbuilder_updateDrugs", function(drugs)
	updateDrugs(drugs)
end)


PRLF2_Done('drugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
