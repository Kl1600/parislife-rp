local pointing = false

local function startPointing()
    local ped = PlayerPedId()
    LoadAnimDict("anim@mp_point")
    SetPedCurrentWeaponVisible(ped, false, true, true, true)
    SetPedConfigFlag(ped, 36, true)
    TaskMoveNetworkByName(ped, "task_mp_pointing", 0.5, false, "anim@mp_point", 24)
    RemoveAnimDict("anim@mp_point")

    CreateThread(function()
        while pointing do
            Wait(0)

            if not IsPedOnFoot(ped) or IsPedInAnyVehicle(ped, false) or IsPedFalling(ped) or IsPedDeadOrDying(ped) then
                pointing = false
                break
            end

            local camPitch = GetGameplayCamRelativePitch()
            if camPitch < -70.0 then camPitch = -70.0 elseif camPitch > 42.0 then camPitch = 42.0 end
            camPitch = (camPitch + 70.0) / 112.0

            local camHeading = GetGameplayCamRelativeHeading()
            if camHeading < -180.0 then camHeading = -180.0 elseif camHeading > 180.0 then camHeading = 180.0 end
            camHeading = (camHeading + 180.0) / 360.0

            local coords = GetOffsetFromEntityInWorldCoords(ped, 0.4, 0.8, 0.6)
            local rayHandle = StartShapeTestCapsule(coords.x, coords.y, coords.z - 0.2, coords.x, coords.y, coords.z + 0.2, 0.4, 95, ped, 7)
            local _, blocked = GetShapeTestResult(rayHandle)

            SetTaskMoveNetworkSignalFloat(ped, "Pitch", camPitch)
            SetTaskMoveNetworkSignalFloat(ped, "Heading", (camHeading * -1.0) + 1.0)
            SetTaskMoveNetworkSignalBool(ped, "isBlocked", blocked)
            SetTaskMoveNetworkSignalBool(ped, "isFirstPerson", GetCamViewModeForContext(GetCamActiveViewModeContext()) == 4)
        end

        local ped = PlayerPedId()
        RequestTaskMoveNetworkStateTransition(ped, "Stop")
        ClearPedSecondaryTask(ped)
        SetPedCurrentWeaponVisible(ped, true, true, true, true)
        SetPedConfigFlag(ped, 36, false)
    end)
end

local function stopPointing()
    pointing = false
end

RegisterCommand("finger", function()
    local ped = PlayerPedId()
    if pointing then
        stopPointing()
    else
        if not IsPedInAnyVehicle(ped, false) and not IsPedFalling(ped) and not IsPedRagdoll(ped) then
            pointing = true
            startPointing()
        end
    end
end, false)

RegisterKeyMapping("finger", "Pointer du doigt", "keyboard", "b")
