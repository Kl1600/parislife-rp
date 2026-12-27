local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("boutique") then return end

ESX = exports[Boutique.Extended_Name]:getSharedObject()

AddEventHandler(Boutique.playerLoaded, function(source)
    local identifier = GetIdentifier(source)

    if identifier then
        local data = ExecuteSql('SELECT * FROM boutique WHERE citizenID = @citizenID', {
            ['@citizenID'] = identifier
        })
        if not data or not data[1] then
            ExecuteSql('INSERT INTO boutique (citizenID, points) VALUES (@citizenID, @points)', {
                ['@citizenID'] = identifier,
                ['@points'] = Boutique.NewArrivalCredit
            })
        end
    end
end)


local function CreateLogMessage(source, identifier, action, itemDesc, price, soldeAvant, soldeApres)
    local playerName = ""
    if source == 0 then
        playerName = "Console"
    else
        playerName = GetPlayerName(source) or "Inconnu"
    end
    
    local txt = string.format("👤 **Joueur:** %s", playerName)
    if source ~= 0 then
        txt = txt .. string.format(" (ID: %s)", source)
    end
    txt = txt .. string.format("\n🔑 **Identifier:** %s\n🛒 **Action:** %s\n📦 **Détail:** %s\n💰 **Valeur:** %s", identifier, action, itemDesc, price)
    
    if soldeAvant and soldeApres then
        txt = txt .. string.format("\n📉 **Solde avant:** %s\n📈 **Solde après:** %s", soldeAvant, soldeApres)
    elseif soldeApres then
        txt = txt .. string.format("\n💰 **Solde actuel:** %s", soldeApres)
    end
    
    return txt
end

function OPSEGKGKOEPPOEGKKEOPOEP(source, callback)
    local source = source
    local identifier = GetIdentifier(source)

    if identifier then
        local data = ExecuteSql('SELECT * FROM boutique WHERE citizenID = @citizenID', {
            ['@citizenID'] = identifier
        })
        if data and data[1] then
            callback(data[1].points)
        end
    else
        print("License identifier not found for player " .. source)
    end
end

RegisterNetEvent("OPSEGKGKOEPPOEGKKEOPOEP")
AddEventHandler("OPSEGKGKOEPPOEGKKEOPOEP", function()
    local source = source
    OPSEGKGKOEPPOEGKKEOPOEP(source, function(credits)
        local numCredits = tonumber(credits)
        TriggerClientEvent("ReceivePlayerCredit", source, numCredits)
    end)
end)

RegisterNetEvent("WSCSWSDDDFDFFS")
AddEventHandler("WSCSWSDDDFDFFS", function()
    local source = source
    local identifier = GetIdentifier(source)

    if identifier then
        local data = ExecuteSql('SELECT * FROM boutique WHERE citizenID = @citizenID', {
            ['@citizenID'] = identifier
        })
        if data and data[1] then
            TriggerClientEvent("ReceiveBoutiqueId", source, data[1].boutique_code)
        end
    else
        print("citizenID not found for player " .. source)
    end
end)



local activeLootboxes = {}
local transactionLocks = {}

local function LockPlayer(citizenId)
    if transactionLocks[citizenId] then
        return false
    end
    transactionLocks[citizenId] = true
    
    SetTimeout(5000, function()
        if transactionLocks[citizenId] then
            transactionLocks[citizenId] = nil
        end
    end)
    return true
end

local function UnlockPlayer(citizenId)
    transactionLocks[citizenId] = nil
end

AddEventHandler('playerDropped', function()
    local src = source
    local citizenId = GetIdentifier(src)
    if citizenId then
        UnlockPlayer(citizenId)
    end
    if activeLootboxes[src] then
        activeLootboxes[src] = nil
    end
end)

