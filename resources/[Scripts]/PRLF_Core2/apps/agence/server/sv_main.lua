local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
ESX = exports.es_extended:getSharedObject()
billingStarted = {}

local webhookConfig = {
    webhookURL = 'agent_immo', -- Remplacez par votre URL de webhook Discord
    serverName = "Parislife",
    color = {
        create = 65280,    -- Vert
        delete = 16711680, -- Rouge
        enter = 3447003,   -- Bleu
        exit = 16776960,   -- Jaune
        key = 9699539,     -- Violet
        vehicle = 16753920, -- Orange
        billing = 16777215, -- Blanc
        announce = 5814783  -- Gris-bleu
    }
}

-- Fonction pour envoyer des webhooks
function SendWebhook(action, title, description, fields, color)
    if webhookConfig.webhookURL == "YOUR_DISCORD_WEBHOOK_URL_HERE" then
        print("⚠️ Webhook URL non configurée pour l'action: " .. action)
        return
    end

    local embed = {
        {
            ["color"] = color or webhookConfig.color.create,
            ["title"] = "🏠 " .. title,
            ["description"] = description,
            ["fields"] = fields or {},
            ["footer"] = {
                ["text"] = webhookConfig.serverName .. " • " .. os.date("%d/%m/%Y à %H:%M:%S"),
                ["icon_url"] = "https://cdn.discordapp.com/emojis/1234567890.png" -- Optionnel
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    local payload = json.encode({
        username = "🏠 Agence Immobilière",
        embeds = embed
    })


    exports.PRLF_Logs:Post(webhookConfig.webhookURL, function(err, text, headers)
    end, "POST", payload, { ["Content-Type"] = "application/json" })
end

TriggerEvent('esx_society:registerSociety', 'realestateagent', 'realestateagent', 'society_realestateagent', 'society_realestateagent', 'society_realestateagent', {type = 'private'})
TriggerEvent('society:registerSociety', 'realestateagent', 'realestateagent', 'society_realestateagent', 'society_realestateagent', 'society_realestateagent', {type = 'private'})

RegisterNetEvent("ryze:requestProperty")
AddEventHandler("ryze:requestProperty",function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    MySQL.Async.fetchAll("SELECT * FROM property_created", {},
    function(pExisted)
        if pExisted[1] then
            TriggerClientEvent("ryze:requestProperty", source, pExisted, ESX.GetPlayerFromId(source))
        else
            TriggerClientEvent("ryze:requestProperty", source, {}, ESX.GetPlayerFromId(source))
        end

        MySQL.Async.fetchAll("SELECT last_property FROM users WHERE identifier = @identifier", {
            ["@identifier"] = xPlayer.identifier
        }, function(result)
            if result and result[1] and result[1].last_property then
                local lastPID = tonumber(result[1].last_property)
                local property = nil

                for _, p in ipairs(pExisted) do
                    if tonumber(p.propertyID) == lastPID then
                        property = p
                        break
                    end
                end

                if property then
                    SetPlayerRoutingBucket(source, (100 + lastPID))

                    if Cfg_Property.pInProperty[lastPID] == nil then
                        Cfg_Property.pInProperty[lastPID] = {}
                    end
                    local isAlreadyIn = false
                    for _, v in ipairs(Cfg_Property.pInProperty[lastPID]) do
                        if v.pSource == source then isAlreadyIn = true break end
                    end

                    if not isAlreadyIn then
                        table.insert(Cfg_Property.pInProperty[lastPID], {
                            pSource = source,
                            pName = xPlayer.getName(),
                            pIdentifier = xPlayer.identifier
                        })
                    end
                    TriggerClientEvent("ryze:refreshPropertyPlayers", -1, Cfg_Property.pInProperty)
                    TriggerClientEvent("ryze:reconnectProperty", source, property)

                else
                    print("[PL-Agence] - Player " .. xPlayer.getName() .. " last property (" .. lastPID .. ") no longer exists. Resetting.")
                    SetPlayerRoutingBucket(source, 0)
                    MySQL.Async.execute("UPDATE users SET last_property = NULL WHERE identifier = @identifier", {
                        ["@identifier"] = xPlayer.identifier
                    })
                end
            end
        end)
    end)
end)

RegisterNetEvent("ryze:createProperty")
AddEventHandler("ryze:createProperty",function(property)
    local source = source
    local houseExisted = false
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll("SELECT * FROM property_created", {},
    function(pExisted)
        if pExisted[1] then
            if pExisted[1].label == property.label then
                houseExisted = true
            else
                houseExisted = false
            end
        else
            houseExisted = false
        end
        if houseExisted then 
            TriggerClientEvent("ryze:Popup", source,"~r~Une propriété a déjà été créer sous ce nom !")
        else 
            local dataProperty = Cfg_Property.main_Menu.propertyList[tonumber(property.pNumber)]
            if dataProperty == nil then
                return false
            end

            if property.gEnterPos == nil then
                property.gEnterPos = false
            end

            if dataProperty.price then
                MySQL.Async.execute("INSERT INTO property_created (label,price,pNumber,pEnterPos,gEnterPos,gPlaces,stockCapacity, timePayed, timeProlonged) VALUES (@label,@price,@pNumber,@pEnterPos,@gEnterPos,@gPlaces,@stockCapacity, @timePayed, @timeProlonged)", {
                    ["@label"] = property.label,
                    ["@price"] = property.price,
                    ["@pNumber"] = property.pNumber,
                    ["@pEnterPos"] = json.encode(property.pEnterPos),
                    ["@gEnterPos"] = json.encode(property.gEnterPos),
                    ["@gPlaces"] = property.gPlaces,
                    ["@stockCapacity"] = property.stockCapacity,
                    ["@timePayed"] = os.time() + (7 * 86400),
                    ["@timeProlonged"] = nil,
                }, function()
                    MySQL.Async.fetchAll("SELECT * FROM property_created", {},
                    function(actualityProperty)
                        TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                        TriggerClientEvent("ryze:Popup", source, "Votre propriété à été créer !")
                        
                        SendWebhook("property_create", "Propriété Créée", 
                            "Une nouvelle propriété a été créée par un agent immobilier",
                            {
                                {name = "🏠 Nom de la propriété", value = property.label, inline = false},
                                {name = "💰 Prix", value = dataProperty.price .. "€", inline = true},
                                {name = "🏗️ Type", value = "Type #" .. property.pNumber, inline = true},
                                {name = "📦 Capacité stockage", value = property.stockCapacity .. " slots", inline = true},
                                {name = "👤 Agent créateur", value = xPlayer.getName() .. " - ("..xPlayer.identifier..")", inline = true},
                                {name = "🆔 ID Agent", value = tostring(source), inline = true},
                                {name = "📅 Expire le", value = os.date("%d/%m/%Y à %H:%M", os.time() + (7 * 86400)), inline = false}
                            },
                            webhookConfig.color.create
                        )
                    end)
                end)
            end
        end
    end)
end)


RegisterNetEvent("ryze:enterInProperty")
AddEventHandler("ryze:enterInProperty",function(pID)
    local source = source
    local pPed = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll("SELECT * FROM users WHERE identifier=@identifier", {
        ["@identifier"] = pPed.identifier,
    },
    function(pUsers)
        if pUsers[1] then
            SetPlayerRoutingBucket(source, (100+pID))
            if Cfg_Property.pInProperty[pID] == nil then
                Cfg_Property.pInProperty[pID] = {}
            end

            local isAlreadyIn = false
            for _, v in ipairs(Cfg_Property.pInProperty[pID]) do
                if v.pSource == source then
                    isAlreadyIn = true
                    break
                end
            end

            if not isAlreadyIn then
                table.insert(Cfg_Property.pInProperty[pID], {
                    pSource = source,
                    pName = pUsers[1].firstname.." - "..pUsers[1].lastname,
                    pIdentifier = pPed.identifier
                })
            end
            TriggerClientEvent("ryze:refreshPropertyPlayers", -1, Cfg_Property.pInProperty)
            
            -- Save Last Property
             MySQL.Async.execute("UPDATE users SET last_property = @pID WHERE identifier = @identifier", {
                ["@pID"] = pID,
                ["@identifier"] = pPed.identifier
            })

            -- Webhook entrée propriété
            SendWebhook("property_enter", "Entrée dans une Propriété", 
                "Un joueur est entré dans une propriété",
                {
                    {name = "👤 Joueur", value = pUsers[1].firstname.." "..pUsers[1].lastname, inline = true},
                    {name = "🆔 ID Joueur", value = tostring(source), inline = true},
                    {name = "🏠 ID Propriété", value = tostring(pID), inline = true},
                    {name = "🌐 Routing Bucket", value = tostring(100+pID), inline = true}
                },
                webhookConfig.color.enter
            )
        else
        end
    end)
end)

RegisterNetEvent("ryze:exitProperty")
AddEventHandler("ryze:exitProperty",function(pID, pK)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    for k,v in pairs(Cfg_Property.pInProperty[pID]) do
        if v.pSource == source then 
            table.remove(Cfg_Property.pInProperty[pID], k)
            break
        end
    end
    TriggerClientEvent("ryze:refreshPropertyPlayers", -1, Cfg_Property.pInProperty)
    SetPlayerRoutingBucket(source, 0)
    
     MySQL.Async.execute("UPDATE users SET last_property = NULL WHERE identifier = @identifier", {
        ["@identifier"] = xPlayer.identifier
    })

    -- Webhook sortie propriété
    SendWebhook("property_exit", "Sortie d'une Propriété", 
        "Un joueur est sorti d'une propriété",
        {
            {name = "👤 Joueur", value = xPlayer.getName(), inline = true},
            {name = "🆔 ID Joueur", value = tostring(source), inline = true},
            {name = "🏠 ID Propriété", value = tostring(pID), inline = true}
        },
        webhookConfig.color.exit
    )
end)

RegisterNetEvent("ryze:clochInProperty")
AddEventHandler("ryze:clochInProperty", function(pID, pNumber)
    local source = source

    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID=@propertyID", {
        ["@propertyID"] = pID,
    },
    function(property)
        if property[1] then
            local pPed = ESX.GetPlayerFromIdentifier(property[1].owner)
            if pPed == nil then
                return
            else
                TriggerClientEvent("ryze:clochInProperty", pPed.source, source, pID, pNumber)
            end
        end
    end)
end)

RegisterNetEvent("ryze:acceptEnter")
AddEventHandler("ryze:acceptEnter", function(player, pID, pNumber)
    local pPed = ESX.GetPlayerFromId(player)
    if not pPed then
        TriggerClientEvent("ryze:Popup", source, "~r~Le visiteur n'est plus disponible (déconnecté).")
        return
    end

    MySQL.Async.fetchAll("SELECT * FROM users WHERE identifier=@identifier", {
        ["@identifier"] = pPed.identifier,
    },
    function(pUsers)
        if pUsers[1] then
            SetPlayerRoutingBucket(pPed.source, (100+pID))
            if Cfg_Property.pInProperty[pID] == nil then
                Cfg_Property.pInProperty[pID] = {}
            end

            local isAlreadyIn = false
            for _, v in ipairs(Cfg_Property.pInProperty[pID]) do
                if v.pSource == pPed.source then
                    isAlreadyIn = true
                    break
                end
            end

            if not isAlreadyIn then
                table.insert(Cfg_Property.pInProperty[pID], {
                    pSource = pPed.source,
                    pName = pUsers[1].firstname.." - "..pUsers[1].lastname,
                    pIdentifier = pPed.identifier
                })
            end
            TriggerClientEvent("ryze:refreshPropertyPlayers", -1, Cfg_Property.pInProperty)

            MySQL.Async.execute("UPDATE users SET last_property = @pID WHERE identifier = @identifier", {
                ["@pID"] = pID,
                ["@identifier"] = pPed.identifier
            })
        else
        end
        TriggerClientEvent("ryze:acceptEnter", pPed.source, pID, pNumber)
    end)
end)

RegisterNetEvent("ryze:SetPlayerInBucket")
AddEventHandler("ryze:SetPlayerInBucket", function(number)
    local source = source
    SetPlayerRoutingBucket(source, number)
end)

RegisterNetEvent("ryze:addKeyProperty")
AddEventHandler("ryze:addKeyProperty", function(pID, pIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromIdentifier(pIdentifier)
    
    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID=@propertyID", {
        ["@propertyID"] = pID,
    }, function(p)
        if p and p[1] then
            if p[1].owner ~= xPlayer.identifier then
                TriggerClientEvent("esx:showNotification", source, "~r~Vous n'êtes pas le propriétaire de cette propriété.")
                return 
            end

        local propertyKeys = json.decode(p[1].pKeys)
        propertyKeys[pIdentifier] = {}
        MySQL.Async.fetchAll("UPDATE property_created SET pKeys=@pKeys WHERE propertyID=@propertyID", {
            ["@propertyID"] = pID,
            ["@pKeys"] = json.encode(propertyKeys), 
        }, function()
            Citizen.Wait(500)
            MySQL.Async.fetchAll("SELECT * FROM property_created", {},
            function(actualityProperty)
                TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                
                -- Webhook ajout clé
                SendWebhook("key_add", "Clé Ajoutée", 
                    "Un agent a donné les clés d'une propriété",
                    {
                        {name = "🏠 Propriété", value = p[1].label, inline = false},
                        {name = "👤 Bénéficiaire", value = xTarget and xTarget.getName() or "Joueur déconnecté", inline = true},
                        {name = "🔑 Identifier", value = pIdentifier, inline = true},
                        {name = "👨‍💼 Agent", value = xPlayer.getName(), inline = true},
                        {name = "🆔 ID Agent", value = tostring(source), inline = true},
                        {name = "🏠 ID Propriété", value = tostring(pID), inline = true}
                    },
                    webhookConfig.color.key
                )
            end)
        end)
       end
    end)
end)

