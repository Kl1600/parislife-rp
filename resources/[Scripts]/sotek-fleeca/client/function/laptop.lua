----TODO: MAKE EVENT MONEY GIVE WHEN ITS TIME TO RECOVER MONEY
--TODO: GET HAS ITEM TO HACK ( laptop )
local program = 0
local scaleform = nil
local lives = 5
local ClickReturn
local SorF = false
local Hacking = false
local UsingComputer = false
local scoreIp = 0
local lastHeading = 0
local RouletteWords = {
    "AKYPUWXL",
    "UWPJOIMA",
    "WQPWSCHJ",
    "UGUENOBF",
}


function StartHack(key)
    scaleform = Initialize("HACKING_PC", key)
    UsingComputer = true
end

function Initialize(scaleform, key)
    local scaleform = RequestScaleformMovieInteractive(scaleform)
    while not HasScaleformMovieLoaded(scaleform) do
        Wait(0)
    end
    local CAT = 'hack'
    local CurrentSlot = 0
    while HasAdditionalTextLoaded(CurrentSlot) and not HasThisAdditionalTextLoaded(CAT, CurrentSlot) do
        Wait(0)
        CurrentSlot = CurrentSlot + 1
    end
    if not HasThisAdditionalTextLoaded(CAT, CurrentSlot) then
        ClearAdditionalText(CurrentSlot, true)
        RequestAdditionalText(CAT, CurrentSlot)
        while not HasThisAdditionalTextLoaded(CAT, CurrentSlot) do
            Wait(0)
        end
    end

    PushScaleformMovieFunction(scaleform, "SET_LABELS")
    ScaleformLabel("H_ICON_1")
    ScaleformLabel("H_ICON_2")
    ScaleformLabel("H_ICON_3")
    ScaleformLabel("H_ICON_4")
    ScaleformLabel("H_ICON_5")
    ScaleformLabel("H_ICON_6")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_BACKGROUND")
    PushScaleformMovieFunctionParameterInt(4)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "ADD_PROGRAM")
    PushScaleformMovieFunctionParameterFloat(1.0)
    PushScaleformMovieFunctionParameterFloat(4.0)
    PushScaleformMovieFunctionParameterString("My Computer")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "ADD_PROGRAM")
    PushScaleformMovieFunctionParameterFloat(6.0)
    PushScaleformMovieFunctionParameterFloat(6.0)
    PushScaleformMovieFunctionParameterString("Power Off")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_LIVES")
    PushScaleformMovieFunctionParameterInt(lives)
    PushScaleformMovieFunctionParameterInt(5)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(30)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(1)
    PushScaleformMovieFunctionParameterInt(50)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(2)
    PushScaleformMovieFunctionParameterInt(60)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(3)
    PushScaleformMovieFunctionParameterInt(70)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(4)
    PushScaleformMovieFunctionParameterInt(80)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(5)
    PushScaleformMovieFunctionParameterInt(90)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(6)
    PushScaleformMovieFunctionParameterInt(100)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_COLUMN_SPEED")
    PushScaleformMovieFunctionParameterInt(7)
    PushScaleformMovieFunctionParameterInt(255)
    PopScaleformMovieFunctionVoid()
    local timer = GetGameTimer() + 120000
    local newTime
    local minutes
    local milliseconde
    local secondes
    CreateThread(function()
        while UsingComputer do
            Wait(1)
            if GetGameTimer() <= timer then
                newTime = timer - GetGameTimer()
                minutes = math.floor(newTime / (1000 * 60) % 60)
                secondes = (newTime / 1000) % 60
                milliseconde = newTime % 1000
            elseif GetGameTimer() > timer then
                minutes = 0
                secondes = 00
                milliseconde = 000
                PlaySoundFrontend(-1, "HACKING_FAILURE", "", false)
                PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                PopScaleformMovieFunctionVoid()
                SetScaleformMovieAsNoLongerNeeded(scaleform)
                DisableControlAction(0, 24, false)
                DisableControlAction(0, 25, false)
                FreezeEntityPosition(PlayerPedId(), false)
                Hacking = false
                SorF = false
                InHack = false
                program = 0
                scaleform = nil
                lives = 5
                SorF = false
                Hacking = false
                Fleeca.Main[key].ipFinished = false
                TriggerServerEvent("Fleeca:IpHacking", key, false)

                UsingComputer = false
                scoreIp = 0
            end

            PushScaleformMovieFunction(scaleform, "SET_COUNTDOWN")
            PushScaleformMovieFunctionParameterInt(minutes)
            PushScaleformMovieFunctionParameterInt(math.floor(secondes))
            PushScaleformMovieFunctionParameterInt(milliseconde)
            PopScaleformMovieFunctionVoid()

        end
    end)
    CreateThread(function()
        while UsingComputer do
            Wait(1)
            if UsingComputer then

                DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
                PushScaleformMovieFunction(scaleform, "SET_CURSOR")
                PushScaleformMovieFunctionParameterFloat(GetControlNormal(0, 239))
                PushScaleformMovieFunctionParameterFloat(GetControlNormal(0, 240))
                PopScaleformMovieFunctionVoid()


                if IsDisabledControlJustPressed(0, 24) and not SorF then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT_SELECT")
                    ClickReturn = PopScaleformMovieFunction()
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 176) and Hacking then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT_SELECT")
                    ClickReturn = PopScaleformMovieFunction()
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 25) and not Hacking and not SorF then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT_BACK")
                    PopScaleformMovieFunctionVoid()
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 172) and Hacking then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT")
                    PushScaleformMovieFunctionParameterInt(8)
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 173) and Hacking then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT")
                    PushScaleformMovieFunctionParameterInt(9)
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 174) and Hacking then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT")
                    PushScaleformMovieFunctionParameterInt(10)
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                elseif IsDisabledControlJustPressed(0, 175) and Hacking then
                    PushScaleformMovieFunction(scaleform, "SET_INPUT_EVENT")
                    PushScaleformMovieFunctionParameterInt(11)
                    PlaySoundFrontend(-1, "HACKING_CLICK", "", true)
                end
            end
        end
    end)
    CreateThread(function()
        while UsingComputer do
            Wait(1)
            if HasScaleformMovieLoaded(scaleform) and UsingComputer then
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 25, true)
                if GetScaleformMovieFunctionReturnBool(ClickReturn) then
                    program = GetScaleformMovieFunctionReturnInt(ClickReturn)
                    if program == 82 and not Hacking and not Fleeca.Main[key].ipFinished then
                        lives = 5
                        PushScaleformMovieFunction(scaleform, "SET_LIVES")
                        PushScaleformMovieFunctionParameterInt(lives)
                        PushScaleformMovieFunctionParameterInt(5)
                        PopScaleformMovieFunctionVoid()
                        PushScaleformMovieFunction(scaleform, "OPEN_APP")
                        PushScaleformMovieFunctionParameterFloat(0.0)
                        PopScaleformMovieFunctionVoid()
                        Hacking = true
                    elseif program == 83 and not Hacking and Fleeca.Main[key].ipFinished then
                        lives = 5
                        PushScaleformMovieFunction(scaleform, "SET_LIVES")
                        PushScaleformMovieFunctionParameterInt(lives)
                        PushScaleformMovieFunctionParameterInt(5)
                        PopScaleformMovieFunctionVoid()
                        PushScaleformMovieFunction(scaleform, "OPEN_APP")
                        PushScaleformMovieFunctionParameterFloat(1.0)
                        PopScaleformMovieFunctionVoid()
                        PushScaleformMovieFunction(scaleform, "SET_ROULETTE_WORD")
                        PushScaleformMovieFunctionParameterString(RouletteWords[math.random(#RouletteWords)])
                        PopScaleformMovieFunctionVoid()
                        Hacking = true
                    elseif Hacking and program == 87 then
                        lives = lives - 1
                        PushScaleformMovieFunction(scaleform, "SET_LIVES")
                        PushScaleformMovieFunctionParameterInt(lives)
                        PushScaleformMovieFunctionParameterInt(5)
                        PopScaleformMovieFunctionVoid()
                        PlaySoundFrontend(-1, "HACKING_CLICK_BAD", "", false)

                    elseif Hacking and program == 84 then
                        PlaySoundFrontend(-1, "HACKING_SUCCESS", "", true)
                        scoreIp = scoreIp + 1

                        Hacking = true
                        if scoreIp >= 3 then
                            PushScaleformMovieFunction(scaleform, "SET_IP_OUTCOME")
                            PushScaleformMovieFunctionParameterBool(true)
                            PushScaleformMovieFunctionParameterString("HACKCONNECT.EXE SUCCESSFUL!")
                            PopScaleformMovieFunctionVoid()
                            Hacking = false
                            Fleeca.Main[key].ipFinished = true
                            TriggerServerEvent("Fleeca:IpHacking", key, true)
                            Wait(2800) --We wait 2.8 to let the bruteforce message sink in before we continue
                            PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
                            PushScaleformMovieFunctionParameterBool(true)
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
                            PushScaleformMovieFunctionParameterInt(35)
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
                            PushScaleformMovieFunctionParameterInt(35)
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
                            PushScaleformMovieFunctionParameterString("Writing data to buffer..")
                            PushScaleformMovieFunctionParameterFloat(2.0)
                            PopScaleformMovieFunctionVoid()
                            Wait(1500)

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
                            PushScaleformMovieFunctionParameterString("Executing malicious code..")
                            PushScaleformMovieFunctionParameterFloat(2.0)
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
                            PushScaleformMovieFunctionParameterInt(15)
                            PopScaleformMovieFunctionVoid()

                            PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
                            PushScaleformMovieFunctionParameterInt(75)
                            PopScaleformMovieFunctionVoid()

                            Wait(1500)
                            PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
                            PushScaleformMovieFunctionParameterBool(false)
                            PopScaleformMovieFunctionVoid()

--[[                             PushScaleformMovieFunction(scaleform, "OPEN_ERROR_POPUP")
                            PushScaleformMovieFunctionParameterBool(true)
                            PushScaleformMovieFunctionParameterString("MEMORY LEAK DETECTED, DEVICE SHUTTING DOWN")
                            PopScaleformMovieFunctionVoid() ]]

                            Wait(3500)
                            SetScaleformMovieAsNoLongerNeeded(scaleform) --EXIT SCALEFORM
                            PopScaleformMovieFunctionVoid()
                            FreezeEntityPosition(PlayerPedId(), false) --unfreeze our character
                            UsingComputer = false
                        else
                            PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                            PopScaleformMovieFunctionVoid()
                            PushScaleformMovieFunction(scaleform, "OPEN_APP")
                            PushScaleformMovieFunctionParameterFloat(0.0)
                            PopScaleformMovieFunctionVoid()
                        end

                    elseif Hacking and program == 85 then
                        PlaySoundFrontend(-1, "HACKING_FAILURE", "", false)
                        lives = lives - 1
                        PushScaleformMovieFunction(scaleform, "SET_LIVES")
                        PushScaleformMovieFunctionParameterInt(lives)
                        PushScaleformMovieFunctionParameterInt(5)
                        if lives <= 0 then
                            PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                            PopScaleformMovieFunctionVoid()
                            SetScaleformMovieAsNoLongerNeeded(scaleform)
                            DisableControlAction(0, 24, false)
                            DisableControlAction(0, 25, false)
                            FreezeEntityPosition(PlayerPedId(), false)
                            Hacking = false
                            SorF = false
                            InHack = false
                            UsingComputer = false
                        else
                            PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                            PopScaleformMovieFunctionVoid()
                            PushScaleformMovieFunction(scaleform, "OPEN_APP")
                            PushScaleformMovieFunctionParameterFloat(0.0)
                            PopScaleformMovieFunctionVoid()
                        end

                    elseif Hacking and program == 86 then
                        SorF = true
                        PlaySoundFrontend(-1, "HACKING_SUCCESS", "", true)
                        PushScaleformMovieFunction(scaleform, "SET_ROULETTE_OUTCOME")
                        PushScaleformMovieFunctionParameterBool(true)
                        ScaleformLabel("WINBRUTE")
                        PopScaleformMovieFunctionVoid()
                        Wait(0)
                        PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                        PopScaleformMovieFunctionVoid()
                        PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
                        PushScaleformMovieFunctionParameterBool(true)
                        PopScaleformMovieFunctionVoid()

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
                        PushScaleformMovieFunctionParameterInt(35)
                        PopScaleformMovieFunctionVoid()

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
                        PushScaleformMovieFunctionParameterInt(35)
                        PopScaleformMovieFunctionVoid()

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
                        PushScaleformMovieFunctionParameterString("Writing data to buffer..")
                        PushScaleformMovieFunctionParameterFloat(2.0)
                        PopScaleformMovieFunctionVoid()
                        Wait(1500)

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
                        PushScaleformMovieFunctionParameterString("Executing malicious code..")
                        PushScaleformMovieFunctionParameterFloat(2.0)
                        PopScaleformMovieFunctionVoid()

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
                        PushScaleformMovieFunctionParameterInt(15)
                        PopScaleformMovieFunctionVoid()

                        PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
                        PushScaleformMovieFunctionParameterInt(75)
                        PopScaleformMovieFunctionVoid()

                        Wait(1500)
                        PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
                        PushScaleformMovieFunctionParameterBool(false)
                        PopScaleformMovieFunctionVoid()

      --[[                   PushScaleformMovieFunction(scaleform, "OPEN_ERROR_POPUP")
                        PushScaleformMovieFunctionParameterBool(true)
                        PushScaleformMovieFunctionParameterString("MEMORY LEAK DETECTED, DEVICE SHUTTING DOWN")
                        PopScaleformMovieFunctionVoid() ]]

                        Wait(3500)
                        SetScaleformMovieAsNoLongerNeeded(scaleform) --EXIT SCALEFORM
                        PopScaleformMovieFunctionVoid()
                        FreezeEntityPosition(PlayerPedId(), false) --unfreeze our character
                        UsingComputer = false
                        Hacking = false
                        SorF = false
                        SetScaleformMovieAsNoLongerNeeded(scaleform)
                        DisableControlAction(0, 24, false)
                        DisableControlAction(0, 25, false)
                        FreezeEntityPosition(PlayerPedId(), false)
                        InHack = false
                        Fleeca.Main[key].HackSuccess = true
                        TriggerServerEvent("Fleeca:HackSuccess", key, true)
                        UsingComputer = false
                    elseif program == 6 then
                        UsingComputer = false
                        SetScaleformMovieAsNoLongerNeeded(scaleform)
                        DisableControlAction(0, 24, false)
                        DisableControlAction(0, 25, false)
                        FreezeEntityPosition(PlayerPedId(), false)
                        InHack = false
                    end
                    if Hacking then
                        PushScaleformMovieFunction(scaleform, "SHOW_LIVES")
                        PushScaleformMovieFunctionParameterBool(true)
                        PopScaleformMovieFunctionVoid()
                        if lives <= 0 then
                            SorF = true
                            PlaySoundFrontend(-1, "HACKING_FAILURE", "", true)
                            PushScaleformMovieFunction(scaleform, "SET_ROULETTE_OUTCOME")
                            PushScaleformMovieFunctionParameterBool(false)
                            ScaleformLabel("LOSEBRUTE")
                            PopScaleformMovieFunctionVoid()
                            Wait(1000)
                            PushScaleformMovieFunction(scaleform, "CLOSE_APP")
                            PopScaleformMovieFunctionVoid()
                            Hacking = false
                            SorF = false
                            InHack = false
                            UsingComputer = false
                        end
                    end
                end
            else
                Wait(250)
            end
        end
    end)
    while UsingComputer do
        Wait(1)
    end
end

function LoadingFinishPc()
    PushScaleformMovieFunction(scaleform, "CLOSE_APP")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
    PushScaleformMovieFunctionParameterBool(true)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
    PushScaleformMovieFunctionParameterInt(35)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
    PushScaleformMovieFunctionParameterInt(35)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
    PushScaleformMovieFunctionParameterString("Writing data to buffer..")
    PushScaleformMovieFunctionParameterFloat(2.0)
    PopScaleformMovieFunctionVoid()
    Wait(1500)

    PushScaleformMovieFunction(scaleform, "SET_LOADING_MESSAGE")
    PushScaleformMovieFunctionParameterString("Executing malicious code..")
    PushScaleformMovieFunctionParameterFloat(2.0)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_LOADING_TIME")
    PushScaleformMovieFunctionParameterInt(15)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_LOADING_PROGRESS")
    PushScaleformMovieFunctionParameterInt(75)
    PopScaleformMovieFunctionVoid()

    Wait(1500)
    PushScaleformMovieFunction(scaleform, "OPEN_LOADING_PROGRESS")
    PushScaleformMovieFunctionParameterBool(false)
    PopScaleformMovieFunctionVoid()

--[[     PushScaleformMovieFunction(scaleform, "OPEN_ERROR_POPUP")
    PushScaleformMovieFunctionParameterBool(true)
    PushScaleformMovieFunctionParameterString("MEMORY LEAK DETECTED, DEVICE SHUTTING DOWN")
    PopScaleformMovieFunctionVoid() ]]

    Wait(3500)
    SetScaleformMovieAsNoLongerNeeded(scaleform) --EXIT SCALEFORM
    PopScaleformMovieFunctionVoid()
    FreezeEntityPosition(PlayerPedId(), false)
end

function ScaleformLabel(label)
    BeginTextCommandScaleformString(label)
    EndTextCommandScaleformString()
end

function AnimationHackingOpenDoor(data, key)
    local animDict = "anim@heists@ornate_bank@hack"
    TriggerServerEvent("Fleeca:StartOrFinishHack", key, true)
    ----Init Cam
    if not Fleeca.Main[key].ipFinished then
        Modules.Cam.create('CamOne')
        Modules.Cam.setPos("CamOne", Fleeca.Main[key].cam.firstDoor[1].pos)
        Modules.Cam.lookAtCoords("CamOne", Fleeca.Main[key].cam.firstDoor[1].lookAt)
        Modules.Cam.create('CamTwo')
        Modules.Cam.setPos("CamTwo", Fleeca.Main[key].cam.firstDoor[2].pos)
        Modules.Cam.lookAtCoords("CamTwo", Fleeca.Main[key].cam.firstDoor[2].lookAt)
        Modules.Cam.create('CamThree')
        Modules.Cam.setPos("CamThree", Fleeca.Main[key].cam.firstDoor[3].pos)
        Modules.Cam.lookAtCoords("CamThree", Fleeca.Main[key].cam.firstDoor[3].lookAt)
        Modules.Cam.render("CamOne", true, false, 0)
    else
        Modules.Cam.create('CamOne')
        Modules.Cam.setPos("CamOne", Fleeca.Main[key].cam.secondDoor[1].pos)
        Modules.Cam.lookAtCoords("CamOne", Fleeca.Main[key].cam.secondDoor[1].lookAt)
        Modules.Cam.create('CamTwo')
        Modules.Cam.setPos("CamTwo", Fleeca.Main[key].cam.secondDoor[2].pos)
        Modules.Cam.lookAtCoords("CamTwo", Fleeca.Main[key].cam.secondDoor[2].lookAt)
        Modules.Cam.create('CamThree')
        Modules.Cam.setPos("CamThree", Fleeca.Main[key].cam.secondDoor[3].pos)
        Modules.Cam.lookAtCoords("CamThree", Fleeca.Main[key].cam.secondDoor[3].lookAt)
        Modules.Cam.render("CamOne", true, false, 0)
    end


    ---loadAnim
    RequestAnimDict(animDict)
    RequestModel(Fleeca.Props.laptop)
    RequestModel("hei_p_m_bag_var22_arm_s")
    RequestModel("hei_prop_heist_card_hack_02")

    while not HasAnimDictLoaded(animDict)
        or not HasModelLoaded(Fleeca.Props.laptop)
        or not HasModelLoaded("hei_p_m_bag_var22_arm_s")
        or not HasModelLoaded("hei_prop_heist_card_hack_02") do
        Wait(100)
    end

    -- ----PosAnim
    local animPos
    local animPos2
    local animPos3
    local ped = Modules.Player.GetPed()
    if not Fleeca.Main[key].ipFinished then
        animPos = Fleeca.Main[key].anim.firstDoor[1]

        animPos2 = Fleeca.Main[key].anim.firstDoor[2]
        animPos3 = Fleeca.Main[key].anim.firstDoor[3]
    else
        animPos = Fleeca.Main[key].anim.secondDoor[1] ---Insertion de la cle
        animPos2 = Fleeca.Main[key].anim.secondDoor[2] ---Insertion de la cle
        animPos3 = Fleeca.Main[key].anim.secondDoor[3] ---Insertion de la cle

    end
    
    local doorObj = GetClosestObjectOfType(Modules.Player.GetPos(), 5.0, Fleeca.Main[key].doorProps, false, 0, 0)
    SetEntityHeading(Modules.Player.GetPed(), GetEntityHeading(doorObj))

    local targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))

    -- -Init Synchronized scchene
    local netScene = NetworkCreateSynchronisedScene(animPos, targetRotation, 2, false, false, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(ped, netScene, animDict, "hack_enter", 8.0, -8.0, 1, 0, 1148846080, 0)
    local bag = CreateObject(GetHashKey("hei_p_m_bag_var22_arm_s"), targetPosition, 1, 1, 0)
    NetworkAddEntityToSynchronisedScene(bag, netScene, animDict, "hack_enter_bag", 4.0, -8.0, 1)
    local laptop = CreateObject(GetHashKey(Fleeca.Props.laptop), targetPosition, 1, 1, 0)
    NetworkAddEntityToSynchronisedScene(laptop, netScene, animDict, "hack_enter_laptop", 4.0, -8.0, 1)
    local card = CreateObject(GetHashKey("hei_prop_heist_card_hack_02"), targetPosition, 1, 1, 0)
    NetworkAddEntityToSynchronisedScene(card, netScene, animDict, "hack_enter_card", 4.0, -8.0, 1)
    -- part2
    targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))
    local netScene2 = NetworkCreateSynchronisedScene(animPos2, targetRotation, 2, false, true, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(ped, netScene2, animDict, "hack_loop", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, netScene2, animDict, "hack_loop_bag", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(laptop, netScene2, animDict, "hack_loop_laptop", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(card, netScene, animDict, "hack_loop_card", 4.0, -8.0, 1)
    -- part3
    targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))

    local netScene3 = NetworkCreateSynchronisedScene(animPos3, targetRotation, 2, false, false, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(ped, netScene3, animDict, "hack_exit", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, netScene3, animDict, "hack_exit_bag", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(laptop, netScene3, animDict, "hack_exit_laptop", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(card, netScene3, animDict, "hack_exit_card", 4.0, -8.0, 1)
    SetPedComponentVariation(ped, 5, 0, 0, 0)


    NetworkStartSynchronisedScene(netScene)
    Modules.UI.RealWait(6000)
    NetworkStartSynchronisedScene(netScene2)
    Modules.Cam.render("CamOne", false, false, 0)
    Modules.Cam.render("CamTwo", true, false, 0)
    Modules.UI.RealWait(2000)
    StartHack(key)
    while UsingComputer do Wait(1) end
    Modules.UI.RealWait(1000)
    Modules.Cam.render("CamTwo", false, false, 0)
    Modules.Cam.render("CamThree", true, false, 0)
    NetworkStartSynchronisedScene(netScene3)
    Modules.UI.RealWait(4500)
    Modules.Cam.delete("CamOne")

    Modules.Cam.delete("CamTwo")
    Modules.Cam.delete("CamThree")

    ClearFocus()

    ---DeleteObject
    DeleteObject(bag)
    DeleteObject(laptop)
    DeleteObject(card)
    SetPedComponentVariation(ped, 5, 45, 0, 0)
    if Fleeca.Main[key].ipFinished and not Fleeca.Main[key].HackSuccess then
        local door = GetClosestObjectOfType(Modules.Player.GetPos(), 8.0, Fleeca.Main[key].doorProps,
            false, 0, 0)
        TriggerServerEvent("Fleeca:OpenTheFleecaDoor", key, GetEntityCoords(door),
            Fleeca.Main[key].doorProps)
        TriggerServerEvent("Fleeca:StartAlam", key)
        SpawnTrolleys(Fleeca.Main[key].trolley, Fleeca.Main[key].cam.trolley,
            Fleeca.Main[key].anim.firstDoor[1], key)
        local obj = GetClosestObjectOfType(Fleeca.Main[key].anim.firstDoor[1].x,
            Fleeca.Main[key].anim.firstDoor[1].y, Fleeca.Main[key].anim.firstDoor[1].z,
            5.0, -1591004109, false, false, false)
        TriggerServerEvent("Fleeca:LockDoorFleecaSync", data, true)
        FreezeEntityPosition(obj, true)
        if Fleeca.WhenCallPolice == "firstdoor" then
            CallCops(key)
        end
    elseif Fleeca.Main[key].HackSuccess and Fleeca.Main[key].ipFinished then
        local obj = GetClosestObjectOfType(Fleeca.Main[key].anim.firstDoor[1].x,
            Fleeca.Main[key].anim.firstDoor[1].y, Fleeca.Main[key].anim.firstDoor[1].z,
            5.0, -1591004109, false, false, false)
        TriggerServerEvent("Fleeca:LockDoorFleecaSync", data, false)
        FreezeEntityPosition(obj, false)
        scaleform = nil
        lives = 5
        SorF = false
        Hacking = false
        UsingComputer = false
        scoreIp = 0
        if Fleeca.WhenCallPolice == "seconddoor" then
            CallCops(key)
        end

    end
    TriggerServerEvent("Fleeca:StartOrFinishHack", key, false)
end

function SpawnTrolleys(data, cam, door, key)
    RequestModel("hei_prop_hei_cash_trolly_01")
    while not HasModelLoaded("hei_prop_hei_cash_trolly_01") do
        Wait(1)
    end
    Modules.Cam.create('Trolley1')
    Modules.Cam.setPos("Trolley1", cam[1].pos)
    Modules.Cam.lookAtCoords("Trolley1", cam[1].lookAt)
    Modules.Cam.create('Trolley2')
    Modules.Cam.setPos("Trolley2", cam[2].pos)
    Modules.Cam.lookAtCoords("Trolley2", cam[2].lookAt)
    Modules.Cam.create('Trolley3')
    Modules.Cam.setPos("Trolley3", cam[3].pos)
    Modules.Cam.lookAtCoords("Trolley3", cam[3].lookAt)
    Trolley1 = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), data[1].pos.x, data[1].pos.y, data[1].pos.z, 1, 1
        , 0)
    Trolley2 = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), data[2].pos.x, data[2].pos.y, data[2].pos.z, 1, 1
        , 0)
    Trolley3 = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), data[3].pos.x, data[3].pos.y, data[3].pos.z, 1, 1
        , 0)
    if data == Fleeca.Main[1].trolley then
        local h1 = GetEntityHeading(Trolley1)
        local h2 = GetEntityHeading(Trolley2)
        local h3 = GetEntityHeading(Trolley3)

        SetEntityHeading(Trolley1, h1 + data[1].pos.w)
        SetEntityHeading(Trolley2, h2 + data[2].pos.w)
        SetEntityHeading(Trolley3, h3 + data[3].pos.w)
    else
        SetEntityHeading(Trolley1, data[1].pos.w)
        SetEntityHeading(Trolley2, data[2].pos.w)
        SetEntityHeading(Trolley3, data[3].pos.w)
    end
    TriggerServerEvent("Fleeca:StartBoucleGrab", data, cam, door, key)
