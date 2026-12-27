local ESX = exports.es_extended:getSharedObject()

local ShopItems = {
    ["Burger"]         = { price = 70,   dbName = "burger" },
    ["Cola"]           = { price = 55,   dbName = "cola" },
    ["Eau"]            = { price = 40,   dbName = "water" },
    ["Radio"]          = { price = 350,  dbName = "radio" },
    ["Téléphone"]      = { price = 1500, dbName = "phone" },
    ["Canne à pêche"]  = { price = 400,  dbName = "fishingrod" },
    ["Appat"]          = { price = 100,  dbName = "fishbait" },
}

ESX.RegisterServerCallback('ltd:buyCart', function(source, cb, cartItems, payment)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false, "Joueur introuvable") end

    if type(cartItems) ~= "table" then
        return cb(false, "Panier invalide")
    end

    local totalPriceServer = 0
    local itemsToProcess = {}

    for _, item in ipairs(cartItems) do
        local itemName = item.name or item.id 
        local quantity = math.floor(tonumber(item.quantity) or 0)
        
        if quantity > 0 and quantity <= 100 then
            local itemData = ShopItems[itemName]
            
            if itemData then
                totalPriceServer = totalPriceServer + (itemData.price * quantity)
                
                table.insert(itemsToProcess, {
                    name = itemData.dbName, -- Nom de l'item en base de données
                    count = quantity
                })
            else
                print(("[ATTENTION] Le joueur %s a tenté d'acheter un item non autorisé : %s"):format(xPlayer.getName(), tostring(itemName)))
                return cb(false, "Un des objets du panier n'est pas autorisé.")
            end
        else
            return cb(false, "Quantité invalide détectée.")
        end
    end

    if #itemsToProcess == 0 then
        return cb(false, "Votre panier est vide.")
    end

    -- Paiement : espèces (money) ou carte (bank)
    local account = payment == 'card' and 'bank' or 'money'
    local acc = xPlayer.getAccount(account)
    if not acc or acc.money < totalPriceServer then
        if account == 'bank' then
            return cb(false, "Paiement refusé : solde bancaire insuffisant (" .. totalPriceServer .. " € requis).")
        end
        return cb(false, "Vous n'avez pas assez d'argent (" .. totalPriceServer .. " € requis).")
    end

    for _, item in ipairs(itemsToProcess) do
        if not xPlayer.canCarryItem(item.name, item.count) then
            return cb(false, "Vous n'avez pas assez de place pour tout porter.")
        end
    end

    xPlayer.removeAccountMoney(account, totalPriceServer)

    for _, item in ipairs(itemsToProcess) do
        xPlayer.addInventoryItem(item.name, item.count)
    end

    cb(true, "Achat réussi pour " .. totalPriceServer .. " € " .. (account == 'bank' and "(carte) !" or "(espèces) !"))
end)