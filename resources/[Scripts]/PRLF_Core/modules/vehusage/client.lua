-- ParislifeRP : PRLF_Core > module vehusage : signale au serveur quand le joueur conduit un véhicule (une fois par véhicule)
local lastVeh = 0

CreateThread(function()
    while true do
        Wait(3000)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            if veh ~= lastVeh then
                lastVeh = veh
                TriggerServerEvent('PRLF_Core:vehusage:conduit', GetEntityModel(veh))
            end
        elseif veh == 0 then
            lastVeh = 0
        end
    end
end)
