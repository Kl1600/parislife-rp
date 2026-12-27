local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
ESX = exports.es_extended:getSharedObject()

local function HandlePropertyInteraction(v, identifier, interactWait)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local pEnterPos = json.decode(v.pEnterPos)
    local distance = #(playerCoords - vector3(pEnterPos.x, pEnterPos.y, pEnterPos.z))

    if distance < 10.0 then
        interactWait = 1
        DrawMarker(25, pEnterPos.x, pEnterPos.y, pEnterPos.z - 1.0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 255, 255, 255, 100, false, false, 2, false, nil, nil, false)

        if distance < 1.5 then
            Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour " .. (v.owner and "intéragir avec" or "voir") .. " la propriété" .. (v.owner and (" ~b~" .. v.label) or ""))
            if IsControlJustPressed(0, 38) then
                if v.owner or v.owner ~= nil then
                    Cfg_Property.openPropertyMenu(k, v)
                else
                    Cfg_Property.openBuyingMenu(v.propertyID, v.pNumber)
                end
            end
        end
    end
    return interactWait
end

local function HandleGarageInteraction(v, identifier, interactWait)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local gEnterPos = json.decode(v.gEnterPos)
    if gEnterPos then
        local distance = #(playerCoords - vector3(gEnterPos.x, gEnterPos.y, gEnterPos.z))

        if distance < 15.0 then
            interactWait = 1
            DrawMarker(25, gEnterPos.x, gEnterPos.y, gEnterPos.z - 1.0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 255, 255, 255, 100)

            if IsPedInAnyVehicle(PlayerPedId(), false) and GetPedInVehicleSeat(GetVehiclePedIsIn(PlayerPedId(), false), -1) == PlayerPedId() then
                if distance < 7.5 then
                    Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour ranger le véhicule dans votre garage")
                    if IsControlJustPressed(0, 38) then
                        if (tonumber(v.gPlaces) - #json.decode(v.pVehicules)) <= 0 then
                            Cfg_Property.Popup("Votre garage ne contient pas d'emplacement libre pour stocker ce véhicule !")
                        else
                            TriggerServerEvent("ryze:addVehiculeInProperty", GetVehicleNumberPlateText(GetVehiclePedIsIn(PlayerPedId(), false)), ESX.Game.GetVehicleProperties(GetVehiclePedIsIn(PlayerPedId(), false)), v.propertyID, NetworkGetNetworkIdFromEntity(GetVehiclePedIsIn(PlayerPedId(), false)))
                        end
                    end
                end
            elseif distance < 1.5 then
                Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour intéragir avec votre garage")
                if IsControlJustPressed(0, 38) then
                    TriggerServerEvent("ryze:SetPlayerInBucket", (100+tonumber(v.propertyID)))
                    local crtVehicule = {}
                    Cfg_Property.inGarage = true
                    Cfg_Property.lastPostion = GetEntityCoords(PlayerPedId())
                    DoScreenFadeOut(750)
                    while not IsScreenFadedOut() do Wait(0) end
                    SetEntityCoords(PlayerPedId(), Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].tpPos)
                    for vehiculeID,vehicule in pairs(json.decode(v.pVehicules)) do
                        RequestModel(vehicule.props.model)
                        while not HasModelLoaded(vehicule.props.model) do
                            Wait(1)
                        end
                        local vehicle = CreateVehicle(vehicule.props.model, Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].vehiculeSpawner[vehiculeID].pos, Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].vehiculeSpawner[vehiculeID].heading, false, false)
                        ESX.Game.SetVehicleProperties(vehicle, vehicule.props)
                        SetVehicleUndriveable(vehicle, true)
                        crtVehicule[vehiculeID] = vehicle
                    end
                    DoScreenFadeIn(1500)
                    while Cfg_Property.inGarage do
                        Citizen.Wait(0)                 
                        if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].tpExit, true) < 10.0 then
                            DrawMarker(25, Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].tpExit, nil, nil, nil, nil, nil, nil, 1.0 , 1.0, 1.0, 255, 255, 255, 100)
                            if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), Cfg_Property.garageInteriorsInfos[tonumber(v.gPlaces)].tpExit, true) < 1.5 then
                                Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour sortir de votre garage")
                                if IsControlJustPressed(0, 38) then
                                    DoScreenFadeOut(750)
                                    while not IsScreenFadedOut() do Wait(0) end
                                    DoScreenFadeIn(800)
                                    SetEntityCoords(PlayerPedId(), Cfg_Property.lastPostion, false, false, false, false)
                                    Cfg_Property.inGarage = false
                                end
                            end
                        end
                        if IsPedInAnyVehicle(PlayerPedId(), false) then
                            Cfg_Property.HelpNotif("Appuyez sur ~INPUT_FRONTEND_RDOWN~ pour sortir le véhicule du garage")
                            if IsControlJustPressed(0, 191) then
                                local props = ESX.Game.GetVehicleProperties(GetVehiclePedIsIn(PlayerPedId()))
                                for vehiculeID,vehicule in pairs(json.decode(v.pVehicules)) do
                                    if props.plate == vehicule.props.plate then
                                        TriggerServerEvent("ryze:outVehiculeFromProperty", v.propertyID, vehiculeID)
                                        Cfg_Property.inGarage = false
                                        Citizen.CreateThread(function()
                                            DoScreenFadeOut(750)
                                            while not IsScreenFadedOut() do Wait(0) end
                                            DoScreenFadeIn(800)
                                            RequestModel(props.model)
                                            while not HasModelLoaded(props.model) do Wait(1) end
                                            SetEntityCoords(PlayerPedId(), Cfg_Property.lastPostion, false, false, false, false)
                                            local vehicle = CreateVehicle(props.model, GetEntityCoords(PlayerPedId()), 10, true, true)
                                            TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
                                            ESX.Game.SetVehicleProperties(vehicle, props)
                                        end)
                                    end
                                end
                            end
                        end
                    end
                    Citizen.SetTimeout(1200, function()
                        for k,v in pairs(crtVehicule) do
                            if DoesEntityExist(v) then
                                DeleteEntity(v)
                            end
                        end
                    end)
                    TriggerServerEvent("ryze:SetPlayerInBucket", 0)
                end
            end
        end
    end
    return interactWait
end

Cfg_Property.isPropertyThreadRunning = false

Cfg_Property.LoadActualityProperty = function(identifier)
    if Cfg_Property.isPropertyThreadRunning then return end
    Cfg_Property.isPropertyThreadRunning = true

    Citizen.CreateThread(function()
        while true do
            local interactWait = 750
            local playerCoords = GetEntityCoords(PlayerPedId())

            if Cfg_Property.ActualityProperty then
                for k, v in pairs(Cfg_Property.ActualityProperty) do
                    if v.owner == nil then
                        interactWait = HandlePropertyInteraction(v, identifier.identifier, interactWait)
                        interactWait = HandleGarageInteraction(v, identifier.identifier, interactWait)
                    elseif v.owner == identifier.identifier then
                        interactWait = HandlePropertyInteraction(v, identifier.identifier, interactWait)
                        interactWait = HandleGarageInteraction(v, identifier.identifier, interactWait)
                    else
                        interactWait = HandlePropertyInteraction(v, identifier.identifier, interactWait)
                    end
                end
            end

            Citizen.Wait(interactWait)
        end
    end)
end
PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
