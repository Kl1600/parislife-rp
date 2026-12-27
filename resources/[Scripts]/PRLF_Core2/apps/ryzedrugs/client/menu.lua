local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)
local showAllZones = false
local zoneBlips = {}

function DisplayAllZones(display)
    for _, blip in pairs(zoneBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    zoneBlips = {}

    if not display then return end

    for zoneName, zoneData in pairs(rDrugs.Zone or {}) do
        if zoneData.coords then
            local blip = AddBlipForCoord(zoneData.coords.x, zoneData.coords.y, zoneData.coords.z)
            SetBlipSprite(blip, 140)
            SetBlipColour(blip, 5)
            SetBlipScale(blip, 0.2)
            SetBlipAsShortRange(blip, true)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Zone drogue: " .. (zoneData.name or zoneName))
            EndTextCommandSetBlipName(blip)

            table.insert(zoneBlips, blip)

            if zoneData.radius then
                local zoneBlip = AddBlipForRadius(zoneData.coords.x, zoneData.coords.y, zoneData.coords.z,
                    zoneData.radius)
                SetBlipRotation(zoneBlip, 0)
                SetBlipColour(zoneBlip, 5)
                SetBlipAlpha(zoneBlip, 128)
                table.insert(zoneBlips, zoneBlip)
            end
        end

        while showAllZones do
            Citizen.Wait(5)
            DrawMarker(1, zoneData.coords.x, zoneData.coords.y, zoneData.coords.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                zoneData.radius, zoneData.radius, 80.0, 255, 255, 255, 100, false, true, false, true)
        end
    end
end

tbl_radiusZone = {}
for i = 1, 800 do
    tbl_radiusZone[i] = i * 1.0
end


function KeyboardInput(textEntry, inputText, maxLength)
    -- ParislifeRP : fenêtre de saisie Parislife (contour bleu) à la place du clavier GTA
    return PRLF_KeyboardInput(textEntry, inputText, maxLength)
end

local searchQuery = ""


function rDrugs:showDrawMarker()
    for k, v in pairs(self.inCreation.sellZone) do
        self.ColorMarker.r, self.ColorMarker.g, self.ColorMarker.b, self.ColorMarker.a = 255, 255, 255, 100
        if self.ColorMarker.selected == k then
            self.ColorMarker.r, self.ColorMarker.g, self.ColorMarker.b, self.ColorMarker.a = 255, 0, 0, 100
        end
        DrawMarker(1, v.x, v.y, v.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, self.ColorMarker.r, self.ColorMarker.g,
            self.ColorMarker.b, self.ColorMarker.a, false, true, false, true)
    end
end

function rDrugs:CreationMenu()
    local main = RageUI.CreateMenu("Gestion drogue", "Créez vos zones de drogue")
    local create = RageUI.CreateSubMenu(main, "Création zone", "Paramètres de la zone")
    local items = RageUI.CreateSubMenu(create, "Items", "Configuration des items")
    local item_list = RageUI.CreateSubMenu(items, "Liste Items", "Sélection des items")
    local manage = RageUI.CreateSubMenu(main, "Zones existantes", "Modifier une zone déjà créée")
    local rsellZone = RageUI.CreateSubMenu(create, "Zones de vente", "Configuration des zones de vente")
    local rSellAlerte = RageUI.CreateSubMenu(create, "Alertes", "Configuration des alertes")

    self.inCreation = {
        name = "Nouvelle Zone",
        Fuir = 20,
        Sell = 60,
        Cops = 30,
        radius = 5,
        coords = nil,
        sellZone = {},
        itemSells = {},
        alertes = {
            ["police"] = false,
            ["gn"] = false,
            ["municipale"] = false,
        }
    }

    self.ColorMarker = {
        r = 255,
        g = 255,
        b = 255,
        a = 100
    }


    local itemCreation = {
        item     = nil,
        minPrice = nil,
        maxPrice = nil,
        minItems = nil,
        maxItems = nil,
    }

    local ryzeListItems = {}
    for item, data in pairs(exports.ox_inventory:Items()) do
        ryzeListItems[#ryzeListItems + 1] = {
            label = data.label,
            name = data.name,
            hash = item,
            image = ("nui://ox_inventory/web/images/%s.png"):format(item),
            id = item
        }
    end

    table.sort(ryzeListItems, function(a, b)
        return a.name < b.name
    end)



    RageUI.Visible(main, not RageUI.Visible(main))

    while main do
        Citizen.Wait(0)

        RageUI.IsVisible(main, function()
            RageUI.Separator("~b~Création et gestion de zones")

            RageUI.Info("Info", { "Créer des points de drogue", "Modifiez et supprimez-les" }, {}, true)
            RageUI.Button(
                "Créer une nouvelle zone de drogue",
                "Accéder à la création détaillée d’une zone.\nNom, coordonnées, taux, etc.",
                { RightLabel = "→→→" },
                true,
                {},
                create
            )

            RageUI.Button(
                "Modifier une zone existante",
                "Accéder à la liste des zones existantes pour en modifier les paramètres.",
                { RightLabel = "→→→" },
                true,
                {
                    onSelected = function()
                    end
                },
                manage
            )

            RageUI.Line()

            RageUI.Checkbox("Afficher toutes les zones", "Marque toutes les zones de drogue sur la carte", showAllZones,
                {}, {
                    onChecked = function()
                        showAllZones = true
                        DisplayAllZones(true)
                    end,
                    onUnChecked = function()
                        showAllZones = false
                        DisplayAllZones(false)
                    end
                })
        end)

        RageUI.IsVisible(create, function()
            RageUI.Separator("~y~Paramétrage de la zone")

            RageUI.Info("Attention", {
                "Choisissez des taux cohérents.",
                "Plus le taux de fuite est élevé, plus",
                "les PNJ s'enfuient rapidement.",
            }, {}, true)

            local content = {
                {
                    name  = "Nom de la zone",
                    value = "name",
                    type  = "string",
                },
                {
                    name  = "Point d'origine",
                    value = "coords",
                    type  = "vector3",
                },
                {
                    name  = "Taux de fuite (%)",
                    value = "Fuir",
                    type  = "number",
                },
                {
                    name  = "Taux de vente (%)",
                    value = "Sell",
                    type  = "number",
                },
                {
                    name  = "Taux d'appel Police (%)",
                    value = "Cops",
                    type  = "number",
                },
            }

            for _, v in ipairs(content) do
                local currentValue = self.inCreation[v.value]
                local affichage = (currentValue ~= nil) and tostring(currentValue) or "Aucun"

                RageUI.Button(v.name, nil, { RightLabel = affichage }, true, {
                    onSelected = function()
                        local input
                        if v.type ~= "vector3" then
                            input = KeyboardInput("~b~" .. v.name .. " :", "", 100)
                        end

                        if v.type == "string" then
                            self.inCreation[v.value] = input
                        elseif v.type == "number" then
                            self.inCreation[v.value] = tonumber(input)
                        elseif v.type == "vector3" then
                            self.inCreation[v.value] = GetEntityCoords(PlayerPedId())
                        end
                    end
                })
            end

            self:showRadiusZone()
            RageUI.List("Rayon de la zone", tbl_radiusZone, self.inCreation.radius, nil, {}, true, {
                onListChange = function(Index, Item)
                    self.inCreation.radius = Item
                end,
                onSelected = function(Index, Item)
                    local input = KeyboardInput("~b~Rayon de la zone :(1 à 800)", "", 5)
                    if input ~= nil then
                        self.inCreation.radius = tonumber(input)
                    end
                end
            })

            RageUI.Separator("~g~Objets vendus dans la zone :")
            RageUI.Button("Gestion des items", "(" .. #self.inCreation.itemSells .. " items)", { RightLabel = "→→→" },
                true, {}, items)
            RageUI.Button("Gestion des zones de vente", "(" .. #self.inCreation.sellZone .. " items)",
                { RightLabel = "→→→" }, true, {}, rsellZone)
            RageUI.Button("Gestion des Alertes", "", { RightLabel = "→→→" }, true, {}, rSellAlerte)

            RageUI.Line()
            RageUI.Button("~b~Créer la zone", nil, { RightLabel = "✔" }, true, {
                onSelected = function()
                    if not self.inCreation.name or self.inCreation.name == "" then
                        ESX.ShowNotification("~r~Veuillez indiquer un nom de zone valide.")
                        return
                    end
                    if not self.inCreation.coords then
                        ESX.ShowNotification("~r~Veuillez définir les coordonnées de la zone.")
                        return
                    end

                    local selectedJobAlert = false
                    for k, v in pairs(self.inCreation.alertes) do
                        if v then
                            selectedJobAlert = true
                        end
                    end
                    if selectedJobAlert == false then
                        ESX.ShowNotification("Faites attention vous avez sélectionné aucun métier alerter !")
                    end

                    TriggerServerEvent("rDrugs:createZone", self.inCreation)
                    ESX.ShowNotification("~g~Zone '" .. self.inCreation.name .. "' créée avec succès !")

                    self.inCreation = {
                        name = "Nouvelle Zone",
                        Fuir = 20,
                        Sell = 30,
                        Cops = 50,
                        coords = nil,
                        radius = 5,
                        itemSells = {},
                        sellZone = {},
                        alertes = {
                            ["police"] = false,
                            ["gn"] = false,
                        }
                    }
                end
            })
        end)

        RageUI.IsVisible(rSellAlerte, function()
            RageUI.Separator("~b~Veuillez choisir les alertes")

            for k, v in pairs(self.inCreation.alertes) do
                RageUI.Checkbox("Alerte " .. k, "Recevoir une alerte pour le métier" .. k, self.inCreation.alertes[k], {},
                    {
                        onChecked = function()
                            self.inCreation.alertes[k] = true
                        end,
                        onUnChecked = function()
                            self.inCreation.alertes[k] = false
                        end
                    })
            end
        end)

        RageUI.IsVisible(rsellZone, function()
            RageUI.Separator("~b~Zones de vente :")
            self:showDrawMarker()
            self.ColorMarker = {
                r = 255,
                g = 255,
                b = 255,
                a = 100
            }
            RageUI.Button("Ajouter une zone de vente", "Faites attention de bien être dans le point d'origine !",
                { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        local coords = GetEntityCoords(PlayerPedId())

                        if self.inCreation.coords == nil then
                            ESX.ShowNotification("~r~Veuillez d'abord définir le point d'origine !")
                        else
                            if #(coords - self.inCreation.coords) <= self.inCreation.radius then
                                ESX.ShowNotification("~g~Zone de vente ajoutée !")
                                table.insert(self.inCreation.sellZone, vector3(coords.x, coords.y, coords.z - 0.9))
                            else
                                ESX.ShowNotification("~r~Vous n'êtes pas dans la zone d'origine !")
                            end
                        end
                    end
                })


            if #self.inCreation.sellZone > 0 then
                RageUI.Line()
                for k, v in pairs(self.inCreation.sellZone) do
                    RageUI.Button("Zone de vente n°" .. k, "Coordonnées : " .. v.x .. ", " .. v.y .. ", " .. v.z,
                        { RightLabel = "~r~[SUPPRIMER]" }, true, {
                            onActive = function()
                                self.ColorMarker = {
                                    selected = k
                                }
                            end,
                            onSelected = function()
                                table.remove(self.inCreation.sellZone, k)
                                ESX.ShowNotification("Zone de vente supprimée !")
                            end
                        })
                end
            end
        end)

        RageUI.IsVisible(items, function()
            RageUI.Separator("~b~Items actuels de la zone :")

            if #self.inCreation.itemSells > 0 then
                for k, v in pairs(self.inCreation.itemSells) do
                    RageUI.Button(v.item,
                        "Prix actuel : " .. (v.price or "?")
                        .. "\nMin/Max items : " .. v.minItems .. "/" .. v.maxItems,
                        { RightLabel = "~r~[SUPPRIMER]" }, true, {
                            onSelected = function()
                                table.remove(self.inCreation.itemSells, k)
                                ESX.ShowNotification("Item retiré de la zone !")
                            end
                        })
                end
                RageUI.Line()
            else
                RageUI.Separator("~r~Aucun item configuré.")
            end

            RageUI.Button("Sélectionner l'item", "Choisissez l'item depuis ox_inventory",
                { RightLabel = itemCreation.item or "(Aucun)" }, true, {}, item_list)

            RageUI.Button("Prix minimum de la revente", nil, { RightLabel = itemCreation.minPrice or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("~b~Prix minimum : ", "", 5)
                    if input then
                        itemCreation.minPrice = tonumber(input)
                    end
                end
            })
            RageUI.Button("Prix maximum de la revente", nil, { RightLabel = itemCreation.maxPrice or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("~b~Prix maximum : ", "", 5)
                    if input then
                        itemCreation.maxPrice = tonumber(input)
                    end
                end
            })
            RageUI.Button("Quantité minimum d'items", nil, { RightLabel = itemCreation.minItems or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("~b~Quantité minimum : ", "", 5)
                    if input then
                        itemCreation.minItems = tonumber(input)
                    end
                end
            })
            RageUI.Button("Quantité maximum d'items", nil, { RightLabel = itemCreation.maxItems or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("~b~Quantité maximum : ", "", 5)
                    if input then
                        itemCreation.maxItems = tonumber(input)
                    end
                end
            })

            RageUI.Line()
            RageUI.Button("~g~Ajouter l'item à la zone", nil, { RightLabel = "→→→" }, true, {
                onSelected = function()
                    if itemCreation.item
                        and itemCreation.minPrice
                        and itemCreation.maxPrice
                        and itemCreation.minItems
                        and itemCreation.maxItems then
                        local randomPrice = math.random(itemCreation.minPrice, itemCreation.maxPrice)
                        table.insert(self.inCreation.itemSells, {
                            item     = itemCreation.item,
                            price    = randomPrice,
                            minItems = itemCreation.minItems,
                            maxItems = itemCreation.maxItems,
                        })

                        ESX.ShowNotification("Item ajouté à la zone : ~b~" .. itemCreation.item)
                        itemCreation = { item = nil, minPrice = nil, maxPrice = nil, minItems = nil, maxItems = nil }
                    else
                        ESX.ShowNotification("~r~Veuillez remplir tous les champs !")
                    end
                end
            })
        end)

        RageUI.IsVisible(item_list, function()
            RageUI.Separator("~b~Liste des items (ox_inventory)")

            RageUI.Button("~g~Rechercher un item", "Tapez pour filtrer les items",
                { RightLabel = searchQuery ~= "" and ("~b~" .. searchQuery) or "→→→" }, true, {
                    onSelected = function()
                        local input = KeyboardInput("~b~Recherche :", "", 30)
                        if input then
                            searchQuery = input:lower()
                        end
                    end
                })

            RageUI.Line()

            local filteredItems = {}
            for _, v in pairs(ryzeListItems) do
                if searchQuery == "" or string.find(string.lower(v.label), searchQuery) then
                    table.insert(filteredItems, v)
                end
            end

            if #filteredItems == 0 then
                RageUI.Separator("~r~Aucun résultat trouvé")
            else
                for _, v in pairs(filteredItems) do
                    RageUI.Button(v.label .. " - (" .. v.name .. ")", "Sélectionnez pour configurer cet item",
                        { RightLabel = "→→→" }, true, {
                            onSelected = function()
                                itemCreation.item = v.name
                                ESX.ShowNotification("Item choisi : " .. v.label)
                                RageUI.GoBack()
                            end
                        })
                end
            end
        end)
        RageUI.IsVisible(manage, function()
            RageUI.Separator("~b~Zones déjà créées :")

            local zoneCount = 0
            for k, _ in pairs(rDrugs.Zone) do zoneCount = zoneCount + 1 end
            if zoneCount == 0 then
                RageUI.Separator("~r~Aucune zone enregistrée.")
            else
                for zoneName, zoneData in pairs(rDrugs.Zone) do
                    RageUI.Button(
                        zoneData.name or zoneName,
                        "Fuir=" ..
                        (zoneData.Fuir or "?") .. " / Sell=" ..
                        (zoneData.Sell or "?") .. " / Cops=" .. (zoneData.Cops or "?"),
                        { RightLabel = "→→→" },
                        true,
                        {
                            onSelected = function()
                                rDrugs:OpenEditZoneMenu(zoneName)
                            end
                        }
                    )
                end
            end
        end)

        if not RageUI.Visible(main)
            and not RageUI.Visible(create)
            and not RageUI.Visible(items)
            and not RageUI.Visible(item_list)
            and not RageUI.Visible(rsellZone)
            and not RageUI.Visible(manage)
            and not RageUI.Visible(rSellAlerte) then
            main = RMenu:DeleteType("Gestion drogue", true)
        end
    end
end

function rDrugs:showRadiusZone()
    local coords = self.inCreation.coords
    if coords == nil then return end
    DrawMarker(1, coords.x, coords.y, coords.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        tbl_radiusZone[self.inCreation.radius], tbl_radiusZone[self.inCreation.radius], 80.0, self.ColorMarker.r,
        self.ColorMarker.g, self.ColorMarker.b, self.ColorMarker.a, false, true, false, true)
end

function rDrugs:OpenEditZoneMenu(originalZoneName)
    local zoneData = rDrugs.Zone[originalZoneName]
    if not zoneData then return end

    local editData = {
        name      = zoneData.name,
        Fuir      = zoneData.Fuir,
        Sell      = zoneData.Sell,
        Cops      = zoneData.Cops,
        coords    = zoneData.coords,
        itemSells = (zoneData.itemSells and json.decode(json.encode(zoneData.itemSells))) or {}
    }

    local main = RageUI.CreateMenu("Modifier Zone", "Modification : " .. (zoneData.name or originalZoneName))
    local items = RageUI.CreateSubMenu(main, "Items", "Éditer les items")
    local item_list = RageUI.CreateSubMenu(items, "Liste Items", "Sélection des items")

    local itemEdit = {
        item     = nil,
        minPrice = nil,
        maxPrice = nil,
        minItems = nil,
        maxItems = nil,
    }

    RageUI.Visible(main, not RageUI.Visible(main))

    while main do
        Citizen.Wait(0)

        RageUI.IsVisible(main, function()
            RageUI.Separator("~y~Modification paramètres")

            local content = {
                { label = "Nom de la zone",          key = "name", type = "string" },
                { label = "Taux de fuite (%)",       key = "Fuir", type = "number" },
                { label = "Taux de vente (%)",       key = "Sell", type = "number" },
                { label = "Taux d'appel Police (%)", key = "Cops", type = "number" },
                {
                    label = "Redéfinir coordonnées",
                    key = "coords",
                    type = "vector3"
                }
            }

            for _, param in ipairs(content) do
                local affichage = editData[param.key] and tostring(editData[param.key]) or "Aucun"
                if param.type == "vector3" and type(editData[param.key]) == "vector3" then
                    affichage = string.format("[%.2f, %.2f, %.2f]", editData[param.key].x, editData[param.key].y,
                        editData[param.key].z)
                end

                RageUI.Button(param.label, nil, { RightLabel = affichage }, true, {
                    onSelected = function()
                        if param.type ~= "vector3" then
                            local input = KeyboardInput("~b~" .. param.label, "", 50)
                            if not input or input == "" then return end
                            if param.type == "string" then
                                editData[param.key] = input
                            elseif param.type == "number" then
                                editData[param.key] = tonumber(input)
                            end
                        else
                            editData.coords = GetEntityCoords(PlayerPedId())
                            ESX.ShowNotification("~g~Nouvelles coords définies : " ..
                                editData.coords.x .. ", " .. editData.coords.y .. ", " .. editData.coords.z)
                        end
                    end
                })
            end

            RageUI.Line()
            RageUI.Separator("~g~Gestion des items :")
            RageUI.Button("Voir / Éditer items", "(" .. (#editData.itemSells) .. " items)", { RightLabel = "→→→" }, true,
                {}, items)

            RageUI.Line()
            RageUI.Button("~b~Enregistrer les modifications", nil, { RightLabel = "✔" }, true, {
                onSelected = function()
                    local newZoneName = editData.name
                    if not newZoneName or newZoneName == "" then
                        ESX.ShowNotification("~r~Nom de zone invalide.")
                        return
                    end

                    local finalData = {
                        name      = newZoneName,
                        Fuir      = editData.Fuir,
                        Sell      = editData.Sell,
                        Cops      = editData.Cops,
                        coords    = editData.coords,
                        itemSells = editData.itemSells
                    }

                    TriggerServerEvent("rDrugs:updateZone", originalZoneName, finalData)
                    ESX.ShowNotification("~g~Zone '" .. newZoneName .. "' mise à jour.")
                    main = RMenu:DeleteType("Modifier Zone", true)
                end
            })
        end)


        RageUI.IsVisible(items, function()
            RageUI.Separator("~b~Items de la zone :")

            if #editData.itemSells > 0 then
                for k, v in pairs(editData.itemSells) do
                    RageUI.Button(
                        v.item,
                        "Prix actuel : " .. (v.price or "?") .. "\nMin/Max items : " .. v.minItems .. "/" .. v.maxItems,
                        { RightLabel = "~r~[SUPPRIMER]" },
                        true,
                        {
                            onSelected = function()
                                table.remove(editData.itemSells, k)
                                ESX.ShowNotification("Item retiré de la zone !")
                            end
                        }
                    )
                end
                RageUI.Line()
            else
                RageUI.Separator("~r~Aucun item configuré.")
            end

            RageUI.Button("Sélectionner l'item", nil, { RightLabel = itemEdit.item or "(Aucun)" }, true, {}, item_list)
            RageUI.Button("Prix minimum", nil, { RightLabel = itemEdit.minPrice or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("Prix minimum :", "", 5)
                    if input then itemEdit.minPrice = tonumber(input) end
                end
            })
            RageUI.Button("Prix maximum", nil, { RightLabel = itemEdit.maxPrice or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("Prix maximum :", "", 5)
                    if input then itemEdit.maxPrice = tonumber(input) end
                end
            })
            RageUI.Button("Quantité minimum", nil, { RightLabel = itemEdit.minItems or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("Quantité minimum :", "", 5)
                    if input then itemEdit.minItems = tonumber(input) end
                end
            })
            RageUI.Button("Quantité maximum", nil, { RightLabel = itemEdit.maxItems or "(Aucun)" }, true, {
                onSelected = function()
                    local input = KeyboardInput("Quantité maximum :", "", 5)
                    if input then itemEdit.maxItems = tonumber(input) end
                end
            })

            RageUI.Line()
            RageUI.Button("~g~Ajouter l'item", nil, { RightLabel = "→→→" }, true, {
                onSelected = function()
                    if itemEdit.item and itemEdit.minPrice and itemEdit.maxPrice and itemEdit.minItems and itemEdit.maxItems then
                        local randomPrice = math.random(itemEdit.minPrice, itemEdit.maxPrice)
                        table.insert(editData.itemSells, {
                            item     = itemEdit.item,
                            price    = randomPrice,
                            minItems = itemEdit.minItems,
                            maxItems = itemEdit.maxItems,
                        })
                        ESX.ShowNotification("Item ajouté : " .. itemEdit.item)
                        itemEdit = { item = nil, minPrice = nil, maxPrice = nil, minItems = nil, maxItems = nil }
                    else
                        ESX.ShowNotification("~r~Veuillez remplir tous les champs !")
                    end
                end
            })
        end)


        RageUI.IsVisible(item_list, function()
            RageUI.Separator("~b~Liste des items (ox_inventory)")
            for _, v in pairs(exports.ox_inventory:Items()) do
                RageUI.Button(v.label .. " - (" .. v.name .. ")", nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        itemEdit.item = v.name
                        ESX.ShowNotification("Item choisi : " .. v.label)
                        RageUI.GoBack()
                    end
                })
            end
        end)


        if not RageUI.Visible(main)
            and not RageUI.Visible(create)
            and not RageUI.Visible(items)
            and not RageUI.Visible(item_list)
            and not RageUI.Visible(rsellZone)
            and not RageUI.Visible(manage) then
            showAllZones = false
            DisplayAllZones(false)
            main = RMenu:DeleteType("Gestion drogue", true)
        end
    end
end

RegisterCommand("RyzeDrugs", function()
    ESX.TriggerServerCallback('rDrugs:checkLicense', function(hasPermission, zones)
        if hasPermission then
            if zones then rDrugs.Zone = zones end
            rDrugs:CreationMenu()
        else
            ESX.ShowNotification("~r~Vous n'avez pas les permissions nécessaires.")
        end
    end)
end, false)

PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