end

RegisterNetEvent("Fleeca:StartBoucleGrab")
AddEventHandler("Fleeca:StartBoucleGrab", function(data, cam, door, key)
    StartBoocleFleeca(data, cam, door, key)
end)

function StartBoocleFleeca(data, cam, door, key)
    Citizen.CreateThread(function()
        while not data[1].loot or not data[2].loot or not data[3].loot do
            local pedcoords = GetEntityCoords(PlayerPedId())
            local dst = GetDistanceBetweenCoords(pedcoords, door.x, door.y, door.z, true)

            if dst < 40 then
                dst = GetDistanceBetweenCoords(pedcoords, door.x, door.y, door.z, true)

                if not data[1].loot then
                    local dst1 = GetDistanceBetweenCoords(pedcoords, data[1].pos.x, data[1].pos.y, data[1].pos.z + 1,
                        true)

                    if dst1 < 5 then
                        if dst1 < 1.25 then
                            Modules.Utils.ShowHelpNotification(Fleeca.Language["recoverMoney"])
                        end
                        if dst1 < 1.25 and IsControlJustReleased(0, 38) then
                            Modules.Cam.render("Trolley1", true, true, 1500)
                            TriggerServerEvent("Fleeca:DisableGrabFleeca", key, 1)
                            data[1].loot = true
                            StartGrabFleeca("Trolley1", key)
                            if data[1].loot and data[2].loot and data[3].loot then
                                TriggerServerEvent("Fleeca:FleecaDone", key)
                                Fleeca.Main[key].done = true
                            end
                        end
                    end
                end

                if not data[2].loot then
                    local dst1 = GetDistanceBetweenCoords(pedcoords, data[2].pos.x, data[2].pos.y, data[2].pos.z + 1,
                        true)
                    if dst1 < 1.25 then
                        Modules.Utils.ShowHelpNotification(Fleeca.Language["recoverMoney"])
                    end
                    if dst1 < 5 then
                        if dst1 < 1 and IsControlJustReleased(0, 38) then
                            Modules.Cam.render("Trolley2", true, true, 1500)
                            TriggerServerEvent("Fleeca:DisableGrabFleeca", key, 2)
                            data[2].loot = true
                            StartGrabFleeca("Trolley2", key)
                            if data[1].loot and data[2].loot and data[3].loot then
                                TriggerServerEvent("Fleeca:FleecaDone", key)
                                Fleeca.Main[key].done = true
                            end
                        end
                    end
                end
                if not data[3].loot then
                    local dst1 = GetDistanceBetweenCoords(pedcoords, data[3].pos.x, data[3].pos.y, data[3].pos.z + 1,
                        true)
                    if dst1 < 1.25 then
                        Modules.Utils.ShowHelpNotification(Fleeca.Language["recoverMoney"])
                    end
                    if dst1 < 5 then
                        if dst1 < 1 and IsControlJustReleased(0, 38) then
                            Modules.Cam.render("Trolley3", true, true, 1500)
                            TriggerServerEvent("Fleeca:DisableGrabFleeca", key, 3)
                            data[3].loot = true
                            StartGrabFleeca("Trolley3", key)
                            if data[1].loot and data[2].loot and data[3].loot then
                                TriggerServerEvent("Fleeca:FleecaDone", key)
                                Fleeca.Main[key].done = true
                            end
                        end
                    end
                end
                Wait(1)
            else
                Wait(500)
            end
        end
    end)
