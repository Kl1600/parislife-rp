local ESX = nil
local open = false
local currentHeadshot = nil

Citizen.CreateThread(function()
	while ESX == nil do
		ESX = exports["es_extended"]:getSharedObject()
		Citizen.Wait(0)
	end
end)

RegisterNetEvent('jsfour-idcard:open')
AddEventHandler('jsfour-idcard:open', function(data, type)
	open = true
	SendNUIMessage({
		action = "open",
		array  = data,
		type   = type
	})
end)

local Resolutions = {
	['1920x1080'] = { x = 0.777, y = 0.26, w = 0.07, h = 0.14 },
	['1366x768']  = { x = 0.686, y = 0.366, w = 0.086, h = 0.196 },
	['1360x768']  = { x = 0.685, y = 0.366, w = 0.087, h = 0.196 },
	['1600x900']  = { x = 0.732, y = 0.3122, w = 0.073, h = 0.168 },
	['1400x1050'] = { x = 0.694, y = 0.267, w = 0.083, h = 0.145 },
	['1440x900']  = { x = 0.702, y = 0.312, w = 0.082, h = 0.169 },
	['1680x1050'] = { x = 0.745, y = 0.268, w = 0.068, h = 0.1435 },
	['1280x720']  = { x = 0.665, y = 0.3905, w = 0.09, h = 0.2105 },
	['1280x768']  = { x = 0.665, y = 0.366, w = 0.091, h = 0.196 },
	['1280x800']  = { x = 0.665, y = 0.3515, w = 0.091, h = 0.1895 },
	['1280x960']  = { x = 0.665, y = 0.2925, w = 0.091, h = 0.1585 },
	['1280x1024'] = { x = 0.665, y = 0.2745, w = 0.091, h = 0.1475 },
	['1024x768']  = { x = 0.5810, y = 0.366, w = 0.115, h = 0.1965 },
	['800x600']   = { x = 0.4635, y = 0.4685, w = 0.1455, h = 0.251 },
	['1152x864']  = { x = 0.6275, y = 0.325, w = 0.1005, h = 0.175 },
	['1280x600']  = { x = 0.665, y = 0.468, w = 0.0905, h = 0.251 }
}

RegisterNetEvent('jsfour-idcard:shot')
AddEventHandler('jsfour-idcard:shot', function(playerID)
	local resX, resY = GetActiveScreenResolution()
	local key = resX .. 'x' .. resY
	local data = Resolutions[key]

	if not data then
		-- Fallback or simply return if resolution not supported/found
		-- using 1920x1080 default just in case
		data = { x = 0.777, y = 0.26, w = 0.07, h = 0.14 }
	end

	local playerPed = GetPlayerPed(GetPlayerFromServerId(playerID))

	-- Clean up previous headshot if existing
	if currentHeadshot then
		UnregisterPedheadshot(currentHeadshot)
		currentHeadshot = nil
	end

	currentHeadshot = RegisterPedheadshot(playerPed)

	while not IsPedheadshotReady(currentHeadshot) do
		Citizen.Wait(10)
	end

	local headshot = GetPedheadshotTxdString(currentHeadshot)

	-- Render thread
	Citizen.CreateThread(function()
		while open do
			Citizen.Wait(0) -- Smooth rendering
			DrawSprite(headshot, headshot, data.x, data.y, data.w, data.h, 0.0, 255, 255, 255, 1000)
		end

		-- Cleanup when loop exits
		if currentHeadshot then
			UnregisterPedheadshot(currentHeadshot)
			currentHeadshot = nil
		end
	end)
end)

-- Key events
Citizen.CreateThread(function()
	while true do
		local sleep = 1000
		if open then
			sleep = 0
			if IsControlJustReleased(0, 322) or IsControlJustReleased(0, 177) then
				SendNUIMessage({
					action = "close"
				})
				open = false
			end
		end
		Citizen.Wait(sleep)
	end
end)
