local isInTrunk = false
local trunkVehicle = nil
local trunkVehicleNet = nil

local policeJobs = {
    ['police'] = true,
    ['gn'] = true,
    ['pm'] = true,
}

CreateThread(function()
    LoadAnimDict('timetable@gardener@entering_garden')
    LoadAnimDict('mp_arresting')
end)

local function IsVehicleTrunkAccessible(vehicle)
    if not DoesEntityExist(vehicle) then return false end
    if IsEntityDead(vehicle) then return false end
    if GetVehicleDoorLockStatus(vehicle) > 1 then return false end
    return true
end

local function GetTrunkPosition(vehicle)
    local boneIndex = GetEntityBoneIndexByName(vehicle, 'boot')
    if boneIndex == -1 then
        local pos = GetEntityCoords(vehicle)
        local offset = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, -2.5, 0.0)
        return offset
    end
    return GetWorldPositionOfEntityBone(vehicle, boneIndex)
end

local function EnterTrunk(vehicle)
    if isInTrunk then return end
    if not IsVehicleTrunkAccessible(vehicle) then
        ESX.ShowNotification("~r~Le véhicule est verrouillé.")
        return
    end

    local vehNetId = VehToNet(vehicle)
    local isOccupied = lib.callback.await('trunk:isOccupied', false, vehNetId)
    if isOccupied then
        ESX.ShowNotification("~r~Ce coffre est déjà plein !")
        return
    end

    local ped = PlayerPedId()
    isInTrunk = true
    trunkVehicle = vehicle
    trunkVehicleNet = vehNetId

    TriggerServerEvent('trunk:playerEntered', trunkVehicleNet)

    SetVehicleDoorOpen(vehicle, 5, false, false)

    TaskPlayAnim(ped, 'timetable@gardener@entering_garden', 'intropicking_low', 8.0, -8.0, 500, 0, 0, false, false, false)
    Wait(500)

    SetVehicleDoorShut(vehicle, 5, false)

    local trunkPos = GetTrunkPosition(vehicle)
    SetEntityCoords(ped, trunkPos.x, trunkPos.y, trunkPos.z - 1.0, false, false, false, false)
    SetEntityVisible(ped, false, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityCollision(ped, false, false)

    ESX.ShowNotification("Vous êtes caché dans le coffre.\nAppuyez sur ~y~E~w~ pour sortir.")
end

local function ExitTrunk(forced)
    if not isInTrunk then return end

    local ped = PlayerPedId()
    local vehicle = trunkVehicle

    isInTrunk = false

    TriggerServerEvent('trunk:playerExited', trunkVehicleNet)

    local exitPos
    if DoesEntityExist(vehicle) then
        exitPos = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, -3.0, 0.0)
        SetVehicleDoorOpen(vehicle, 5, false, false)
    else
        exitPos = GetEntityCoords(ped)
    end

    SetEntityVisible(ped, true, false)
    SetEntityInvincible(ped, false)
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetEntityCoords(ped, exitPos.x, exitPos.y, exitPos.z, false, false, false, false)

    TaskPlayAnim(ped, 'timetable@gardener@entering_garden', 'intropicking_low', 8.0, -8.0, 500, 0, 0, false, false, false)
    Wait(500)

    ClearPedTasks(ped)

    if DoesEntityExist(vehicle) then
        Wait(500)
        SetVehicleDoorShut(vehicle, 5, false)
    end

    if forced then
        ESX.ShowNotification("~r~Vous avez été sorti de force du coffre !")
    else
        ESX.ShowNotification("~g~Vous êtes sorti du coffre.")
    end

    trunkVehicle = nil
    trunkVehicleNet = nil
end

