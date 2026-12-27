local fireworkshowstarted = false

if Config.Framework == "esx" then
	RegisterCommand("fireworkshow", function(source, args, raw)
		local playersource = source
		if playersource == 0 then
			if fireworkshowstarted == false then
				fireworkshowstarted = true
				for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
					TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
					Citizen.Wait(fireworkshowhandler.fireworkduration)
				end
				fireworkshowstarted = false
			end
		else
			local xPlayer = ESX.GetPlayerFromId(playersource)
			local playergroup = xPlayer.getGroup()
			if playergroup == "admin" or playergroup == "superadmin" then
				if fireworkshowstarted == false then
					TriggerClientEvent("rtx_newyear:Notify", playersource, Language[Config.Language]["showstarted"])
					fireworkshowstarted = true
					for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
						TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
						Citizen.Wait(fireworkshowhandler.fireworkduration)
					end
					fireworkshowstarted = false
				end
			end
		end
	end)
end

if Config.Framework == "qbcore" then
	RegisterCommand("fireworkshow", function(source, args, raw)
		local playersource = source
		if playersource == 0 then
			if fireworkshowstarted == false then
				fireworkshowstarted = true
				for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
					TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
					Citizen.Wait(fireworkshowhandler.fireworkduration)
				end
				fireworkshowstarted = false
			end
		else
			if QBCore.Functions.HasPermission(playersource, 'admin') or QBCore.Functions.HasPermission(playersource, 'god') then
				if fireworkshowstarted == false then
					TriggerClientEvent("rtx_newyear:Notify", playersource, Language[Config.Language]["showstarted"])
					fireworkshowstarted = true
					for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
						TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
						Citizen.Wait(fireworkshowhandler.fireworkduration)
					end
					fireworkshowstarted = false
				end
			end
		end
	end)
end

if Config.Framework == "standalone" then
	-- you need edit permission line or you need add ace to server.cfg example -- add_ace identifier.steam:11000013cc73739 "rtx.fireworkshow" allow
	RegisterCommand("fireworkshow", function(source, args, raw)
		local playersource = source
		if playersource == 0 then
			if fireworkshowstarted == false then
				fireworkshowstarted = true
				for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
					TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
					Citizen.Wait(fireworkshowhandler.fireworkduration)
				end
				fireworkshowstarted = false
			end
		else
			if IsPlayerAceAllowed(playersource, "rtx.fireworkshow") then
				if fireworkshowstarted == false then
					TriggerClientEvent("rtx_newyear:Notify", playersource, Language[Config.Language]["showstarted"])
					fireworkshowstarted = true
					for i, fireworkshowhandler in ipairs(Config.FireworkShow) do
						TriggerClientEvent("rtx_newyear:FireWorkShow", -1, i)
						Citizen.Wait(fireworkshowhandler.fireworkduration)
					end
					fireworkshowstarted = false
				end
			end
		end
	end)
end

if Config.Framework == "standalone" then
	--[[ !! THIS IS EXAMPLES HOW WE USE ITEM IN ESX FOR STANDALONE YOU NEED CONFIGURE YOUR FIREWORKS TO YOUR FRAMEWORK YOU JUST NEED CREATE FOR EXAMPLE EVENT WITH THIS FUNCTIONS
	
	1 == firework type 1-16
	if fireworkusing[playersource] == nil then
		fireworkusing[playersource] = true
		fireworkplacing[playersource] = 1
		TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 1)
	end	
	
	ESX.RegisterUsableItem("fireworks_box_normal", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true
				xPlayer.removeInventoryItem("fireworks_box_normal", 1)
				fireworkplacing[playersource] = 1
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 1)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_box_mega", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_box_mega", 1)
				fireworkplacing[playersource] = 2
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 2)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_box_ultimate", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true
				xPlayer.removeInventoryItem("fireworks_box_ultimate", 1)
				fireworkplacing[playersource] = 3
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 3)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_rocket", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_rocket", 1)
				fireworkplacing[playersource] = 4
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 4)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_small", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true		
				xPlayer.removeInventoryItem("fireworks_pyro_small", 1)
				fireworkplacing[playersource] = 5
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 5)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_medium", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_medium", 1)
				fireworkplacing[playersource] = 7
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 7)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_large", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_large", 1)
				fireworkplacing[playersource] = 8
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 8)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_mega", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_mega", 1)
				fireworkplacing[playersource] = 9
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 9)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_solar_flare", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true		
				xPlayer.removeInventoryItem("fireworks_solar_flare", 1)
				fireworkplacing[playersource] = 6
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 6)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_flare1", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_flare1", 1)
				fireworkplacing[playersource] = 10
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 10)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_flare2", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_flare2", 1)
				fireworkplacing[playersource] = 11
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 11)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_flare3", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true		
				xPlayer.removeInventoryItem("fireworks_pyro_flare3", 1)
				fireworkplacing[playersource] = 12
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 12)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_fontain", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_fontain", 1)
				fireworkplacing[playersource] = 13
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 13)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_rug", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_rug", 1)			
				fireworkplacing[playersource] = 14
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 14)
			end
		end
	end)


	ESX.RegisterUsableItem("fireworks_pyro_ruglong", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_ruglong", 1)
				fireworkplacing[playersource] = 15
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 15)
			end
		end
	end)

	ESX.RegisterUsableItem("fireworks_pyro_pirate", function(source)
		local playersource = source
		local xPlayer = ESX.GetPlayerFromId(playersource)
		if xPlayer then
			if fireworkusing[playersource] == nil then
				fireworkusing[playersource] = true	
				xPlayer.removeInventoryItem("fireworks_pyro_pirate", 1)
				fireworkplacing[playersource] = 16
				TriggerClientEvent("rtx_newyear:CheckFireWorkLocation", playersource, 16)
			end
		end
	end)	
	--]]
end