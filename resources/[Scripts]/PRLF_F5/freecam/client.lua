local inCamera = false
local isInFreecam = false
local camera = nil
local startPosition = nil
local originalPedCoords = nil
local originalPedHeading = nil
local currentFov = 90.0
local playersWithFreecam = {}
local camOffset = vector3(0.0, 0.0, 0.0)
local fixedCamRot = nil
local frozenVehicle = nil
local attachedCam = false

function FC_GetRightVector(entity)
    local heading = GetEntityHeading(entity)
    local headingRad = math.rad(heading)
    return vector3(-math.sin(headingRad), math.cos(headingRad), 0.0)
end

function FC_GetForwardVector(entity)
    local heading = GetEntityHeading(entity)
    local headingRad = math.rad(heading)
    return vector3(math.cos(headingRad), math.sin(headingRad), 0.0)
end

-- Boutons d'aide en bas à droite (liste { button, text })
local function BuildInstructions(list)
    local scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    local timeout = GetGameTimer() + 3000
    while not HasScaleformMovieLoaded(scaleform) and GetGameTimer() < timeout do Wait(0) end

    BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
    EndScaleformMovieMethod()

    for i, instruction in ipairs(list) do
        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(i - 1)
        ScaleformMovieMethodAddParamPlayerNameString(instruction.button)
        ScaleformMovieMethodAddParamPlayerNameString(instruction.text)
        EndScaleformMovieMethod()
    end

    BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    EndScaleformMovieMethod()
    return scaleform
end

-- Coupe la caméra et rend la main au joueur
local function StopCamera()
    attachedCam = false
    if camera then
        DetachCam(camera)
        SetCamActive(camera, false)
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(camera, true)
        camera = nil
    end
end

-- Toutes les touches sont bloquées pour le perso pendant la free-cam :
-- on lit donc les touches « désactivées » pour piloter la caméra.
local function Pressed(control) return IsDisabledControlPressed(0, control) end
local function JustPressed(control) return IsDisabledControlJustPressed(0, control) end

