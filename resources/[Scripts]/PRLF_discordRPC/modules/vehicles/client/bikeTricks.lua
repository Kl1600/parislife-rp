
local minimumSpeed = 10 -- km/h
local groundHeight = 2.5
local vehicleClass = 8 -- 8 = Motorcycles (toutes les motos, vanilla + customs)

local tricks = {
    [1] = {label = 'Figure Moto: Surf', duration = 2700, dict = 'rcmextreme2atv', anim = 'idle_e', flag = 35, flag2 = 4127},
    [2] = {label = 'Figure Moto: Nac-Nac Gauche', duration = 4500, dict = 'rcmextreme2atv', anim = 'idle_b', flag = 35, flag2 = 4127},
    [3] = {label = 'Figure Moto: Nac-Nac Droite', duration = 3500, dict = 'rcmextreme2atv', anim = 'idle_c', flag = 35, flag2 = 4127},
    [4] = {label = 'Figure Moto: Lazy Boy', duration = 4790, dict = 'rcmextreme2atv', anim = 'idle_a', flag = 35, flag2 = 4127},
    [5] = {label = 'Figure Moto: Gauche-Droite', duration = 5300, dict = 'rcmextreme2atv', anim = 'idle_d', flag = 35, flag2 = 4127},
    [6] = {label = 'Figure Moto: Air Shagging', duration = 3500, dict = 'anim@mp_player_intcelebrationmale@air_shagging', anim = 'air_shagging', flag = 48, flag2 = 4127},
    [7] = {label = 'Figure Moto: Superman', duration = 0, dict = 'skydive@freefall', anim = 'free_back', flag = 35, flag2 = 4127},
    [8] = {label = 'Figure Moto: Célébration', duration = 4500, dict = 'mini@racing@bike@', anim = 'celebrate_c', flag = 35, flag2 = 4127}
}
local lastAnimId = 1

local function PlayTrick(dict, anim, flag, flag2, vehicle, duration)
    lib.requestAnimDict(dict)
    local pPed = cache.ped
    local animId = math.random(1, 500)
    lastAnimId = animId
    if anim == 'free_back' then
        if not IsEntityInAir(vehicle) then
            ESX.ShowNotification("Vous devez ~y~être en l'air~w~ pour faire ce trick !")
            return
        end
        TaskPlayAnim(pPed, dict, anim, 8.0, -8.0, -1, flag, 0.0, false, flag2, false)
        CreateThread(function()
            while true do
                Wait(50)
                if GetEntityHeightAboveGround(vehicle) < groundHeight or not IsPedInAnyVehicle(cache.ped) then
                    ClearPedSecondaryTask(cache.ped)
                    break
                end
            end
        end)
    else
        TaskPlayAnim(pPed, dict, anim, 8.0, -8.0, -1, flag, 0.0, false, flag2, false)
        CreateThread(function()
            Wait(duration)
            if IsEntityPlayingAnim(cache.ped, dict, anim, 3) and animId == lastAnimId then
                ClearPedSecondaryTask(cache.ped)
            end
        end)
    end
end


CreateThread(function()
    for index, trick in pairs(tricks) do
        RegisterCommand('btrick' .. index, function()
            local vehicle = GetVehiclePedIsUsing(cache.ped)
            if GetVehicleClass(vehicle) == vehicleClass and (GetEntitySpeed(vehicle) * 3.6) > minimumSpeed then 
                PlayTrick(trick.dict, trick.anim, trick.flag, trick.flag2, vehicle, trick.duration)
            end
        end)
        RegisterKeyMapping('btrick' .. index, trick.label, 'keyboard', '')
    end
end)

RegisterCommand('btrickStand', function()
    local pPed = cache.ped
    local dict = 'veh@bike@dirt@front@base'

    if IsEntityPlayingAnim(pPed, dict, 'sit_high', 3) then
        ClearPedSecondaryTask(pPed)
        return
    end
    
    local vehicle = GetVehiclePedIsUsing(pPed)
    if GetVehicleClass(vehicle) == vehicleClass then 
        lib.requestAnimDict(dict)
        TaskPlayAnim(pPed, dict, 'sit_high', 8.0, -8.0, -1, 35, 0.0, false, 0, false)
    end
end)

RegisterKeyMapping('btrickStand', 'Figure Moto: Debout', 'keyboard', '')

RegisterCommand("ogreojigjiore", function()
    lib.requestAnimDict("pbvehcar6r@animations")
    while not lib.hasAnimDictLoaded("pbvehcar6r@animations") do
        Wait(10)
    end
    TaskPlayAnim(cache.ped, "pbvehcar6r@animations", "pbvehcar6rclip", 8.0, -8.0, -1, 35, 0.0, false, false, false)
end)