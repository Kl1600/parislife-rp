ESX = exports['es_extended']:getSharedObject()
function GetClosestPlayer()
    local distance = 5.0
    local players = {}
    local localPed = PlayerPedId()
    local localCoords = GetEntityCoords(localPed)
    local selectedIndex = 1

    for _, player in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(player)
        if targetPed ~= localPed then
            local targetCoords = GetEntityCoords(targetPed)
            local dist = #(localCoords - targetCoords)
            if dist <= distance then
                players[#players + 1] = { id = player, ped = targetPed, coords = targetCoords, distance = dist }
            end
        end
    end

    if #players == 0 then
        IllegalNotify("~r~Aucun joueur à proximité")
        return nil
    end

    table.sort(players, function(a, b) return a.distance < b.distance end)

    ESX.ShowHelpNotification(
        "~r~Attaque de zone:~s~\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour changer de joueur\n~INPUT_FRONTEND_ACCEPT~ pour sélectionner\n~INPUT_FRONTEND_RRIGHT~ pour annuler")
    local selected = false
    local result = nil

    while not selected do
        Wait(0)
        local targetPlayer = players[selectedIndex]
        targetPlayer.coords = GetEntityCoords(targetPlayer.ped)
        DrawMarker(2, targetPlayer.coords.x, targetPlayer.coords.y, targetPlayer.coords.z + 1.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 255, 0, 170, false, false, 2, true, nil, nil, false)

        if IsControlJustPressed(0, 174) then
            selectedIndex = (selectedIndex - 2 + #players) % #players + 1
            PlaySound(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
        elseif IsControlJustPressed(0, 175) then
            selectedIndex = (selectedIndex % #players) + 1
            PlaySound(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
        elseif IsControlJustPressed(0, 191) then
            result = GetPlayerServerId(targetPlayer.id)
            selected = true
            PlaySound(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
        elseif IsControlJustPressed(0, 194) then
            selected = true
            result = false
            PlaySound(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
        end
    end

    return result
end
