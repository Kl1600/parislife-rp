function stopTabletAnimationAndRemoveObject()
    ClearPedTasks(GetPlayerPed(-1))
    DeleteObject(tab)
    tab = nil
end

RegisterNetEvent('assurance:usePoliceScanner')
AddEventHandler('assurance:usePoliceScanner', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 10.0, 0, 70)
    if vehicle then
        local vehicleCoords = GetEntityCoords(vehicle)
        local distance = #(vector3(coords.x, coords.y, coords.z) - vector3(vehicleCoords.x, vehicleCoords.y, vehicleCoords.z))
        if distance <= 2.0 then
            local plate = GetVehicleNumberPlateText(vehicle)
            if plate ~= nil and plate ~= "" then
                ESX.TriggerServerCallback('assurance:checkVehicleInsurance', function(isInsured, insuranceDetails)
                    if isInsured then
                        if lib.progressBar({
                                duration = 2000,
                                label = 'Vérification d\'assurance',
                                useWhileDead = false,
                                canCancel = false,
                            }) then
                            stopTabletAnimationAndRemoveObject()
                            local dialog = lib.alertDialog({
                                header = 'Véhicule assuré',
                                content = ('Plaque du véhicule : %s  \n  Souscripteur : %s  \n  Date de souscription : %s  \n  Date d\'expiration : %s  \n  Durée de l\'assurance : %s jours')
                                    :format(plate, insuranceDetails.ownerName, insuranceDetails.insuredDate,
                                        insuranceDetails.expirationDate, insuranceDetails.daysRemaining),
                                centered = true,
                                cancel = false,
                                onClose = function()
                                end
                            })
                            print(dialog)
                        end
                    else
                        stopTabletAnimationAndRemoveObject()
                        local dialog = lib.alertDialog({
                            header = 'Véhicule non assuré',
                            content = 'Plaque du véhicule : ' .. plate .. '\nCe véhicule n\'est pas assuré.',
                            centered = true,
                            cancel = false,
                            onClose = function()
                            end
                        })
                        print(dialog)
                    end
                end, plate)
            else
                ESX.ShowNotification("Approchez-vous d'un véhicule")
                stopTabletAnimationAndRemoveObject()
            end
        else
            ESX.ShowNotification("Vous devez être plus près du véhicule pour utiliser cet item")
            stopTabletAnimationAndRemoveObject()
        end
    else
        ESX.ShowNotification("Aucun véhicule trouvé à proximité")
        stopTabletAnimationAndRemoveObject()
    end
end)
