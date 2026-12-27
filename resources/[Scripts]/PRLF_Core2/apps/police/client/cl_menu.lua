local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
ESX                    = exports["es_extended"]:getSharedObject()
local IsHandcuffed     = false
local canAskRenfort    = true
local tabletProp       = nil
local SectionAnimation = 'mp_arrest_paired'   -- SectionAnimation
local AnimationCop     = 'cop_p2_back_left'   -- Animation / Cop
local AnimationCrook   = 'crook_p2_back_left' -- Animation / Criminal


function startTabletAnimation()
    RequestAnimDict("amb@world_human_tourist_map@male@base")
    while not HasAnimDictLoaded("amb@world_human_tourist_map@male@base") do
        Citizen.Wait(0)
    end
    TaskPlayAnim(PlayerPedId(), "amb@world_human_tourist_map@male@base", "base", 8.0, -8.0, -1, 49, 0, false, false,
        false)
    local prop = CreateObject(GetHashKey("prop_cs_tablet"), 0, 0, 0, true, true, true)
    AttachEntityToEntity(prop, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.0, -0.03, 0.0, 20.0, -90.0, 0.0,
        true, true, false, true, 1, true)
    return prop
end

function stopTabletAnimation(prop)
    ClearPedTasks(PlayerPedId())
    if prop then
        DetachEntity(prop, true, true)
        DeleteObject(prop)
    end
end

function AskRenfort()
    canAskRenfort = false
    Citizen.SetTimeout(5000, function()
        canAskRenfort = true
    end)
end

