Clothes = Clothes or {}
Clothes.Data = {}

rTypeItem = {
    {type = "tshirt", item = "cloth_tshirt"},
    {type = "torso", item = "cloth_torso"},
    {type = "arms", item = "cloth_arms"},
    {type = "pants", item = "cloth_pants"},
    {type = "shoes", item = "cloth_shoes"},
    {type = "mask", item = "cloth_mask"},
    {type = "bproof", item = "cloth_bproof"},
    {type = "chain", item = "cloth_chain"},
    {type = "helmet", item = "cloth_helmet"},
    {type = "glasses", item = "cloth_glasses"},
    {type = "watches", item="cloth_watches"},
    {type = "bracelets", item = "cloth_bracelets"},
    {type = "bags", item = "cloth_bags"},
    {type = "ears", item = "cloth_ears"},
    {type = "decals", item = "cloth_decals"},
}

local function Price(key, default)
    return (Clothes.Prices and Clothes.Prices[key]) or default
end

local function Account()
    return Clothes.Account or 'bank'
end

-- Vérifie que l'item existe bien dans ox_inventory (évite de débiter pour rien)
local function ItemExists(item)
    return item ~= nil and exports.ox_inventory:Items(item) ~= nil
end

function TypeToItem(type)
    for k, v in pairs(rTypeItem) do
        if type == v.type then
            return v.item
        end
    end
    return nil
end

ESX = exports["es_extended"]:getSharedObject()

-- Notification dNotif côté joueur
local function Notify(target, msg)
    TriggerClientEvent("dNotif:SendBrandNotif", target, tostring(msg or ""), Clothes.NotifTime, Clothes.NotifSubtitle)
end

RegisterServerEvent("cClothes:saveClothes")
AddEventHandler("cClothes:saveClothes", function(type, id, color, label, target)
    local xPlayer = ESX.GetPlayerFromId(target and target or source)
    local identifier = xPlayer.identifier
    if type == "tenue" then
        exports.ox_inventory:AddItem(source, "outfit_cloth", 1, {
            label = label,
            data = id
        })
    else
        local item = TypeToItem(type)
        if item ~= nil then
            exports.ox_inventory:AddItem(source, item, 1, {
                label = label,
                id = id,
                color = color,
                type = type
            })
        else
            Notify(source, "Article ~r~invalide~s~ : "..tostring(type))
        end
    end
end)

local validSlots = {
    [31] = true, [32] = true, [33] = true, [34] = true, [35] = true,
    [36] = true, [37] = true, [38] = true, [39] = true, [40] = true,
    [41] = true, [42] = true, [43] = true, [44] = true, [45] = true, [46] = true
}

-- ParislifeRP : le nouvel ox_inventory (Blankaa) gère lui-même les slots vêtements 70-86
-- (mise sur le perso, animation, sauvegarde du skin). L'ancien hook sur les slots 31-46
-- est désactivé : avec 50 slots, 31-46 sont maintenant des cases NORMALES de l'inventaire
-- et le hook mettait les vêtements sur le perso dès qu'on les rangeait dans ces cases.
local USE_OLD_CLOTHING_HOOK = false

local hookId = USE_OLD_CLOTHING_HOOK and exports.ox_inventory:registerHook('swapItems', function(payload, data)
    if not payload or not payload.fromSlot or not payload.fromSlot.metadata then 
        print("Erreur : Payload invalide")
        return 
    end

    local fromName, toSlot, fromSlot, action = payload.fromSlot.name, payload.toSlot, payload.fromSlot.slot, payload.action
    local source = payload.source
    local isValidToSlot = validSlots[toSlot]
    local isValidFromSlot = validSlots[fromSlot]

    if fromName == "outfit_cloth" then
        if action == "move" or action == "swap" then
            if isValidToSlot then
                for slot, _ in pairs(validSlots) do
                    if exports.ox_inventory:GetSlot(source, tonumber(slot)) then
                        Notify(source, "Vous devez ~r~enlever vos vêtements~s~ avant d'enfiler une tenue.")
                        return false
                    end
                end
                TriggerClientEvent("ryze_clothing:setTenues", source, nil, payload.fromSlot)
            end

            if validSlots[fromSlot] and not isValidToSlot then
                TriggerClientEvent("ryze_clothing:enleveClothesAll", source)
            elseif action == "swap" then
                if fromSlot == 46 or toSlot ~= 46  then
                    local toName = payload.toSlot.name
                    if toName == "outfit_cloth" then
                        TriggerClientEvent("ryze_clothing:enleveClothesAll", source)
                        TriggerClientEvent("ryze_clothing:setTenues", source, nil, payload.fromSlot)
                    else
                        TriggerClientEvent("ryze_clothing:enleveClothesAll", source)
                    end
                end
            end
        end
    elseif string.find(fromName, "cloth_") then
        if action == "move" then
            if isValidToSlot then
                TriggerClientEvent("ryze_clothing:setClothes", source, nil, payload.fromSlot)
            elseif validSlots[fromSlot] then
                TriggerClientEvent("ryze_clothing:enleveClothes", source, nil, payload.fromSlot, exports.ox_inventory:GetSlot(source, tonumber(46)))
            end
        elseif action == "swap" then
            local toName = payload.toSlot.name
            if string.find(toName, "cloth_") and validSlots[toSlot] then
                TriggerClientEvent("ryze_clothing:enleveClothes", source, nil, payload.fromSlot, payload.toSlot)
                TriggerClientEvent("ryze_clothing:setClothes", source, nil, payload.toSlot)
            elseif validSlots[fromSlot] then
                TriggerClientEvent("ryze_clothing:enleveClothes", source, nil, payload.toSlot, exports.ox_inventory:GetSlot(source, tonumber(46)))
                TriggerClientEvent("ryze_clothing:setClothes", source, nil, payload.fromSlot)
            end
        end
    end
end, {
    print = false,
}) or nil