RegisterNetEvent("boutique:buyItem")
AddEventHandler("boutique:buyItem", function(type, itemIndex)
    local _source = source
    local citizenId = GetIdentifier(_source)
    if not citizenId then return end

    if not LockPlayer(citizenId) then
        TriggerClientEvent("b:Notify", _source, "~r~Veuillez patienter entre chaque achat.")
        return
    end

    local itemData = nil

    if type == "vehicle" then
        itemData = Boutique.Vehicles[itemIndex]
    elseif type == "helicopter" then
        itemData = Boutique.Helicopters[itemIndex]
    elseif type == "weapon" then
        itemData = Boutique.Weapons[itemIndex]
    elseif type == "money" then
        itemData = Boutique.Money[itemIndex]
    end

    if not itemData then return end

    local coinsToSubtract = itemData.coins

    OPSEGKGKOEPPOEGKKEOPOEP(_source, function(credits)
        local numCredits = tonumber(credits)
        if numCredits >= coinsToSubtract then
            local NewAmount = numCredits - coinsToSubtract

            local exec = ExecuteSql("UPDATE `boutique` SET `points`= @points WHERE citizenId = @citizenId", {
                ['@citizenId'] = citizenId,
                ['@points'] = NewAmount
            })

            TriggerClientEvent("ReceivePlayerCredit", _source, NewAmount)
            TriggerEvent('prlf:boutique:spent', citizenId, coinsToSubtract) -- ParislifeRP : commission du parrain

            if type == "vehicle" then
                local plate = GeneratePlate()
                local vehicleModel = GetHashKey(itemData.model)
                GiveVehicle(_source, citizenId, plate, "car", { model = vehicleModel, plate = plate, fuelLevel = 100.0 })
                SendToDiscord("vehicle", "Achat Véhicule", CreateLogMessage(_source, citizenId, "Achat Boutique", itemData.label, coinsToSubtract .. " Crédits", numCredits, NewAmount), "3447003")
                TriggerClientEvent("b:Notify", _source, Boutique.Notifications.BuyVeh .. " " .. itemData.label)
                exports.vConcessjob:RegisterKey(plate, _source)
            elseif type == "helicopter" then
                local plate = GeneratePlate()
                local vehicleModel = GetHashKey(itemData.model)
                GiveVehicle(_source, citizenId, plate, "plane", { model = vehicleModel, plate = plate, fuelLevel = 100.0 })
                SendToDiscord("vehicle", "Achat Hélicoptère", CreateLogMessage(_source, citizenId, "Achat Boutique", itemData.label, coinsToSubtract .. " Crédits", numCredits, NewAmount), "3447003")
                TriggerClientEvent("b:Notify", _source, Boutique.Notifications.BuyVeh .. " " .. itemData.label)
                exports.vConcessjob:RegisterKey(plate, _source)
            elseif type == "weapon" then
                GiveWeapon(_source, itemData.name)
                SendToDiscord("weapon", "Achat Arme", CreateLogMessage(_source, citizenId, "Achat Boutique", itemData.label, coinsToSubtract .. " Crédits", numCredits, NewAmount), "15158332")
                TriggerClientEvent("b:Notify", _source, Boutique.Notifications.BuyWeapon .. " " .. itemData.label)
            elseif type == "money" then
                GiveMoney(_source, itemData.count)
                SendToDiscord("money", "Achat Monnaie", CreateLogMessage(_source, citizenId, "Achat Boutique", itemData.label, coinsToSubtract .. " Crédits", numCredits, NewAmount), "3066993")
                TriggerClientEvent("b:Notify", _source, Boutique.Notifications.BuyMoney .. " " .. itemData.label)
            end
        else
            TriggerClientEvent("b:Notify", _source, Boutique.Notifications.NoCoins)
        end
        UnlockPlayer(citizenId)
    end)
end)

