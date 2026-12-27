holdingCam = false
local usingCam = false
local camModel = "prop_v_cam_01"
local camanimDict = "missfinale_c2mcs_1"
local camanimName = "fin_c2_mcs_1_camman"
local cam_net = nil

-- Variables de configuration
local fov_max = 70.0
local fov_min = 5.0
local zoomspeed = 10.0
local speed_lr = 8.0
local speed_ud = 8.0
local camera = false
local fov = (fov_max + fov_min) * 0.5

-- Variables titres (valeurs par défaut)
local newsTitle = "INFO SPECIAL"
local newsSubtitle = "EN DIRECT DE LOS SANTOS"

RegisterNetEvent("Cam:ToggleCam")
AddEventHandler("Cam:ToggleCam", function()
    if not holdingCam then
        -- 1. Ask for Title
        DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP8", "", newsTitle, "", "", "", 64)
        while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
            Wait(0)
        end
        if UpdateOnscreenKeyboard() == 1 then
            local result = GetOnscreenKeyboardResult()
            if result and #result > 0 then
                newsTitle = result
            end
        end

        -- 2. Ask for Subtitle
        Wait(500)
        DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP8", "", newsSubtitle, "", "", "", 64)
        while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
            Wait(0)
        end
        if UpdateOnscreenKeyboard() == 1 then
            local result = GetOnscreenKeyboardResult()
            if result and #result > 0 then
                newsSubtitle = result
            end
        end

        RequestModel(GetHashKey(camModel))
        while not HasModelLoaded(GetHashKey(camModel)) do
            Citizen.Wait(100)
        end

        RequestAnimDict(camanimDict)
        while not HasAnimDictLoaded(camanimDict) do
            Citizen.Wait(100)
        end

        local plyCoords = GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 0.0, -5.0)
        local camspawned = CreateObject(GetHashKey(camModel), plyCoords.x, plyCoords.y, plyCoords.z, 1, 1, 1)
        Citizen.Wait(100)
        local netid = ObjToNet(camspawned)
        SetNetworkIdExistsOnAllMachines(netid, true)
        NetworkSetNetworkIdDynamic(netid, true)
        SetNetworkIdCanMigrate(netid, false)
        AttachEntityToEntity(camspawned, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.0, 0.0, 0.0, 0.0, 0.0,
            0.0, true, true, false, true, 2, true)
        TaskPlayAnim(PlayerPedId(), camanimDict, camanimName, 1.0, -1, -1, 50, 0, false, false, false)
        cam_net = netid
        holdingCam = true

        ESX.ShowHelpNotification("Appuyez sur ~INPUT_PICKUP~ pour ~g~activer la caméra~s~.")

        startcams(true)
    else
        ClearPedSecondaryTask(PlayerPedId())

        if cam_net then
            local ent = NetworkGetEntityFromNetworkId(cam_net)
            if DoesEntityExist(ent) then
                DetachEntity(ent, 1, 1)
                SetEntityAsMissionEntity(ent, true, true)
                DeleteEntity(ent)
                DeleteObject(ent)
            end
        end
        cam_net = nil
        holdingCam = false
        usingCam = false
        startcams(false)
    end
end)