RegisterNetEvent("ryze:buyNewClothes")
AddEventHandler("ryze:buyNewClothes", function(itemName, texture, texture2)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        print("Invalid player source")
        return
    end
    
    if xPlayer then
        local item = TypeToItem(itemName)
        if not ItemExists(item) then
            Notify(xPlayer.source, "Cet article n'est ~r~pas disponible~s~.")
            return
        end
        local price = Price('item', 50)
        if xPlayer.getAccount(Account()).money >= price then
            if not exports.ox_inventory:CanCarryItem(source, item, 1) then
                Notify(xPlayer.source, "Vous n'avez ~r~pas assez de place~s~ sur vous !")
                return
            end
            xPlayer.removeAccountMoney(Account(), price)
            exports.ox_inventory:AddItem(source, item, 1, {
                id = tonumber(texture),
                color = tonumber(texture2),
                type = itemName
            })
        else
            Notify(xPlayer.source, "Vous n'avez ~r~pas assez d'argent~s~ !")
        end
    end
end)

RegisterNetEvent("ryze:buyNewTenu")
AddEventHandler("ryze:buyNewTenu", function(input, panier)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        print("Invalid player source")
        return
    end

    if type(input) ~= "string" or #input < 4 or #input > 16 or type(panier) ~= "table" or #panier == 0 then
        return
    end

    local price = Price('outfit', 100)
    local bankAccount = xPlayer.getAccount(Account())
    if bankAccount.money >= price then
        xPlayer.removeAccountMoney(Account(), price)
        local descriptionParts = {
            "Tenue: "..input.."\n",
        }
        for k, v in pairs(panier) do
            table.insert(descriptionParts, tostring(v.label))
        end
        local description = table.concat(descriptionParts, "\n")

        local src = source
        local ok, added = exports.ox_inventory:AddItem(src, "outfit_cloth", 1, {
            description = description,
            label = input,
            data = panier
        })
        Notify(xPlayer.source, "Achat ~g~effectué~s~ ! Votre tenue est équipée.")

        -- ParislifeRP : la tenue achetée est équipée directement (uniquement les tenues)
        local slot = ok and type(added) == 'table' and (added.slot or (added[1] and added[1].slot)) or nil
        if slot then
            SetTimeout(600, function()
                TriggerClientEvent('ox_inventory:prlfEquipOutfit', src, slot)
            end)
        end
    else
        Notify(xPlayer.source, "Vous n'avez ~r~pas assez d'argent~s~ !")
    end
end)

RegisterNetEvent("ryze:duplicateTenue")
AddEventHandler("ryze:duplicateTenue", function(rd)
    if rd ~= "f" then
        return
    end

    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local tenue = exports.ox_inventory:GetSlot(source, 86) -- ParislifeRP : slot tenue du nouvel inventaire (avant 46)

    if tenue then
        local price = Price('duplicate', 100)
        local bankAccount = xPlayer.getAccount(Account())
        if bankAccount.money >= price then
            xPlayer.removeAccountMoney(Account(), price)

            if tenue.metadata and tenue.metadata.data then
                exports.ox_inventory:AddItem(source, "outfit_cloth", 1, {
                    description = tenue.metadata.description,
                    label = tenue.label.." - Copie",
                    data = tenue.metadata.data
                })
                Notify(source, "Tenue ~g~dupliquée~s~ !")
            end
        else
            Notify(xPlayer.source, "Vous n'avez ~r~pas assez d'argent~s~ en banque.")
        end
    else
        Notify(xPlayer.source, "~r~Aucune tenue~s~ détectée sur vous !")
    end
end)


-- Bouton « Valider » du magasin : achète chaque article du panier séparément
RegisterNetEvent("ryze:buyClothesCart")
AddEventHandler("ryze:buyClothesCart", function(panier)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or type(panier) ~= "table" or #panier == 0 or #panier > 20 then
        return
    end

    local toGive = {}
    for _, v in ipairs(panier) do
        local clothType = type(v.type) == "table" and v.type.type or nil
        local item = TypeToItem(clothType)
        if ItemExists(item) then
            toGive[#toGive + 1] = {
                item = item,
                metadata = {
                    id = tonumber(v.texture),
                    color = tonumber(v.texture2),
                    type = clothType
                }
            }
        end
    end

    if #toGive == 0 then
        Notify(xPlayer.source, "~r~Aucun article valide~s~ dans votre panier.")
        return
    end

    local total = Price('item', 50) * #toGive
    if xPlayer.getAccount(Account()).money < total then
        Notify(xPlayer.source, "Vous n'avez ~r~pas assez d'argent~s~ (" .. total .. (Clothes.Currency or "€") .. ")")
        return
    end

    xPlayer.removeAccountMoney(Account(), total)
    local given = 0
    for _, v in ipairs(toGive) do
        local ok = exports.ox_inventory:AddItem(source, v.item, 1, v.metadata)
        if ok then given = given + 1 end
    end

    -- Rembourse les articles qui n'ont pas pu être ajoutés (inventaire plein)
    local refund = (#toGive - given) * Price('item', 50)
    if refund > 0 then
        xPlayer.addAccountMoney(Account(), refund)
        Notify(xPlayer.source, "Inventaire plein : ~o~" .. (#toGive - given) .. " article(s) remboursé(s)")
    end

    if given > 0 then
        Notify(xPlayer.source, "Achat ~g~effectué~s~ ! " .. given .. " article(s) ajouté(s) à votre inventaire.")
    end
end)
