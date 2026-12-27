function plyMarker(player)
    local ped = GetPlayerPed(player)
    local pos = GetEntityCoords(ped)
	if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), pos, true) < 2.5 then
        DrawMarker(2, pos.x, pos.y, pos.z+1, nil, nil, nil, nil, nil, nil, 0.2, 0.2, 0.2, 0, 255, 0, 255)
	end
end


function KeyboardInput(inputText, maxLength)
    AddTextEntry('FMMC_KEY_TIP12', "")
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP12", "", inputText, "", "", "", maxLength)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Citizen.Wait(0)
    end
    if UpdateOnscreenKeyboard() ~= 2 then
        result = GetOnscreenKeyboardResult()
        Citizen.Wait(500)
        return result
    else
        Citizen.Wait(500)
        return nil
    end
end
