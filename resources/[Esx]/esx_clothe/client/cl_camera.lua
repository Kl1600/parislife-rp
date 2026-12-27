rClothes.Cam = nil
function rClothes:CloseCamera()
    local pPed = PlayerPedId()
    ClearPedTasks(pPed)
    DestroyCam(rClothes.Cam)
    RenderScriptCams(false, 0, 1, false, false)
end

function rClothes:OpenCamera()
    local pPed = PlayerPedId()
    rClothes.Cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamRot(rClothes.Cam, 0.0, 0.0, 270.0, true)
    local pCoords, pHeading = GetEntityCoords(pPed), GetEntityHeading(pPed)
    local cCoords = pHeading * math.pi / 180.0
    SetCamCoord(rClothes.Cam, pCoords.x - 1.5 * math.sin(cCoords), pCoords.y + 1.5 * math.cos(cCoords), pCoords.z + .5)
    SetCamRot(rClothes.Cam, .0, .0, 120.0, 2)
    PointCamAtCoord(rClothes.Cam, pCoords.x, pCoords.y, pCoords.z)
    SetCamActive(rClothes.Cam, true)
    RenderScriptCams(1, 0, 500, 1, 0)
end
rClothes.ControlDisable = {24, 27, 178, 177, 189, 190, 187, 188, 202, 239, 240, 201, 172, 173, 174, 175}
function OnRenderCam()
    DisableAllControlActions(0)
    for k, v in pairs(rClothes.ControlDisable) do
        EnableControlAction(0, v, true)
    end
    local Control1, Control2 = IsDisabledControlPressed(1, 44), IsDisabledControlPressed(1, 51) 
    if Control1 or Control2 then
        local pPed = PlayerPedId()
        SetEntityHeading(pPed, Control1 and GetEntityHeading(pPed) - 2.0 or Control2 and GetEntityHeading(pPed) + 2.0)
    end

    local ped = PlayerPedId()
    local camCoord = GetCamCoord(rClothes.Cam)
    
    local headBoneIndex = GetEntityBoneIndexByName(ped, "IK_Head")
    local footBoneIndex = GetEntityBoneIndexByName(ped, "IK_L_Foot")
    
    if headBoneIndex ~= -1 and footBoneIndex ~= -1 then
        local headPos = GetWorldPositionOfEntityBone(ped, headBoneIndex)
        local footPos = GetWorldPositionOfEntityBone(ped, footBoneIndex)
        
        local pageUp = IsDisabledControlPressed(1, 208)
        local pageDown = IsDisabledControlPressed(1, 207)
    
        if pageUp and headPos.z > camCoord.z then
            SetCamCoord(rClothes.Cam, camCoord.x, camCoord.y, camCoord.z + 0.05)
        elseif pageDown and footPos.z < camCoord.z then
            SetCamCoord(rClothes.Cam, camCoord.x, camCoord.y, camCoord.z - 0.05)
        end
    end
end