RegisterNetEvent("revendication:startCountdown", function(revId)
    local countdown = 20
    local playerPed = PlayerPedId()

    IllegalNotify("~y~Vous avez 20 secondes pour vous placer a l'extremité!")

    local function DrawStartCountdown(seconds)
        DrawRect(0.5, 0.135, 0.20, 0.10, 13, 19, 31, 215)
        DrawRect(0.5, 0.0925, 0.20, 0.004, 245, 185, 66, 255)

        SetTextFont(4)
        SetTextProportional(1)
        SetTextScale(0.34, 0.34)
        SetTextColour(150, 158, 172, 255)
        SetTextCentre(true)
        SetTextOutline()
        BeginTextCommandDisplayText("STRING")
        AddTextComponentSubstringPlayerName("DÉBUT DU COMBAT DANS")
        EndTextCommandDisplayText(0.5, 0.108)

        SetTextFont(7)
        SetTextProportional(1)
        SetTextScale(1.0, 1.0)
        SetTextColour(245, 185, 66, 255)
        SetTextCentre(true)
        SetTextOutline()
        BeginTextCommandDisplayText("STRING")
        AddTextComponentSubstringPlayerName(tostring(seconds))
        EndTextCommandDisplayText(0.5, 0.135)
    end

    Citizen.CreateThread(function()
        while countdown > 0 do
            Wait(1000)
            countdown = countdown - 1
            
            if countdown <= 3 and countdown > 0 then
                FreezeEntityPosition(playerPed, true)
                
                Citizen.CreateThread(function() 
                    while countdown > 0 do
                        Wait(0)
                        DisableAllControlActions(0)
                        DisableAllControlActions(1)
                        DisableAllControlActions(2)
                        EnableControlAction(0, 1, true) -- LookLeftRight
                        EnableControlAction(0, 2, true) -- LookUpDown

                        DrawStartCountdown(countdown)
                    end
                end)
            end
        end
        
        -- Réactive les contrôles et défreeze le joueur
        EnableAllControlActions(0)
        EnableAllControlActions(1)
        EnableAllControlActions(2)
        FreezeEntityPosition(playerPed, false)
        IllegalNotify("~g~C'est parti!")
        TriggerEvent("revendication:countdownFinished", revId)
    end)
end)


RegisterNetEvent("revendication:createZone", function(revId, zone, item)
    local center = vector3(zone.x + 0.0, zone.y + 0.0, zone.z + 0.0)
    local endsAt = GetGameTimer() + (zone.duration or 10*60*1000)

    local blip, point = CreateZoneBlip(center, zone.radius or 60.0, item)
    local pinId = exports.bulletin:SendPinned({
        type = 'default',
        title = Lang("ZonePinTitle"),
        subject = Lang("ZonePinSubject", item),
        message = Lang("ZonePinMessage"),
        position = "bottomleft",
        theme = "default",
        flash = true
    })

    ActiveZones[revId] = {
        center = center,
        radius = zone.radius or 60.0,
        endsAt = endsAt,
        item = item,
        blip = blip,
        point = point,
        pinId = pinId
    }

    TriggerEvent("revendication:startCountdown", revId)
end)

-- Suppression/fin de zone (revId, reason)
RegisterNetEvent("revendication:removeZone", function(revId, reason, wipedGroup, winnerGroup)
    local z = ActiveZones[revId]
    if not z then return end

    if z.blip then RemoveBlip(z.blip) end
    if z.point then RemoveBlip(z.point) end
    if z.pinId then exports.bulletin:Unpin(z.pinId) end
    ActiveZones[revId] = nil

--[[     local msg = "Revendication terminée."
    if reason == "timeout" then msg = "Revendication terminée: ~o~temps écoulé."
    elseif reason == "disconnect" then msg = "Revendication terminée: ~o~déconnexion."
    elseif reason == "manual" then msg = "Revendication terminée: ~b~arrêt manuel."
    elseif reason == "fin" then
        msg = ("~y~Fight terminé~s~\n~r~%s~s~ est éliminé.\n~g~%s~s~ remporte la manche."):format(wipedGroup, winnerGroup)
     end

    IllegalNotify(msg) ]]
end)

