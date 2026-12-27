local rob = false
local robbers = {}
PlayersCrafting = {}
local CopsConnected = 0
ESX = exports["es_extended"]:getSharedObject()
WebhookURL = "https://discord.com/api/webhooks/1353164168454209637/7mIUNNKLAq86CEVeh0YJJGaF0wUfNfIPXLLq0O2u7GFfe4Upf6DNVCjB6KuJhTn99Rlv"

function SendWebHook(webhook, color, title, description, footer)
    local embed = {
        {
            ["color"] = color,
            ["title"] = title,
            ["description"] = description,
            ["footer"] = {
                ["text"] = footer,
            },
        }
    }
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({username = "Fleeca Bank", embeds = embed}), { ['Content-Type'] = 'application/json' })
end

-- Fonction helper pour notifier tous les policiers
local function NotifyPolice(message, robStorePos)
    local xPlayers = ESX.GetPlayers()
    for i = 1, #xPlayers do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        if xPlayer and xPlayer.job then
            if xPlayer.job.name == 'police' or xPlayer.job.name == "gn" then
                TriggerClientEvent('esx:showNotification', xPlayers[i], message)
                if robStorePos then
                    TriggerClientEvent('esx_vangelico_robbery:setblip', xPlayers[i], robStorePos)
                end
                TriggerClientEvent('esx_vangelico_robbery:killblip', xPlayers[i])
            end
        end
    end
end

-----------------------------------------------
-- EVENT: Annulation du braquage (trop loin)
-----------------------------------------------
RegisterServerEvent('esx_vangelico_robbery:toofar')
AddEventHandler('esx_vangelico_robbery:toofar', function(robb)
    local src = source
    rob = false
    local storeName = Stores[robb] and Stores[robb].nameofstore or "inconnu"
    NotifyPolice(_U('robbery_cancelled_at') .. storeName)
    if robbers[src] then
        TriggerClientEvent('esx_vangelico_robbery:toofarlocal', src)
        robbers[src] = nil
        TriggerClientEvent('esx:showNotification', src, _U('robbery_has_cancelled') .. storeName)
    end
end)

-----------------------------------------------
-- EVENT: Fin du braquage
-----------------------------------------------
RegisterServerEvent('esx_vangelico_robbery:endrob')
AddEventHandler('esx_vangelico_robbery:endrob', function(robb)
    local src = source
    rob = false
    local storeName = Stores[robb] and Stores[robb].nameofstore or "inconnu"
    NotifyPolice(_U('end'))
    if robbers[src] then
        TriggerClientEvent('esx_vangelico_robbery:robberycomplete', src)
        robbers[src] = nil
        TriggerClientEvent('esx:showNotification', src, _U('robbery_has_ended') .. storeName)
        local xPlayer = ESX.GetPlayerFromId(src)
        local description = "Le braquage de " .. storeName .. " a été terminé par " .. (xPlayer and xPlayer.getName() or "Inconnu") .. "\nID: " .. src .. "\nLicence: " .. (xPlayer and xPlayer.identifier or "N/A")
        SendWebHook(WebhookURL, 65280, "Braquage terminé", description, "Braquage de bijouterie")
    end
end)

