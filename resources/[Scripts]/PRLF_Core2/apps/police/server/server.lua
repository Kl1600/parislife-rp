local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
ESX = exports["es_extended"]:getSharedObject()
local ox_inventory = exports.ox_inventory
local discordDetected =
"https://discord.com/api/webhooks/1332493249054511186/t8IDxwRKXWHGgFOQX8RPrLTE8EWRLV1IVCir4NwOLYrPCIlCbj33LkhLoW_gh3dTk49W"
local discordAmendes =
"https://discord.com/api/webhooks/1385716184661495988/BXoA5IMRj2j0BO-4WQluy6ELWYkCdt0gtwvFGgc_avubCQFVmvPbHNfVZjtThdNWMMLi"
local function sendToDiscord(webhookUrl, title, description, color)
    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = color,
            ["footer"] = {
                ["text"] = os.date("%d/%m/%Y - %H:%M:%S") .. " • Ryze :) (Pas de SKPolice)"
            }
        }
    }

    PerformHttpRequest(webhookUrl, function(err, text, headers) end, 'POST', json.encode({
        username = "Police",
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end
StashesLogs = {}

TriggerEvent('esx_society:registerSociety', 'police', 'police', 'society_police', 'society_police', 'society_police',
    { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'gn', 'gn', 'society_gn', 'society_gn', 'society_gn', { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'municipale', 'municipale', 'society_municipale', 'society_municipale',
    'society_municipale', { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'douane', 'douane', 'society_douane', 'society_douane', 'society_douane',
    { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'gruppe', 'gruppe', 'society_gruppe', 'society_gruppe', 'society_gruppe',
    { type = 'public' })
TriggerEvent('esx_society:registerSociety', 'unicorn', 'unicorn', 'society_unicorn', 'society_unicorn', 'society_unicorn',
    { type = 'public' })

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_police', '(Tout abus sera sanctionné, chaque dépot est retracé)', 80,
            9000000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_police2', '(Tout abus sera sanctionné, chaque dépot est retracé)', 80,
            9000000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_gendarmerie', '(Tout abus sera sanctionné, chaque dépot est retracé)',
            80, 90000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_gendarmerie2', '(Tout abus sera sanctionné, chaque dépot est retracé)',
            80, 90000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_municipale', '(Tout abus sera sanctionné, chaque dépot est retracé)',
            80, 90000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_municipale2', '(Tout abus sera sanctionné, chaque dépot est retracé)',
            80, 90000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_douane', '(Tout abus sera sanctionné, chaque dépot est retracé)', 80,
            90000000, 'steam:')
    end
end)

AddEventHandler('onServerResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' or resourceName == GetCurrentResourceName() then
        Wait(0)
        exports.ox_inventory:RegisterStash('coffre_douane2', '(Tout abus sera sanctionné, chaque dépot est retracé)', 80,
            90000000, 'steam:')
    end
end)

weapons = {
    "WEAPON_FLASHLIGHT",
    "WEAPON_NIGHTSTICK",
    "WEAPON_STUNGUN",
    "menotte",
    "cles_menotte",
    "WEAPON_PEPPERSPRAY",
    "WEAPON_ANTIDOTE",
    "WEAPON_PISTOL",
    "ammo-9",
    "ammo-44",
    "WEAPON_REVOLVER",
    "WEAPON_PUMPSHOTGUN",
    "WEAPON_LGCOUGAR",
    "cartouche",
    "WEAPON_LBD",
    "WEAPON_PUMPSHOTGUN_MK2",
    "ammo-shotgun",
    "WEAPON_SPECIALCARBINE",
    "ammo-rifle",
    "WEAPON_CARBINERIFLE_MK2",
    "WEAPON_COMBATPISTOL",
    "police_scanner",
    "at_flashlight",
    "at_suppressor_light",
    "jumelles",
    "WEAPON_FLASHBANG",
    "WEAPON_SMOK2GRENADE",
    "WEAPON_MEGAPHONE",
    "WEAPON_XREP",
    "stopstick",
    "WEAPON_SMOKEGRENADE",
    "WEAPON_COMBATSHOTGUN",
    "WEAPON_BZGAS"
}



ESX.RegisterServerCallback('ryzeopenInventory', function(source, cb, id)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if Config.Jobs[xPlayer.getJob().name] then
            exports.ox_inventory:forceOpenInventory(xPlayer.source, 'player', tonumber(id))
            TriggerClientEvent('ox_inventory:openInventory', xPlayer.source, 'stash', tonumber(id))
            cb(true)
        else
            cb(false)
        end
    else
        cb(false)
    end
end)

local inFine = {}


-- =====================================================================
-- ParislifeRP : anti-abus des amendes (police, gendarmerie, douane...)
-- Maximum CodePenal.MaxCharges chefs d'inculpation sur une même personne pendant
-- CodePenal.ChargeWindow minutes, tous agents confondus. Compté par identifiant :
-- se déconnecter / reconnecter ne remet pas le compteur à zéro.
-- =====================================================================
local charges = {} -- [identifiant] = { os.time(), ... }

local function ChargeKey(playerId)
    local x = ESX.GetPlayerFromId(playerId)
    return x and x.identifier or ('src:' .. tostring(playerId))
end

local function ActiveCharges(key)
    local list, now, keep = charges[key] or {}, os.time(), {}
    local window = (CodePenal.ChargeWindow or 30) * 60
    for _, t in ipairs(list) do
        if now - t < window then keep[#keep + 1] = t end
    end
    charges[key] = keep
    return keep
end

-- true si on peut encore mettre une amende ; sinon false + minutes avant la prochaine possible
local function CanCharge(playerId)
    local list = ActiveCharges(ChargeKey(playerId))
    if #list < (CodePenal.MaxCharges or 3) then return true, #list end
    local wait = (CodePenal.ChargeWindow or 30) * 60 - (os.time() - list[1])
    return false, #list, math.max(1, math.ceil(wait / 60))
end

local function AddCharge(playerId)
    local key = ChargeKey(playerId)
    local list = ActiveCharges(key)
    list[#list + 1] = os.time()
    return #list
end

-- utilisable par les autres apps du Core2 (ex. menu des amendes de police2)
_G.PRLF_FineCanCharge = CanCharge
_G.PRLF_FineAddCharge = AddCharge

local function LimitMessage(count, minutes)
    return ("~r~Limite atteinte~s~ : %d chefs d'inculpation maximum sur cette personne. Prochaine amende possible dans ~y~%d min~s~."):format(
        CodePenal.MaxCharges or 3, minutes or 0)
end

-- ParislifeRP : amende commune (montant libre ou Code Pénal). reason = nom de l'infraction (ou nil)
local function GiveFine(source, playerId, fineAmount, maxAmount, reason)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if Config.Jobs[xPlayer.getJob().name] then
            local xTarget = ESX.GetPlayerFromId(playerId)
            fineAmount = math.floor(tonumber(fineAmount) or 0)
            if fineAmount <= 0 or fineAmount >= maxAmount then return end -- PRLF : montant vérifié côté serveur (un montant négatif donnait de l'argent)
            if not xTarget then return end
            local okCharge, _, waitMin = CanCharge(playerId)
            if not okCharge then
                PoliceNotifyPlayer(source, LimitMessage(nil, waitMin))
                return
            end

            if xTarget then
                local playerBank = xTarget.getAccount('bank').money
                local playerCoords = GetEntityCoords(GetPlayerPed(source))
                local targetCoords = GetEntityCoords(GetPlayerPed(playerId))

                xTarget.removeAccountMoney('bank', fineAmount)
                local nCharges = AddCharge(playerId)
                local why = reason and (' (~y~' .. reason .. '~s~)') or ''
                PoliceNotifyPlayer(xTarget.source,
                    'Vous avez reçu une amende de ~r~' .. fineAmount .. '€~s~' .. why .. '.')
                PoliceNotifyPlayer(source, 'Vous avez mis une amende de ~r~' .. fineAmount .. '€~s~' .. why ..
                    (' ~c~(%d/%d chefs d\'inculpation)'):format(nCharges, CodePenal.MaxCharges or 3))

                local logMessage = string.format(
                    "**💰 Nouvelle amende infligée**\n\n" ..
                    "**👮 Policier :**\n" ..
                    "- **Nom** : %s\n" ..
                    "- **ID** : %s\n" ..
                    "- **Métier** : %s\n" ..
                    "- **Grade** : %s\n" ..
                    "- **Identifiant** : %s\n" ..
                    "- **Position** : X: %.2f, Y: %.2f, Z: %.2f\n\n" ..
                    "**🎯 Cible :**\n" ..
                    "- **Nom** : %s\n" ..
                    "- **ID** : %s\n" ..
                    "- **Identifiant** : %s\n" ..
                    "- **Position** : X: %.2f, Y: %.2f, Z: %.2f\n\n" ..
                    "**💸 Informations financières :**\n" ..
                    "- **Infraction** : %s\n" ..
                    "- **Chef d'inculpation** : %s\n" ..
                    "- **Montant de l'amende** : %s€\n" ..
                    "- **Argent en banque avant** : %s€\n" ..
                    "- **Argent en banque après** : %s€\n" ..
                    "- **Statut** : %s",
                    xPlayer.getName(),
                    source,
                    xPlayer.getJob().label,
                    xPlayer.getJob().grade_label,
                    xPlayer.identifier,
                    playerCoords.x, playerCoords.y, playerCoords.z,
                    xTarget.getName(),
                    playerId,
                    xTarget.identifier,
                    targetCoords.x, targetCoords.y, targetCoords.z,
                    reason or "Montant libre",
                    ("%d/%d"):format(nCharges, CodePenal.MaxCharges or 3),
                    fineAmount,
                    playerBank,
                    xTarget.getAccount('bank').money,
                    (playerBank >= fineAmount) and "✅ Payée intégralement" or "⚠️ Fonds insuffisants"
                )

                inFine[playerId] = {
                    policierSource = source,
                    fineAmount = fineAmount,
                    playerBank = playerBank,
                    playerCoords = playerCoords,
                    targetCoords = targetCoords,
                }
                sendToDiscord(discordAmendes, "🚨 Amende Police", logMessage,
                    (playerBank >= fineAmount) and 65280 or 16776960)

                if playerBank < fineAmount then
                    PoliceNotifyPlayer(source,
                        'La personnage n\'a pas suffisamment d\'argent pour payer l\'amende, mais l\'amende a été infligée.')
                end
            end
        end
    end
end

RegisterServerEvent('esx_policejob:giveFineFromBank')
AddEventHandler('esx_policejob:giveFineFromBank', function(playerId, fineAmount)
    GiveFine(source, playerId, fineAmount, 300000, nil)
end)

-- ParislifeRP : amende du Code Pénal (le montant est recalculé ici, jamais pris du client)
RegisterServerEvent('prlf_police:codeFine')
AddEventHandler('prlf_police:codeFine', function(playerId, cat, idx, qty)
    local src = source
    playerId = tonumber(playerId)
    if not playerId or not GetPlayerName(playerId) then return end
    local amount, it = CodePenalAmount(cat, idx, qty)
    if not amount then return end
    local d = #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(playerId)))
    if d > (CodePenal.MaxDistance or 5.0) then
        PoliceNotifyPlayer(src, 'La personne est trop loin.')
        return
    end
    local reason = it.label
    if it.unit then reason = ('%s x%d'):format(it.label, math.floor(tonumber(qty) or 1)) end
    GiveFine(src, playerId, amount, CodePenal.MaxAmount + 1, reason)
end)

RegisterServerEvent('ryze_police:giveFacture')
AddEventHandler('ryze_police:giveFacture', function(playerId, factureAmount)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if not Config.Jobs[xPlayer.getJob().name] then return end

    local xTarget = ESX.GetPlayerFromId(playerId)
    if not xTarget then return end

    local playerCoords = GetEntityCoords(GetPlayerPed(source))
    local targetCoords = GetEntityCoords(GetPlayerPed(playerId))

    if inFine[playerId] then
        PoliceNotifyPlayer(source, 'La cible est déjà en amende.')
        return
    end

    local distance = #(vector3(playerCoords.x, playerCoords.y, playerCoords.z) - vector3(targetCoords.x, targetCoords.y, targetCoords.z))
    if distance > 5.0 then
        PoliceNotifyPlayer(source, 'La cible est trop loin.')
        return
    end

    PoliceNotifyPlayer(source,
        'Facture de ~r~' .. factureAmount .. '€~s~ envoyée. En attente de réponse...')
    TriggerClientEvent('ryze_police:askFacture', playerId, source, factureAmount, xPlayer.getJob().label)
end)

RegisterServerEvent('ryze_police:respondFacture')
AddEventHandler('ryze_police:respondFacture', function(policierSource, factureAmount, accepted)
    local source = source
    inFine[source] = nil

    local xTarget = ESX.GetPlayerFromId(source)
    local xPlayer = ESX.GetPlayerFromId(policierSource)

    if not xTarget or not xPlayer then return end
    if not Config.Jobs[xPlayer.getJob().name] then return end

    if not accepted then
        PoliceNotifyPlayer(policierSource,
            '~r~La facture de ' .. factureAmount .. '€ a été refusée.')
        PoliceNotifyPlayer(source,
            'Vous avez ~r~refusé~s~ la facture de ' .. factureAmount .. '€.')
        return
    end

    local playerBank = xTarget.getAccount('bank').money
    local playerCoords = GetEntityCoords(GetPlayerPed(policierSource))
    local targetCoords = GetEntityCoords(GetPlayerPed(source))

    local distance = #(vector3(playerCoords.x, playerCoords.y, playerCoords.z) - vector3(targetCoords.x, targetCoords.y, targetCoords.z))
    if distance > 5.0 then
        PoliceNotifyPlayer(source, 'La cible est trop loin.')
        return
    end

    xTarget.removeAccountMoney('bank', factureAmount)

    local societyPart = math.floor(factureAmount * 0.5)
    local jobName = xPlayer.getJob().name

    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. jobName, function(account)
        if account then
            account.addMoney(societyPart)
        end
    end)

    PoliceNotifyPlayer(xTarget.source,
        'Vous avez payé une facture de ~r~' .. factureAmount .. '€.')
    PoliceNotifyPlayer(policierSource,
        '~g~Facture acceptée ! ~r~' ..
        factureAmount .. '€~s~ (~g~' .. societyPart .. '€~s~ reversé à l\'entreprise)')

    local logMessage = string.format(
        "**🧾 Nouvelle facture payée**\n\n" ..
        "**👮 Agent :**\n" ..
        "- **Nom** : %s\n" ..
        "- **ID** : %s\n" ..
        "- **Métier** : %s\n" ..
        "- **Grade** : %s\n" ..
        "- **Identifiant** : %s\n" ..
        "- **Position** : X: %.2f, Y: %.2f, Z: %.2f\n\n" ..
        "**🎯 Cible :**\n" ..
        "- **Nom** : %s\n" ..
        "- **ID** : %s\n" ..
        "- **Identifiant** : %s\n" ..
        "- **Position** : X: %.2f, Y: %.2f, Z: %.2f\n\n" ..
        "**💸 Informations financières :**\n" ..
        "- **Montant de la facture** : %s€\n" ..
        "- **Part entreprise (50%%)** : %s€\n" ..
        "- **Argent en banque avant** : %s€\n" ..
        "- **Argent en banque après** : %s€\n" ..
        "- **Statut** : %s",
        xPlayer.getName(),
        policierSource,
        xPlayer.getJob().label,
        xPlayer.getJob().grade_label,
        xPlayer.identifier,
        playerCoords.x, playerCoords.y, playerCoords.z,
        xTarget.getName(),
        source,
        xTarget.identifier,
        targetCoords.x, targetCoords.y, targetCoords.z,
        factureAmount,
        societyPart,
        playerBank,
        xTarget.getAccount('bank').money,
        (playerBank >= factureAmount) and "✅ Payée intégralement" or "⚠️ Fonds insuffisants"
    )

    sendToDiscord(discordAmendes, "🧾 Facture Police", logMessage,
        (playerBank >= factureAmount) and 3066993 or 16776960)
end)

RegisterServerEvent("ryze:depositStuff")
AddEventHandler("ryze:depositStuff", function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer then
        if Config.Jobs[xPlayer.getJob().name] then
            for k, v in pairs(weapons) do
                local item = exports.ox_inventory:GetItem(source, v, nil, false)
                if item then
                    if item.count > 0 then
                        exports.ox_inventory:RemoveItem(source, item.name, item.count, nil, item.slot)
                    end
                end
            end
        end
    end
end)


RegisterNetEvent('ryze:armurerie')
AddEventHandler('ryze:armurerie', function(item, count)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer then
        if Config.Jobs[xPlayer.getJob().name] then
            ox_inventory:AddItem(source, item, count, {
                description = "Arme de " .. xPlayer.getName() .. "\nMétier: " .. xPlayer.getJob().label,
                ryzeDetected = true
            })
            PoliceNotifyPlayer(source, "Vous avez reçu votre arme~b~")
        else
            print("Une personne a essayer d'utiliser le système de give police", source, item, count, xPlayer.getName())
            DropPlayer(_source, "Vous n'êtes pas keuf")
        end
    end
end)


ESX.RegisterServerCallback('ryze_police:getVehicleInfos', function(source, cb, plate)
    MySQL.Async.fetchAll('SELECT owner FROM owned_vehicles WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(result)
        local retrivedInfo = {
            plate = plate
        }

        if result[1] then
            MySQL.Async.fetchAll('SELECT firstname, lastname FROM users WHERE identifier = @identifier', {
                ['@identifier'] = result[1].owner
            }, function(result2)
                retrivedInfo.owner = result2[1].firstname .. ' ' .. result2[1].lastname

                cb(retrivedInfo)
            end)
        else
            cb(retrivedInfo)
        end
    end)
end)



ESX.RegisterServerCallback('ryze:getOtherPlayerData', function(source, cb, target)
    local xPlayer = ESX.GetPlayerFromId(target)
    local data = {}

    if xPlayer then
        data = {
            name = (xPlayer.variables.firstName and xPlayer.variables.lastName) and
                (xPlayer.variables.firstName .. " " .. xPlayer.variables.lastName) or "Aucune CNI",
            sex = xPlayer.variables.sex or "Aucun sexe",
            height = xPlayer.variables.height or "Aucune taille",
            job = xPlayer.job and xPlayer.job.label or "Aucun métier",
            job2 = xPlayer.job2 and xPlayer.job2.label or "Aucune mafia",
            inventory = xPlayer.inventory or "Aucun inventaire",
            accounts = xPlayer.accounts or "Aucun argent détecter",
            dob = xPlayer.variables.dateofbirth or "Aucune date de naissance",
            money = (xPlayer.getMoney() and xPlayer.getMoney() .. " €") or "Aucun liquide",
            bank = (xPlayer.getAccount("bank") and xPlayer.getAccount("bank").money .. "€") or "Aucune banque",
            phone_number = exports["lb-phone"]:GetEquippedPhoneNumber(target) or "Aucun numéro de téléphone",
            licenses = {}
        }

        MySQL.Async.fetchAll(
            'SELECT * FROM user_licenses WHERE owner = @owner',
            {
                ['@owner'] = xPlayer.identifier
            },
            function(result)
                if result then
                    for k, v in pairs(result) do
                        if v.type == "dmv" then
                            result[k].label = "Code"
                        elseif v.type == "drive" then
                            result[k].label = "Permis"
                        end
                    end
                    data.licenses = result
                else
                    data.licenses = "Aucune licence"
                end

                cb(data)
            end
        )
    else
        cb(false)
    end
end)


RegisterServerEvent('ryze_police:putInVehicle')
AddEventHandler('ryze_police:putInVehicle', function(target)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local data = Config.Jobs[xPlayer.job.name]
        if data then
            TriggerClientEvent('ryze_police:putInVehicle', target)
        end
    end
end)

RegisterServerEvent('ryze_police:OutVehicle')
AddEventHandler('ryze_police:OutVehicle', function(target)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local data = Config.Jobs[xPlayer.job.name]
        if data then
            TriggerClientEvent('ryze_police:OutVehicle', target)
        end
    end
end)

RegisterServerEvent("ryze:annonce")
AddEventHandler("ryze:annonce", function(info)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local data = Config.Jobs[xPlayer.job.name]
        if data then
            if data.Annonce and data.Annonce[info] then
                TriggerClientEvent("Ryze:AnnonceClient", -1, data.Annonce[info])
            end
        end
    end
end)

RegisterNetEvent("ryze:AskRenfort")
AddEventHandler("ryze:AskRenfort", function(reason, system)
    local xPlayer = ESX.GetPlayerFromId(source)
    local data = Config.Jobs[xPlayer.job.name]

    if xPlayer then
        local coords = GetEntityCoords(GetPlayerPed(source))
        if data and reason and data.renfort then
            local renfortData = data.renfort[reason]
            if renfortData then
                local jobsToAlert = {}
                
                if system then
                    if system == "toGN" then
                        jobsToAlert = {"gn"}
                    elseif system == "toPN" then
                        jobsToAlert = {"police"}
                    elseif system == "toPM" then
                        jobsToAlert = {"municipale"}
                    elseif system == "omgad" then
                        jobsToAlert = {"police", "gn", "municipale"}
                    end
                else
                    jobsToAlert = {xPlayer.job.name}
                end
                
                local code = "10-31"
                if reason == "omgad" then
                    code = "10-99"
                end

                for _, jobName in ipairs(jobsToAlert) do
                    exports["lb-tablet"]:AddDispatch({
                        job = jobName,
                        priority = "high",
                        title = "Demande de renfort",
                        description = "L'agent " .. xPlayer.getName() .. " demande du renfort.",
                        code = code,
                        location = {
                            label = "Position de l'agent",
                            coords = coords
                        },
                        time = 600
                    })
                end
            end
        end
    end
end)


RegisterServerEvent("ryze:handcuff")
AddEventHandler("ryze:handcuff", function(targetId)
    local xPlayer = ESX.GetPlayerFromId(source)
    local tPlayer = ESX.GetPlayerFromId(targetId)

    if xPlayer and tPlayer then
        local data = Config.Jobs[xPlayer.job.name]
        if data then
            TriggerClientEvent('ryze:handcuff', targetId)
        else
            print("Job non autorisé pour le menottage")
        end
    else
        print("Erreur: joueur source ou cible introuvable")
    end
end)


RegisterServerEvent('ryze_police:startArrest')
AddEventHandler('ryze_police:startArrest', function(target)
    local targetPlayer = ESX.GetPlayerFromId(target)

    TriggerClientEvent('ryze_police:arrested', targetPlayer.source, source)
    TriggerClientEvent('ryze_police:arrest', source)
end)


RegisterServerEvent('ryze:informatif')
AddEventHandler('ryze:informatif', function(raison)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local name = xPlayer.getName()
    local data = Config.Jobs[xPlayer.job.name]
    if data then
        if data.InfoPerso and data.InfoPerso[raison] then
            local players = ESX.GetExtendedPlayers("job", xPlayer.job.name)
            for k, v in pairs(players) do
                TriggerClientEvent("ryze:infoService", v.source, data.InfoPerso[raison], name)
            end
        end
    end
end)



RegisterNetEvent("ryze:openInventorySaisie")
AddEventHandler("ryze:openInventorySaisie", function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        if not Config.Jobs[xPlayer.getJob().name] then
            return false
        end

        local mystash = exports.ox_inventory:CreateTemporaryStash({
            label = 'Coffre saisie',
            slots = 50,
            maxWeight = 500000,
            items = {}
        })


        StashesLogs[mystash] = mystash
        TriggerClientEvent('ox_inventory:openInventory', source, 'stash', mystash)
    end
end)

local hook = exports.ox_inventory:registerHook('swapItems', function(payload)
    local source = payload.source
    local xPlayer = ESX.GetPlayerFromId(source)

    -- Vérifier si le payload existe
    if not payload then
        return false
    end

    -- Vérifier si le joueur existe
    if not xPlayer then
        return false
    end

    -- Permettre les transferts dans les stash autorisés
    if StashesLogs[payload.toInventory] then
        return true
    end

    -- Permettre les transferts dans le même inventaire (réorganisation)
    if payload.toInventory == payload.fromInventory then
        return true
    end

    -- Fonction pour vérifier et traiter les métadonnées ryzeDetected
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
            PoliceNotifyPlayer(source,
                "~r~Votre tentative vient d'être envoyée à l'équipe staff !")
            return true -- Indique qu'il faut bloquer
        end
        return false    -- Pas de blocage nécessaire
    end

    -- Vérifier le slot source (fromSlot)
    if payload.fromSlot and type(payload.fromSlot) == "table" then
        if checkAndBlockTransfer(payload.fromSlot, "source") then
            return false
        end
    end

    -- Vérifier le slot destination (toSlot)
    -- Correction de la condition logique erronée
    if payload.toSlot and type(payload.toSlot) == "table" then
        if checkAndBlockTransfer(payload.toSlot, "destination") then
            return false
        end
    end

    -- Si aucun problème détecté, autoriser le transfert
    return true
end, {
    itemFilter = {
        WEAPON_PISTOL = true,
        WEAPON_FLASHLIGHT = true,
        WEAPON_NIGHTSTICK = true,
        WEAPON_STUNGUN = true,
        menotte = true,
        cles_menotte = true,
        WEAPON_PEPPERSPRAY = true,
        WEAPON_ANTIDOTE = true,
        WEAPON_LGCOUGAR = true,
        cartouche = true,
        WEAPON_LBD = true,
        WEAPON_PUMPSHOTGUN_MK2 = true,
        ['ammo-shotgun'] = true,
        ['ammo-9'] = true,
        WEAPON_SPECIALCARBINE = true,
        WEAPON_KNIFE = true,
        WEAPON_BZGAS = true,
        ['ammo-rifle'] = true,
        WEAPON_CARBINERIFLE_MK2 = true,
        WEAPON_COMBATPISTOL = true,
        police_scanner = true,
        at_flashlight = true,
        at_suppressor_light = true,
        jumelles = true,
        WEAPON_FLASHBANG = true,
        WEAPON_SMOK2GRENADE = true,
        WEAPON_MEGAPHONE = true,
        stopstick = true,
    }
})

local NumberCharset = {}
local PoliceCharset = {}
for i = 48, 57 do table.insert(NumberCharset, string.char(i)) end
for i = 65, 90 do table.insert(PoliceCharset, string.char(i)) end

local function GetRandomNumber(length)
    Citizen.Wait(1)
    math.randomseed(GetGameTimer())
    if length > 0 then
        return GetRandomNumber(length - 1) .. NumberCharset[math.random(1, #NumberCharset)]
    else
        return ''
    end
end

local function GetRandomLetter(length)
    Citizen.Wait(1)
    math.randomseed(GetGameTimer())
    if length > 0 then
        return GetRandomLetter(length - 1) .. PoliceCharset[math.random(1, #PoliceCharset)]
    else
        return ''
    end
end

local function GeneratePolicePlate()
    local generatedPlate
    while true do
        Citizen.Wait(2)
        math.randomseed(GetGameTimer())
        generatedPlate = string.upper(GetRandomLetter(4) .. GetRandomNumber(4))
        local result = MySQL.Sync.fetchScalar("SELECT 1 FROM open_car WHERE value = @plate",
            { ['@plate'] = generatedPlate })
        if not result then break end
    end
    return generatedPlate
end

RegisterServerEvent('ryze_police:newPoliceVehicle')
AddEventHandler('ryze_police:newPoliceVehicle', function(vehicleName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local jobName = xPlayer.getJob().name
    local jobConfig = Config.Jobs[jobName]

    if not jobConfig then
        print(("[ryze_police] ^1ANTI-CHEAT^0 : %s (ID:%d) a tenté de sortir un véhicule de service sans être policier (job:%s)")
            :format(
                xPlayer.getName(), src, jobName))
        return
    end

    if not vehicleName or type(vehicleName) ~= "string" then
        print(("[ryze_police] ^1ANTI-CHEAT^0 : %s (ID:%d) a envoyé un nom de véhicule invalide"):format(
            xPlayer.getName(), src))
        return
    end

    local vehicleFound = false
    if jobConfig.garage and jobConfig.garage.Vehicle then
        for _, section in ipairs(jobConfig.garage.Vehicle) do
            if section.entries then
                for _, entry in pairs(section.entries) do
                    if entry.id == vehicleName then
                        vehicleFound = true
                        break
                    end
                end
            end
            if vehicleFound then break end
        end
    end

    if not vehicleFound then
        print(("[ryze_police] ^1ANTI-CHEAT^0 : %s (ID:%d) a tenté de sortir un véhicule non-autorisé (%s) pour le job %s")
            :format(
                xPlayer.getName(), src, tostring(vehicleName), jobName))
        return
    end

    local serverPlate = GeneratePolicePlate()

    if GetResourceState('vConcessjob') == 'started' then
        exports.vConcessjob:RegisterKey(serverPlate, src)
    end

    TriggerClientEvent('ryze_police:applyServicePlate', src, serverPlate, vehicleName)
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
