local _ENV = PRLF2_Env('radar') -- PRLF_Core2 : environnement isolé (PRLF_Radar)
local lib = exports['ox_lib']

local radarProps = {}     -- Global list to keep track of spawned radar props
local radarList = {}      -- This will store the radar data synced from the server
local isNearRadar = false -- To track if the player is near a radar

function spawnRadarProp(modelName, position)
    RequestModel(modelName)
    while not HasModelLoaded(modelName) do
        Citizen.Wait(100) -- Wait for model to load
    end
    if HasModelLoaded(modelName) then
        local prop = CreateObject(GetHashKey(modelName), position[1], position[2], position[3] - 0.95, false, true, true)
        SetEntityHeading(prop, position[4] - 180)
        FreezeEntityPosition(prop, true)
        return prop
    else
        return nil
    end
end

function removeAllRadarProps()
    for _, prop in pairs(radarProps) do
        if DoesEntityExist(prop) then
            DeleteObject(prop)
        end
    end
    radarProps = {}
end

RegisterNetEvent('fs:radar-system:cl:sync')
AddEventHandler('fs:radar-system:cl:sync', function(radarDataFromServer)
    radarList = radarDataFromServer
    removeAllRadarProps()

    for radarId, radarData in pairs(radarList) do
        local propModel = radarData.status == "clean" and radarData.flash_prop_model_neuf or
            radarData.flash_prop_model_tag
        local position = radarData.flash_prop_position
        if position and #position == 4 then
            local spawnedProp = spawnRadarProp(propModel, position)
            if spawnedProp then
                radarProps[radarId] = spawnedProp
            end
        end
    end
end)

function updateRadarStatus(radarId, newStatus)
    if radarProps[radarId] then DeleteObject(radarProps[radarId]) end
    local radarData = Config.Locations[radarId]
    local propModel = newStatus == "clean" and radarData.flash_prop_model_neuf or radarData.flash_prop_model_tag
    local newProp = spawnRadarProp(propModel, radarData.flash_prop_position)
    radarProps[radarId] = newProp
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then removeAllRadarProps() end
end)

function showHelpNotification(text)
    SetTextComponentFormat("STRING")
    AddTextComponentString(text)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

Citizen.CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isNearAnyRadar = false

        for radarId, radarData in pairs(radarList) do
            local distance = #(playerCoords - vector3(radarData.flash_prop_position[1], radarData.flash_prop_position[2], radarData.flash_prop_position[3]))

            if distance <= 3.0 then
                isNearAnyRadar = true
                isNearRadar = true

                if radarData.status == "clean" then
                    showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour taguer le radar.")
                else
                    showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour nettoyer le radar.")
                end

                if IsControlJustReleased(0, 38) then
                    if radarData.status == "clean" then
                        local result = lib:progressCircle({
                            duration = 5000,
                            position = 'bottom',
                            useWhileDead = false,
                            canCancel = true,
                            disable = {
                                car = true,
                                move = true,
                                combat = true,
                            },
                            anim = {
                                dict = 'switch@franklin@lamar_tagging_wall',
                                clip = 'lamar_tagging_exit_loop_lamar',
                                flag = 49, -- Free movement during the animation
                            },
                            prop = {
                                model = `ng_proc_spraycan01b`,
                                bone = 57005,                  -- Right hand bone index
                                pos = vec3(0.12, 0.05, -0.10), -- Adjusted position to fit in the right hand
                                rot = vec3(80.0, 30.0, 0.0),   -- Adjusted rotation for proper orientation
                            }
                        })

                        if result then
                            TriggerServerEvent('fs:radar-system:sv:tagRadar', radarId)
                        end
                    else
                        local result = lib:progressCircle({
                            duration = 5000,
                            position = 'bottom',
                            useWhileDead = false,
                            canCancel = true,
                            disable = {
                                car = true,
                                move = true,
                                combat = true,
                            },
                            anim = {
                                dict = 'amb@world_human_maid_clean@base',
                                clip = 'base',
                                flag = 49,
                            }
                        })

                        if result then
                            TriggerServerEvent('fs:radar-system:sv:cleanRadar', radarId)
                        end
                    end
                end

                break
            end
        end

        if not isNearAnyRadar then
            isNearRadar = false
        end

        Citizen.Wait(isNearRadar and 0 or 1000)
    end
end)

local radarBlips = {}

function createRadarBlips()
    for radarId, radarData in pairs(radarList) do
        if not radarBlips[radarId] then
            local blip = AddBlipForCoord(radarData.flash_prop_position[1], radarData.flash_prop_position[2],
                radarData.flash_prop_position[3])
            SetBlipSprite(blip, 380)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 1.0)
            SetBlipColour(blip, 1)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Attention Radar-Fixe !")
            EndTextCommandSetBlipName(blip)
            radarBlips[radarId] = blip
        end
    end
end

createRadarBlips()


local playerHasBeenFlashed = {}

local function isVehicleWhitelisted(vehicle)
    local vehicleModel = GetEntityModel(vehicle)
    for _, whitelistModel in ipairs(Config.WhitelistVehicle) do
        if GetHashKey(whitelistModel) == vehicleModel then
            return true
        end
    end
    return false
end

Citizen.CreateThread(function()
    while true do
        local sleep = 1000

        local playerPed = PlayerPedId()
        local playerVehicle = GetVehiclePedIsIn(playerPed, false)
        local playerCoords = GetEntityCoords(playerPed)
        if playerVehicle ~= 0 and GetPedInVehicleSeat(playerVehicle, -1) == playerPed then
            for radarId, radarData in pairs(radarList) do
                local markerPosition = vector3(radarData.flash_position[1], radarData.flash_position[2],
                    radarData.flash_position[3])
                local markerSize = radarData.flash_position_distance * 2
                local distance = #(playerCoords - markerPosition)
                if distance < 200 then
                    sleep = 0
                    if distance <= radarData.flash_position_distance * 2 then
                        local playerSpeed = GetEntitySpeed(playerVehicle) * 3.6
                        if isVehicleWhitelisted(playerVehicle) then
                        elseif playerSpeed > radarData.flash_speed and radarData.status == "clean" and not playerHasBeenFlashed[radarId] then
                            playerHasBeenFlashed[radarId] = true
                            TriggerServerEvent('fs:radar-system:sv:flashPlayer', radarData.flash_price,
                                radarData.flash_speed, string.format("%.2f", playerSpeed))

                            TriggerEvent('fs:radar-system:cl:flashEffect', radarData.flash_price, radarData.flash_speed,
                                string.format("%.2f", playerSpeed))

                            Citizen.SetTimeout(120000, function()
                                playerHasBeenFlashed[radarId] = false
                            end)
                        end
                    end
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)

PRLF2_Done('radar') -- PRLF_Core2 : fichier chargé jusqu'au bout
