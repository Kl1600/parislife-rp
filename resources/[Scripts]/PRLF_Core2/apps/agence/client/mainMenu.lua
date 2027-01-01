local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
ESX = exports.es_extended:getSharedObject()

local BillingProps = nil

function requestmodel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(1)
        RequestModel(model)
    end
end

function requestAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(20)
    end
end

RegisterNetEvent("esx:playerLoaded")
AddEventHandler("esx:playerLoaded", function(xPlayer)
    ESX.PlayerData = xPlayer
    TriggerServerEvent("ryze:requestProperty")
end)

RegisterNetEvent("esx:setJob")
AddEventHandler("esx:setJob", function(job)
    ESX.PlayerData.job = job
end)

Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports.es_extended:getSharedObject()
        Citizen.Wait(100)
    end

    if ESX.IsPlayerLoaded() then
        TriggerServerEvent("ryze:requestProperty")
    end
end)

Cfg_Property.pIdentifier = nil

RegisterNetEvent("ryze:requestProperty")
AddEventHandler("ryze:requestProperty", function(Property, identifier)
    Cfg_Property.ActualityProperty = Property
    if identifier ~= nil then
        Cfg_Property.pIdentifier = identifier
    end
    Cfg_Property.hasAcess = {}
    for k, v in pairs(Property) do
        for k2, v2 in pairs(json.decode(v.pKeys)) do
            if Cfg_Property.pIdentifier == k2 then
                Cfg_Property.hasAcess[v.propertyID] = true
            end
        end
    end

    if Cfg_Property.pIdentifier then
        Cfg_Property.LoadActualityProperty(Cfg_Property.pIdentifier)
    end

    if Cfg_Property.BlipsHouse ~= nil then
        for k, v in pairs(Cfg_Property.BlipsHouse) do RemoveBlip(v) end
    end
    Cfg_Property.BlipsHouse = {}
    for k, v in pairs(Cfg_Property.ActualityProperty) do
        if v.owner ~= nil and v.owner == ESX.GetPlayerData().identifier or Cfg_Property.hasAcess[v.propertyID] then
            local ownerBlips = AddBlipForCoord(json.decode(v.pEnterPos).x, json.decode(v.pEnterPos).y,
                json.decode(v.pEnterPos).z)
            SetBlipSprite(ownerBlips, 374)
            SetBlipDisplay(ownerBlips, 4)
            SetBlipScale(ownerBlips, 0.5)
            SetBlipColour(ownerBlips, 0)
            SetBlipAsShortRange(ownerBlips, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Propriété : " .. v.label)
            EndTextCommandSetBlipName(ownerBlips)
            Cfg_Property.BlipsHouse[k] = ownerBlips
        end
    end
end)

RegisterNetEvent("ryze:reconnectProperty")
AddEventHandler("ryze:reconnectProperty", function(pV)
    local pK = nil
    for k, v in pairs(Cfg_Property.ActualityProperty) do
        if v.propertyID == pV.propertyID then
            pK = k
            break
        end
    end
    Cfg_Property.inPropertyOwned(pK, pV, true)
end)

RegisterNetEvent("ryze:openMainMenu")
AddEventHandler("ryze:openMainMenu", function()
    RMenu.Add("nProperty_Main", "main_menu", RageUI.CreateMenu("", "Agence immo 🏠"))
    RMenu:Get("nProperty_Main", "main_menu").Closed = function()
        Cfg_Property.main_Menu.menuIsOpen = false
    end

    RMenu.Add("nProperty_Main", "sub_menu", RageUI.CreateMenu("", "Agence immo 🏠"))
    RMenu:Get("nProperty_Main", "sub_menu").Closed = function()
        Cfg_Property.main_Menu.menuIsOpen = false
    end

    if Cfg_Property.main_Menu.menuIsOpen then
        RageUI.CloseAll()
        Cfg_Property.main_Menu.menuIsOpen = false
    else
        Cfg_Property.main_Menu.menuIsOpen = true
        RageUI.Visible(RMenu:Get("nProperty_Main", "main_menu"), true)
        Citizen.CreateThread(function()
            Cfg_Property.changeColorIndex()
            while Cfg_Property.main_Menu.menuIsOpen do
                Citizen.Wait(0)

                RageUI.IsVisible(RMenu:Get("nProperty_Main", "main_menu"), function()
                    RageUI.Separator("~b~↓ Accès à la Tablette ↓")
                    RageUI.Line()
                    RageUI.Button("📱 Accéder à l'Interface Immobilier", nil, { RightLabel = "→→" }, true, {
                    }, RMenu:Get("nProperty_Main", "sub_menu"))
                    RageUI.Line()
                    RageUI.Button("📢 Publier une Annonce d'~g~Ouverture", nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            TriggerServerEvent("ryze:sendAnnonce", "open")
                        end
                    })
                    RageUI.Button("📢 Publier une Annonce de ~r~Fermeture", nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            TriggerServerEvent("ryze:sendAnnonce", "close")
                        end
                    })
                    RageUI.Button("📢 Publier une Annonce ~y~Personnalisée", nil, { RightLabel = "→→" }, true, {
                        onSelected = function()
                            local r = Cfg_Property.Keyboard()
                            if r ~= nil then
                                TriggerServerEvent("ryze:sendAnnonce", "custom", r)
                            else
                                Cfg_Property.Popup("~r~Veuillez saisir un champ valide !")
                            end
                        end
                    })
                end)

                RageUI.IsVisible(RMenu:Get("nProperty_Main", "sub_menu"), function()
                    if Cfg_Property.main_Menu.Colors ~= nil then
                        RageUI.Separator("↓ " ..
                            Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors] ..
                            " Gestion des Propriétés ~s~ ↓")
                        RageUI.Line()

                        -- Liste de gestion (Création ou Liste des propriétés)
                        RageUI.List("Gestion", { "Nouvelle propriété", "Propriétés existantes" },
                            Cfg_Property.main_Menu.trIndex, nil, {}, true, {
                                onListChange = function(Index, Items)
                                    Cfg_Property.main_Menu.trIndex = Index
                                end,
                                onSelected = function() end,
                            })

                        if Cfg_Property.main_Menu.trIndex == 1 then
                            RageUI.Separator("↓ " ..
                                Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors] ..
                                "Création d'une nouvelle propriété ~s~ ↓")
                            RageUI.Line()

                            -- Nom de la propriété
                            RageUI.Button("Nom de la Propriété", nil,
                                { RightLabel = Cfg_Property.main_Menu.createdProperty.label or "→→" }, true, {
                                    onSelected = function()
                                        local r = Cfg_Property.Keyboard()
                                        if r ~= nil then
                                            Cfg_Property.main_Menu.createdProperty.label = r
                                        else
                                            Cfg_Property.Popup("~r~Veuillez saisir un champ valide !")
                                        end
                                    end
                                })


                            -- Choisir l'intérieur de la propriété
                            if not Cfg_Property.main_Menu.onVisiting then
                                local properityLabel = {}
                                for k, v in pairs(Cfg_Property.main_Menu.propertyList) do
                                    table.insert(properityLabel, v.label)
                                end

                                RageUI.List("Choisir l'Intérieur", properityLabel, Cfg_Property.main_Menu.intIndex,
                                    "Appuyez sur [ENTRER] pour visiter la propriété.", {}, true, {
                                        onListChange = function(Index, Items)
                                            Cfg_Property.main_Menu.intIndex = Index
                                            Cfg_Property.main_Menu.createdProperty.pNumber = Cfg_Property.main_Menu
                                                .intIndex
                                        end,
                                        onSelected = function()
                                            Cfg_Property.main_Menu.onVisiting = true
                                            Cfg_Property.main_Menu.lastPos = GetEntityCoords(PlayerPedId())
                                            SetEntityCoords(PlayerPedId(),
                                                Cfg_Property.main_Menu.propertyList[Cfg_Property.main_Menu.intIndex]
                                                .interiorEntry.pos, false, false, false, false)
                                            SetEntityHeading(PlayerPedId(),
                                                Cfg_Property.main_Menu.propertyList[Cfg_Property.main_Menu.intIndex]
                                                .interiorEntry.heading)
                                            Cfg_Property.main_Menu.createdProperty.pNumber = Cfg_Property.main_Menu
                                                .intIndex
                                        end
                                    })
                            else
                                RageUI.Button(
                                    Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors] ..
                                    " Quitter la visite de la propriété", nil, { RightLabel = "→→" }, true, {
                                        onSelected = function()
                                            SetEntityCoords(PlayerPedId(), Cfg_Property.main_Menu.lastPos, false, false,
                                                false, false)
                                            Cfg_Property.main_Menu.onVisiting = false
                                        end
                                    })
                            end

                            -- Prix de la propriété/semaine
                            if Cfg_Property.main_Menu.intIndex then
                                if Cfg_Property.main_Menu.propertyList[Cfg_Property.main_Menu.intIndex] then
                                    RageUI.Button("Prix de la Propriété / Semaine", nil,
                                        {
                                            RightLabel = Cfg_Property.convertValue(
                                                    Cfg_Property.main_Menu.propertyList[Cfg_Property.main_Menu.intIndex]
                                                    .price, "€") or
                                                "Aucun"
                                        }, true, {})
                                end
                            end

                            -- Définir l'entrée de la propriété
                            RageUI.Button("Définir l'Entrée de la Propriété", nil, { RightLabel = "→→" }, true, {
                                onSelected = function()
                                    Cfg_Property.main_Menu.createdProperty.pEnterPos = GetEntityCoords(PlayerPedId())
                                    Cfg_Property.main_Menu.markersPreview["pEnter"] = {
                                        pos = Cfg_Property.main_Menu
                                            .createdProperty.pEnterPos,
                                        message =
                                        "~b~TYPE D'INTÉRACTION~s~\n- Point d'entré de la propriété"
                                    }
                                end
                            })


                            RageUI.Checkbox("Souhaitez vous un garage ? ~r~(RSA ONLY)", nil,
                                Cfg_Property.main_Menu.createdProperty.activeGarage, {}, {
                                    onChecked = function()
                                        Cfg_Property.main_Menu.createdProperty.activeGarage = true
                                    end,
                                    onUnChecked = function()
                                        Cfg_Property.main_Menu.createdProperty.activeGarage = false
                                    end
                                })

                            if Cfg_Property.main_Menu.createdProperty.activeGarage then
                                RageUI.Line()
                                RageUI.Button("Définir l'Entrée du Garage", nil, { RightLabel = "→→" }, true, {
                                    onSelected = function()
                                        Cfg_Property.main_Menu.createdProperty.gEnterPos = GetEntityCoords(PlayerPedId())
                                        Cfg_Property.main_Menu.markersPreview["gEnter"] = {
                                            pos = Cfg_Property.main_Menu
                                                .createdProperty.gEnterPos,
                                            message =
                                            "~b~TYPE D'INTÉRACTION~s~\n- Point d'entré du garage"
                                        }
                                    end
                                })

                                -- Garage Places
                                RageUI.List("Nombre de Places dans le Garage", Cfg_Property.main_Menu.garagePlacesList,
                                    Cfg_Property.main_Menu.gIndex, nil, {}, true, {
                                        onListChange = function(Index, Items)
                                            Cfg_Property.main_Menu.gIndex = Index
                                            Cfg_Property.main_Menu.createdProperty.gPlaces = Cfg_Property.main_Menu
                                                .garagePlacesList[Cfg_Property.main_Menu.gIndex]
                                        end,
                                        onSelected = function() end
                                    })

                                RageUI.Line()
                            end

                            -- Capacité du coffre
                            RageUI.List("Capacité du Coffre (KG)", Cfg_Property.main_Menu.capacityList,
                                Cfg_Property.main_Menu.stockIndex, nil, {}, true, {
                                    onListChange = function(Index, Items)
                                        Cfg_Property.main_Menu.stockIndex = Index
                                        Cfg_Property.main_Menu.createdProperty.stockCapacity = Cfg_Property.main_Menu
                                            .capacityList[Cfg_Property.main_Menu.stockIndex]
                                    end,
                                    onSelected = function() end
                                })

                            -- Checkbox pour prévisualiser les points d'interaction
                            RageUI.Checkbox("Prévisualiser les Points d'Intéraction", nil,
                                Cfg_Property.main_Menu.viewMarkers, {}, {
                                    onChecked = function()
                                        Cfg_Property.main_Menu.viewMarkers = true
                                        Cfg_Property.viewMakers()
                                    end,
                                    onUnChecked = function()
                                        Cfg_Property.main_Menu.viewMarkers = false
                                    end
                                })

                            -- Confirmation création propriété
                            RageUI.Separator("↓ " ..
                                Cfg_Property.main_Menu.ColorsTwo[Cfg_Property.main_Menu.MainColors] ..
                                " Confirmation de la Création ~s~ ↓")
                            RageUI.Line()
                            RageUI.Button("Valider et Sauvegarder", nil, { RightLabel = "→→" },
                                Cfg_Property.canCreateProperty(), {
                                    onSelected = function()
                                        TriggerServerEvent("ryze:createProperty", Cfg_Property.main_Menu.createdProperty)
                                        Cfg_Property.main_Menu.createdProperty = {
                                            pNumber = 1,
                                            gPlaces = 2,
                                            stockCapacity = 200,
                                            activeGarage = false
                                        }
                                        if Cfg_Property.main_Menu.onVisiting then
                                            SetEntityCoords(PlayerPedId(), Cfg_Property.main_Menu.lastPos, false, false,
                                                false, false)
                                            Cfg_Property.main_Menu.onVisiting = false
                                        end
                                        Cfg_Property.main_Menu.viewMarkers = false
                                        Cfg_Property.main_Menu.trIndex = 1
                                        Cfg_Property.main_Menu.intIndex = 1
                                        Cfg_Property.main_Menu.gIndex = 1
                                        Cfg_Property.main_Menu.stockIndex = 1
                                    end
                                })
                        else
                            local pCount = 0
                            if pCount > 0 then
                                RageUI.Separator("↓ " ..
                                    Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors] ..
                                    " Liste des Propriétés Créées ~s~ ↓")
                                RageUI.Line()
                            end

                            for k, v in pairs(Cfg_Property.ActualityProperty) do
                                pCount = pCount + 1
                                local canAcces = true
                                if v.owner then
                                    canAcces = false
                                end

                                RageUI.List("[~b~" .. k .. "~s~] - " .. v.label .. "",
                                    { "Facturer", "Attribuer", "Mettre GPS", "Supprimer", "Expulser" },
                                    Cfg_Property.main_Menu.pIndex,
                                    "Information propriété: \nOccupé: ~b~" ..
                                    (canAcces and "Non" or "Oui") ..
                                    "\n~w~Prix défini: ~b~" ..
                                    Cfg_Property.main_Menu.propertyList[tonumber(v.pNumber)].price .. "€", {}, true, {
                                        onListChange = function(Index, Items)
                                            Cfg_Property.main_Menu.pIndex = Index
                                        end,
                                        onSelected = function()
                                            local player, distance = ESX.Game.GetClosestPlayer()
                                            if Cfg_Property.main_Menu.pIndex == 1 then
                                                if canAcces then
                                                    if BillingProps == nil then
                                                        local ped = PlayerPedId()
                                                        local coords = GetEntityCoords(ped)
                                                        requestmodel('bzzz_prop_payment_terminal', 300)
                                                        requestAnim('cellphone@', 100)
                                                        BillingProps = CreateObject(`bzzz_prop_payment_terminal`,
                                                            coords.x,
                                                            coords.y, coords.z, true, true, false)
                                                        AttachEntityToEntity(BillingProps, ped,
                                                            GetPedBoneIndex(ped, 57005),
                                                            0.18, 0.01, 0.0, -54.0, 220.0, 43.0, false, false, false,
                                                            false,
                                                            1, true)
                                                        TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0,
                                                            1.0,
                                                            -1, 49, 0, false, false, false)
                                                    end
                                                    Wait(2000)
                                                    if player ~= -1 and distance <= 3.0 then
                                                        TriggerServerEvent("esx_billing:sendBill",
                                                            GetPlayerServerId(player),
                                                            "society_realestateagent", "Agent Immobilier",
                                                            Cfg_Property.main_Menu.propertyList[tonumber(v.pNumber)]
                                                            .price or
                                                            20)
                                                    else
                                                        TriggerServerEvent("esx_billing:sendBill",
                                                            GetPlayerServerId(PlayerId()), "society_realestateagent",
                                                            "Agent Immobilier",
                                                            Cfg_Property.main_Menu.propertyList[tonumber(v.pNumber)]
                                                            .price or
                                                            20)
                                                    end

                                                    Cfg_Property.Popup("Vous avez envoyé une facture")
                                                    Wait(5000)
                                                    DeleteEntity(BillingProps)
                                                    ClearPedTasks(PlayerPedId())
                                                    BillingProps = nil
                                                else
                                                    ESX.ShowNotification("~r~Cette propriété est actuellement occupé !")
                                                end
                                            elseif Cfg_Property.main_Menu.pIndex == 2 then
                                                if player ~= -1 and distance <= 3.0 then
                                                    ESX.TriggerServerCallback("ryze:buy", function(data)
                                                        if data then
                                                            RageUI.CloseAll()
                                                            Cfg_Property.main_Menu.menuIsOpen = false
                                                        end
                                                    end, v.propertyID, GetPlayerServerId(player), v.pNumber)
                                                else
                                                    ESX.TriggerServerCallback("ryze:buy", function(data)
                                                        if data then
                                                            RageUI.CloseAll()
                                                            Cfg_Property.main_Menu.menuIsOpen = false
                                                        end
                                                    end, v.propertyID, GetPlayerServerId(PlayerId()), v.pNumber)
                                                end
                                            elseif Cfg_Property.main_Menu.pIndex == 3 then
                                                SetNewWaypoint(json.decode(v.pEnterPos).x, json.decode(v.pEnterPos).y)
                                                Cfg_Property.Popup(
                                                    "L'itinéraire vers la ~b~propriété~s~ a été mis sur votre GPS !")
                                            elseif Cfg_Property.main_Menu.pIndex == 4 then
                                                -- ParislifeRP : le patron peut supprimer la propriété si le propriétaire est en face de lui
                                                local pJob = ESX.GetPlayerData().job
                                                if pJob and pJob.name == "realestateagent" and pJob.grade_name == "boss" then
                                                    if not v.owner then
                                                        ESX.ShowNotification("~r~Cette propriété n'a pas de propriétaire.")
                                                    elseif player ~= -1 and distance <= 3.0 then
                                                        local confirm = PRLF_KeyboardInput("Tapez OUI pour supprimer : " .. v.label, "", 3)
                                                        if confirm and string.upper(confirm) == "OUI" then
                                                            TriggerServerEvent("ryze:deletePropertyOwnerFront", v.propertyID, GetPlayerServerId(player))
                                                        else
                                                            ESX.ShowNotification("~r~Suppression annulée.")
                                                        end
                                                    else
                                                        ESX.ShowNotification("~r~Le propriétaire doit être en face de vous (moins de 3 m).")
                                                    end
                                                else
                                                    ESX.ShowNotification(
                                                        "Si vous voulez Supprimer cette propriété vous devez faire un ticket sur discord en précisant la raison !")
                                                end
                                            elseif Cfg_Property.main_Menu.pIndex == 5 then
                                                ESX.ShowNotification(
                                                    "Si vous voulez expulser cette personne vous devez faire un ticket sur discord en précisant la raison !")
                                            end
                                        end
                                    })
                            end

                            if pCount == 0 then
                                RageUI.Separator("")
                                RageUI.Separator(Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors] ..
                                    "Aucune propriété créée")
                                RageUI.Separator("")
                            end
                        end
                    end
                end)
            end
        end)
    end
