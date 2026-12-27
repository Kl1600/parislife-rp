local config = require 'config'
local state = require 'client.state'
local utils = require 'client.utils'
local stations = lib.load 'data.stations'

local PROMPT_DISTANCE = 10.0

if config.showBlips == 2 then
	for station in pairs(stations) do utils.createBlip(station) end
end

if config.ox_target and config.showBlips ~= 1 then return end

-- Prompt NUI identique à PRLF_Loc (fond gris foncé, touche E bleue),
-- affiché simultanément sur chaque pompe à portée.
local promptsVisible = false

local function HideFuelPrompts()
	if promptsVisible then
		SendNUIMessage({ action = "hidePrompts" })
		promptsVisible = false
	end
end

local function ShowFuelPrompts(pumps)
	local prompts = {}

	for i = 1, #pumps do
		local pump = pumps[i]
		-- +3.0 pour passer juste au-dessus du prop (pompe + panneau lumineux).
		local onScreen, x, y = GetScreenCoordFromWorldCoord(pump.coords.x, pump.coords.y, pump.coords.z + 3.0)

		if onScreen then
			prompts[#prompts + 1] = {
				id = pump.id,
				x = x,
				y = y,
				key = "E",
				label = "Appuyer sur E pour faire le plein ou acheter un jerrican"
			}
		end
	end

	if #prompts == 0 then
		HideFuelPrompts()
		return
	end

	SendNUIMessage({ action = "showPrompts", prompts = prompts })
	promptsVisible = true
end

AddEventHandler('onResourceStop', function(resourceName)
	if GetCurrentResourceName() == resourceName then
		HideFuelPrompts()
	end
end)

---@param point CPoint
local function onEnterStation(point)
	if config.showBlips == 1 and not point.blip then
		point.blip = utils.createBlip(point.coords)
	end
end

---@param point CPoint
local function nearbyStation(point)
	if point.currentDistance > 15 then return end

	local pumps = point.pumps

	repeat
		local anyInRange = false
		local visiblePumps = {}
		local closestPump, closestDist = nil, 9999.0

		for i = 1, #pumps do
			local pump = pumps[i]
			local d = #(cache.coords - pump)

			if d <= PROMPT_DISTANCE then
				anyInRange = true
				visiblePumps[#visiblePumps + 1] = { id = i, coords = pump }

				if d < closestDist then
					closestDist = d
					closestPump = pump
				end
			end
		end

		if anyInRange then
			ShowFuelPrompts(visiblePumps)

			if closestPump and closestDist <= 3 then
				state.nearestPump = closestPump

				if cache.vehicle then
					DisplayHelpTextThisFrame('fuelLeaveVehicleText', false)
				end
			else
				state.nearestPump = nil
			end
		end

		Wait(0)
	until not anyInRange

	state.nearestPump = nil
	HideFuelPrompts()
end

---@param point CPoint
local function onExitStation(point)
	if point.blip then
		point.blip = RemoveBlip(point.blip)
	end
end

for station, pumps in pairs(stations) do
	lib.points.new({
		coords = station,
		distance = 60,
		onEnter = onEnterStation,
		onExit = onExitStation,
		nearby = nearbyStation,
		pumps = pumps,
	})
end