end

function OpenTheDoor(door, hash)

    local obj = GetClosestObjectOfType(door.x, door.y, door.z, 5.0, hash, false, false, false)
    local count = 0
    PlaySoundFromEntity(-1, "BANK_DOOR_OPEN", obj, "BIG_SCORE_3A_SOUNDS", 1, 0)
    lastHeading = GetEntityHeading(obj)


    repeat
        local heading = GetEntityHeading(obj) - 0.10

        SetEntityHeading(obj, heading)
        count = count + 1
        Wait(10)
    until count == 900
end

function StartGrabFleeca(Cams, key)
    disableinput = true
    local ped = PlayerPedId()
    local model = "hei_prop_heist_cash_pile"

    Trolley = GetClosestObjectOfType(GetEntityCoords(ped), 1.0, GetHashKey("hei_prop_hei_cash_trolly_01"), false, false,
        false)
    local CashAppear = function()
        local pedCoords = GetEntityCoords(ped)
        local grabmodel = GetHashKey(model)

        RequestModel(grabmodel)
        while not HasModelLoaded(grabmodel) do
            Wait(100)
        end
        local grabobj = CreateObject(grabmodel, pedCoords, true)

        FreezeEntityPosition(grabobj, true)
        SetEntityInvincible(grabobj, true)
        SetEntityNoCollisionEntity(grabobj, ped)
        SetEntityVisible(grabobj, false, false)
        AttachEntityToEntity(grabobj, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false
            , false, 0, true)
        local startedGrabbing = GetGameTimer()

        Citizen.CreateThread(function()
            while GetGameTimer() - startedGrabbing < 37000 do
                Wait(1)
                DisableControlAction(0, 73, true)
                if HasAnimEventFired(ped, GetHashKey("CASH_APPEAR")) then
                    if not IsEntityVisible(grabobj) then
                        SetEntityVisible(grabobj, true, false)
                    end
                end
                if HasAnimEventFired(ped, GetHashKey("RELEASE_CASH_DESTROY")) then
                    if IsEntityVisible(grabobj) then
                        SetEntityVisible(grabobj, false, false)
                        if Fleeca.MoneyUse then
                            TriggerServerCallback("Fleeca:GiveMoney", key, Fleeca.MoneyUse, Fleeca.Money)
                        end
                    end
                end
            end

            DeleteObject(grabobj)
        end)
    end
    local trollyobj = Trolley
    local emptyobj = GetHashKey("hei_prop_hei_cash_trolly_03")

    if IsEntityPlayingAnim(trollyobj, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear", 3) then
        return
    end
    local baghash = GetHashKey("hei_p_m_bag_var22_arm_s")

    RequestAnimDict("anim@heists@ornate_bank@grab_cash")
    RequestModel(baghash)
    RequestModel(emptyobj)
    while not HasAnimDictLoaded("anim@heists@ornate_bank@grab_cash") and not HasModelLoaded(emptyobj) and
        not HasModelLoaded(baghash) do
        Wait(100)
    end
    while not NetworkHasControlOfEntity(trollyobj) do
        Wait(1)
        NetworkRequestControlOfEntity(trollyobj)
    end
    local bag = CreateObject(GetHashKey("hei_p_m_bag_var22_arm_s"), GetEntityCoords(PlayerPedId()), true, false, false)
    local scene1 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false,
        false, 1065353216, 0, 1.3)

    NetworkAddPedToSynchronisedScene(ped, scene1, "anim@heists@ornate_bank@grab_cash", "intro", 1.5, -4.0, 1, 16,
        1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene1, "anim@heists@ornate_bank@grab_cash", "bag_intro", 4.0, -8.0, 1)
    SetPedComponentVariation(ped, 5, 0, 0, 0)
    NetworkStartSynchronisedScene(scene1)
    Wait(1500)
    CashAppear()
    local scene2 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false,
        false, 1065353216, 0, 1.3)

    NetworkAddPedToSynchronisedScene(ped, scene2, "anim@heists@ornate_bank@grab_cash", "grab", 1.5, -4.0, 1, 16,
        1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene2, "anim@heists@ornate_bank@grab_cash", "bag_grab", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(trollyobj, scene2, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear",
        4.0, -8.0, 1)
    NetworkStartSynchronisedScene(scene2)
    Wait(37000)
    local scene3 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false,
        false, 1065353216, 0, 1.3)

    NetworkAddPedToSynchronisedScene(ped, scene3, "anim@heists@ornate_bank@grab_cash", "exit", 1.5, -4.0, 1, 16,
        1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene3, "anim@heists@ornate_bank@grab_cash", "bag_exit", 4.0, -8.0, 1)
    NetworkStartSynchronisedScene(scene3)
    NewTrolley = CreateObject(emptyobj, GetEntityCoords(trollyobj), true)
    SetEntityRotation(NewTrolley, GetEntityRotation(trollyobj))
    while not NetworkHasControlOfEntity(trollyobj) do
        Wait(1)
        NetworkRequestControlOfEntity(trollyobj)
    end
    DeleteObject(trollyobj)
    PlaceObjectOnGroundProperly(NewTrolley)
    Wait(1800)
    DeleteObject(bag)
    SetPedComponentVariation(ped, 5, 45, 0, 0)
    RemoveAnimDict("anim@heists@ornate_bank@grab_cash")
    SetModelAsNoLongerNeeded(emptyobj)
    SetModelAsNoLongerNeeded(GetHashKey("hei_p_m_bag_var22_arm_s"))
    disableinput = false
    Modules.Cam.render(Cams, false, true, 1500)
    ClearFocus()
    Modules.Cam.delete(Cams)
