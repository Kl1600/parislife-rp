-- variables gardées dans ce go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_ENV = PRLF_GOFAST_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_ENV

-- =====================================================================
--  GoFast : client
--  ParislifeRP : bulle « E … », notifications dNotif, appel police par le système d'appels,
--  plus de rprogress, cooldown et récompense gérés par le serveur
-- =====================================================================
-- ESX vient de PRLF_discordRPC (ses notifications passent déjà par dNotif)
local Lang = Config.Message[Config.Locales]
local isUIOpen = false
local delivered = false
local running = false
local destinationBlip = nil

-- attente simple (remplace la roue de progression rprogress), joueur figé
local function waitFrozen(ms, ped, veh)
    if ped then FreezeEntityPosition(ped, true) end
    if veh and veh ~= 0 then FreezeEntityPosition(veh, true) end
    Wait(ms or 0)
    if ped then FreezeEntityPosition(ped, false) end
    if veh and veh ~= 0 then FreezeEntityPosition(veh, false) end
end

-- prix affiché dans le menu (« 2000 - 2600 » pour une fourchette)
local function priceText(r)
    if type(r) == 'table' then return ('%d - %d'):format(r[1], r[2]) end
    return tostring(r)
end

-- point de départ : marqueur + bulle « E GoFast »
CreateThread(function()
    local marker = Config.Position.Marker
    local pos = marker.Position
    while true do
        local sleep = 750
        local coords = GetEntityCoords(PlayerPedId())
        local dist = #(coords - pos)
        if dist < 15.0 then
            sleep = 0
            DrawMarker(marker.DrawMarker, pos.x, pos.y, pos.z, 0, 0, 0, 0, 0, 0,
                marker.SizeMarker.x, marker.SizeMarker.y, marker.SizeMarker.z,
                marker.ColorMarker.r, marker.ColorMarker.g, marker.ColorMarker.b, marker.ColorMarker.a, 0, 0, 0, 0)
            if dist < 2.0 and not isUIOpen and not running then
                PRLF_DrawPill(vector3(pos.x, pos.y, pos.z + 0.9), 'E', 'GoFast')
                if IsControlJustReleased(0, 38) then
                    isUIOpen = true
                    SetNuiFocus(true, true)
                    SendNUIMessage({
                        type = 'gofast:showUI',
                        prixFacile = priceText(Config.Livraison.facile.reward),
                        prixMoyen = priceText(Config.Livraison.moyen.reward),
                        prixDifficile = priceText(Config.Livraison.difficile.reward),
                    })
                end
            end
        end
        Wait(sleep)
    end
end)

local function closeUI()
    isUIOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'gofast:hideUI' })
end

RegisterNUICallback('gofast:closeUI', function(_, cb) closeUI(); cb('ok') end)
RegisterNUICallback('gofast:removeNuiFocus', function(_, cb) closeUI(); cb('ok') end)

