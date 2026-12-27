local webhook = Config.Webhooks.Kidnapping
local lastNapping = {}
local queryRoomOccupant = nil

local GlobalCooldown = 0
local GlobalCooldownTime = 7200 -- 2 Heures

-- ParislifeRP : temps restant pour l'onglet « Mes missions » du menu illégal
-- (le plus long entre le cooldown du joueur et celui de tout le serveur)
PRLF_MissionCooldowns = PRLF_MissionCooldowns or {}
PRLF_MissionCooldowns.kidnapping = function(identifier)
    local now = os.time()
    local server = math.max(0, GlobalCooldownTime - (now - GlobalCooldown))
    local player = 0
    if lastNapping[identifier] then
        player = math.max(0, Kidnapping['nextNapping'] - (now - lastNapping[identifier]))
    end
    return math.max(server, player), player
end

ESX.RegisterServerCallback('kidnapping:server:checkQueryRoom', function(source, cb)
    if queryRoomOccupant == nil then
        cb(false)
    else
        cb(true)
    end
end)

ESX.RegisterServerCallback('kidnapping:server:checkPoliceCount', function(source, cb)
    local src = source
    local policeCount = 0

    for k,v in pairs(Kidnapping['dispatchJobs']) do
        local rCountPolice = #ESX.GetExtendedPlayers('job', v)
        policeCount = policeCount + rCountPolice
    end
    
    if policeCount >= Kidnapping['requiredPoliceCount'] then
        cb(true)
    else
        cb(false)
        TriggerClientEvent('prlf_discordrpc:notify', src, L('kidnp.need_police'))
    end
end)


ESX.RegisterServerCallback('kidnapping:server:checkTime', function(source, cb)
    local player = ESX.GetPlayerFromId(source)
    local currentTime = os.time()

    local function formatTime(seconds)
        local h = math.floor(seconds / 3600)
        local m = math.floor((seconds % 3600) / 60)
        local s = seconds % 60
        local parts = {}
        if h > 0 then parts[#parts + 1] = h .. " h" end
        if m > 0 then parts[#parts + 1] = m .. " min" end
        if s > 0 then parts[#parts + 1] = s .. " sec" end
        return table.concat(parts, " ")
    end

    if (currentTime - GlobalCooldown) < GlobalCooldownTime then
        TriggerClientEvent('prlf_discordrpc:notify', player.source, "~r~Le contact se fait discret. Revenez dans : " .. formatTime(GlobalCooldownTime - (currentTime - GlobalCooldown)))
        return cb(false)
    end

    local lastTime = lastNapping[player.identifier]

    if lastTime and (currentTime - lastTime) < Kidnapping['nextNapping'] then
        TriggerClientEvent('prlf_discordrpc:notify', player.source, L('kidnp.wait_nextnapping') .. ' ' .. formatTime(Kidnapping['nextNapping'] - (currentTime - lastTime)))
        return cb(false)
    end

    lastNapping[player.identifier] = currentTime
    GlobalCooldown = currentTime

    if not lastTime then
        Discord.sendLog(webhook, "Kidnapping - Start", "License: " .. player.identifier .. "\nNom RP: " .. player.getName())
    end

    cb(true)
end)

RegisterServerEvent('kidnapping:server:syncQueryRoom')
AddEventHandler('kidnapping:server:syncQueryRoom', function()
    local src = source
    if queryRoomOccupant == nil then
        queryRoomOccupant = src
    elseif queryRoomOccupant == src then
        queryRoomOccupant = nil
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    if queryRoomOccupant == src then
        queryRoomOccupant = nil
        print("[Kidnapping] Salle libÃ©rÃ©e automatiquement suite Ã  la dÃ©connexion du joueur " .. src)
    end
end)


RegisterNetEvent('kidnapping:server:policeAlert')
AddEventHandler('kidnapping:server:policeAlert', function()
    local src = source
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local xPlayer = ESX.GetPlayerFromId(src)

    if lastNapping[xPlayer.identifier] then
      for _, jobName in ipairs({"police", "gn"}) do
          PRLF_AddDispatch({
              job = jobName,
              priority = "high",
              title = "Kidnapping",
              description = "Une tentative de kidnapping est actuellement en cours !",
              code = "10-31",
              location = {
                  label = "Kidnapping en cours",
                  coords = coords
              },
              time = 600
          })
      end
    else
      Debug:log("Erreur une personne essaye de bypass l'alerte police.")
    end
end)

RegisterServerEvent('kidnapping:server:giveVideoRecord')
AddEventHandler('kidnapping:server:giveVideoRecord', function()
    local src = source
    local player = ESX.GetPlayerFromId(src)
    local coords = GetEntityCoords(GetPlayerPed(src))

    if coords then
        local distance = #(coords - Kidnapping['query'].scenePos)
        if distance > 10.0 then
            DropPlayer(src, "Tentative d'exploit")
            return
        end
    end

    if lastNapping[player.identifier] then
        if player then
            player.addInventoryItem(Kidnapping['videoRecordItem'], 1)
        end
    else
        -- TODO: Ban player
        Debug.log("Ban player trigger detected")
    end
end)


RegisterServerEvent('kidnapping:server:finish')
AddEventHandler('kidnapping:server:finish', function()
    local src = source
    local player = ESX.GetPlayerFromId(src)
    local coords = GetEntityCoords(GetPlayerPed(src))

    if coords then
        local distance = #(coords - Kidnapping['start']['ped']['pos'])
        if distance > 10.0 then
            DropPlayer(src, 'You are too far from the end mission !')
            return
        end
    end

    if player then
        local count = player.getInventoryItem(Kidnapping['videoRecordItem']).count
        if count > 0 then 
            player.removeInventoryItem(Kidnapping['videoRecordItem'], count)
            player.addInventoryItem("black_money", count * Kidnapping['rewardCash'])
        end

        Discord.sendLog(webhook, "Kidnapping - Finit", ("**Joueur:** %s\n**Identifier:** %s\n**Action:** A finit un kidnapping."):format(player.getName(), player.identifier), 16711680)

        local random = math.random(1, #Kidnapping['randomRewardItems'])
        local item = Kidnapping['randomRewardItems'][random]
        player.addInventoryItem(item, 1)
    end
end)
