local ESX = exports.es_extended:getSharedObject()

local Config = {
	society = 'society_cardealer',
	job = 'cardealer',
	webhooks = "" -- Ici Anzor tu mets le lien !
}

TriggerEvent('esx_phone:registerNumber', 'cardealer', 'Alerte cardealer', true, true)
TriggerEvent('esx_society:registerSociety', 'cardealer', 'Concessionnaire', Config.society, Config.society,
	Config.society, { type = 'public' })

function sendToDiscordWithSpecialURL(Color, Title, Description)
	local Content = {
		{
			["color"] = Color,
			["title"] = Title,
			["description"] = Description,
			["footer"] = {
				["text"] = "Concessionnaire",
				["icon_url"] = nil,
			},
		}
	}
	PerformHttpRequest(Config.webhooks, function(err, text, headers) end, 'POST',
		json.encode({ username = "ParisLife RP", embeds = Content }), { ['Content-Type'] = 'application/json' })
end



ESX.RegisterServerCallback('enos_concess:recuperercategorievehicule', function(source, cb)
	local catevehi = {}

	MySQL.Async.fetchAll('SELECT * FROM vehicle_categories', {}, function(result)
		for i = 1, #result, 1 do
			table.insert(catevehi, {
				name = result[i].name,
				
				label = result[i].label
			})
		end

		cb(catevehi)
	end)
end)

ESX.RegisterServerCallback('enos_concess:recupererlistevehicule', function(source, cb, categorievehi)
	local catevehi = categorievehi
	local listevehi = {}

	MySQL.Async.fetchAll([[
        SELECT *
        FROM vehicles
        WHERE category = @category
        ORDER BY
          FIELD(SUBSTRING_INDEX(name, ' ', 1),
            'Ubermacht', 'Pfister', 'BF', 'Bollokan', 'Vapid',
            'Benefactor', 'Pegassi', 'Invetero', 'Bravado',
            'Annis', 'Canis', 'Obey', 'Enus', 'Blackar', 'Toyrus', 'Renault'
          ),
          CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(name, '~b~', -1), ' ', 1) AS UNSIGNED)
    ]], {
		['@category'] = catevehi
	}, function(result)
		for i = 1, #result, 1 do
			table.insert(listevehi, {
				name = result[i].name,
				model = result[i].model,
				price = result[i].price
			})
		end

		cb(listevehi)
	end)
end)

ESX.RegisterServerCallback('enos_concess:verifierplaquedispo', function(source, cb, plate)
	MySQL.Async.fetchAll('SELECT 1 FROM owned_vehicles WHERE plate = @plate', {
		['@plate'] = plate
	}, function(result)
		cb(result[1] ~= nil)
	end)
end)

ESX.RegisterServerCallback('enos_concess:getSoldVehicles', function(source, cb)
	MySQL.Async.fetchAll('SELECT client, soldby, date, model FROM vehicle_sold ORDER BY date DESC LIMIT 50', {},
		function(result)
			cb(result)
		end)
end)

RegisterServerEvent('eConcess:Ouvert')
AddEventHandler('eConcess:Ouvert', function()
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if xPlayer.getJob().name ~= "cardealer" then
		return
	end

	ConcessNotifyPlayer(-1, '~b~' .. xPlayer.getName() .. '~s~\nLe Concessionnaire est actuellement ~g~Ouvert~s~. ✅\n\n🙋‍♂️ Nos spécialistes en automobile vous attendent ! 🚗', 'Concessionnaire 🚘', 8000)
end)



RegisterServerEvent('eConcess:Fermer')
AddEventHandler('eConcess:Fermer', function()
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if xPlayer.getJob().name ~= "cardealer" then
		return
	end

	ConcessNotifyPlayer(-1, '~b~' .. xPlayer.getName() .. '~s~\nLe Concessionnaire est actuellement ~r~Fermer~s~. ❌\n\n🙋‍♂️ Nos spécialistes seront de retour dans quelques instants. 🚗', 'Concessionnaire 🚘', 8000)
end)


RegisterServerEvent('eConcess:Perso')
AddEventHandler('eConcess:Perso', function(msg)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if xPlayer.getJob().name ~= "cardealer" then
		return
	end

	ConcessNotifyPlayer(-1, '~b~' .. xPlayer.getName() .. '~s~\n' .. tostring(msg), 'Concessionnaire 🚘', 8000)
end)


ESX.RegisterServerCallback('ddx_vehiclelock:mykey', function(source, cb, plate)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	MySQL.Async.fetchAll(
		'SELECT * FROM open_car WHERE value = @plate AND identifier = @identifier',
		{
			['@plate'] = plate,
			['@identifier'] = xPlayer.identifier
		},
		function(result)
			local found = false
			if result[1] ~= nil then
				if xPlayer.identifier == result[1].identifier then
					found = true
				end
			end
			if found then
				cb(true)
			else
				cb(false)
			end
		end
	)
end)




exports("RegisterKey", function(plate, target)
	local _source = source
	local xPlayer = nil

	if target == 'no' then
		xPlayer = ESX.GetPlayerFromId(_source)
	else
		xPlayer = ESX.GetPlayerFromId(target)
	end

	MySQL.Async.execute(
		'INSERT INTO open_car (label, value, NB, got, identifier) VALUES (@label, @value, @NB, @got, @identifier)',
		{
			['@label']      = 'Cles',
			['@value']      = plate,
			['@NB']         = 1,
			['@got']        = 'true',
			['@identifier'] = xPlayer.identifier
		},
		function(result)
			TriggerClientEvent('vconcessjob:dNotifIcon', xPlayer.source,
				"Vous avez reçu vos clés. 🔑", "Char_Parislife.png", 4000, "BLEU")
		end)
end)


ESX.RegisterServerCallback('ddx_vehiclelock:allkey', function(source, cb)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	MySQL.Async.fetchAll(
		'SELECT * FROM open_car WHERE identifier = @identifier',
		{
			['@identifier'] = xPlayer.identifier

		},
		function(result)
			key = {}
			for i = 1, #result, 1 do
				keyadd = {
					plate = result[i].value,
					NB = result[i].NB,
					got = result[i].got
				}

				table.insert(key, keyadd)
			end
			cb(key)
		end
	)
end)

ESX.RegisterServerCallback('ddx_vehiclelock:getVehiclesnokey', function(source, cb)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	MySQL.Async.fetchAll('SELECT * FROM open_car WHERE identifier = @owner',
		{
			['@owner'] = xPlayer.identifier
		},
		function(result2)
			MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE owner = @owner',
				{
					['@owner'] = xPlayer.identifier
				},
				function(result)
					local vehicles = {}
					for i = 1, #result, 1 do
						local found = false
						local vehicleData = json.decode(result[i].vehicle)
						for j = 1, #result2, 1 do
							if result2[j].value == vehicleData.plate then
								found = true
							end
						end

						if found ~= true then
							table.insert(vehicles, vehicleData)
						end
					end
					cb(vehicles)
				end)
		end)
end)
