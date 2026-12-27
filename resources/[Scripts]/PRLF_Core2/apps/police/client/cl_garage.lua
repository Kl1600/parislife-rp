local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
local lastSpawnedServiceVeh = nil

function CreateVehicleButton(label, modelName, coords, data)
    RageUI.Button(label, nil, { RightLabel = "→" }, true, {
        onSelected = function()
        local model = type(modelName) == "string" and GetHashKey(modelName) or modelName

        RequestModel(model)
        while not HasModelLoaded(model) do Citizen.Wait(10) end

        local spawnC = coords or vector4(65.5792, -391.1559, 38.0281, 250.5264)
        local vehicle = CreateVehicle(model, spawnC.x, spawnC.y, spawnC.z, spawnC.w, true, false)

        local vehNetId = NetworkGetNetworkIdFromEntity(vehicle)
        SetNetworkIdCanMigrate(vehNetId, true)
        SetVehicleModKit(vehicle, 0)

        SetVehicleEngineOn(vehicle, true, true, false)
        SetVehicleFuelLevel(vehicle, 100.0)         -- Plein d'essence
        SetVehicleOilLevel(vehicle, 100.0)          -- Niveau d'huile max
        SetVehicleDirtLevel(vehicle, 0.0)           -- Véhicule propre
        SetVehicleEngineHealth(vehicle, 1000.0)     -- Moteur en parfait état
        SetVehicleBodyHealth(vehicle, 1000.0)       -- Carrosserie en parfait état
        SetVehiclePetrolTankHealth(vehicle, 1000.0) -- Réservoir en parfait état
        SetVehicleFixed(vehicle)                    -- Répare le véhicule
        SetVehicleDeformationFixed(vehicle)         -- Répare les déformations

        -- Installation des meilleures pièces
        for _, modIndex in ipairs({ 11, 12, 13, 15 }) do
            local maxMod = GetNumVehicleMods(vehicle, modIndex)
            if maxMod > 0 then
                SetVehicleMod(vehicle, modIndex, maxMod - 1, false)
            end
        end
        ToggleVehicleMod(vehicle, 18, true) -- Turbo ON

        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)

        if data then
            if data.livery then
                SetVehicleMod(vehicle, 48, data.livery, false)
            end
            if data.color and data.color.primary and data.color.secondary then
                SetVehicleColours(vehicle, data.color.primary, data.color.secondary)
            end
        end

        PoliceNotify("~g~Véhicule de service sortie avec succès.")

        lastSpawnedServiceVeh = vehicle
        TriggerServerEvent('ryze_police:newPoliceVehicle', modelName)
        end
    })
end

local function handleMarker(pos, message, action)
    local playerCoords = GetEntityCoords(PlayerPedId(), false)
    local dist = #(playerCoords - pos)
    if dist <= 15.0 then
        PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.4)
        if dist <= 2.0 then
            PRLF_HelpPrompt(message, pos)
            if IsControlJustReleased(1, 51) then
                action()
            end
        end
        return true
    end
    return false
end

function GaragePolice()
    local openCoords = GetEntityCoords(PlayerPedId())
    local jobConfig = {}
    local vehicleData = {}
    if ESX and ESX.PlayerData and ESX.PlayerData.job then
        local playerJob = ESX.PlayerData.job.name
        jobConfig = Config.Jobs[playerJob]
        if jobConfig and jobConfig.garage and jobConfig.garage.Vehicle then
            vehicleData = jobConfig.garage.Vehicle
        end
    end
    local RyzeGarage = RageUI.CreateMenu(jobConfig.LabelJob, "Menu")
    RyzeGarage:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(RyzeGarage, not RageUI.Visible(RyzeGarage))
    while RyzeGarage do
        Citizen.Wait(0)
        local distance = #(openCoords - GetEntityCoords(PlayerPedId()))
        if distance > 5.0 then
            RyzeGarage = RMenu:DeleteType("RyzeGarage", true)
            RageUI.CloseAll()
        end
        RageUI.IsVisible(RyzeGarage, function()
            for i = 1, #vehicleData do
                local menuData = vehicleData[i]
                if menuData and menuData.section then
                    RageUI.Separator(menuData.section)
                end
                if menuData and menuData.entries then
                    for k, v in pairs(menuData.entries) do
                        CreateVehicleButton(v.label, v.id, v.pos, v.data or {})
                    end
                end
            end
        end)
        if not RageUI.Visible(RyzeGarage) then
            RyzeGarage = RMenu:DeleteType("RyzeGarage", true)
        end
    end
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500
        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.garage and jobConfig.garage.Menu then
                for _, pos in ipairs(jobConfig.garage.Menu) do
                    if handleMarker(pos, "Appuyez sur [~o~E~w~] pour sortir une voiture", GaragePolice) then
                        waitTime = 0
                    end
                end
            end
        end
        Citizen.Wait(waitTime)
    end
end)

local function returnVehicle()
    DoScreenFadeOut(1000)
    Citizen.Wait(1000)
    DoScreenFadeIn(1000)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    if IsPedInAnyVehicle(playerPed, true) then
        ESX.Game.DeleteVehicle(vehicle)
        PoliceNotify("~g~Le Véhicule a été rangé dans le garage.")
    end
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500
        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.garage and jobConfig.garage.Rentrer and IsPedInAnyVehicle(PlayerPedId(), false) then
                for _, pos in ipairs(jobConfig.garage.Rentrer) do
                    if handleMarker(pos, "Appuyez sur [~r~E~w~] pour ranger ton véhicule", returnVehicle) then
                        waitTime = 0
                    end
                end
            end
        end
        Citizen.Wait(waitTime)
    end
end)

RegisterNetEvent('ryze_police:applyServicePlate')
AddEventHandler('ryze_police:applyServicePlate', function(serverPlate, expectedModel)
    if lastSpawnedServiceVeh and DoesEntityExist(lastSpawnedServiceVeh) then
        local expectedHash = GetHashKey(expectedModel)
        local actualHash = GetEntityModel(lastSpawnedServiceVeh)

        if actualHash == expectedHash then
            SetVehicleNumberPlateText(lastSpawnedServiceVeh, serverPlate)
        else
            DeleteVehicle(lastSpawnedServiceVeh)
            PoliceNotify("~r~Erreur : véhicule invalide.")
        end
    end
    lastSpawnedServiceVeh = nil
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