RegisterNetEvent("ryze:removeKeyProperty")
AddEventHandler("ryze:removeKeyProperty", function(pID, pIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromIdentifier(pIdentifier)
    
    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID=@propertyID", {
        ["@propertyID"] = pID,
    }, function(p)
        if p and p[1] then
            if p[1].owner ~= xPlayer.identifier then
                TriggerClientEvent("esx:showNotification", source, "~r~Vous n'êtes pas le propriétaire de cette propriété.")
                return 
            end

            local propertyKeys = json.decode(p[1].pKeys)
            propertyKeys[pIdentifier] = nil
            MySQL.Async.fetchAll("UPDATE property_created SET pKeys=@pKeys WHERE propertyID=@propertyID", {
                ["@propertyID"] = pID,
                ["@pKeys"] = json.encode(propertyKeys), 
            }, function()
                Citizen.Wait(500)
            MySQL.Async.fetchAll("SELECT * FROM property_created", {},
            function(actualityProperty)
                TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                
                -- Webhook suppression clé
                SendWebhook("key_remove", "Clé Retirée", 
                    "Un agent a retiré les clés d'une propriété",
                    {
                        {name = "🏠 Propriété", value = p[1].label, inline = false},
                        {name = "👤 Ancien détenteur", value = xTarget and xTarget.getName() or "Joueur déconnecté", inline = true},
                        {name = "🔑 Identifier", value = pIdentifier, inline = true},
                        {name = "👨‍💼 Agent", value = xPlayer.getName(), inline = true},
                        {name = "🆔 ID Agent", value = tostring(source), inline = true},
                        {name = "🏠 ID Propriété", value = tostring(pID), inline = true}
                    },
                    webhookConfig.color.delete
                )
            end)
        end)
       end
    end)
