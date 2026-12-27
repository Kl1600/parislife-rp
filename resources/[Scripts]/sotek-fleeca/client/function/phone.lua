local apparition = 0.5
Fleeca.Hacking = 0
local init = "initWeakSignal"

function Modules.UI.DisplayIfruit()
    CreateThread(function()
        local w, h = Modules.UI.ConvertToPixel(325, 459)

        Modules.UI.DrawSpriteNew("fleeca", "ifruit", 0.76770836114883, 0.57592588663101 + apparition, w, h, 0, 255, 255,
            255, 255,
            {
                devmod = false,
                NoHover = true,
                NoSelect = true,
            }, function()
            end)

        local scaleform = RequestScaleformMovie("APP_SECUROSERV_HACKING")
        while not HasScaleformMovieLoaded(scaleform) do
            Wait(0)
        end


        if init == "initHacking" then
            PushScaleformMovieFunction(scaleform, "initHacking")
            PushScaleformMovieFunctionParameterInt(Fleeca.Hacking)
            PopScaleformMovieFunctionVoid()
        else
            PushScaleformMovieFunction(scaleform, init)
            PopScaleformMovieFunctionVoid()
        end


        w, h = Modules.UI.ConvertToPixel(246, 348)
        DrawScaleformMovie(scaleform, 0.76770836114883 + 0.0859375, 0.80555552244186 + apparition, w, h, 255, 255, 255,
            255, false)



        w, h = Modules.UI.ConvertToPixel(249, 24)

        Modules.UI.DrawSpriteNew("fleeca", "timebar", 0.78697919845581, 0.64166665077209 + apparition, w, h, 0, 255, 255
            , 255, 255,
            {
                devmod = false,
                NoHover = true,
                NoSelect = true,
            }, function()
            end)

        if apparition > 0.0 then
            apparition = apparition - 0.003
        else
            apparition = 0
        end
    end)
end

function StartElectricalHack(key)
    if not Fleeca.Main[key].electrical.started and not Fleeca.Main[key].electrical.done then
        Fleeca.Main[key].electrical.started = true
        TriggerServerEvent("Fleeca:SyncElectrical", key, true)

        apparition = 0.5
        Fleeca.Hacking = 0
        Modules.UI.SetPageActive("ui_ifruit")
        StartHacking(key)
    end
end

function StartHacking(key)
    SetCurrentPedWeapon(Modules.Player.GetPed(), GetHashKey('WEAPON_UNARMED'), true)
    Modules.Utils.LoadAnimDict("anim@heists@humane_labs@emp@hack_door")
    local prop = CreateObject(GetHashKey(Fleeca.Props.phone), Modules.Player.GetPos(), true, false, false)
    if prop then
        TaskPlayAnim(Modules.Player.GetPed(), "anim@heists@humane_labs@emp@hack_door", "hack_intro", 8.0, -8.0, -1, 0, 0
        , 0, 0, 0)
        Wait(100)
        AttachEntityToEntity(prop, Modules.Player.GetPed(), GetPedBoneIndex(Modules.Player.GetPed(), 28422), 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0,
            false, false, false, false, 2, true)
        Wait(GetAnimDuration("anim@heists@humane_labs@emp@hack_door", "hack_intro") * 1000)
        TaskPlayAnim(Modules.Player.GetPed(), "anim@heists@humane_labs@emp@hack_door", "hack_loop", 8.0, -8.0, -1, 1, 0
        , 0, 0, 0)
    end
    Wait(2000)

    CreateThread(function()
        while Fleeca.Main[key].electrical.started do
            Modules.Utils.ShowHelpNotification(Fleeca.Language["stopElectrical"])
            if IsControlJustPressed(0, 73) then
                TriggerServerEvent("Fleeca:FailElectrical", key)
                Modules.UI.SetPageInactive("ui_ifruit")
                Modules.Utils.ShowNotification(Fleeca.Language["electricalFail"])
                DeleteEntity(prop)
                Fleeca.Main[key].electrical.started = false
                TriggerServerEvent("Fleeca:FinishElectricalSucces", key)
                ClearPedTasks(Modules.Player.GetPed())

                ---TODO:alerte flics
                Fleeca.Hacking = 0
                init = "initWeakSignal"
            end

            Wait(1)
        end
    end)
    CreateThread(function()
        while Fleeca.Main[key].electrical.started do
            if #(Modules.Player.GetPos() - Fleeca.Main[key].electrical.pos) <= 5.0 then
                init = "initHacking"
                Fleeca.Hacking = Fleeca.Hacking + 1
                if Fleeca.Hacking >= 100 then
                    Fleeca.Main[key].electrical.done = true
                    Fleeca.Main[key].electrical.started = false
                    TriggerServerEvent("Fleeca:FinishElectricalSucces", key)
                    init = "initComplete"
                    Wait(3000)
                    Modules.UI.SetPageInactive("ui_ifruit")
                    Modules.Utils.ShowNotification(Fleeca.Language["electricalComplete"])

                    DeleteEntity(prop)
                    ClearPedTasks(Modules.Player.GetPed())
                    StopSound(GetSoundId())
                    if Fleeca.WhenCallPolice == "electrical" then
                        CallCops(key)
                    end
                    return
                end
            else
                init = "initNoSignal"
            end


            Wait(300)
        end
    end)
end
