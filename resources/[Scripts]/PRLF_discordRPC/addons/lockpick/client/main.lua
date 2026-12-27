local isBusy = false

local function showFleeWarning()
    -- bandeau Parislife (même design que la bulle « E … » de PRLF_Core)
    PRLF_ShowBanner("Vous devez prendre la fuite le plus rapidement possible avant l'arrivée de la police !", 30000)
end

---@param veh number entity handle
---@return boolean
local function isVehicleLocked(veh)
    local lockStatus = GetVehicleDoorLockStatus(veh)
    return lockStatus == 2 or lockStatus == 3 or lockStatus == 4 or lockStatus == 7 or lockStatus == 8
end

---@param veh number entity handle
---@return table peds, number|nil driver
local function getPedsInVehicle(veh)
    local peds = {}
    local driver = nil
    local maxSeats = GetVehicleMaxNumberOfPassengers(veh)

    for seat = -1, maxSeats - 1 do
        local ped = GetPedInVehicleSeat(veh, seat)
        if ped ~= 0 and DoesEntityExist(ped) then
            peds[#peds + 1] = { ped = ped, seat = seat, isPlayer = IsPedAPlayer(ped) }
            if seat == -1 then
                driver = ped
            end
        end
    end

    return peds, driver
end

---@param veh number entity handle
---@return boolean inRange
local function isNearDriverDoor(veh)
    if not GetIsDoorValid(veh, 0) then return true end

    local boneIndex = GetEntityBoneIndexByName(veh, "door_dside_f")
    if boneIndex == -1 then return true end

    local doorCoords = GetWorldPositionOfEntityBone(veh, boneIndex)
    local playerCoords = GetEntityCoords(cache.ped)
    return #(playerCoords - doorCoords) < 2.0
end

---@param veh number entity handle
local function triggerAlarm(veh)
    if not Lockpick.Alarm.enabled then return end
    SetVehicleAlarm(veh, true)
    SetVehicleAlarmTimeLeft(veh, math.random(Lockpick.Alarm.duration.min, Lockpick.Alarm.duration.max))
    StartVehicleAlarm(veh)
end

---@param veh number entity handle
local function triggerDispatch(veh)
    if not Lockpick.Dispatch.enabled then return end

    TriggerServerEvent('ryze_lockpick:dispatch', GetEntityCoords(veh))
    showFleeWarning()
end

---@param anim table {dict, anim, flag, blendIn, blendOut}
local function playAnim(anim)
    LoadAnimDict(anim.dict)
    TaskPlayAnim(cache.ped, anim.dict, anim.anim, anim.blendIn, anim.blendOut, -1, anim.flag, 0, false, false, false)
end

---@param ped number
local function makePedFlee(ped)
    ClearPedTasks(ped)
    ClearPedSecondaryTask(ped)
    SetPedFleeAttributes(ped, 0, false)
    TaskReactAndFleePed(ped, cache.ped)
    TaskSmartFleePed(ped, cache.ped, 100.0, -1, false, false)
    ResetPedLastVehicle(ped)
end

---@return boolean
local function startHotwiring()
    local cfg = Lockpick.Hotwiring
    local anim = Lockpick.Animations.hotwiring

    for attempt = 1, cfg.maxAttempts do
        local isLastAttempt = attempt == cfg.maxAttempts
        local chance = isLastAttempt or (math.random(100) <= cfg.successChance)

        local completed = lib.progressBar({
            duration = math.random(cfg.duration.min, cfg.duration.max),
            label = ('Faire les fils... (%d/%d)'):format(attempt, cfg.maxAttempts),
            useWhileDead = false,
            canCancel = true,
            disable = {
                move = true,
                car = true,
                combat = true,
                sprint = true,
            },
            anim = {
                dict = anim.dict,
                clip = anim.anim,
                flag = anim.flag,
                blendIn = anim.blendIn,
                blendOut = anim.blendOut,
            },
        })

        if not completed then
            return false
        end

        if chance then
            return true
        end

        ESX.ShowNotification(('Tentative %d échouée...'):format(attempt))
    end

    return false
end

RegisterNetEvent('ryze_lockpick:useLockpick', function()
    if isBusy then
        TriggerServerEvent('ryze_lockpick:finished')
        return
    end

    local coords = GetEntityCoords(cache.ped)
    local veh = lib.getClosestVehicle(coords, Lockpick.Radius, true)

    if not veh then
        ESX.ShowNotification("Aucun véhicule à proximité.")
        TriggerServerEvent('ryze_lockpick:finished')
        return
    end

    if GetEntitySpeed(veh) > 5.0 then
        ESX.ShowNotification("Le véhicule bouge trop vite.")
        TriggerServerEvent('ryze_lockpick:finished')
        return
    end

    if not isVehicleLocked(veh) then
        ESX.ShowNotification("Ce véhicule n'est pas verrouillé.")
        TriggerServerEvent('ryze_lockpick:finished')
        return
    end

    if not isNearDriverDoor(veh) then
        ESX.ShowNotification("Rapprochez-vous de la porte conducteur.")
        TriggerServerEvent('ryze_lockpick:finished')
        return
    end

    isBusy = true

    local peds, driver = getPedsInVehicle(veh)
    local hasNpcDriver = driver and not IsPedAPlayer(driver)

    if hasNpcDriver and not IsPedFleeing(driver) then
        CreateThread(function()
            Wait(math.random(400, 1250))
            if DoesEntityExist(driver) then
                makePedFlee(driver)
            end
        end)
    end

    triggerDispatch(veh)
    TriggerServerEvent('ryze_lockpick:removeItem')

    playAnim(Lockpick.Animations.lockpick)

    local success = PRLF_SkillCheck(
        Lockpick.SkillCheck.difficulty,
        Lockpick.SkillCheck.keys
    )

    ClearPedTasks(cache.ped)

    if success then
        if Lockpick.Alarm.onLockpickSuccess then
            triggerAlarm(veh)
        end

        SetVehicleDoorsLocked(veh, 1)
        SetVehicleDoorsLockedForAllPlayers(veh, false)

        ESX.ShowNotification("Véhicule crocheté avec succès !")

        if Lockpick.Hotwiring.enabled then
            ESX.ShowNotification("Montez dans le véhicule pour faire les fils.")

            local timeout = GetGameTimer() + 15000
            while GetGameTimer() < timeout do
                if IsPedInVehicle(cache.ped, veh, false) then
                    break
                end
                Wait(100)
            end

            if IsPedInVehicle(cache.ped, veh, false) then
                SetVehicleEngineOn(veh, false, false, true)
                SetVehicleNeedsToBeHotwired(veh, true)

                local hotwireTimeout = GetGameTimer() + 15000
                local started = false

                while GetGameTimer() < hotwireTimeout do
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_VEH_DUCK~ pour faire les fils")

                    if IsControlJustPressed(0, 73) then
                        started = true
                        break
                    end

                    Wait(0)
                end

                if started then
                    if Lockpick.Alarm.onHotwiring then
                        triggerAlarm(veh)
                    end

                    local hotwireSuccess = startHotwiring()

                    if hotwireSuccess then
                        SetVehicleNeedsToBeHotwired(veh, false)
                        SetVehicleEngineOn(veh, true, true, true)
                    else
                        ESX.ShowNotification("Vous n'avez pas réussi à faire les fils.")
                    end
                end
            end
        end
    else
        if Lockpick.Alarm.onLockpickFail then
            triggerAlarm(veh)
        end

        ESX.ShowNotification("Vous n'avez pas réussi à crocheter la voiture.")
    end

    TriggerServerEvent('ryze_lockpick:finished')
    isBusy = false
end)
