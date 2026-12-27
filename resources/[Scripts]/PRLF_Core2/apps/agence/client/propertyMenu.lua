local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)

function loadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(100)
    end
end
ESX = exports.es_extended:getSharedObject()
DataTimeGet = nil


Cfg_Property.openPropertyMenu = function(pK, pV)
    RMenu.Add("nProperty_Owned", "main_menu", RageUI.CreateMenu("Gestion Propriété", "Options disponibles"))
    RMenu:Get("nProperty_Owned", "main_menu").Closed = function()
        Cfg_Property.main_Menu.ownedMenuIsOpen = false
    end 
    local openCoords = GetEntityCoords(PlayerPedId())

    if Cfg_Property.main_Menu.ownedMenuIsOpen then
        RageUI.CloseAll()
        Cfg_Property.main_Menu.ownedMenuIsOpen = false
    else
        Cfg_Property.main_Menu.ownedMenuIsOpen = true
        RageUI.Visible(RMenu:Get("nProperty_Owned", "main_menu"), true)

        ESX.TriggerServerCallback("ryze:getTime", function(timeS, timeP) 

            Citizen.CreateThread(function()
                Cfg_Property.changeColorIndex()
                while Cfg_Property.main_Menu.ownedMenuIsOpen do
                    Citizen.Wait(0)

                    local distance = #(GetEntityCoords(PlayerPedId()) - openCoords) 
                    if distance > 5.0 then
                        RageUI.CloseAll()
                        Cfg_Property.main_Menu.ownedMenuIsOpen = false
                    end

                    RageUI.IsVisible(RMenu:Get("nProperty_Owned", "main_menu"), function()
                        if Cfg_Property.main_Menu.Colors then
                            RageUI.Separator("↓ Informations de la Propriété ↓")
                            RageUI.Separator("Propriété : ~b~" .. pV.label)
                            
                            local playerIdentifier = ESX.GetPlayerData().identifier
                            local owner = pV.owner

                            if playerIdentifier == owner then
                                RageUI.Separator("Temps: ~b~"..timeS)
                                if timeP then
                                    RageUI.Separator("Prolonger: ~b~"..timeP)
                                end

                                RageUI.Separator("↓ Actions Disponibles ↓")

                                RageUI.Button("Entrer dans la propriété", nil, { RightLabel = "Entrer" }, true, {
                                    onSelected = function()
                                        RageUI.CloseAll()
                                        Cfg_Property.main_Menu.ownedMenuIsOpen = false
                                        Cfg_Property.inPropertyOwned(pK, pV)

                                    end,
                                })

                                if timeP == "Aucun temps prolongé" then
                                    RageUI.Button("Prolonger", "Vous devez choisir une prolongation entre ~b~1 et 7 jours~s~, qui prendra effet une fois ~b~la période initiale terminée.", { RightLabel = "Prolonger" }, true, {
                                        onSelected = function()
                                            RageUI.CloseAll()
                                            Cfg_Property.main_Menu.ownedMenuIsOpen = false

                                            local r = Cfg_Property.Keyboard()
                                            if r ~= nil then
                                                if tonumber(r) <= 7 and tonumber(r) ~= 0 then
                                                    TriggerServerEvent("ryze:prolonger", pV.propertyID, r)
                                                end
                                            else
                                                Cfg_Property.Popup("~r~Temps invalide !")
                                            end
                                        end,
                                    })
                                end
                            else
                                RageUI.Button("Sonner à la propriété", nil, {RightLabel = "→→→"}, hasCloched, {
                                    onSelected = function()
                                        if hasCloched then
                                            hasCloched = false
                                            Cfg_Property.Popup("~b~Vous sonnez à la propriété...")
                                            TriggerServerEvent("ryze:clochInProperty", pV.propertyID, pV.pNumber)
                                            Citizen.SetTimeout(7500, function()
                                                hasCloched = true
                                            end)
                                        else
                                            Cfg_Property.Popup("~r~Veuillez patienter avant de re-sonner !")
                                        end
                                    end
                                })
                            end

                            if ESX.GetPlayerData().job.name == "police" then
                                RageUI.Line()
                                RageUI.Button("Forcer la serrure", nil, { RightLabel = "Forcer" }, true, {
                                    onSelected = function()
                                        RageUI.CloseAll()
                                        loadAnimDict("veh@break_in@0h@p_m_one@")
                                        TaskPlayAnim(PlayerPedId(), "veh@break_in@0h@p_m_one@", "low_force_entry_ds" ,3.0, 3.0, -1, 16, 0, false, false, false)
                                        
                                        local success = lib.skillCheck({'medium', 'medium', {areaSize = 60, speedMultiplier = 2}, 'medium'}, {'w', 'a', 's', 'd'})

                                        if success then
                                            Cfg_Property.main_Menu.ownedMenuIsOpen = false
                                            Cfg_Property.inPropertyOwned(pK, pV)
                                        end
                                    end,
                                })
                            end
                        end
                    end)
                end
            end)
        end, pV["propertyID"])
    end