local function StartFreecam()
    if inCamera then return end
    StopCamera()

    inCamera = true
    isInFreecam = true
    TriggerServerEvent('admin:freecamState', true)

    local playerPed = PlayerPedId()
    originalPedCoords = GetEntityCoords(playerPed)
    originalPedHeading = GetEntityHeading(playerPed)
    startPosition = originalPedCoords

    -- Le perso ne bouge plus : figé + tâches annulées
    if not IsPedInAnyVehicle(playerPed, false) then
        ClearPedTasks(playerPed)
        FreezeEntityPosition(playerPed, true)
    end

    local playerVeh = GetVehiclePedIsIn(playerPed, false)
    if playerVeh and playerVeh ~= 0 then
        frozenVehicle = playerVeh
        FreezeEntityPosition(frozenVehicle, true)
    end

    camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(camera, originalPedCoords.x, originalPedCoords.y, originalPedCoords.z + 1.0)
    SetCamRot(camera, 0.0, 0.0, originalPedHeading, 2)
    SetCamFov(camera, currentFov)
    SetCamActive(camera, true)
    RenderScriptCams(true, false, 0, true, true)

    local scaleform = BuildInstructions(FreeCam.InstructionsButtons)

    local rotX = 0.0
    local rotZ = originalPedHeading

    Citizen.CreateThread(function()
        while inCamera do
            Wait(0)

            -- Bloque toutes les actions du perso (marche, véhicule, armes, menus...)
            DisableAllControlActions(0)
            DisableAllControlActions(1)
            DisableAllControlActions(2)

            if not IsPedInAnyVehicle(playerPed, false) then
                SetEntityCoordsNoOffset(playerPed, originalPedCoords.x, originalPedCoords.y, originalPedCoords.z, true, true, true)
                SetEntityHeading(playerPed, originalPedHeading)
                FreezeEntityPosition(playerPed, true)
            end

            local zoomInput = 0
            if JustPressed(14) then zoomInput = 1
            elseif JustPressed(15) then zoomInput = -1 end

            if zoomInput ~= 0 then
                FreeCam.Fovs.TargetFov = math.max(FreeCam.Fovs.MinFov, math.min(FreeCam.Fovs.MaxFov, FreeCam.Fovs.TargetFov + (zoomInput * FreeCam.Fovs.ZoomSpeed)))
            end

            if math.abs(currentFov - FreeCam.Fovs.TargetFov) > 0.01 then
                currentFov = currentFov + (FreeCam.Fovs.TargetFov - currentFov) * FreeCam.Fovs.ZoomSmoothness
                SetCamFov(camera, currentFov)
            end

            rotX = rotX - (GetDisabledControlNormal(0, 2) * FreeCam.MouseSensitivity)
            rotZ = rotZ - (GetDisabledControlNormal(0, 1) * FreeCam.MouseSensitivity)
            rotX = math.max(math.min(rotX, 89.0), -89.0)
            SetCamRot(camera, rotX, 0.0, rotZ, 2)

            local camCoord = GetCamCoord(camera)
            local speed = FreeCam.Speed
            if Pressed(21) then
                speed = FreeCam.Speed * FreeCam.SpeedMultiplier
            end

            local newPos = vector3(camCoord.x, camCoord.y, camCoord.z)

            local function tryMove(testPos)
                if FC_GetDistance(testPos, startPosition) <= FreeCam.MaxDistance then return testPos end
                return newPos
            end

            if Pressed(32) then
                newPos = tryMove(newPos + vector3(-math.sin(math.rad(rotZ)) * speed, math.cos(math.rad(rotZ)) * speed, 0.0))
            end
            -- A (clavier AZERTY, touche « Q » en QWERTY) : reculer
            if Pressed(44) then
                newPos = tryMove(newPos + vector3(math.sin(math.rad(rotZ)) * speed, -math.cos(math.rad(rotZ)) * speed, 0.0))
            end
            if Pressed(34) then
                newPos = tryMove(newPos + vector3(-math.cos(math.rad(rotZ)) * speed, -math.sin(math.rad(rotZ)) * speed, 0.0))
            end
            if Pressed(35) then
                newPos = tryMove(newPos + vector3(math.cos(math.rad(rotZ)) * speed, math.sin(math.rad(rotZ)) * speed, 0.0))
            end
            if Pressed(22) then
                newPos = tryMove(newPos + vector3(0.0, 0.0, speed))
            end
            -- S : descendre (plus de marche arrière)
            if Pressed(33) then
                newPos = tryMove(newPos - vector3(0.0, 0.0, speed))
            end

            SetCamCoord(camera, newPos.x, newPos.y, newPos.z)

            local currentDistance = FC_GetDistance(newPos, startPosition)
            local isNearBoundary = (FreeCam.MaxDistance - currentDistance) <= FreeCam.warningDistance
            FC_DrawBoundaryZone(startPosition, FreeCam.MaxDistance, isNearBoundary)

            DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)

            -- G : fixe la caméra sur le perso (on peut de nouveau se déplacer)
            if JustPressed(47) then
                attachedCam = true

                local ped = PlayerPedId()
                local camCoords = GetCamCoord(camera)
                camOffset = camCoords - GetEntityCoords(ped)
                fixedCamRot = GetCamRot(camera, 2)

                inCamera = false
                FC_Notify("Caméra ~g~fixée~s~ : ~y~G~s~ pour la libérer, ~y~Retour~s~ pour quitter.")
            end

            -- Retour : quitte la free-cam
            if JustPressed(177) or JustPressed(202) then
                inCamera = false
            end
        end

        SetScaleformMovieAsNoLongerNeeded(scaleform)

        isInFreecam = false
        TriggerServerEvent('admin:freecamState', false)

        if not attachedCam then
            StopCamera()
        end

        local ped = PlayerPedId()
        if not IsPedInAnyVehicle(ped, false) then
            FreezeEntityPosition(ped, false)
        end

        if frozenVehicle then
            FreezeEntityPosition(frozenVehicle, false)
            frozenVehicle = nil
        end

        startPosition, originalPedCoords, originalPedHeading = nil, nil, nil

        if attachedCam then
            FC_StartAttachedLoop()
        end
    end)