end

-- RegisterNetEvent("Fleeca:UseLaptop")
-- AddEventHandler("Fleeca:UseLaptop", function()
--     local policeMans = TriggerServerCallback("Fleeca:getNumberOfDuty", 'lspd')
--     if policeMans >= 1 then
--         for k, v in pairs(Fleeca) do
--             if not v.done then
--                 if #(Modules.Player.GetPos() - v.door[1].pos.xyz) <= 3.5 then
--                     AnimationHackingOpenDoor(v, k)
--                     return
--                 end
--             end
--         end
--     else
--         ShowNotification("Ton ordinateur n'a plus de batterie")
--     end
-- end)


RegisterNetEvent("Fleeca:IpHacking")
AddEventHandler("Fleeca:IpHacking", function(key, bool)
    Fleeca.Main[key].ipFinished = bool
end)

RegisterNetEvent("Fleeca:HackSuccess")
AddEventHandler("Fleeca:HackSuccess", function(key, bool)
    Fleeca.Main[key].HackSuccess = bool
end)




RegisterNetEvent("Fleeca:StartAlam")
AddEventHandler("Fleeca:StartAlam", function(key)
    while not Fleeca.Main[key].done do
        PlaySoundFromCoord(-1, "scanner_alarm_os", Fleeca.Main[key].cam.firstDoor[1].pos.x,
            Fleeca.Main[key].cam.firstDoor[1].pos.y,
            Fleeca.Main[key].cam.firstDoor[1].pos.z, "dlc_xm_iaa_player_facility_sounds", 1, 150.0, 0)

        Wait(1000)
    end
end)


