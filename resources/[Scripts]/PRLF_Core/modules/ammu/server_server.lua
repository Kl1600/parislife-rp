local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ammu") then return end

ESX = exports["es_extended"]:getSharedObject()

-- Envoi de notifications via webhook
local function sendWebhook(title, description, footer)
    local embeds = {
        {
            ["title"] = "**" .. title .. "**",
            ["description"] = description,
            ["type"] = "rich",
            ["color"] = 49151,
            ["footer"] = { ["text"] = footer }
        }
    }
    PerformHttpRequest("https://discord.com/api/webhooks/1277038654073606216/u0Og97ruc_ovDhFKzLu-GUv2zlFdhQDkCNiO0x_6Y_oeVs6TG0Q7-qF5u_9qSGf4BKfk", function(err, text, headers) end, 'POST', json.encode({ embeds = embeds }), { ['Content-Type'] = 'application/json' })
end


RegisterServerEvent("ryze_ammu:buySecuredPerms")
AddEventHandler("ryze_ammu:buySecuredPerms", function(index)
    local _source = source
    print(("[ryze_ammu] [Perms] >> Achat arme perms demandé | source: %d | index: %s"):format(_source, tostring(index)))

    local vip = exports.ryze_vip:GetVip(_source)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        print(("[ryze_ammu] [Perms] >> REFUS: xPlayer introuvable pour source %d"):format(_source))
        return
    end

    local playerMoney = xPlayer.getAccount('bank').money
    local dataWeapon = {}
    local distance = nil
    local haveVIP = false
    local inZone = false

    local ped = GetPlayerPed(_source)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        print(("[ryze_ammu] [Perms] >> REFUS: ped invalide pour source %d"):format(_source))
        return
    end
    local playerCoords = GetEntityCoords(ped)

    for k,v in pairs(Config.Pos) do
        distance = #(playerCoords - v.Coords)
        if distance <= 10.0 then
            inZone = true
            break
        end
    end

    if not inZone then
        print(("[ryze_ammu] [Perms] >> REFUS (CHEAT): %s hors zone (distance: %.1f)"):format(xPlayer.identifier, distance or -1))
        DropPlayer(_source, "Cheater !")
        return
    end

    if index then
        if Config.Weapon[index] then
            dataWeapon = Config.Weapon[index]
        end
    end

    print(("[ryze_ammu] [Perms] >> Joueur: %s | Arme: %s | Prix: %s | Argent: %d | VIP actuel: %s"):format(
        xPlayer.identifier, tostring(dataWeapon.Name), tostring(dataWeapon.Price), playerMoney, vip and vip.type or "aucun"
    ))

    if dataWeapon.Price then
        if dataWeapon.VIP then
            for k,v in pairs(dataWeapon.VIP) do
                if vip and type(vip) == "table" and v == vip.type then
                    haveVIP = true
                    break
                end
            end
        else
            haveVIP = true
        end
    end

    if haveVIP then
        if playerMoney >= dataWeapon.Price then
            local item = exports.ox_inventory:GetItem(_source, dataWeapon.Name, nil, false)
            print(("[ryze_ammu] [Perms] >> Item en inventaire: count=%s"):format(item and tostring(item.count) or "nil"))
            if item then
                if item.count == 0 then
                    if not xPlayer.canCarryItem(dataWeapon.Name, 1) then
                        print(("[ryze_ammu] [Perms] >> REFUS: inventaire plein pour %s"):format(xPlayer.identifier))
                        TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas assez de place dans votre inventaire !")
                        return
                    end

                    print(("[ryze_ammu] [Perms] >> PAIEMENT: retrait de %d€ pour arme perms %s"):format(dataWeapon.Price, dataWeapon.Name))
                    xPlayer.removeAccountMoney('bank', dataWeapon.Price)
                    exports.ox_inventory:AddItem(_source, dataWeapon.Name, 1, {
                        perms = true,
                    })
                    print(("[ryze_ammu] [Perms] >> SUCCÈS: %s a acheté l'arme perms %s pour %d€"):format(xPlayer.identifier, dataWeapon.Name, dataWeapon.Price))
                    TriggerClientEvent("ryze:refreshWeaponData", _source)
                    TriggerClientEvent('prlf_core:ammu:notify', _source, "Vous avez acheté 1x - "..dataWeapon.Label)
                else
                    print(("[ryze_ammu] [Perms] >> REFUS: %s possède déjà cette arme perms (count=%d)"):format(xPlayer.identifier, item.count))
                    TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous avez déjà cette arme permanente !")
                end
            end
        else
            print(("[ryze_ammu] [Perms] >> REFUS: pas assez d'argent (%d€ requis, %d€ dispo) pour %s"):format(dataWeapon.Price, playerMoney, xPlayer.identifier))
            TriggerClientEvent('prlf_core:ammu:notify', _source, _U("NoMoney"))
        end
    else
        print(("[ryze_ammu] [Perms] >> REFUS: VIP insuffisant pour %s (VIP actuel: %s)"):format(xPlayer.identifier, vip and vip.type or "aucun"))
        TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas le VIP requis pour acheter cette arme !")
    end
end)

