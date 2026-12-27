-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
LoopStarted, BreakLoop, InVehicle, DisableKeys = nil, nil, nil, nil, {}

AddEventHandler('wasabi_bridge:onPlayerSpawn', function()
	while not wsb?.playerLoaded do Wait(1000) end
	Wait(5500) -- For slow PCs?
	local checkInjuryTime = lib.callback.await('wasabi_crutch:checkInjuryTime', 100)
	if checkInjuryTime and checkInjuryTime?.crutch and not LoopStarted then
		TriggerEvent('wasabi_crutch:giveCrutch', checkInjuryTime.time)
	elseif checkInjuryTime and checkInjuryTime?.chair and not LoopStarted then
		TriggerEvent('wasabi_crutch:giveChair', checkInjuryTime.time)
	end
end)

RegisterNetEvent('wasabi_bridge:onPlayerDeath', function()
	if Config.disableOnDeath.crutch then
		TriggerServerEvent('wasabi_crutch:updateCrutch', false, cache.serverId)
	end
	if Config.disableOnDeath.wheelchair then
		TriggerServerEvent('wasabi_crutch:updateChair', false, cache.serverId)
	end
end)

lib.onCache('vehicle', function(vehicle)
    InVehicle = vehicle
end)

RegisterNetEvent('wasabi_crutch:giveCrutch', function(time)
	StartCrutchLoop(time)
end)

RegisterNetEvent('wasabi_crutch:giveChair', function(time)
	StartChairLoop(time)
end)

RegisterNetEvent('wasabi_crutch:breakLoop', function()
	if not LoopStarted then return end
	BreakLoop = true
end)

RegisterNetEvent('wasabi_crutch:givePlayerCrutch', function(item)
	if Config.jobRequirement.enabled then
		local found
		for i=1, #Config.jobRequirement.jobs do
			if wsb.hasGroup(Config.jobRequirement.jobs[i]) then
				found = true
				break
			end
		end
		if not found then
			TriggerEvent('wasabi_bridge:notify', Strings.not_authorized, Strings.not_authorized_desc, 'error')
		else
			OpenCrutchMenu(item)
		end
	else
		OpenCrutchMenu(item)
	end
end)

RegisterNetEvent('wasabi_crutch:givePlayerChair', function(item)
	if Config.jobRequirement.enabled then
		local found
		for i=1, #Config.jobRequirement.jobs do
			if wsb.hasGroup(Config.jobRequirement.jobs[i]) then
				found = true
				break
			end
		end
		if not found then
			TriggerEvent('wasabi_bridge:notify', Strings.not_authorized, Strings.not_authorized_desc, 'error')
		else
			OpenChairMenu(item)
		end
	else
		OpenChairMenu(item)
	end
end)

-- ParislifeRP : pas de conduite avec des béquilles ou en fauteuil roulant.
-- Le fauteuil roulant lui-même reste bien sûr utilisable ; passager autorisé.
local WHEELCHAIR_MODEL = `iak_wheelchair`
local LeavingVehicle = false

function BlockDriving(title, message)
	if not Config.blockDriving then return end
	local veh = GetVehiclePedIsIn(cache.ped, false)
	if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= cache.ped then return end
	if GetEntityModel(veh) == WHEELCHAIR_MODEL then return end

	DisableControlAction(0, 71, true) -- accélérer
	DisableControlAction(0, 72, true) -- freiner / reculer
	if not LeavingVehicle then
		LeavingVehicle = true
		TriggerEvent('wasabi_bridge:notify', title, message, 'error')
		TaskLeaveVehicle(cache.ped, veh, 0)
		SetTimeout(3000, function() LeavingVehicle = false end)
	end
end

CreateThread(function()
	while true do
		local sleep = 1500
		if DisableKeys?.crutch then
			sleep = 0
			DisableControlAction(0, 21, true) -- courir
			DisableControlAction(0, 22, true) -- sauter
			BlockDriving('Béquilles', 'Vous ne pouvez pas conduire avec des béquilles.')
			DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
			DisablePlayerFiring(cache.playerId, true)
		end
		if DisableKeys?.chair then
			sleep = 0
			BlockDriving('Fauteuil roulant', 'Vous ne pouvez pas conduire en fauteuil roulant.')
			DisableControlAction(0, 75, true)
			DisableControlAction(27, 75, true)
			DisablePlayerFiring(cache.playerId, true)
		end
		Wait(sleep)
	end
end)


-- ParislifeRP : en zone gunfight, pas de béquilles ni de fauteuil roulant
CreateThread(function()
	while true do
		if LocalPlayer.state.inGunfight and (IsCrutchActive or IsWheelchairActive) then
			if IsCrutchActive then
				TriggerServerEvent('wasabi_crutch:updateCrutch', false, cache.serverId)
			end
			if IsWheelchairActive then
				TriggerServerEvent('wasabi_crutch:updateChair', false, cache.serverId)
			end
			Wait(3000)
		end
		Wait(1000)
	end
end)