RegisterNetEvent("boutique:rollCase")
AddEventHandler("boutique:rollCase", function(caseIndex)
    local _source = source
    local citizenId = GetIdentifier(_source)
    if not citizenId then return end

    if not LockPlayer(citizenId) then
        TriggerClientEvent("b:Notify", _source, "~r~Veuillez patienter avant d'ouvrir une autre caisse.")
        return
    end

    local caseData = Boutique.Cases[caseIndex]
    if not caseData then return end

    local coinsToSubtract = caseData.coins

    OPSEGKGKOEPPOEGKKEOPOEP(_source, function(credits)
        local numCredits = tonumber(credits)
        if numCredits >= coinsToSubtract then
            local NewAmount = numCredits - coinsToSubtract

            local exec = ExecuteSql("UPDATE `boutique` SET `points`= @points WHERE citizenId = @citizenId", {
                ['@citizenId'] = citizenId,
                ['@points'] = NewAmount
            })

            TriggerClientEvent("ReceivePlayerCredit", _source, NewAmount)

            local roll = math.random(1, 100)
            local winIndex = 1
            for i, gain in ipairs(caseData.gains) do
                if roll <= gain.chance then
                    winIndex = i
                    break
                end
            end

            local wonItem = caseData.gains[winIndex]

            activeLootboxes[_source] = {
                caseName = caseData.label,
                item = wonItem,
                cost = coinsToSubtract, -- ParislifeRP : commission du parrain calculée à la récupération du gain
            }

            TriggerClientEvent("boutique:startCaseSpin", _source, caseIndex, winIndex)
        else
            TriggerClientEvent("b:Notify", _source, Boutique.Notifications.NoCoins)
        end
        UnlockPlayer(citizenId)
    end)
end)

RegisterNetEvent("boutique:claimCase")
AddEventHandler("boutique:claimCase", function(sell)
    local _source = source
    local citizenId = GetIdentifier(_source)
    if not citizenId then return end

    local lootboxData = activeLootboxes[_source]
    if not lootboxData then return end

    activeLootboxes[_source] = nil

    local wonItem = lootboxData.item

    local type = wonItem.type
    -- ParislifeRP : commission du parrain sur la dépense réelle (prix de la caisse moins les GoldCoins gagnés)
    local spentNet = (lootboxData.cost or 0) - ((type == "Coin" and tonumber(wonItem.item)) or 0)
    if spentNet > 0 then TriggerEvent('prlf:boutique:spent', citizenId, spentNet) end
    local dbData = ExecuteSql('SELECT * FROM boutique WHERE citizenID = @citizenID', { ['@citizenID'] = citizenId })
    local currentPoints = (dbData and dbData[1]) and dbData[1].points or "Inconnu"

    if type == "Vehicle" then
        local plate = GeneratePlate()
        local vehicleModel = GetHashKey(wonItem.item)
        GiveVehicle(_source, citizenId, plate, { model = vehicleModel, plate = plate, fuelLevel = 100.0 })
        SendToDiscord("lootbox", "Gain de Lootbox - Véhicule", CreateLogMessage(_source, citizenId, "Récupération Gain (Box: " .. lootboxData.caseName .. ")", wonItem.label, "Gratuit", nil, currentPoints), "10181046")
    elseif type == "Weapon" then
        GiveWeapon(_source, wonItem.item)
        SendToDiscord("lootbox", "Gain de Lootbox - Arme", CreateLogMessage(_source, citizenId, "Récupération Gain (Box: " .. lootboxData.caseName .. ")", wonItem.label, "Gratuit", nil, currentPoints), "10181046")
    elseif type == "Money" then
        GiveMoney(_source, wonItem.item)
        SendToDiscord("lootbox", "Gain de Lootbox - Argent", CreateLogMessage(_source, citizenId, "Récupération Gain (Box: " .. lootboxData.caseName .. ")", wonItem.label .. "$", "Gratuit", nil, currentPoints), "10181046")
    elseif type == "Coin" then
        local data = ExecuteSql('SELECT * FROM boutique WHERE citizenID = @citizenID', { ['@citizenID'] = citizenId })
        if data and data[1] then
            local CurrentAmount = data[1].points
            local NewAmount = CurrentAmount + wonItem.item
            ExecuteSql("UPDATE `boutique` SET `points`= @points WHERE citizenId = @citizenId", {
                ['@citizenId'] = citizenId,
                ['@points'] = NewAmount
            })
            TriggerClientEvent("ReceivePlayerCredit", _source, NewAmount)
            SendToDiscord("coins", "Gain de Lootbox - Crédits", CreateLogMessage(_source, citizenId, "Récupération Gain (Box: " .. lootboxData.caseName .. ")", wonItem.item .. " Crédits", "Gratuit", CurrentAmount, NewAmount), "15844367")
        end
    elseif type == "Item" then
        GiveItem(_source, wonItem.item, wonItem.count or 1)
        SendToDiscord("lootbox", "Gain de Lootbox - Objet", CreateLogMessage(_source, citizenId, "Récupération Gain (Box: " .. lootboxData.caseName .. ")", wonItem.label, "Gratuit", nil, currentPoints), "10181046")
    end
end)