RegisterNetEvent("ryze_ammu:dropSecuredPerms")
AddEventHandler("ryze_ammu:dropSecuredPerms", function(slot)
    local _source = source
    print(("[ryze_ammu] [Drop Perms] >> Dépôt arme perms demandé | source: %d | slot: %s"):format(_source, tostring(slot)))

    local vip = exports.ryze_vip:GetVip(_source)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        print(("[ryze_ammu] [Drop Perms] >> REFUS: xPlayer introuvable pour source %d"):format(_source))
        return
    end
    local distance = nil
    local inZone = false

    local ped = GetPlayerPed(_source)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        print(("[ryze_ammu] [Drop Perms] >> REFUS: ped invalide pour source %d"):format(_source))
        return
    end
    local playerCoords = GetEntityCoords(ped)

    for k,v in pairs(Config.Pos) do
        distance = #(playerCoords - v.Coords)
        if distance <= 10.0 then
            inZone = true
            break
        end
    end

    if not inZone then
        print(("[ryze_ammu] [Drop Perms] >> REFUS (CHEAT): %s hors zone (distance: %.1f)"):format(xPlayer.identifier, distance or -1))
        DropPlayer(_source, "Cheater !")
        return
    end

    local ItemSlot = exports.ox_inventory:GetSlot(_source, slot)
    print(("[ryze_ammu] [Drop Perms] >> Slot récupéré: %s"):format(ItemSlot and ItemSlot.name or "nil"))

    if ItemSlot then
        if ItemSlot.metadata and ItemSlot.metadata.perms then
            print(("[ryze_ammu] [Drop Perms] >> DÉPÔT: retrait de %s (perms=true) pour %s"):format(ItemSlot.name, xPlayer.identifier))
            exports.ox_inventory:RemoveItem(_source, ItemSlot.name, 1, nil, ItemSlot.slot)
            print(("[ryze_ammu] [Drop Perms] >> SUCCÈS: %s a déposé l'arme perms %s"):format(xPlayer.identifier, ItemSlot.name))
            TriggerClientEvent("ryze:refreshWeaponData", _source)
            TriggerClientEvent('prlf_core:ammu:notify', _source, "Vous avez déposé 1x - "..ItemSlot.label)
            if Config.Webhook.State then
                sendWebhook(
                    _U("Log:Title"),
                    "**[ParisLife Ammunation]**\n\n" ..
                    "**Nom IG:** " .. xPlayer.getName() .. "\n" ..
                    "**ID:** " .. xPlayer.getIdentifier() .. "\n" ..
                    "**Nom:** " .. GetPlayerName(_source) .. "\n" ..
                    "**Arme déposée:** " .. ItemSlot.label .. " (" .. ItemSlot.name .. ")\n" ..
                    "**Distance point de dépôt (Anti cheat): **".. distance.."\n"..
                    "**VIP:** ".. json.encode(vip),
                    _U("Log:Footer")
                )
            end
        else
            print(("[ryze_ammu] [Drop Perms] >> REFUS: slot %s n'est pas une arme perms pour %s"):format(ItemSlot.name, xPlayer.identifier))
            TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Cette arme n'est pas une arme perms !")
        end
    else
        print(("[ryze_ammu] [Drop Perms] >> REFUS: slot %s vide pour %s"):format(tostring(slot), xPlayer.identifier))
        TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Cet emplacement est vide !")
    end
end)