end)
RegisterNetEvent("ryze:refreshPropertyInventory")
AddEventHandler("ryze:refreshPropertyInventory", function(propertyInv, pInv, propertyWeight)
    Cfg_Property.main_Menu.propertyInv = propertyInv
    Cfg_Property.main_Menu.pInv = pInv
    Cfg_Property.main_Menu.pWeight = propertyWeight
end)
RegisterNetEvent("ryze:refreshPropertyPlayers")
AddEventHandler("ryze:refreshPropertyPlayers", function(propertyPlayers)
    Cfg_Property.main_Menu.playersInProperty = propertyPlayers
end)
RegisterNetEvent("ryze:clochInProperty")
AddEventHandler("ryze:clochInProperty", function(pPed, pID, pNumber)
    local pEnter = {}
    local waitEnter = false
    Cfg_Property.Popup("Une personne ~b~souhaite~s~ rentrer chez vous.\n- [~b~E~s~] pour le faire renter")
    Citizen.CreateThread(function()
        waitEnter = true
        Citizen.SetTimeout(7500, function()
            waitEnter = false
        end)
        while waitEnter do
            Citizen.Wait(0)
            if IsControlJustPressed(0, 51) then
                Cfg_Property.Popup("Vous avez ~b~accepté~s~ l'entrée de la personnee !")
                TriggerServerEvent("ryze:acceptEnter", pPed, pID, pNumber)
            end
        end
    end)
end)
RegisterNetEvent("ryze:acceptEnter")
AddEventHandler("ryze:acceptEnter", function(pID, pNumber)
    Citizen.CreateThread(function()
        Cfg_Property.Popup("Vous êtes entrer dans la ~b~propriété")
        local actualityP = Cfg_Property.main_Menu.propertyList[tonumber(pNumber)]
        Cfg_Property.main_Menu.onVisiting = true
        Cfg_Property.main_Menu.lastPos = GetEntityCoords(PlayerPedId())
        SetEntityCoords(PlayerPedId(), actualityP.interiorEntry.pos, false, false, false, false)
        SetEntityHeading(PlayerPedId(), actualityP.interiorEntry.heading)
        while Cfg_Property.main_Menu.onVisiting do
            Citizen.Wait(0)
            local onVisisteDistance = {}
            onVisisteDistance["pExit"] = GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()),
                actualityP.interiorExit.pos, true)
            if onVisisteDistance["pExit"] < 10.0 then
                DrawMarker(22, actualityP.interiorExit.pos, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 0.45, 0.45, 0.45,
                    actualityP.interiorExit.colorsMarker.r, actualityP.interiorExit.colorsMarker.g,
                    actualityP.interiorExit.colorsMarker.b, 255, 55555, false, true, 2, false, false, false, false)
                if onVisisteDistance["pExit"] < 1.2 then
                    Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour sortir de la propriété")
                    if IsControlJustPressed(0, 38) then
                        Cfg_Property.main_Menu.onVisiting = false
                    end
                end
            end
        end
        TriggerServerEvent("ryze:exitProperty", pID)
        Cfg_Property.Popup("Vous êtes sortie de la ~b~propriété")
        SetEntityCoords(PlayerPedId(), Cfg_Property.main_Menu.lastPos, false, false, false, false)
        actualityP = nil
    end)
