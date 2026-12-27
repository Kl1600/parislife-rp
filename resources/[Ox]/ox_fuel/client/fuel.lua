local config = require 'config'
local state = require 'client.state'
local utils = require 'client.utils'
local display = require 'client.display'
local fuel = {}

AddTextEntry('oxFuelCancelText', 'Appuyez sur ~INPUT_VEH_DUCK~ pour arrêter')

-- Remplace la barre ox_lib : joue l'animation, bloque les mêmes touches,
-- et s'arrête à la fin du temps, si keepGoing() devient faux, ou si le joueur appuie sur X.
-- Renvoie true si l'action est allée jusqu'au bout.
local function playAction(duration, dict, clip, keepGoing)
	lib.requestAnimDict(dict)
	TaskPlayAnim(cache.ped, dict, clip, 3.0, 1.0, -1, 49, 0, false, false, false)

	local endTime = GetGameTimer() + duration
	local completed = true

	while GetGameTimer() < endTime do
		if keepGoing and not keepGoing() then completed = false break end

		-- mêmes contrôles bloqués que la barre ox_lib (déplacement, véhicule, combat)
		DisableControlAction(0, 21, true)  DisableControlAction(0, 30, true)
		DisableControlAction(0, 31, true)  DisableControlAction(0, 36, true)
		DisableControlAction(0, 24, true)  DisableControlAction(0, 25, true)
		DisableControlAction(0, 23, true)  DisableControlAction(0, 75, true)
		DisablePlayerFiring(cache.playerId, true)

		DisplayHelpTextThisFrame('oxFuelCancelText', false)
		if IsDisabledControlJustPressed(0, 73) or IsControlJustPressed(0, 73) or IsEntityDead(cache.ped) then
			completed = false
			break
		end

		if not IsEntityPlayingAnim(cache.ped, dict, clip, 3) then
			TaskPlayAnim(cache.ped, dict, clip, 3.0, 1.0, -1, 49, 0, false, false, false)
		end

		Wait(0)
	end

	StopAnimTask(cache.ped, dict, clip, 1.0)
	RemoveAnimDict(dict)
	return completed
end

---@param vehState StateBag
---@param vehicle integer
---@param amount number
---@param replicate? boolean
function fuel.setFuel(vehState, vehicle, amount, replicate)
	if DoesEntityExist(vehicle) then
		amount = math.clamp(amount, 0, 100)

		SetVehicleFuelLevel(vehicle, amount)
		vehState:set('fuel', amount, replicate)
	end
end

function fuel.getPetrolCan(coords, refuel)
	TaskTurnPedToFaceCoord(cache.ped, coords.x, coords.y, coords.z, config.petrolCan.duration)
	Wait(500)

	state.isFueling = true
	local done = playAction(config.petrolCan.duration, 'timetable@gardener@filling_can', 'gar_ig_5_filling_can')
	state.isFueling = false

	if done then
		if refuel and exports.ox_inventory:GetItemCount('WEAPON_PETROLCAN') then
			return TriggerServerEvent('ox_fuel:fuelCan', true, config.petrolCan.refillPrice)
		end

		TriggerServerEvent('ox_fuel:fuelCan', false, config.petrolCan.price)
	end

	ClearPedTasks(cache.ped)
end

function fuel.startFueling(vehicle, isPump)
	local vehState = Entity(vehicle).state
	local fuelAmount = vehState.fuel or GetVehicleFuelLevel(vehicle)
	local duration = math.ceil((100 - fuelAmount) / config.refillValue) * config.refillTick
	local price, moneyAmount
	local durability = 0

	if 100 - fuelAmount < config.refillValue then
		return utils.notify(locale('tank_full'), 'error')
	end

	if isPump then
		price = 0
		moneyAmount = utils.getMoney()

		if config.priceTick > moneyAmount then
			return utils.notify(locale('not_enough_money', config.priceTick), 'error')
		end
	elseif not state.petrolCan then
		return utils.notify(locale('petrolcan_not_equipped'), 'error')
	elseif state.petrolCan.metadata.ammo <= config.durabilityTick then
		return utils.notify(locale('petrolcan_not_enough_fuel'), 'error')
	end

	state.isFueling = true

	-- Écran « Station essence » sur la pompe (comme le lpFuel de la base)
	-- (protégé : si l'écran plante, le plein continue normalement)
	local pump = isPump and display.findPump(GetEntityCoords(cache.ped), 5.0) or nil
	if pump and not pcall(display.start, pump, 0, fuelAmount) then pump = nil end

	TaskTurnPedToFaceEntity(cache.ped, vehicle, duration)
	Wait(500)

	CreateThread(function()
		playAction(duration,
			isPump and 'timetable@gardener@filling_can' or 'weapon@w_sp_jerrycan',
			isPump and 'gar_ig_5_filling_can' or 'fire',
			function() return state.isFueling end)

		state.isFueling = false
	end)

	while state.isFueling do
		if isPump then
			price += config.priceTick

			if price + config.priceTick >= moneyAmount then
				state.isFueling = false
			end
		elseif state.petrolCan then
			durability += config.durabilityTick

			if durability >= state.petrolCan.metadata.ammo then
				state.isFueling = false
				durability = state.petrolCan.metadata.ammo
				break
			end
		else
			break
		end

		fuelAmount += config.refillValue

		if fuelAmount >= 100 then
			state.isFueling = false
			fuelAmount = 100.0
		end

		if pump then pcall(display.update, price, fuelAmount) end

		Wait(config.refillTick)
	end

	state.isFueling = false -- arrête aussi l'animation si la boucle s'est interrompue
	ClearPedTasks(cache.ped)

	if pump then
		pcall(display.update, price, fuelAmount)
		pcall(display.stopAfter, 2500) -- laisse voir le total quelques secondes
	end

	if isPump then
		TriggerServerEvent('ox_fuel:pay', price, fuelAmount, NetworkGetNetworkIdFromEntity(vehicle))
	else
		TriggerServerEvent('ox_fuel:updateFuelCan', durability, NetworkGetNetworkIdFromEntity(vehicle), fuelAmount)
	end
end

return fuel