function startcams(bool)
    Citizen.CreateThread(function()
        while bool and holdingCam do
            Wait(0)
            local lPed = PlayerPedId()

            if IsControlJustReleased(1, 38) then
                camera = true

                Wait(0)

                SetTimecycleModifier("default")
                SetTimecycleModifierStrength(0.3)

                local scaleform = RequestScaleformMovie("security_camera")
                local scaleform2 = RequestScaleformMovie("breaking_news")

                while not HasScaleformMovieLoaded(scaleform) or not HasScaleformMovieLoaded(scaleform2) do
                    Citizen.Wait(10)
                end

                local cam = CreateCam("DEFAULT_SCRIPTED_FLY_CAMERA", true)

                AttachCamToEntity(cam, lPed, 0.0, 0.0, 1.0, true)
                SetCamRot(cam, 0.0, 0.0, GetEntityHeading(lPed))
                SetCamFov(cam, fov)
                RenderScriptCams(true, false, 0, 1, 0)

                PushScaleformMovieFunction(scaleform2, "breaking_news")
                PopScaleformMovieFunctionVoid()

                PushScaleformMovieFunction(scaleform2, "SET_TEXT")
                PushScaleformMovieFunctionParameterString(newsTitle)
                PushScaleformMovieFunctionParameterString(newsSubtitle)
                PopScaleformMovieFunctionVoid()

                PushScaleformMovieFunction(scaleform2, "SET_SCROLL_TEXT")
                PushScaleformMovieFunctionParameterInt(0)
                PushScaleformMovieFunctionParameterInt(0)
                PushScaleformMovieFunctionParameterString("EN DIRECT DE LOS SANTOS")
                PopScaleformMovieFunctionVoid()

                PushScaleformMovieFunction(scaleform2, "DISPLAY_SCROLL_TEXT")
                PushScaleformMovieFunctionParameterInt(0)
                PushScaleformMovieFunctionParameterInt(0)
                PopScaleformMovieFunctionVoid()

                while camera and not IsEntityDead(lPed) and holdingCam do
                    if IsControlJustPressed(0, 177) then -- Back
                        PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                        camera = false
                    end

                    local zoomvalue = (1.0 / (fov_max - fov_min)) * (fov - fov_min)
                    CheckInputRotation(cam, zoomvalue)

                    HandleZoom(cam)
                    HideHUDThisFrame()

                    DrawScaleformMovieFullscreen(scaleform2, 255, 255, 255, 255)

                    -- Keep Anim
                    if not IsEntityPlayingAnim(lPed, camanimDict, camanimName, 49) then
                        TaskPlayAnim(lPed, camanimDict, camanimName, 1.0, -1, -1, 50, 0, 0, 0, 0)
                    end

                    Citizen.Wait(1)
                end

                camera = false
                ClearTimecycleModifier()
                fov = (fov_max + fov_min) * 0.5
                RenderScriptCams(false, false, 0, 1, 0)
                SetScaleformMovieAsNoLongerNeeded(scaleform)
                SetScaleformMovieAsNoLongerNeeded(scaleform2)
                DestroyCam(cam, false)
                SetNightvision(false)
                SetSeethrough(false)
            end

            -- Keep Anim Outside Camera Mode
            if holdingCam and not camera then
                if not IsEntityPlayingAnim(lPed, camanimDict, camanimName, 49) then
                    TaskPlayAnim(lPed, camanimDict, camanimName, 1.0, -1, -1, 50, 0, 0, 0, 0)
                end
                DisablePlayerFiring(PlayerId(), true)
                DisableControlAction(0, 25, true)
            end
        end
    end)
end

function HideHUDThisFrame()
    HideHelpTextThisFrame()
    HideHudAndRadarThisFrame()
    HideHudComponentThisFrame(1)
    HideHudComponentThisFrame(2)
    HideHudComponentThisFrame(3)
    HideHudComponentThisFrame(4)
    HideHudComponentThisFrame(6)
    HideHudComponentThisFrame(7)
    HideHudComponentThisFrame(8)
    HideHudComponentThisFrame(9)
    HideHudComponentThisFrame(13)
    HideHudComponentThisFrame(11)
    HideHudComponentThisFrame(12)
    HideHudComponentThisFrame(15)
    HideHudComponentThisFrame(18)
    HideHudComponentThisFrame(19)
end

function CheckInputRotation(cam, zoomvalue)
    local rightAxisX = GetDisabledControlNormal(0, 220)
    local rightAxisY = GetDisabledControlNormal(0, 221)
    local rotation = GetCamRot(cam, 2)
    if rightAxisX ~= 0.0 or rightAxisY ~= 0.0 then
        new_z = rotation.z + rightAxisX * -1.0 * (speed_ud) * (zoomvalue + 0.1)
        new_x = math.max(math.min(20.0, rotation.x + rightAxisY * -1.0 * (speed_lr) * (zoomvalue + 0.1)), -89.5)
        SetCamRot(cam, new_x, 0.0, new_z, 2)
    end
end

function HandleZoom(cam)
    local lPed = PlayerPedId()
    if not (IsPedSittingInAnyVehicle(lPed)) then
        if IsControlJustPressed(0, 241) then
            fov = math.max(fov - zoomspeed, fov_min)
        end
        if IsControlJustPressed(0, 242) then
            fov = math.min(fov + zoomspeed, fov_max)
        end
        local current_fov = GetCamFov(cam)
        if math.abs(fov - current_fov) < 0.1 then
            fov = current_fov
        end
        SetCamFov(cam, current_fov + (fov - current_fov) * 0.05)
    else
        if IsControlJustPressed(0, 17) then
            fov = math.max(fov - zoomspeed, fov_min)
        end
        if IsControlJustPressed(0, 16) then
            fov = math.min(fov + zoomspeed, fov_max)
        end
        local current_fov = GetCamFov(cam)
        if math.abs(fov - current_fov) < 0.1 then
            fov = current_fov
        end
        SetCamFov(cam, current_fov + (fov - current_fov) * 0.05)
    end
end
