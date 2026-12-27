lib.onCache('vehicle', function(vehicle)
    if not vehicle then return end

    local vehicleClass = GetVehicleClass(vehicle)
    if vehicleClass ~= 8 then return end 

    CreateThread(function()
        while cache.vehicle == vehicle do 
            DisableControlAction(0, 345, true)
            Wait(0)
        end
    end)
end)