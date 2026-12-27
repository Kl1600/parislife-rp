local config = require 'config'

if not config then return end

if config.versionCheck then lib.versionCheck('overextended/ox_fuel') end

local ox_inventory = exports.ox_inventory

local function setFuelState(netId, fuel)
	local vehicle = NetworkGetEntityFromNetworkId(netId)

	if vehicle == 0 or GetEntityType(vehicle) ~= 2 then
		return
	end

	local state = Entity(vehicle)?.state
	fuel = math.clamp(fuel, 0, 100)

	state:set('fuel', fuel, true)
end

ESX = exports.es_extended:getSharedObject()

-- Notifications dNotif Parislife (logo Paris)
local function notify(target, msg)
	TriggerClientEvent('dNotif:SendBrandNotif', target, msg, 5000, 'Station essence')
end
---@param playerId number
---@param amount number
---@return boolean?
local function defaultPaymentMethod(playerId, amount)
	local xPlayer = ESX.GetPlayerFromId(playerId)
	local bankAmount = xPlayer.getAccount('bank').money

	if bankAmount >= amount then
		xPlayer.removeAccountMoney('bank', amount)
		return true
	end

	notify(playerId, "~r~Il vous manque ~s~"..(amount - bankAmount).." €")
end

local payMoney = defaultPaymentMethod

exports('setPaymentMethod', function(fn)
	payMoney = fn or defaultPaymentMethod
end)

RegisterNetEvent('ox_fuel:pay', function(price, fuel, netid)
	assert(type(price) == 'number', ('Price expected a number, received %s'):format(type(price)))
	price = math.floor(price + 0.5) -- prix arrondi à l'euro (évite 92.399999 €)
	if price <= 0 then return end -- un prix négatif ajouterait de l'argent (triche)

	if not payMoney(source, price) then return end

	fuel = math.floor(fuel)
	setFuelState(netid, fuel)

	notify(source, "Plein effectué : ~g~"..price.." €~s~ débités de votre compte.")
end)

RegisterNetEvent('ox_fuel:fuelCan', function(hasCan)
	-- prix lu dans la config du serveur (jamais celui envoyé par le client)
	local price = hasCan and config.petrolCan.refillPrice or config.petrolCan.price
	if hasCan then
		local item = ox_inventory:GetCurrentWeapon(source)

		if not item or item.name ~= 'WEAPON_PETROLCAN' or not payMoney(source, price) then return end

		item.metadata.durability = 100
		item.metadata.ammo = 100

		ox_inventory:SetMetadata(source, item.slot, item.metadata)


		notify(source, "Jerrican rempli : ~g~"..price.." €~s~ débités.")
	else
		if not ox_inventory:CanCarryItem(source, 'WEAPON_PETROLCAN', 1) then
			return notify(source, "~r~Vous ne pouvez pas porter ce jerrican.")
		end

		if not payMoney(source, price) then return end

		ox_inventory:AddItem(source, 'WEAPON_PETROLCAN', 1)
		notify(source, "Jerrican acheté : ~g~"..price.." €~s~ débités.")
	end
end)

RegisterNetEvent('ox_fuel:updateFuelCan', function(durability, netid, fuel)
	local source = source
	local item = ox_inventory:GetCurrentWeapon(source)

	if item and durability > 0 then
		durability = math.floor(item.metadata.durability - durability)
		item.metadata.durability = durability
		item.metadata.ammo = durability

		ox_inventory:SetMetadata(source, item.slot, item.metadata)
		setFuelState(netid, fuel)
	end

	-- player is sus?
end)
