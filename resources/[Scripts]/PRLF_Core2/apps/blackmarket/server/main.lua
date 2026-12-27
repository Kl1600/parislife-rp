local _ENV = PRLF2_Env('blackmarket') -- PRLF_Core2 : environnement isolé (ryze_blackmarket)
local savePath = GetResourcePath(GetCurrentResourceName()) .. '/data/purchases.json'
local lastPurchaseTime = {}
local DISCORD_WEBHOOK =
"https://discord.com/api/webhooks/1258026331078135891/nmy4eeBJDSBaBpN9OwmbEHy-yMZZj8XC-C3sy2CzL2nmoC9y5ibdRtaCOH-jhvoxBUmS"

local function LoadPurchaseData()
    local file = io.open(savePath, 'r')
    if file then
        local content = file:read('*all')
        file:close()
        lastPurchaseTime = json.decode(content) or {}
    end
end

local function SavePurchaseData()
    local file = io.open(savePath, 'w+')
    if file then
        file:write(json.encode(lastPurchaseTime))
        file:close()
    end
end

CreateThread(function()
    local dataDir = GetResourcePath(GetCurrentResourceName()) .. '/data'
    os.execute('mkdir "' .. dataDir .. '"')
    LoadPurchaseData()
    print('[Blackmarket] Données de achats chargées')
end)

CreateThread(function()
    while true do
        Wait(5 * 60 * 1000)
        SavePurchaseData()
    end
end)

local function GetPlayerDetails(xPlayer)
    if Ryze.Framework == 'qb' then
        local name = xPlayer.PlayerData.charinfo.firstname .. ' ' .. xPlayer.PlayerData.charinfo.lastname
        return name, xPlayer.PlayerData.citizenid
    else
        return xPlayer.getName(), xPlayer.identifier
    end
end

local function GetPlayerGang(xPlayer)
    if Ryze.Framework == 'qb' then
        return xPlayer.PlayerData.gang.name, xPlayer.PlayerData.gang.isboss
    else
        return (xPlayer.job2 and xPlayer.job2.name) or "unknown", (xPlayer.job2 and xPlayer.job2.grade_name == 'boss')
    end
end

local function SendDiscordLog(xPlayer, sourceId, weaponName, weaponLabel, price, quantity)
    if not DISCORD_WEBHOOK or DISCORD_WEBHOOK == "" then return end

    local gangName, _ = GetPlayerGang(xPlayer)
    local pName, pId = GetPlayerDetails(xPlayer)

    local embeds = { {
        ["title"] = "Achat marché noir",
        ["description"] = string.format("**%s** (`%s`) a acheté **%s** pour **€%s**", pName, pId, weaponLabel,
            tostring(price)),
        ["color"] = 16711680,
        ["fields"] = {
            { name = "Gang",               value = gangName,                                          inline = true },
            { name = "Arme",               value = string.format("%s (%s)", weaponLabel, weaponName), inline = true },
            { name = "Prix",               value = tostring(price),                                   inline = true },
            { name = "Quantité",           value = tostring(quantity or 1),                           inline = true },
            { name = "ID joueur (source)", value = tostring(sourceId),                                inline = true }
        },
        ["footer"] = { text = os.date("!%Y-%m-%d %H:%M:%S UTC") }
    } }

    PerformHttpRequest(DISCORD_WEBHOOK, function(err, text, headers) end, "POST",
        json.encode({
            username = "Blackmarket Logs",
            avatar_url =
            "https://media.discordapp.net/attachments/1173646691757469727/1415363864383586304/image.png?ex=68cc2a51&is=68cad8d1&hm=c75f1d736ef3ce568960d4ba1fe68f4399faeb9ffd36a4cfa7573cb750c8f7b0&=&format=webp&quality=lossless&width=900&height=900",
            embeds = embeds
        }),
        { ["Content-Type"] = "application/json" }
    )
end

local function formatTimeLeft(seconds)
    if seconds < 0 then seconds = 0 end
    local days    = math.floor(seconds / 86400)
    local hours   = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)

    if days > 0 then
        return string.format("%d jours, %d heures", days, hours)
    elseif hours > 0 then
        return string.format("%d heures, %d minutes", hours, minutes)
    else
        return string.format("%d minutes", minutes)
    end
end

local function canPurchaseWeapon(gangName, weaponName, data)
    local currentTime = os.time()
    local days = 7

    if data and data.cooldownDays then
        days = data.cooldownDays
    end

    local cooldownTime = days * 24 * 60 * 60

    if lastPurchaseTime[gangName] and lastPurchaseTime[gangName][weaponName] then
        local timeDiff = currentTime - lastPurchaseTime[gangName][weaponName]
        local remaining = cooldownTime - timeDiff
        if remaining > 0 then
            return false, remaining
        end
    end
    return true, 0