RegisterNetEvent('ryze_ammu:buySecured')
AddEventHandler('ryze_ammu:buySecured', function(index)
    local _source = source
    print(("[ryze_ammu] [Secured] >> Achat arme VIP demandé | source: %d | index: %s"):format(_source, tostring(index)))

    local vip = exports.ryze_vip:GetVip(_source)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        print(("[ryze_ammu] [Secured] >> REFUS: xPlayer introuvable pour source %d"):format(_source))
        return
    end

    local playerMoney = xPlayer.getAccount('bank').money
    local Number = 1
    local inZone = false
    local haveVIP = false
    local dataWeapon = {}
    local distance = nil

    local ped = GetPlayerPed(_source)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        print(("[ryze_ammu] [Secured] >> REFUS: ped invalide pour source %d"):format(_source))
        return
    end
    local playerCoords = GetEntityCoords(ped)

    for k,v in pairs(Config.Pos) do
        distance = #(playerCoords - v.Coords)
        if distance <= 10.0 then
            inZone = true
            break
        end
    end

    if not inZone then
        print(("[ryze_ammu] [Secured] >> REFUS (CHEAT): %s hors zone (distance: %.1f)"):format(xPlayer.identifier, distance or -1))
        DropPlayer(_source, "Cheater !")
        return
    end

    if index then
        if Config.Weapon[index] then
            dataWeapon = Config.Weapon[index]
        end
    end

    print(("[ryze_ammu] [Secured] >> Joueur: %s | Arme: %s | Prix: %s | Argent: %d | VIP: %s"):format(
        xPlayer.identifier, tostring(dataWeapon.Name), tostring(dataWeapon.Price), playerMoney, vip and vip.type or "aucun"
    ))

    if dataWeapon.Price then
        if dataWeapon.VIP then
            for k,v in pairs(dataWeapon.VIP) do
                if vip and type(vip) == "table" and v == vip.type then
                    haveVIP = true
                    break
                end
            end
        else
            haveVIP = true
        end

        if dataWeapon.Limit and dataWeapon.Limit.count then
            local rWeapon = GetDataWithWeapon(_source, dataWeapon.Name)
            local countWeapon = rWeapon and #rWeapon or 0
            print(("[ryze_ammu] [Secured] >> Vérif limite 31j: %s | slots utilisés: %d / %d"):format(dataWeapon.Name, countWeapon, dataWeapon.Limit.count))
            if rWeapon ~= nil then
                if countWeapon >= dataWeapon.Limit.count then
                    print(("[ryze_ammu] [Secured] >> REFUS: limite de slots atteinte pour %s (%d/%d)"):format(xPlayer.identifier, countWeapon, dataWeapon.Limit.count))
                    TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez aucun slot disponible !")
                    return
                end
            end
        end

        if haveVIP then
            if playerMoney >= dataWeapon.Price then
                if not xPlayer.canCarryItem(dataWeapon.Name, Number) then
                    print(("[ryze_ammu] [Secured] >> REFUS: inventaire plein pour %s"):format(xPlayer.identifier))
                    TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas assez de place dans votre inventaire !")
                    return
                end

                print(("[ryze_ammu] [Secured] >> PAIEMENT: retrait de %d€ pour %s"):format(dataWeapon.Price, dataWeapon.Name))
                if Config.itemWeapon then
                    xPlayer.addInventoryItem(dataWeapon.Name, Number)
                else
                    xPlayer.addWeapon(dataWeapon.Name, Number)
                end
                xPlayer.removeAccountMoney('bank', dataWeapon.Price)

                if dataWeapon.Limit and dataWeapon.Limit.time then
                    buyWeaponVIP(_source, dataWeapon.Name, dataWeapon.Limit.time)
                    print(("[ryze_ammu] [Secured] >> Limite 31j enregistrée pour %s (%s)"):format(xPlayer.identifier, dataWeapon.Name))
                end

                print(("[ryze_ammu] [Secured] >> SUCCÈS: %s a acheté %dx %s pour %d€"):format(xPlayer.identifier, Number, dataWeapon.Name, dataWeapon.Price))
                TriggerClientEvent("ryze:refreshWeaponData", _source)
                TriggerClientEvent('prlf_core:ammu:notify', _source, "Vous avez acheté "..Number.."x - "..dataWeapon.Label)
                if Config.Webhook.State then
                    sendWebhook(
                        _U("Log:Title"),
                        "**[ParisLife Ammunation]**\n\n" ..
                        "**Nom IG:** " .. xPlayer.getName() .. "\n" ..
                        "**ID:** " .. xPlayer.getIdentifier() .. "\n" ..
                        "**Nom:** " .. GetPlayerName(_source) .. "\n" ..
                        "**Arme achetée:** " .. dataWeapon.Label .. " (" .. dataWeapon.Name .. ")\n" ..
                        "**Prix:** " .. dataWeapon.Price .. "€\n" ..
                        "**Argent restant:** " .. xPlayer.getMoney() .. "€\n"..
                        "**Distance point d'achat (Anti cheat): **".. distance.."\n"..
                        "**VIP:** ".. json.encode(vip),
                        _U("Log:Footer")
                    )
                end
            else
                print(("[ryze_ammu] [Secured] >> REFUS: pas assez d'argent (%d€ requis, %d€ dispo) pour %s"):format(dataWeapon.Price, playerMoney, xPlayer.identifier))
                TriggerClientEvent('prlf_core:ammu:notify', _source, _U("NoMoney"))
            end
        else
            print(("[ryze_ammu] [Secured] >> REFUS: VIP insuffisant pour %s (VIP actuel: %s)"):format(xPlayer.identifier, vip and vip.type or "aucun"))
            TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas le VIP requis pour acheter cette arme !")
        end
    end
end)


                
-- Hook plus strict qui bloque TOUS les mouvements d'armes perms
local hookId = exports.ox_inventory:registerHook('swapItems', function(payload)
    local sourcePlayer = payload.source
    
    local function hasPermsWeapon(slot)
        if type(slot) ~= "table" then
            return false
        end
        
        return slot and slot.metadata and slot.metadata.perms
    end
    
    local function hasValidVip(playerId)
        local vipCheck = exports.ryze_vip:GetVip(playerId)
        return vipCheck and vipCheck.type and (vipCheck.type == "secret" or vipCheck.type == "secrett")
    end
    
    if hasPermsWeapon(payload.fromSlot) then
        if not hasValidVip(sourcePlayer) then
            exports.ox_inventory:RemoveItem(sourcePlayer, payload.fromSlot.name, payload.fromSlot.count, payload.fromSlot.metadata)
            TriggerClientEvent('prlf_core:ammu:notify', sourcePlayer, "Arme perms retirée - VIP insuffisant")
            return false
        end
        
        if payload.fromInventory ~= payload.toInventory then
            TriggerClientEvent('prlf_core:ammu:notify', sourcePlayer, "Les armes perms ne peuvent pas quitter votre inventaire !")
            return false
        end
    end
    
    if hasPermsWeapon(payload.toSlot) then
        if not hasValidVip(sourcePlayer) then
            exports.ox_inventory:RemoveItem(sourcePlayer, payload.toSlot.name, payload.toSlot.count, payload.toSlot.metadata)
            TriggerClientEvent('prlf_core:ammu:notify', sourcePlayer, "Arme perms retirée - VIP insuffisant")
            return false
        end
        
        if payload.fromInventory ~= payload.toInventory then
            TriggerClientEvent('prlf_core:ammu:notify', sourcePlayer, "Cette arme perms doit rester dans votre inventaire !")
            return false
        end
    end
    
    return true
end, {
    print = false,
})