end)
RegisterNetEvent("ryze:kickFromProperty")
AddEventHandler("ryze:kickFromProperty", function()
    Cfg_Property.main_Menu.onVisiting = false
    Cfg_Property.Popup("~r~Vous avez été expulser de la propriété")
end)
RegisterNetEvent("ryze:Popup")
AddEventHandler("ryze:Popup", function(txt)
    ClearPrints()
    SetNotificationBackgroundColor(140)
    SetNotificationTextEntry("pPopup")
    AddTextEntry("pPopup", txt)
    DrawNotification(false, true)
end)
Cfg_Property.Popup = function(txt)
    ESX.ShowNotification(txt)
end
Cfg_Property.viewMakers = function()
    Citizen.CreateThread(function()
        while Cfg_Property.main_Menu.viewMarkers do
            Citizen.Wait(0)
            for k, v in pairs(Cfg_Property.main_Menu.propertyList[Cfg_Property.main_Menu.intIndex].viewMarkers) do
                local dst = GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), v.pos, true)
                DrawMarker(22, v.pos, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 0.45, 0.45, 0.45, v.colorsMarker.r, v.colorsMarker.g,
                    v.colorsMarker.b, 255, 55555, false, true, 2, false, false, false, false)
                if dst < 1.2 then
                    Cfg_Property.ShowFloatingHelpNotification(v.helpMessage, v.pos)
                end
            end
            for k, v in pairs(Cfg_Property.main_Menu.markersPreview) do
                local dst = GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), v.pos, true)
                DrawMarker(22, v.pos.x, v.pos.y, v.pos.z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 0.45, 0.45, 0.45, 255, 0, 0, 255,
                    55555, false, true, 2, false, false, false, false)
                if dst < 1.5 then
                    Cfg_Property.ShowFloatingHelpNotification(v.message, v.pos)
                end
            end
        end
    end)
