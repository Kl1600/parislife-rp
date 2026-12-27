if not PRLF_Core.IsEnabled("garage") then return end

ESX = exports["es_extended"]:getSharedObject()
ESX.PlayerData = ESX.PlayerData or {}

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(500)
    end
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
    end
end)

local function HasJob(garage)
    if not ESX.PlayerData.job then return false end
    local jobName = ESX.PlayerData.job.name
    if type(garage.job) == "table" then
        for _, j in ipairs(garage.job) do
            if jobName == j then return true end
        end
        return false
    end
    return jobName == garage.job
end

local function GetStorePositions(garage)
    if garage.storePos == nil then return {} end
    if type(garage.storePos) == "table" and garage.storePos[1] then
        if type(garage.storePos[1]) == "number" then
            return { garage.storePos }
        else
            return garage.storePos
        end
    end
    return { garage.storePos }
end

local function EnumerateObjects()
    return coroutine.wrap(function()
        local handle, object = FindFirstObject()
        if not handle or handle == -1 then return end
        local success
        repeat
            coroutine.yield(object)
            success, object = FindNextObject(handle)
        until not success
        EndFindObject(handle)
    end)
end

local function DeleteNearbyStretchers()
    local stretcherModel = GetHashKey("wasabi_stretcher")
    local playerCoords = GetEntityCoords(PlayerPedId())
    for object in EnumerateObjects() do
        if GetEntityModel(object) == stretcherModel then
            local objectCoords = GetEntityCoords(object)
            if #(playerCoords - objectCoords) <= 10.0 then
                DeleteEntity(object)
            end
        end
    end
end

local function ApplyMaxPerformance(vehicle)
    SetVehicleModKit(vehicle, 0)
    local max11 = GetNumVehicleMods(vehicle, 11)
    SetVehicleMod(vehicle, 11, max11 - 1, false)
    local max12 = GetNumVehicleMods(vehicle, 12)
    SetVehicleMod(vehicle, 12, max12 - 1, false)
    local max13 = GetNumVehicleMods(vehicle, 13)
    SetVehicleMod(vehicle, 13, max13 - 1, false)
    local max15 = GetNumVehicleMods(vehicle, 15)
    SetVehicleMod(vehicle, 15, max15 - 1, false)
    ToggleVehicleMod(vehicle, 18, true)
end

local function GenerateUniquePlate(prefix)
    prefix = prefix or "JOB"
    prefix = string.upper(string.sub(prefix, 1, 4))
    local num = math.random(1000, 9999)
    return prefix .. tostring(num)
end

local function SpawnVehicle(garage, vehData)
    local modelName = vehData.model
    local model = GetHashKey(modelName)

    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        PRLF_Core.Notify("Modèle invalide : " .. tostring(modelName))
        return
    end

    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(500)
    end

    local s = vehData.spawn or garage.spawnPoint

    local vehicle = CreateVehicle(model, s.x, s.y, s.z, s.w, true, false)
    if not DoesEntityExist(vehicle) then
        PRLF_Core.Notify("Impossible de créer le véhicule.")
        SetModelAsNoLongerNeeded(model)
        return
    end

    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleOnGroundProperly(vehicle)

    -- Plaque (priorité : véhicule > uniquePlate > default)
    if vehData.plate then
        SetVehicleNumberPlateText(vehicle, vehData.plate)
    elseif garage.uniquePlate then
        local plate = GenerateUniquePlate(garage.uniquePlate)
        SetVehicleNumberPlateText(vehicle, plate)
    end

    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)

    Wait(100)
    SetVehicleModKit(vehicle, 0)

    SetVehicleExtra(vehicle, 9, true)

    if vehData.livery then
        SetVehicleMod(vehicle, 48, vehData.livery, false)
    end

    if vehData.color and vehData.color.primary and vehData.color.secondary then
        SetVehicleColours(vehicle, vehData.color.primary, vehData.color.secondary)
    end

    if garage.isHeli then
        local vehNetId = NetworkGetNetworkIdFromEntity(vehicle)
        SetNetworkIdCanMigrate(vehNetId, true)
        ApplyMaxPerformance(vehicle)
    end

    local plate = GetVehicleNumberPlateText(vehicle)
    TriggerServerEvent('PRLF_Garage:spawnVehicle', plate, modelName)

    SetVehicleFuelLevel(vehicle, 100.0)
    SetVehicleEngineHealth(vehicle, 1000.0)
    SetVehicleEngineOn(vehicle, true, true)
    SetModelAsNoLongerNeeded(model)
end

