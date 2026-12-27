local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
Cfg_Property.openManageProperty = function(pK,pV)
    RMenu.Add("nProperty_Manage", "main_menu", RageUI.CreateMenu("","Propriété"))
    RMenu.Add("nProperty_Manage", "players", RageUI.CreateSubMenu(RMenu:Get("nProperty_Manage", "main_menu"), "", "Propriété"))
    RMenu:Get("nProperty_Manage", "main_menu").Closed = function()
        Cfg_Property.main_Menu.manageMenuIsOpen = false 
    end
    if Cfg_Property.main_Menu.manageMenuIsOpen then
        RageUI.CloseAll()
        Cfg_Property.main_Menu.manageMenuIsOpen = false
    else
        Cfg_Property.main_Menu.manageMenuIsOpen = true
        RageUI.Visible(RMenu:Get("nProperty_Manage", "main_menu"), true)
        Citizen.CreateThread(function()
            Cfg_Property.changeColorIndex()
            while Cfg_Property.main_Menu.manageMenuIsOpen do
                Citizen.Wait(0)
                RageUI.IsVisible(RMenu:Get("nProperty_Manage", "main_menu"), function()
                    if Cfg_Property.main_Menu.Colors ~= nil then
                        RageUI.Button("Stockage", nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                RageUI.CloseAll()
                                Cfg_Property.main_Menu.manageMenuIsOpen = false 

                                TriggerServerEvent("ryze:openInventory", pV.propertyID)
                            end
                        })
                    end
                end)
                RageUI.IsVisible(RMenu:Get("nProperty_Manage", "players"), function()
                    if #Cfg_Property.main_Menu.playersInProperty[pV.propertyID] <= 0 then
                        RageUI.Separator("")
                        RageUI.Separator(Cfg_Property.main_Menu.Colors[Cfg_Property.main_Menu.MainColors].."Aucun joueur présent dans votre propriété !")
                        RageUI.Separator("") 
                    else
                        for k,v in pairs(Cfg_Property.main_Menu.playersInProperty[pV.propertyID]) do
                            if v.pIdentifier == pV.owner then
                                RageUI.Button("["..Cfg_Property.main_Menu.ColorsTwo[Cfg_Property.main_Menu.MainColors].."PROPRIÉTAIRE".."~s~] - "..v.pName, nil, {RightLabel = "→→"}, false, {
                                })
                            else
                                RageUI.List("["..Cfg_Property.main_Menu.ColorsTwo[Cfg_Property.main_Menu.MainColors]..k.."~s~] - "..v.pName, {"Attribuer clé", "Retirer clé", "Expluser"}, Cfg_Property.main_Menu.manageIndex, nil, {RightLabel = "→→"}, true, {
                                    onListChange = function(Index, Items)
                                        Cfg_Property.main_Menu.manageIndex = Index
                                    end,
                                    onSelected = function()
                                        if Cfg_Property.main_Menu.manageIndex == 1 then
                                            for k2,v2 in pairs(json.decode(pV.pKeys)) do
                                                if v.pIdentifier == k2 then
                                                    Cfg_Property.Popup("~r~La personne posséde déjà un double des clés")
                                                    return 
                                                end
                                            end
                                            Cfg_Property.Popup("Vous avez attribué les doubles des clés à : ~b~"..v.pName)
                                            TriggerServerEvent("ryze:addKeyProperty", pV.propertyID, v.pIdentifier)
                                        elseif Cfg_Property.main_Menu.manageIndex  == 2 then
                                            for k2,v2 in pairs(json.decode(pV.pKeys)) do
                                                if v.pIdentifier == k2 then
                                                    Cfg_Property.Popup("Vous avez retiré les doubles des clés à : ~b~"..v.pName)
                                                    TriggerServerEvent("ryze:removeKeyProperty", pV.propertyID, v.pIdentifier)
                                                    return
                                                end
                                            end
                                            Cfg_Property.Popup("~r~La personne ne posséde pas les clés")
                                        else
                                            Cfg_Property.Popup("Vous avez expulser : ~b~"..v.pName)
                                            TriggerServerEvent("ryze:kickFromProperty", pV.propertyID, v.pIdentifier) 
                                        end
                                    end,
                                })
                            end
                        end
                    end
                end)
            end
        end)
    end
end
PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
