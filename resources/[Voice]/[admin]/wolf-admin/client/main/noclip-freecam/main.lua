canControl = true
noclip = false

NoclipConfig = {
    Speed = 1.0,
    BaseSpeed = 1.0,
    MaxSpeed = 5.0,
    MinSpeed = 0.2,

    controls = {
        strafeLeft  = 34, -- Q
        turnRight   = 35, -- D
        goForward   = 32, -- W
        goBackward  = 33, -- S
        changeSpeed = 21, -- L-Shift
    },

    offsets = { y = 0.5, z = 0.2, h = 3 },

    bgR = 0,
    bgG = 0,
    bgB = 0,
    bgA = 0,
}

local concealed = {} -- [serverId] = { mode=1/2, alpha=120 }
local concealThreadRunning = false

local function applyConcealToPed(ped, mode, alpha)
    if not DoesEntityExist(ped) then return end

    if mode == 1 then
        SetEntityAlpha(ped, 0, false)
        SetEntityVisible(ped, false, false)
        SetEntityCollision(ped, false, false)
        SetEntityInvincible(ped, true)
        SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    elseif mode == 2 then
        alpha = alpha or 120
        SetEntityAlpha(ped, alpha, false)
        SetEntityVisible(ped, true, false)
        SetEntityCollision(ped, false, false)
        SetEntityInvincible(ped, true)
        SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    else
        ResetEntityAlpha(ped)
        SetEntityVisible(ped, true, false)
        SetEntityCollision(ped, true, true)
        SetEntityInvincible(ped, false)
        SetEntityProofs(ped, false, false, false, false, false, false, false, false)
    end
end

local function ensureConcealThread()
    if concealThreadRunning then return end
    concealThreadRunning = true

    Citizen.CreateThread(function()
        while true do
            local any = false

            for serverId, data in pairs(concealed) do
                if data and data.mode and data.mode ~= 0 then
                    any = true
                    local player = GetPlayerFromServerId(serverId)
                    if player ~= -1 then
                        local ped = GetPlayerPed(player)
                        if DoesEntityExist(ped) then
                            applyConcealToPed(ped, data.mode, data.alpha)
                        end
                    end
                end
            end

            if not any then
                concealThreadRunning = false
                break
            end

            Citizen.Wait(0)
        end
    end)
end

RegisterNetEvent("RyzeNoclip:syncConceal")
AddEventHandler("RyzeNoclip:syncConceal", function(serverId, mode, alpha)
    local mySid = GetPlayerServerId(PlayerId())
    if serverId == mySid then return end

    if not mode or mode == 0 then
        concealed[serverId] = nil
    else
        concealed[serverId] = { mode = mode, alpha = alpha or 120 }
    end

    local player = GetPlayerFromServerId(serverId)
    if player ~= -1 then
        applyConcealToPed(GetPlayerPed(player), mode or 0, alpha)
    end

    if mode and mode ~= 0 then
        ensureConcealThread()
    end
end)

AddEventHandler("onResourceStop", function(res)
    if res ~= GetCurrentResourceName() then return end
    for serverId, _ in pairs(concealed) do
        local player = GetPlayerFromServerId(serverId)
        if player ~= -1 then
            applyConcealToPed(GetPlayerPed(player), 0)
        end
    end
end)


local lastExternalTp = 0

RegisterNetEvent('WolfAdmin:tp', function(coords)
    local ped = PlayerPedId()
    lastExternalTp = GetGameTimer()

    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    while not HasCollisionLoadedAroundEntity(ped) do
        RequestCollisionAtCoord(coords.x, coords.y, coords.z)
        Citizen.Wait(0)
    end

    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    if coords.w then
        SetEntityHeading(ped, coords.w)
    end
end)

local function applyNoAnim(ped)
    if not DoesEntityExist(ped) then return end
    SetPedCanPlayAmbientAnims(ped, false)
    SetPedCanPlayAmbientBaseAnims(ped, false)
    SetPedCanPlayGestureAnims(ped, false)
