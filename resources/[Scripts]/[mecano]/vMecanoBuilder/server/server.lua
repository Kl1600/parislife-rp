ESX = nil

--- Crédits : Vidoul®#7098  -  https://discord.gg/UkAsJTAX8u

ESX = exports["es_extended"]:getSharedObject()

TriggerEvent('esx_society:registerSociety', 'parismeca', 'parismeca', 'society_parismeca', 'society_parismeca',
	'society_parismeca', { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'pariscustom', 'pariscustom', 'society_pariscustom', 'society_pariscustom',
	'society_pariscustom', { type = 'public' })


--- Society Money ---
ESX.RegisterServerCallback('Vidoul:UpdateSocietyMoney', function(source, cb, soc, price)
	TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. soc, function(account)
		if account.money >= price then
			account.removeMoney(price)
			cb(true)
		else
			cb(false)
		end
	end)
end)

ESX.RegisterServerCallback('Vidoul:GetSocietyMoney', function(source, cb, soc)
	local money = nil
	MySQL.Async.fetchAll('SELECT * FROM addon_account_data WHERE account_name = @society ', {
		['@society'] = soc,
	}, function(data)
		for _, v in pairs(data) do
			money = v.money
		end
		cb(money)
	end)
end)


--- Coffre ---
ESX.RegisterServerCallback('Vidoul:playerinventory', function(source, cb)
	local xPlayer   = ESX.GetPlayerFromId(source)
	local items     = xPlayer.inventory
	local all_items = {}

	for k, v in pairs(items) do
		if v.count > 0 then
			table.insert(all_items, { label = v.label, item = v.name, nb = v.count })
		end
	end
	cb(all_items)
end)

ESX.RegisterServerCallback('Vidoul:getStockItems', function(source, cb, soc)
	local all_items = {}
	TriggerEvent('esx_addoninventory:getSharedInventory', 'society_' .. soc, function(inventory)
		for k, v in pairs(inventory.items) do
			if v.count > 0 then
				table.insert(all_items, { label = v.label, item = v.name, nb = v.count })
			end
		end
	end)
	cb(all_items)
end)
--- Bar --- azouz

RegisterServerEvent('Vidoul:Annonce')
AddEventHandler('Vidoul:Annonce', function(open, close, pause, dispolivre, nodispolivre, soc)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	local xPlayers = ESX.GetPlayers()
	for i = 1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
		if open then
			TriggerClientEvent('vMecano:notify', xPlayers[i], 'Le ' .. soc .. ' est désormais ~g~Ouvert~s~', soc)
		elseif close then
			TriggerClientEvent('vMecano:notify', xPlayers[i], 'Le ' .. soc .. ' est désormais ~r~Fermé~s~', soc)
		elseif pause then
			TriggerClientEvent('vMecano:notify', xPlayers[i], 'Le ' .. soc .. ' est désormais en ~o~Pause~s~', soc)
		elseif dispolivre then
			TriggerClientEvent('vMecano:notify', xPlayers[i], 'Un dépanneur du ' .. soc .. ' est désormais disponible en déplacement, Contactez nous par téléphone !', soc)
		end
	end
end)

ESX.RegisterServerCallback('tcheck:ifhaveitem', function(source, cb, itemname)
	local xPlayer = ESX.GetPlayerFromId(source)

	if xPlayer.getInventoryItem(itemname).count >= 1 then
		xPlayer.removeInventoryItem(itemname, 1)

		cb(true)
	else
		cb(false)
		TriggerClientEvent('vMecano:notify', source, "Vous n'avez pas le matériel nécessaire !")
	end
end)



--- Farm ---
RegisterNetEvent('missiongain')
AddEventHandler('missiongain', function(soc)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	xPlayer.addMoney(100)
	TriggerEvent('esx_addonaccount:getSharedAccount', soc, function(account)
		account.addMoney(100)
	end)
	TriggerClientEvent('vMecano:notify', source, "Mission Finie : + ~g~100€")
end)


service = {}

function SexyTime(seconds)
	local minutes = math.floor(seconds / 60)
	local hours = math.floor(minutes / 60)
	local remainingSeconds = seconds % 60
	return string.format("%02d:%02d:%02d", hours, minutes, remainingSeconds)
end

RegisterNetEvent('ryze:service')
AddEventHandler('ryze:service', function()
	local source = source
	local xPlayer = ESX.GetPlayerFromId(source)

	if not xPlayer then
		return false
	end

	if not service[xPlayer.getJob().name] then
		service[xPlayer.getJob().name] = {}
	end

	if not config.AllMecano[xPlayer.getJob().name] then
		return
	end

	if service[xPlayer.getJob().name][source] then
		service[xPlayer.getJob().name][source] = false
		TriggerClientEvent("ryze:service", source, false)
		TriggerClientEvent('vMecano:notify', source, "Vous avez ~r~quitté~s~ le service")
	else
		service[xPlayer.getJob().name][source] = {}
		table.insert(service[xPlayer.getJob().name][source], {
			source = source,
			job = xPlayer.getJob().name,
			time = os.time(),
			grade = xPlayer.getJob().grade_label
		})

		TriggerClientEvent("ryze:service", source, true)
		TriggerClientEvent('vMecano:notify', source, "Vous avez ~g~rejoint~s~ le service")
	end
end)

