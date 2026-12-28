local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)

Webhooks = {}
Webhooks = {
    vehicle = 'boutique',
    item = 'boutique',
    weapon = 'boutique',
    money = 'boutique',
    coins = 'boutique',
    selling = 'boutique',
    lootbox = 'boutique',
    givepoint = 'boutique',
}

function SendToDiscord(type, name, message, color)
    local discordweb = Webhooks[type]
    if discordweb ~= "" then
        local connect = {
            {
                ["color"] = color or "16769280", 
                ["title"] = "**".. name .."**",
                ["description"] = message,
                ["footer"] = {["text"] = "Ilyas | BoutiqueV4 - " .. os.date("%d/%m/%Y %H:%M:%S")},
            },
        }
        exports.PRLF_Logs:Post(discordweb, function(err, text, headers) end, 'POST', json.encode({username = "BoutiqueV4", embeds = connect}), { ['Content-Type'] = 'application/json' })
    else
        print("------------------------------------------\nLe webhook " .. type .. " n'est pas configuré.\n------------------------------------------")
    end
end
