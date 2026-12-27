RegisterCommand('crossarms', function()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) and not IsPedFalling(ped) then
        local dict = "anim@amb@nightclub@peds@"
        if not IsEntityPlayingAnim(ped, dict, "rcmme_amanda1_stand_loop_cop", 3) then
            LoadAnimDict(dict)
            TaskPlayAnim(ped, dict, "rcmme_amanda1_stand_loop_cop", 2.5, 2.5, -1, 50, 0, false, false, false)
        else
            StopAnimTask(ped, dict, "rcmme_amanda1_stand_loop_cop", -2.5)
            RemoveAnimDict(dict)
        end
    end
end)

RegisterKeyMapping('crossarms', "Croiser les bras", 'keyboard', "G")