-- ParislifeRP : bulle « E Sortir un véhicule » / « E Ranger le véhicule » au-dessus du point
-- (NUI du PRLF_Core, même design que la location)
local shownPrompt = nil
local function GaragePrompt(coords, label)
    if shownPrompt then SendNUIMessage({ action = 'hidePrompt', id = 'garage' }); shownPrompt = nil end
    PRLF_Core.DrawPill(coords + vector3(0.0, 0.0, ConfigGarage.PromptHeight or 0.6), 'E', label)
end
local function HideGaragePrompt()
    if shownPrompt then
        SendNUIMessage({ action = 'hidePrompt', id = 'garage' })
        shownPrompt = nil
    end
end
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then HideGaragePrompt() end
end)

-- Sous-titre en bas de l'écran (remplace RageUI.Text de l'ancienne version de RageUI)
local function GarageText(data)
    ClearPrints()
    BeginTextCommandPrint("STRING")
    AddTextComponentSubstringPlayerName(tostring(data.message))
    EndTextCommandPrint(data.time_display or 1, true)
end

-- =====================================================================
-- ParislifeRP : menu du garage en interface NUI (design fb-garage, à la place de RageUI)
-- =====================================================================
local garageUiOpen = nil -- garage actuellement ouvert

local CLASS_LABELS = {
    [8] = "Motos", [13] = "Vélos", [14] = "Bateaux", [15] = "Hélicoptères", [16] = "Avions",
    [10] = "Utilitaires", [11] = "Utilitaires", [12] = "Utilitaires", [20] = "Utilitaires",
    [17] = "Services", [18] = "Urgence", [19] = "Militaire",
}

local function clamp(v) return math.max(0, math.min(100, math.floor((v or 0) + 0.5))) end

local function VehicleInfo(garage, vehData, index)
    local hash = GetHashKey(vehData.model)
    local valid = false

    -- le modèle doit être chargé pour lire ses infos (indispensable pour les véhicules addon)
    if IsModelInCdimage(hash) then
        RequestModel(hash)
        local timeout = GetGameTimer() + 1500
        while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(10) end
        valid = IsModelAVehicle(hash)
    end

    local brand = ""
    if valid then
        local make = GetMakeNameFromVehicleModel(hash)
        if make and make ~= "" then
            local txt = GetLabelText(make)
            if txt and txt ~= "NULL" then brand = txt end
        end
    end

    local plate = vehData.plate
        or (garage.uniquePlate and (string.upper(string.sub(garage.uniquePlate, 1, 4)) .. " ••••"))
        or "Aléatoire"

    return {
        id       = index,
        name     = vehData.label or vehData.model,
        model    = vehData.model,
        brand    = brand,
        plate    = plate,
        owner    = garage.label,
        category = valid and (CLASS_LABELS[GetVehicleClassFromName(hash)] or "Voitures") or "Inconnu",
        seats    = valid and GetVehicleModelNumberOfSeats(hash) or "?",
        img      = vehData.img,  -- photo choisie dans la config (sinon : assets/vehicules/<modèle>.png, puis photo GTA)
        imgWeb   = (ConfigGarage.ImageUrl or "https://docs.fivem.net/vehicles/%s.webp"):format(vehData.model),
        stats    = valid and {
            speed = clamp(GetVehicleModelEstimatedMaxSpeed(hash) * 1.25),
            accel = clamp(GetVehicleModelAcceleration(hash) * 200),
            brake = clamp(GetVehicleModelMaxBraking(hash) * 100),
            susp  = clamp(GetVehicleModelMaxTraction(hash) * 25),
        } or {},
    }
    -- (le modèle reste en mémoire si le joueur le sort juste après ; libéré sinon)
end

local function CloseGarageMenu()
    if not garageUiOpen then return end
    for _, vehData in ipairs(garageUiOpen.vehicles or {}) do
        SetModelAsNoLongerNeeded(GetHashKey(vehData.model))
    end
    garageUiOpen = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'garageClose' })
end

