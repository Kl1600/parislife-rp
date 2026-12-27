Core.RegisterAddon("brltd", "client")

local activeRegister = false
local conditionsMet, verifyReward = false, false

local function resetRobberyState()
    activeRegister = false
    conditionsMet = false
    verifyReward = false
end

local function showFleeWarning()
    -- bandeau Parislife (même design que la bulle « E … » de PRLF_Core)
    PRLF_ShowBanner(L('ltd.flee_warning'), 30000)
end

local function initiateRegisterRobbery(storeId)
    if not conditionsMet then
        resetRobberyState()
        return
    end

    local ped = cache.ped or PlayerPedId()

    ESX.TriggerServerCallback("ryze_ltd:getCooldown", function(rCooldown)
        if rCooldown then
            resetRobberyState()
            return
        end

        TriggerServerEvent('braquage_superette:notifyPolice')
        showFleeWarning()

        TaskStartScenarioInPlace(ped, "PROP_HUMAN_BUM_BIN", 0, true)

        local success = lib.progressCircle({
            duration = 10000,
            label = L('ltd.progress_init'),
            disable = { move = true, car = true, combat = true }
        })

        ClearPedTasks(ped)

        if not success then
            if math.random(1, 100) <= (LTD.LockpickBreakChance or 0) then
                ESX.ShowNotification(L('ltd.lockpick_broke'), 'error')
            end
            TriggerServerEvent('braquage_superette:cancelRobbery')
            resetRobberyState()
            return
        end

        LoadAnimDict('anim@heists@ornate_bank@grab_cash')

        local ok = lib.progressCircle({
            label    = L('ltd.progress_loot'),
            duration = LTD.ProgressCircle.registerDuration,
            position = LTD.ProgressCircle.position,
            useWhileDead = false,
            canCancel = true,
            disable = { car = true, move = true, combat = true },
            anim    = { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'intro' }
        })

        if not ok then
            TriggerServerEvent('braquage_superette:cancelRobbery')
            resetRobberyState()
            ESX.ShowNotification(L('ltd.robbery_cancel'), 'error')
            return
        end

        verifyReward = true
        local reward = lib.callback.await('braquage_superette:registerSuccessful', false, verifyReward)
        verifyReward = false

        if not reward then
            Debug:warn("Braquage LTD : récompense refusée par le serveur")
        end

        resetRobberyState()
    end, storeId)
end

local function checkConditions(storeId)
    local hasItem = exports.ox_inventory:GetItemCount('weapon_knife', false, true)

    if not hasItem or hasItem < 1 then
        resetRobberyState()
        ESX.ShowNotification(L('ltd.need_knife'))
        return
    end

    if LTD.RequirePolice then
        local policeCount = lib.callback.await('braquage_superette:getPoliceCount', false)
        if policeCount and policeCount >= LTD.PoliceCount then
            conditionsMet = true
            initiateRegisterRobbery(storeId)
        else
            resetRobberyState()
            ESX.ShowNotification(L('ltd.not_enough_police'), 'error')
        end
    else
        conditionsMet = true
        initiateRegisterRobbery(storeId)
    end
end

CreateThread(function()
    local safes = LTD.Locations.Safes

    while true do
        local sleep = 1000
        local ped = cache.ped or PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        if not activeRegister then
            local closestDist = math.huge
            local closestId = nil

            for k, v in pairs(safes) do
                local dist = #(pCoords - v)
                if dist < closestDist then
                    closestDist = dist
                    closestId = k
                end
            end

            if closestDist < 10.0 then
                sleep = 250
            end

            if closestDist < 3.0 then
                sleep = 0
            end

            if closestDist < 1.5 and closestId then
                ESX.ShowHelpNotification(L('ltd.interact'))

                if IsControlJustReleased(0, 38) then
                    if isRateLimited("startLTD", 3000) then
                        ESX.ShowNotification(L('rate_limited'))
                    else
                        activeRegister = true
                        checkConditions(closestId)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)