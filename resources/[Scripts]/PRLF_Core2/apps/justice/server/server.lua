local _ENV = PRLF2_Env('justice') -- PRLF_Core2 : environnement isolé (PRLF_Justice)
local ESX = exports["es_extended"] and exports["es_extended"]:getSharedObject() or nil

TriggerEvent('esx_society:registerSociety',
    'justice', 'Justice',
    'society_justice', 'society_justice', 'society_justice',
    { type = 'private' }
)


local function requireJustice(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.job and xPlayer.job.name == 'justice', xPlayer
end

local function notify(src, msg)
    TriggerClientEvent('esx:showNotification', src, msg)
end


RegisterServerEvent('ryze_justicerenfortkaito')
AddEventHandler('ryze_justicerenfortkaito', function(coords, raison)
    local _src = source
    local ok, xPlayer = requireJustice(_src)
    if not ok then return end

    local xPlayers = ESX.GetPlayers()
    local name = xPlayer.getName() or GetPlayerName(_src) or "Agent"

    for i = 1, #xPlayers do
        local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
        if thePlayer and thePlayer.job and thePlayer.job.name == 'justice' then
            TriggerClientEvent('renfort:setBlip', xPlayers[i], coords, raison, name)
        end
    end
end)

RegisterServerEvent('ryze_gjoireijogoijerigService')
AddEventHandler('ryze_gjoireijogoijerigService', function(stateCode)
    local _src = source
    local ok, xPlayer = requireJustice(_src)
    if not ok then return end

    local xPlayers = ESX.GetPlayers()
    local name = xPlayer.getName() or GetPlayerName(_src) or "Agent"

    for i = 1, #xPlayers do
        local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
        if thePlayer and thePlayer.job and thePlayer.job.name == 'justice' then
            TriggerClientEvent('ryze_gjoireijogoijerigServiceeee', thePlayer.source, stateCode, name)
        end
    end
end)


RegisterNetEvent('ryzeJusticekaitovip:confiscatePlayerItem')
AddEventHandler('ryzeJusticekaitovip:confiscatePlayerItem', function(target, itemType, itemName, amount)
    local _src = source
    local ok, sourceXPlayer = requireJustice(_src)
    if not ok then return end

    local targetXPlayer = ESX.GetPlayerFromId(target)
    if not targetXPlayer then return end

    amount = tonumber(amount or 0) or 0
    if amount < 0 then amount = 0 end

    if itemType == 'item_standard' then
        if amount <= 0 then return notify(_src, "~r~Quantité invalide") end
        local targetItem = targetXPlayer.getInventoryItem(itemName)
        local sourceItem = sourceXPlayer.getInventoryItem(itemName)

        if (targetItem.count or 0) >= amount then
            targetXPlayer.removeInventoryItem(itemName, amount)
            sourceXPlayer.addInventoryItem(itemName, amount)
            notify(_src, ("Vous avez confisqué ~b~x%d~s~ %s."):format(amount, sourceItem.label))
            notify(target, ("Quelqu'un vous a pris ~b~x%d~s~ %s."):format(amount, sourceItem.label))
        else
            notify(_src, "~r~Quantité invalide")
        end
    elseif itemType == 'item_account' then
        if amount <= 0 then return notify(_src, "~r~Montant invalide") end
        targetXPlayer.removeAccountMoney(itemName, amount)
        sourceXPlayer.addAccountMoney(itemName, amount)
        notify(_src, ("Vous avez confisqué ~b~%d~s~ de ~b~%s~s~."):format(amount, itemName))
        notify(target, ("Quelqu'un vous a confisqué ~b~%d~s~ de ~b~%s~s~."):format(amount, itemName))
    elseif itemType == 'item_weapon' then
        local ammo = amount or 0
        targetXPlayer.removeWeapon(itemName, ammo)
        sourceXPlayer.addWeapon(itemName, ammo)
        notify(_src, ("Vous avez confisqué ~b~%s~s~ avec ~b~%d~s~ balle(s)."):format(ESX.GetWeaponLabel(itemName), ammo))
        notify(target,
            ("Quelqu'un vous a confisqué ~b~%s~s~ avec ~b~%d~s~ balle(s)."):format(ESX.GetWeaponLabel(itemName), ammo))
    end
end)

ESX.RegisterServerCallback('kaitovip:getOtherPlayerData', function(source, cb, target)
    local ok = requireJustice(source)
    if not ok then return cb({}) end

    local xPlayer = ESX.GetPlayerFromId(target)
    if not xPlayer then return cb({}) end

    notify(target, "~r~Quelqu'un vous fouille")

    cb({
        name      = xPlayer.getName(),
        job       = xPlayer.job and xPlayer.job.label or '',
        grade     = xPlayer.job and xPlayer.job.grade_label or '',
        inventory = xPlayer.getInventory(),
        accounts  = xPlayer.getAccounts(),
        weapons   = xPlayer.getLoadout()
    })
end)



RegisterNetEvent("ryze:depositStuffJustice")
AddEventHandler("ryze:depositStuffJustice", function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer then
        if xPlayer.getJob().name == "justice" then
            local inv = exports.ox_inventory:GetInventoryItems(_source)
            for k, v in pairs(inv) do
                if v.metadata and v.metadata.ryzeDetected then
                    exports.ox_inventory:RemoveItem(_source, v.name, v.count)
                end
            end
        end
    end
end)

RegisterNetEvent('ryze:armurerieJustice')
AddEventHandler('ryze:armurerieJustice', function(item, count)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer then
        if xPlayer.getJob().name == "justice" then
            exports.ox_inventory:AddItem(source, item, count, {
                description = "Arme de " .. xPlayer.getName() .. "\nMétier: " .. xPlayer.getJob().label,
                ryzeDetected = true
            })
            TriggerClientEvent('esx:showNotification', source, "Vous avez reçu votre arme~b~")
        else
            print("Une personne a essayer d'utiliser le système de give justice", source, item, count, xPlayer.getName())
            DropPlayer(_source, "Vous ne faites pas partie de la Justice")
        end
    end
end)


local discordDetected =
"https://discord.com/api/webhooks/1332493249054511186/t8IDxwRKXWHGgFOQX8RPrLTE8EWRLV1IVCir4NwOLYrPCIlCbj33LkhLoW_gh3dTk49W"
local function sendToDiscord(webhookUrl, title, description, color)
    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = color,
            ["footer"] = {
                ["text"] = os.date("%d/%m/%Y - %H:%M:%S") .. " • Ryze :) (Pas de SK Justice)"
            }
        }
    }

    PerformHttpRequest(webhookUrl, function(err, text, headers) end, 'POST', json.encode({
        username = "Justice",
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

local hook = exports.ox_inventory:registerHook('swapItems', function(payload)
    local source = payload.source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not payload then
        return false
    end

    if not xPlayer then
        return false
    end

    if payload.toInventory == payload.fromInventory then
        return true
    end

    local function checkAndBlockTransfer(slot, slotType)
        if slot and type(slot) == "table" and slot.metadata and type(slot.metadata) == "table" and slot.metadata.ryzeDetected then
            local logMessage = string.format(
                "**Tentative de transfert détectée :\nInformations :**\n\n" ..
                "- **Id du joueur** : %s\n" ..
                "- **Policier** : %s\n" ..
                "- **Métier** : %s\n" ..
                "- **Grade** : %s\n" ..
                "- **Numéro de grade** : %s\n" ..
                "- **Identifiant du joueur** : %s\n\n**Objet:**\n" ..
                "- **Label** : %s\n" ..
                "- **Objet** : %s\n" ..
                "- **Quantité** : %d\n" ..
                "- **Poids** : %d\n" ..
                "- **Action** : %s\n" ..
                "- **Numéro de série** : %s\n" ..
                "- **Enregistré par** : %s\n" ..
                "- **Inventaire source** : %s\n" ..
                "- **Inventaire cible** : %s\n" ..
                "- **Type de slot** : %s",
                payload.source,
                xPlayer.getName(),
                xPlayer.getJob().label,
                xPlayer.getJob().grade_label,
                xPlayer.getJob().grade,
                xPlayer.identifier,
                slot.label or "Inconnu",
                slot.name or "Inconnu",
                slot.count or 1,
                slot.weight or 0,
                payload.action or "Inconnue",
                slot.metadata.serial or "Aucun",
                slot.metadata.registered or "Aucun",
                payload.fromInventory or "Inconnu",
                payload.toInventory or "Inconnu",
                slotType
            )

            sendToDiscord(discordDetected, "🔴 Détection de transfert d'objet (Registered)", logMessage, 16711680)
            TriggerClientEvent("esx:showNotification", source,
                "~r~Votre tentative vient d'être envoyée à l'équipe staff !")
            return true
        end
        return false
    end

    if payload.fromSlot and type(payload.fromSlot) == "table" then
        if checkAndBlockTransfer(payload.fromSlot, "source") then
            return false
        end
    end

    if payload.toSlot and type(payload.toSlot) == "table" then
        if checkAndBlockTransfer(payload.toSlot, "destination") then
            return false
        end
    end

    return true
end, {})

RegisterNetEvent('justice:sendAnnouncement')
AddEventHandler('justice:sendAnnouncement', function(type, customMsg)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if xPlayer.job.name ~= 'justice' then return end

    local senderName = xPlayer.getName()

    TriggerClientEvent('justice:receiveAnnouncement', -1, type, customMsg, senderName)
end)


PRLF2_Done('justice') -- PRLF_Core2 : fichier chargé jusqu'au bout
