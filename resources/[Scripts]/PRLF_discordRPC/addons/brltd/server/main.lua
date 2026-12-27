Core.RegisterAddon("brltd", "server")

LTD = LTD or {}
LTD.Webhooks = LTD.Webhooks or {
    registerRobbery = Config.Webhooks.LtdRobbery,
}

local cooldown = {}
local cooldownTime = 7200
local storeCooldowns = {}
local storeCooldownTime = 600
local allShopCoords = {}

-- ParislifeRP : temps restant pour l'onglet « Mes missions » du menu illégal
PRLF_MissionCooldowns = PRLF_MissionCooldowns or {}
PRLF_MissionCooldowns.superette = function(identifier)
    local t = cooldown[identifier]
    if not t then return 0 end
    return math.max(0, cooldownTime - (os.time() - t))
end
local activeRobberies = {}

CreateThread(function()
    Wait(1000)

    if LTD.Locations then
        for _, locations in pairs(LTD.Locations) do
            if type(locations) == "table" then
                for _, location in pairs(locations) do
                    if location and location.x and location.y and location.z then
                        allShopCoords[#allShopCoords + 1] = location
                    end
                end
            end
        end
    end

    Discord.sendLog(
        LTD.Webhooks.registerRobbery,
        'LTD ChargÃ©',
        ('**LTD a Ã©tÃ© chargÃ© avec succÃ¨s** %s coordonnÃ©es de magasins chargÃ©es.'):format(#allShopCoords),
        15158332
    )
end)

local function checkPlayerDistance(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end

    local p = GetEntityCoords(ped)
    local maxDist2 = 5.0 * 5.0

    for i = 1, #allShopCoords do
        local loc = allShopCoords[i]
        local dx, dy, dz = p.x - loc.x, p.y - loc.y, p.z - loc.z
        if (dx * dx + dy * dy + dz * dz) < maxDist2 then
            return true
        end
    end

    return false
end

lib.callback.register('braquage_superette:registerSuccessful', function(src, verifyReward)
    local player = ESX.GetPlayerFromId(src)
    if not player then return false end

    local playerName = player.getName()

    local activeRobbery = activeRobberies[src]
    if not activeRobbery then
        Debug:warn(('LTD: %s (ID: %s) a tentÃ© de rÃ©cupÃ©rer une rÃ©compense sans avoir commencÃ© le braquage.'):format(playerName, tostring(src)))
        return false
    end

    local timeElapsed = os.time() - activeRobbery.startTime
    if timeElapsed < 35 then
        Debug:error(('LTD: %s (ID: %s) a terminÃ© le braquage trop vite (%d sec).'):format(playerName, tostring(src), timeElapsed))
        activeRobberies[src] = nil
        return false
    end

    local storeId = activeRobbery.storeId
    activeRobberies[src] = nil

    cooldown[player.identifier] = os.time()
    if storeId then
        storeCooldowns[storeId] = os.time()
    end

    if verifyReward ~= true then
        Debug:warn(('LTD: %s (ID: %s) a tentÃ© de rÃ©cupÃ©rer une rÃ©compense sans vÃ©rification.'):format(playerName, tostring(src)))
        return false
    end

    if not checkPlayerDistance(src) then
        Debug:error(('LTD: %s (ID: %s) hors portÃ©e â€” tentative de triche.'):format(playerName, tostring(src)))

        Discord.sendLog(
            LTD.Webhooks.registerRobbery,
            'TENTATIVE DE TRICHE',
            ('**Joueur:** %s\n**ID:** %s\n**DÃ©tection:** Hors portÃ©e des superettes'):format(playerName, tostring(src)),
            15158332
        )

        return false
    end

    local rewardQuantity
    if LTD.RegisterRewardRandom then
        rewardQuantity = math.random(LTD.RegisterRewardMinQuantity, LTD.RegisterRewardMaxQuantity)
    else
        rewardQuantity = LTD.RegisterRewardQuantity
    end

    exports.ox_inventory:AddItem(src, LTD.RegisterRewardItem, rewardQuantity)

    Discord.sendLog(
        LTD.Webhooks.registerRobbery,
        'Braquage Superette',
        ('**Joueur:** %s\n**Identifier:** %s\n**Item:** %s x%d \n**Position:** %s '):format(playerName, player.identifier, LTD.RegisterRewardItem, rewardQuantity, GetEntityCoords(GetPlayerPed(src))),
        3066993
    )

    if player.job2 and player.job2.name ~= "unemployed2" then
        exports.resource:AddPoints(
            player.job2.name,
            "heist",
            "braquage_superette",
            "Braquage de superette"
        )
    end

    return true
end)

lib.callback.register('braquage_superette:getPoliceCount', function()
    local count = 0
    if LTD.PoliceJobs then
        for _, jobName in pairs(LTD.PoliceJobs) do
            count = count + #ESX.GetExtendedPlayers("job", jobName)
        end
    end
    return count
end)

RegisterNetEvent('braquage_superette:notifyPolice')
AddEventHandler('braquage_superette:notifyPolice', function()
    local src = source
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)

    if not checkPlayerDistance(src) then
        Debug:error(('LTD: %s a dÃ©clenchÃ© l\'alerte hors zone.'):format(tostring(src)))
        return
    end

    local jobs = LTD.PoliceJobs or { 'police', 'gn' }
    for _, jobName in ipairs(jobs) do
        PRLF_AddDispatch({
            job = jobName,
            priority = "high",
            title = "Braquage Superette",
            description = L('ltd.dispatch'),
            code = "10-90",
            location = {
                label = "Superette",
                coords = coords
            },
            time = 600
        })
    end
end)

ESX.RegisterServerCallback('ryze_ltd:getCooldown', function(source, cb, storeId)
    local player = ESX.GetPlayerFromId(source)
    if not player then
        cb(true)
        return
    end

    local identifier = player.identifier
    local now = os.time()

    if activeRobberies[source] then
        cb(true)
        return
    end

    if storeId then
        for k, v in pairs(activeRobberies) do
            if v.storeId == storeId then
                TriggerClientEvent('prlf_discordrpc:notify', player.source, "~r~Quelqu'un est dÃ©jÃ  en train de braquer cette superette.")
                cb(true)
                return
            end
        end

        if storeCooldowns[storeId] and (now - storeCooldowns[storeId]) < storeCooldownTime then
            local secondsLeft = storeCooldownTime - (now - storeCooldowns[storeId])
            local minutes = math.ceil(secondsLeft / 60)
            TriggerClientEvent('prlf_discordrpc:notify', player.source, L('ltd.store_cooldown', minutes))
            cb(true)
            return
        end
    end

    if cooldown[identifier] and (now - cooldown[identifier]) < cooldownTime then
        local secondsLeft = cooldownTime - (now - cooldown[identifier])

        local hours     = math.floor(secondsLeft / 3600)
        local remainder = secondsLeft % 3600
        local minutes   = math.floor(remainder / 60)
        local seconds   = remainder % 60

        local timeParts = {}
        if hours   > 0 then timeParts[#timeParts + 1] = hours   .. " " .. L('hour')   end
        if minutes > 0 then timeParts[#timeParts + 1] = minutes .. " " .. L('minute')  end
        if seconds > 0 then timeParts[#timeParts + 1] = seconds .. " " .. L('second') end

        TriggerClientEvent('prlf_discordrpc:notify', player.source, L('ltd.player_cooldown', table.concat(timeParts, " ")))
        cb(true)
        return
    end

    activeRobberies[source] = { storeId = storeId, startTime = now }
    cb(false)
end)

RegisterNetEvent('braquage_superette:cancelRobbery')
AddEventHandler('braquage_superette:cancelRobbery', function()
    if activeRobberies[source] then
        activeRobberies[source] = nil
    end
end)

AddEventHandler('playerDropped', function(reason)
    if activeRobberies[source] then
        activeRobberies[source] = nil
    end
end)

