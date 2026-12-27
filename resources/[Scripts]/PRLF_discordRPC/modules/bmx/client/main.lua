Core.RegisterModule("bmx", "client")

local currentBMX = nil

local function wait(ms)
    Citizen.Wait(ms or Config.wait)
end

local function spawnBMX(playerPed)
    local model = "bmx"

    LoadModel(model)
    
    local coords  = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    local spawnPos = coords + vector3(0.0, 2.0, 0.0)

    currentBMX = CreateVehicle(model, spawnPos.x, spawnPos.y, spawnPos.z, heading, true, false)
    SetModelAsNoLongerNeeded(model)

    if not (currentBMX and DoesEntityExist(currentBMX)) then
        print("[BMX] Erreur : Impossible de créer le véhicule.")
        currentBMX = nil
        return
    end

    TaskWarpPedIntoVehicle(playerPed, currentBMX, -1)
    TriggerServerEvent("bmx:removeBMX", currentBMX)

    wait()
    ESX.ShowNotification("Apparition du BMX")

    Citizen.CreateThread(function()
        local bmxRef = currentBMX

        repeat wait() until not IsPedInVehicle(playerPed, bmxRef, false)

        if DoesEntityExist(bmxRef) then
            DeleteEntity(bmxRef)
        end

        TriggerServerEvent("bmx:sortirbmx")
        ESX.ShowNotification("Suppression du BMX")

        if currentBMX == bmxRef then
            currentBMX = nil
        end
    end)
end

RegisterNetEvent('bmx:use', function()
    local playerPed = PlayerPedId()

    if IsPedInAnyVehicle(playerPed, false) then
        ESX.ShowNotification("~r~Vous devez sortir du véhicule avant d'utiliser le BMX.")
        return
    end

    if currentBMX then
        ESX.ShowNotification("Suppression du BMX")
        return
    end

    spawnBMX(playerPed)
end)