AddEventHandler('ox_inventory:openedInventory', function(playerId, inventoryId)
    if playerId then
        local playerItems = exports.ox_inventory:GetInventoryItems(playerId)
        if playerItems then
            local vipCheck = exports.ryze_vip:GetVip(playerId)
            local hasVip = vipCheck and vipCheck.type

            for _, item in pairs(playerItems) do
                if item.metadata and item.metadata.perms then
                    if hasVip then
                        if not (vipCheck.type == "secret" or vipCheck.type == "secrett") then
                            exports.ox_inventory:RemoveItem(playerId, item.name, item.count, item.metadata)
                            TriggerClientEvent('prlf_core:ammu:notify', playerId, "Une arme perms a été retirée - VIP expiré")
                        end
                    else
                        exports.ox_inventory:RemoveItem(playerId, item.name, item.count, item.metadata)
                        TriggerClientEvent('prlf_core:ammu:notify', playerId, "Une arme perms a été retirée - VIP expiré")
                    end
                end
            end

        end
    end
end)

exports.ox_inventory:registerHook('useItem', function(payload)
    if payload.metadata and payload.metadata.perms then
        local vipCheck = exports.ryze_vip:GetVip(payload.source)
        local hasValidVip = vipCheck and vipCheck.type and (vipCheck.type == "secret" or vipCheck.type == "secrett")
        
        if not hasValidVip then
            exports.ox_inventory:RemoveItem(payload.source, payload.name, 1, payload.metadata)
            TriggerClientEvent('prlf_core:ammu:notify', payload.source, "Impossible d'utiliser cette arme - VIP expiré")
            return false
        end
    end
    return true
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000) -- Toutes les 60 secondes

        local players = ESX.GetPlayers()
        for _, playerId in pairs(players) do
            local playerItems = exports.ox_inventory:GetInventoryItems(playerId)
            if playerItems then
                local vipCheck = exports.ryze_vip:GetVip(playerId)

                -- 💡 VIP pas encore chargé -> on SKIP ce joueur
                if not vipCheck or not vipCheck.type then
                    goto continuePlayer
                end

                -- Ici on garde ta logique : seuls "secret" / "secrett" sont valides
                local hasValidVip = (vipCheck.type == "secret" or vipCheck.type == "secrett")
                
                for _, item in pairs(playerItems) do
                    if item.metadata and item.metadata.perms and not hasValidVip then
                        exports.ox_inventory:RemoveItem(playerId, item.name, item.count, item.metadata)
                        TriggerClientEvent('prlf_core:ammu:notify', playerId, "Arme perms retirée automatiquement - VIP expiré")
                    end
                end
            end

            ::continuePlayer::
        end
    end
end)
