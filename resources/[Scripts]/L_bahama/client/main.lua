local BillingProps = nil
local onDuty = false 
local lastAnnonce = 0
local cooldownAnnonce = 60000 
Keys.Register('F6', 'F6', 'Menu entreprise Club/Bar', function()
    if IsControlJustPressed(1,167) and ESX.PlayerData.job and Jobs[ESX.PlayerData.job.name] then
        main()
    end
end)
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
function main()
    local job = ESX.PlayerData.job.name
    local main = RageUI.CreateMenu(ESX.PlayerData.job.label, "Société: ~b~" .. ESX.PlayerData.job.label)
    local annonce = RageUI.CreateSubMenu(main, ESX.PlayerData.job.label,"Société: ~b~" .. ESX.PlayerData.job.label)
    main:SetRectangleBanner(11, 11, 11, 150)
    annonce:SetRectangleBanner(11, 11, 11, 150)
    RageUI.Visible(main, not RageUI.Visible(main))
    while main do
        Citizen.Wait(0)
        RageUI.IsVisible(main,function()
            RageUI.Checkbox(
                "🕒 Prendre son service",
                "Activez ou désactivez votre service.",
                onDuty,
                { Style = RageUI.CheckboxStyle.Tick },
                {
                    onChecked = function()
                        onDuty = true
                        -- TriggerServerEvent("ryze:setDuty", onDuty) -- si tu veux l'activer plus tard
                    end,
                    onUnChecked = function()
                        onDuty = false
                        -- TriggerServerEvent("ryze:setDuty", onDuty) -- si tu veux l'activer plus tard
                    end
                }
            )
            -- ⚡ Annonces (uniquement si en service)
            RageUI.Button(
                "⚡ Annonces", 
                "Prévenir la ville !", 
                {RightLabel = "→→"}, 
                onDuty, -- désactivé si pas en service
                {}, 
                annonce
            )
            -- ⚡ Facturation (uniquement si en service)
            RageUI.Button(
                "⚡ Facturation",
                "Facturer la personne la plus proche", 
                {RightLabel = "→→"}, 
                onDuty, -- désactivé si pas en service
                {
                    onActive = function()
                        if not onDuty then return end
                        local closestPlayer,closestDistance = ESX.Game.GetClosestPlayer()
                        plyMarker(closestPlayer)
                    end,
                    onSelected = function()
                        if not onDuty then
                            return
                        end
                        local closestPlayer,closestDistance = ESX.Game.GetClosestPlayer()
                        if closestPlayer == -1 or closestDistance > 3.0 then
                            ESX.ShowNotification("~g~Aucun(e) individu à proximité !")
                        else
                            RageUI.Visible(main, false)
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
                                        if BillingProps == nil then
                                            local ped = PlayerPedId()
                                            local coords = GetEntityCoords(ped)
                                            requestmodel('bzzz_prop_payment_terminal', 300)
                                            requestAnim('cellphone@', 100)
                                            BillingProps = CreateObject(`bzzz_prop_payment_terminal`, coords.x, coords.y, coords.z, true, true, false)
                                            AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0, -54.0, 220.0, 43.0, false, false, false, false, 1, true)
                                            TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0, false, false, false)
                                        end
                                        
                                        Wait(2000)
                                        if result then
                                            montant = result
                                            result = nil
                                            TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(closestPlayer), 'society_'..job, raison, tonumber(montant))
                                            Wait(7000)
                                        end
                                        DeleteEntity(BillingProps)
                                        ClearPedTasks(PlayerPedId())
                                        BillingProps = nil
                                    end
                                end
                            end
                        end
                    end
                }
            )  
        end)
        RageUI.IsVisible(annonce,function()
            RageUI.Button(
                "Annonce d'ouverture ", 
                "Prévenir la ville que vous êtes ouvert !", 
                {RightLabel = "→"}, 
                onDuty, -- uniquement si en service
                {
                    onSelected = function()
                        if GetGameTimer() - lastAnnonce > cooldownAnnonce then
                            lastAnnonce = GetGameTimer()
                            TriggerServerEvent("ryze:annonceMetier", "open")
                        else
                            ESX.ShowNotification("~r~Veuillez patienter avant de refaire une annonce.")
                        end
                    end
                }
            )
            RageUI.Button(
                "Annonce de fermeture ", 
                "Prévenir la ville que vous êtes fermer !", 
                {RightLabel = "→"}, 
                onDuty, -- uniquement si en service
                {
                    onSelected = function()
                        if GetGameTimer() - lastAnnonce > cooldownAnnonce then
                            lastAnnonce = GetGameTimer()
                            TriggerServerEvent("ryze:annonceMetier", "close")
                        else
                            ESX.ShowNotification("~r~Veuillez patienter avant de refaire une annonce.")
                        end
                    end
                }
            )
            RageUI.Button(
                "Annonce personnalisé ", 
                "Prévenir la ville de vos actions !", 
                {RightLabel = "→"}, 
                onDuty, -- uniquement si en service
                {
                    onSelected = function()
                        if GetGameTimer() - lastAnnonce > cooldownAnnonce then
                            RageUI.Visible(main, false)
                            AddTextEntry("FMMC_MPM_NA", "Raison de l'annonce")
                            DisplayOnscreenKeyboard(1, "FMMC_MPM_NA", "Raison de l'annonce:", "", "", "", "", 400)
                            while (UpdateOnscreenKeyboard() == 0) do
                                DisableAllControlActions(0)
                                Wait(0)
                            end
                            if (GetOnscreenKeyboardResult()) then
                                local result = GetOnscreenKeyboardResult()
                                if result then
                                    lastAnnonce = GetGameTimer()
                                    TriggerServerEvent("ryze:annonceMetier", "custom", result)
                                end
                            end
                        else
                            ESX.ShowNotification("~r~Veuillez patienter avant de refaire une annonce.")
                        end
                    end
                }
            )
        end)
        if not RageUI.Visible(main) and not RageUI.Visible(annonce) then
            main=RMenu:DeleteType("Titre", true)
        end
    end
end