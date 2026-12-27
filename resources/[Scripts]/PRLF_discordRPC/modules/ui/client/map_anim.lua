local animDict   = 'amb@world_human_tourist_map@male@idle_a'
local animName   = 'idle_c'
local propModel  = 'p_tourist_map_01_s'
local boneIndex  = 57005
local posOffset  = vec3(0.13, 0.02, 0.0)
local rotOffset  = vec3(90.0, 180.0, 80.0)

local playing    = false
local prop       = nil


local function startMapAnim()
    local ped = PlayerPedId()
    LoadAnimDict(animDict)
    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)

    LoadModel(propModel)
    local hash = GetHashKey(propModel)
    prop = CreateObject(hash, 0.0, 0.0, 0.0, false, true, false)
    AttachEntityToEntity(
        prop, ped, GetPedBoneIndex(ped, boneIndex),
        posOffset.x, posOffset.y, posOffset.z,
        rotOffset.x, rotOffset.y, rotOffset.z,
        true, true, false, true, 1, true
    )
    playing = true
end

local function stopMapAnim()
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    if prop and DoesEntityExist(prop) then
        DeleteEntity(prop)
        prop = nil
    end
    playing = false
end

Citizen.CreateThread(function()
    local pauseWasActive = false
    while true do
        Wait(500)
        local pauseNow = IsPauseMenuActive()

        if pauseNow and not pauseWasActive and not playing then
            startMapAnim()
        elseif not pauseNow and pauseWasActive and playing then
            stopMapAnim()
        end

        pauseWasActive = pauseNow
    end
end)