end)

RegisterNetEvent("ryze:kickFromProperty")
AddEventHandler("ryze:kickFromProperty", function(pID, pIdentifier)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local pTarget = ESX.GetPlayerFromIdentifier(pIdentifier)

    if not pTarget then return end

    MySQL.Async.fetchAll("SELECT owner FROM property_created WHERE propertyID=@propertyID", {
        ["@propertyID"] = pID
    }, function(result)
        if result and result[1] then
            if result[1].owner == xPlayer.identifier then
                TriggerClientEvent("ryze:kickFromProperty", pTarget.source)
                TriggerClientEvent("esx:showNotification", source, "~g~Vous avez expulsé le joueur.")
            else
                TriggerClientEvent("esx:showNotification", source, "~r~Vous n'êtes pas le propriétaire.")
            end
        end
    end)
end)

RegisterNetEvent("ryze:addVehiculeInProperty")
AddEventHandler("ryze:addVehiculeInProperty", function(plate, props, propertyID, data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local haveVIP = exports.ryze_vip:GetVip(source)

    if haveVIP ~= false then
        MySQL.Async.fetchAll("SELECT owner FROM owned_vehicles WHERE plate = @plate AND owner=@owner", {
            ["@plate"] = plate,
            ["@owner"] = xPlayer.identifier,
        }, function(pResult)
            if pResult[1] then
                MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID = @propertyID", {
                    ["@propertyID"] = propertyID,
                }, function(pResult)
                    if pResult[1] then
                        local pKeys = json.decode(pResult[1].pKeys) or {}
                        -- Security: Check Owner or Keyholder
                        if pResult[1].owner == xPlayer.identifier or pKeys[xPlayer.identifier] then
                            local gVehicules = {}
                            gVehicules[propertyID] = json.decode((pResult[1].pVehicules))
                            table.insert(gVehicules[propertyID], {
                                props = props,
                                plate = plate,
                            })
                            MySQL.Async.execute("UPDATE property_created SET pVehicules = @pVehicules WHERE propertyID = @propertyID", {
                                ["@propertyID"] = propertyID,
                                ["@pVehicules"] = json.encode(gVehicules[propertyID]),
                            }, function()
                                TriggerClientEvent("ryze:Popup", source, "Votre véhicule a été ~b~rangé~s~ dans votre garage !")
                                MySQL.Async.fetchAll("SELECT * FROM property_created", {},
                                function(actualityProperty)
                                    TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                                    
                                    -- Webhook véhicule rangé
                                    SendWebhook("vehicle_store", "Véhicule Rangé", 
                                        "Un joueur a rangé un véhicule dans sa propriété",
                                        {
                                            {name = "🏠 Propriété", value = pResult[1].label, inline = false},
                                            {name = "🚗 Plaque", value = plate, inline = true},
                                            {name = "👤 Propriétaire", value = xPlayer.getName(), inline = true},
                                            {name = "🆔 ID Joueur", value = tostring(source), inline = true},
                                            {name = "🏠 ID Propriété", value = tostring(propertyID), inline = true},
                                            {name = "⭐ Statut VIP", value = "✅ Actif", inline = true}
                                        },
                                        webhookConfig.color.vehicle
                                    )
                                end)
                            end)
                            gVehicules[propertyID] = {}
                        else
                             TriggerClientEvent("esx:showNotification", source, "~r~Vous n'avez pas les clés de ce garage !")
                        end
                    end
                end)
                DeleteEntity(NetworkGetEntityFromNetworkId(data))
            else
                TriggerClientEvent("esx:showNotification", source, "~r~Ce véhicule ne vous appartient pas !")
            end
        end)
    else
        TriggerClientEvent("esx:showNotification", source, "~r~Vous devez posséder le VIP pour ranger un véhicule dans votre garage !")
    end
