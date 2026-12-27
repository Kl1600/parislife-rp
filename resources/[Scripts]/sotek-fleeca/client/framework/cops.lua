function CallCops(key)
    local cops = TriggerServerCallback("Fleeca:CheckForPolice")
    if cops then
        TriggerServerEvent("Fleeca:CallCops", key, Fleeca.Main[key].name, Fleeca.Main[key].anim.firstDoor[1])
    end
end

local blips = nil
RegisterNetEvent("Fleeca:CallCops")
AddEventHandler("Fleeca:CallCops", function(name, coords, msg)
    local call = true
    local accept = false
    
    exports.bulletin:SendAdvanced({
        message = '~y~Un Braquage de Banque est en cours près de cette position !\n~s~Appuyez sur ~g~E~s~ pour prendre l\'appel.',
        title = 'POLICE/GN',
        subject = '~b~Infos',
        icon = 'CHAR_PN',
        timeout = 10000
    })

    PlaySoundFrontend(-1, 'OOB_Start', 'GTAO_FM_Events_Soundset', 0)
    --
    local timer = GetGameTimer() + 10000
    while call do
        if GetGameTimer() > timer then
            Modules.Utils.ShowNotification(Fleeca.Language["ignore"])
            call = false
            accept = false
            break
        elseif IsControlJustPressed(0, 38) then
            Modules.Utils.ShowNotification(Fleeca.Language["accept"])
            call = false
            accept = true
            break
        elseif IsControlJustPressed(0, 306) then
            Modules.Utils.ShowNotification(Fleeca.Language["reject"])
            call = false
            accept = false
            break
        end
        Wait(1)
    end
    if accept then
        SetWaypointOff()
        if blips then
            RemoveBlip(blips)
        end
        blips = AddBlipForCoord(coords)
        SetBlipRoute(blips, true)
        Modules.Utils.ShowNotification("Vous avez pris l'appel")
        while accept do
            Wait(1000)
            if #(coords - Modules.Player.GetPos()) < 10.0 then
                RemoveBlip(blips)
                accept = false
                return
            end
        end
    end


end)