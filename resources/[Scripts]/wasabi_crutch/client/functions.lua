-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
local timeSpent, IsCrutchActive, IsWheelchairActive = 0, false, false

local setCrutchTime = function(target, item)
    local input = lib.inputDialog(Strings.crutch_time_dialog, { Strings.minutes_dialog })
    if input then
        local amount = math.floor(input[1])
        if amount < 1 then
            TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry, Strings.invalid_entry_desc, 'error')
        elseif Config.maxAssignTime.crutch and amount > Config.maxAssignTime.crutch then
            TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry,
                (Strings.invalid_entry_max):format(Config.maxAssignTime.crutch), 'error')
        else
            TriggerServerEvent('wasabi_crutch:giveCrutch', target, amount)
            if item then
                TriggerServerEvent('wasabi_crutch:removeItem', Config.usableCrutchItem.item)
            end
        end
    else
        TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry, Strings.invalid_entry_desc, 'error')
    end
end

local setChairTime = function(target, item)
    local input = lib.inputDialog(Strings.chair_time_dialog, { Strings.minutes_dialog })
    if input then
        local amount = math.floor(input[1])
        if amount < 1 then
            TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry, Strings.invalid_entry_desc, 'error')
        elseif Config.maxAssignTime.wheelchair and amount > Config.maxAssignTime.wheelchair then
            TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry,
                (Strings.invalid_entry_max):format(Config.maxAssignTime.wheelchair), 'error')
        else
            TriggerServerEvent('wasabi_crutch:giveChair', target, amount)
            if item then
                TriggerServerEvent('wasabi_crutch:removeItem', Config.usableWheelchairItem.item)
            end
        end
    else
        TriggerEvent('wasabi_bridge:notify', Strings.invalid_entry, Strings.invalid_entry_desc, 'error')
    end
end

StartCrutchLoop = function(time)
    CreateThread(function()
        local animSetRequested, oldWalk, obj
        -- if LoopStarted then BreakLoop = true end
        IsCrutchActive = true
        TriggerEvent('wasabi_bridge:notify', Strings.crutch_added, (Strings.crutch_added_desc):format(time), 'inform')
        while true do
            local sleep = 1000
            if BreakLoop == true then
                LocalPlayer.state.canUseWeapons = true
                ResetPedMovementClipset(cache.ped)
                if DoesEntityExist(obj) then DeleteObject(obj) end
                LoopStarted, BreakLoop, DisableKeys, timeSpent, IsCrutchActive = nil, nil, {}, 0, false
                break
            end
            if not LoopStarted then LoopStarted = true end
            if not DisableKeys then DisableKeys = {} end
            DisableKeys.crutch = true
            LocalPlayer.state.canUseWeapons = false
            if not animSetRequested then
                oldWalk = GetPedMovementClipset(cache.ped)
                local x, y, z = table.unpack(GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 2.0, 0.55))
                lib.requestModel('crutch', 3000)
                obj = CreateObjectNoOffset('crutch', x, y, z, true, false)
                SetModelAsNoLongerNeeded('crutch')
                SetCurrentPedWeapon(cache.ped, `WEAPON_UNARMED`)
                SetEntityCollision(obj, false)
                AttachEntityToEntity(obj, cache.ped, GetPedBoneIndex(cache.ped, 43810), 0.93, -0.15, -0.03, 9.31, -88.64,
                    177.48, true, true, false, true, 1, true)
                TriggerServerEvent('wasabi_crutch:sendObject', NetworkGetNetworkIdFromEntity(obj))
                lib.requestAnimSet('move_lester_caneup', 3000)
                animSetRequested = true
            end
            if InVehicle and DoesEntityExist(obj) then DeleteObject(obj) end
            if not DoesEntityExist(obj) and not InVehicle then
                lib.requestModel('crutch', 3000)
                obj = CreateObjectNoOffset('crutch', x, y, z, true, false)
                SetModelAsNoLongerNeeded('crutch')
                AttachEntityToEntity(obj, cache.ped, GetPedBoneIndex(cache.ped, 43810), 0.93, -0.15, -0.03, 9.31, -88.64,
                    177.48, true, true, false, true, 1, true)
                TriggerServerEvent('wasabi_crutch:sendObject', NetworkGetNetworkIdFromEntity(obj))
            end
            if IsPedArmed(cache.ped, 1) or IsPedArmed(cache.ped, 2) or IsPedArmed(cache.ped, 4) then
                TriggerEvent('wasabi_bridge:notify', Strings.cant_wield, Strings.cant_wield_desc, 'error')
                SetCurrentPedWeapon(cache.ped, `WEAPON_UNARMED`)
            end
            if GetPedMovementClipset(cache.ped) == oldWalk then
                SetPedMovementClipset(cache.ped, 'move_lester_caneup', 1.0)
            end
            timeSpent = timeSpent + sleep
            if timeSpent >= 60000 then
                TriggerServerEvent('wasabi_crutch:updateCrutch', 1, cache.serverId)
                timeSpent = 0
            end
            Wait(sleep)
        end
    end)