function PoliceMenu(menu_title)
    local menu_police = RageUI.CreateMenu(menu_title,
        "Bienvenue " .. ESX.GetPlayerData().firstName .. " " .. ESX.GetPlayerData().lastName .. " 👮")
    local menu_interaction = RageUI.CreateSubMenu(menu_police, menu_title, "Intéraction citoyen(s")
    local menu_informatif = RageUI.CreateSubMenu(menu_police, menu_title, "Informations")
    local menu_annonce = RageUI.CreateSubMenu(menu_police, menu_title, "Annonce")
    local menu_renfort = RageUI.CreateSubMenu(menu_police, menu_title, "Demande de renfort")
    local menu_vehicle = RageUI.CreateSubMenu(menu_police, menu_title, "Intéraction véhicule(s)")
    local divers = RageUI.CreateSubMenu(menu_police, menu_title, "Code Radio")
    local menu_boss = RageUI.CreateSubMenu(menu_police, menu_title, "Gestion Boss")
    -- ParislifeRP : amendes du Code Pénal
    local menu_amende = RageUI.CreateSubMenu(menu_interaction, menu_title, "CODE PENAL - AMENDES")
    local menu_amende_cat = RageUI.CreateSubMenu(menu_amende, menu_title, "CODE PENAL")
    local amendeCat = 1
    menu_police:SetRectangleBanner(0, 0, 0)
    menu_interaction:SetRectangleBanner(0, 0, 0)
    menu_vehicle:SetRectangleBanner(0, 0, 0)
    divers:SetRectangleBanner(0, 0, 0)
    menu_renfort:SetRectangleBanner(0, 0, 0)
    menu_informatif:SetRectangleBanner(0, 0, 0)
    menu_annonce:SetRectangleBanner(0, 0, 0)
    menu_boss:SetRectangleBanner(0, 0, 0)
    menu_amende:SetRectangleBanner(0, 0, 0)
    menu_amende_cat:SetRectangleBanner(0, 0, 0)

    RageUI.Visible(menu_police, not RageUI.Visible(menu_police))
    while menu_police do
        Citizen.Wait(0)

        RageUI.IsVisible(menu_police, function()
            if Config.Service then
                RageUI.Button("Annonce", "Permet d'émettre des annonces aux Citoyens.", { RightLabel = "📢" },
                    true, {}, menu_annonce)
                if ESX.GetPlayerData() and ESX.GetPlayerData().job and ESX.GetPlayerData().job.name ~= "douane" then
                    RageUI.Button("Demande de renfort",
                        "Permet d'envoyez et de demander du renfort Police ou d'autres services.", { RightLabel = "💬" },
                        true, {}, menu_renfort)
                end
                RageUI.Button("Informations personnel", "Mes informations personnels.", { RightLabel = "🔎" },
                    true, {}, menu_informatif)
                RageUI.Button("Intéraction citoyen(s)",
                    "Permet d'avoir toute les intéractions envers nos citoyens.", { RightLabel = "👮" }, true,
                    {}, menu_interaction)
                RageUI.Button("Intéraction véhicule(s)",
                    "Permet d'avoir toute les intéractions concernant les véhicules.", { RightLabel = "🚘" }, true,
                    {}, menu_vehicle)
                RageUI.Button("Sortir/Ranger Bouclier",
                    "Sortir ou Ranger son bouclier, en cas de maintien de l'ordre ou autres.", { RightLabel = "🛡️" },
                    true, {
                        onSelected = function()
                            ExecuteCommand('policefdo')
                        end
                    })
                RageUI.Button("Arme au torse", "Avoir son arme au torse.", { RightLabel = "🔫" }, true,
                    {
                        onSelected = function()
                            ExecuteCommand('sling 1')
                        end
                    })
                RageUI.Button("Code Radio", "Liste des codes radios.", { RightLabel = "🎙️" }, true,
                    {}, divers)
                if ESX.PlayerData.job.grade_name == 'boss' then
                    RageUI.Button("Gestion Boss", "Onglet réservé au Boss.", { RightLabel = "👑" }, true,
                        {}, menu_boss)
                end
            else
                RageUI.Separator("")
                RageUI.Separator("~r~Vous n'êtes pas en service")
                RageUI.Separator("")
            end
        end, function()
        end)


        RageUI.IsVisible(menu_informatif, function()
            local function createServiceButton(text, info)
                RageUI.Button(text, nil, { RightLabel = "👮" }, true, {
                    onSelected = function()
                        TriggerServerEvent('ryze:informatif', info)
                    end
                })
            end

            createServiceButton("Prise de service", "prise")
            createServiceButton("Fin de service", "fin")
            createServiceButton("Pause de service (15min)", "pause")
            createServiceButton("Standby", "standby")
            createServiceButton("Controle en cours", "control")
            createServiceButton("Refus d'obtempérer", "refus")
            createServiceButton("Crime en cours", "crime")
        end, function()
        end)

        RageUI.IsVisible(menu_annonce, function()
            local function createAnnonceButton(text, rightLabel, annonce)
                RageUI.Button(text, nil, { RightLabel = rightLabel }, true, {
                    onSelected = function()
                        TriggerServerEvent('ryze:annonce', annonce)
                    end
                })
            end

            createAnnonceButton("Disponible", "✅", "dispo")
            createAnnonceButton("Indisponible", "❌", "indispo")
            createAnnonceButton("Recrutement", "🗨️", "recrutement")
        end, function()
        end)

        RageUI.IsVisible(menu_renfort, function()
            local function createRenfortButton(text, raison, system)
                RageUI.Button(text, nil, { RightLabel = "👮" }, canAskRenfort, {
                    onSelected = function()
                        TriggerServerEvent("ryze:AskRenfort", raison, system or false)
                        AskRenfort()
                    end
                })
            end

            createRenfortButton("Demande de renfort → ~g~Légère", "petit")
            createRenfortButton("Demande de renfort → ~o~Importante", "importante")
            createRenfortButton("Demande de renfort → ~r~Urgente", "omgad", "omgad")
            RageUI.Separator("~r~↓ ~b~Autres Services ~r~↓")
            if ESX.PlayerData.job.name == "police" then
                createRenfortButton("Renfort - ~p~GN", "petitt", "toGN")
                createRenfortButton("Renfort - ~p~PM", "petitt", "toPM")
            elseif ESX.PlayerData.job.name == "gn" then
                createRenfortButton("Renfort - ~p~Police", "petitt", "toPN")
                createRenfortButton("Renfort - ~p~PM", "petitt", "toPM")
            else -- PM
                createRenfortButton("Renfort - ~p~Police", "petitt", "toPN")
                createRenfortButton("Renfort - ~p~GN", "petitt", "toGN")
            end
        end, function()
        end)


        RageUI.IsVisible(divers, function()
            RageUI.Button("TN750 de ", "", { RightLabel = "" }, true, {})
            RageUI.Button("Négatif", "", { RightLabel = "" }, true, {})
            RageUI.Button("Affirmatif", "", { RightLabel = "" }, true, {})
            RageUI.Button("Occupé", "", { RightLabel = "10-6" }, true, {})
            RageUI.Button("En service", "", { RightLabel = "10-8" }, true, {})
            RageUI.Button("Répéter le dernier message", "", { RightLabel = "" }, true, {})
            RageUI.Button("Fin de service", "", { RightLabel = "" }, true, {})
            RageUI.Button("Attente dispatch", "", { RightLabel = "" }, true, {})
            RageUI.Button("Escorte ou convoi", "", { RightLabel = "" }, true, {})
            RageUI.Button("En route vers ...", "", { RightLabel = "" }, true, {})
            RageUI.Button("Votre localisation", "", { RightLabel = "" }, true, {})
            RageUI.Button("Vérification immatriculation", "", { RightLabel = "" }, true, {})
            RageUI.Button("Tirs d'armes à feu", "", { RightLabel = "" }, true, {})
            RageUI.Button("Demande de renfort", "", { RightLabel = "" }, true, {})
            RageUI.Button("Cambriolage en cours", "", { RightLabel = "" }, true, {})
            RageUI.Button("Contrôle routier", "", { RightLabel = "" }, true, {})
            RageUI.Button("Go Fast", "", { RightLabel = "" }, true, {})
            RageUI.Button("Braquage de supérette", "", { RightLabel = "" }, true, {})
            RageUI.Button("Prise de patrouille", "", { RightLabel = "" }, true, {})
            RageUI.Button("Accident", "", { RightLabel = "" }, true, {})
            RageUI.Button("Demande dépanneuse", "", { RightLabel = "" }, true, {})
            RageUI.Button("Demande secours", "", { RightLabel = "" }, true, {})
            RageUI.Button("Délit de fuite", "", { RightLabel = "" }, true, {})
            RageUI.Button("Braquage d'atm", "", { RightLabel = "" }, true, {})
            RageUI.Button("Vol de véhicule", "", { RightLabel = "" }, true, {})
            RageUI.Button("Vente de drogue", "", { RightLabel = "" }, true, {})
            RageUI.Button("Braquage", "", { RightLabel = "" }, true, {})
            RageUI.Button("Arrivé sur scène", "", { RightLabel = "" }, true, {})
            RageUI.Button("Officier en danger", "", { RightLabel = "" }, true, {})
        end)

        RageUI.IsVisible(menu_vehicle, function()
            RageUI.Button("Rechercher une plaque", nil, { RightLabel = "🔍" }, true,
                {
                    onSelected = function()
                        RageUI.CloseAll()
                        local input = PRLF_InputDialog('Recherche plaque', { 'Plaque d\'immatriculation' })

                        if not input then return end
                        if input[1] then
                            ESX.TriggerServerCallback('ryze_police:getVehicleInfos', function(info_data)
                                if info_data then
                                    local info = {
                                        plate = info_data.plate,
                                        owner = "Inconnu"
                                    }
                                    local plate = info_data.plate
                                    if info_data.owner then
                                        info.owner = info_data.owner
                                    end

                                    exports.ox_lib:registerContext({
                                        id = 'ryze_police_plate_search',
                                        title = 'Recherche de plaque',
                                        menu = 'ryze_police_plate_search',
                                        options = {
                                            {
                                                title = 'Plaque d\'immatriculation recherché : ' .. info.plate,
                                                icon = 'hand',
                                            },
                                            {
                                                title = 'Propriétaire du véhicule : ' .. info.owner,
                                                icon = 'user'
                                            },
                                            {
                                                title = 'Fermer la recherche',
                                                icon = 'close',
                                                onSelect = function()
                                                    exports.ox_lib:hideContext(true)
                                                end
                                            },
                                        }
                                    })

                                    exports.ox_lib:showContext('ryze_police_plate_search')
                                end
                            end, input[1])
                        end
                    end
                })


            RageUI.Button("Crocheter un véhicule", nil, { RightLabel = "👮" }, true,
                {
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local vehicle = ESX.Game.GetVehicleInDirection()

                        if DoesEntityExist(vehicle) then
                            TaskStartScenarioInPlace(playerPed, 'WORLD_HUMAN_WELDING', 0, true)
                            Citizen.Wait(5000)
                            ClearPedTasksImmediately(playerPed)

                            SetVehicleDoorsLocked(vehicle, 1)
                            SetVehicleDoorsLockedForAllPlayers(vehicle, false)
                            PoliceNotify("~g~Véhicule crocheté !")
                        else
                            PoliceNotify("Un conseil: Regarde autour de toi avant de crocheter un véhicule.")
                        end
                    end
                })


            RageUI.Button("Mettre un véhicule en fourriere", nil, { RightLabel = "🚘" }, true,
                {
                    onSelected = function()
                        local playerPed = PlayerPedId()

                        if IsPedSittingInAnyVehicle(playerPed) then
                            local vehicle = GetVehiclePedIsIn(playerPed, false)

                            if GetPedInVehicleSeat(vehicle, -1) == playerPed then
                                PoliceNotify('la voiture a été mis en fourrière')
                                ESX.Game.DeleteVehicle(vehicle)
                            else
                                PoliceNotify('Met toi place conducteur, ou sortez de la voiture.')
                            end
                        else
                            local vehicle = ESX.Game.GetVehicleInDirection()

                            if DoesEntityExist(vehicle) then
                                TaskStartScenarioInPlace(PlayerPedId(), 'CODE_HUMAN_MEDIC_TEND_TO_DEAD', 0, true)
                                Citizen.Wait(200)
                                ClearPedTasks(playerPed)
                                PoliceNotify('La voiture à été placer en fourriere.')
                                ESX.Game.DeleteVehicle(vehicle)
                            else
                                PoliceNotify('Aucune voitures autour')
                            end
                        end
                    end
                })
        end, function()
        end)



        RageUI.IsVisible(menu_interaction, function()
            local function getClosest(threshold)
                local cp, cd = ESX.Game.GetClosestPlayer()
                if cp ~= -1 and cd <= threshold then
                    return cp, cd
                end
                return nil, nil
            end

            local function notifyNoPlayer()
                PoliceNotify('Aucun joueur à proximité')
            end

            RageUI.Button("Palper/Fouiller l'individu", "Procéder à une palpation/fouille d'un individu.",
                { RightLabel = "🔍" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            --[[    ESX.TriggerServerCallback('ryzeopenInventory', function(data)
                                if data then ]]
                            ExecuteCommand("me fouille l'individu")
                            exports.ox_inventory:openInventory('player', GetPlayerServerId(cp))
                            --[[                              else
                                    PoliceNotify("~r~Errreuuuuur !!!!!!!!!")
                                end
                            end, cp) ]]
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Vérification d'Identité
            RageUI.Button("Vérification d'Identité", "Permet de vérifier l'identité complète d'un individu.",
                { RightLabel = "🔍" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            PoliceNotify("Recherche en cours...")
                            tabletProp = startTabletAnimation()
                            Citizen.Wait(2000)
                            ESX.TriggerServerCallback('ryze:getOtherPlayerData', function(data)
                                carteidentite(cp, data)
                            end, GetPlayerServerId(cp))
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Mettre une amende : ouvre le Code Pénal
            RageUI.Button("Mettre une amende", "Choisir une infraction du Code Pénal.", { RightLabel = "📝" }, true,
                {}, menu_amende)

            if ESX.PlayerData.job.name == "douane" then
                local hasAppliedFacture = false
                RageUI.Button("Envoyer une Facture", "Envoyer une facture. 50% reversé à l'entreprise.",
                    { RightLabel = "🧾" }, true,
                    {
                        onSelected = function()
                            if not hasAppliedFacture then
                                RageUI.Visible(menu_police, false)
                                local factureAmount = KeyboardInput("Entrez le montant de la facture:", "", 8)
                                factureAmount = tonumber(factureAmount)
                                if factureAmount and factureAmount > 0 and factureAmount < 300000 then
                                    local cp, _ = getClosest(2.0)
                                    if cp then
                                        TriggerServerEvent('ryze_police:giveFacture', GetPlayerServerId(cp), factureAmount)
                                        hasAppliedFacture = true
                                        Citizen.Wait(1)
                                        hasAppliedFacture = false
                                    else
                                        PoliceNotify("Aucun joueur à proximité.")
                                    end
                                else
                                    PoliceNotify(
                                        "Montant invalide ou vous devez mettre un montant inférieur à 300'000€ !")
                                end
                            end
                        end
                    })
            end

            RageUI.Button("Menotter/Déménotter l'individu", "Menotter/Déménotter un individu.",
                { RightLabel = "⛓️" }, true, {
                    onSelected = function()
                        local ped = PlayerPedId()
                        local cp, _ = getClosest(2.0)

                        if cp then
                            local id = GetPlayerServerId(cp)
                            TriggerServerEvent('ryze_police:startArrest', id)
                            Wait(3100)
                            TriggerServerEvent('ryze:handcuff', id)
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Escorter l'individu
            RageUI.Button("Escorter l'individu", "Escort un individu.", { RightLabel = "👮" }, true,
                {
                    onSelected = function()
                        ExecuteCommand("grab2")
                    end
                })

            -- Mettre dans un véhicule
            RageUI.Button("Mettre dans un véhicule", "Pouvoir mettre un individu dans un véhicule de Police.",
                { RightLabel = "🚔" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('ryze_police:putInVehicle', GetPlayerServerId(cp))
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Sortir du véhicule
            RageUI.Button("Sortir du véhicule", "Pouvoir sortir un individu dans un véhicule de Police.",
                { RightLabel = "🚔" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('ryze_police:OutVehicle', GetPlayerServerId(cp))
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Enlever/Saisir son code
            RageUI.Button("Enlever/Saisir son code", "Pour enlever le code de la route à quelqu'un",
                { RightLabel = "👮" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'dmv')
                            PoliceNotify('Vous avez retiré le code de la route')
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Saisir son permis de conduire
            RageUI.Button("Saisir son permis de conduire", "Pour saisir le permis de conduire à quelqu'un",
                { RightLabel = "👮" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'drive')
                            PoliceNotify('Vous avez retiré le permis de conduire')
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Saisir son permis moto
            RageUI.Button("Saisir son permis moto", "Pour saisir le permis moto à quelqu'un",
                { RightLabel = "👮" },
                true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'drive_bike')
                            PoliceNotify('Vous avez retiré le permis moto')
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Saisir son permis camion
            RageUI.Button("Saisir son permis camion", "Pour saisir le permis camion à quelqu'un",
                { RightLabel = "👮" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'drive_truck')
                            PoliceNotify('Vous avez retiré le permis camion')
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            -- Saisir son permis bateau
            RageUI.Button("Saisir son permis bateau", "Pour saisir le permis bateau à quelqu'un",
                { RightLabel = "👮" }, true, {
                    onSelected = function()
                        local cp, _ = getClosest(3.0)
                        if cp then
                            TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'boat')
                            PoliceNotify('Vous avez retiré le permis bateau')
                        else
                            notifyNoPlayer()
                        end
                    end
                })

            if ESX.PlayerData.job.grade_name == 'boss' or
                ESX.PlayerData.job.grade_name == 'commandant' or
                ESX.PlayerData.job.grade_name == 'commandantd' or
                ESX.PlayerData.job.grade_name == 'commandantdd' or
                ESX.PlayerData.job.grade_name == 'commandantddd' then
                RageUI.Button("Donner le PPA", "Pour donner le permis port d'arme à quelqu'un",
                    { RightLabel = "→" }, true, {
                        onSelected = function()
                            local cp, _ = getClosest(3.0)
                            if cp then
                                TriggerServerEvent('esx_license:addLicense', GetPlayerServerId(cp), 'weapon')
                                PoliceNotify('Vous avez donné le PPA')
                            else
                                notifyNoPlayer()
                            end
                        end
                    })
                RageUI.Button("Enlever le PPA", "Pour enlever le permis port d'arme à quelqu'un",
                    { RightLabel = "→" }, true, {
                        onSelected = function()
                            local cp, _ = getClosest(3.0)
                            if cp then
                                TriggerServerEvent('esx_license:removeLicense', GetPlayerServerId(cp), 'weapon')
                                PoliceNotify('Vous avez retiré le PPA')
                            else
                                notifyNoPlayer()
                            end
                        end
                    })
            end
        end, function()
        end)

        -- ParislifeRP : Code Pénal - choix de la catégorie
        RageUI.IsVisible(menu_amende, function()
            for i, cat in ipairs(CodePenal.Categories) do
                RageUI.Button(cat.label, ("%d infraction(s)"):format(#cat.items),
                    { RightLabel = cat.icon }, true, {
                        onSelected = function() amendeCat = i end
                    }, menu_amende_cat)
            end
            RageUI.Separator("")
            RageUI.Button("Montant personnalisé", "Entrer un montant libre (hors Code Pénal).", { RightLabel = "✏️" },
                true, {
                    onSelected = function()
                        local fineAmount = tonumber(KeyboardInput("Entrez le montant de l'amende:", "", 8))
                        if fineAmount and fineAmount > 0 and fineAmount < 300000 then
                            local cp, cd = ESX.Game.GetClosestPlayer()
                            if cp ~= -1 and cd <= 3.0 then
                                TriggerServerEvent('esx_policejob:giveFineFromBank', GetPlayerServerId(cp), fineAmount)
                            else
                                PoliceNotify("Aucun joueur à proximité.")
                            end
                        else
                            PoliceNotify("Montant invalide ou vous devez mettre un montant inférieur à 300'000€ !")
                        end
                    end
                })
        end, function()
        end)

        -- ParislifeRP : Code Pénal - infractions d'une catégorie (envoi direct à la personne la plus proche)
        RageUI.IsVisible(menu_amende_cat, function()
            local cat = CodePenal.Categories[amendeCat]
            if not cat then return end
            RageUI.Separator(cat.icon .. " " .. cat.label)
            for i, it in ipairs(cat.items) do
                local right
                if it.seizure then right = "Saisie"
                elseif it.unit then right = ("%s€/%s"):format(FormatEuro(it.price), it.unit)
                else right = FormatEuro(it.price) .. "€" end
                local desc = it.gav
                if it.unit then desc = desc .. " | Quantité demandée après le clic"
                elseif it.seizure then desc = desc .. " | Montant demandé après le clic" end
                RageUI.Button(it.label, desc, { RightLabel = right }, true, {
                    onSelected = function()
                        local qty = 1
                        if it.seizure then
                            qty = tonumber(PRLF_KeyboardInput(it.label .. " - montant saisi (€)", "", 9, true))
                        elseif it.unit then
                            qty = tonumber(PRLF_KeyboardInput(("%s - quantité (%s)"):format(it.label, it.unit), "1", 5, true))
                        end
                        if not qty or qty <= 0 then
                            PoliceNotify("~r~Montant ou quantité invalide.")
                            return
                        end
                        local cp, cd = ESX.Game.GetClosestPlayer()
                        if cp == -1 or cd > 3.0 then
                            PoliceNotify("Aucun joueur à proximité.")
                            return
                        end
                        TriggerServerEvent('prlf_police:codeFine', GetPlayerServerId(cp), amendeCat, i, math.floor(qty))
                    end
                })
            end
        end, function()
        end)

        -- Onglet Boss : Historique achats stock
        RageUI.IsVisible(menu_boss, function()
            RageUI.Button("📦 Historique achats stock", "Voir l'historique des achats de l'armurerie.",
                { RightLabel = "→" }, true,
                {
                    onSelected = function()
                        RageUI.CloseAll()
                        ESX.TriggerServerCallback('ryze_police:getStockHistory', function(history)
                            if not history or #history == 0 then
                                PoliceNotify("~r~Aucun historique d'achat trouvé.")
                                return
                            end

                            local options = {}
                            for i, entry in ipairs(history) do
                                local dateStr = entry.date or "Inconnue"
                                table.insert(options, {
                                    title = '🔹 ' .. (entry.firstname or '?') .. ' ' .. (entry.lastname or '?'),
                                    description = '📦 Item: ' ..
                                        (entry.item or '?') .. '  |  x' .. (entry.count or 1) .. '\n📅 ' .. dateStr,
                                    icon = 'box',
                                })
                            end

                            table.insert(options, {
                                title = '❌ Fermer',
                                icon = 'xmark',
                                onSelect = function()
                                    exports.ox_lib:hideContext(true)
                                end
                            })

                            exports.ox_lib:registerContext({
                                id = 'ryze_police_stock_history',
                                title = '📋 Historique Achats Stock',
                                options = options
                            })

                            exports.ox_lib:showContext('ryze_police_stock_history')
                        end)
                    end
                })
        end, function()
        end)


        if not RageUI.Visible(menu_police) and not RageUI.Visible(menu_informatif) and not RageUI.Visible(menu_annonce) and not RageUI.Visible(menu_renfort) and not RageUI.Visible(menu_vehicle) and not RageUI.Visible(menu_interaction) and not RageUI.Visible(divers) and not RageUI.Visible(menu_boss) and not RageUI.Visible(menu_amende) and not RageUI.Visible(menu_amende_cat) then
            menu_police = RMenu:DeleteType("LSPD", true)
        end
    end
end

Keys.Register('F6', 'fouille', 'Ouvrir le Menu Police', function()
    if ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name then
        local configJob = Config.Jobs[ESX.PlayerData.job.name]
        if configJob then
            PoliceMenu(configJob.LabelJob)
        end
    end
end)


function carteidentite(player, data)
    local calSexe = "Non défini"
    local MMSLDO667 = RageUI.CreateMenu("Carte d'identité", "Informations")
    MMSLDO667:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(MMSLDO667, not RageUI.Visible(MMSLDO667))

    while MMSLDO667 do
        Citizen.Wait(0)
        RageUI.IsVisible(MMSLDO667, function()
            if data then
                local displayItems = {
                    { label = "Prenom & Nom : ", value = data.name },
                    { label = "Sexe : ",         value = data.sex == "m" and "Homme" or data.sex == "f" and "Femme" or "Non défini" },
                    { label = "Métier : ",       value = data.job },
                    { label = "Cité/Mafia : ",   value = data.job2 },
                    { label = "Taille : ",       value = data.height .. "cm" },
                    { label = "Né(e) le : ",     value = data.dob },
                    { label = "Num tél: ",       value = data.phone_number },
                    { label = "Espèce : ",       value = data.money },
                    { label = "Banque : ",       value = data.bank }
                }

                for _, item in ipairs(displayItems) do
                    RageUI.Button(item.label, nil, { RightLabel = item.value }, true, {})
                end

                RageUI.Separator("↓ Permis ↓")
                for i = 1, #data.licenses do
                    RageUI.Button(data.licenses[i].label, nil, { RightLabel = "" }, true, {})
                end
            else
                -- Chargement des données
                RageUI.Separator("")
                RageUI.Separator("Données en cours de chargement...")
                RageUI.Separator("")
                Wait(100)
                ESX.TriggerServerCallback('ryze:getOtherPlayerData', function(rData)
                    data = rData
                end, GetPlayerServerId(player))
            end
        end)

        if not RageUI.Visible(MMSLDO667) then
            stopTabletAnimation(tabletProp)
            MMSLDO667 = RMenu:DeleteType("Carte d'identite", true)
        end
    end
end

--------- Imput

-- 150000 -> 150 000
function FormatEuro(n)
    local s = tostring(math.floor(n))
    local out = s:reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (out:gsub('^ ', ''))
end

function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
    -- ParislifeRP : fenêtre de saisie Parislife (contour bleu) à la place du clavier GTA
    return PRLF_KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
end

RegisterNetEvent('ryze_police:putInVehicle')
AddEventHandler('ryze_police:putInVehicle', function()
    local playerPed = PlayerPedId()
    local coords    = GetEntityCoords(playerPed)

    if IsAnyVehicleNearPoint(coords.x, coords.y, coords.z, 5.0) then
        local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)

        if DoesEntityExist(vehicle) then
            local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle)
            local freeSeat = nil

            for i = maxSeats - 1, 0, -1 do
                if IsVehicleSeatFree(vehicle, i) then
                    freeSeat = i
                    break
                end
            end

            if freeSeat ~= nil then
                TaskWarpPedIntoVehicle(playerPed, vehicle, freeSeat)
            end
        end
    end
end)

RegisterNetEvent('ryze_police:OutVehicle')
AddEventHandler('ryze_police:OutVehicle', function(t)
    if IsPedInAnyVehicle(PlayerPedId(), true) then
        plyPos = GetEntityCoords(PlayerPedId(), true)
        local xnew = plyPos.x + 2
        local ynew = plyPos.y + 2

        SetEntityCoords(PlayerPedId(), xnew, ynew, plyPos.z)
    end
end)


RegisterNetEvent('Ryze:AnnonceClient')
AddEventHandler('Ryze:AnnonceClient', function(data)
    PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
    PoliceNotifyAdvanced(data.Title, data.Subtitle, data.Message, data.Char)

    Wait(1000)
    PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
end)


------------- PRISE SERVICE -----------------------

RegisterNetEvent('ryze:infoService')
AddEventHandler('ryze:infoService', function(dataNotification, nom)
    PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
    local message = dataNotification.Message:gsub("{nom}", nom)
    PoliceNotifyAdvanced(dataNotification.Title, dataNotification.Subtitle, message, dataNotification.Char)
    Wait(1000)
    PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
end)

------------------- RENFORT ----------------------------

-- renfort:setBlipp event removed, now using lb-tablet dispatch

RegisterNetEvent('ryze:handcuff')
AddEventHandler('ryze:handcuff', function()
    IsHandcuffed    = not IsHandcuffed;
    local playerPed = PlayerPedId()

    if IsHandcuffed then
        RequestAnimDict('mp_arresting')
        while not HasAnimDictLoaded('mp_arresting') do
            Citizen.Wait(100)
        end

        TaskPlayAnim(playerPed, 'mp_arresting', 'idle', 8.0, -8, -1, 49, 0, 0, 0, 0)
        RemoveAnimDict('mp_arresting')

        SetEnableHandcuffs(playerPed, true)
        DisablePlayerFiring(playerPed, true)
        SetCurrentPedWeapon(playerPed, `WEAPON_UNARMED`, true) -- unarm player
        SetPedCanPlayGestureAnims(playerPed, false)
    else
        ClearPedSecondaryTask(playerPed)
        SetEnableHandcuffs(playerPed, false)
        DisablePlayerFiring(playerPed, false)
        SetPedCanPlayGestureAnims(playerPed, true)
        FreezeEntityPosition(playerPed, false)
    end
end)

CreateThread(function()
    local DisableControlAction = DisableControlAction
    local IsEntityPlayingAnim = IsEntityPlayingAnim
    while true do
        local Sleep = 1000

        if IsHandcuffed then
            Sleep = 0

            -- DisableControlAction(0, 1, true) -- Disable pan
            -- DisableControlAction(0, 2, true) -- Disable tilt

            DisableControlAction(0, 24, true)  -- Attack
            DisableControlAction(0, 257, true) -- Attack 2
            DisableControlAction(0, 25, true)  -- Aim
            DisableControlAction(0, 263, true) -- Melee Attack 1
            DisableControlAction(0, 32, true)  -- W
            DisableControlAction(0, 34, true)  -- A
            DisableControlAction(0, 31, true)  -- S
            DisableControlAction(0, 30, true)  -- D

            DisableControlAction(0, 45, true)  -- Reload
            DisableControlAction(0, 22, true)  -- Jump
            DisableControlAction(0, 44, true)  -- Cover
            DisableControlAction(0, 37, true)  -- Select Weapon
            DisableControlAction(0, 23, true)  -- Also 'enter'?

            DisableControlAction(0, 288, true) -- Disable phone
            DisableControlAction(0, 289, true) -- Inventory
            DisableControlAction(0, 170, true) -- Animations
            DisableControlAction(0, 167, true) -- Job

            DisableControlAction(0, 0, true)   -- Disable changing view
            DisableControlAction(0, 26, true)  -- Disable looking behind
            DisableControlAction(0, 73, true)  -- Disable clearing animation
            DisableControlAction(2, 199, true) -- Disable pause screen

            DisableControlAction(0, 59, true)  -- Disable steering in vehicle
            DisableControlAction(0, 71, true)  -- Disable driving forward in vehicle
            DisableControlAction(0, 72, true)  -- Disable reversing in vehicle

            DisableControlAction(2, 36, true)  -- Disable going stealth

            DisableControlAction(0, 47, true)  -- Disable weapon
            DisableControlAction(0, 264, true) -- Disable melee
            DisableControlAction(0, 257, true) -- Disable melee
            DisableControlAction(0, 140, true) -- Disable melee
            DisableControlAction(0, 141, true) -- Disable melee
            DisableControlAction(0, 142, true) -- Disable melee
            DisableControlAction(0, 143, true) -- Disable melee
            DisableControlAction(0, 75, true)  -- Disable exit vehicle
            DisableControlAction(27, 75, true) -- Disable exit vehicle

            if IsEntityPlayingAnim(ESX.PlayerData.ped, 'mp_arresting', 'idle', 3) ~= 1 then
                ESX.Streaming.RequestAnimDict('mp_arresting', function()
                    TaskPlayAnim(ESX.PlayerData.ped, 'mp_arresting', 'idle', 8.0, -8, -1, 49, 0.0, false, false, false)
                    RemoveAnimDict('mp_arresting')
                end)
            end
        end
        Wait(Sleep)
    end
end)


-- Handcuff
RegisterNetEvent('ryze_police:arrested')
AddEventHandler('ryze_police:arrested', function(target)
    local playerPed = GetPlayerPed(-1)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(target))

    RequestAnimDict(SectionAnimation)

    while not HasAnimDictLoaded(SectionAnimation) do
        Citizen.Wait(10)
    end

    AttachEntityToEntity(GetPlayerPed(-1), targetPed, 11816, -0.1, 0.45, 0.0, 0.0, 0.0, 20.0, false, false, false, false,
        20, false)
    TaskPlayAnim(playerPed, SectionAnimation, AnimationCrook, 8.0, -8.0, 5500, 33, 0, false, false, false)

    Citizen.Wait(950)
    DetachEntity(GetPlayerPed(-1), true, false)
end)

RegisterNetEvent('ryze_police:arrest')
AddEventHandler('ryze_police:arrest', function()
    local playerPed = GetPlayerPed(-1)

    RequestAnimDict(SectionAnimation)
    while not HasAnimDictLoaded(SectionAnimation) do
        Citizen.Wait(10)
    end

    TaskPlayAnim(playerPed, SectionAnimation, AnimationCop, 8.0, -8.0, 5500, 33, 0, false, false, false)
    Citizen.Wait(3000)
end)

RegisterNetEvent('ryze_police:askFacture')
AddEventHandler('ryze_police:askFacture', function(policierSource, factureAmount, jobLabel)
    local alert = lib.alertDialog({
        header = '🧾 Facture reçue',
        content = 'Vous avez reçu une facture de **' ..
            factureAmount .. '€** de la part de **' .. jobLabel .. '**.\n\nAcceptez-vous de payer ?',
        centered = true,
        cancel = true,
        labels = {
            confirm = 'Payer',
            cancel = 'Refuser'
        }
    })

    if alert == 'confirm' then
        TriggerServerEvent('ryze_police:respondFacture', policierSource, factureAmount, true)
    else
        TriggerServerEvent('ryze_police:respondFacture', policierSource, factureAmount, false)
    end
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
