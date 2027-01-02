-- PRLF_ZoneTools : partie client de /tpc (voir tpc.lua)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/tpc', 'Se téléporter à des coordonnées (staff)', {
        { name = 'x y z', help = 'ex. 224.01 -811.21 30.56 (Z facultatif)' },
    })
end)

RegisterNetEvent('prlf_tpc:go', function(x, y, z)
    if GetInvokingResource() then return end -- uniquement envoyé par le serveur
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    local ent = (veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped) and veh or ped

    local targetZ = z or 1000.0
    RequestCollisionAtCoord(x, y, targetZ)
    SetEntityCoordsNoOffset(ent, x, y, targetZ, false, false, false)
    FreezeEntityPosition(ent, true)

    local t = GetGameTimer()
    while not HasCollisionLoadedAroundEntity(ent) and GetGameTimer() - t < 3000 do
        RequestCollisionAtCoord(x, y, targetZ)
        Wait(0)
    end

    if not z then
        -- pas de Z donné : on cherche le sol
        local found, groundZ = false, 0.0
        for h = 1000.0, -100.0, -25.0 do
            SetEntityCoordsNoOffset(ent, x, y, h, false, false, false)
            Wait(0)
            found, groundZ = GetGroundZFor_3dCoord(x, y, h, false)
            if found then break end
        end
        targetZ = found and (groundZ + 1.0) or 100.0
    end

    SetEntityCoordsNoOffset(ent, x, y, targetZ, false, false, false)
    FreezeEntityPosition(ent, false)
    ESX = ESX or exports['es_extended']:getSharedObject()
    ESX.ShowNotification(('~g~Téléporté~s~ : %.2f, %.2f, %.2f'):format(x, y, targetZ))
end)
