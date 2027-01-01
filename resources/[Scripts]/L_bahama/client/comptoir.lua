
Citizen.CreateThread(function()
    while true do
        local Timer = 1000
        for job,v in pairs(Jobs) do
            for _, dataJobs in pairs(v.comptoir) do
                if ESX.PlayerData.job and ESX.PlayerData.job.name == job then
                    if dataJobs ~= nil then
                        local distance = #(GetEntityCoords(PlayerPedId()) - vector3(dataJobs.x, dataJobs.y, dataJobs.z))
                        if distance <= 5.0 then
                            Timer = 0   
                            DrawMarker(6,  dataJobs.x, dataJobs.y, dataJobs.z-1, nil, nil, nil, -90, nil, nil, 1.0, 1.0, 1.0, 0, 255, 0, 255)
                        end
                        if distance <= 1.0 then
                            Timer = 0   
                            ESX.ShowHelpNotification("Appuyez sur [~g~E~w~] pour ouvrir le menu du comptoir")
                            if IsControlJustReleased(1,51) then
                                FreezeEntityPosition(PlayerPedId(), true)
                                comptoir()    
                            end
                        end 
                    end
                end
            end
        end
        Citizen.Wait(Timer)
    end
end)

function comptoir()
    local job = ESX.GetPlayerData().job
    local jobData = Jobs[job.name] or {}
    local frigoData = jobData.frigo or {}

    local comptoir = RageUI.CreateMenu(jobData.title, "Comptoir")
    comptoir:SetRectangleBanner(11, 11, 11, 150)

    RageUI.Visible(comptoir, not RageUI.Visible(comptoir))

    while comptoir do
        
        Citizen.Wait(0)

        RageUI.IsVisible(comptoir,function()
            RageUI.Separator('~h~↓ ~g~Intéraction~s~ Citoyen ↓')
            RageUI.Button("~h~Facturer la personne","Facturer la personne la plus proche", {RightLabel = "→"}, true, {
                onActive = function()
                    local closestPlayer,closestDistance = ESX.Game.GetClosestPlayer()
                    plyMarker(closestPlayer)
                end,
                onSelected = function()
                    local closestPlayer,closestDistance = ESX.Game.GetClosestPlayer()
                    if closestPlayer == -1 or closestDistance > 3.0 then
                        ESX.ShowNotification("~g~Aucun(e) individu à proximité !")
                    else
                        RageUI.Visible(comptoir, false)
                        local raison = ""
                        local montant = 0
                        local closestPlayer = ESX.Game.GetClosestPlayer()
                        AddTextEntry("FMMC_MPM_NA", "Raison de la facture")
                        DisplayOnscreenKeyboard(1, "FMMC_MPM_NA", "Donnez une raison de la facture:", "", "", "", "", 30)
                        while (UpdateOnscreenKeyboard() == 0) do
                            DisableAllControlActions(0)
                            Wait(0)
                        end
                        if (GetOnscreenKeyboardResult()) then
                            local result = GetOnscreenKeyboardResult()
                            if result then
                                raison = result
                                result = nil
                                AddTextEntry("FMMC_MPM_NA", "Montant de la facture")
                                DisplayOnscreenKeyboard(1, "FMMC_MPM_NA", "Donnez le montant de la facture:", "", "", "", "", 30)
                                while (UpdateOnscreenKeyboard() == 0) do
                                    DisableAllControlActions(0)
                                    Wait(0)
                                end
                                if (GetOnscreenKeyboardResult()) then
                                    result = GetOnscreenKeyboardResult()
                                    if result then
                                        montant = result
                                        result = nil
                                        TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(closestPlayer), 'society_'..job.name, raison, tonumber(montant)) -- ParislifeRP : facture pour la société du joueur (avant toujours society_bahama)
                                    end
                                end
                            end
                        end
                    end
                end
            })

            RageUI.Separator('~h~↓ ~g~Intéraction~s~ Frigo ↓')
                
            for k,v in pairs(frigoData) do 
                RageUI.Button('~h~'..v.label,nil, {RightLabel = '~h~~g~'..v.prix..'€'}, true, {
                    onSelected = function()
                        TriggerServerEvent('ryze:buyNewItem', v.item)
                    end
                })
            end
        end)

        if not RageUI.Visible(comptoir) then
            comptoir=RMenu:DeleteType("Titre", true)
            FreezeEntityPosition(PlayerPedId(), false)
        end
    end
end