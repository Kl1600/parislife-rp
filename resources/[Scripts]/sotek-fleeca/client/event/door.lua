RegisterNetEvent("Fleeca:OpenTheFleecaDoor")
AddEventHandler("Fleeca:OpenTheFleecaDoor", function(door, hash)
    OpenTheDoor(door, hash)
end)

RegisterNetEvent("Fleeca:LockDoorFleecaSync")
AddEventHandler("Fleeca:LockDoorFleecaSync", function(data, bool)
    local obj = GetClosestObjectOfType(data.anim.firstDoor[1].x, data.anim.firstDoor[1].y, data.anim.firstDoor[1].z, 5.0
        , -1591004109, false, false, false)
    FreezeEntityPosition(obj, bool)
end)


RegisterNetEvent("Fleeca:DisableGrabFleeca")
AddEventHandler('Fleeca:DisableGrabFleeca', function(key, trolleyKey)
    print(key, trolleyKey)
    Fleeca.Main[key].trolley[trolleyKey].loot = true
end)

RegisterNetEvent("Fleeca:FleecaDone")
AddEventHandler('Fleeca:FleecaDone', function(key)
    Fleeca.Main[key].done = true
    Modules.UI.RealWait(Fleeca.TimeRestart * (60 * 1000))
    if DoesEntityExist(Trolley1) then
        DeleteEntity(Trolley1)
    end
    if DoesEntityExist(Trolley2) then
        DeleteEntity(Trolley2)
    end
    if DoesEntityExist(Trolley3) then
        DeleteEntity(Trolley3)
    end
    Fleeca.Main[key].done = false
end)


AddEventHandler('onResourceStop', function(resourceName)

    if (GetCurrentResourceName() == resourceName) then
        if DoesEntityExist(Trolley1) then
            DeleteEntity(Trolley1)
        end
        if DoesEntityExist(Trolley2) then
            DeleteEntity(Trolley2)
        end
        if DoesEntityExist(Trolley3) then
            DeleteEntity(Trolley3)
        end
    end
end)