end)

RegisterNetEvent("ryze:outVehiculeFromProperty")
AddEventHandler("ryze:outVehiculeFromProperty", function(propertyID, key)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID = @propertyID", {
        ["@propertyID"] = propertyID,
    }, function(pResult)
        if pResult[1] then
            local pKeys = json.decode(pResult[1].pKeys) or {}
            
            if pResult[1].owner ~= xPlayer.identifier and not pKeys[xPlayer.identifier] then
                 TriggerClientEvent("esx:showNotification", source, "~r~Vous n'avez pas accès à ce garage.")
                 return
            end

            local gVehicules = {}
            gVehicules[propertyID] = json.decode(pResult[1].pVehicules)
            local removedVehicle = gVehicules[propertyID][key]

            table.remove(gVehicules[propertyID], key)
            MySQL.Async.execute("UPDATE property_created SET pVehicules = @pVehicules WHERE propertyID = @propertyID", {
                ["@propertyID"] = propertyID,
                ["@pVehicules"] = json.encode(gVehicules[propertyID])
            }, function()
                TriggerClientEvent("ryze:Popup", source, "Votre véhicule a été ~b~sortie~s~ dans votre garage !")
                MySQL.Async.fetchAll("SELECT * FROM property_created", {},
                function(actualityProperty)
                    TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                end)

                if removedVehicle then
                    SendWebhook("vehicle_out", "Véhicule Sortie", 
                        "Un joueur a sorti un véhicule de sa propriété",
                        {
                            {name = "🏠 Propriété", value = pResult[1].label, inline = false},
                            {name = "🚗 Plaque", value = removedVehicle.plate or "Inconnue", inline = true},
                            {name = "👤 Propriétaire", value = xPlayer and xPlayer.getName() or "Inconnu", inline = true},
                            {name = "🆔 ID Joueur", value = tostring(source), inline = true},
                            {name = "🏠 ID Propriété", value = tostring(propertyID), inline = true}
                        },
                        webhookConfig.color.vehicle
                    )
                end
            end)
        end
    end)
end)

RegisterNetEvent("ryze:DeleteOutfit")
AddEventHandler("ryze:DeleteOutfit", function(label)
	local xPlayer = ESX.GetPlayerFromId(source)
	TriggerEvent("esx_datastore:getDataStore", "property", xPlayer.identifier, function(store)
		local dressing = store.get("dressing")
		if dressing == nil then
			dressing = {}
		end
		table.remove(dressing, label)
		store.set("dressing", dressing)
	end)
end)

ESX.RegisterServerCallback("ryze:GetPlyDressing", function(source, cb)
  local xPlayer = ESX.GetPlayerFromId(source)
  TriggerEvent("esx_datastore:getDataStore", "property", xPlayer.identifier, function(store)
        local count = store.count("dressing")
        local labels = {}
        for i=1, count, 1 do
            local entry = store.get("dressing", i)
            table.insert(labels, entry.label)
        end
        cb(labels, 1)
    end)
end)

ESX.RegisterServerCallback("ryze:GetPlyOutfit", function(source, cb, num)
  local xPlayer  = ESX.GetPlayerFromId(source)
    TriggerEvent("esx_datastore:getDataStore", "property", xPlayer.identifier, function(store)
        local outfit = store.get("dressing", num)
        cb(outfit.skin)
    end)
end)

ESX = exports.es_extended:getSharedObject()

RegisterNetEvent("ryze:openInventory")
AddEventHandler("ryze:openInventory", function(dataId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end

    local pID = tonumber(dataId)
    if not pID then 
        print("[PL-Agence] Securite : Invalid property ID from " .. xPlayer.getName())
        return 
    end

    if GetPlayerRoutingBucket(source) ~= (100 + pID) then
        print("[PL-Agence] Securite : Player " .. xPlayer.getName() .. " tried to open stash " .. pID .. " from wrong bucket!")
        TriggerClientEvent("esx:showNotification", source, "~r~Action impossible : Vous n'êtes pas dans la propriété.")
        return
    end

    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID = @propertyID", {
        ["@propertyID"] = pID
    }, function(result)
        if result and result[1] then
            local property = result[1]
            local pKeys = json.decode(property.pKeys) or {}
            
            if property.owner == xPlayer.identifier or pKeys[xPlayer.identifier] then
                
                exports.ox_inventory:RegisterStash(tostring(pID), "Coffre - " .. property.label, 50, property.stockCapacity * 1000, nil)
                TriggerClientEvent("ox_inventory:openInventory", source, "stash", tostring(pID))
                
                SendWebhook("inventory_open", "Ouverture de Coffre", 
                    "Un joueur a ouvert le coffre d'une propriété",
                    {
                        {name = "🏠 Propriété", value = property.label, inline = false},
                        {name = "👤 Joueur", value = xPlayer.getName(), inline = true},
                        {name = "🆔 ID Joueur", value = tostring(source), inline = true},
                        {name = "📦 ID Coffre", value = tostring(pID), inline = true},
                        {name = "📊 Capacité", value = tostring(property.stockCapacity) .. " kg", inline = true},
                        {name = "📅 Date", value = os.date("%d/%m/%Y à %H:%M:%S"), inline = false}
                    },
                    webhookConfig.color.enter
                )
            else
                TriggerClientEvent("esx:showNotification", source, "~r~Vous n'avez pas les clés de cette propriété !")
            end
        else
            TriggerClientEvent("esx:showNotification", source, "~r~Erreur : Propriété introuvable.")
        end
    end)