end

local function Content(source, data)
    local retval = false
    local items = (data and data.item) or {}
    local method = "black_money"
    local xPlayer = GetPlayer(source)

    if not xPlayer then
        print("Error Code 18, Open ticket")
        return false
    end
    if type(items) ~= 'table' or not method then return false end

    local playerPed = GetPlayerPed(source)
    local playerCoords = GetEntityCoords(playerPed)
    local isNearPoint = false

    for _, point in pairs(Ryze.Points) do
        local dist = #(playerCoords - vector3(point.position.x, point.position.y, point.position.z))
        if dist < 15.0 then
            isNearPoint = true
            break
        end
    end

    if not isNearPoint then
        print("[ANTI-CHEAT] Joueur " .. GetPlayerName(source) .. " a essaye d'acheter sans etre au marche noir!")
        DropPlayer(source, "Exploit detecte : position invalide.")
        return false
    end

    local gangName, isBoss = GetPlayerGang(xPlayer)

    if not isBoss then
        TriggerClientEvent('esx:showNotification', source, "Vous n'êtes pas autorisé à faire des achats au marché noir.")
        return false
    end

    if not gangName or gangName == "unknown" or gangName == "none" then
        TriggerClientEvent('esx:showNotification', source, "Vous devez avoir un gang pour utiliser le marché noir.")
        return false
    end

    local expectedPrice = 0

    for _, j in pairs(items) do
        local itemLabel = j and j.name
        local itemCount = tonumber(j and j.count) or 1

        if not itemLabel or itemCount <= 0 then return false end

        local foundItem = false
        for k, v in pairs(Ryze.Items) do
            if v and itemLabel == v.label then
                local canBuy, timeLeft = canPurchaseWeapon(gangName, k, v)
                if not canBuy then
                    TriggerClientEvent('esx:showNotification', source,
                        string.format("Vous devez patienter %s pour acheter: %s", formatTimeLeft(timeLeft), itemLabel))
                    return false
                end

                if v.revendication then
                    local canBuyWithRevendication = false
                    local RevendicationRes = exports['resource']:GetClaimsByJobName(gangName)

                    if not RevendicationRes or not RevendicationRes.claims then
                        TriggerClientEvent('esx:showNotification', source,
                            "Aucune revendication trouvée ! Impossible d'acheter " .. itemLabel)
                        return false
                    end

                    for _, claim in pairs(RevendicationRes.claims) do
                        if claim.territory_id == v.revendication then
                            canBuyWithRevendication = true
                            break
                        end
                    end

                    if not canBuyWithRevendication then
                        TriggerClientEvent('esx:showNotification', source,
                            "~r~Vous devez revendiquer le territoire [" .. v.revendication ..
                            "] pour acheter " .. itemLabel)
                        return false
                    end
                end

                expectedPrice = expectedPrice + (v.price * itemCount)
                foundItem = true
                break
            end
        end

        if not foundItem then
            return false
        end
    end

    if expectedPrice <= 0 then return false end
    local checkMoney = RemoveMoney(source, method, expectedPrice)
    if not checkMoney then
        TriggerClientEvent('esx:showNotification', source, "Vous n'avez pas assez d'argent pour valider le panier.")
        return false
    end

    for _, j in pairs(items) do
        local itemLabel = j and j.name
        local itemCount = tonumber(j and j.count) or 1

        for k, v in pairs(Ryze.Items) do
            if v and itemLabel == v.label then
                local finalCount = itemCount * (v.quantity or 1)

                if AddItem(source, k, finalCount) then
                    retval = true

                    if not lastPurchaseTime[gangName] then
                        lastPurchaseTime[gangName] = {}
                    end
                    lastPurchaseTime[gangName][k] = os.time()

                    local logsPrice = (v.price * itemCount)
                    SendDiscordLog(xPlayer, source, k, itemLabel, logsPrice, finalCount)
                end
                break
            end
        end
    end

    SavePurchaseData()
    return retval
end

if Ryze.Framework == "qb" then
    QBCore.Functions.CreateCallback("cas-server:BuyProducts", function(source, cb, data)
        local check = Content(source, data)
        cb(check)
    end)
elseif Ryze.Framework == "esx" then
    ESX.RegisterServerCallback("cas-server:BuyProducts", function(source, cb, data)
        local check = Content(source, data)
        cb(check)
    end)
end

PRLF2_Done('blackmarket') -- PRLF_Core2 : fichier chargé jusqu'au bout
