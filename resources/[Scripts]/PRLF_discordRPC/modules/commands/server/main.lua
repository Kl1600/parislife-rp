Core.RegisterModule("commands", "server")

local function escapePattern(str)
    return str:gsub("([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
end

local function censorMessage(message)
    if not message or message == "" then return message end
    local result = message
    for _, word in ipairs(Config.bannedWords) do
        local w = escapePattern(word:lower())
        result = result:gsub("(%f[%w])" .. w .. "(%f[%W])", "****")
    end
    return result
end

local function hasBannedWord(original)
    return original ~= censorMessage(original)
end

function sendToDiscord(color, webhook, name, message, footer)
    Discord.sendLog(webhook, name, message, color, footer)
end

local lastCommandTime = {}

RegisterCommand('twt', function(source, args, rawCommand)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if Player(src).state.dead or Player(src).state.isDead then
        PRLF_NotifyPlayer(src, '~r~Message refusé~s~ : tu es mort.', 'Avertissement')
        return
    end

    local msg = rawCommand:sub(5)
    if not msg or msg:gsub("%s+", "") == "" then
        TriggerClientEvent('chatMessage', src, '^1Usage: /twt <message>')
        return
    end

    if hasBannedWord(msg) then
        PRLF_NotifyPlayer(src, '~r~Message refusé~s~ : ton message contient un mot interdit.', 'Avertissement')
        return
    end

    msg = censorMessage(msg)

    local currentTime = os.time()
    local lastTime = lastCommandTime[src] or 0
    if (currentTime - lastTime) < 60 then
        TriggerClientEvent('chatMessage', src, '^1Veuillez attendre 60 secondes avant de poster à nouveau.')
        return
    end
    lastCommandTime[src] = currentTime

    sendToDiscord(16711680,
        Config.Webhooks.Twitter,
        "Command /twt",
        'Nom : ' .. xPlayer.getName() .. '\nId : ' .. src .. '\n\nMessage : ' .. msg,
        "Paris life")

    -- Notif Birdy : logo Birdy, titre « Birdy », sous-titre = nom du joueur
    PRLF_NotifyAdvanced(-1, 'Birdy', '@' .. xPlayer.getName(), msg, 'char_birdy.png', 10000)
end, false)


-- Logos dNotif (dossier dNotif/WebApp/wNotif/dist) pour chaque icône GTA
local NOTIF_LOGOS = {
    CHAR_PROPERTY_BAR_CAFE_ROJO = "Char_property_bar_cafe_rojo.jpg",
    CHAR_HORNYS   = "Char_hornys.png",
    CHAR_BS       = "Char_BS.png",
    CHAR_PN       = "Char_pn.png",
    CHAR_GN       = "Char_gn.png",
    CHAR_BAHAMAS  = "char_bahamas.jpg",
    CHAR_TAXI     = "Char_taxi.jpg",
    CHAR_VIGNERON = "Char_vigneron.png",
}

local jobCommands = {
    { cmd = "pizz", job = "pizza", cmdLen = 6, title = "Pizzeria", subtitle = "~b~Annonce", char = "CHAR_PROPERTY_BAR_CAFE_ROJO" },
    { cmd = "horn", job = "hornys", cmdLen = 6, title = "~r~Hornys ", subtitle = "~b~Annonce", char = "CHAR_HORNYS" },
    { cmd = "burg", job = "burgershot", cmdLen = 6, title = "~b~BurgerShot ", subtitle = "~b~Annonce", char = "CHAR_BS" },
    { cmd = "poli", job = "police", cmdLen = 6, title = "Police", subtitle = "~r~Informations ", char = "CHAR_PN" },
    { cmd = "gn", job = "gn", cmdLen = 4, title = "GENDARMERIE", subtitle = "~r~Informations ", char = "CHAR_GN" },
    { cmd = "bah", job = "bahama", cmdLen = 5, title = "BAHAMAS", subtitle = "~g~Annonce BAHAMAS ", char = "CHAR_BAHAMAS" },
    { cmd = "taxi", job = "taxi", cmdLen = 6, title = "Taxi Parislife", subtitle = "~b~Annonce ", char = "CHAR_TAXI" },
    { cmd = "vign", job = "vigne", cmdLen = 6, title = "VIGNERON", subtitle = "~g~Annonce VIGNERON ", char = "CHAR_VIGNERON" },
}

for _, v in ipairs(jobCommands) do
    RegisterCommand(v.cmd, function(source, args, rawCommand)
        local src = source
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end

        if xPlayer.job.name ~= v.job then
            PRLF_NotifyPlayer(src, '~r~Accès refusé~s~ : tu n\'as pas le métier requis.', 'Avertissement')
            return
        end

        local msg = rawCommand:sub(v.cmdLen)
        if not msg or msg:gsub("%s+", "") == "" then
            TriggerClientEvent('chatMessage', src, '^1Usage: /' .. v.cmd .. ' <message>')
            return
        end

        if hasBannedWord(msg) then
            PRLF_NotifyPlayer(src, '~r~Message refusé~s~ : ton message contient un mot interdit.', 'Avertissement')
            return
        end

        msg = censorMessage(msg)

        PRLF_NotifyAdvanced(-1, v.title, v.subtitle, msg, NOTIF_LOGOS[v.char], 10000)
    end, false)

    TriggerClientEvent("chat:addSuggestion", -1, '/'..v.cmd, v.title, {
      { name = "message", help = "Message du "..v.title.."" },
    })
end
