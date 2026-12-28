ESX = exports.es_extended:getSharedObject()

local CARDEALER_WEBHOOK =
'concess'
AskSelling = {}

local function sendToDiscord(color, webhook, title, message, footer)
    if not webhook or webhook == "" then return end
    local embed = { {
        color = color or 16744192,
        title = title or "Concessionnaire",
        description = message or "",
        footer = { text = footer or "Paris life" }
    } }
    exports.PRLF_Logs:Post(webhook, function(err, text, headers) end, "POST",
        json.encode({ username = "Logs Concession", embeds = embed }),
        { ["Content-Type"] = "application/json" }
    )
end

function GeneratePlate()
    local generatedPlate
    local doBreak = false
    while true do
        Citizen.Wait(2)
        math.randomseed(GetGameTimer())
        generatedPlate = string.upper(GetRandomLetter(4) .. GetRandomNumber(4))
        -- Vérification synchrone pour bloquer la boucle tant qu'on a pas une plaque unique
        local result = MySQL.Sync.fetchScalar("SELECT 1 FROM owned_vehicles WHERE plate = @plate",
            { ['@plate'] = generatedPlate })
        if not result then doBreak = true end
        if doBreak then break end
    end
    return generatedPlate
end

RegisterCommand('GiveCarKey', function(source, args, RawCommand)
    if source ~= 0 then return end
    local targetPlayer = tonumber(args[1])
    local xPlayer = ESX.GetPlayerFromId(targetPlayer)
    if xPlayer then
        local modelName = args[2]
        if targetPlayer and modelName then
            local plate = GeneratePlate()
            local vehicleData = { model = GetHashKey(modelName), plate = plate }
            MySQL.Async.execute(
                "INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (@owner, @plate, @vehicle, 'car', 0)",
                {
                    ['@owner'] = xPlayer.identifier,
                    ['@plate'] = plate,
                    ['@vehicle'] = json.encode(vehicleData)
                })
            if GetResourceState('vConcessjob') == 'started' then
                exports.vConcessjob:RegisterKey(plate, targetPlayer)
            end
        end
    end
end)

local NumberCharset = {}
local Charset = {}
for i = 48, 57 do table.insert(NumberCharset, string.char(i)) end
for i = 65, 90 do table.insert(Charset, string.char(i)) end
for i = 97, 122 do table.insert(Charset, string.char(i)) end

