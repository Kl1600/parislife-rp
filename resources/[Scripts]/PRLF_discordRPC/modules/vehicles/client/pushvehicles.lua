
local target = true -- Use target system for vehicle push (disables TextUI)
local targetSystem = 'ox_target' -- Target System to use. ox_target, qtarget, qb-target
local TurnRightKey = 'D' -- Keys to turn the vehicle while pushing it.
local TurnLeftKey = 'A' -- Keys to turn the vehicle while pushing it.
local healthMin = 2000.0 -- Minimum health of vehicle to be able to push it.
local Usebones = true -- Use bones for vehicle push
local AttachEntityToEntity = AttachEntityToEntity
local GetEntityCoords = GetEntityCoords
local GetEntityModel = GetEntityModel
local GetVehicleEngineHealth = GetVehicleEngineHealth
local GetModelDimensions = GetModelDimensions
local GetOffsetFromEntityInWorldCoords = GetOffsetFromEntityInWorldCoords
local GetControlInstructionalButton = GetControlInstructionalButton
local NetworkGetEntityOwner = NetworkGetEntityOwner
local NetworkGetEntityFromNetworkId = NetworkGetEntityFromNetworkId
local NetworkGetNetworkIdFromEntity = NetworkGetNetworkIdFromEntity
local SetVehicleForwardSpeed = SetVehicleForwardSpeed
local SetVehicleEngineOn = SetVehicleEngineOn
local SetVehicleBrake = SetVehicleBrake
local SetVehicleSteeringAngle = SetVehicleSteeringAngle
local DisableControlAction = DisableControlAction
local IsDisabledControlPressed = IsDisabledControlPressed
local TaskVehicleTempAction = TaskVehicleTempAction
local TaskPlayAnim = TaskPlayAnim
local IsEntityUpsidedown = IsEntityUpsidedown
local IsEntityAttachedToAnyVehicle = IsEntityAttachedToAnyVehicle
local IsEntityInAir = IsEntityInAir
local ped = cache.ped
local playerId = cache.playerId
local seat = cache.seat
local pushing, remotepush = false, false
local vehiclepushing, keybind = nil, nil

local function startTurn(netid, direction)
    if direction ~= 'left' and direction ~= 'right' then return end
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    SetVehicleSteeringAngle(vehicle, direction == 'left' and 30.0 or direction == 'right' and -30.0)
end
RegisterNetEvent('OT_pushvehicle:startTurn', startTurn)

local function stopTurn(netid)
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    SetVehicleSteeringAngle(vehicle, 0.0)
end
RegisterNetEvent('OT_pushvehicle:stopTurn', stopTurn)

local function startMove(netid, direction, pedid)
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    local remoteped = NetworkGetEntityFromNetworkId(pedid)
    remotepush = true
    while remotepush do
        Wait(0)
        if IsEntityInAir(vehicle) or IsEntityUpsidedown(vehicle) or IsEntityAttachedToAnyVehicle(remoteped) == false then
            remotepush = false
            return TriggerServerEvent('OT_pushvehicle:detach', netid)
        end
        local owner = NetworkGetEntityOwner(vehicle)
        if owner ~= playerId then
            remotepush = false
            return TriggerServerEvent('OT_pushvehicle:updateOwner', netid, direction)
        end
        SetVehicleEngineOn(vehicle, false, true, true)
        SetVehicleBrake(vehicle, false)
        SetVehicleForwardSpeed(vehicle, direction == 'trunk' and 1.1 or -1.1)
        if owner == playerId and seat == -1 then
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            if IsDisabledControlPressed(0, 34) then
                TaskVehicleTempAction(ped, vehicle, 11, 1000)
            elseif IsDisabledControlPressed(0, 35) then
                TaskVehicleTempAction(ped, vehicle, 10, 1000)
            end
        end
    end
end
RegisterNetEvent('OT_pushvehicle:startMove', startMove)

local function stopMove()
    remotepush = false
end
RegisterNetEvent('OT_pushvehicle:stopMove', stopMove)

local function startPushing(vehicle)
    local health = GetVehicleEngineHealth(vehicle) <= healthMin and true or false
    if not health then return end
    local flipped = IsEntityUpsidedown(vehicle) and true or false
    if flipped then return end
    local min, max = GetModelDimensions(GetEntityModel(vehicle))
    local size = max - min
    local coords = GetEntityCoords(ped)
    local closest = #(coords - GetOffsetFromEntityInWorldCoords(vehicle, 0.0, (size.y / 2), 0.0)) < #(coords - GetOffsetFromEntityInWorldCoords(vehicle, 0.0, (-size.y / 2), 0.0)) and 'bonnet' or #(coords - GetOffsetFromEntityInWorldCoords(vehicle, 0.0, (size.y / 2), 0.0)) > #(coords - GetOffsetFromEntityInWorldCoords(vehicle, 0.0, (-size.y / 2), 0.0)) and 'trunk'
    local start = lib.callback.await('OT_pushvehicle:startPushing', 500, NetworkGetNetworkIdFromEntity(vehicle), closest)
    if start then
        vehiclepushing = vehicle
        pushing = true
        AttachEntityToEntity(ped, vehicle, 0, 0.0, closest == 'trunk' and min.y - 0.6 or -min.y + 0.4, closest == 'trunk' and min.z + 1.1 or max.z / 2, 0.0, 0.0, closest == 'trunk' and 0.0 or 180.0, 0.0, false, false, true, 0, true)
        lib.requestAnimDict('missfinale_c2ig_11')
        TaskPlayAnim(ped, 'missfinale_c2ig_11', 'pushcar_offcliff_m', 1.5, 1.5, -1, 35, 0, false, false, false)
    end
