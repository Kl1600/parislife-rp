local playerLicenses, ownLicenses = {}, {}
local openedMenu = false
local lastVehHealth = nil
local currentDriveVehicle = nil
local tempBlip, pointBlip = nil, nil
local isLicensesNotLoaded = false
local isAboveSpeedLimit = false
local showKM = 0
local examinerPed = nil
local driveErrors = 0
local currentExam = nil
local schoolPed = nil
local startPractical, startTheoretical, setBlipToSchool, setBlipToPoint, PracticalTest

-- Notifications dNotif (même style que le reste du serveur)
local function DsNotify(msg)
    PRLF_Notify(msg)
end

RegisterNetEvent('ryze_driveschool:cl:notify', DsNotify)

PracticalTest = {
    [1] = {
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_1.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                if GetIsVehicleEngineRunning(myVehicle) then
                    SetVehicleLightsMode(myVehicle, 1)
                    SendNUIMessage({ action = 'updateTasks', done = 1 })
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [2] = {
        action = function()
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                local _, lights, highbeams = GetVehicleLightsState(myVehicle)
                if lights then
                    setBlipToPoint(3)
                    SendNUIMessage({ action = 'updateTasks', done = 2 })
                    FreezeEntityPosition(myVehicle, false)
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [3] = {
        coords = vector3(257.0362, -1397.7766, 30.5344),
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_test.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                local myCoords = GetEntityCoords(myVehicle)
                local current = PracticalTest[3]
                local distance = #(myCoords - current.coords)
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(4)
                    SendNUIMessage({ action = 'updateTasks', done = 3 })
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [4] = {
        coords = vector3(249.9993, -1396.5144, 30.5240),
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_4.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myCoords = GetEntityCoords(PlayerPedId())
                local current = PracticalTest[4]
                local distance = #(myCoords - current.coords)
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(5)
                    SendNUIMessage({ action = 'updateTasks', done = 4 })
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [5] = {
        coords = vector4(269.3481, -1384.5317, 31.7474, 316.5807),
        action = function()
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                local myCoords = GetEntityCoords(myVehicle)
                local current = PracticalTest[5]
                local distance = #(myCoords - vec(current.coords.x, current.coords.y, current.coords.z))
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(6)
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [6] = {
        coords = vector3(234.6379, -1345.6229, 30.5249),
        action = function()
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myCoords = GetEntityCoords(PlayerPedId())
                local current = PracticalTest[6]
                local distance = #(myCoords - current.coords)
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(7)
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [7] = {
        coords = vector4(217.9445, -1372.0619, 30.5861, 175.1568),
        action = function()
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                local myCoords = GetEntityCoords(myVehicle)
                local current = PracticalTest[7]
                local distance = #(myCoords - vec(current.coords.x, current.coords.y, current.coords.z))
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(8)
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [8] = {
        coords = vector3(225.8757, -1399.6255, 30.3691),
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_8.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myCoords = GetEntityCoords(PlayerPedId())
                local current = PracticalTest[8]
                local distance = #(myCoords - vec(current.coords.x, current.coords.y, current.coords.z))
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(9)
                    SendNUIMessage({ action = 'updateTasks', done = 8 })
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [9] = {
        coords = vector3(219.9276, -1407.2350, 29.3230),
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_9.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myCoords = GetEntityCoords(PlayerPedId())
                local current = PracticalTest[9]
                local distance = #(myCoords - vec(current.coords.x, current.coords.y, current.coords.z))
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    setBlipToPoint(10)
                    SendNUIMessage({ action = 'updateTasks', done = 9 })
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [10] = {
        coords = vector3(177.4325, -1401.1326, 29.3349),
        action = function()
            if DriveSchool.Examiner.SpokenCommands and driveErrors < DriveSchool.MaxDriveErrors then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_10.mp3'
                })
            end
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                local myCoords = GetEntityCoords(PlayerPedId())
                local current = PracticalTest[10]
                local distance = #(myCoords - vec(current.coords.x, current.coords.y, current.coords.z))
                DrawMarker(DriveSchool.Practical['Marker'].id,
                    vec(current.coords.x, current.coords.y, current.coords.z + 2.0),
                    0.0, 0.0, 0.0, DriveSchool.Practical['Marker'].rotate[1], DriveSchool.Practical['Marker'].rotate[2],
                    DriveSchool.Practical['Marker'].rotate[3], DriveSchool.Practical['Marker'].size,
                    DriveSchool.Practical['Marker'].rgba[1], DriveSchool.Practical['Marker'].rgba[2],
                    DriveSchool.Practical['Marker'].rgba[3], DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false, false, false)
                DrawMarker(1, vec(current.coords.x, current.coords.y, current.coords.z - 0.9), 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.0, DriveSchool.Practical['Marker'].size * 1.5, DriveSchool.Practical['Marker'].rgba[1],
                    DriveSchool.Practical['Marker'].rgba[2], DriveSchool.Practical['Marker'].rgba[3],
                    DriveSchool.Practical['Marker'].rgba[4], false, false, false,
                    DriveSchool.Practical['Marker'].rotataing, false,
                    false, false)
                if distance < 1.5 then
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    LoadModel(GetHashKey('a_m_m_polynesian_01'))
                    
                    local npc = CreatePed(4, GetHashKey('a_m_m_polynesian_01'), vector3(-624.91, -2268.52, 4.95), 321.79,
                        false, true)
                    TaskPedSlideToCoord(npc, vector3(-610.01, -2248.67, 5.1), 321.79, 1.0)
                    FreezeEntityPosition(veh, true)
                    Citizen.Wait(11500)
                    FreezeEntityPosition(veh, false)
                    setBlipToPoint(11)
                    SendNUIMessage({ action = 'updateTasks', done = 10 })
                    Citizen.Wait(2500)
                    DeletePed(npc)
                    break
                end
                Citizen.Wait(1)
            end
        end
    },
    [11] = {
        action = function()
            local hasKM = 0
            while currentExam and driveErrors < DriveSchool.MaxDriveErrors do
                Citizen.Wait(50)
                if not ((IsControlPressed(0, 71) and IsControlPressed(0, 63)) or (IsControlPressed(0, 71) and IsControlPressed(0, 64))) then
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    Citizen.Wait(1)
                    showKM = math.floor(hasKM * 1.33) / 1000
                    local oldPos = GetEntityCoords(PlayerPedId())
                    Citizen.Wait(1000)
                    local curPos = GetEntityCoords(PlayerPedId())
                    local dist = 0
                    if IsVehicleOnAllWheels(veh) then
                        dist = #(oldPos - curPos)
                    else
                        dist = 0
                    end
                    hasKM = hasKM + dist / 1000
                    SendNUIMessage({ action = 'updateDriveProgress', count = hasKM, id = 11 })
                    if hasKM > 2.00 then
                        SendNUIMessage({ action = 'updateDriveProgress', count = 2.00, id = 11 })
                        SendNUIMessage({ action = 'updateTasks', done = 11 })
                        setBlipToSchool(true)
                        break
                    end
                end
            end
        end
    },
    [12] = {
        action = function()
            local inRange = false
            if DriveSchool.Examiner.SpokenCommands and currentExam and (driveErrors < DriveSchool.MaxDriveErrors or driveErrors >= DriveSchool.MaxDriveErrors) then
                SendNUIMessage({
                    action = 'audioTask',
                    filename = string.lower(DriveSchool.Examiner.SpokenLanguage) .. '_12.mp3'
                })
            end
            while currentExam do
                inRange = false
                local sleep = true
                local myPed = PlayerPedId()
                local myVehicle = GetVehiclePedIsIn(myPed, false)
                if myVehicle then
                    local myCoords = GetEntityCoords(myVehicle)
                    local returnTable = DriveSchool.Zones["return_vehicle"]
                    local distance = #(myCoords - returnTable.coords)
                    if distance < 25.0 then
                        sleep = false
                        DrawMarker(returnTable.marker.id, returnTable.coords.x, returnTable.coords.y,
                            returnTable.coords.z, 0, 0, 0, 0, 0, 0, returnTable.marker.scale, returnTable.marker.color
                            [1], returnTable.marker.color[2], returnTable.marker.color[3], returnTable.marker.color[4],
                            returnTable.marker.bobUpAndDown, false, false, returnTable.marker.rotate, false, false, false)
                        if distance < 1.5 then
                            inRange = true
                            ESX.ShowHelpNotification(DriveSchool.Translate['complete_theory'])
                            if IsControlJustPressed(0, 38) then
                                ESX.Game.DeleteVehicle(myVehicle)
                                DeleteVehicle(myVehicle)
                                if DriveSchool.Examiner.Enabled then
                                    DeletePed(examinerPed)
                                end
                                setBlipToSchool(false)
                                SendNUIMessage({ action = 'updateTasks', done = 12 })
                                SendNUIMessage({ action = 'closeTasks' })
                                break
                            end
                        end
                    end
                end
                Citizen.Wait(sleep and 1000 or 1)
            end
        end
    },
}

local function cleanSpawnArea()
    local spawnPoint = DriveSchool.Practical.SpawnPoint
    local coords = vec3(spawnPoint.x, spawnPoint.y, spawnPoint.z)

    local nearbyVehicles = lib.getNearbyVehicles(coords, 5.0, true)
    if nearbyVehicles then
        for i = 1, #nearbyVehicles do
            local vehicle = nearbyVehicles[i].vehicle
            if DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == 0 then
                SetEntityAsMissionEntity(vehicle, true, true)
                DeleteVehicle(vehicle)
            end
        end
    end

    ClearAreaOfEverything(coords.x, coords.y, coords.z, 5.0, false, false, false, false)
end

RegisterNetEvent('ryze_driveschool:cl:getLicenses', function(licenses)
    playerLicenses = licenses
end)

RegisterNetEvent('ryze_driveschool:cl:startExam', function(type, category)
    if type == "Theory" then
        startTheoretical(category)
    elseif type == "Practical" then
        startPractical(category)
    end
end)

-- Creation de la Blip Auto-école
Citizen.CreateThread(function()
    local schoolBlip = AddBlipForCoord(DriveSchool.Zones["menu"].coords)
    SetBlipSprite(schoolBlip, DriveSchool.Zones["menu"].blip.sprite)
    SetBlipDisplay(schoolBlip, DriveSchool.Zones["menu"].blip.display)
    SetBlipScale(schoolBlip, DriveSchool.Zones["menu"].blip.scale)
    SetBlipColour(schoolBlip, DriveSchool.Zones["menu"].blip.color)
    SetBlipAsShortRange(schoolBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(DriveSchool.Zones["menu"].blip.name)
    EndTextCommandSetBlipName(schoolBlip)
end)

-- Spawning du Ped NPC a l'accueil
Citizen.CreateThread(function()
    local pos = DriveSchool.PositionCodePed
    local modelHash = GetHashKey(DriveSchool.PedModel or 'a_m_y_business_01')

    LoadModel(modelHash)

    schoolPed = CreatePed(4, modelHash, pos.x, pos.y, pos.z, pos.h, false, true)
    SetEntityHeading(schoolPed, pos.h)
    FreezeEntityPosition(schoolPed, true)
    SetEntityInvincible(schoolPed, true)
    SetBlockingOfNonTemporaryEvents(schoolPed, true)
    SetModelAsNoLongerNeeded(modelHash)
end)

-- =====================================================================
--  MENU AUTO-ÉCOLE : interface NUI en verre fumé (web/apps/dmvmenu)
--  (remplace l'ancien menu ox_lib + la fenêtre de paiement)
-- =====================================================================
local CATEGORY_INFO = {
    A = { label = "Moto", icon = "moto" },
    B = { label = "Voiture", icon = "car" },
    C = { label = "Camion", icon = "truck" },
}

local function openMenu()
    if not isLicensesNotLoaded and DriveSchool.Core == "ESX" and ESX.GetPlayerData() then
        TriggerServerEvent('ryze_driveschool:sv:loadLicensesWithRestartScript')
        isLicensesNotLoaded = true
        Citizen.Wait(300)
    end

    openedMenu = true

    ownLicenses = {}
    if DriveSchool.Core == "ESX" then
        for _, v in pairs(playerLicenses) do
            ownLicenses[v.type] = true
        end
    end

    local cats = {}
    for _, cat in ipairs({ 'A', 'B', 'C' }) do
        local theory = DriveSchool.Licenses.Theory[cat]
        local practical = DriveSchool.Licenses.Practical[cat]
        local hasTheory = ownLicenses[theory.name] == true
        local hasPractical = ownLicenses[practical.name] == true

        -- même règle que l'ancien menu : d'abord la théorie, puis la pratique
        local nextExam = nil
        if theory.enabled and not hasTheory then
            nextExam = { type = 'Theory', price = theory.price }
        elseif practical.enabled and not hasPractical then
            nextExam = { type = 'Practical', price = practical.price }
        end

        cats[#cats + 1] = {
            key = cat,
            label = CATEGORY_INFO[cat].label,
            icon = CATEGORY_INFO[cat].icon,
            theory = { enabled = theory.enabled, done = hasTheory, price = theory.price },
            practical = { enabled = practical.enabled, done = hasPractical, price = practical.price },
            nextExam = nextExam,
        }
    end

    SendNUIMessage({
        action = 'dmvMenuOpen',
        categories = cats,
        bank = DriveSchool.PossibleChargeByBank == true,
        maxErrors = DriveSchool.MaxDriveErrors,
        maxSpeed = DriveSchool.MaxSpeed,
    })
    SetNuiFocus(true, true)
end

RegisterNUICallback('dmv_close', function(_, cb)
    SetNuiFocus(false, false)
    openedMenu = false
    cb('ok')
end)

RegisterNUICallback('dmv_buy', function(data, cb)
    cb('ok')
    SetNuiFocus(false, false)

    local cat = data and data.category
    local examType = data and data.type
    if not DriveSchool.Licenses.Theory[cat] or (examType ~= 'Theory' and examType ~= 'Practical') then
        openedMenu = false
        return
    end

    local payment = (DriveSchool.PossibleChargeByBank and data.payment == 'bank') and 'bank' or 'cash'
    if examType == 'Practical' then cleanSpawnArea() end
    TriggerServerEvent('ryze_driveschool:sv:buyExamPay', { type = examType, category = cat }, payment)

    -- si le serveur refuse (pas assez d'argent...), on libère l'accès au menu
    SetTimeout(4000, function()
        if not currentExam then openedMenu = false end
    end)
end)

-- Bulle « E Auto-école » au-dessus du moniteur (même style que la location)
local promptVisible = false

local function HideSchoolPrompt()
    if promptVisible then
        SendNUIMessage({ action = 'dmvPromptHide' })
        promptVisible = false
    end
end

local function ShowSchoolPrompt(coords)
    local p = coords + vector3(0.0, 0.0, 1.0)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
    if not onScreen then return HideSchoolPrompt() end
    SendNUIMessage({ action = 'dmvPromptShow', x = x, y = y, key = 'E', label = DriveSchool.PromptLabel or 'Auto-école' })
    promptVisible = true
end

-- Marker & bulle « E » pour ouvrir le menu
Citizen.CreateThread(function()
    local pos = DriveSchool.Zones["menu"].coords
    local markerCoords = vector3(pos.x, pos.y, pos.z)

    while true do
        local sleep = 1000
        local dist = #(GetEntityCoords(PlayerPedId()) - markerCoords)

        if dist < (DriveSchool.PromptDistance or 15.0) and not openedMenu and not currentExam then
            sleep = 0
            -- (rond bleu au sol retiré : seule la bulle « E Auto-école » reste)
            ShowSchoolPrompt(markerCoords)

            if dist < 2.0 and IsControlJustReleased(0, 38) then
                HideSchoolPrompt()
                openMenu()
            end
        else
            HideSchoolPrompt()
        end

        Citizen.Wait(sleep)
    end
end)

setBlipToSchool = function(create)
    if create then
        if tempBlip then RemoveBlip(tempBlip) end

        tempBlip = AddBlipForCoord(DriveSchool.Zones["return_vehicle"].coords)
        SetBlipSprite(tempBlip, DriveSchool.Zones["return_vehicle"].blip.sprite)
        SetBlipColour(tempBlip, DriveSchool.Zones["return_vehicle"].blip.color)
        SetBlipRoute(tempBlip, true)
        SetBlipAsShortRange(tempBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(DriveSchool.Zones["return_vehicle"].blip.name)
        EndTextCommandSetBlipName(tempBlip)
    else
        if tempBlip then RemoveBlip(tempBlip) end
        TriggerServerEvent('ryze_driveschool:sv:addLicense', driveErrors < DriveSchool.MaxDriveErrors, currentExam)
        driveErrors = 0
        currentExam = nil
        openedMenu = false
    end
end

setBlipToPoint = function(point)
    if pointBlip then RemoveBlip(pointBlip) end

    local pointCoords = PracticalTest[point] and PracticalTest[point].coords or nil
    if not pointCoords then return end

    pointBlip = AddBlipForCoord(pointCoords)
    SetBlipSprite(pointBlip, DriveSchool.Practical['Blip'].sprite)
    SetBlipDisplay(pointBlip, DriveSchool.Practical['Blip'].display)
    SetBlipScale(pointBlip, DriveSchool.Practical['Blip'].scale)
    SetBlipColour(pointBlip, DriveSchool.Practical['Blip'].color)
    SetBlipAsShortRange(pointBlip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(DriveSchool.Practical['Blip'].name)
    EndTextCommandSetBlipName(pointBlip)

    SetBlipRoute(pointBlip, true)
    SetBlipRouteColour(pointBlip, DriveSchool.Practical['Blip'].routeColor)
end

local function startErrorCounter()
    Citizen.CreateThread(function()
        while currentExam do
            local myPed = cache.ped

            if IsPedInAnyVehicle(myPed, false) then
                local vehicle = GetVehiclePedIsIn(myPed, false)
                local vehHealth = GetEntityHealth(vehicle)

                if lastVehHealth and vehHealth < lastVehHealth then
                    driveErrors = driveErrors + 1
                    DsNotify(DriveSchool.Translate['vehicle_was_damaged']:format(driveErrors,
                        DriveSchool.MaxDriveErrors))
                    Citizen.Wait(1000)
                    lastVehHealth = vehHealth
                elseif not lastVehHealth then
                    lastVehHealth = vehHealth
                end

                if DriveSchool.MaxSpeed then
                    local speed = GetEntitySpeed(vehicle) * DriveSchool.SpeedMultiplier
                    if speed > DriveSchool.MaxSpeed then
                        if not isAboveSpeedLimit then
                            driveErrors = driveErrors + 1
                            isAboveSpeedLimit = true
                            DsNotify(DriveSchool.Translate['exceeded_speed_limit']:format(driveErrors,
                                DriveSchool.MaxDriveErrors, DriveSchool.MaxSpeed))

                            if DriveSchool.EnableMaxSpeedLoop then
                                Citizen.Wait(DriveSchool.MaxSpeedLoopTimeout)
                                isAboveSpeedLimit = false
                            end
                        end
                    else
                        isAboveSpeedLimit = false
                    end
                end

                if driveErrors >= DriveSchool.MaxDriveErrors then
                    if pointBlip then RemoveBlip(pointBlip) end
                    DsNotify(DriveSchool.Translate['exceeded_error_limit'])
                    setBlipToSchool(true)
                    SendNUIMessage({ action = 'closeTasks' })
                    PracticalTest[#PracticalTest].action()
                    break
                end
            else
                if pointBlip then RemoveBlip(pointBlip) end
                SendNUIMessage({ action = 'closeTasks' })
                openedMenu = false
                currentExam = nil
                driveErrors = 0
                showKM = 0

                if DoesEntityExist(currentDriveVehicle) then
                    DeleteVehicle(currentDriveVehicle)
                end
                if DoesEntityExist(examinerPed) then
                    DeletePed(examinerPed)
                end

                DsNotify('Examen annulé : vous avez quitté le véhicule.')
                TriggerServerEvent('ryze_driveschool:sv:cancelExam')
                break
            end

            Citizen.Wait(500)
        end
    end)
end

startPractical = function(type)
    if not type then type = "A" end
    type = string.upper(type)
    if not DriveSchool.Licenses or not DriveSchool.Licenses.Practical or not DriveSchool.Licenses.Practical[type] then
        DsNotify("Erreur : Permis pratique '" .. tostring(type) .. "' introuvable dans la DriveSchool.")
        return
    end

    currentExam = DriveSchool.Licenses.Practical[type].name

    local sp = DriveSchool.Practical.SpawnPoint
    local spawnCoords = vector3(sp.x, sp.y, sp.z)
    local spawnHeading = sp.w

    cleanSpawnArea()
    Wait(100)
    ESX.Game.SpawnVehicle(DriveSchool.Practical.Vehicles[type], spawnCoords, spawnHeading, function(vehicle)
        local timeout = 0
        while not DoesEntityExist(vehicle) and timeout < 500 do
            Wait(10)
            timeout = timeout + 1
        end

        if DoesEntityExist(vehicle) then
            currentDriveVehicle = vehicle
            local plate = "DVM" .. math.random(100, 999)

            SetVehicleNumberPlateText(vehicle, plate)
            SetVehicleEngineOn(vehicle, true, true, true)
            SetEntityAsMissionEntity(vehicle, true, true)
            lastVehHealth = GetEntityHealth(vehicle)

            if DriveSchool.Examiner.Enabled then
                LoadModel(DriveSchool.Examiner.PedModel)
                examinerPed = CreatePedInsideVehicle(vehicle, 4, DriveSchool.Examiner.PedModel, 0, true, false)
                SetBlockingOfNonTemporaryEvents(examinerPed, true)
                SetEntityInvincible(examinerPed, true)
            end

            local playerPed = cache.ped

            FreezeEntityPosition(playerPed, true)
            SetEntityCoords(playerPed, spawnCoords.x, spawnCoords.y, spawnCoords.z + 0.5, false, false, false, true)
            Wait(100)
            SetPedIntoVehicle(playerPed, vehicle, -1)
            FreezeEntityPosition(playerPed, false)

            if not IsPedInVehicle(playerPed, vehicle, false) then
                SetEntityCoords(playerPed, spawnCoords.x + 2.0, spawnCoords.y, spawnCoords.z, false, false, false, true)
                DsNotify("Le TP a échoué, montez manuellement !")
            end

            DsNotify(DriveSchool.Translate['started_practical'])
            SendNUIMessage({ action = 'openTasks', tasks = DriveSchool.Tasks, maxPoints = #DriveSchool.Tasks })

            if GetResourceState('ryze_systemeclef') == 'started' then
                exports["ryze_systemeclef"]:GiveKeyDematerialize(plate)
            end

            TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
            SetVehicleEngineOn(vehicle, false, false, true)
            FreezeEntityPosition(vehicle, true)
            SetVehicleCustomPrimaryColour(vehicle, 255, 255, 255)
            SetVehicleCustomSecondaryColour(vehicle, 15, 15, 15)
            while not IsPedInAnyVehicle(PlayerPedId(), false) do
                Wait(10)
            end
            DsNotify("Attention durant l'examen vous ne devez pas sortir du véhicule.")
            startErrorCounter()

            if PracticalTest then
                for i = 1, #PracticalTest do
                    if currentExam then
                        PracticalTest[i].action()
                    end
                end
            else
                DsNotify("Erreur : La liste des étapes pratiques est introuvable.")
            end
        end
    end)
end

startTheoretical = function(category)
    if not category or not DriveSchool.Licenses or not DriveSchool.Licenses.Theory or not DriveSchool.Licenses.Theory[category] then
        DsNotify('Catégorie théorie invalide.')
        return
    end

    currentExam = DriveSchool.Licenses.Theory[category].name

    local questions = DriveSchool.Questions and DriveSchool.Questions[category] or nil
    if not questions then
        DsNotify('Questions de théorie introuvables dans DriveSchool.Questions[' .. tostring(category) .. ']')
        return
    end

    SendNUIMessage({
        action = 'openTheory',
        category = category,
        questions = questions
    })

    SetNuiFocus(true, true)

    if DriveSchool.EnableBlur then
        SetTimecycleModifier('hud_def_blur')
    else
        SetTimecycleModifier('default')
    end
end

RegisterNUICallback('action', function(data, cb)
    if data.action == "close" then
        SetNuiFocus(false, false)
        SendNUIMessage({ action = 'closeTheory' })
        openedMenu = false
        TriggerServerEvent('ryze_driveschool:sv:addLicense', data.passed, currentExam)
        currentExam = nil
        SetTimecycleModifier(DriveSchool.EnableBlur and 'default')
    elseif data.action == "playSound" then
        if DriveSchool.UseSoundsUI then
            if data.type == "nextQuestion" then
                PlaySoundFrontend(-1, 'Boss_Message_Orange', 'GTAO_Boss_Goons_FM_Soundset', 0)
            elseif data.type == "passedExam" then
                PlaySoundFrontend(-1, 'OOB_Start', 'GTAO_FM_Events_Soundset', 0)
            elseif data.type == "failedExam" then
                PlaySoundFrontend(-1, 'OOB_Cancel', 'GTAO_FM_Events_Soundset', 0)
            end
        end
    end

    if cb then cb('ok') end
end)
