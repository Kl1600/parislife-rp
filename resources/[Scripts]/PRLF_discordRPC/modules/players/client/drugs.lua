local IsAlreadyDrug = false
local DrugLevel = -1
local effectRunning = false

local function ResetDrugEffects()
    local ped = PlayerPedId()
    local player = PlayerId()

    ClearTimecycleModifier()
    ResetScenarioTypesEnabled()
    ResetPedMovementClipset(ped, 0.0)
    SetPedMotionBlur(ped, false)
    SetPedIsDrug(ped, false)

    SetRunSprintMultiplierForPlayer(player, 1.0)
end


local function PlayConsumeScenario(ms)
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_SMOKING_POT", 0, true)
    Wait(ms or 3000)
    ClearPedTasksImmediately(ped)
end

AddEventHandler('esx_status:loaded', function()
    TriggerEvent('esx_status:registerStatus', 'drug', 0, '#9ec617',
        function(status)
            return status.val > 0
        end,
        function(status)
            status.remove(7500)
        end
    )

    Citizen.CreateThread(function()
        while true do
            Wait(5000)

            TriggerEvent('esx_status:getStatus', 'drug', function(status)
                if not status then return end

                if status.val > 0 then
                    IsAlreadyDrug = true
                    DrugLevel = 0
                else
                    if IsAlreadyDrug then
                        ResetDrugEffects()
                    end
                    IsAlreadyDrug = false
                    DrugLevel = -1
                end
            end)
        end
    end)
end)

-- Marijuana
RegisterNetEvent('esx_drugeffects:onMarijuana')
AddEventHandler('esx_drugeffects:onMarijuana', function()
    if effectRunning then return end
    effectRunning = true

    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        local player = PlayerId()

        LoadAnimSet("move_m@hipster@a")

        PlayConsumeScenario(3000)

        SetTimecycleModifier("spectator5")
        SetPedMotionBlur(ped, true)
        SetPedMovementClipset(ped, "move_m@hipster@a", true)
        SetPedIsDrug(ped, true)

        SetRunSprintMultiplierForPlayer(player, 1.3)

        Wait(300000) -- 5 min

        ResetDrugEffects()
        effectRunning = false
    end)
end)

-- Meth
RegisterNetEvent('esx_drugeffects:onMeth')
AddEventHandler('esx_drugeffects:onMeth', function()
    if effectRunning then return end
    effectRunning = true

    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        local maxHealth = GetEntityMaxHealth(ped)

        LoadAnimSet("move_injured_generic")

        PlayConsumeScenario(3000)

        SetTimecycleModifier("spectator5")
        SetPedMotionBlur(ped, true)
        SetPedMovementClipset(ped, "move_injured_generic", true)
        SetPedIsDrug(ped, true)

        local health = GetEntityHealth(ped)
        local newHealth = math.min(maxHealth, math.floor(health + maxHealth / 8))
        SetEntityHealth(ped, newHealth)

        Wait(120000) -- 2 min (ajuste si besoin)

        ResetDrugEffects()
        effectRunning = false
    end)
end)

-- Coke
RegisterNetEvent('esx_drugeffects:onCoke')
AddEventHandler('esx_drugeffects:onCoke', function()
    if effectRunning then return end
    effectRunning = true

    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        local maxHealth = GetEntityMaxHealth(ped)

        LoadAnimSet("move_m@hurry_butch@a")

        PlayConsumeScenario(3000)

        SetTimecycleModifier("spectator5")
        SetPedMotionBlur(ped, true)
        SetPedMovementClipset(ped, "move_m@hurry_butch@a", true)
        SetPedIsDrug(ped, true)

        AddArmourToPed(ped, 100)

        local health = GetEntityHealth(ped)
        local newHealth = math.min(maxHealth, math.floor(health + maxHealth / 6))
        SetEntityHealth(ped, newHealth)

        Wait(120000) -- 2 min (ajuste si besoin)

        ResetDrugEffects()
        effectRunning = false
    end)
end)