end)

RegisterNetEvent("ryze:sendAnnonce")
AddEventHandler("ryze:sendAnnonce", function(rType, custom)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        if xPlayer.getJob().name ~= "realestateagent" then
            return
        end

        if rType then
            local announceText = ""
            if rType == "open" then
                announceText = "Agence immo est actuellement ouvert. ✅"
                TriggerClientEvent('esx:showAdvancedNotification', -1, '🏠 Dynasty 8',
                '~b~Annonce Agence immo',
                'Agence immo est actuellement ouvert. ✅\n\n🙋‍♂️ Nos agents immobiliers vous attendent !',
                'CHAR_AMANDA', 8)
            elseif rType == "close" then
                announceText = "Agence immo est actuellement fermer. ❌"
                TriggerClientEvent('esx:showAdvancedNotification', -1, '🏠 Dynasty 8',
                '~b~Annonce Agence immo',
                'Agence immo est actuellement fermer. ❌\n\n🙋‍♂️ Nos agents immobiliers seront de retour dans quelques instants.',
                'CHAR_AMANDA', 9)
            elseif rType == "custom" then
                announceText = custom
                TriggerClientEvent('esx:showAdvancedNotification', -1, '🏠 Dynasty 8',
                '~b~Annonce Agence immo',
                custom,
                'CHAR_AMANDA', 9)
            end
            
            -- Webhook annonce
            SendWebhook("announce", "Annonce Diffusée", 
                "Un agent a diffusé une annonce publique",
                {
                    {name = "📢 Type d'annonce", value = rType == "open" and "Ouverture" or (rType == "close" and "Fermeture" or "Personnalisée"), inline = true},
                    {name = "📝 Message", value = announceText, inline = false},
                    {name = "👨‍💼 Agent", value = xPlayer.getName(), inline = true},
                    {name = "🆔 ID Agent", value = tostring(source), inline = true}
                },
                webhookConfig.color.announce
            )
        end
    end
end)

-- Donner les clés
RegisterNetEvent("ryze:secure:giveKey")
AddEventHandler("ryze:secure:giveKey", function(pID, pIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(pIdentifier)

    MySQL.Async.fetchAll("SELECT pKeys, label FROM property_created WHERE propertyID = @propertyID", {
        ["@propertyID"] = pID
    }, function(p)
        if p and p[1] then
            local propertyKeys = json.decode(p[1].pKeys) or {}
            propertyKeys[xTarget.identifier] = {}
            propertyKeys[xTarget.identifier].nom = xTarget.getName()

            print("[DEBUG] " .. xPlayer.getName() .. " (ID: " .. xPlayer.identifier .. ") donne les clés à " .. xTarget.getName() .. " (ID: " .. xTarget.identifier .. ") pour la propriété ID: " .. pID)

            MySQL.Async.execute("UPDATE property_created SET pKeys = @pKeys WHERE propertyID = @propertyID", {
                ["@propertyID"] = pID,
                ["@pKeys"] = json.encode(propertyKeys)
            }, function()
                print("[SUCCESS] Mise à jour des clés de la propriété ID: " .. pID .. " réussie.")

                SendWebhook("key_give_secure", "Clé Donnée", 
                    "Un joueur a donné les clés de sa propriété",
                    {
                        {name = "🏠 Propriété", value = p[1].label or "ID: "..tostring(pID), inline = false},
                        {name = "👤 Donneur", value = xPlayer.getName(), inline = true},
                        {name = "👤 Receveur", value = xTarget.getName(), inline = true},
                        {name = "🆔 Donneur", value = tostring(source), inline = true},
                        {name = "🆔 Receveur", value = tostring(pIdentifier), inline = true}
                    },
                    webhookConfig.color.key
                )

                MySQL.Async.fetchAll("SELECT * FROM property_created", {}, function(actualityProperty)
                    print("[INFO] Envoi des informations mises à jour de la propriété à tous les clients.")
                    TriggerClientEvent(Cfg_Property.Prefix .. ":requestProperty", -1, actualityProperty, nil)
                end)
            end)
        else
            print("[ERROR] Propriété ID: " .. pID .. " introuvable lors de la tentative de donner les clés.")
        end
    end)
end)

-- Retirer les clés
RegisterNetEvent("ryze:secure:revokeKey")
AddEventHandler("ryze:secure:revokeKey", function(pID, pIdentifier)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    MySQL.Async.fetchAll("SELECT pKeys, label FROM property_created WHERE propertyID = @propertyID", {
        ["@propertyID"] = pID
    }, function(p)
        if p and p[1] then
            local propertyKeys = json.decode(p[1].pKeys) or {}
            if propertyKeys[pIdentifier] then
                print("[DEBUG] Tentative de suppression des clés pour l'ID: " .. pIdentifier .. " dans la propriété ID: " .. pID)

                propertyKeys[pIdentifier] = nil

                MySQL.Async.execute("UPDATE property_created SET pKeys = @pKeys WHERE propertyID = @propertyID", {
                    ["@propertyID"] = pID,
                    ["@pKeys"] = json.encode(propertyKeys)
                }, function()
                    print("[SUCCESS] Clés retirées pour l'ID: " .. pIdentifier .. " de la propriété ID: " .. pID)
                    TriggerClientEvent("esx:showNotification", source, "Les clés ont été révoquées !")

                    SendWebhook("key_revoke_secure", "Clé Révoquée", 
                        "Un joueur a révoqué les clés de quelqu'un",
                        {
                            {name = "🏠 Propriété", value = p[1].label or "ID: "..tostring(pID), inline = false},
                            {name = "👤 Propriétaire", value = xPlayer and xPlayer.getName() or "Inconnu", inline = true},
                            {name = "🔑 Identifier cible", value = pIdentifier, inline = true}
                        },
                        webhookConfig.color.delete
                    )

                    MySQL.Async.fetchAll("SELECT * FROM property_created", {}, function(actualityProperty)
                        print("[INFO] Envoi des informations mises à jour de la propriété à tous les clients après la suppression des clés.")
                        TriggerClientEvent(Cfg_Property.Prefix .. ":requestProperty", -1, actualityProperty, nil)
                    end)
                end)
            else
                print("[ERROR] Aucune clé trouvée pour l'ID: " .. pIdentifier .. " dans la propriété ID: " .. pID)
            end
        else
            print("[ERROR] Propriété ID: " .. pID .. " introuvable lors de la tentative de suppression des clés.")
        end
    end)
end)

RegisterNetEvent("ryze:deleteProperty")
AddEventHandler("ryze:deleteProperty", function(pID)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if xPlayer.getJob().name == "realestateagent" then
            MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID = @propertyID", {
                ["@propertyID"] = pID
            }, function(p)
                if p and p[1] then
                    MySQL.Async.execute("DELETE FROM property_created WHERE propertyID = @propertyID", {
                        ["@propertyID"] = pID
                    }, function()
                        MySQL.Async.fetchAll("SELECT * FROM property_created", {}, function(actualityProperty)
                            TriggerClientEvent(Cfg_Property.Prefix .. ":requestProperty", -1, actualityProperty, nil)
                            
                            -- Webhook suppression propriété
                            SendWebhook("property_delete", "Propriété Supprimée", 
                                "⚠️ Un agent a supprimé une propriété du système",
                                {
                                    {name = "🏠 Propriété supprimée", value = p[1].label, inline = false},
                                    {name = "💰 Prix original", value = p[1].price .. "€", inline = true},
                                    {name = "👤 Ancien propriétaire", value = p[1].owner or "Aucun", inline = true},
                                    {name = "👨‍💼 Agent", value = xPlayer.getName(), inline = true},
                                    {name = "🆔 ID Agent", value = tostring(source), inline = true},
                                    {name = "🏠 ID Propriété", value = tostring(pID), inline = true}
                                },
                                webhookConfig.color.delete
                            )
                        end)
                        print("[SUCCESS] Suppression de la propriété ID: ".. pID.. " réussie.")
                    end)
                end
            end)
        else
            print("[ERROR] Tentative de suppression d'une propriété par un joueur non agent immo.")
        end
    end
