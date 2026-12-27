
ESX = nil
local Vehicles

local VehiclesInShop = {}

ESX = exports["es_extended"]:getSharedObject()

RegisterServerEvent('fpwn_customs:refreshOwnedVehicle')
AddEventHandler('fpwn_customs:refreshOwnedVehicle', function(vehicleProps)
	local xPlayer = ESX.GetPlayerFromId(source)

	MySQL.Async.fetchAll('SELECT vehicle FROM owned_vehicles WHERE plate = @plate', {
		['@plate'] = vehicleProps.plate
	}, function(result)
		if result[1] then
			local vehicle = json.decode(result[1].vehicle)

			if vehicleProps.model == vehicle.model then
				MySQL.Async.execute('UPDATE owned_vehicles SET vehicle = @vehicle WHERE plate = @plate', {
					['@plate'] = vehicleProps.plate,
					['@vehicle'] = json.encode(vehicleProps)
				})
			else
				print(('fpwn_customs: %s attempted to upgrade vehicle with mismatching vehicle model!'):format(xPlayer.identifier))
			end
		end
	end)
end)

ESX.RegisterServerCallback('fpwn_customs:getVehiclesPrices', function(source, cb)
	if not Vehicles then
		MySQL.Async.fetchAll('SELECT * FROM vehicles', {}, function(result)
			local vehicles = {}

			for i=1, #result, 1 do
				table.insert(vehicles, {
					model = result[i].model,
					price = result[i].price
				})
			end

			Vehicles = vehicles
			cb(Vehicles)
		end)
	else
		cb(Vehicles)
	end
end)

RegisterServerEvent('fpwn_customs:checkVehicle')
AddEventHandler('fpwn_customs:checkVehicle', function(plate)
	local xPlayer = ESX.GetPlayerFromId(source)
	--print("plate: " .. plate)
	for k, v in pairs(VehiclesInShop) do 
		--print("k: " .. k)
		--print("v['plate']: " .. v['plate'])
		if v.plate == plate and _source ~= k then
			--print("found it")
			TriggerClientEvent('fpwn_customs:resetVehicle', source, v)
			VehiclesInShop[xPlayer.identifier] = nil
			break
		end
	end
end)

RegisterServerEvent('fpwn_customs:saveVehicle')
AddEventHandler('fpwn_customs:saveVehicle', function(oldVehProps)
	local xPlayer = ESX.GetPlayerFromId(source)
	--print("oldVehProps['plate']: " .. oldVehProps['plate'])
	if oldVehProps then
		VehiclesInShop[xPlayer.identifier] = oldVehProps
		--print("VehiclesInShop[_source][plate]: " .. VehiclesInShop[_source]['plate'])
	end
end)

RegisterServerEvent('fpwn_customs:finishPurchase')
AddEventHandler('fpwn_customs:finishPurchase', function(society, newVehProps, shopCart, playerId, shopProfit)
	local xPlayer = ESX.GetPlayerFromId(source)
	local xTarget = ESX.GetPlayerFromId(playerId)
	local pid = playerId
	local isFinished = false
	local price, amount = calcFinalPrice(shopCart, shopProfit)

	if price <= 0 or amount <= 0 then
		TriggerClientEvent('fpwn_customs:cantBill', source)
		TriggerClientEvent('fpwn_customs:resetVehicle', source, VehiclesInShop[xPlayer.identifier])
		VehiclesInShop[xPlayer.identifier] = nil
		return
	end

	if Config.IsMechanicJobOnly then
		local societyAccount

		TriggerEvent('esx_addonaccount:getSharedAccount', society, function(account)
			societyAccount = account
		end)

		local targetMoney = xTarget.getAccount('bank')
		if price < societyAccount.money then
			if targetMoney.money >= amount then
				TriggerClientEvent('fpwn_customs:notify', source, _U('purchased'))
				TriggerClientEvent('fpwn_customs:canBill', source, amount, pid)
				societyAccount.addMoney(amount - price)
				xTarget.removeAccountMoney('bank', amount)
				TriggerEvent('fpwn_customs:refreshOwnedVehicle', newVehProps)
				isFinished = true
			else
				TriggerClientEvent('fpwn_customs:notify', source, _U('not_enough_money'))
				isFinished = false
			end
		else
			TriggerClientEvent('fpwn_customs:notify', source, _U('not_enough_money'))
			isFinished = false
		end
	else
		if price < xPlayer.getMoney() then
			TriggerClientEvent('fpwn_customs:notify', source, _U('purchased'))
			xPlayer.removeMoney(price)
			TriggerEvent('fpwn_customs:refreshOwnedVehicle', newVehProps)
			isFinished = true
		else
			TriggerClientEvent('fpwn_customs:notify', source, _U('not_enough_money'))
			isFinished = false
		end
	end

	if not isFinished then
		TriggerClientEvent('fpwn_customs:cantBill', source)
		TriggerClientEvent('fpwn_customs:resetVehicle', source, VehiclesInShop[xPlayer.identifier])
	end

	if VehiclesInShop[xPlayer.identifier] then VehiclesInShop[xPlayer.identifier] = nil end
end)

RegisterNetEvent("ryze:sendBilling")
AddEventHandler("ryze:sendBilling", function(target, amount, profit)
	local source = source
	local xPlayer = ESX.GetPlayerFromId(source)

	if xPlayer then
		TriggerClientEvent("fpwn_customs:facture", target, amount, source, profit)
	end
end)

RegisterNetEvent("fpwn_customs:pay")
AddEventHandler("fpwn_customs:pay", function(target, amount, profit)
	local xPlayer = ESX.GetPlayerFromId(source)
	local xOther = ESX.GetPlayerFromId(target)
	local societyAccount = nil
	amount = math.floor(tonumber(amount) or 0)
	profit = tonumber(profit) or 0
	if not xPlayer or not xOther or amount <= 0 then
		if xOther then TriggerClientEvent("fpwn_customs:refused", target) end
		return
	end

	-- le client doit avoir l'argent en banque, sinon la customisation est annulée
	if xPlayer.getAccount('bank').money < amount then
		TriggerClientEvent('fpwn_customs:notify', source, "~r~Vous n'avez pas assez d'argent en banque.")
		TriggerClientEvent('fpwn_customs:notify', target, "~r~Le client n'a pas assez d'argent en banque.")
		TriggerClientEvent("fpwn_customs:refused", target)
		return
	end

	TriggerEvent('esx_addonaccount:getSharedAccount', "society_"..xOther.getJob().name, function(account)
		societyAccount = account
	end)
	xPlayer.removeAccountMoney('bank', amount)
	if societyAccount then societyAccount.addMoney(math.floor(amount * (profit / 100))) end
	-- statistiques du mécano (onglet Employés de la tablette F6)
	TriggerEvent('vMecano:addCustomStat', target, amount, math.floor(amount * (profit / 100)))

	TriggerClientEvent('fpwn_customs:notify', source, "~g~Vous avez payé~s~ : ~g~"..amount.."~s~€")
	TriggerClientEvent('fpwn_customs:notify', target, "~g~La personne a payé~s~ : ~g~"..amount.."~s~€")

	TriggerClientEvent("fpwn_customs:valider", target)
end)

RegisterNetEvent("fpwn_customs:cancel")
AddEventHandler("fpwn_customs:cancel", function(target)
	local xOther = ESX.GetPlayerFromId(target)

	TriggerClientEvent('fpwn_customs:notify', target, "~r~La personne a annulé la facture~s~")
	TriggerClientEvent("fpwn_customs:refused", target)
end)