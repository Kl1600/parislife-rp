local PLAYTIME_MIN_HOURS = 1          
local PLAYTIME_MIN_MINUTES = PLAYTIME_MIN_HOURS * 60

local activeStreamers = {}
local newPlayers = {}

local function getPlayerPlaytime(src)
    local ok, pt = pcall(function()
        return exports["WaveShield"]:getPlayTime(src)
    end)
    if ok and pt then
        return pt
    end
    return nil
end

local function broadcastToStreamers(eventName, ...)
    for streamerSrc, _ in pairs(activeStreamers) do
        TriggerClientEvent(eventName, streamerSrc, ...)
    end
end

local function updateNewPlayersList()
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        
        if staffOnline and staffOnline[src] then
            if newPlayers[src] then
                newPlayers[src] = nil
                broadcastToStreamers("wolfadmin:streamhack:update", src, false)
            end
        else
            local pt  = getPlayerPlaytime(src)

            if pt == nil or pt < PLAYTIME_MIN_MINUTES then
                if not newPlayers[src] then
                    newPlayers[src] = true
                    broadcastToStreamers("wolfadmin:streamhack:update", src, true)
                end
            else
                if newPlayers[src] then
                    newPlayers[src] = nil
                    broadcastToStreamers("wolfadmin:streamhack:update", src, false)
                end
            end
        end
    end
end

CreateThread(function()
    while true do
        Wait(10000)
        if next(activeStreamers) ~= nil then
            updateNewPlayersList()
        end
    end
end)

AddEventHandler("playerDropped", function()
    local src = source
    if activeStreamers[src] then
        activeStreamers[src] = nil
    end
    if newPlayers[src] then
        newPlayers[src] = nil
        broadcastToStreamers("wolfadmin:streamhack:update", src, false)
    end
end)

AddEventHandler("esx:playerLoaded", function(source)
    local src = tonumber(source)
    if not src then return end
    
    if next(activeStreamers) ~= nil then
        if staffOnline and staffOnline[src] then return end

        local pt = getPlayerPlaytime(src)
        if pt == nil or pt < PLAYTIME_MIN_MINUTES then
            newPlayers[src] = true
            broadcastToStreamers("wolfadmin:streamhack:update", src, true)
        end
    end
end)

RegisterCommand("streamhack", function(source, args, rawCommand)
    local src = source

    if src == 0 then
        print("[StreamHack] Cette commande doit être utilisée en jeu par un staff.")
        return
    end

    if not (staffOnline and staffOnline[src]) then
        TriggerClientEvent('WolfAdmin:notify', src,
            "~r~Vous n'avez pas la permission d'utiliser cette commande.")
        return
    end

    local staffName = GetPlayerName(src)

    if activeStreamers[src] then
        activeStreamers[src] = nil
        TriggerClientEvent("wolfadmin:streamhack:toggle", src, false)

        local msg = string.format(
            "**🔊 StreamHack DÉSACTIVÉ** par **%s** (%d) — Mode streamer désactivé.",
            staffName, src
        )

        TriggerClientEvent("WolfShield:showAdvancedNotification", src,
            Lang and Lang["title_adv_notif"] or "Paris Life",
            "StreamHack",
            "~g~Mode StreamHack désactivé. Vous entendez de nouveau tout le monde.",
            "CHAR_PARISLIFE", 1)

        if WolfAdmin and WolfAdmin.Webhook and WolfAdmin.Webhook["stream"] then
            WolfAdmin.logs(WolfAdmin.Webhook["stream"], msg)
        elseif WolfAdmin and WolfAdmin.Webhook and WolfAdmin.Webhook["kick"] then
            WolfAdmin.logs(WolfAdmin.Webhook["kick"], msg)
        end

    else
        activeStreamers[src] = true
        
        -- Met à jour la liste avant de l'envoyer au client
        updateNewPlayersList()
        
        TriggerClientEvent("wolfadmin:streamhack:toggle", src, true, newPlayers)

        local msg = string.format(
            "**🔇 StreamHack ACTIVÉ** par **%s** (%d) — Mode streamer activé.",
            staffName, src
        )

        TriggerClientEvent("WolfShield:showAdvancedNotification", src,
            Lang and Lang["title_adv_notif"] or "Paris Life",
            "StreamHack",
            string.format("~r~Mode StreamHack activé. Vous n'entendez plus les joueurs de < %dh de jeu.", PLAYTIME_MIN_HOURS),
            "CHAR_PARISLIFE", 1)

        if WolfAdmin and WolfAdmin.Webhook and WolfAdmin.Webhook["stream"] then
            WolfAdmin.logs(WolfAdmin.Webhook["stream"], msg)
        elseif WolfAdmin and WolfAdmin.Webhook and WolfAdmin.Webhook["kick"] then
            WolfAdmin.logs(WolfAdmin.Webhook["kick"], msg)
        end
    end
end, false)