end

local function restoreNoAnim(ped)
    if not DoesEntityExist(ped) then return end
    FreezeEntityPosition(ped, false)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanPlayAmbientBaseAnims(ped, true)
    SetPedCanPlayGestureAnims(ped, true)
end

function getCamDirection()
    local camRot = GetGameplayCamRot(2)
    local pitch = math.rad(camRot.x)
    local heading = math.rad(camRot.z)
    local x = -math.sin(heading) * math.cos(pitch)
    local y = math.cos(heading) * math.cos(pitch)
    local z = math.sin(pitch)
    return vector3(x, y, z)
end

local function getCamHeading()
    return GetGameplayCamRot(2).z
end

local function disableLocomotionControls()
    DisableControlAction(0, 30, true) -- MoveLeftRight
    DisableControlAction(0, 31, true) -- MoveUpDown
    DisableControlAction(0, 32, true) -- W
    DisableControlAction(0, 33, true) -- S
    DisableControlAction(0, 34, true) -- A / Q
    DisableControlAction(0, 35, true) -- D
    DisableControlAction(0, 21, true) -- Sprint (Shift)
    DisableControlAction(0, 22, true) -- Jump (Space)
end


function Button(ControlButton) N_0xe83a3e3557a56640(ControlButton) end

function ButtonMessage(text)
    BeginTextCommandScaleformString("STRING")
    AddTextComponentScaleform(text)
    EndTextCommandScaleformString()
end

function setupScaleform(scaleformName)
    local scaleform = RequestScaleformMovie(scaleformName)
    while not HasScaleformMovieLoaded(scaleform) do Citizen.Wait(1) end

    PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_CLEAR_SPACE")
    PushScaleformMovieFunctionParameterInt(200)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(1)
    Button(GetControlInstructionalButton(1, NoclipConfig.controls.goBackward, true))
    Button(GetControlInstructionalButton(1, NoclipConfig.controls.goForward, true))
    ButtonMessage("Avant/Arrière")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(2)
    Button(GetControlInstructionalButton(1, NoclipConfig.controls.changeSpeed, true))
    ButtonMessage("Rapide")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(3)
    Button(GetControlInstructionalButton(2, 22, true))
    ButtonMessage("Lent")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(4)
    Button(GetControlInstructionalButton(1, NoclipConfig.controls.strafeLeft, true))
    Button(GetControlInstructionalButton(1, NoclipConfig.controls.turnRight, true))
    ButtonMessage("Droite/Gauche")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(5)
    Button(GetControlInstructionalButton(0, 23, true))
    ButtonMessage("Surveiller le plus proche")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_BACKGROUND_COLOUR")
    PushScaleformMovieFunctionParameterInt(NoclipConfig.bgR)
    PushScaleformMovieFunctionParameterInt(NoclipConfig.bgG)
    PushScaleformMovieFunctionParameterInt(NoclipConfig.bgB)
    PushScaleformMovieFunctionParameterInt(NoclipConfig.bgA)
    PopScaleformMovieFunctionVoid()

    return scaleform
end

local scaleformHandle = nil
local function cleanupScaleform()
    if scaleformHandle then
        SetScaleformMovieAsNoLongerNeeded(scaleformHandle)
        scaleformHandle = nil
    end
end


-- ParislifeRP : fin de surveillance en noclip → on revient à sa position et on reste en noclip
function ReapplyNoclipState()
    if not noclip then return end
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityAlpha(ped, 120, false)
    SetEntityVisible(ped, true, false)
    SetEntityInvincible(ped, true)
    SetEntityCollision(ped, false, false)
    SetPedCanRagdoll(ped, false)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    SetEntityVelocity(ped, 0.0, 0.0, 0.0)
    applyNoAnim(ped)
    lastExternalTp = GetGameTimer() -- le noclip reprend depuis la position de retour
end

local function disableNoClipState()
    noclip = false
    TriggerServerEvent("territories:setStaffNoClip", false)
    TriggerServerEvent("RyzeNoclip:setNoClipState", false)