end

StartChairLoop = function(time)
    CreateThread(function()
        local chairVeh
        -- if LoopStarted then BreakLoop = true end
        IsWheelchairActive = true
        TriggerEvent('wasabi_bridge:notify', Strings.chair_added, (Strings.chair_added_desc):format(time), 'inform')
        while true do
            local sleep = 1000
            if BreakLoop == true then
                LocalPlayer.state.canUseWeapons = true
                if DoesEntityExist(chairVeh) then
                    DeleteVehicle(chairVeh)
                end
                LoopStarted, BreakLoop, DisableKeys, timeSpent, IsWheelchairActive = nil, nil, {}, 0, false
                break
            end
            if not LoopStarted then LoopStarted = true end
            if not DisableKeys then DisableKeys = {} end
            DisableKeys.chair = true
            LocalPlayer.state.canUseWeapons = false
            local heading = GetEntityHeading(cache.ped)
            if not DoesEntityExist(chairVeh) and not InVehicle then
                local coords = GetEntityCoords(cache.ped)
                local hash = `iak_wheelchair`
                lib.requestModel('iak_wheelchair', 3000)
                chairVeh = CreateVehicle(hash, coords.x, coords.y, coords.z, heading, 1, 0)
                SetVehicleFuelLevel(chairVeh, 100.0)
                TaskWarpPedIntoVehicle(cache.ped, chairVeh, -1)
                local plate = GetVehicleNumberPlateText(chairVeh)
                if Config.CustomCarKeyScript then
                    wsb.giveCarKeys(plate, hash, chairVeh)
                end
                SetModelAsNoLongerNeeded(hash)
            elseif not InVehicle then
                local eCoords = GetEntityCoords(chairVeh)
                SetEntityCoords(chairVeh, eCoords.x, eCoords.y, eCoords.z + 1.0, true, false, false, false)
                SetVehicleOnGroundProperly(chairVeh)
                TaskWarpPedIntoVehicle(cache.ped, chairVeh, -1)
            end
            if IsPedArmed(cache.ped, 1) or IsPedArmed(cache.ped, 2) or IsPedArmed(cache.ped, 4) then
                TriggerEvent('wasabi_bridge:notify', Strings.cant_wield, Strings.cant_wield_desc, 'error')
                SetCurrentPedWeapon(cache.ped, `WEAPON_UNARMED`)
            end
            timeSpent = timeSpent + sleep
            if timeSpent >= 60000 then
                TriggerServerEvent('wasabi_crutch:updateChair', 1, cache.serverId)
                timeSpent = 0
            end
            if chairVeh and DoesEntityExist(chairVeh) and GetVehicleFuelLevel(chairVeh) < 50 then
                SetVehicleFuelLevel(chairVeh, 100.0)
            end
            Wait(sleep)
        end
    end)
end

OpenCrutchMenu = function(item)
    local coords = GetEntityCoords(cache.ped)
    local closestPlayers = wsb.getNearbyPlayers(vector3(coords.x, coords.y, coords.z), 10.0, false)
    if #closestPlayers < 1 then
        TriggerEvent('wasabi_bridge:notify', Strings.no_one_nearby, Strings.no_one_nearby_desc, 'error')
        return
    end
    local playerList = {}
    for i = 1, #closestPlayers do
        playerList[#playerList + 1] = {
            id = GetPlayerServerId(closestPlayers[i])
        }
    end
    local nearbyPlayers = lib.callback.await('wasabi_crutch:getPlayerData', 100, playerList)
    local Options = {}
    for _, v in pairs(nearbyPlayers) do
        Options[#Options + 1] = {
            icon = 'user',
            label = v.name,
            description = Strings.player_id .. ' ' .. v.id,
            args = { id = v.id }
        }
    end
    lib.registerMenu({
        id = 'give_crutch_menu',
        title = Strings.select_patient,
        position = Config.menuPosition,
        options = Options
    }, function(selected, scrollIndex, args)
        if selected then
            setCrutchTime(args.id, true)
        end
    end)
    lib.showMenu('give_crutch_menu')
end

