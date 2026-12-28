MoneyRecompense = {
	["diamond"] = 500000,
	["secret"] = 1000000,
	["secrett"] = 2000000,
}

local function VipCommand(source, args, RawCommand)
	-- ParislifeRP : commande réservée à la console (Tebex / txAdmin).
	-- Avant, n'importe quel joueur pouvait se donner un VIP en la tapant !
	if source ~= 0 then return end
	local action = args[1]
	
	if action == "add" then
		local fivemID = "fivem:" .. args[4]
		local playerID = args[5]
		local expiration = (tonumber(args[2]) * 86400) + os.time() -- Convert days to seconds and add to current time
		local type = args[3]

		if VIP[fivemID] then
			if VIP[fivemID].type ~= type then
				SetVIPType(fivemID, type)
			end
			SetVIPExpiration(fivemID, expiration)
		end

		VIP[fivemID] = {
			expiration = expiration,
			haveRecompense = false,
			type = type
		}

		if playerID then
			local isLinkedAccount = fivemID == GetFiveId(playerID)
			
			if isLinkedAccount then
				TriggerClientEvent("ryze_vip:notify", playerID, "~g~Félicitations ! Vous avez acheter votre VIP (RSA). Profitez des avantages exclusifs dès maintenant. Merci de soutenir Parislife ! ✅")
				
				if type == "diamond" or type == "secret" or type == "secrett" then
					local xPlayer = ESX.GetPlayerFromId(playerID)
					if xPlayer then
						local rewardAmount = MoneyRecompense[type]
						xPlayer.addAccountMoney('bank', rewardAmount)
						TriggerClientEvent("ryze_vip:notify", playerID, "~g~Merci pour l'achat de votre VIP (RSA) ! En récompense, nous vous offrons " .. rewardAmount .. " €. ✅")
						VIP[fivemID].haveRecompense = true
					end
				end
			else
				TriggerClientEvent("ryze_vip:notify", playerID, "~b~Nous avons détecté l'achat de votre VIP. Cependant, votre compte FiveM n'est pas lié. Veuillez le lier pour compléter l'achat ! L'équipe de Parislife a tout de même enregistré votre VIP. ✅")
			end
		end

		SaveSQL(fivemID, expiration, type, VIP[fivemID].haveRecompense)
		if SyncVipDiscord then SyncVipDiscord(fivemID, type) end -- ParislifeRP : rôle Discord
	end

	if action == "renewed" then
		local day = tonumber(args[2])
		local type = args[3]
		local fivemID = "fivem:" .. args[4]
		local playerID = tonumber(args[5])

		local expiration = os.time() + (day * 86400)

		if VIP[fivemID] then
			if VIP[fivemID].type ~= type then
				SetVIPType(fivemID, type)
			end
			SetVIPExpiration(fivemID, expiration)
		end

		VIP[fivemID] = {
			expiration = expiration,
			haveRecompense = false,
			type = type
		}

		if playerID then
			local isLinkedAccount = fivemID == GetFiveId(playerID)
			
			if isLinkedAccount then
				TriggerClientEvent("ryze_vip:notify", playerID, "~g~Merci pour le renouvellement de votre statut VIP ! 🎉 Votre fidélité est appréciée. Profitez pleinement des avantages exclusifs sur Parislife ! ✅")
				
				local rewardAmount = MoneyRecompense[type]
				if rewardAmount then
					local xPlayer = ESX.GetPlayerFromId(playerID)
					if xPlayer then
						xPlayer.addAccountMoney('bank', rewardAmount)
						TriggerClientEvent("ryze_vip:notify", playerID, "~g~En remerciement de votre fidélité, vous recevez une récompense de ~y~" .. rewardAmount .. " €~g~ sur votre compte bancaire. ✅")
						VIP[fivemID].haveRecompense = true
					end
				end
			else
				TriggerClientEvent("ryze_vip:notify", playerID, "~b~Votre renouvellement VIP a bien été détecté.~s~ Cependant, aucun lien avec votre compte FiveM n'a été trouvé. Veuillez le lier pour profiter pleinement de vos avantages. L'équipe de Parislife a tout de même renouvelé votre statut. ✅")
			end
		end

		SaveSQL(fivemID, expiration, type, VIP[fivemID].haveRecompense)
		if SyncVipDiscord then SyncVipDiscord(fivemID, type) end -- ParislifeRP : rôle Discord
	end
end
RegisterCommand('RyzeVIP', VipCommand, true) -- ancien nom, utilise par Tebex : ne pas retirer
RegisterCommand('plvip', VipCommand, true)



Citizen.CreateThread(function()
	while true do
		Citizen.Wait(5000)
        local currentTime = os.time()
        
        if VIP then
            for fivemId, vipData in pairs(VIP) do
                if vipData.expiration <= currentTime then
                    DeleteVIPId(fivemId)
                end
            end
        end

        local onlinePlayers = ESX.GetPlayers()
        for _, playerId in ipairs(onlinePlayers) do
            local vipStatus = GetVip(playerId)
            if vipStatus then
                TriggerClientEvent("ryze:setVIP", playerId, vipStatus)
            end
        end
	end
end)


print("[PL-VIP] - Load General File")