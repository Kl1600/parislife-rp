local GeneralWebhook = 'facture' -- Remplacez par votre URL

local function sendToDiscordGeneral(title, message, color)
    if GeneralWebhook == nil or GeneralWebhook == "" then return end
    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color or 3447003,
        }
    }


    exports.PRLF_Logs:Post(GeneralWebhook, function(err, text, headers) end, 'POST', json.encode({embeds = embed}), { ['Content-Type'] = 'application/json' })
end


RegisterServerEvent('esx_billing:sendBill')
AddEventHandler('esx_billing:sendBill', function(playerId, sharedAccountName, label, amount)
	local xPlayer = ESX.GetPlayerFromId(source)
	local xTarget = ESX.GetPlayerFromId(playerId)
	amount = ESX.Math.Round(amount)

	if amount > 0 and xTarget then
		TriggerEvent('esx_addonaccount:getSharedAccount', sharedAccountName, function(account)
			if account then
				MySQL.Async.execute('INSERT INTO billing (identifier, sender, target_type, target, label, amount) VALUES (@identifier, @sender, @target_type, @target, @label, @amount)', {
					['@identifier'] = xTarget.identifier,
					['@sender'] = xPlayer.identifier,
					['@target_type'] = 'society',
					['@target'] = sharedAccountName,
					['@label'] = label,
					['@amount'] = amount
				}, function(rowsChanged)
					xTarget.showNotification(_U('received_invoice'))

					local msg = string.format("Nouvelle facture de la société %s :\nÉmise par: %s\nDestinataire: %s\nLibellé: %s\nMontant: %s€", sharedAccountName, xPlayer.getName(), xTarget.getName(), label, amount)
					sendToDiscordGeneral("Facture Société", msg, 3066993)
				end)
			else
				MySQL.Async.execute('INSERT INTO billing (identifier, sender, target_type, target, label, amount) VALUES (@identifier, @sender, @target_type, @target, @label, @amount)', {
				    ['@identifier'] = xTarget.identifier,
					['@sender'] = xPlayer.identifier,
					['@target_type'] = 'player',
					['@target'] = xPlayer.identifier,
					['@label'] = label,
					['@amount'] = amount
				}, function(rowsChanged)
					xTarget.showNotification(_U('received_invoice'))
					
					local msg = string.format("Nouvelle facture entre joueurs :\nÉmise par: %s\nDestinataire: %s\nLibellé: %s\nMontant: %s€", xPlayer.getName(), xTarget.getName(), label, amount)
					sendToDiscordGeneral("Facture Joueur", msg, 15105570)
				end)
			end
		end)
	end
end)

ESX.RegisterServerCallback('esx_billing:getBills', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)

	MySQL.Async.fetchAll('SELECT amount, id, label FROM billing WHERE identifier = @identifier', {
		['@identifier'] = xPlayer.identifier
	}, function(result)
		cb(result)
	end)
end)

ESX.RegisterServerCallback('esx_billing:getTargetBills', function(source, cb, target)
	local xPlayer = ESX.GetPlayerFromId(target)

	if xPlayer then
		MySQL.Async.fetchAll('SELECT amount, id, label FROM billing WHERE identifier = @identifier', {
			['@identifier'] = xPlayer.identifier
		}, function(result)
			cb(result)
		end)
	else
		cb({})
	end
end)

ESX.RegisterServerCallback('esx_billing:payBill', function(source, cb, billId)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT sender, target_type, target, amount FROM billing WHERE id = @id', {
        ['@id'] = billId
    }, function(result)
        if result[1] then
            local amount = result[1].amount
            local senderLabel = result[1].sender


            local xTarget = ESX.GetPlayerFromIdentifier(result[1].sender)

            if result[1].target_type == 'player' then
                if xTarget then
                    if xPlayer.getAccount('bank').money >= amount then
                        MySQL.Async.execute('DELETE FROM billing WHERE id = @id', {
                            ['@id'] = billId
                        }, function(rowsChanged)
                            if rowsChanged == 1 then
                                xPlayer.removeAccountMoney('bank', amount)
                                xTarget.addAccountMoney('bank', amount)

                                xPlayer.showNotification(_U('paid_invoice', ESX.Math.GroupDigits(amount)))
                                xTarget.showNotification(_U('received_payment', ESX.Math.GroupDigits(amount)))

                                local msg = string.format("%s a payé une facture de %s€ à %s (facture entre joueurs).", 
                                    xPlayer.getName(), amount, xTarget.getName())
                                sendToDiscordGeneral("Facture Joueur Payée", msg, 8311585)
                            end

                            cb()
                        end)
                    else
                        xTarget.showNotification(_U('target_no_money'))
                        xPlayer.showNotification(_U('no_money'))
                        cb()
                    end
                else
                    xPlayer.showNotification(_U('player_not_online'))
                    cb()
                end
            else
                TriggerEvent('esx_addonaccount:getSharedAccount', result[1].target, function(account)
                    if xPlayer.getAccount('bank').money >= amount then
                        MySQL.Async.execute('DELETE FROM billing WHERE id = @id', {
                            ['@id'] = billId
                        }, function(rowsChanged)
                            if rowsChanged == 1 then
                                xPlayer.removeAccountMoney('bank', amount)
                                account.addMoney(amount)
                                xPlayer.showNotification(_U('paid_invoice', ESX.Math.GroupDigits(amount)))
                                -- ParislifeRP : prévient les autres scripts (ex. concession : clés du véhicule)
                                TriggerEvent('prlf:billPaid', billId, xPlayer.identifier)

                                if xTarget then
                                    xTarget.showNotification(_U('received_payment', ESX.Math.GroupDigits(amount)))
                                end

                                local msg = string.format("%s a payé une facture de %s€ à la société %s.", 
                                    xPlayer.getName(), amount, result[1].target)
                                sendToDiscordGeneral("Facture Société Payée", msg, 8311585)
                            end

                            cb()
                        end)
                    else
                        if xTarget then
                            xTarget.showNotification(_U('target_no_money'))
                        end

                        xPlayer.showNotification(_U('no_money'))
                        cb()
                    end
                end)
            end
        end
    end)
end)