end)

-- =====================================================================
--  ParislifeRP : suppression d'une propriété par le PATRON de l'agence,
--  uniquement si le propriétaire est en face de lui. Tout est revérifié ici.
-- =====================================================================
RegisterNetEvent("ryze:deletePropertyOwnerFront")
AddEventHandler("ryze:deletePropertyOwnerFront", function(pID, targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.getJob()
    if not job or job.name ~= "realestateagent" or job.grade_name ~= "boss" then
        print(("[PL-Agence] Securite : suppression refusee (pas patron agence) - %s"):format(xPlayer.identifier))
        return
    end

    pID = tonumber(pID)
    targetId = tonumber(targetId)
    if not pID or not targetId or targetId == src then return end

    local xTarget = ESX.GetPlayerFromId(targetId)
    if not xTarget then
        return TriggerClientEvent("esx:showNotification", src, "~r~Le joueur en face n'est plus connecté.")
    end

    local dist = #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(targetId)))
    if dist > 5.0 then
        return TriggerClientEvent("esx:showNotification", src, "~r~Le propriétaire doit être en face de vous.")
    end

    local rows = MySQL.query.await("SELECT propertyID, label, price, owner FROM property_created WHERE propertyID = ?", { pID }) or {}
    local p = rows[1]
    if not p then
        return TriggerClientEvent("esx:showNotification", src, "~r~Cette propriété n'existe plus.")
    end
    if p.owner ~= xTarget.identifier then
        return TriggerClientEvent("esx:showNotification", src, "~r~La personne en face n'est pas le propriétaire de cette propriété.")
    end

    MySQL.update.await("DELETE FROM property_created WHERE propertyID = ? AND owner = ?", { pID, xTarget.identifier })

    local actualityProperty = MySQL.query.await("SELECT * FROM property_created") or {}
    TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)

    TriggerClientEvent("esx:showNotification", src, ("~g~Propriété « %s » supprimée."):format(p.label or "?"))
    TriggerClientEvent("esx:showNotification", targetId, ("~r~Votre propriété « %s » a été supprimée par l'agence immobilière."):format(p.label or "?"))

    SendWebhook("property_delete", "Propriété Supprimée (patron)",
        "Le patron de l'agence a supprimé une propriété en présence du propriétaire",
        {
            {name = "🏠 Propriété supprimée", value = p.label or "?", inline = false},
            {name = "👤 Propriétaire", value = xTarget.getName() .. " - (" .. xTarget.identifier .. ")", inline = true},
            {name = "👨‍💼 Patron", value = xPlayer.getName() .. " - (" .. xPlayer.identifier .. ")", inline = true},
            {name = "🏠 ID Propriété", value = tostring(pID), inline = true}
        },
        webhookConfig.color.delete
    )
end)

function SexyTime(seconds)
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    return string.format('%d Jours, %d heures, %d minutes', days, hours, minutes, secs)
end


ESX.RegisterServerCallback("ryze:getTime", function(source, cb, pNumber)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        MySQL.Async.fetchAll("SELECT timePayed, timeProlonged FROM property_created WHERE propertyID = @pNumber", {
            ["@pNumber"] = pNumber
        }, function(data)
            if data and data[1] then
                if data[1].timePayed then
                    local timeP = data[1].timeProlonged

                    if timeP ~= nil then
                        timeP = SexyTime(data[1].timeProlonged)
                    else
                        timeP = "Aucun temps prolongé"
                    end
                    cb(SexyTime(data[1].timePayed - os.time()), timeP)
                end
            else
                cb(nil)
            end
        end)
    end
end)

