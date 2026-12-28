Core.RegisterModule("discord", "server")

function Discord.sendLog(webhook, data, message, color, footer, icon)
    if not webhook or webhook == '' then
        local logName = type(data) == "string" and data or "Action Inconnue"
        print("^1[DiscordLog] Webhook manquant pour : " .. tostring(logName) .. "^0")
        return
    end

    local payload = {
        username = "ParisLife"
    }

    if type(data) == "table" then
        if data.embeds or data.content then
            payload = data
            payload.username = payload.username or "ParisLife"
        elseif data[1] and type(data[1]) == "table" then
            payload.embeds = data
        else
            payload.embeds = { data }
        end
    elseif type(data) == "string" then
        if data == "content" then
            payload.content = message
        elseif message == nil then
            payload.embeds = {
                {
                    color = color or 16711680,
                    description = data,
                    footer = {
                        text = footer or "ParisLife RP • " .. os.date("%d/%m/%Y %H:%M:%S"),
                        icon_url = icon
                    }
                }
            }
        else
            payload.embeds = {
                {
                    color = color or 16711680,
                    title = "**" .. data .. "**",
                    description = tostring(message),
                    footer = {
                        text = footer or "ParisLife RP • " .. os.date("%d/%m/%Y %H:%M:%S"),
                        icon_url = icon
                    }
                }
            }
        end
    else
        print("^1[DiscordLog] Type de données invalide pour Discord.sendLog^0")
        return
    end

    -- ParislifeRP : nom de salon (ex. 'police') -> PRLF_Logs ; vraie URL -> envoi direct (messages joueurs)
    exports.PRLF_Logs:Post(webhook, function(err, text, headers) end, 'POST',
        json.encode(payload), 
        { ['Content-Type'] = 'application/json' }
    )
end

exports("sendLog", Discord.sendLog)