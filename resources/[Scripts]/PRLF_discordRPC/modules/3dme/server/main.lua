Core.RegisterModule("3dme", "server")

RegisterServerEvent("parislife.request3dme", function(players, text)
    if not players or type(players) ~= "table" then return end
    if not text or text == "" then return end
    local source = source
    
    if string.match(text, "img src") or string.match(text, "<script") then
        DropPlayer(source, 'Tentative d\'injection de code détectée.')
        return
    end

    Debug:log("Send 3dme Player: "..GetPlayerName(source).." Message: "..text)
    for i = 1, #players do
        TriggerClientEvent("parislife.display3dme", players[i], text, source)
    end
end)