end
Cfg_Property.canCreateProperty = function()
    return Cfg_Property.main_Menu.createdProperty.label ~= nil and
        Cfg_Property.main_Menu.createdProperty.pEnterPos ~= nil and
        (Cfg_Property.main_Menu.createdProperty.gEnterPos ~= nil or Cfg_Property.main_Menu.createdProperty.activeGarage == false)
end
Cfg_Property.convertValue = function(a, b)
    if a == nil then return false else return a .. b end
end
Cfg_Property.HelpNotif = function(msg)
    AddTextEntry("pHelpNotif", msg)
    BeginTextCommandDisplayHelp("pHelpNotif")
    EndTextCommandDisplayHelp(0, false, true, -1)
end
Cfg_Property.ShowFloatingHelpNotification = function(msg, coords)
    AddTextEntry("ShowFloatingHelpNotification", msg)
    SetFloatingHelpTextWorldPosition(1, coords)
    SetFloatingHelpTextStyle(1, 1, 2, -1, 3, 0)
    BeginTextCommandDisplayHelp("ShowFloatingHelpNotification")
    EndTextCommandDisplayHelp(2, false, false, -1)
end
Cfg_Property.Keyboard = function()
    -- ParislifeRP : fenêtre de saisie Parislife (contour bleu) à la place du clavier GTA
    return PRLF_KeyboardInput("Agence immo 🏠", "", 150)
