local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)



RegisterNetEvent('__pmc_callback:client')
AddEventHandler('__pmc_callback:client', function(eventName, ...)
	local p = promise.new()

	TriggerEvent(('c__pmc_callback:%s'):format(eventName), function(...)
		p:resolve({...})
	end, ...)

	local result = Citizen.Await(p)
	TriggerServerEvent(('__pmc_callback:server:%s'):format(eventName), table.unpack(result))
end)
PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