RegisterNetEvent('ryze:prolonger', function(pNumber, numberChoose)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE propertyID = @pNumber", {
        ["@pNumber"] = pNumber
    }, function(data)
        if data[1].timeProlonged == nil then
            local dataProperty = Cfg_Property.main_Menu.propertyList[tonumber(data[1].pNumber)]
            if dataProperty == nil then
                return false
            end

            local price = ESX.Math.Round((dataProperty.price / 7)  * numberChoose)

            if price then
                local bankMoney = xPlayer.getAccount('bank').money
                if bankMoney >= price then
                    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_realestateagent', function(account)
                        local commission = ESX.Math.Round(price * 0.1)

                        account.addMoney(commission)
                        xPlayer.removeAccountMoney('bank', price)
                    end)
                    
                    MySQL.Async.execute("UPDATE property_created SET timeProlonged = @newTime WHERE propertyID = @pNumber", {
                        ["@pNumber"] = pNumber,
                        ["@newTime"] = numberChoose * 86400,
                    })

                    SendWebhook("prolonged", "Propriété Prolongée", 
                        "La personne a prolongé sa propriété",
                        {
                            {name = "🏠 Propriété", value = dataProperty.label or "Propriété non trouvée", inline = false},
                            {name = "👤 Bénéficiaire", value = xPlayer.getName(), inline = true},
                            {name = "🆔 ID Bénéficiaire", value = tostring(source), inline = true},
                            {name = "🏠 ID Propriété", value = tostring(pNumber), inline = true},
                            {name = "💰 Prix", value = price or "Prix non trouvé" .. "€", inline = true},
                            {name = "📅 Jours prolongés", value = numberChoose, inline = true},
                            {name = "📅 Date d'expiration", value = os.date("%d/%m/%Y à %H:%M:%S", os.time() + (numberChoose * 86400)), inline = true},
                        },
                        webhookConfig.color.key
                    )

                    TriggerClientEvent("esx:showNotification", source, "Vous avez prolonger votre propriété de ~b~"..numberChoose.."~S~ jours ! (~g~"..price.."€~s~)")
                else
                    TriggerClientEvent("esx:showNotification", source, "~r~Vous n'avez pas assez d'argent dans votre banque. pour prolonger. Il vous manque: ".. bankMoney - price.." €")
                    return
                end
            end
        else
            TriggerClientEvent("esx:showNotification", source, "~r~Vous avez déjà prolonger vous devez attendre !")
        end
    end)
end)

local function handlePropertyExpiration()
    -- Optimisation : on ne lit que les propriétés arrivées à échéance (avant : toute la table toutes les 30 s)
    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE timePayed IS NOT NULL AND CAST(timePayed AS SIGNED) <= ?", { os.time() }, function(data)
        local now = os.time()
        for _, v in ipairs(data) do
            if v and v.timePayed then
                local timeRemaining = tonumber(v.timePayed) - now
                if timeRemaining <= 0 then
                    if not v.timeProlonged then
                        MySQL.Async.execute("DELETE FROM property_created WHERE propertyID = @pNumber", {
                            ["@pNumber"] = v.propertyID,
                        }, function()
                            print("[PL-Agence] - Propriété ID: "..v.propertyID.." supprimée (temps écoulé, non prolongée) !")
                            
                            SendWebhook("property_expired", "Propriété Expirée", 
                                "Une propriété a expiré et a été supprimée",
                                {
                                    {name = "🏠 Propriété", value = v.label or "Inconnue", inline = false},
                                    {name = "👤 Propriétaire", value = v.owner or "Inconnu", inline = true},
                                    {name = "🏠 ID Propriété", value = tostring(v.propertyID), inline = true},
                                    {name = "📅 Date d'expiration", value = os.date("%d/%m/%Y à %H:%M", tonumber(v.timePayed)), inline = true}
                                },
                                webhookConfig.color.delete
                            )
                        end)
                    elseif tonumber(v.timeProlonged) and tonumber(v.timeProlonged) > 0 then
                        local newTime = now + tonumber(v.timeProlonged)
                        MySQL.Async.execute("UPDATE property_created SET timePayed = @payed, timeProlonged = @timeProlonged WHERE propertyID = @pNumber", {
                            ["@pNumber"] = v.propertyID,
                            ["@payed"] = newTime,
                            ["@timeProlonged"] = nil
                        }, function()
                            print("[PL-Agence] - Propriété ID: "..v.propertyID.." prolongée de "..v.timeProlonged.." secondes.")

                            SendWebhook("property_auto_renew", "Propriété Renouvelée (Auto)", 
                                "Une propriété a été prolongée automatiquement",
                                {
                                    {name = "🏠 Propriété", value = v.label or "Inconnue", inline = false},
                                    {name = "👤 Propriétaire", value = v.owner or "Inconnu", inline = true},
                                    {name = "🏠 ID Propriété", value = tostring(v.propertyID), inline = true},
                                    {name = "⏱️ Prolongation", value = SexyTime(tonumber(v.timeProlonged)), inline = true},
                                    {name = "📅 Nouvelle expiration", value = os.date("%d/%m/%Y à %H:%M", newTime), inline = true}
                                },
                                webhookConfig.color.create
                            )
                        end)
                    else
                        MySQL.Async.execute("DELETE FROM property_created WHERE propertyID = @pNumber", {
                            ["@pNumber"] = v.propertyID,
                        }, function()
                            print("[PL-Agence] - Propriété ID: "..v.propertyID.." supprimée (prolongation invalide) !")

                             SendWebhook("property_expired_error", "Propriété Expirée (Erreur)", 
                                "Une propriété a été supprimée suite à une erreur de prolongation",
                                {
                                    {name = "🏠 Propriété", value = v.label or "Inconnue", inline = false},
                                    {name = "👤 Propriétaire", value = v.owner or "Inconnu", inline = true},
                                    {name = "🏠 ID Propriété", value = tostring(v.propertyID), inline = true}
                                },
                                webhookConfig.color.delete
                            )
                        end)
                    end
                end
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000)
        handlePropertyExpiration()
    end
end)