RegisterCommand(Boutique.GiveCmdName, function(source, args, raw)
    local boutique_code = args[1]
    local point = args[2]

    if boutique_code == nil or point == nil then
        print("Usage : " .. Boutique.GiveCmdName .. " [code_boutique] [nbPoint]")
        return
    end

    if source == 0 then
        local result = ExecuteSql("SELECT * FROM boutique WHERE boutique_code = @boutique_code", {
            ['@boutique_code'] = boutique_code
        })

        if result and result[1] then
            local CurrentAmount = result[1].points
            local NewAmount = tonumber(CurrentAmount) + tonumber(point)

            local exec = ExecuteSql("UPDATE `boutique` SET `points`= @points WHERE boutique_code = @boutique_code", {
                ['@boutique_code'] = boutique_code,
                ['@points'] = NewAmount
            })

            if exec then
                print("Vous venez de donner " ..
                    tostring(point) ..
                    " à l'id boutique : " ..
                    tostring(boutique_code) .. "\nIl possède maintenant " .. tostring(NewAmount) .. " Points boutique")
                SendToDiscord("givepoint", "Give Console", CreateLogMessage(source, "Console", "Give Commande", "Ajout vers ID Boutique: " .. boutique_code, point .. " Crédits", CurrentAmount, NewAmount), "15158332")
            else
                print("Erreur lors de la mise à jour de la base de données")
            end
        else
            print("Erreur: Aucune donnée retournée de la requête SQL")
        end
    else
        print("La commande n'est pas autorisé ici!")
    end
end, false)


local NumberCharset = {}
local Charset = {}

for i = 48, 57 do table.insert(NumberCharset, string.char(i)) end
for i = 65, 90 do table.insert(Charset, string.char(i)) end
for i = 97, 122 do table.insert(Charset, string.char(i)) end

function GeneratePlate()
    local generatedPlate
    local doBreak = false

    while true do
        Citizen.Wait(2)
        math.randomseed(GetGameTimer())
        generatedPlate = GenerateFormattedPlate(Boutique.PlateFormat)
        tablesql = Boutique.TableNameVehicle

        local result = ExecuteSql("SELECT 1 FROM " .. tablesql .. " WHERE plate = '" .. generatedPlate .. "'")
        if result[1] == nil then
            doBreak = true
        end

        if doBreak then
            break
        end
    end

    return generatedPlate
end

function GenerateFormattedPlate(format)
    local plate = ""
    for i = 1, #format do
        local char = format:sub(i, i)
        if char == "L" then
            plate = plate .. string.upper(GetRandomLetter(1))
        elseif char == "N" then
            plate = plate .. GetRandomNumber(1)
        end
    end
    return plate
end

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
        return GetRandomLetter(length - 1) .. string.upper(Charset[math.random(1, #Charset)]) -- Conversion en majuscules
    else
        return ''
    end
end

function ExecuteSql(query, params)
    local IsBusy = true
    local result = nil
    if Boutique.Mysql == "oxmysql" then
        if MySQL == nil then
            exports.oxmysql:execute(query, params, function(data)
                result = data
                IsBusy = false
            end)
        else
            MySQL.query(query, params, function(data)
                result = data
                IsBusy = false
            end)
        end
    elseif Boutique.Mysql == "ghmattimysql" then
        exports.ghmattimysql:execute(query, params, function(data)
            result = data
            IsBusy = false
        end)
    elseif Boutique.Mysql == "mysql-async" then
        MySQL.Async.fetchAll(query, params, function(data)
            result = data
            IsBusy = false
        end)
    end
    while IsBusy do
        Citizen.Wait(0)
    end
    return result
end
