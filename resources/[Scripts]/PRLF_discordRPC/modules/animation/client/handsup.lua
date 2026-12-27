local dict = "missminuteman_1ig_2"
local anim = "handsup_base"
local handsUp = false
local canHandsUp = true

RegisterCommand('leverLesMains', function()
    if not canHandsUp then return end

    local ped = PlayerPedId()

    if not IsPedInAnyVehicle(ped, false)
    and not IsPedFalling(ped)
    and not IsPedRagdoll(ped) then

        if not IsEntityPlayingAnim(ped, dict, anim, 3) then
            LoadAnimDict(dict)

            TaskPlayAnim(ped, dict, anim, 2.5, 2.5, -1, 49, 0, false, false, false)
            handsUp = true
        else
            ClearPedSecondaryTask(ped)
            handsUp = false
        end
    end
end)

RegisterKeyMapping('leverLesMains', "Lever / baisser les mains", 'keyboard', "X")

exports('SetHandsUpEnabled', function(state)
    canHandsUp = state

    if not state and handsUp then
        ClearPedSecondaryTask(PlayerPedId())
        handsUp = false
    end
end)
