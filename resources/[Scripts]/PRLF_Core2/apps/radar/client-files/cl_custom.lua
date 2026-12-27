local _ENV = PRLF2_Env('radar') -- PRLF_Core2 : environnement isolé (PRLF_Radar)
ESX = exports['es_extended']:getSharedObject()

local whitelistVehicles = {
    'pagottegn',
    'ppgn',
    'ggvb',
    'idaily_gn',
    'mhm01',
    'rok',
    '200gig',
    '909_seahawk',
    'supervolito',
    'bpsstwoo',
    'bpsstwo',
    'nksvolitoems',
    'nksvolito',
    'Parislife_Vhl8',
    'Parislife_Vhl2',
    'Parislife_Vhl21',
    'Parislife_Vhl33',
    'Parislife_Vhl45',
    'Parislife_Vhl42',
    'Parislife_Vhl40',
    'Parislife_Vhl11',
    'Parislife_Vhl12',
    'Parislife_Vhl4',
    'Parislife_Vhl49',
    'Parislife_Vhl39',
    'Parislife_Vhl35',
    'mhm02',
    'chu2',
    'grf360',
    'rtfchu',
    'pigottechu',
    'Parislife_Vhl19',
    'pagottepn',
    'riot',
    'taviopn',
    'Parislife_Vhl31',
    'Parislife_Vhl5',
    'Parislife_Vhl7',
    'Parislife_Vhl9',
    'pigottebana',
    'taviobana',
    'Parislife_Vhl10',
    'Parislife_Vhl38',
    'Parislife_Vhl48',
    'Parislife_Vhl24',
    'Parislife_Vhl18',
    'airhess',
    '317cr',
    'Parislife_Vhl41',
    'Parislife_Vhl46',
    'Parislife_Vhl32',
    'pppn',
    'Parislife_Vhl20',
    'brtit',
    'Parislife_Vhl1',
    'Parislife_Vhl23',
    'Parislife_Vhl13',
    'Parislife_Vhl15',
    'Parislife_Vhl29',
    'Parislife_Vhl16',
    'Parislife_Vhl14',
    'Parislife_Vhl50',
    'Parislife_Vhl22',
    'dukakaf',
    'r312pomp',
    'r317',
    'cargeu',
    'epp',
    'Parislife_Vhl43',
    'Parislife_Vhl26',
    'Parislife_Vhl36',
    'douaneparis',
    'ambulancemc5',
    'ambulancemc6',
    'ambulancemc7',
    'ambulancemc11',
    'ambulancemc13',
    'autrevl3',
    'debadge21gtedouane',
    'debadge21gtedouane2',
    'gendmc18',
    'police1vl90',
    'police1vl97',
    'police2mc23',
    'police2mc39',
    'spmc2',
    'spmc30',
    'spmc31',
    'DBpd_escalader',
    'DB21ramtrx',
    'DBescaladeprimePD',
    'DBvc_polgolf8r',
    'DBvc_polc63b',
    'DBnm_ramtrx',
    'alpp',
    'ACTRPavant',
    'offcar',
    'RBvc_polm2g87',
    'w212police',
    'DBpd_mh3',
    'tracetrace',
    'police2mc36',
}

local radarPositions = {
    vector3(131.439, -1031.542, 29.43248),   -- Position du radar 1
    vector3(-429.2306, -824.7703, 31.13061), -- Position du radar 2
    vector3(-878.52, -2680.343, 20.16928),   -- Position du radar 3
    vector3(2280.522, 5887.836, 48.56339),   -- Position du radar 4
    vector3(-2582.269, 3158.99, 14.59707),   -- Position du radar 5
}

local playedSounds = {}
local function isVehicleWhitelisted(vehicle)
    local model = GetEntityModel(vehicle)
    for _, whitelisted in ipairs(whitelistVehicles) do
        if GetHashKey(whitelisted) == model then
            return true
        end
    end
    return false
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)

        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        if IsPedInAnyVehicle(playerPed, false) then
            local playerVehicle = GetVehiclePedIsIn(playerPed, false)

            if isVehicleWhitelisted(playerVehicle) then
                for _, radarPosition in pairs(radarPositions) do
                    local distanceToRadar = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, radarPosition.x,
                        radarPosition.y, radarPosition.z)

                    if distanceToRadar <= 200.0 and not playedSounds[radarPosition] then
                        SendNUIMessage({
                            transactionType = 'playSound',
                            transactionFile =
                            'https://www.voixoff-etrangeres.fr/wp-content/uploads/sites/2/voicemaker/mp3/6749cc80a41ef.mp3', -- URL du fichier audio
                            transactionVolume = 0.8                                                                          -- Volume du son
                        })

                        playedSounds[radarPosition] = true
                    elseif distanceToRadar > 200.0 and playedSounds[radarPosition] then
                        playedSounds[radarPosition] = false
                    end
                end
            else
                for _, radarPosition in pairs(radarPositions) do
                    local distanceToRadar = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, radarPosition.x,
                        radarPosition.y, radarPosition.z)

                    if distanceToRadar <= 200.0 and not playedSounds[radarPosition] then
                        SendNUIMessage({
                            transactionType = 'playSound',
                            transactionFile =
                            'https://www.voixoff-etrangeres.fr/wp-content/uploads/sites/2/voicemaker/mp3/6749cc80a41ef.mp3', -- URL du fichier audio
                            transactionVolume = 0.8                                                                          -- Volume du son
                        })

                        playedSounds[radarPosition] = true
                    elseif distanceToRadar > 200.0 and playedSounds[radarPosition] then
                        playedSounds[radarPosition] = false
                    end
                end
            end
        end
    end
