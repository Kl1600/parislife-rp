local takingHostage, takenHostage = {}, {}
local carrying, carried = {}, {}

local function log(info)
	print(info)
end

local function getCoords(player)
	local coords = nil
	if player ~= nil then
		local ped = GetPlayerPed(player)
		if ped ~= nil then
			coords = GetEntityCoords(ped)
		end
	end
	return coords
end

local function getName(player)
	local name = nil
	if player ~= nil then
		name = GetPlayerName(player)
	end
	return name
end

RegisterServerEvent("TakeHostage:sync")
AddEventHandler("TakeHostage:sync", function(target)
	local src = source -- The agressor
	local hostage = target -- The hostage

	if src ~= nil and hostage ~= nil and hostage ~= -1 then
		local srcName = getName(src)
		if srcName ~= nil then
			local srcCoords, tgtCoords = getCoords(src), getCoords(hostage)
			if srcCoords ~= nil and tgtCoords ~= nil then
				local dist = #(srcCoords - tgtCoords)
				if dist <= 5.0 then
					TriggerClientEvent("TakeHostage:syncTarget", hostage, src)
					takingHostage[src] = hostage
					takenHostage[hostage] = src
					TriggerClientEvent("TakeHostage:agressorStart", src, hostage)
				else
					log('^2TakeHostage: ^1' .. srcName .. '[' .. tonumber(src) .. ']^0 is attempting to exploit the event "sync"! Their distance is ^1' .. dist .. '^0.')
				end
			end
		end
	end
end)

RegisterServerEvent("TakeHostage:releaseHostage")
AddEventHandler("TakeHostage:releaseHostage", function(target)
	local src = source
	if src ~= nil and target ~= nil and target ~= -1 then
		local srcCoords, tgtCoords = getCoords(src), getCoords(target)
		if srcCoords ~= nil and tgtCoords ~= nil then
			local dist = #(srcCoords - tgtCoords)
			if dist <= 5.0 then
				TriggerClientEvent("TakeHostage:releaseHostage", target, src)
				takingHostage[src] = nil
				takenHostage[target] = nil
			end
		end
	end
end)

RegisterServerEvent("TakeHostage:killHostage")
AddEventHandler("TakeHostage:killHostage", function(target)
	local src = source
	if src ~= nil and target ~= nil and target ~= -1 then
		local srcCoords, tgtCoords = getCoords(src), getCoords(target)
		if srcCoords ~= nil and tgtCoords ~= nil then
			local dist = #(srcCoords - tgtCoords)
			if dist <= 5.0 then
				TriggerClientEvent("TakeHostage:killHostage", target, src)
				takingHostage[src] = nil
				takenHostage[target] = nil
			end
		end
	end
end)

RegisterServerEvent("TakeHostage:stop")
AddEventHandler("TakeHostage:stop", function(target)
	local src = source
	if src ~= nil and target ~= nil and target ~= -1 then
		if takingHostage[src] then
			TriggerClientEvent("TakeHostage:cl_stop", target)
			takingHostage[src] = nil
			takenHostage[target] = nil
		elseif takenHostage[src] then
			TriggerClientEvent("TakeHostage:cl_stop", target)
			takenHostage[src] = nil
			takingHostage[target] = nil
		end
	end
end)

-- ========================
--     CARRY PEOPLE
-- ========================

RegisterServerEvent("CarryPeople:request")
AddEventHandler("CarryPeople:request", function(targetSrc)
	local src = source
	if src ~= nil and targetSrc ~= nil and targetSrc ~= -1 then
		local srcName = getName(src)
		if srcName ~= nil then
			local srcCoords, tgtCoords = getCoords(src), getCoords(targetSrc)
			if srcCoords ~= nil and tgtCoords ~= nil then
				local dist = #(srcCoords - tgtCoords)
				if dist <= 5.0 then
					-- ParislifeRP : plus de demande d'accord, le port démarre directement
					if carrying[src] or carried[src] or carrying[targetSrc] or carried[targetSrc] then
						TriggerClientEvent('prlf_discordrpc:notify', src, "Cette personne est déjà portée.")
						return
					end
					carrying[src] = targetSrc
					carried[targetSrc] = src
					TriggerClientEvent("CarryPeople:startSource", src, targetSrc)
					TriggerClientEvent("CarryPeople:syncTarget", targetSrc, src)
					TriggerClientEvent('prlf_discordrpc:notify', src, "Vous portez la personne. Refaites /porter pour la poser.")
					TriggerClientEvent('prlf_discordrpc:notify', targetSrc, "Quelqu'un vous porte.")
				else
					log('^2CarryPeople: ^1' .. srcName .. '[' .. tonumber(src) .. ']^0 is attempting to exploit the event "request"! Their distance is ^1' .. dist .. '^0.')
				end
			end
		end
	end
end)

RegisterServerEvent("CarryPeople:accept")
AddEventHandler("CarryPeople:accept", function(carrierSrc)
	local src = source -- The person being carried (target who accepted)
	if src ~= nil and carrierSrc ~= nil and carrierSrc ~= -1 then
		local srcName = getName(src)
		if srcName ~= nil then
			local srcCoords, carrierCoords = getCoords(src), getCoords(carrierSrc)
			if srcCoords ~= nil and carrierCoords ~= nil then
				local dist = #(srcCoords - carrierCoords)
				if dist <= 5.0 then
					carrying[carrierSrc] = src
					carried[src] = carrierSrc
					TriggerClientEvent("CarryPeople:startSource", carrierSrc, src)
					TriggerClientEvent("CarryPeople:syncTarget", src, carrierSrc)
				else
					log('^2CarryPeople: ^1' .. srcName .. '[' .. tonumber(src) .. ']^0 is attempting to exploit the event "accept"! Their distance is ^1' .. dist .. '^0.')
				end
			end
		end
	end
end)

RegisterServerEvent("CarryPeople:refuse")
AddEventHandler("CarryPeople:refuse", function(carrierSrc)
	TriggerClientEvent('prlf_discordrpc:notify', carrierSrc, "~r~La personne a refusé d'être portée.")
end)

RegisterServerEvent("CarryPeople:stop")
AddEventHandler("CarryPeople:stop", function(targetSrc)
	local source = source
	if carrying[source] then
		TriggerClientEvent("CarryPeople:cl_stop", targetSrc)
		carrying[source] = nil
		carried[targetSrc] = nil
	elseif carried[source] then
		TriggerClientEvent("CarryPeople:cl_stop", carried[source])
		carrying[carried[source]] = nil
		carried[source] = nil
	end
end)

AddEventHandler('playerDropped', function(reason)
	local src = source
	if src ~= nil then
		if takingHostage[src] then
			TriggerClientEvent("TakeHostage:cl_stop", takingHostage[src])
			takenHostage[takingHostage[src]] = nil
			takingHostage[src] = nil
		end
		if takenHostage[src] then
			TriggerClientEvent("TakeHostage:cl_stop", takenHostage[src])
			takingHostage[takenHostage[src]] = nil
			takenHostage[src] = nil
		end
		-- Carry cleanup
		if carrying[src] then
			TriggerClientEvent("CarryPeople:cl_stop", carrying[src])
			carried[carrying[src]] = nil
			carrying[src] = nil
		end
		if carried[src] then
			TriggerClientEvent("CarryPeople:cl_stop", carried[src])
			carrying[carried[src]] = nil
			carried[src] = nil
		end
	end
end)