function GetRandomNumber(length)
    Citizen.Wait(1)
    math.randomseed(GetGameTimer())
    if length > 0 then
        return GetRandomNumber(length - 1) .. NumberCharset[math.random(1, #NumberCharset)]
    else
        return ''
    end
end

function GetRandomLetter(length)
    Citizen.Wait(1)
    math.randomseed(GetGameTimer())
    if length > 0 then
        return GetRandomLetter(length - 1) .. Charset[math.random(1, #Charset)]
    else
        return ''
    end
end

RegisterServerEvent("ryze:askAPlayerVehicule")
AddEventHandler("ryze:askAPlayerVehicule", function(price, nom, model, playerId)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    local xTarget = ESX.GetPlayerFromId(playerId)

    if xPlayer.job.name ~= "cardealer" then
        return ConcessNotifyPlayer(_src, "Vous n'êtes pas employé de la concession")
    end

    if not xTarget then
        return ConcessNotifyPlayer(_src, "Le client n'est plus en ligne.")
    end

    -- ParislifeRP : un employé ne peut pas se vendre un véhicule à lui-même
    -- (la vente doit être faite par un collègue ou le patron)
    if tonumber(_src) == tonumber(playerId) then
        return ConcessNotifyPlayer(_src, "Vous ne pouvez pas vous vendre un véhicule à vous-même. Demandez à un collègue.")
    end

    MySQL.Async.fetchAll('SELECT name, price FROM vehicles WHERE model = @model', {
        ['@model'] = model
    }, function(result)
        if not result or #result == 0 then
            return ConcessNotifyPlayer(_src, "Ce modèle est introuvable.")
        end

        local dbVehicle = result[1]
        local dbPrice = tonumber(dbVehicle.price)
        local clientPrice = tonumber(price)

        -- Vérification Prix strict
        if dbPrice ~= clientPrice then
            return ConcessNotifyPlayer(_src, "Erreur de synchronisation prix.")
        end

        AskSelling[playerId] = {
            price = dbPrice,
            nom = dbVehicle.name,
            model = model,
            sender = xPlayer.getName(),
            senderID = _src,
            paymentStatus = "WAITING"
        }

        TriggerClientEvent("ryze:askAPlayerVehicule", xTarget.source, xTarget.source, dbPrice, dbVehicle.name, model,
            xPlayer.getName(), _src)
    end)
end)

RegisterServerEvent("ryze:acceptAPlayerVehicule")
AddEventHandler("ryze:acceptAPlayerVehicule", function(id)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)

    if not xPlayer then return end

    -- Vérification Anti-Spoofing
    if _src ~= id then
        DropPlayer(_src, "ID Mismatch")
        return
    end

    if not AskSelling[id] then
        return ConcessNotifyPlayer(_src, "Vous n'avez pas d'offre en cours")
    end

    local offerData = AskSelling[id]

    if offerData.paymentStatus ~= "WAITING" then return end
    offerData.paymentStatus = "PROCESSING"

    local buyPrice = offerData.price
    local sellPrice = math.floor(buyPrice * 1.10)
    local moneyAccount = xPlayer.getAccount('bank').money

    if moneyAccount < sellPrice then
        offerData.paymentStatus = "WAITING"
        return ConcessNotifyPlayer(_src, "Vous n'avez pas assez d'argent")
    end

    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_cardealer', function(account)
        if not account then
            offerData.paymentStatus = "WAITING"
            return ConcessNotifyPlayer(_src, "Erreur compte société")
        end

        xPlayer.removeAccountMoney("bank", sellPrice)
        account.removeMoney(buyPrice)
        account.addMoney(sellPrice)

        offerData.generatedPlate = GeneratePlate()
        offerData.paymentStatus = "PAID"

        local xSender = ESX.GetPlayerFromId(offerData.senderID)
        if xSender then
            ConcessNotifyPlayer(xSender.source, "Le joueur ~b~" .. xPlayer.getName() ..
                "~s~ a accepté et payé ~g~" .. sellPrice .. "€~s~")
        end

        ConcessNotifyPlayer(xPlayer.source, "Vous avez acheté le véhicule ~b~" .. offerData.nom .. "~s~ pour ~g~" ..
            sellPrice .. "€~s~")

        TriggerClientEvent("ryze:newCar", id, id, offerData.model, {
            name = offerData.model,
            salesperson = offerData.sender,
            price = sellPrice,
            plate = offerData.generatedPlate
        })

        local msg = ("**Véhicule :** %s\n**Prix :** %s€\n**Acheteur :** %s\n**Vendeur :** %s\n**Statut :** En attente de paiement 🕐")
            :format(offerData.nom, math.floor(offerData.price * 1.10), xPlayer.getName(), offerData.sender)
        sendToDiscord(16744192, CARDEALER_WEBHOOK,
            "Nouvelle demande de vente (En attente de paiement)",
            msg
            , "Paris life")
    end)
end)

RegisterServerEvent('ryze_cardealer:sellVehiclePlayer')
AddEventHandler('ryze_cardealer:sellVehiclePlayer', function(id, vehicleProps)
    local src = source
    local dateNow = os.date('%Y-%m-%d %H:%M')
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer then return end
    if not AskSelling[src] then return end

    local data = AskSelling[src]

    -- Check Paiement
    if data.paymentStatus ~= "PAID" then
        DropPlayer(src, "Payment Bypass Attempt")
        return
    end

    -- Check Modèle
    if GetHashKey(data.model) ~= vehicleProps.model then
        DropPlayer(src, "Model Mismatch Attempt")
        return
    end

    vehicleProps.plate = data.generatedPlate

    MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
        ['@owner']   = xPlayer.identifier,
        ['@plate']   = data.generatedPlate,
        ['@vehicle'] = json.encode(vehicleProps)
    }, function(rowsChanged)
        if rowsChanged > 0 then
            ConcessNotifyPlayer(src, "Véhicule reçu : ~g~" .. data.generatedPlate)
            local msg = ("**Vente véhicule effectuée ✅**\n**Véhicule :** %s\n**Plaque :** %s\n**Prix :** %s€\n**Acheteur :** %s\n**Vendeur :** %s\n**Date :** %s")
                :format(
                    data.nom, data.generatedPlate, math.floor(data.price * 1.10), xPlayer.getName(), data.sender, dateNow
                )
            sendToDiscord(16744192, CARDEALER_WEBHOOK, "Concessionnaire", msg, "Paris life")

            MySQL.Async.execute(
                'INSERT INTO open_car (label, value, NB, got, identifier) VALUES (@label, @value, @NB, @got, @identifier)',
                {
                    ['@label'] = 'Cles',
                    ['@value'] = data.generatedPlate,
                    ['@NB'] = 1,
                    ['@got'] = 'true',
                    ['@identifier'] =
                        xPlayer.identifier
                }, function(result)
                    TriggerClientEvent('vconcessjob:dNotifIcon', src,
                        "Vous avez reçu vos clés. 🔑", "Char_Parislife.png", 4000, "BLEU")
                end)

            MySQL.Async.execute(
                'INSERT INTO vehicle_sold (client, model, plate, soldby, date) VALUES (@client, @model, @plate, @soldby, @date)',
                {
                    ['@client'] = xPlayer.getName(),
                    ['@model'] = data.model,
                    ['@plate'] = data.generatedPlate,
                    ['@soldby'] = data.sender,
                    ['@date'] = dateNow
                })

            AskSelling[src] = nil
        else
            ConcessNotifyPlayer(src, "Erreur BDD")
        end
    end)
end)