end
Cfg_Property.changeColorIndex = function()
    Citizen.CreateThread(function()
        Cfg_Property.main_Menu.Colors = { "~p~", "~r~", "~o~", "~y~", "~c~", "~g~", "~b~" }
        Cfg_Property.main_Menu.ColorsTwo = { "~r~", "~p~", "~y~", "~o~", "~g~", "~b~", "~c~" }
        Cfg_Property.main_Menu.MainColors = 1
        if Cfg_Property.main_Menu.menuIsOpen then
            while Cfg_Property.main_Menu.menuIsOpen do
                Citizen.Wait(500)
                Cfg_Property.main_Menu.MainColors = Cfg_Property.main_Menu.MainColors + 1
                if Cfg_Property.main_Menu.MainColors > #Cfg_Property.main_Menu.Colors then Cfg_Property.main_Menu.MainColors = 1 end
            end
        elseif Cfg_Property.main_Menu.viewMenuIsOpen then
            while Cfg_Property.main_Menu.viewMenuIsOpen do
                Citizen.Wait(500)
                Cfg_Property.main_Menu.MainColors = Cfg_Property.main_Menu.MainColors + 1
                if Cfg_Property.main_Menu.MainColors > #Cfg_Property.main_Menu.Colors then Cfg_Property.main_Menu.MainColors = 1 end
            end
        elseif Cfg_Property.main_Menu.ownedMenuIsOpen then
            while Cfg_Property.main_Menu.ownedMenuIsOpen do
                Citizen.Wait(500)
                Cfg_Property.main_Menu.MainColors = Cfg_Property.main_Menu.MainColors + 1
                if Cfg_Property.main_Menu.MainColors > #Cfg_Property.main_Menu.Colors then Cfg_Property.main_Menu.MainColors = 1 end
            end
        elseif Cfg_Property.main_Menu.manageMenuIsOpen then
            while Cfg_Property.main_Menu.manageMenuIsOpen do
                Citizen.Wait(500)
                Cfg_Property.main_Menu.MainColors = Cfg_Property.main_Menu.MainColors + 1
                if Cfg_Property.main_Menu.MainColors > #Cfg_Property.main_Menu.Colors then Cfg_Property.main_Menu.MainColors = 1 end
            end
        elseif Cfg_Property.main_Menu.dressingMenuIsOpen then
            while Cfg_Property.main_Menu.dressingMenuIsOpen do
                Citizen.Wait(500)
                Cfg_Property.main_Menu.MainColors = Cfg_Property.main_Menu.MainColors + 1
                if Cfg_Property.main_Menu.MainColors > #Cfg_Property.main_Menu.Colors then Cfg_Property.main_Menu.MainColors = 1 end
            end
        end
    end)
end


RegisterCommand("openProperty", function()
    local rData = ESX.GetPlayerData()
    if rData and rData.job and rData.job.name == "realestateagent" then
        TriggerEvent("ryze:openMainMenu")
    end
end)
RegisterKeyMapping("openProperty", "Menu intéraction de l'Agence immo", "keyboard", "F6")

PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
