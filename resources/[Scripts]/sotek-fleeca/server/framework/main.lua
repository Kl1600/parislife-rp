CreateThread(function()
    ESX = {}

    if Fleeca.Framework == "esx" then
        TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
    end

    if Fleeca.Framework == "esx1.9" then
        ESX = exports['es_extended']:getSharedObject()
    end

    if Fleeca.Framework == "qbcore" then
        QBCore = {}
        QBCore = exports["qb-core"]:GetCoreObject()
    end

    if Fleeca.Framework == "standalone" then
        --import your framework
    end
end)

---GetItem
CreateThread(function()
    while RegisterServerCallback == nil do Wait(1) end

    RegisterServerCallback("Fleeca:GetItem", function(player, item_name, delete)
        if Fleeca.Framework == "esx" or Fleeca.Framework == "esx1.9" then
            local xPlayer = ESX.GetPlayerFromId(player)
            local haveItem = exports.ox_inventory:GetItem(player, item_name)

            if haveItem then
                if haveItem.count > 0 then
                    xPlayer.removeInventoryItem(item_name, 1)
                    return true
                else
                    return false
                end
            else
                return false
            end
        elseif Fleeca.Framework == "qbcore" then
            local xPlayer = QBCore.Functions.GetPlayer(player)

            if xPlayer.Functions.GetItemByName(item_name) ~= nil then
                if xPlayer.Functions.GetItemByName(item_name).amount then
                    return true
                end
            end
            return false
        elseif Fleeca.Framework == "standalone" then
            print(player)
        end
        return true
    end)
    RegisterServerCallback("Fleeca:GiveMoney", function(player, key, money, count)
        if not key or not Fleeca.Main[key] then
            print(("[Fleeca] [Security] Player %s tried to give money with invalid key: %s"):format(player, tostring(key)))
            return false
        end

        if Fleeca.Main[key].Robber ~= player then
            print(("[Fleeca] [Security] Player %s tried to give money but is NOT the robber for bank %s"):format(player, key))
            return false
        end

        if count ~= Fleeca.Money then
            print(("[Fleeca] [Security] Player %s tried to give invalid money amount: %s (expected %s)"):format(player, count, Fleeca.Money))
            return false
        end

        if Fleeca.Framework == "esx" or Fleeca.Framework == "esx1.9" then
            local xPlayer = ESX.GetPlayerFromId(player)
            if money == "money" then
                xPlayer.addAccountMoney("money", count)
            elseif money == "black_money" then
                xPlayer.addAccountMoney("black_money", count)
            else
                xPlayer.addInventoryItem(money, count)
            end
            return true
        elseif Fleeca.Framework == "qbcore" then
            local xPlayer = QBCore.Functions.GetPlayer(player)
            if money == "money" then
                xPlayer.Functions.AddMoney("cash", count)
            elseif money == "black_money" then
                xPlayer.Functions.AddMoney("blackmoney", count)
            else
                xPlayer.Functions.AddItem(money, count)
            end
            return true
        elseif Fleeca.Framework == "standalone" then
            if money == "money" then
                return true
            elseif money == "black_money" then
                return true
            else
                return true
            end
            return false
        end
        return false
    end)


    RegisterServerCallback("Fleeca:CheckForPolice", function(player)
        if Fleeca.Framework == "esx" or Fleeca.Framework == "esx1.9" then
            local cops = 0
            for r, z in pairs({"police", "gn"}) do
                local players = ESX.GetExtendedPlayers("job", z)
                for k,v in pairs(players) do
                    cops = cops + 1
                end
            end
            if cops >= Fleeca.PoliceNeeded then
                return true
            end

            return false
        elseif Fleeca.Framework == "qbcore" then
            local xPlayers = QBCore.Functions.GetQBPlayers()

            local cops = 0
            for k, v in pairs(xPlayers) do
                if v.PlayerData.job.name == Fleeca.PoliceJob and v.PlayerData.job.onduty then
                    cops = cops + 1
                end
            end
            if cops >= Fleeca.PoliceNeeded then
                return true
            end
            return false
        elseif Fleeca.Framework == "standalone" then
            return true
        end
        return false
    end)
end)

RegisterNetEvent("Fleeca:CallCops")
AddEventHandler("Fleeca:CallCops", function(key, name, coords)
    local pos = vector3(coords.x, coords.y, coords.z)
    if Fleeca.Main[key].electrical.done then
        for _, jobName in ipairs({"police", "gn"}) do
            exports["PRLF_discordRPC"]:AddDispatch({ -- ParislifeRP : appels vers la tablette shado (via le dispatch ParisLife)
                job = jobName,
                priority = "high",
                title = "Braquage de banque",
                description = Fleeca.PoliceMessage or "Un braquage de banque (Fleeca) est en cours !",
                code = "10-90",
                location = {
                    label = name,
                    coords = pos
                },
                time = 600
            })
        end
    end
end)