-----------------------------------------------
-- EVENT: Lancement du braquage
-----------------------------------------------
RegisterServerEvent('esx_vangelico_robbery:rob')
AddEventHandler('esx_vangelico_robbery:rob', function(robb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xPlayers = ESX.GetPlayers()

    local coords = GetEntityCoords(GetPlayerPed(src))
    local storePos = Stores[robb] and Stores[robb].position or nil
    local distance = #(coords - vector3(storePos.x, storePos.y, storePos.z))
    if distance > 6 then
        DropPlayer(src, "Tu essayes de tricher sale batard")
        return
    end

    local item = xPlayer.getInventoryItem("cartebijouterie")
    if item == nil or item.count < 1 then
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas la carte de la bijouterie !")
        return
    end

    xPlayer.removeInventoryItem("cartebijouterie", 1)
    
    if Stores[robb] then
        local store = Stores[robb]
        if (os.time() - store.lastrobbed) < Config.SecBetwNextRob and store.lastrobbed ~= 0 then
            TriggerClientEvent('esx_vangelico_robbery:togliblip', src)
            TriggerClientEvent('esx:showNotification', src, _U('already_robbed') .. (Config.SecBetwNextRob - (os.time() - store.lastrobbed)) .. _U('seconds'))
            return
        end

        if not rob then
            rob = true
            -- Notifie les forces de l'ordre
            for i = 1, #xPlayers do
                local xPlayerPolice = ESX.GetPlayerFromId(xPlayers[i])
                if xPlayerPolice and xPlayerPolice.job then
                    if xPlayerPolice.job.name == 'police' or xPlayerPolice.job.name == "gn" then
                        TriggerClientEvent('ryzeJewelery:client:policeAlert', xPlayers[i])
                        TriggerClientEvent('esx_vangelico_robbery:setblip', xPlayers[i], store.position)
                    end
                end
            end

            TriggerClientEvent('esx:showNotification', src, _U('started_to_rob') .. store.nameofstore .. _U('do_not_move'))
            TriggerClientEvent('esx_vangelico_robbery:currentlyrobbing', src, robb)
            CancelEvent()
            Stores[robb].lastrobbed = os.time()
            robbers[src] = true
            local description = "Le braquage de " .. store.nameofstore .. " a été lancé par " .. xPlayer.getName() ..
                                "\nID: " .. src .. "\nLicence: " .. xPlayer.identifier ..
                                "\nOrganisation: " .. (xPlayer.job2 and xPlayer.job2.label or "N/A") ..
                                "\nMétier: " .. xPlayer.job.label
            SendWebHook(WebhookURL, 65280, "Braquage de bijouterie", description, "Braquage de bijouterie")
            if xPlayer then
                if xPlayer.job2 and xPlayer.job2.name ~= "unemployed2" then
                    exports.resource:AddPoints(
                        xPlayer.job2.name,
                        "heist",
                        "config_bijouterie",
                        "Braquage de bijouterie"
                    )
                end
            end
        else
            TriggerClientEvent('esx:showNotification', src, _U('robbery_already'))
        end
    end
end)

-----------------------------------------------
-- EVENT: Récupération des bijoux
-----------------------------------------------
RegisterServerEvent('esx_vangelico_robbery:gioielli')
AddEventHandler('esx_vangelico_robbery:gioielli', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local clean = true
    local distance

    if xPlayer then
        if robbers[src] then
            distance = #(GetEntityCoords(GetPlayerPed(src)) - vector3(-629.90356445312, -236.52456665039, 38.057052612305))
            if distance > 20 then
                clean = false
            end

            local random = math.random(Config.MinJewels, Config.MaxJewels)
            if clean then
                if xPlayer.canCarryItem("jewels", random) then
                    xPlayer.addInventoryItem('jewels', random)
                else
                    TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas assez de place dans votre inventaire !")
                end

                SendWebHook(WebhookURL, 16776960, "Récupération de bijoux", "Le joueur " .. xPlayer.getName() .. " (ID: " .. src .. ") a récupéré " .. random .. " bijoux.", "Braquage de bijouterie")
            else
                DropPlayer(src, "Sale batard tu crois tu vas avoir des diamants rendort toi")
            end
        else
            DropPlayer(src, "Tu crois j'avais pas sécurisé sa bouffon va réveille toi")
        end
    end
end)

-----------------------------------------------
-- EVENT: Vente des bijoux via Lester
-----------------------------------------------
RegisterServerEvent('lester:vendita')
AddEventHandler('lester:vendita', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local clean = true
    local distance

    if xPlayer then
        distance = #(GetEntityCoords(GetPlayerPed(src)) - vector3(-1100.3613, 2722.4285, 18.8004))
        if distance > 20 then
            clean = false
        end

        if clean then
            local quantity = xPlayer.getInventoryItem("jewels").count
            if quantity >= 1 then
                xPlayer.removeInventoryItem('jewels', quantity)
                xPlayer.addAccountMoney('black_money', Config.PriceForOneJewel * tonumber(quantity))
                SendWebHook(WebhookURL, 16711680, "Vente de bijoux", "Le joueur " .. xPlayer.getName() .. " (ID: " .. src .. ") a vendu " .. quantity .. " bijoux pour €" .. Config.PriceForOneJewel * tonumber(quantity) .. " d'argent sale.", "Vente de bijoux")
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas de bijoux à vendre !")
            end
        else
            DropPlayer(src, "Tu crois j'avais pas sécurisé sa bouffon va réveille toi")
        end
    end
end)

-----------------------------------------------
-- CALLBACK: Compte des policiers
-----------------------------------------------
ESX.RegisterServerCallback('esx_vangelico_robbery:conteggio', function(source, cb)
    local policeCount = #ESX.GetExtendedPlayers('job', 'police') + #ESX.GetExtendedPlayers('job', 'gn')
    local cops = policeCount
    cb(cops)
end)

-----------------------------------------------
-- CALLBACK: Récupérer le nombre d'un item
-----------------------------------------------
ESX.RegisterServerCallback('ryzeVangelico:getItemAmount', function(source, cb, item)
    local xPlayer = ESX.GetPlayerFromId(source)
    local item = xPlayer.getInventoryItem(item)
    if item == nil then
        cb(0)
    else
        cb(item.count)
    end
end)
