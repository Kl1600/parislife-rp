Core.RegisterAddon("assurance", "server")
local ALLOWED_DURATIONS = {}
local ALLOWED_PRICES = {}

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        for i=1, #Assurance.Menu.categories do
            for _, option in ipairs(Assurance.Menu.categories[i].subMenuOptions or {}) do
                ALLOWED_DURATIONS[option.duration] = true
                ALLOWED_PRICES[option.price] = true
            end
        end
    end
end)

local function isValidPlate(plate)
    return type(plate) == 'string' and #plate >= 1 and #plate <= 8
end

local function isValidPlayerId(id)
    return type(id) == 'string' and #id > 0
end

local function playerOwnsVehicle(source, plate, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end
    exports.oxmysql:fetch('SELECT 1 FROM owned_vehicles WHERE plate = ? AND owner = ? LIMIT 1', { plate, xPlayer.identifier }, function(results)
        cb(results and #results > 0)
    end)
end

local function SendInsuranceLogToDiscord(playerName, vehiclePlate, insuranceType, insuredDate, expirationDate)
    local webhookUrl = "https://discord.com/api/webhooks/1503028368461791303/049PQkLcM5zWqdyirqn2o_1p86jm0lpMcB2sYobrS8CHXROmZaB2Yk6EeiAxVWLPCPnX"
    if not webhookUrl then return end
    local message = string.format(
        "**Nouvelle assurance souscrite !**\nNom du joueur : %s\nPlaque du véhicule : %s\nType d'assurance : %s\nDate de souscription : %s\nDate d'expiration : %s",
        playerName, vehiclePlate, insuranceType, insuredDate, expirationDate
    )
    PerformHttpRequest(webhookUrl, function() end, 'POST', json.encode({ content = message }), { ['Content-Type'] = 'application/json' })
end

local function deleteExpiredInsurance()
    exports.oxmysql:execute('DELETE FROM insured_vehicles WHERE DATE_ADD(insured_at, INTERVAL insurance_duration DAY) < NOW()', {})
end

Citizen.CreateThread(function()
    while true do
        deleteExpiredInsurance()
        Citizen.Wait(3600000)
    end
end)

ESX.RegisterUsableItem('police_scanner', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local allowed = false
    for _, job in ipairs(Assurance.AllowedJobs) do
        if xPlayer.job.name == job then
            allowed = true
            break
        end
    end

    if allowed then
        TriggerClientEvent('assurance:usePoliceScanner', source)
    else
        TriggerClientEvent('prlf_discordrpc:notify', xPlayer.source, "Tu n'es pas autorisé à utiliser cela.")
    end
end)

ESX.RegisterServerCallback('assurance:getUninsuredPlates', function(source, cb, playerId)
    if not isValidPlayerId(playerId) then cb({}) return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or xPlayer.identifier ~= playerId then cb({}) return end

    exports.oxmysql:fetch(
        'SELECT ov.plate FROM owned_vehicles ov LEFT JOIN insured_vehicles iv ON ov.plate = iv.plate WHERE iv.plate IS NULL AND ov.owner = ?',
        { playerId },
        function(results)
            if not results or #results == 0 then cb({}) return end
            local uninsuredPlates = {}
            for _, result in ipairs(results) do
                table.insert(uninsuredPlates, result.plate)
            end
            cb(uninsuredPlates)
        end
    )
end)

ESX.RegisterServerCallback('assurance:getInsuredPlates', function(source, cb, playerId)
    if not isValidPlayerId(playerId) then cb({}) return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or xPlayer.identifier ~= playerId then cb({}) return end

    exports.oxmysql:fetch(
        'SELECT plate, insured_at, insurance_duration FROM insured_vehicles WHERE owner_id = ?',
        { playerId },
        function(results)
            if not results or #results == 0 then cb({}) return end
            local insuredPlates = {}
            for _, result in ipairs(results) do
                local insuredDateTimestamp = result.insured_at / 1000
                local expirationTimestamp = insuredDateTimestamp + (result.insurance_duration * 86400)
                table.insert(insuredPlates, {
                    plate = result.plate,
                    insuredUntil = os.date('%Y-%m-%d', expirationTimestamp),
                    insuranceType = result.insurance_duration .. " jours"
                })
            end
            cb(insuredPlates)
        end
    )
end)

ESX.RegisterServerCallback('assurance:checkVehicleInsurance', function(source, cb, plate)
    if not isValidPlate(plate) then cb(false) return end

    exports.oxmysql:fetch(
        'SELECT *, DATE_FORMAT(insured_at, "%d/%m/%Y") AS insured_date, DATE_FORMAT(insured_at + INTERVAL insurance_duration DAY, "%d/%m/%Y") AS expiration_date, TIMESTAMPDIFF(DAY, NOW(), insured_at + INTERVAL insurance_duration DAY) AS days_remaining FROM insured_vehicles WHERE plate = ? LIMIT 1',
        { plate },
        function(results)
            if not results or #results == 0 then cb(false) return end
            local insuranceInfo = results[1]
            exports.oxmysql:fetch(
                'SELECT firstname, lastname FROM users WHERE identifier = ? LIMIT 1',
                { insuranceInfo.owner_id },
                function(userResults)
                    if not userResults or #userResults == 0 then cb(false) return end
                    local userInfo = userResults[1]
                    cb(true, {
                        ownerName = userInfo.firstname .. " " .. userInfo.lastname,
                        insuredDate = insuranceInfo.insured_date,
                        expirationDate = insuranceInfo.expiration_date,
                        daysRemaining = insuranceInfo.days_remaining
                    })
                end
            )
        end
    )
end)

ESX.RegisterServerCallback('assurance:buyInsurance', function(source, cb, plate, price, duration)
    if not isValidPlate(plate) then cb(false, "Plaque invalide") return end
    local vip = exports.ryze_vip:GetVip(source)
    local canHaveDiscount = false
    if vip and vip.type then
        canHaveDiscount = true
    end

    if not canHaveDiscount then
        if not ALLOWED_PRICES[price] or not ALLOWED_DURATIONS[duration] then cb(false, "Offre invalide") return end
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false, "Joueur introuvable") return end

    playerOwnsVehicle(source, plate, function(owns)
        if not owns then cb(false, "Véhicule non possédé") return end

        exports.oxmysql:fetch('SELECT 1 FROM insured_vehicles WHERE plate = ? LIMIT 1', { plate }, function(existing)
            if existing and #existing > 0 then cb(false, "Véhicule déjà assuré") return end

                if xPlayer.getMoney() < price then cb(false, "Fonds insuffisants") return end

                xPlayer.removeMoney(price)

            exports.oxmysql:insert(
                'INSERT INTO insured_vehicles (plate, owner_id, insured_at, insurance_duration) VALUES (?, ?, NOW(), ?)',
                { plate, xPlayer.identifier, duration },
                function(insertedId)
                    if not insertedId then
                        xPlayer.addMoney(price)
                        cb(false, "Erreur lors de l'insertion en base de données")
                        return
                    end

                    local insuredDate = os.date("%d/%m/%Y")
                    local expirationDate = os.date("%d/%m/%Y", os.time() + (duration * 86400))
                    


                    local message = string.format(
                        "**Nouvelle assurance souscrite !**\nNom du joueur (License %s) : %s\nPlaque du véhicule : %s\nType d'assurance : %s\nDate de souscription : %s\nDate d'expiration : %s",
                        xPlayer.identifier, GetPlayerName(source), plate, duration .. " jours", insuredDate, expirationDate
                    )

                    Discord.sendLog("https://discord.com/api/webhooks/1503028368461791303/049PQkLcM5zWqdyirqn2o_1p86jm0lpMcB2sYobrS8CHXROmZaB2Yk6EeiAxVWLPCPnX", 
                        "Assurance", message)

                    TriggerClientEvent('assurance:refreshMenu', source)
                    cb(true)
                end
            )
        end)
    end)
end)