local function OpenGarageMenu(garage)
    if garageUiOpen then return end
    garageUiOpen = garage

    local list = {}
    for i, vehData in ipairs(garage.vehicles) do
        list[#list + 1] = VehicleInfo(garage, vehData, i)
    end
    if garageUiOpen ~= garage then return end -- fermé / éloigné pendant le chargement

    SendNUIMessage({
        action   = 'garageOpen',
        garage   = { name = garage.label, heli = garage.isHeli == true },
        vehicles = list,
    })
    SetNuiFocus(true, true)

    -- fermeture si le joueur s'éloigne
    CreateThread(function()
        while garageUiOpen == garage do
            if #(GetEntityCoords(PlayerPedId()) - garage.markerPos) >= 5.0 then
                CloseGarageMenu()
            end
            Wait(500)
        end
    end)
end

RegisterNUICallback('garage_close', function(_, cb)
    CloseGarageMenu()
    cb({ ok = true })
end)

RegisterNUICallback('garage_takeout', function(data, cb)
    cb({ ok = true })
    local garage = garageUiOpen
    local vehData = garage and garage.vehicles[tonumber(data and data.id)]
    if not vehData then return end
    CloseGarageMenu()
    SpawnVehicle(garage, vehData)
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and garageUiOpen then SetNuiFocus(false, false) end
end)

local function StoreVehicle(garage)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if IsPedInAnyVehicle(playerPed, true) and vehicle ~= 0 then
        DoScreenFadeOut(ConfigGarage.FadeTime)
        Citizen.Wait(ConfigGarage.FadeTime)

        if garage.deleteStretchers then
            DeleteNearbyStretchers()
        end

        ESX.Game.DeleteVehicle(vehicle)
        PRLF_Core.Notify("Le véhicule a été rangé dans le garage.")
        DoScreenFadeIn(ConfigGarage.FadeTime)
    else
        PRLF_Core.Notify("Aucun véhicule détecté.")
    end
end

Citizen.CreateThread(function()
    -- ParislifeRP : la bulle « E » se voit de loin (ConfigGarage.PromptDistance, 15 m),
    -- la touche E ne marche qu'une fois sur le point (InteractDistance / StoreDistance)
    local promptDist = ConfigGarage.PromptDistance or 15.0

    while true do
        local wait = 1500
        local playerPed = PlayerPedId()
        local plyCoords = GetEntityCoords(playerPed, false)
        local inVehicle = IsPedInAnyVehicle(playerPed, false)

        -- point le plus proche à afficher : { dist, coords, label, canUse, action }
        local best = nil
        local function candidate(dist, coords, label, canUse, action)
            if not best or dist < best.dist then
                best = { dist = dist, coords = coords, label = label, canUse = canUse, action = action }
            end
        end

        for _, garage in ipairs(ConfigGarage.Garages) do
            if HasJob(garage) then
                -- Sortir un véhicule (à pied)
                local spawnDist = #(plyCoords - garage.markerPos)
                local mk = ConfigGarage.SpawnMarker
                if mk and spawnDist <= (mk.drawDistance or ConfigGarage.MarkerDrawDistance) then
                    DrawMarker(mk.type,
                        garage.markerPos.x, garage.markerPos.y, garage.markerPos.z + (mk.zOffset or 0.0),
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        mk.scale.x, mk.scale.y, mk.scale.z,
                        mk.color.r, mk.color.g, mk.color.b, mk.color.a,
                        mk.bob ~= false, mk.faceCamera ~= false, 2, mk.rotate ~= false and mk.faceCamera ~= false, nil, nil, false)
                    wait = 0
                end
                if not inVehicle and not garageUiOpen and spawnDist <= promptDist then
                    wait = 0
                    candidate(spawnDist, garage.markerPos,
                        garage.isHeli and "Sortir un hélico / bateau" or "Sortir un véhicule",
                        spawnDist <= ConfigGarage.InteractDistance,
                        function() CreateThread(function() OpenGarageMenu(garage) end) end)
                end

                -- Ranger le véhicule (en véhicule)
                if inVehicle then
                    for _, storePos in ipairs(GetStorePositions(garage)) do
                        local storeDist = #(plyCoords - storePos)
                        local smk = ConfigGarage.StoreMarker
                        if smk and storeDist <= ConfigGarage.MarkerDrawDistance then
                            DrawMarker(smk.type,
                                storePos.x, storePos.y, storePos.z,
                                0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                                smk.scale.x, smk.scale.y, smk.scale.z,
                                smk.color.r, smk.color.g, smk.color.b, smk.color.a,
                                true, true, 2, true, nil, nil, false)
                            wait = 0
                        end
                        if storeDist <= promptDist then
                            wait = 0
                            candidate(storeDist, storePos, "Ranger le véhicule",
                                storeDist <= ConfigGarage.StoreDistance,
                                function() StoreVehicle(garage) end)
                        end
                    end
                end
            end
        end

        if best then
            GaragePrompt(best.coords, best.label)
            if best.canUse and IsControlJustPressed(1, 51) then
                HideGaragePrompt()
                best.action()
            end
        else
            HideGaragePrompt()
        end

        Citizen.Wait(wait)
    end
end)