end

local function enableNoClipState()
    if noclip then return end
    noclip = true
    NoclipConfig.Speed = NoclipConfig.BaseSpeed

    TriggerServerEvent("territories:setStaffNoClip", true)
    TriggerServerEvent("RyzeNoclip:setNoClipState", true)

    local ped = PlayerPedId()

    SetEntityAlpha(ped, 120, false)
    SetEntityVisible(ped, true, false)
    SetEntityInvincible(ped, true)
    SetEntityCollision(ped, false, false)
    SetPedCanRagdoll(ped, false)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)

    ClearPedTasksImmediately(ped)
    ClearPedSecondaryTask(ped)
    SetEntityVelocity(ped, 0.0, 0.0, 0.0)

    applyNoAnim(ped)
    SetEntityHeading(ped, getCamHeading())

    scaleformHandle = setupScaleform("instructional_buttons")

    Citizen.CreateThread(function()
        local currentPed = ped
        local coords = GetEntityCoords(currentPed, false)
        local lastHeading = nil
        local inputLockUntil = GetGameTimer() + 250

        while noclip do
            Citizen.Wait(0)

            if not noclip then break end

            ped = PlayerPedId()
            if ped ~= currentPed then
                currentPed = ped
                SetEntityAlpha(ped, 120, false)
                SetEntityVisible(ped, true, false)
                SetEntityInvincible(ped, true)
                SetEntityCollision(ped, false, false)
                SetPedCanRagdoll(ped, false)
                SetEntityProofs(ped, true, true, true, true, true, true, true, true)
                ClearPedTasksImmediately(ped)
                SetEntityVelocity(ped, 0.0, 0.0, 0.0)
                applyNoAnim(ped)
                coords = GetEntityCoords(ped, false)
                lastHeading = nil
            end

            -- ParislifeRP : pendant une surveillance, le noclip attend (wolf place la caméra sur le joueur)
            if isSpectateEnabled then
                coords = GetEntityCoords(ped, false)
                lastHeading = nil
                goto continue
            end

            do -- (bloc : les variables locales restent dedans, pour le « goto continue » ci-dessus)
            local now = GetGameTimer()
            disableLocomotionControls()

            local camH = getCamHeading()
            if not lastHeading or math.abs(camH - lastHeading) > 0.1 then
                SetEntityHeading(ped, camH)
                lastHeading = camH
            end

            local actualCoords = GetEntityCoords(ped, false)
            if #(actualCoords - coords) > 2.0 or (now - lastExternalTp) < 2000 then
                coords = actualCoords
            end

            if now < inputLockUntil then
                coords = actualCoords
            else
                local camDir = getCamDirection()
                SetEntityVelocity(ped, 0.0, 0.0, 0.0)

                if canControl then
                    if IsDisabledControlPressed(0, NoclipConfig.controls.goForward) then
                        coords = coords + (NoclipConfig.Speed * camDir)
                    end
                    if IsDisabledControlPressed(0, NoclipConfig.controls.goBackward) then
                        coords = coords - (NoclipConfig.Speed * camDir)
                    end
                    if IsDisabledControlPressed(0, NoclipConfig.controls.strafeLeft) then
                        coords = coords + (NoclipConfig.Speed * vector3(-camDir.y, camDir.x, 0.0))
                    end
                    if IsDisabledControlPressed(0, NoclipConfig.controls.turnRight) then
                        coords = coords + (NoclipConfig.Speed * vector3(camDir.y, -camDir.x, 0.0))
                    end

                    if IsDisabledControlPressed(0, NoclipConfig.controls.changeSpeed) then
                        NoclipConfig.Speed = NoclipConfig.MaxSpeed
                    elseif IsDisabledControlPressed(0, 22) then
                        NoclipConfig.Speed = NoclipConfig.MinSpeed
                    else
                        NoclipConfig.Speed = NoclipConfig.BaseSpeed
                    end

                    -- ParislifeRP : F = surveiller le joueur le plus proche (30 m max). Le clic gauche ne le fait plus.
                    DisableControlAction(0, 23, true)
                    if IsDisabledControlJustPressed(0, 23) and not isSpectateEnabled then
                        local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer(actualCoords)
                        if closestPlayer ~= -1 and closestDistance <= 30.0 then
                            local targetId = GetPlayerServerId(closestPlayer)
                            if targetId and targetId > 0 then
                                ShowNotification("~b~Passage en mode spectateur sur l'ID " .. targetId)
                                exports["wolf-admin"]:GetAllFunction("ryze:spectate", targetId)
                            end
                        else
                            ShowNotification("~r~Personne à proximité à surveiller.")
                        end
                    end
                end
            end

            SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, true, true, true)

            if scaleformHandle and HasScaleformMovieLoaded(scaleformHandle) then
                PushScaleformMovieFunction(scaleformHandle, "SET_DATA_SLOT")
                PushScaleformMovieFunctionParameterInt(0)
                ButtonMessage("Vitesse: " .. string.format("%.2f", NoclipConfig.Speed))
                PopScaleformMovieFunctionVoid()
                PushScaleformMovieFunction(scaleformHandle, "DRAW_INSTRUCTIONAL_BUTTONS")
                PopScaleformMovieFunctionVoid()
                DrawScaleformMovieFullscreen(scaleformHandle, 255, 255, 255, 255)
            end
            end
            ::continue::
        end

        cleanupScaleform()

        Citizen.Wait(0)

        local finalPed = PlayerPedId()
        local finalCoords = GetEntityCoords(finalPed, false)

        -- Freeze in place while we prepare landing
        FreezeEntityPosition(finalPed, true)
        SetEntityVelocity(finalPed, 0.0, 0.0, 0.0)

        -- Restore entity state
        SetEntityCollision(finalPed, true, true)
        SetEntityVisible(finalPed, true, false)
        ResetEntityAlpha(finalPed)
        SetPedCanRagdoll(finalPed, false)
        SetEntityInvincible(finalPed, false)
        SetEntityProofs(finalPed, false, false, false, false, false, false, false, false)
        restoreNoAnim(finalPed)

        RequestCollisionAtCoord(finalCoords.x, finalCoords.y, finalCoords.z)
        local attempts = 0
        while not HasCollisionLoadedAroundEntity(finalPed) and attempts < 20 do
            RequestCollisionAtCoord(finalCoords.x, finalCoords.y, finalCoords.z)
            Citizen.Wait(50)
            attempts = attempts + 1
        end

        local groundFound, groundZ = GetGroundZFor_3dCoord(finalCoords.x, finalCoords.y, finalCoords.z + 1.0, false)
        if not groundFound then
            for testZ = finalCoords.z + 5.0, finalCoords.z - 50.0, -5.0 do
                groundFound, groundZ = GetGroundZFor_3dCoord(finalCoords.x, finalCoords.y, testZ, false)
                if groundFound then break end
            end
        end

        if groundFound then
            SetEntityCoordsNoOffset(finalPed, finalCoords.x, finalCoords.y, groundZ, false, false, false)
        end

        Citizen.Wait(100)
        FreezeEntityPosition(finalPed, false)
        SetPedCanRagdoll(finalPed, true)
        SetEntityVelocity(finalPed, 0.0, 0.0, 0.0)
    end)
end

RegisterCommand("RyzeNoclip", function()
    if Cperm:can("open.gestion.player.no.clip") then
        if staff_mode then
            if isSpectateEnabled then
                return ShowNotification("~r~Arrête d'abord la surveillance (E).")
            end
            if noclip then disableNoClipState() else enableNoClipState() end
        else
            ShowNotification("~r~Vous devez être en mode staff !")
        end
    end
end, false)

RegisterNetEvent("WolfAdmin:ForceDisableNoClip")
AddEventHandler("WolfAdmin:ForceDisableNoClip", function()
    disableNoClipState()
end)
