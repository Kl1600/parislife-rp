Core.RegisterModule("vote", "server")

local vote = {
    webhook = "https://discord.com/api/webhooks/1538998215834214430/pxGlHRUjRVdPyGC4jbRVLJt3Cujez8g8mQhs0ZArdEJ1F3yaVXILb4wQXKTVCY8JDayO",
    token = "SE82X6LPZHDC",

    rewards = {
        {
            label = "25.000€ 💰",
            type = "account",
            name = "money",
            amount = 25000,
            chance = 1, -- 1% de chance
        },
        {
            label = "10 000€ Sale 🤫",
            type = "account",
            name = "black_money",
            amount = 10000,
            chance = 4 -- 4% de chance
        },
        {
            label = "Gilet par balles 🛡️",
            type = "item",
            name = "armour",
            amount = 1,
            chance = 10 -- 10% de chance
        },
        {
            label = "500€ 💵",
            type = "account",
            name = "money",
            amount = 500,
            chance = 20 -- 20% de chance
        },
        {
            label = "300€ 💵",
            type = "account",
            name = "money",
            amount = 300,
            chance = 65 -- 65% de chance
        }
    }
}

AddEventHandler("onResourceStart", function(resourceName)
    if (resourceName == GetCurrentResourceName()) then
        math.randomseed(GetGameTimer() + os.time())
        print("^5[RyzeStore]^0 Ryzeeeee Vote ^8|^0 ^7 Load   ^0")
    end
end)

local claimedVotes = {}

local function urlencode(str)
    if str then
        str = string.gsub(str, "\n", "\r\n")
        str = string.gsub(str, "([^%w %-%_%.%~])", function(c)
            return string.format("%%%02X", string.byte(c))
        end)
        str = string.gsub(str, " ", "%%20")
    end
    return str
end

local function GiveReward(xPlayer, reward)
    if not reward or not reward.type then return end

    if reward.type == "account" then
        if reward.name == "money" and xPlayer.addMoney then
            xPlayer.addMoney(reward.amount)
        elseif xPlayer.addAccountMoney then
            xPlayer.addAccountMoney(reward.name, reward.amount)
        end
    elseif reward.type == "item" then
        if xPlayer.addInventoryItem then
            xPlayer.addInventoryItem(reward.name, reward.amount or 1)
        elseif xPlayer.addItem then
            xPlayer.addItem(reward.name, reward.amount or 1)
        end
    elseif reward.type == "weapon" then
        if xPlayer.addWeapon then
            xPlayer.addWeapon(reward.name, reward.ammo or 100)
        end
    end
end

local function GetRandomReward(rewards)
    local totalWeight = 0
    for _, reward in ipairs(rewards) do
        totalWeight = totalWeight + (reward.chance or 0)
    end

    if totalWeight <= 0 then return nil end

    local randomNumber = math.random(1, totalWeight)
    local currentWeight = 0

    for _, reward in ipairs(rewards) do
        currentWeight = currentWeight + (reward.chance or 0)
        if randomNumber <= currentWeight then
            return reward
        end
    end

    return rewards[1]
end

RegisterCommand("claimvote", function(source, args, rawCommand)
    local src = source
    if src == 0 then return end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local playerName = xPlayer.getName()
    local identifier = xPlayer.identifier

    local currentTime = os.time()
    if claimedVotes[identifier] and (currentTime - claimedVotes[identifier]) < 3600 then
        local remainingSeconds = 3600 - (currentTime - claimedVotes[identifier])
        local remainingMinutes = math.ceil(remainingSeconds / 60)
        TriggerClientEvent('prlf_discordrpc:notify', src,
            string.format('Vous devez attendre %d minute(s) avant de réclamer votre vote à nouveau.', remainingMinutes))
        return
    end

    local url = "https://api.top-serveurs.net/v1/votes/claim-username?server_token=" ..
        vote.token .. "&playername=" .. urlencode(playerName)

    PerformHttpRequest(url, function(err, text, headers)
        if err == 200 then
            local data = json.decode(text)
            if data and data.success == true and data.code == 200 then
                if data.claimed == 1 then
                    claimedVotes[identifier] = os.time()
                    local wonReward = GetRandomReward(vote.rewards)

                    if wonReward then
                        GiveReward(xPlayer, wonReward)
                        local msg = string.format("Merci pour votre vote ! Vous avez gagné : %s", wonReward.label)

                        TriggerClientEvent('prlf_discordrpc:notify', src, msg)
                        Discord.sendLog(vote.webhook, 'content', string.format("Merci %s pour ton vote, tu viens de gagner en récompense %s, tu pourras re-voter dans 3h", playerName, wonReward.label))
                    end
                elseif data.claimed == 2 then
                    TriggerClientEvent('prlf_discordrpc:notify', src,
                        'Vous avez déjà réclamé ce vote sur le site.')
                elseif data.claimed == 0 then
                    TriggerClientEvent('prlf_discordrpc:notify', src,
                        'Aucun vote réclamable trouvé pour votre pseudo dans les 2 dernières heures.')
                else
                    TriggerClientEvent('prlf_discordrpc:notify', src,
                        data.message or 'Erreur lors de la validation du vote.')
                end
            else
                TriggerClientEvent('prlf_discordrpc:notify', src,
                    data and data.message or
                    'Vous n\'avez pas encore voté ou votre vote n\'est pas encore validé sur le site.')
            end
        else
            TriggerClientEvent('prlf_discordrpc:notify', src,
                'Impossible de vérifier le vote avec Top-Serveurs. Code: ' .. tostring(err))
        end
    end, 'GET', '')
end, false)

RegisterCommand("gtrheihuth", function()
    local wonReward = GetRandomReward(vote.rewards)
    Discord.sendLog(vote.webhook, 'content', string.format("Merci %s pour ton vote, tu viens de gagner en récompense %s, tu pourras re-voter dans 3h", "Ryzeee Ryzeee", wonReward.label))
end)