RegisterServerEvent("ryze:cancelAPlayerVehicule")
AddEventHandler("ryze:cancelAPlayerVehicule", function(buyerId, sellerId)
    local xSeller = ESX.GetPlayerFromId(sellerId)
    if AskSelling[buyerId] then
        AskSelling[buyerId] = nil
        if xSeller then
            ConcessNotifyPlayer(xSeller.source, "L'offre a été annulée ou refusée.")
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    if AskSelling[src] then AskSelling[src] = nil end
end)

RegisterCommand('GiveCarKeyOffline', function(source, args, RawCommand)
    if source ~= 0 then return end

    local identifier = args[1]
    local modelName  = args[2]

    if not identifier or not modelName then
        print("[GiveCarKeyOffline] Usage: /GiveCarKeyOffline <identifier> <model>")
        return
    end

    local plate       = GeneratePlate()
    local vehicleData = { model = GetHashKey(modelName), plate = plate }

    MySQL.Async.execute(
        "INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (@owner, @plate, @vehicle, 'car', 1)",
        {
            ['@owner']   = identifier,
            ['@plate']   = plate,
            ['@vehicle'] = json.encode(vehicleData)
        },
        function(rowsChanged)
            if rowsChanged == 0 then
                print("[GiveCarKeyOffline] Erreur lors de l'insertion du véhicule.")
                return
            end

            print(("[GiveCarKeyOffline] Véhicule '%s' ajouté pour %s (plaque: %s)"):format(modelName, identifier, plate))

            MySQL.Async.execute(
                'INSERT INTO open_car (label, value, NB, got, identifier) VALUES (@label, @value, @NB, @got, @identifier)',
                {
                    ['@label']      = 'Cles',
                    ['@value']      = plate,
                    ['@NB']         = 1,
                    ['@got']        = 'true',
                    ['@identifier'] = identifier
                },
                function(keyRows)
                    if keyRows == 0 then
                        print("[GiveCarKeyOffline] Erreur lors de l'insertion des clés.")
                    else
                        print(("[GiveCarKeyOffline] Clés enregistrées pour %s"):format(identifier))
                    end
                end)
        end)
end)

RegisterCommand('GivePlaneKey', function(source, args, RawCommand)
    if source ~= 0 then return end
    local targetPlayer = tonumber(args[1])
    local xPlayer = ESX.GetPlayerFromId(targetPlayer)
    if xPlayer then
        local modelName = args[2]
        if targetPlayer and modelName then
            local plate = GeneratePlate()
            local vehicleData = { model = GetHashKey(modelName), plate = plate }
            MySQL.Async.execute(
                "INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (@owner, @plate, @vehicle, 'plane', 0)",
                {
                    ['@owner'] = xPlayer.identifier,
                    ['@plate'] = plate,
                    ['@vehicle'] = json.encode(vehicleData)
                })
            if GetResourceState('vConcessjob') == 'started' then
                exports.vConcessjob:RegisterKey(plate, targetPlayer)
            end
        end
    end
end)

-- Server-side mitigation for GTA5_b3751.exe+1176BE9 or GTA5_b3258.exe+1154C0D:
AddEventHandler("weaponDamageEvent", function(sender, data)
    if data.damageType == 2 and data.parentGlobalId == 0 then
        CancelEvent()
        DropPlayer(sender, "cheater") -- or any action against cheaters
    end
end)