end


Cfg_Property.inPropertyOwned = function(pK, pV, isReconnect)
    if Cfg_Property.isEntering then return end
    Cfg_Property.isEntering = true

    Citizen.CreateThread(function()
        local ped = PlayerPedId()

        if not pV or not pV.propertyID or not pV.label or not pV.pNumber then
            Cfg_Property.Popup("~r~Impossible d'entrer dans la propriété : données invalides.")
            if isReconnect and pV and pV.propertyID then
                TriggerServerEvent("ryze:exitProperty", pV.propertyID)
            end
            Cfg_Property.isEntering = false
            return
        end

        local interiorIdx = tonumber(pV.pNumber)
        local actualityP  = Cfg_Property.main_Menu.propertyList[interiorIdx]
        if not actualityP then
            Cfg_Property.Popup("~r~L'intérieur défini n'existe pas, impossible d'entrer.")
            if isReconnect then
                TriggerServerEvent("ryze:exitProperty", pV.propertyID)
            end
            Cfg_Property.isEntering = false
            return
        end

        local entryPos    = actualityP.interiorEntry.pos
        local entryHead   = actualityP.interiorEntry.heading
        local exitPos     = actualityP.interiorExit.pos
        local exitColors  = actualityP.interiorExit.colorsMarker
        local stockPos    = actualityP.pStock.pos
        local stockColors = actualityP.pStock.colorsMarker
    
        if isReconnect then
            local decodedPos = json.decode(pV.pEnterPos)
            if decodedPos and decodedPos.x and decodedPos.y and decodedPos.z then
                Cfg_Property.main_Menu.lastPos = vector3(decodedPos.x, decodedPos.y, decodedPos.z)
            else
                 Cfg_Property.main_Menu.lastPos = vector3(215.76, -810.12, 30.73) -- Default fallback
            end
            Cfg_Property.main_Menu.lastHeading = 0.0
            
            SetEntityCoords(ped, entryPos, false, false, false, false)
            SetEntityHeading(ped, entryHead)
        else
            -- Normal Enter
            TriggerServerEvent("ryze:enterInProperty", pV.propertyID)
            Cfg_Property.Popup(("Vous êtes entré dans la propriété : ~b~%s"):format(pV.label))
            
            Cfg_Property.main_Menu.lastPos     = GetEntityCoords(ped)
            Cfg_Property.main_Menu.lastHeading = GetEntityHeading(ped)

            SetEntityCoords(ped, entryPos,  false, false, false, false)
            SetEntityHeading(ped, entryHead)
        end

        Cfg_Property.main_Menu.onVisiting  = true
        Cfg_Property.isEntering = false

        while Cfg_Property.main_Menu.onVisiting do
            Citizen.Wait(0)
            
            local playerPos = GetEntityCoords(ped)

            local distExit = #(playerPos - exitPos)
            if distExit < 10.0 then
                DrawMarker(
                    22, exitPos,
                    0.0, 0.0, 0.0, 0, 0.0, 0.0,
                    0.45, 0.45, 0.45,
                    exitColors.r, exitColors.g, exitColors.b, 255,
                    false, true, 2, false, false, false, false
                )

                if distExit < 1.2 then
                    Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour sortir de votre propriété")
                    if IsControlJustPressed(0, 38) then
                        Cfg_Property.main_Menu.onVisiting = false
                    end
                end
            end

            local distStock = #(playerPos - stockPos)
            if distStock < 10.0 then
                DrawMarker(
                    22, stockPos,
                    0.0, 0.0, 0.0, 0, 0.0, 0.0,
                    0.45, 0.45, 0.45,
                    stockColors.r, stockColors.g, stockColors.b, 255,
                    false, true, 2, false, false, false, false
                )

                if distStock < 1.2 then
                    Cfg_Property.HelpNotif("Appuyez sur ~INPUT_CONTEXT~ pour gérer votre propriété")
                    if IsControlJustPressed(0, 38) then
                        Cfg_Property.openManageProperty(pK, pV)
                    end
                end
            end
        end
        
        TriggerServerEvent("ryze:exitProperty", pV.propertyID)
        Cfg_Property.Popup(("Vous êtes sorti de la propriété : ~b~%s"):format(pV.label))
        
        -- Fix nil lastPos if something went wrong
        if Cfg_Property.main_Menu.lastPos then
            SetEntityCoords(ped, Cfg_Property.main_Menu.lastPos, false, false, false, false)
        else
            -- Fallback
            SetEntityCoords(ped, 215.76, -810.12, 30.73)
        end
        
        if Cfg_Property.main_Menu.lastHeading then
            SetEntityHeading(ped, Cfg_Property.main_Menu.lastHeading)
        end
    end)
end
PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