end)

RegisterNetEvent('fs:radar-system:cl:flashEffect')
AddEventHandler('fs:radar-system:cl:flashEffect', function(flashPrice, flashSpeedLimit, playerSpeed)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if not isVehicleWhitelisted(vehicle) then
        local playerCoords = GetEntityCoords(playerPed)
        StartScreenEffect("pulp_credits", 300, false)
        ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.05)
        DrawLightWithRange(playerCoords.x, playerCoords.y, playerCoords.z + 2.0, 255, 255, 255, 50.0, 50.0)
        Citizen.Wait(200)

        StopScreenEffect("pulp_credits")
        StopGameplayCamShaking(true)

        print("Flash et notification - vitesse: " ..
            playerSpeed .. ", limite: " .. flashSpeedLimit .. ", amende: " .. flashPrice)

        TriggerEvent('fs:radar-system:cl:notification',
            'Vous avez été flashé à ' .. playerSpeed .. ' km/h. \n(Limite: ' .. flashSpeedLimit .. ' km/h). \n' ..
            '~r~Une amende de €' .. flashPrice .. ' a été infligée.')
    else
        print("Véhicule whitelisté, pas de flash ni d'amende.")
    end
end)

RegisterNetEvent('fs:radar-system:cl:notification')
AddEventHandler('fs:radar-system:cl:notification', function(message)
    ESX.ShowNotification(message)
end)

RegisterNetEvent('fs:radar-system:cl:notifyPolice')
AddEventHandler('fs:radar-system:cl:notifyPolice', function(coords, id)
    local playerPed = PlayerPedId()
    local pPos = GetEntityCoords(playerPed)

    PlaySoundFrontend(-1, 'OOB_Start', 'GTAO_FM_Events_Soundset', true)
    local dist = #(pPos - coords)

    local s1, s2 = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local street1 = GetStreetNameFromHashKey(s1)
    local street2 = GetStreetNameFromHashKey(s2)
    local namestreet = street1
    if s2 ~= 0 then namestreet = namestreet .. " / " .. street2 end

    namestreet = namestreet .. " (" .. math.ceil(dist) .. "m)"

    local msg = "Rue : ~p~" ..
        namestreet ..
        "\n\n~s~Un individu est actuellement en train de dégrader un radar. Intervention demandée.!\n\n~g~E~s~ Pour accepter l'appel."
    local alpha = 250
    local nappingBlip = nil
    ESX.ShowAdvancedNotification("POLICE/GN", "~b~INFOS", msg, 'CHAR_PN', 8)

    Citizen.CreateThread(function()
        local time = 10000               -- 10 secondes
        local breakThread = true
        local startTime = GetGameTimer() -- Début de l'attente

        while breakThread do
            Wait(5)

            if GetGameTimer() - startTime > 10000 then
                breakThread = false
                break
            end

            if IsControlJustPressed(0, 38) then
                ESX.TriggerServerCallback("fs:radar-system:sv:getCall", function(taked)
                    if taked then
                        ESX.ShowNotification("~r~Cet appel a déjà été pris en charge par " .. taked)
                        breakThread = false
                    else
                        local blip = AddBlipForRadius(coords.x, coords.y, coords.z, 50.0)

                        SetBlipHighDetail(blip, true)
                        SetBlipColour(blip, 1)
                        SetBlipAlpha(blip, 128)
                        SetBlipAsShortRange(blip, true)
                        SetNewWaypoint(coords.x, coords.y)

                        ESX.ShowNotification("Vous avez accepté l'appel ! \n(~b~Information: Le GPS a été défini~w~)")
                        TriggerServerEvent("fs:radar-system:sv:takeCall", id)

                        local alpha = 128

                        while alpha > 0 do
                            Citizen.Wait(125)
                            alpha = alpha - 1
                            SetBlipAlpha(blip, alpha)

                            if alpha == 0 then
                                RemoveBlip(blip)
                                break
                            end
                        end

                        breakThread = false
                    end
                end, id)

                breakThread = false
            end
        end
    end)
end)

PRLF2_Done('radar') -- PRLF_Core2 : fichier chargé jusqu'au bout
