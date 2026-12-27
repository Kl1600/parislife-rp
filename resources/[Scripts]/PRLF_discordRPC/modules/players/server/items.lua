ESX.RegisterUsableItem('weed_pooch', function(source)
	local xPlayer = ESX.GetPlayerFromId(source)

	xPlayer.removeInventoryItem('weed_pooch', 1)

	TriggerClientEvent('esx_status:add', source, 'drug', 100000)
	TriggerClientEvent('esx_drugeffects:onMarijuana', source)
end)

ESX.RegisterUsableItem('meth_pooch', function(source)
	local xPlayer = ESX.GetPlayerFromId(source)

	xPlayer.removeInventoryItem('meth_pooch', 1)

	TriggerClientEvent('esx_status:add', source, 'drug', 100000)
	TriggerClientEvent('esx_drugeffects:onMeth', source)
end)

ESX.RegisterUsableItem('coke_pooch', function(source)
	local xPlayer = ESX.GetPlayerFromId(source)

	xPlayer.removeInventoryItem('coke_pooch', 1)

	TriggerClientEvent('esx_status:add', source, 'drug', 300000)
	TriggerClientEvent('esx_drugeffects:onCoke', source)
end)