OpenChairMenu = function(item)
    local coords = GetEntityCoords(cache.ped)
    local closestPlayers = wsb.getNearbyPlayers(vector3(coords.x, coords.y, coords.z), 10.0, false)
    if #closestPlayers < 1 then
        TriggerEvent('wasabi_bridge:notify', Strings.no_one_nearby, Strings.no_one_nearby_desc, 'error')
        return
    end
    local playerList = {}
    for i = 1, #closestPlayers do
        playerList[#playerList + 1] = {
            id = GetPlayerServerId(closestPlayers[i])
        }
    end
    local nearbyPlayers = lib.callback.await('wasabi_crutch:getPlayerData', 100, playerList)
    local Options = {}
    for _, v in pairs(nearbyPlayers) do
        Options[#Options + 1] = {
            icon = 'user',
            label = v.name,
            description = Strings.player_id .. ' ' .. v.id,
            args = { id = v.id }
        }
    end
    lib.registerMenu({
        id = 'give_chair_menu',
        title = Strings.select_patient,
        position = Config.menuPosition,
        options = Options
    }, function(selected, scrollIndex, args)
        if selected then
            setChairTime(args.id, true)
        end
    end)
    lib.showMenu('give_chair_menu')
end

OpenCrutchRemoveMenu = function(item)
    local coords = GetEntityCoords(cache.ped)
    local closestPlayers = wsb.getNearbyPlayers(vector3(coords.x, coords.y, coords.z), 10.0, false)
    if #closestPlayers < 1 then
        TriggerEvent('wasabi_bridge:notify', Strings.no_one_nearby, Strings.no_one_nearby_desc, 'error')
        return
    end
    local playerList = {}
    for i = 1, #closestPlayers do
        playerList[#playerList + 1] = {
            id = GetPlayerServerId(closestPlayers[i])
        }
    end
    local nearbyPlayers = lib.callback.await('wasabi_crutch:getPlayerData', 100, playerList)
    local Options = {}
    for _, v in pairs(nearbyPlayers) do
        Options[#Options + 1] = {
            icon = 'user',
            label = v.name,
            description = Strings.player_id .. ' ' .. v.id,
            args = { id = v.id }
        }
    end
    lib.registerMenu({
        id = 'give_crutch_menu',
        title = Strings.select_patient,
        position = Config.menuPosition,
        options = Options
    }, function(selected, scrollIndex, args)
        if selected then
            RemoveCrutch(args.id)
        end
    end)
    lib.showMenu('give_crutch_menu')
end

OpenChairRemoveMenu = function(item)
    local coords = GetEntityCoords(cache.ped)
    local closestPlayers = wsb.getNearbyPlayers(vector3(coords.x, coords.y, coords.z), 10.0, false)
    if #closestPlayers < 1 then
        TriggerEvent('wasabi_bridge:notify', Strings.no_one_nearby, Strings.no_one_nearby_desc, 'error')
        return
    end
    local playerList = {}
    for i = 1, #closestPlayers do
        playerList[#playerList + 1] = {
            id = GetPlayerServerId(closestPlayers[i])
        }
    end
    local nearbyPlayers = lib.callback.await('wasabi_crutch:getPlayerData', 100, playerList)
    local Options = {}
    for _, v in pairs(nearbyPlayers) do
        Options[#Options + 1] = {
            icon = 'user',
            label = v.name,
            description = Strings.player_id .. ' ' .. v.id,
            args = { id = v.id }
        }
    end
    lib.registerMenu({
        id = 'give_chair_menu',
        title = Strings.select_patient,
        position = Config.menuPosition,
        options = Options
    }, function(selected, scrollIndex, args)
        if selected then
            RemoveChair(args.id)
        end
    end)
    lib.showMenu('give_chair_menu')
end

RemoveCrutch = function(target)
    TriggerServerEvent('wasabi_crutch:updateCrutch', false, target)
end

SetCrutchTime = function(target, amount)
    TriggerServerEvent('wasabi_crutch:giveCrutch', target, amount)
end

RemoveChair = function(target)
    TriggerServerEvent('wasabi_crutch:updateChair', false, target)
end

SetChairTime = function(target, amount)
    TriggerServerEvent('wasabi_crutch:giveChair', target, amount)
end

exports('IsWheelchairActive', function()
    return IsWheelchairActive
end)

exports('IsCrutchActive', function()
    return IsCrutchActive
end)

--Exports
exports('OpenCrutchMenu', OpenCrutchMenu)
exports('OpenCrutchRemoveMenu', OpenCrutchRemoveMenu)
exports('RemoveCrutch', RemoveCrutch)
exports('SetCrutchTime', SetCrutchTime)

exports('OpenChairMenu', OpenChairMenu)
exports('OpenChairRemoveMenu', OpenChairRemoveMenu)
exports('RemoveChair', RemoveChair)
exports('SetChairTime', SetChairTime)