-- compte à rebours en bas à droite (boutons d'instruction de GTA)
local function drawTimer(endAt, stopWhen)
    local handle = RequestScaleformMovie('INSTRUCTIONAL_BUTTONS')
    while not HasScaleformMovieLoaded(handle) do Wait(0) end
    while GetGameTimer() < endAt do
        if stopWhen and stopWhen() then break end
        local left = endAt - GetGameTimer()
        CallScaleformMovieMethod(handle, 'CLEAR_ALL')
        BeginScaleformMovieMethod(handle, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(1)
        ScaleformMovieMethodAddParamPlayerNameString(('Temps restant: %02d:%02d'):format(math.floor(left / 60000), math.floor((left % 60000) / 1000)))
        EndScaleformMovieMethod()
        CallScaleformMovieMethod(handle, 'DRAW_INSTRUCTIONAL_BUTTONS')
        DrawScaleformMovieFullscreen(handle, 255, 255, 255, 255, 0)
        Wait(0)
    end
    SetScaleformMovieAsNoLongerNeeded(handle)
end

local function destroyVehicle(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    SetVehicleEngineHealth(vehicle, 0)
    SetVehicleBodyHealth(vehicle, 0)
    SetVehicleFuelLevel(vehicle, 0)
    SetVehicleDoorsLocked(vehicle, 2)
    if Config.MacronExplosion then
        ESX.ShowNotification(Lang.MacronExplosion)
        Wait(1000)
        SendNUIMessage({ action = 'gofast:playSound', volume = 0.7 })
        Wait(4000)
        AddExplosion(GetEntityCoords(vehicle), 4, 1.0, true, false, 1.0, false)
    end
end

RegisterNUICallback('gofast:selectedLevel', function(data, cb)
    cb('ok')
    closeUI()
    local level = data and data.level
    if not Config.Livraison[level] or running then return end

    -- le serveur vérifie le cooldown, la police, la distance, et prévient la police
    if not lib.callback.await('gofast:start', false, level) then return end

    running, delivered = true, false
    local vehicleModel = GetHashKey(Config.SpawnVehicle[level])
    local livraisonCoords = Config.Livraison[level].coords

    RequestModel(vehicleModel)
    while not HasModelLoaded(vehicleModel) do Wait(0) end
    local spawn = Config.SpawnVehicle.Position[1]
    local vehicle = CreateVehicle(vehicleModel, spawn.x, spawn.y, spawn.z, spawn.w, true, false)
    Wait(100)
    local plate = GetVehicleNumberPlateText(vehicle)
    local ped = PlayerPedId()
    SetPedIntoVehicle(ped, vehicle, -1)
    SetModelAsNoLongerNeeded(vehicleModel)

    -- temps de livraison
    CreateThread(function()
        drawTimer(GetGameTimer() + Config.LivraisonTime * 60 * 1000, function() return delivered end)
        if not delivered then
            ESX.ShowNotification("~r~Le temps de livraison est écoulé. Vous avez échoué à livrer le véhicule.")
            if destinationBlip then RemoveBlip(destinationBlip) destinationBlip = nil end
            if Config.MacronExplosion then destroyVehicle(vehicle) end
            running = false
        end
    end)

    -- chargement de la drogue
    ESX.ShowNotification(Lang.GetItem)
    waitFrozen(Config.Timer[level], nil, vehicle)
    TriggerServerEvent('gofast:coffreitem', plate)
    ESX.ShowNotification(Lang.Start)

    destinationBlip = AddBlipForCoord(livraisonCoords.x, livraisonCoords.y, livraisonCoords.z)
    SetBlipRoute(destinationBlip, true)
    SetBlipColour(destinationBlip, 5)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('GoFast')
    EndTextCommandSetBlipName(destinationBlip)

    -- point de livraison : bulle « E Livrer »
    CreateThread(function()
        local lockedUntil = 0
        while running and not delivered do
            local sleep = 500
            local p = PlayerPedId()
            local dist = #(GetEntityCoords(p) - livraisonCoords)
            if dist < 30.0 then sleep = 0 end
            if dist < 5.0 then
                PRLF_DrawPill(vector3(livraisonCoords.x, livraisonCoords.y, livraisonCoords.z + 1.0), 'E', 'Livrer la marchandise')
                if IsControlJustReleased(0, 38) and GetGameTimer() > lockedUntil then
                    lockedUntil = GetGameTimer() + 3000
                    if not IsPedInAnyVehicle(p, false) then
                        ESX.ShowNotification(Lang.NoVehicleLivraison)
                    elseif GetVehicleNumberPlateText(GetVehiclePedIsIn(p, false)) ~= plate then
                        ESX.ShowNotification(Lang.NotCar)
                    else
                        TriggerServerEvent('gofast:deliver')
                    end
                end
            end
            Wait(sleep)
        end
    end)
end)

-- livraison acceptée par le serveur
RegisterNetEvent('gofast:rprogress', function(level)
    delivered = true
    if destinationBlip then RemoveBlip(destinationBlip) destinationBlip = nil end

    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    ESX.ShowNotification('~b~Déchargement de la marchandise...')
    waitFrozen(Config.Livraison[level].timer, nil, vehicle)

    ESX.ShowNotification(Lang.DeleteVehicle:format(math.floor(Config.DurationSupprimerVehicle)))
    CreateThread(function()
        drawTimer(GetGameTimer() + (Config.DurationSupprimerVehicle or 1) * 60000)
        destroyVehicle(vehicle)
        running = false
        Wait(30000)
        if DoesEntityExist(vehicle) then DeleteEntity(vehicle) end
    end)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if isUIOpen then SetNuiFocus(false, false) end
    if destinationBlip then RemoveBlip(destinationBlip) end
end)
