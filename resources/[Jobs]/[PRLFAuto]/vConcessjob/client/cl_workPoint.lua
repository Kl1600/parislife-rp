nomcategorie = nomcategorie or ""

Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Citizen.Wait(10)
    end

    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end

    ESX.PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

function numberToPrice(number)
    return ESX.Math.GroupDigits(ESX.Math.Round(number))
end

SpawnVehicle = vector4(-84.1138, 84.7902, 71.2032, 150.0584)

RegisterNetEvent("ryze:newCar")
AddEventHandler("ryze:newCar", function(id, modele, data)
    ESX.Game.SpawnVehicle(modele, SpawnVehicle, SpawnVehicle.w, function(veh)
        FreezeEntityPosition(veh, true)

        local plaque = data.plate
        local vehicleProps = ESX.Game.GetVehicleProperties(veh)

        vehicleProps.plate = plaque
        vehicleProps.salesperson = data.salesperson
        vehicleProps.price = data.price
        vehicleProps.name = data.name

        vehicle = veh

        SetVehicleNumberPlateText(veh, plaque)
        SetVehicleDoorsLocked(veh, 2)
        FreezeEntityPosition(veh, false)

        TriggerServerEvent('ryze_cardealer:sellVehiclePlayer', id, vehicleProps)
    end)

    Citizen.CreateThread(function()
        local inAction = true
        while inAction do
            Citizen.Wait(0)

            if DoesEntityExist(veh) then
                local vehicleCoords = GetEntityCoords(veh)
                local playerCoords = GetEntityCoords(PlayerPedId())
                local distance = #(playerCoords - vehicleCoords)

                if distance <= 20.0 then
                    DrawMarker(2, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z + 2.5, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0,
                        1.0, 1.0, 1.0, 255, 255, 255, 170, false, true, 2, false, nil, nil, false)

                    if distance <= 2.0 or IsPedInVehicle(PlayerPedId(), veh, false) then
                        inAction = false
                    end
                end
            else
                inAction = false
            end
        end
    end)
end)


RegisterNetEvent("ryze:askAPlayerVehicule")
AddEventHandler("ryze:askAPlayerVehicule", function(id, price, nom, sender, senderID)
    local sellPrice = ESX.Math.Round(price * 1.10)

    ConcessNotify(
        "Proposition d'achat d'un véhicule :\nModèle : ~b~" .. nom ..
        "~s~\nPrix : ~b~" .. numberToPrice(sellPrice) .. "€~s~\nVendeur : ~b~" .. sender ..
        "~s~\n~g~E~s~ pour acheter",
        "Achat d'un nouveau véhicule", 10000
    )

    local inAction = true
    local timer = 500
    while inAction do
        Wait(0)

        timer = timer - 1

        if IsControlJustPressed(1, 38) then
            TriggerServerEvent("ryze:acceptAPlayerVehicule", id)
            inAction = false
        end

        if timer <= 0 then
            TriggerServerEvent("ryze:cancelAPlayerVehicule", "longTime", id, senderID)
            ConcessNotify("~r~Vous avez pris trop de temps à prendre une décision !")
            inAction = false
        end
    end
end)


function MarquerJoueur()
    local target, distance = ESX.Game.GetClosestPlayer()
    if distance <= 4.0 then
        local ped = GetPlayerPed(target)
        local pos = GetEntityCoords(ped)
        DrawMarker(2, pos.x, pos.y, pos.z + 1.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 0, 0, 255, 170, 0, 1, 2, 1,
            nil, nil, 0)
    end
end

