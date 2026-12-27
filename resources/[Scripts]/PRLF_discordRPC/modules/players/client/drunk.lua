local IsAlreadyDrunk = false
local DrunkLevel = -1
local IsAnimated = false

-- Appliquer les effets d'alcool
local function Drunk(level, start)
    local ped = PlayerPedId()

    if start then
        DoScreenFadeOut(800)
        Wait(1000)
    end

    local animSet = ({
        [0] = "move_m@drunk@slightlydrunk",
        [1] = "move_m@drunk@moderatedrunk",
        [2] = "move_m@drunk@verydrunk"
    })[level] or "move_m@drunk@slightlydrunk"

    LoadAnimSet(animSet)

    SetPedMovementClipset(ped, animSet, true)
    SetTimecycleModifier("spectator5")
    SetPedMotionBlur(ped, true)
    SetPedIsDrunk(ped, true)

    if start then
        DoScreenFadeIn(800)
    end
end

-- Retour à la réalité
local function Reality()
    local ped = PlayerPedId()

    DoScreenFadeOut(800)
    Wait(1000)

    ClearTimecycleModifier()
    ResetScenarioTypesEnabled()
    ResetPedMovementClipset(ped, 0.0)
    SetPedIsDrunk(ped, false)
    SetPedMotionBlur(ped, false)

    DoScreenFadeIn(800)
end

AddEventHandler('esx_status:loaded', function()
    TriggerEvent('esx_status:registerStatus', 'drunk', 0, '#8F15A5',
        function(status)
            return status.val > 0
        end,
        function(status)
            status.remove(7500) -- 1500 * 5
        end
    )

    Citizen.CreateThread(function()
        while true do
            local sleep = 10000 

            TriggerEvent('esx_status:getStatus', 'drunk', function(status)
                if status and status.val > 0 then
                    sleep = 5000

                    local start = not IsAlreadyDrunk
                    local level

                    if status.val <= 250000 then
                        level = 0
                    elseif status.val <= 500000 then
                        level = 1
                    else
                        level = 2
                    end

                    if level ~= DrunkLevel then
                        Drunk(level, start)
                    end

                    IsAlreadyDrunk = true
                    DrunkLevel = level
                else
                    if IsAlreadyDrunk then
                        Reality()
                    end
                    IsAlreadyDrunk = false
                    DrunkLevel = -1
                end
            end)

            Wait(sleep)
        end
    end)
end)

-- Animation de boire
RegisterNetEvent('esx_optionalneeds:onDrink')
AddEventHandler('esx_optionalneeds:onDrink', function()
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_DRINKING", 0, true)
    Wait(3000)
    ClearPedTasksImmediately(ped)
end)

-- Whisky: prop NON networked (important pour entityCreating)
RegisterNetEvent('esx_basicneeds:onDrinkWhisky')
AddEventHandler('esx_basicneeds:onDrinkWhisky', function(prop_name)
    if IsAnimated then return end
    IsAnimated = true

    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        prop_name = prop_name or 'prop_cs_whiskey_bottle'

        local coords = GetEntityCoords(ped)

        -- IMPORTANT: false,false,false => local, pas networked
        local prop = CreateObject(GetHashKey(prop_name), coords.x, coords.y, coords.z + 0.2, false, false, false)

        AttachEntityToEntity(
            prop, ped, GetPedBoneIndex(ped, 28422),
            0.008, -0.02, -0.2,
            90.0, 270.0, 90.0,
            true, true, false, true, 1, true
        )

        local dict = 'amb@code_human_wander_drinking@beer@male@base'
        LoadAnimDict(dict)

        TaskPlayAnim(ped, dict, 'static', 1.0, -1.0, 2000, 0, 1, true, true, true)

        Wait(3000)

        ClearPedSecondaryTask(ped)
        DeleteEntity(prop)

        IsAnimated = false
    end)
end)