AddEventHandler('playerDropped', function(reason)
	local source = source

	for jobName, employees in pairs(service) do
		if employees[source] then
			service[jobName][source] = nil
			break
		end
	end
end)

function GetEmployeesInService()
	return service
end

exports("GetEmployeesInService", GetEmployeesInService)

-- Cooldown des annonces par job
local annonceCooldowns = {}

local function IsAnnonceCooldown(jobName, source)
	local now = os.time()
	if annonceCooldowns[jobName] and (now - annonceCooldowns[jobName]) < config.annonceCooldown then
		local remaining = config.annonceCooldown - (now - annonceCooldowns[jobName])
		local minutes = math.floor(remaining / 60)
		local seconds = remaining % 60
		local timeStr = ""
		if minutes > 0 then
			timeStr = minutes .. " min " .. seconds .. "s"
		else
			timeStr = seconds .. "s"
		end
		TriggerClientEvent('vMecano:notify', source, "~r~Annonce en cooldown ! Réessayez dans ~b~" .. timeStr)
		return true
	end
	return false
end

local function SetAnnonceCooldown(jobName)
	annonceCooldowns[jobName] = os.time()
end

RegisterNetEvent('ryze:personnaliseAnnonce')
AddEventHandler('ryze:personnaliseAnnonce', function(message)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if not xPlayer then return end

	local jobName = xPlayer.getJob().name

	if config.AllMecano and config.AllMecano[jobName] then
		if IsAnnonceCooldown(jobName, _source) then return end

		TriggerClientEvent('vMecano:notify', -1, message, config.AllMecano[jobName].Notification.Titre)

		SetAnnonceCooldown(jobName)
	end
end)


RegisterNetEvent('ryze:annonce')
AddEventHandler('ryze:annonce', function(annonce)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if not xPlayer then return end

	local jobName = xPlayer.getJob().name

	if config.AllMecano[jobName] then
		if IsAnnonceCooldown(jobName, _source) then return end

		if annonce == "open" then
			TriggerClientEvent('vMecano:notify', -1, config.AllMecano[jobName].Notification.Opened.Message, config.AllMecano[jobName].Notification.Opened.Titre)
		elseif annonce == "closed" then
			TriggerClientEvent('vMecano:notify', -1, config.AllMecano[jobName].Notification.Closed.Message, config.AllMecano[jobName].Notification.Closed.Titre)
		end

		SetAnnonceCooldown(jobName)
	end
end)


ESX.RegisterServerCallback('ryze:getEmployeesInService', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	local employees = service[xPlayer.getJob().name]

	for i = 1, #employees, 1 do
		print(json.encode(employees[i]))
	end

	cb(employees)
end)


RegisterServerEvent('ryze_meca:buyStock')
AddEventHandler('ryze_meca:buyStock', function(itemName, price)
	local xPlayer = ESX.GetPlayerFromId(source)
	local societyAccount = nil
	if xPlayer then
		if config.stock[xPlayer.getJob().name] then
			local data = config.stock[xPlayer.getJob().name]
			for k, v in pairs(data) do
				if v.name == itemName then
					local price = v.price
					local stock = v.inStock
					local limit = v.max
					if xPlayer.canCarryItem(itemName, 1) then
						if stock >= limit then
							TriggerClientEvent('vMecano:notify', source, "Vous ne pouvez pas acheter plus que la quantité maximale")
						else
							TriggerEvent('esx_addonaccount:getSharedAccount', "society_" .. xPlayer.getJob().name,
								function(account)
									societyAccount = account
								end)
							xPlayer.addInventoryItem(itemName, 1)
							societyAccount.removeMoney(price)
							TriggerClientEvent('vMecano:notify', source, "Vous avez acheté ~g~1x ~s~" .. itemName)
							config.stock[xPlayer.getJob().name][k].inStock = stock + 1
							TriggerClientEvent("ryze_meca:refreshStock", -1, config.stock)
						end
					else
						TriggerClientEvent('vMecano:notify', source, "Vous ne pouvez pas acheter car votre inventaire est plein")
					end
				end
			end
		else
			print("Erreur : Job non trouvé")
		end
	end
end)


-- Liste des employés en service (bureau du patron, nouvelle interface)
ESX.RegisterServerCallback('vMecano:getStaff', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer then return cb({}) end
	local jobName = xPlayer.getJob().name
	if not config.AllMecano[jobName] then
		local job2 = xPlayer.getJob2 and xPlayer.getJob2()
		jobName = job2 and job2.name or jobName
	end

	local list = {}
	for src, entry in pairs(service[jobName] or {}) do
		if entry and entry[1] then
			local xTarget = ESX.GetPlayerFromId(src)
			if xTarget then
				list[#list + 1] = {
					name = xTarget.getName(),
					grade = entry[1].grade or xTarget.getJob().grade_label,
					duration = os.time() - (entry[1].time or os.time()),
				}
			end
		end
	end
	table.sort(list, function(a, b) return a.name < b.name end)
	cb(list)
end)


-- Nom RP + grade du mécano (affichés en haut de la tablette F6)
ESX.RegisterServerCallback('vMecano:getMe', function(source, cb, society)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer then return cb({}) end
	local job = xPlayer.getJob()
	local job2 = xPlayer.getJob2 and xPlayer.getJob2()
	if society and job2 and job2.name == society and job.name ~= society then job = job2 end
	cb({ name = xPlayer.getName(), grade = job.grade_label })
end)