function MenuConcess()
    local MConcess = RageUI.CreateMenu("", "Vente")
    local MConcessSub = RageUI.CreateSubMenu(MConcess, "", "Vente")
    local MConcessSub1 = RageUI.CreateSubMenu(MConcessSub, "", "Vente")
    local MConcessSub2 = RageUI.CreateSubMenu(MConcessSub1, "", "Vente")
    local LookVente = RageUI.CreateSubMenu(MConcess, "", "Vente")

    RageUI.Visible(MConcess, true)

    while MConcess do
        Wait(0)

        RageUI.IsVisible(MConcess, function()
            RageUI.Separator("~b~" .. ESX.PlayerData.job.grade_label .. " - " .. GetPlayerName(PlayerId()))
            RageUI.Separator("↓ Actions véhicules ↓")
            RageUI.Button("Liste des véhicules", nil, { RightLabel = "→→" }, true, {}, MConcessSub)
            RageUI.Button("Liste des ventes", nil, { RightLabel = "→→" }, true, {}, LookVente)
        end)

        RageUI.IsVisible(MConcessSub, function()
            for i = 1, #enos_conc.catevehi do
                local cat = enos_conc.catevehi[i]
                RageUI.Button("Catégorie - " .. cat.label, nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        nomcategorie = cat.label
                        categorievehi = cat.name
                        ESX.TriggerServerCallback('enos_concess:recupererlistevehicule', function(listevehi)
                            enos_conc.listecatevehi = listevehi
                        end, categorievehi)
                    end
                }, MConcessSub1)
            end
        end)

        RageUI.IsVisible(MConcessSub1, function()
            RageUI.Separator("↓ Catégorie : " .. nomcategorie .. " ↓")

            for i = 1, #enos_conc.listecatevehi do
                local vehicle   = enos_conc.listecatevehi[i]

                local buyPrice  = vehicle.price
                local sellPrice = ESX.Math.Round(vehicle.price * 1.10)

                RageUI.Button(
                    vehicle.name,
                    "Information véhicule:\n"
                    .. "Prix d'achat: ~g~" .. numberToPrice(buyPrice) .. "€~s~\n"
                    .. "Prix de vente (+10%): ~g~" .. numberToPrice(sellPrice) .. "€~s~",
                    { RightLabel = "~g~" .. numberToPrice(sellPrice) .. "€" }, -- label à droite = prix de vente
                    true,
                    {
                        onSelected = function()
                            nomvoiture    = vehicle.name
                            prixvoiture   = vehicle.price -- on garde le prix d'achat en interne
                            modelevoiture = vehicle.model
                        end
                    },
                    MConcessSub2
                )
            end
        end)

        RageUI.IsVisible(MConcessSub2, function()
            RageUI.Separator("~r~↓ Vente proche ↓")

            -- ParislifeRP : vente par facture (la société paie le fournisseur, le client reçoit une facture +10 %)
            local factPrice = prixvoiture and ESX.Math.Round(prixvoiture * 1.10) or 0
            RageUI.Button("Vendre le véhicule",
                "La société achète le véhicule ~r~" .. numberToPrice(prixvoiture or 0) .. "€~s~ au fournisseur.\n"
                .. "Le client proche reçoit une facture de ~g~" .. numberToPrice(factPrice) .. "€~s~.\n"
                .. "Il reçoit les clés quand il a payé.",
                { RightLabel = "~g~" .. numberToPrice(factPrice) .. "€" }, true, {
                onActive = function() MarquerJoueur() end,
                onSelected = function()
                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                    if closestPlayer == -1 or closestDistance > 3.0 then
                        return ConcessNotify('Aucun joueur a proximité a été detecté !')
                    end

                    local spot = PRLF_ConcessChooseSpot()
                    if not spot then
                        return ConcessNotify("~r~Le garage et le parking sont pleins : libérez une place avant de vendre.")
                    end

                    TriggerServerEvent("prlf_concess:vendreFacture", modelevoiture, GetPlayerServerId(closestPlayer), spot)
                    RageUI.CloseAll()
                end
            })

            -- ParislifeRP : « Achat personnel » retiré, un employé doit passer par un collègue ou le patron
        end)

        RageUI.IsVisible(LookVente, function()
            RageUI.Separator("↓ Les ventes ↓")

            for i = 1, #customer do
                local sale = customer[i]
                RageUI.Button(
                    ("~b~Client : ~s~%s"):format(sale.client),
                    ("~b~Véhicule : ~s~%s\n~r~Vendu par : ~g~%s\n~r~Le ~g~%s"):format(sale.model, sale.soldby, sale.date),
                    { RightLabel = "" }, true, {}
                )
            end
        end)

        if not RageUI.Visible(MConcess) and not RageUI.Visible(MConcessSub) and not RageUI.Visible(MConcessSub1)
            and not RageUI.Visible(MConcessSub2) and not RageUI.Visible(LookVente) then
            MConcess = RMenu:DeleteType("MConcess", true)
        end
    end
end

Citizen.CreateThread(function()
    while true do
        local sleep = 500
        local iscardealer = (ESX.PlayerData.job and ESX.PlayerData.job.name == 'cardealer') or
            (ESX.PlayerData.job2 and ESX.PlayerData.job2.name == 'cardealer')

        if iscardealer then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local ventePos = vector3(Concess.pos.vente.position.x, Concess.pos.vente.position.y,
                Concess.pos.vente.position.z)
            local distance = #(playerCoords - ventePos)

            if distance <= Marker.DrawDistance and Concess.jeveuxmarker then
                sleep = 0
                DrawMarker(Marker.Type, ventePos.x, ventePos.y, ventePos.z - 0.99, 0.0, 0.0, 0.0, -90.0, 0.0, 0.0,
                    Marker.Size.x, Marker.Size.y, Marker.Size.z,
                    Marker.Color.R, Marker.Color.G, Marker.Color.B, 200)

                if distance <= 1.0 then
                    ESX.ShowHelpNotification("Appuyez sur ~b~[E]~s~ pour ouvrir →→ ~b~Vente")
                    if IsControlJustReleased(1, 51) then
                        ESX.TriggerServerCallback('enos_concess:recuperercategorievehicule', function(catevehi)
                            enos_conc.catevehi = catevehi
                        end)
                        ESX.TriggerServerCallback('enos_concess:getSoldVehicles', function(customers)
                            customer = customers
                        end)
                        MenuConcess()
                    end
                end
            end
        end

        Wait(sleep)
    end
end)