end

local function stopPushing()
    TriggerServerEvent('OT_pushvehicle:stopPushing', NetworkGetNetworkIdFromEntity(vehiclepushing))
    vehiclepushing = nil
    pushing = false
    DetachEntity(ped, true, false)
    ClearPedTasks(ped)
end
RegisterNetEvent('OT_pushvehicle:detach', stopPushing)

-- On commence à pousser depuis le menu contextuel (Alt + clic sur le véhicule).
-- E sert uniquement à arrêter de pousser.
lib.addKeybind({
    name = 'pushvehicle_stop',
    description = 'Arrêter de pousser le véhicule',
    defaultKey = 'E',
    onPressed = function(self)
        if not pushing or not vehiclepushing then return end
        stopPushing()
    end,
})

lib.addKeybind({
    name = 'pushvehicle_left',
    description = 'Tourner à gauche',
    defaultKey = TurnLeftKey,
    onPressed = function(self)
        if not pushing then return end
        TriggerServerEvent('OT_pushvehicle:startTurn', NetworkGetNetworkIdFromEntity(vehiclepushing), 'left')
    end,
    onReleased = function(self)
        if not pushing then return end
        TriggerServerEvent('OT_pushvehicle:stopTurn', NetworkGetNetworkIdFromEntity(vehiclepushing))
    end
})

lib.addKeybind({
    name = 'pushvehicle_right',
    description = 'Tourner à droite',
    defaultKey = TurnRightKey,
    onPressed = function(self)
        if not pushing then return end
        TriggerServerEvent('OT_pushvehicle:startTurn', NetworkGetNetworkIdFromEntity(vehiclepushing), 'right')
    end,
    onReleased = function(self)
        if not pushing then return end
        TriggerServerEvent('OT_pushvehicle:stopTurn', NetworkGetNetworkIdFromEntity(vehiclepushing))
    end
})


local options = {
    {
        name = 'startPushing',
        label = 'Pousser véhicule',
        icon = 'fa-solid fa-car',
        onSelect = function(data)
            startPushing(data.entity)
        end,
        action = function(entity)
            startPushing(entity)
        end,
        canInteract = function(entity)
            -- tout le monde peut pousser (plus de restriction de métier)

            if pushing then return false end
            local health = GetVehicleEngineHealth(entity) <= healthMin and true or false
            if not health then return false end
            local flipped = IsEntityUpsidedown(entity) and true or false
            if flipped then return false end
            return true
        end
    },
    {
        name = 'stopPushing',
        label = 'Arrêtez de pousser',
        icon = 'fa-solid fa-car',
        onSelect = function(data)
            stopPushing()
        end,
        action = function(entity)
            stopPushing()
        end,
        canInteract = function(entity)
            -- tout le monde peut pousser (plus de restriction de métier)

            if not pushing then return false end
            return true
        end
    }
}

if Config.Usebones then
    for i = 1, #options do
        options[i].bones = { 'bonnet', 'boot' }
    end
    exports[targetSystem]:addGlobalVehicle(options)
else
    exports[targetSystem]:addGlobalVehicle(options)
end

lib.onCache('ped', function(value)
    ped = value
end)

lib.onCache('seat', function(value)
    seat = value
end)

-- =====================================================================
--  Menu contextuel (Alt + clic) : Pousser / Arrêter de pousser
-- =====================================================================
-- tout le monde peut pousser
local function CanPushJob() return true end

local function FindContextMenu()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end -- en premier : PRLF_Core2 « fournit » aussi le nom ContextMenuV6
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
    return nil
end

local pushCtxRegistered = false
local function RegisterPushContext()
    if pushCtxRegistered then return end
    pushCtxRegistered = true
    local res = FindContextMenu()
    local tries = 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindContextMenu() end
    if not res then pushCtxRegistered = false return end
    Wait(1500)
    local ECM = exports[res]

    ECM:Register(function(_, _, _, hitEntity)
        if not CanPushJob() then return end
        if pushing then
            local id = ECM:AddItem(0, 'Arrêter de pousser')
            ECM:LeftIcon(id, 'fa-solid fa-hand')
            ECM:CloseOnActivate(id, true)
            ECM:OnActivate(id, function() CreateThread(stopPushing) end)
            return
        end
        if not hitEntity or hitEntity == 0 or not DoesEntityExist(hitEntity) or not IsEntityAVehicle(hitEntity) then return end
        if IsPedInAnyVehicle(ped, false) then return end
        if #(GetEntityCoords(ped) - GetEntityCoords(hitEntity)) > 4.0 then return end
        if IsEntityUpsidedown(hitEntity) or GetVehicleEngineHealth(hitEntity) > healthMin then return end
        if not NetworkGetEntityIsNetworked(hitEntity) then return end
        local veh = hitEntity
        local id = ECM:AddItem(0, 'Pousser le véhicule')
        ECM:LeftIcon(id, 'fa-solid fa-car')
        ECM:RightText(id, 'A / D tourner · E stop')
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(function() startPushing(veh) end) end)
    end)
end

CreateThread(RegisterPushContext)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then pushCtxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterPushContext) end
end)
