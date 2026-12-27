local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)

Webhooks = {}
Webhooks = {
    vehicle = "https://discord.com/api/webhooks/1579136701023133758/GsqMlrziYxE--XfVjlmlIMc-d-DPjxd3Y_OADAvXlpCk2ly_PxkDJn7_czOgDxXhibGD",
    item = "https://discord.com/api/webhooks/1579136824213897338/WnPI0gV__EAP5tjQt8zZDwIp_U-BLjCO7LmnEHEq0Ttj8HT898UfU775Ug00dszUh3Ym",
    weapon = "https://discord.com/api/webhooks/1579136908716413060/vahh8cuudxuDznceTCsyokgxI_l50lWSneZ73bSVru_Ht7HZeh30CxiufTvCuJ7_sS3S",
    money = "https://discord.com/api/webhooks/1579136984855613633/HJESOs5zS-6aT2vTKP8cZh-RpPcOTywvBKvNrYoMuqufMRrD0BDcxt2P4p83oGbrEvYk",
    coins = "https://discord.com/api/webhooks/1579137073581920266/vfe6l9FWb3ogG1wGn7jl0lVUqWkJvAGnqEu3evCCcRiSzprTE0gXmgR5hpEvGYb6QKwe",
    selling = "https://discord.com/api/webhooks/1579137134932262942/0WaygsqtkaVkDjIijTHnZgvuw4tbbfoPnkq92a7M_Ha6O4GZSI2CaPakWrRCPPt7RZ9M",
    lootbox = "https://discord.com/api/webhooks/1579136383786815603/Fvh_4FllrLlntltr3iMEVcfoi_QDVZtAc_C7FXq6-KAMHiNvhCTU18lkGueq-HYA99Ws",
    givepoint = "https://discord.com/api/webhooks/1244798355910164530/6nqm18yAvGugcQ3SZ0vb_PNis6yVC7fPNLk1bqAdaqxXnOu4aN-0Q-UsHnZp8EYG7ut6",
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
        PerformHttpRequest(discordweb, function(err, text, headers) end, 'POST', json.encode({username = "BoutiqueV4", embeds = connect}), { ['Content-Type'] = 'application/json' })
    else
        print("------------------------------------------\nLe webhook " .. type .. " n'est pas configuré.\n------------------------------------------")
    end
end
