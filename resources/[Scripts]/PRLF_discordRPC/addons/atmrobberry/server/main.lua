-- cooldown par JOUEUR (identifiant Rockstar, pas l'ID serveur) : valable sur tous les DAB,
-- garde même après une déconnexion / reconnexion ou un redémarrage de la ressource
local function getPlayerCooldown(identifier)
    return GetResourceKvpInt('atm_cd:' .. identifier)
end
local function setPlayerCooldown(identifier, untilTime)
    SetResourceKvpInt('atm_cd:' .. identifier, untilTime)
end

AtmRobbery.WebhookURL = Config.Webhooks.AtmRobbery

local function SendLog(title, message, color)
    Discord.sendLog(AtmRobbery.WebhookURL, title, message, color)
end

lib.callback.register('mns-atmrobbery:checkforpolice', function()
    local copCount = 0

    for i = 1, #AtmRobbery.Police.Job do
        local xPlayers = ESX.GetExtendedPlayers('job', AtmRobbery.Police.Job[i])
        copCount = copCount + #xPlayers
    end

    return copCount >= AtmRobbery.Police.required
end)

local atmCooldowns = {}

local activeRobberies = {}

lib.callback.register('mns-atmrobbery:checktime', function(source, atmCoords, method)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end

    local currentTime = os.time()
    local playerCooldownDuration = (AtmRobbery.PlayerCooldownMinutes or 90) * 60
    local atmCooldownDuration = (AtmRobbery.AtmCooldownMinutes or 5) * 60

    local playerUntil = getPlayerCooldown(xPlayer.identifier)
    if playerUntil > currentTime then
        return false, playerUntil - currentTime, "playerCooldowns"
    end

    local atmKey = string.format("%.1f,%.1f,%.1f", atmCoords.x, atmCoords.y, atmCoords.z)
    if atmCooldowns[atmKey] and atmCooldowns[atmKey] > currentTime then
        local remainingTime = atmCooldowns[atmKey] - currentTime
        return false, remainingTime, "atmCooldowns"
    end

    local requiredItem = nil
    if method == 'hack' then
        requiredItem = AtmRobbery.HackingItem
    else
        print(string.format("[Security] Player %s attempted invalid method: %s", xPlayer.identifier, tostring(method)))
        return false
    end

    if requiredItem and not xPlayer.hasItem(requiredItem) then
        print(string.format("[Security] Player %s missing item %s for robbery", xPlayer.identifier, requiredItem))
        return false
    end

    -- Register Robbery State
    setPlayerCooldown(xPlayer.identifier, currentTime + playerCooldownDuration)
    atmCooldowns[atmKey] = currentTime + atmCooldownDuration

    activeRobberies[src] = {
        startTime = currentTime,
        method = method,
        coords = atmCoords,
        collectedCount = 0,
        maxCollect = 1
    }

    xPlayer.removeInventoryItem(AtmRobbery.HackingItem, 1)
    return true
end)

lib.callback.register('mns-atmrobbery:server:hasItem', function(source, item)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    return xPlayer.hasItem(item)
end)

RegisterServerEvent('mns-atmrobbery:MinigameResult')
AddEventHandler('mns-atmrobbery:MinigameResult', function(success)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not success then
        -- le cooldown du joueur est gardé même si le braquage est interrompu
        activeRobberies[src] = nil

        if xPlayer then
            SendLog("Ã‰chec Braquage", "**Joueur:** " ..xPlayer.getName() .. "\n**License:** " .. xPlayer.identifier .. "\n**Raison:** Ã‰chec du mini-jeu", 16711680)
        end
    end
end)

RegisterNetEvent('mns-atmrobbery:GiveReward')
AddEventHandler('mns-atmrobbery:GiveReward', function(atmCoords, method)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local robbery = activeRobberies[src]
    if not robbery then
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
        print(string.format("[Security] Player %s tried to get reward without active robbery", xPlayer.identifier))
        SendLog("Tentative Exploit",
            "**Joueur:** " ..
            xPlayer.getName() .. "\n**License:** " .. xPlayer.identifier .. "\n**Raison:** Pas de braquage actif", 0)
        return
    end

    -- piratage automatique : la récompense n'arrive pas avant la fin de l'animation
    local minSeconds = math.floor((AtmRobbery.Hacking.AutoHackDuration or 10000) / 1000) - 2
    if os.time() - (robbery.startTime or 0) < minSeconds then
        print(string.format("[Security] Player %s reward too early.", xPlayer.identifier))
        return
    end

    local dist = #(vector3(robbery.coords.x, robbery.coords.y, robbery.coords.z) - vector3(atmCoords.x, atmCoords.y, atmCoords.z))
    if dist > 5.0 then
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
        print(string.format("[Security] Player %s mismatch coordinates.", xPlayer.identifier))
        return
    end

    if robbery.collectedCount >= robbery.maxCollect then
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
        print(string.format("[Security] Player %s exceeded reward limit.", xPlayer.identifier))
        activeRobberies[src] = nil -- End it
        return
    end

    robbery.collectedCount = robbery.collectedCount + 1

    local amount = 0
    local isHack = (method == 'hacking' or method == 'piratage' or method == 'hack')

    if (isHack and robbery.method ~= 'hack') then
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
        print(string.format("[Security] Player %s method mismatch (Start: %s, Claim: %s)", xPlayer.identifier,
            robbery.method, method))
        return
    end

    if isHack then
        local baseValue = AtmRobbery.Reward.cash_prop_value
        if AtmRobbery.Reward.UseRandomAmounts then
            baseValue = math.random(AtmRobbery.Hacking.MinReward, AtmRobbery.Hacking.MaxReward)
        end
        amount = baseValue
    end

    amount = math.floor(amount)

    local ped = GetPlayerPed(src)
    local playerCoords = GetEntityCoords(ped)
    if #(playerCoords - vector3(atmCoords.x, atmCoords.y, atmCoords.z)) > 15.0 then
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
        print(string.format("[Security] Player %s too far from ATM", xPlayer.identifier))
        return
    end

    xPlayer.addAccountMoney("black_money", amount)
    TriggerClientEvent('prlf_discordrpc:notify', src, "Vous avez ramassé une liasse de billets !")

    SendLog("Braquage Réussi",
        "**Joueur:** " .. xPlayer.getName() .. "\n**Gain:** $" .. amount .. "\n**Type:** " .. method, 65280)

    if xPlayer then
        if xPlayer.job2 and xPlayer.job2.name ~= "unemployed2" then
            exports.resource:AddPoints(
                xPlayer.job2.name,
                "atm",
                "braquage_atm",
                "Braquage ATM"
            )
        end
    end

    if robbery.collectedCount >= robbery.maxCollect then
        activeRobberies[src] = nil
    end
end)


RegisterNetEvent('mns-atmrobbery:server:policeAlert')
AddEventHandler('mns-atmrobbery:server:policeAlert', function()
    local src = source
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)

    if activeRobberies[src] then
        for _, jobName in ipairs({"police", "gn"}) do
            PRLF_AddDispatch({
                job = jobName,
                priority = "high",
                title = "Braquage ATM",
                description = "Un distributeur de billets est en cours de piratage.",
                code = "10-90",
                location = {
                    label = "Distributeur automatique",
                    coords = coords
                },
                time = 600
            })
        end
    else
        exports["WaveShield"]:banPlayer(source, "Tentative d'exploit", "Tentative d'exploit", "Main", 1000000)
    end
end)

