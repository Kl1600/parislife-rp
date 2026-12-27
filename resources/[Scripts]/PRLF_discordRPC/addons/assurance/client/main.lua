Core.RegisterAddon("assurance", "client")

local function OpenInsuranceMenu()
    local mainMenuOptions = {}
    local vip = nil
    if GetResourceState('ryze_vip') == 'started' then
        vip = exports["ryze_vip"]:GetVIP()
    end

    for _, category in pairs(Assurance.Menu.categories) do
        if category.enabled then
            local subMenuOptions = {}
            for _, option in ipairs(category.subMenuOptions) do
                if vip then
                    if vip == "diamond" then
                        option.price = 0
                        option.description = "Prix: 0€ (Abonnements DIAMANTS)"
                    elseif vip == "secret" then
                        option.price = 0
                        option.description = "Prix: 0€ (Abonnements SECRET)"
                    elseif vip == "secrett" then
                        option.price = 0
                        option.description = "Prix: 0€ (Abonnements SECRET +)"
                    end
                end
                local onSelectFunction = function()
                    print(category.type)
                end
                if category.type == 'vehicle' then
                    onSelectFunction = function()
                        GetUninsuredVehiclePlates(option, category.type)
                    end
                end
                table.insert(subMenuOptions, {
                    title = option.title,
                    description = option.description,
                    onSelect = onSelectFunction
                })
            end

            lib.registerContext({
                id = category.type .. '_menu',
                title = category.label,
                options = subMenuOptions
            })

            table.insert(mainMenuOptions, {
                title = category.label,
                menu = category.type .. '_menu'
            })
        end
    end

    function GetInsuredVehiclePlates()
        ESX.TriggerServerCallback('assurance:getInsuredPlates', function(insuredPlates)
            if insuredPlates then
                ShowInsuredVehiclePlatesMenu(insuredPlates)
            else
            end
        end, ESX.GetPlayerData().identifier)
    end

    table.insert(mainMenuOptions, {
        title = "Mes assurances en cours",
        description = "Liste des véhicules assurés",
        onSelect = function()
            GetInsuredVehiclePlates()
        end
    })

    lib.registerContext({
        id = 'main_insurance_menu',
        title = Assurance.Menu.mainTitle,
        icon = Assurance.Menu.mainIcon,
        description = "Description de la catégorie principale ici",
        options = mainMenuOptions
    })

    lib.showContext('main_insurance_menu')
end

function ShowInsuredVehiclePlatesMenu(insuredPlates)
    local options = {}

    for _, plateInfo in ipairs(insuredPlates) do
        local plate = plateInfo.plate
        local insuredUntil = plateInfo.insuredUntil
        local insuranceType = plateInfo.insuranceType

        local description = "Assuré jusqu'au " .. insuredUntil .. ", Plan: " .. insuranceType

        table.insert(options, {
            title = plate,
            description = description,
            onSelect = function()
            end
        })
    end

    lib.registerContext({
        id = 'insured_vehicle_plates_menu',
        title = 'Plaques d\'immatriculation assurées',
        options = options
    })

    lib.showContext('insured_vehicle_plates_menu')
end

local assurancePed = nil -- PNJ de l'assurance (aussi utilisé par le menu contextuel)

if Assurance.Ped.enabled then
    Citizen.CreateThread(function()
        local model = GetHashKey(Assurance.Ped.model)
        LoadModel(model)

        local x, y, z, heading = table.unpack(Assurance.Ped.coords)
        local ped = CreatePed(1, model, x, y, z, heading, false, true)
        SetEntityHeading(ped, heading)
        SetEntityInvincible(ped, true)
        SetPedCanPlayAmbientAnims(ped, true)
        FreezeEntityPosition(ped, true)
        assurancePed = ped

        if GetResourceState('ox_target') == 'started' then exports.ox_target:addLocalEntity(ped, {
            icon = "fa-solid fa-id-card",
            label = "Assurance",
            onSelect = function()
                OpenInsuranceMenu()
            end
        }) end
    end)
end

-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit) : « Assurance » sur le PNJ
-- =====================================================================
local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

local ctxRegistered = false
local function RegisterAssuranceContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local res, tries = FindCtx(), 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindCtx() end
    if not res then ctxRegistered = false return end
    Wait(1500)
    local ECM = exports[res]
    ECM:Register(function(_, _, _, hit)
        if not assurancePed or hit ~= assurancePed then return end
        if #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(hit)) > 3.0 then return end
        local id = ECM:AddItem(0, 'Assurance')
        ECM:LeftIcon(id, 'fa-solid fa-id-card')
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(OpenInsuranceMenu) end)
    end)
end
CreateThread(RegisterAssuranceContext)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterAssuranceContext) end
end)

Citizen.CreateThread(function()
    if Assurance.Blip.enabled then
        local blip = AddBlipForCoord(Assurance.Blip.coords.x, Assurance.Blip.coords.y, Assurance.Blip.coords.z)
        SetBlipSprite(blip, Assurance.Blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Assurance.Blip.scale)
        SetBlipColour(blip, Assurance.Blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Assurance.Blip.label)
        EndTextCommandSetBlipName(blip)
    end
end)

------------ FONCTION POUR RECUPERER LES PLAQUES NON ASSUREES

function GetUninsuredVehiclePlates(option, insuranceType)
    ESX.TriggerServerCallback('assurance:getUninsuredPlates', function(uninsuredPlates)
        if uninsuredPlates then
            ShowUninsuredVehiclePlatesMenu(uninsuredPlates, option, insuranceType)
        else
        end
    end, ESX.GetPlayerData().identifier)
end

------------ FONCTION POUR AFFICHER LES PLAQUES NON ASSUREES

function ShowUninsuredVehiclePlatesMenu(uninsuredPlates, plan, insuranceType)
    local options = {}

    for _, plate in ipairs(uninsuredPlates) do
        table.insert(options, {
            title = plate,
            onSelect = function()
                SelectInsurancePlan(plate, plan)
            end
        })
    end

    lib.registerContext({
        id = 'uninsured_vehicle_plates_menu',
        title = 'Plaques d\'immatriculation non assurées',
        options = options
    })

    lib.showContext('uninsured_vehicle_plates_menu')
end

------------ FONCTION D'ACHAT D'ASSURANCE

function SelectInsurancePlan(plate, plan)
    ESX.TriggerServerCallback('assurance:buyInsurance', function(success, message)
        if success then
            ESX.ShowNotification("Véhicule assuré avec succès pour le plan " .. plan.title)
            OpenInsuranceMenu() -- Potentiellement rafraîchir le menu ici pour refléter le changement
        else
            print(success, message)
            ESX.ShowNotification("Achat de l'assurance échoué. Fonds insuffisants?")
        end
    end, plate, plan.price, plan.duration)
    ESX.ShowNotification("Achat de l'assurance en cours...")
end