end

-- Caméra fixée : elle suit le perso, avec les touches pour la libérer ou quitter
local AttachedInstructions = {
    { button = "~INPUT_FRONTEND_RRIGHT~", text = "Quitter la caméra" },
    { button = "~INPUT_DETONATE~",        text = "Caméra libre" },
}

function FC_StartAttachedLoop()
    Citizen.CreateThread(function()
        local scaleform = BuildInstructions(AttachedInstructions)

        while attachedCam and camera do
            Wait(0)

            local pedCoords = GetEntityCoords(PlayerPedId())
            local newCamPos = pedCoords + camOffset
            SetCamCoord(camera, newCamPos.x, newCamPos.y, newCamPos.z)
            if fixedCamRot then
                SetCamRot(camera, fixedCamRot.x, fixedCamRot.y, fixedCamRot.z, 2)
            end

            DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)

            -- G (sans arme en main pour ne pas confondre) : repasse en caméra libre
            if IsControlJustPressed(0, 47) then
                StopCamera()
                StartFreecam()
                break
            end

            -- Retour / Échap : quitte complètement
            if IsControlJustPressed(0, 177) or IsControlJustPressed(0, 202) then
                StopCamera()
                FC_Notify("Caméra ~r~désactivée~s~.")
                break
            end
        end

        SetScaleformMovieAsNoLongerNeeded(scaleform)
    end)
end

RegisterNetEvent('admin:toggleCamera')
AddEventHandler('admin:toggleCamera', function(isAllowed)
    if not isAllowed then
        FC_Notify('~r~Vous n\'avez pas la permission d\'utiliser la free-cam.')
        return
    end
    StartFreecam()
end)

RegisterCommand("freecam", function()
    -- /freecam pendant une caméra fixée : on la coupe simplement
    if attachedCam then
        StopCamera()
        FC_Notify("Caméra ~r~désactivée~s~.")
        return
    end

    TriggerServerEvent('admin:toggleCameraRequest')
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    inCamera = false
    StopCamera()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then FreezeEntityPosition(ped, false) end
    if frozenVehicle then FreezeEntityPosition(frozenVehicle, false) end
end)

-- ParislifeRP : plus de touche (F9) : la free-cam s'active via /freecam ou le menu F5 > Divers

RegisterNetEvent('admin:updateFreecamMarkers')
AddEventHandler('admin:updateFreecamMarkers', function(list)
    playersWithFreecam = list or {}
end)

-- Texte « Mode Caméra » au-dessus des joueurs en free-cam
-- (dort tant que personne n'est en free-cam)
Citizen.CreateThread(function()
    while true do
        local sleep = 1000

        if not isInFreecam and next(playersWithFreecam) then
            local me = PlayerId()
            local myCoords = GetEntityCoords(PlayerPedId())

            for id, _ in pairs(playersWithFreecam) do
                local target = GetPlayerFromServerId(tonumber(id) or id)
                if target ~= -1 and target ~= me then
                    local ped = GetPlayerPed(target)
                    if DoesEntityExist(ped) then
                        local coords = GetEntityCoords(ped)
                        local dist = #(myCoords - coords)
                        if dist < 30.0 then
                            sleep = 0
                            FC_DrawText3D(coords.x, coords.y, coords.z + 1.0, "📸 Mode Caméra activé")
                        elseif dist < 80.0 and sleep > 250 then
                            sleep = 250
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

function FC_DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