ESX.RegisterServerCallback("ryze:buy", function(source, cb, pNum, target, numberProdata)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(target)
    if not xPlayer then return cb(false) end

    if xPlayer.getJob().name ~= "realestateagent" then
        print("[PL-Agence] Securite : Unauthorized ryze:buy attempt from " .. xPlayer.identifier)
        return cb(false)
    end

    local dataProperty = Cfg_Property.main_Menu.propertyList[tonumber(numberProdata)]
    if dataProperty == nil then
        return false
    end

    MySQL.Async.fetchAll("SELECT * FROM property_created WHERE owner=@identifier", {
        ["@identifier"] = xTarget.identifier
    }, function(data)
        if #data >= 2 then
            TriggerClientEvent("ryze:Popup", xPlayer.source, "La personne ne peut pas avoir plus de 2 propriété !")
            TriggerClientEvent("ryze:Popup", xTarget.source, "Vous avez trop de propriété ! Vous pouvez en avoir 2")
            cb(false)
        else
            MySQL.Async.execute("UPDATE property_created SET owner=@owner WHERE propertyID=@propertyID", {
                ["@propertyID"] = pNum,
                ["@owner"] = xTarget.identifier,
                ["@timePayed"] = os.time() + (7 * 86400),
            }, function()
                TriggerClientEvent("ryze:Popup", xPlayer.source, "La personne a reçu ses clés !")
                TriggerClientEvent("ryze:Popup", xTarget.source, "Vous avez reçu vos clés")
        
                MySQL.Async.fetchAll("SELECT * FROM property_created", {}, function(actualityProperty)
                    TriggerClientEvent("ryze:requestProperty", -1, actualityProperty, nil)
                end)
                SendWebhook("property_assign", "Propriété Attribuée", 
                    "Un agent a attribué une propriété à un client",
                    {
                        {name = "🏠 Propriété", value = tostring(pNum), inline = false},
                        {name = "👤 Nouveau propriétaire", value = xTarget and xTarget.getName() .."- ("..xTarget.identifier..")" or "Inconnu", inline = true},
                        {name = "🆔 ID Propriétaire", value = tostring(xTarget.source), inline = true},
                        {name = "👨‍💼 Agent", value = xPlayer.getName() .."("..xPlayer.identifier..")", inline = true},
                        {name = "🆔 ID Agent", value = tostring(xPlayer.source), inline = true},
                        {name = "🏠 ID Propriété", value = tostring(pNum), inline = true}
                    },
                    webhookConfig.color.key
                )


                cb(true)
            end)
        end
    end)
end)


RegisterNetEvent("ryze:sendBilling")
AddEventHandler("ryze:sendBilling", function(player, propertyNumber, propertyId)
    local dataProperty = Cfg_Property.main_Menu.propertyList[tonumber(propertyNumber)]
    if dataProperty == nil then
        return false
    end

    local xTarget = ESX.GetPlayerFromId(player)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xTarget then
        if xPlayer then
            if xPlayer.getJob().name ~= "realestateagent" then
                print("[PL-Agence] Securite : Unauthorized billing attempt from " .. xPlayer.identifier)
                return 
            end
            billingStarted[xTarget.source] = {}
            billingStarted[xTarget.source].propertyNumber = propertyNumber
            billingStarted[xTarget.source].price = dataProperty.price
            billingStarted[xTarget.source].playerRealestate = xPlayer.getName()
            billingStarted[xTarget.source].propertyId = propertyId
            TriggerClientEvent("ryze:sendBillingToPlayer", player, billingStarted[xTarget.source])
            
            -- Webhook facturation
            SendWebhook("billing", "Facturation Envoyée", 
                "Un agent a envoyé une facture à un client",
                {
                    {name = "💰 Montant", value = dataProperty.price .. "€", inline = true},
                    {name = "👤 Client", value = xTarget.getName(), inline = true},
                    {name = "🆔 ID Client", value = tostring(player), inline = true},
                    {name = "👨‍💼 Agent", value = xPlayer.getName(), inline = true},
                    {name = "🆔 ID Agent", value = tostring(source), inline = true},
                    {name = "🏠 Type propriété", value = "Type #" .. propertyNumber, inline = true}
                },
                webhookConfig.color.billing
            )
        end
    else
        xPlayer.showNotification("~r~Le joueur en face de vous n'a pas été détecter !")
    end
end)

AddEventHandler('playerDropped', function(reason)
    local source = source

    -- Clean from pInProperty
    if Cfg_Property.pInProperty then
        for pID, players in pairs(Cfg_Property.pInProperty) do
            for k, v in pairs(players) do
                if v.pSource == source then
                    table.remove(players, k)
                    TriggerClientEvent("ryze:refreshPropertyPlayers", -1, Cfg_Property.pInProperty)
                    break
                end
            end
        end
    end

    -- Clean from billingStarted
    if billingStarted[source] then
        billingStarted[source] = nil
    end
end)
PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout

-- =====================================================================
--  ParislifeRP : /suppropri  (TEMPORAIRE, pour les tests - à retirer ensuite)
--  Supprime toutes les propriétés dont le joueur qui tape la commande est propriétaire.
--  Ouvert à tout le monde pour le moment.
-- =====================================================================
RegisterCommand('suppropri', function(source)
    local src = source
    if src == 0 then return print('[PL-Agence] /suppropri : à utiliser en jeu.') end
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local owned = MySQL.query.await('SELECT propertyID, label, price FROM property_created WHERE owner = ?', { xPlayer.identifier }) or {}
    if #owned == 0 then
        return TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez aucune propriété à votre nom.")
    end

    MySQL.update.await('DELETE FROM property_created WHERE owner = ?', { xPlayer.identifier })

    -- mise à jour de la liste des propriétés chez tous les joueurs
    local actualityProperty = MySQL.query.await('SELECT * FROM property_created') or {}
    TriggerClientEvent(Cfg_Property.Prefix .. ":requestProperty", -1, actualityProperty, nil)

    local names = {}
    for _, p in ipairs(owned) do names[#names + 1] = ('%s (ID %s)'):format(p.label or '?', tostring(p.propertyID)) end
    TriggerClientEvent('esx:showNotification', src, ('~g~%d propriété(s) supprimée(s).'):format(#owned))
    print(('[PL-Agence] /suppropri : %s a supprimé ses %d propriété(s) : %s'):format(xPlayer.getName(), #owned, table.concat(names, ', ')))

    SendWebhook("property_delete", "Propriétés supprimées (/suppropri)",
        "Commande de test : le joueur a supprimé toutes ses propriétés",
        {
            { name = "Joueur", value = xPlayer.getName(), inline = true },
            { name = "Identifiant", value = xPlayer.identifier, inline = true },
            { name = "Propriétés", value = table.concat(names, "\n"), inline = false },
        },
        webhookConfig.color.delete
    )
end, false)
