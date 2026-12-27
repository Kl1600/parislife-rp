local IsServerSide = IsDuplicityVersion()

if not IsServerSide then
	ServerCallbacks = {}
	CurrentRequestId = 0
	function TriggerServerCallback(name, cb, ...)
		ServerCallbacks[CurrentRequestId] = cb

		TriggerServerEvent('WolfAdmin:triggerServerCallback', name, CurrentRequestId, ...)

		if CurrentRequestId < 65535 then
			CurrentRequestId = CurrentRequestId + 1
		else
			CurrentRequestId = 0
		end
	end

	RegisterNetEvent('WolfAdmin:serverCallback')
	AddEventHandler('WolfAdmin:serverCallback', function(requestId, ...)
		ServerCallbacks[requestId](...)
		ServerCallbacks[requestId] = nil
	end)
else
	ServerCallbacks = {}
	function RegisterServerCallback(name, cb)
		ServerCallbacks[name] = cb
	end

	function TriggerServerCallback(name, requestId, source, cb, ...)
		if ServerCallbacks[name] then
			ServerCallbacks[name](source, cb, ...)
		end
	end

	RegisterServerEvent('WolfAdmin:triggerServerCallback')
	AddEventHandler('WolfAdmin:triggerServerCallback', function(name, requestId, ...)
		local playerId = source
		TriggerServerCallback(name, requestId, playerId, function(...)
			TriggerLatentClientEvent('WolfAdmin:serverCallback', playerId, 500000, requestId, ...)
		end, ...)
	end)
end
