holdingMic = false
local micModel = "p_ing_microphonel_01"
local micanimDict = "missheistdocksprep1hold_cellphone"
local micanimName = "hold_cellphone"
local mic_net = nil

function ToggleMic()
    if not holdingMic then
        RequestModel(GetHashKey(micModel))
        while not HasModelLoaded(GetHashKey(micModel)) do
            Wait(100)
        end

        while not HasAnimDictLoaded(micanimDict) do
            RequestAnimDict(micanimDict)
            Wait(100)
        end

        local plyCoords = GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 0.0, -5.0)
        local micspawned = CreateObject(GetHashKey(micModel), plyCoords.x, plyCoords.y, plyCoords.z, 1, 1, 1)
        local netid = ObjToNet(micspawned)
        SetNetworkIdExistsOnAllMachines(netid, true)
        NetworkSetNetworkIdDynamic(netid, true)
        SetNetworkIdCanMigrate(netid, false)
        AttachEntityToEntity(micspawned, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 60309), 0.055, 0.05, 0.0, 240.0,
            0.0, 0.0, 1, 1, 0, 1, 0, 1)
        TaskPlayAnim(PlayerPedId(), micanimDict, micanimName, 8.0, -8.0, -1, 50, 0, false, false, false)
        mic_net = netid
        holdingMic = true

        CreateThread(function()
            while holdingMic do
                Wait(500)
                if not IsEntityPlayingAnim(PlayerPedId(), micanimDict, micanimName, 49) then
                    TaskPlayAnim(PlayerPedId(), micanimDict, micanimName, 8.0, -8.0, -1, 50, 0, false, false, false)
                end
            end
        end)
    else
        ClearPedSecondaryTask(PlayerPedId())
        local ent = NetToObj(mic_net)
        if DoesEntityExist(ent) then
            DetachEntity(ent, 1, 1)
            DeleteEntity(ent)
        end
        mic_net = nil
        holdingMic = false
    end
end

local holdingBmic = false
local bmicModel = "prop_v_bmike_01"
local bmicanimDict = "missfra1"
local bmicanimName = "mcs2_crew_idle_m_boom"
local bmic_net = nil

function ToggleBMic()
    if not holdingBmic then
        RequestModel(GetHashKey(bmicModel))
        while not HasModelLoaded(GetHashKey(bmicModel)) do
            Wait(100)
        end

        RequestAnimDict(bmicanimDict)
        while not HasAnimDictLoaded(bmicanimDict) do
            Wait(100)
        end

        local plyCoords = GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 0.0, -5.0)
        local bmicspawned = CreateObject(GetHashKey(bmicModel), plyCoords.x, plyCoords.y, plyCoords.z, true, true, false)
        local netid = ObjToNet(bmicspawned)
        SetNetworkIdExistsOnAllMachines(netid, true)
        NetworkSetNetworkIdDynamic(netid, true)
        SetNetworkIdCanMigrate(netid, false)
        AttachEntityToEntity(bmicspawned, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), -0.08, 0.0, 0.0, 0.0, 0.0,
            0.0, 1, 1, 0, 1, 0, 1)
        TaskPlayAnim(PlayerPedId(), bmicanimDict, bmicanimName, 8.0, -8.0, -1, 50, 0, false, false, false)
        bmic_net = netid
        holdingBmic = true

        CreateThread(function()
            while holdingBmic do
                Wait(0)

                if not IsEntityPlayingAnim(PlayerPedId(), bmicanimDict, bmicanimName, 49) then
                    TaskPlayAnim(PlayerPedId(), bmicanimDict, bmicanimName, 8.0, -8.0, -1, 50, 0, false, false, false)
                end

                DisablePlayerFiring(PlayerId(), true)
                DisableControlAction(0, 25, true) -- aim
                DisableControlAction(0, 44, true) -- cover
                DisableControlAction(0, 37, true) -- weapon select
                SetCurrentPedWeapon(PlayerPedId(), GetHashKey("WEAPON_UNARMED"), true)

                if (IsPedInAnyVehicle(PlayerPedId(), -1) and GetPedVehicleSeat(PlayerPedId()) == -1) or IsEntityDead(PlayerPedId()) or holdingMic then
                    ToggleBMic() -- Recursive call to clean up
                end
            end
        end)
    else
        holdingBmic = false
        ClearPedSecondaryTask(PlayerPedId())

        if bmic_net then
            local ent = NetworkGetEntityFromNetworkId(bmic_net)
            if DoesEntityExist(ent) then
                DetachEntity(ent, 1, 1)
                SetEntityAsMissionEntity(ent, true, true)
                DeleteEntity(ent)
                DeleteObject(ent)
            end
        end

        while IsEntityPlayingAnim(PlayerPedId(), bmicanimDict, bmicanimName, 49) do
            Wait(0)
            ClearPedTasks(PlayerPedId())
            ClearPedSecondaryTask(PlayerPedId())
        end
        bmic_net = nil
    end
end