CreateThread(function()
    while true do
        if isInTrunk then
            if trunkVehicle and DoesEntityExist(trunkVehicle) then
                local trunkPos = GetTrunkPosition(trunkVehicle)
                SetEntityCoords(PlayerPedId(), trunkPos.x, trunkPos.y, trunkPos.z - 1.0, false, false, false, false)
            else
                ExitTrunk(true)
            end

            if IsControlJustPressed(0, 38) then
                ExitTrunk(false)
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

RegisterNetEvent('trunk:forceExit')
AddEventHandler('trunk:forceExit', function()
    if isInTrunk then
        ExitTrunk(true)
    end
end)

exports.ox_target:addGlobalVehicle({
    {
        name = 'trunk:hide',
        icon = 'fa-solid fa-car-rear',
        label = 'Se cacher dans le coffre',
        bones = 'boot',
        distance = 1.5,
        canInteract = function(entity)
            if isInTrunk then return false end
            if not IsVehicleTrunkAccessible(entity) then return false end
            if IsPedInAnyVehicle(PlayerPedId(), false) then return false end
            return true
        end,
        onSelect = function(data)
            EnterTrunk(data.entity)
        end
    },
})

exports.ox_target:addGlobalVehicle({
    {
        name = 'trunk:forceOut',
        icon = 'fa-solid fa-handcuffs',
        label = 'Sortir la personne du coffre',
        bones = 'boot',
        distance = 1.5,
        canInteract = function(entity)
            local playerData = ESX.GetPlayerData()
            if not playerData or not playerData.job then return false end
            if not policeJobs[playerData.job.name] then return false end

            local netId = VehToNet(entity)
            local occupied = lib.callback.await('trunk:isOccupied', false, netId)
            return occupied == true
        end,
        onSelect = function(data)
            local netId = VehToNet(data.entity)

            TaskPlayAnim(PlayerPedId(), 'mp_arresting', 'a_uncuff', 8.0, -8.0, 2000, 49, 0, false, false, false)

            SetVehicleDoorOpen(data.entity, 5, false, false)

            Wait(1000)

            TriggerServerEvent('trunk:forcePlayerOut', netId)

            ESX.ShowNotification("~g~Vous avez sorti la personne du coffre.")

            Wait(2000)
            SetVehicleDoorShut(data.entity, 5, false)
        end
    },
})

AddEventHandler('esx:onPlayerDeath', function()
    if isInTrunk then
        local ped = PlayerPedId()
        SetEntityVisible(ped, true, false)
        SetEntityInvincible(ped, false)
        FreezeEntityPosition(ped, false)
        SetEntityCollision(ped, true, true)

        if trunkVehicleNet then
            TriggerServerEvent('trunk:playerExited', trunkVehicleNet)
        end

        isInTrunk = false
        trunkVehicle = nil
        trunkVehicleNet = nil
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if isInTrunk then
        local ped = PlayerPedId()
        SetEntityVisible(ped, true, false)
        SetEntityInvincible(ped, false)
        FreezeEntityPosition(ped, false)
        SetEntityCollision(ped, true, true)
    end
end)

-- =====================================================================
--  Menu contextuel (Alt + clic) : mêmes options que ox_target
--  (pour les métiers déjà passés au menu contextuel, ox_target y est coupé)
-- =====================================================================
local function FindContextMenu()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end -- en premier : PRLF_Core2 « fournit » aussi le nom ContextMenuV6
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
    return nil
end

local ctxRegistered = false
local function RegisterTrunkContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local res = FindContextMenu()
    local tries = 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindContextMenu() end
    if not res then return end
    Wait(1500) -- laisse le menu contextuel s'initialiser
    local ECM = exports[res]

    local function add(label, icon, fn)
        local id = ECM:AddItem(0, label)
        ECM:LeftIcon(id, icon)
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(fn) end)
    end

    ECM:Register(function(_, _, _, hitEntity)
        -- dans le coffre : on peut sortir d'un clic
        if isInTrunk then
            add('Sortir du coffre', 'fa-solid fa-door-open', function() ExitTrunk(false) end)
            return
        end

        if not hitEntity or hitEntity == 0 or not DoesEntityExist(hitEntity) or not IsEntityAVehicle(hitEntity) then return end
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then return end
        if #(GetEntityCoords(ped) - GetTrunkPosition(hitEntity)) > 2.5 then return end -- près du coffre

        local vehicle = hitEntity
        if IsVehicleTrunkAccessible(vehicle) then
            add('Se cacher dans le coffre', 'fa-solid fa-car-rear', function() EnterTrunk(vehicle) end)
        end

        local playerData = ESX.GetPlayerData()
        if playerData and playerData.job and policeJobs[playerData.job.name] then
            local netId = VehToNet(vehicle)
            if lib.callback.await('trunk:isOccupied', false, netId) then
                add('Sortir la personne du coffre', 'fa-solid fa-handcuffs', function()
                    TaskPlayAnim(PlayerPedId(), 'mp_arresting', 'a_uncuff', 8.0, -8.0, 2000, 49, 0, false, false, false)
                    SetVehicleDoorOpen(vehicle, 5, false, false)
                    Wait(1000)
                    TriggerServerEvent('trunk:forcePlayerOut', netId)
                    ESX.ShowNotification("~g~Vous avez sorti la personne du coffre.")
                    Wait(2000)
                    SetVehicleDoorShut(vehicle, 5, false)
                end)
            end
        end
    end)
end

CreateThread(RegisterTrunkContext)

-- PRLF_Core2 (menu contextuel) redémarré : on remet nos options automatiquement
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterTrunkContext) end
end)
