ESX              = nil

-- =====================================================================
--  Notifications : toutes en dNotif Parislife (logo Paris)
-- =====================================================================
function MecaNotify(msg, subtitle, time)
    msg = tostring(msg or '')
    if msg:gsub('~%a~', ''):gsub('%s', '') == '' then return end
    subtitle = subtitle and (tostring(subtitle):gsub('~%a~', '')) or 'Mécano'
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, time or 6000, subtitle)
    else
        local esx = ESX or exports['es_extended']:getSharedObject()
        esx.ShowNotification(msg)
    end
end

RegisterNetEvent('fpwn_customs:notify')
AddEventHandler('fpwn_customs:notify', function(msg, subtitle, time)
    MecaNotify(msg, subtitle, time)
end)


--------------------------------------------------------------------------------
--                VARIABLES GLOBALES / CONSTANTES
--------------------------------------------------------------------------------

local canValider = false

-- Copie profonde générique, utilisée pour repartir d'une config fraîche à
-- chaque ouverture du menu (Config.bodyParts/extras/colorParts/neons/upgrades
-- ne doivent JAMAIS être modifiées directement, sinon les changements
-- persistent entre les sessions/joueurs pour toute la durée du serveur).
local function DeepCopy(orig)
    if type(orig) ~= 'table' then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[k] = DeepCopy(v)
    end
    return copy
end


RegisterNetEvent('fpwn_customs:valider')
AddEventHandler('fpwn_customs:valider', function()
    canValider = true
end)

RegisterNetEvent('fpwn_customs:facture')
AddEventHandler('fpwn_customs:facture', function(amount, source, profit)
    local facture = true
    local Notification = "Facture Customisation:\nPrix: " ..
        amount .. "€\n\n[~b~E~s~] pour payer\n[~b~G~s~] pour annuler"
    MecaNotify(Notification, 'Facture', 15000)

    local startTime = GetGameTimer() -- Récupère le temps de départ en ms

    Citizen.CreateThread(function()
        while facture do
            Citizen.Wait(1)

            if GetGameTimer() - startTime >= 15000 then
                TriggerServerEvent('fpwn_customs:cancel', source)
                MecaNotify("La facture a expiré.")
                facture = false
                break
            end

            if IsControlJustPressed(0, 38) then
                TriggerServerEvent('fpwn_customs:pay', source, amount, profit)
                facture = false
                break
            elseif IsControlJustPressed(0, 113) then
                TriggerServerEvent('fpwn_customs:cancel', source)
                MecaNotify("Facture annulée.")
                facture = false
                break
            end
        end
    end)
end)



local Vehicles                   = {}
local PlayerData                 = {}
local lsMenuIsShowed             = false
local isInLSMarker               = false
local myCar                      = {}
local vehicleClass               = nil
local vehiclePrice               = 150000

local shopProfitValue            = 0
local shopProfit                 = 10
local shopCart                   = {}
local totalCartValue             = 0
local canClose                   = false
local stop                       = false
local deleting                   = false

local mainMenu                   = nil
local bodyMenu                   = nil
local extrasMenu                 = nil
local colorMenu                  = nil
local neonMenu                   = nil
local upgradeMenu                = nil
local cartMenu                   = nil

-- Temp tables (pour stocker les éléments de config)
local tempBodyParts              = nil
local tempExtras                 = nil
local tempColorParts             = nil
local tempNeons                  = nil
local tempUpgrades               = nil

-- Indices d'affichage
local bodyPartIndex              = {
    [1]  = { modSpoilers = 1 },
    [2]  = { modFrontBumper = 1 },
    [3]  = { modRearBumper = 1 },
    [4]  = { modSideSkirt = 1 },
    [5]  = { modExhaust = 1 },
    [6]  = { modGrille = 1 },
    [7]  = { modHood = 1 },
    [8]  = { modFender = 1 },
    [9]  = { modRightFender = 1 },
    [10] = { modRoof = 1 },
    [11] = { modArmor = 1 },
    [12] = { wheels = 1 },
    [13] = { modFrontWheels = 1 },
}

local extrasIndex                = {
    [1]  = { modPlateHolder = 1 },
    [2]  = { modVanityPlate = 1 },
    [3]  = { modTrimA = 1 },
    [4]  = { modOrnaments = 1 },
    [5]  = { modDashboard = 1 },
    [6]  = { modDial = 1 },
    [7]  = { modDoorSpeaker = 1 },
    [8]  = { modSeats = 1 },
    [9]  = { modSteeringWheel = 1 },
    [10] = { modShifterLeavers = 1 },
    [11] = { modAPlate = 1 },
    [12] = { modSpeakers = 1 },
    [13] = { modTrunk = 1 },
    [14] = { modHydrolic = 1 },
    [15] = { modEngineBlock = 1 },
    [16] = { modAirFilter = 1 },
    [17] = { modStruts = 1 },
    [18] = { modArchCover = 1 },
    [19] = { modAerials = 1 },
    [20] = { modTrimB = 1 },
    [21] = { modTank = 1 },
    [22] = { modWindows = 1 },
    [23] = { modLivery = 1 },
    [24] = { modHorns = 1 },
}

local windowTintIndex            = 1
local colorPartIndex             = 1
local colorTypeIndex             = { [1] = 1, [2] = 1, [3] = 1, [5] = 1 }
local primaryColorIndex          = 1
local secondaryColorIndex        = 1
local interiorColorIndex         = 1
local pearlColorIndex            = 1

-- Couleurs perso
local primaryCustomColorIndex    = {
    [1] = { label = 'R', index = 0 },
    [2] = { label = 'G', index = 0 },
    [3] = { label = 'B', index = 0 }
}
local secondaryCustomColorIndex  = {
    [1] = { label = 'R', index = 0 },
    [2] = { label = 'G', index = 0 },
    [3] = { label = 'B', index = 0 }
}
local interiorCustomColorIndex   = {
    [1] = { label = 'R', index = 0 },
    [2] = { label = 'G', index = 0 },
    [3] = { label = 'B', index = 0 }
}

local primaryPaintFinishIndex    = 1
local secondaryPaintFinishIndex  = 1
local interiorPaintFinishIndex   = 1
local wheelColorIndex            = 1

local tyreSmokeActive            = false
local smokeColorIndex            = {
    [1] = { label = 'R', index = 0 },
    [2] = { label = 'G', index = 0 },
    [3] = { label = 'B', index = 0 }
}

local xenonActive                = false
local xenonColorIndex            = 1

-- Néons
local neonIndex                  = {
    [1] = { label = 'R', index = 0 },
    [2] = { label = 'G', index = 0 },
    [3] = { label = 'B', index = 0 }
}
local neon1, neon2, neon3, neon4 = false, false, false, false

-- Upgrades
local upgradeIndex               = {
    [1] = { modArmor = 1 },
    [2] = { modEngine = 1 },
    [3] = { modTransmission = 1 },
    [4] = { modBrakes = 1 },
    [5] = { modSuspension = 1 },
    [6] = { modTurbo = false },
}

local vehPedIsIn                 = nil
local vehModsOld                 = {}
local interiorColorOld           = nil
--------------------------------------------------------------------------------
--                INITIALISATION
--------------------------------------------------------------------------------

Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Citizen.Wait(100)
    end

    PlayerData = ESX.GetPlayerData()
    resetMenu()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    resetMenu()

    ESX.TriggerServerCallback('fpwn_customs:getVehiclesPrices', function(vehicles)
        Vehicles = vehicles
    end)
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
    resetMenu()

    ESX.TriggerServerCallback('fpwn_customs:getVehiclesPrices', function(vehicles)
        Vehicles = vehicles
    end)
end)

--------------------------------------------------------------------------------
--                FONCTIONS D'INITIALISATION DE MENU
--------------------------------------------------------------------------------

function resetMenu()
    -- (ancien menu RageUI supprimé : l'interface est maintenant en NUI)
    canValider = false
end

function CreateLSMenu() end

function getCarPrice()
    if vehPedIsIn then
        for i = 1, #Vehicles do
            if GetEntityModel(vehPedIsIn) == GetHashKey(Vehicles[i].model) then
                vehiclePrice = Vehicles[i].price
                break
            end
        end
    end
end

--------------------------------------------------------------------------------
--                REFRESH & RESET DES INDEX
--------------------------------------------------------------------------------

local function ResetBodyPartItems()
    if tempBodyParts then
        for i = 1, #tempBodyParts do
            if i ~= 12 then
                for x = #tempBodyParts[i]['items']['label'], 1, -1 do
                    tempBodyParts[i]['items']['label'][x] = nil
                end
            end
        end
    end
end

local function ResetWheelItems()
    if tempBodyParts then
        for x = #tempBodyParts[13]['items']['label'], 1, -1 do
            tempBodyParts[13]['items']['label'][x] = nil
        end
    end
end

local function ResetExtraItems()
    if tempExtras then
        for i = 1, #tempExtras do
            for x = #tempExtras[i]['items']['label'], 1, -1 do
                tempExtras[i]['items']['label'][x] = nil
            end
        end
    end
end

local function ResetNeonItems()
    neon1, neon2, neon3, neon4 = false, false, false, false
    neonIndex[1]['index'] = 0
    neonIndex[2]['index'] = 0
    neonIndex[3]['index'] = 0
end

local function ResetUpgradeItems()
    if tempUpgrades then
        for i = 1, #tempUpgrades do
            for x = #tempUpgrades[i]['items']['label'], 1, -1 do
                tempUpgrades[i]['items']['label'][x] = nil
            end
        end
    end
end

local function ResetPaintItems()
    windowTintIndex           = 1
    colorPartIndex            = 1
    colorTypeIndex            = { [1] = 1, [2] = 1, [3] = 1, [5] = 1 }

    primaryColorIndex         = 1
    secondaryColorIndex       = 1
    interiorColorIndex        = 1

    primaryCustomColorIndex   = {
        [1] = { label = 'R', index = 0 },
        [2] = { label = 'G', index = 0 },
        [3] = { label = 'B', index = 0 }
    }
    secondaryCustomColorIndex = {
        [1] = { label = 'R', index = 0 },
        [2] = { label = 'G', index = 0 },
        [3] = { label = 'B', index = 0 }
    }
    interiorCustomColorIndex  = {
        [1] = { label = 'R', index = 0 },
        [2] = { label = 'G', index = 0 },
        [3] = { label = 'B', index = 0 }
    }

    primaryPaintFinishIndex   = 1
    secondaryPaintFinishIndex = 1
    interiorPaintFinishIndex  = 1
    pearlColorIndex           = 1
    wheelColorIndex           = 1

    tyreSmokeActive           = false
    smokeColorIndex           = {
        [1] = { label = 'R', index = 0 },
        [2] = { label = 'G', index = 0 },
        [3] = { label = 'B', index = 0 }
    }

    xenonActive               = false
    xenonColorIndex           = 1
end

--------------------------------------------------------------------------------
--                REFRESH DES INDEX
--------------------------------------------------------------------------------

function RefreshBodyPartIndex()
    for k, v in pairs(vehModsOld) do
        for i = 1, #tempBodyParts do
            if k == tempBodyParts[i]['mod'] then
                bodyPartIndex[i][k] = v + ((tempBodyParts[i]['mod'] ~= 'wheels') and 2 or 1)
                break
            end
        end
    end
end

function RefreshExtrasIndex()
    for k, v in pairs(vehModsOld) do
        for i = 1, #tempExtras do
            if k == tempExtras[i]['mod'] then
                extrasIndex[i][k] = v + 2
                break
            end
        end
    end
end

function RefreshNeonIndex()
    neon1 = vehModsOld['neonEnabled'][1] or false
    neon2 = vehModsOld['neonEnabled'][2] or false
    neon3 = vehModsOld['neonEnabled'][3] or false
    neon4 = vehModsOld['neonEnabled'][4] or false

    neonIndex[1]['index'] = vehModsOld['neonColor'][1]
    neonIndex[2]['index'] = vehModsOld['neonColor'][2]
    neonIndex[3]['index'] = vehModsOld['neonColor'][3]
end

function RefreshUpgradeIndex()
    for k, v in pairs(vehModsOld) do
        for i = 1, #tempUpgrades do
            if k == tempUpgrades[i]['mod'] then
                if tempUpgrades[i]['modType'] ~= 18 then
                    upgradeIndex[i][k] = v + 2
                else
                    upgradeIndex[i][k] = v and true or false
                end
                break
            end
        end
    end
end

function RefreshPaintIndex()
    windowTintIndex = vehModsOld['windowTint'] + 2

    for i = 1, #Config.colorPalette - 2 do
        for k, v in pairs(Config.colorPalette[i]) do
            for x = 1, #v do
                if vehModsOld['color1'] == v[x] then
                    colorTypeIndex[1]       = (vehModsOld['hasCustomColorPrimary'] == 1) and 7 or i
                    primaryPaintFinishIndex = i
                    primaryColorIndex       = x
                end
                if vehModsOld['color2'] == v[x] then
                    colorTypeIndex[2]         = (vehModsOld['hasCustomColorSecondary'] == 1) and 7 or i
                    secondaryPaintFinishIndex = i
                    secondaryColorIndex       = x
                end
                if vehModsOld['pearlescentColor'] == v[x] then
                    colorTypeIndex[3] = i
                    pearlColorIndex   = x
                end
                if interiorColorOld == v[x] then
                    colorTypeIndex[5]  = i
                    interiorColorIndex = x
                end
                if vehModsOld['wheelColor'] == v[x] then
                    wheelColorIndex = x
                end
            end
        end
    end

    if vehModsOld['hasCustomColorPrimary'] == 1 then
        primaryCustomColorIndex[1]['index'] = vehModsOld['customColorPrimary'][1]
        primaryCustomColorIndex[2]['index'] = vehModsOld['customColorPrimary'][2]
        primaryCustomColorIndex[3]['index'] = vehModsOld['customColorPrimary'][3]
    end

    if vehModsOld['hasCustomColorSecondary'] == 1 then
        secondaryCustomColorIndex[1]['index'] = vehModsOld['customColorSecondary'][1]
        secondaryCustomColorIndex[2]['index'] = vehModsOld['customColorSecondary'][2]
        secondaryCustomColorIndex[3]['index'] = vehModsOld['customColorSecondary'][3]
    end

    if vehModsOld['hasCustomColorInterior'] == 1 then
        interiorCustomColorIndex[1]['index'] = vehModsOld['customColorInterior'][1]
        interiorCustomColorIndex[2]['index'] = vehModsOld['customColorInterior'][2]
        interiorCustomColorIndex[3]['index'] = vehModsOld['customColorInterior'][3]
    end

    tyreSmokeActive = (vehModsOld['modSmokeEnabled'] == true)
    if tyreSmokeActive then
        smokeColorIndex[1]['index'] = vehModsOld['tyreSmokeColor'][1]
        smokeColorIndex[2]['index'] = vehModsOld['tyreSmokeColor'][2]
        smokeColorIndex[3]['index'] = vehModsOld['tyreSmokeColor'][3]
    end

    xenonActive = (vehModsOld['modXenon'] == true)
    if xenonActive then
        xenonColorIndex = vehModsOld['xenonColor'] + 2
    end
end

--------------------------------------------------------------------------------
--                BUILD ITEMS (CONSTRUCTION DES LISTES)
--------------------------------------------------------------------------------

local function BuildBodyPartsLabel()
    for i = 1, #tempBodyParts do
        local modCount = GetNumVehicleMods(vehPedIsIn, tempBodyParts[i]['modType'])
        if modCount > 0 and i < 12 then
            for x = 1, modCount do
                if x == 1 then
                    table.insert(tempBodyParts[i]['items']['label'], string.format("[%d/%d]", x, modCount + 1))
                end
                table.insert(tempBodyParts[i]['items']['label'], string.format("[%d/%d]", x + 1, modCount + 1))
            end
        end
    end
end

local function BuildWheelsLabel()
    local modCount = GetNumVehicleMods(vehPedIsIn, tempBodyParts[13]['modType'])
    if modCount > 0 then
        for x = 1, modCount do
            if x == 1 then
                table.insert(tempBodyParts[13]['items']['label'], string.format("[%d/%d]", x, modCount + 1))
            end
            table.insert(tempBodyParts[13]['items']['label'], string.format("[%d/%d]", x + 1, modCount + 1))
        end
    end
end

local function BuildExtrasLabel()
    for i = 1, #tempExtras do
        local modCount = GetNumVehicleMods(vehPedIsIn, tempExtras[i]['modType'])
        if modCount > 0 then
            for x = 1, modCount do
                if x == 1 then
                    table.insert(tempExtras[i]['items']['label'], string.format("[%d/%d]", x, modCount + 1))
                end
                table.insert(tempExtras[i]['items']['label'], string.format("[%d/%d]", x + 1, modCount + 1))
            end
        end
    end
end

local function BuildUpgradesLabel()
    for i = 1, #tempUpgrades do
        local modCount = GetNumVehicleMods(vehPedIsIn, tempUpgrades[i]['modType'])
        if modCount > 0 then
            for x = 1, modCount do
                if x == 1 then
                    table.insert(tempUpgrades[i]['items']['label'], string.format("[%d/%d]", x, modCount + 1))
                end
                table.insert(tempUpgrades[i]['items']['label'], string.format("[%d/%d]", x + 1, modCount + 1))
            end
        end
    end
end

--------------------------------------------------------------------------------
--                GESTION DU PANIER
--------------------------------------------------------------------------------

local function findItem(tbl, value)
    if not tbl then return nil end
    for k, v in pairs(tbl) do
        if v == value then
            return k
        end
    end
    return nil
end

local function findKey(tbl, key)
    if tbl[key] then return tbl[key] end
    return nil
end

local function addToCart(label, mod, modType, index, price)
    local item = findKey(shopCart, mod)
    if item then
        shopCart[mod]['label']   = label
        shopCart[mod]['modType'] = modType
        shopCart[mod]['index']   = index
        shopCart[mod]['price']   = price
    else
        shopCart[mod] = {
            label   = label,
            modType = modType,
            index   = index,
            price   = price
        }
    end
    calcCartValue()
end

local function removeFromCart(mod)
    local item = findKey(shopCart, mod)
    if item then
        shopCart[mod] = nil
        calcCartValue()
    end
end

function calcCartValue()
    shopProfitValue = 0
    totalCartValue  = 0
    for _, v in pairs(shopCart) do
        local c         = v.price * (shopProfit / 100)
        shopProfitValue = math.round(shopProfitValue + c)
        totalCartValue  = math.round(totalCartValue + v.price + c)
    end
end

--------------------------------------------------------------------------------
--                VALIDATION / ANNULATION DES MODS
--------------------------------------------------------------------------------

function finishPurchase()
    local vehModsNew = ESX.Game.GetVehicleProperties(vehPedIsIn)
    terminatePurchase()
end

function terminatePurchase()
    for k in pairs(shopCart) do
        shopCart[k] = nil
    end
    stop = false
end

function compareMods(label, mod, modType, index, price)
    local vehModsNew = ESX.Game.GetVehicleProperties(vehPedIsIn)
    local interiorColorNew = GetVehicleInteriorColour(vehPedIsIn)
    local oldNeons = vehModsOld['neonEnabled'] or { false, false, false, false }
    local newNeons = vehModsNew['neonEnabled'] or { false, false, false, false }

    -- Vérifications pour chaque type de mod
    local hasChanged = false

    if mod ~= 'neonColor' and mod ~= 'tyreSmokeColor' and mod ~= 'customColorPrimary' and mod ~= 'customColorSecondary' then
        hasChanged = (vehModsOld[mod] ~= nil and vehModsNew[mod] ~= nil and vehModsOld[mod] ~= vehModsNew[mod])
    elseif mod == 'leftNeon' then
        hasChanged = (not oldNeons[1] and newNeons[1])
    elseif mod == 'rightNeon' then
        hasChanged = (not oldNeons[2] and newNeons[2])
    elseif mod == 'frontNeon' then
        hasChanged = (not oldNeons[3] and newNeons[3])
    elseif mod == 'backNeon' then
        hasChanged = (not oldNeons[4] and newNeons[4])
    elseif mod == 'neonColor' then
        hasChanged = (vehModsOld['neonColor'] ~= nil and vehModsNew['neonColor'] ~= nil and
            (vehModsOld['neonColor'][1] ~= vehModsNew['neonColor'][1] or
                vehModsOld['neonColor'][2] ~= vehModsNew['neonColor'][2] or
                vehModsOld['neonColor'][3] ~= vehModsNew['neonColor'][3]))
    elseif mod == 'tyreSmokeColor' then
        hasChanged = (vehModsOld['tyreSmokeColor'] ~= nil and vehModsNew['tyreSmokeColor'] ~= nil and
            (vehModsOld['tyreSmokeColor'][1] ~= vehModsNew['tyreSmokeColor'][1] or
                vehModsOld['tyreSmokeColor'][2] ~= vehModsNew['tyreSmokeColor'][2] or
                vehModsOld['tyreSmokeColor'][3] ~= vehModsNew['tyreSmokeColor'][3]))
    elseif mod == 'xenonColor' then
        hasChanged = (vehModsOld['xenonColor'] ~= nil and vehModsNew['xenonColor'] ~= nil and
            vehModsOld['xenonColor'] ~= vehModsNew['xenonColor'])
    elseif mod == 'interior' then
        hasChanged = (interiorColorOld ~= interiorColorNew)
    end

    if hasChanged then
        addToCart(label, mod, modType, index, price)
        if mod == 'customColorPrimary' then removeFromCart('color1') end
        if mod == 'customColorSecondary' then removeFromCart('color2') end
        if mod == 'color1' then removeFromCart('customColorPrimary') end
        if mod == 'interior' then removeFromCart('interior') end
        if mod == 'color2' then removeFromCart('customColorSecondary') end
    else
        -- remove neon if disabled
        if mod == 'leftNeon' and not newNeons[1] then removeFromCart('neonColor') end
        if mod == 'rightNeon' and not newNeons[2] then removeFromCart('neonColor') end
        if mod == 'frontNeon' and not newNeons[3] then removeFromCart('neonColor') end
        if mod == 'backNeon' and not newNeons[4] then removeFromCart('neonColor') end

        if mod == 'modSmokeEnabled' then removeFromCart('tyreSmokeColor') end
        if mod == 'modXenon' then removeFromCart('xenonColor') end
        removeFromCart(mod)
    end
end

function calcModPrice(parcel)
    local basePrice = 10000
    if vehiclePrice > 50000 and vehiclePrice <= 100000 then
        basePrice = 20000
    elseif vehiclePrice > 100000 then
        basePrice = 30000
    end
    return math.round((basePrice * (parcel / 100)) * 2)
end

function DeleteFromCart(k, modType)
    local vehModsNew       = ESX.Game.GetVehicleProperties(vehPedIsIn)
    local interiorColorNew = GetVehicleInteriorColour(vehPedIsIn)
    local function restoreNeonLightEnabled(index, oldVal)
        SetVehicleNeonLightEnabled(vehPedIsIn, index, oldVal)
    end

    -- On restaure l'ancien mod si l'utilisateur le supprime du panier
    if modType == -1 then
        if k == 'customColorPrimary' then
            if vehModsOld['hasCustomColorPrimary'] == 1 then
                SetVehicleCustomPrimaryColour(vehPedIsIn, table.unpack(vehModsOld['customColorPrimary']))
            else
                ClearVehicleCustomPrimaryColour(vehPedIsIn)
            end
        elseif k == 'customColorSecondary' then
            if vehModsOld['hasCustomColorSecondary'] == 1 then
                SetVehicleCustomSecondaryColour(vehPedIsIn, table.unpack(vehModsOld['customColorSecondary']))
            else
                ClearVehicleCustomSecondaryColour(vehPedIsIn)
            end
        elseif k == 'primaryPaintFinish' then
            SetVehicleColours(vehPedIsIn, vehModsOld['color1'], vehModsNew['color2'])
        elseif k == 'secondaryPaintFinish' then
            SetVehicleColours(vehPedIsIn, vehModsNew['color1'], vehModsOld['color2'])
        elseif k == 'interiorPaintFinish' then
            SetVehicleInteriorColour(vehPedIsIn, interiorColorNew)
        elseif k == 'color1' then
            SetVehicleColours(vehPedIsIn, vehModsOld['color1'], vehModsNew['color2'])
        elseif k == 'color2' then
            SetVehicleColours(vehPedIsIn, vehModsNew['color1'], vehModsOld['color2'])
        elseif k == 'interior' then
            SetVehicleInteriorColour(vehPedIsIn, interiorColorNew)
        elseif k == 'pearlescentColor' then
            SetVehicleExtraColours(vehPedIsIn, vehModsOld['pearlescentColor'], vehModsNew['wheelColor'])
        elseif k == 'wheelColor' then
            SetVehicleExtraColours(vehPedIsIn, vehModsNew['pearlescentColor'], vehModsOld['wheelColor'])
        elseif k == 'windowTint' then
            SetVehicleWindowTint(vehPedIsIn, vehModsOld['windowTint'])
        elseif k == 'tyreSmokeColor' then
            SetVehicleTyreSmokeColor(vehPedIsIn, table.unpack(vehModsOld['tyreSmokeColor']))
        elseif k == 'xenonColor' then
            SetVehicleXenonLightsColour(vehPedIsIn, vehModsOld['xenonColor'])
        elseif k == 'neonColor' then
            SetVehicleNeonLightsColour(vehPedIsIn, table.unpack(vehModsOld['neonColor']))
        elseif k == 'leftNeon' then
            restoreNeonLightEnabled(0, vehModsOld['neonEnabled'][1])
        elseif k == 'rightNeon' then
            restoreNeonLightEnabled(1, vehModsOld['neonEnabled'][2])
        elseif k == 'frontNeon' then
            restoreNeonLightEnabled(2, vehModsOld['neonEnabled'][3])
        elseif k == 'backNeon' then
            restoreNeonLightEnabled(3, vehModsOld['neonEnabled'][4])
        end
    else
        if k == 'modTurbo' or k == 'modSmokeEnabled' or k == 'modXenon' then
            if vehModsOld[k] or vehModsOld[k] == 1 then
                ToggleVehicleMod(vehPedIsIn, modType, true)
            else
                ToggleVehicleMod(vehPedIsIn, modType, false)
            end
            removeFromCart('modTurbo')
            removeFromCart('modSmokeEnabled')
            removeFromCart('modXenon')
        elseif k == 'modLivery' then
            SetVehicleMod(vehPedIsIn, modType, vehModsOld['modLivery'], false)
            SetVehicleLivery(vehPedIsIn, vehModsOld['modLivery'])
        elseif k == 'wheels' or k == 'modFrontWheels' then
            SetVehicleWheelType(vehPedIsIn, vehModsOld['wheels'])
            SetVehicleMod(vehPedIsIn, 23, vehModsOld['modFrontWheels'], false)
        else
            SetVehicleMod(vehPedIsIn, modType, vehModsOld[k], false)
        end
    end

    removeFromCart(k)
    RefreshBodyPartIndex()
    RefreshExtrasIndex()
    RefreshPaintIndex()
    RefreshNeonIndex()
    RefreshUpgradeIndex()
    deleting = false
end

--------------------------------------------------------------------------------
--                THREAD PRINCIPAL : GESTION DU MARKER ET DU MENU
--------------------------------------------------------------------------------

-- ParislifeRP : réparation directement sur les points custom (touche G), pour les 3 garages
local lscRepairing = false
local function RepairAtPoint(veh)
    if lscRepairing or not veh or veh == 0 or not DoesEntityExist(veh) then return end
    lscRepairing = true
    local core = GetResourceState('PRLF_Core') == 'started'
    if core then pcall(function() exports['PRLF_Core']:PauseHold(veh, 15000) end) end
    FreezeEntityPosition(veh, true)
    MecaNotify('~b~Réparation en cours...', 'Mécano')
    local done = GetGameTimer() + 5000
    while GetGameTimer() < done do
        DisableControlAction(0, 71, true) -- accélérer
        DisableControlAction(0, 72, true) -- freiner
        DisableControlAction(0, 75, true) -- sortir
        Wait(0)
    end
    if not NetworkHasControlOfEntity(veh) then
        NetworkRequestControlOfEntity(veh)
        local t = GetGameTimer()
        while not NetworkHasControlOfEntity(veh) and GetGameTimer() - t < 2000 do Wait(50) end
    end
    SetVehicleFixed(veh)
    SetVehicleDeformationFixed(veh)
    SetVehicleEngineHealth(veh, 1000.0)
    SetVehicleBodyHealth(veh, 1000.0)
    SetVehicleUndriveable(veh, false)
    FreezeEntityPosition(veh, false)
    if core then pcall(function() exports['PRLF_Core']:NotifyRepaired(veh) end) end
    TriggerServerEvent('vMecano:actionDone', 'repair')
    MecaNotify('~g~Véhicule réparé !', 'Mécano')
    lscRepairing = false
end

CreateThread(function()
    while true do
        local Timer = 500
        local playerPed = PlayerPedId()
        if IsPedInAnyVehicle(playerPed, false) then
            local isInLSMarker = false


            local coords = GetEntityCoords(playerPed)
            local service = exports['vMecanoBuilder']:GetService() or false
            if service then
                for k, v in pairs(Config.Zones) do
                    if (PlayerData.job and PlayerData.job.name == v.job) or (not Config.IsMecanoJobOnly and not lsMenuIsShowed) then
                        local distance = #(coords - v.Pos)
                        if distance <= v.distance then
                            if distance <= v.distanceInteraction then
                                isInLSMarker = true
                            end
                            -- bulle « E Custom » Parislife au-dessus du point
                            if not lsMenuIsShowed and distance <= 10.0 then
                                DrawPill(v.Pos + vector3(0.0, 0.0, 0.6), 'E', 'Custom')
                                DrawPill(v.Pos + vector3(0.0, 0.0, 0.35), 'G', 'Réparer')
                            end
                            Timer = 0
                            DrawMarker(v.MarkerType, v.Pos.x, v.Pos.y, v.Pos.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                                v.Size.x, v.Size.y, v.Size.z, 26, 7, 255, v.Color.w)
                        end
                    end
                end
            end


            if lsMenuIsShowed and not isInLSMarker and service then
                -- le joueur a quitté le point : on ferme l'interface et on remet le véhicule d'origine
                CloseCustomUI(true)
            end


            -- ParislifeRP : G sur un point custom = réparation du véhicule
            if IsControlJustReleased(0, 47) and not lsMenuIsShowed and isInLSMarker and service and not lscRepairing then
                local vehRep = GetVehiclePedIsIn(playerPed, false)
                CreateThread(function() RepairAtPoint(vehRep) end)
            end

            if IsControlJustReleased(0, 38) and not lsMenuIsShowed and isInLSMarker and service then
                Timer      = 0

                vehPedIsIn = GetVehiclePedIsIn(playerPed, false)
                vehModsOld = ESX.Game.GetVehicleProperties(vehPedIsIn)
                Wait(100)
                TriggerServerEvent('fpwn_customs:checkVehicle', vehModsOld['plate'])
                if (PlayerData.job) or not Config.IsMecanoJobOnly then
                    terminatePurchase()
                    getCarPrice()
                    vehicleClass     = GetVehicleClass(vehPedIsIn)
                    vehModsOld       = ESX.Game.GetVehicleProperties(vehPedIsIn)
                    interiorColorOld = GetVehicleInteriorColour(vehPedIsIn)

                    SetVehicleModKit(vehPedIsIn, 0)
                    TriggerServerEvent('fpwn_customs:saveVehicle', vehModsOld)

                    -- Reset
                    ResetBodyPartItems()
                    ResetWheelItems()
                    ResetExtraItems()
                    ResetPaintItems()
                    ResetNeonItems()
                    ResetUpgradeItems()

                    tempBodyParts  = DeepCopy(Config.bodyParts)
                    tempExtras     = DeepCopy(Config.extras)
                    tempColorParts = DeepCopy(Config.colorParts)
                    tempNeons      = DeepCopy(Config.neons)
                    tempUpgrades   = DeepCopy(Config.upgrades)

                    -- On gère le cas des motos (classe 8)
                    if vehicleClass == 8 and #tempBodyParts[12]['wheelType'] < 8 then
                        table.insert(tempBodyParts[12]['items'], ('Moto'))
                        table.insert(tempBodyParts[12]['wheelType'], 6)
                    elseif vehicleClass ~= 8 and #tempBodyParts[12]['wheelType'] == 8 then
                        table.remove(tempBodyParts[12]['items'])
                        table.remove(tempBodyParts[12]['wheelType'])
                    end

                    RefreshBodyPartIndex()
                    RefreshExtrasIndex()
                    RefreshPaintIndex()
                    RefreshNeonIndex()
                    RefreshUpgradeIndex()

                    BuildBodyPartsLabel()
                    BuildWheelsLabel()
                    BuildExtrasLabel()
                    BuildUpgradesLabel()

                    lsMenuIsShowed = true
                    CreateLSMenu()

                    myCar = vehModsOld
                    -- Bénéfice net selon le job (30% cergymeca, 20% autres)
                    if PlayerData.job and Config.shopProfitPerJob and Config.shopProfitPerJob[PlayerData.job.name] then
                        shopProfit = Config.shopProfitPerJob[PlayerData.job.name]
                    else
                        shopProfit = Config.shopProfit
                    end


                    -- nouvelle interface (design fb-custom) à la place du menu RageUI
                    OpenCustomUI()
                end
            end


        else
            vehPedIsIn = nil
            terminatePurchase()
        end



        Citizen.Wait(Timer)
    end
end)

function MarquerJoueur()
    local ped = GetPlayerPed(ESX.Game.GetClosestPlayer())
    local pos = GetEntityCoords(ped)
    local _, distance = ESX.Game.GetClosestPlayer()
    if distance <= 4.0 then
        DrawMarker(22, pos.x, pos.y, pos.z + 1.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            0.3, 0.3, 0.3, 255, 0, 0, 255, 0, 1, 2, 1, nil, nil, 0)
    end
end

--------------------------------------------------------------------------------
--                EVENTS
--------------------------------------------------------------------------------

RegisterNetEvent('fpwn_customs:pasdej')
AddEventHandler('fpwn_customs:pasdej', function()
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    ESX.Game.SetVehicleProperties(vehicle, myCar)
end)

-- Prevent Free Tunning Bug
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if lsMenuIsShowed then
            DisableControlAction(2, 288, true)
            DisableControlAction(2, 289, true)
            DisableControlAction(2, 170, true)
            DisableControlAction(2, 167, true)
            DisableControlAction(2, 168, true)
            DisableControlAction(2, 23, true)
            DisableControlAction(0, 75, true)  -- Disable exit vehicle
            DisableControlAction(27, 75, true) -- Disable exit vehicle
        else
            Citizen.Wait(500)
        end
    end
end)

RegisterNetEvent('fpwn_customs:cantBill')
AddEventHandler('fpwn_customs:cantBill', function(amount, targetId)
    terminatePurchase()
end)

RegisterNetEvent('fpwn_customs:canBill')
AddEventHandler('fpwn_customs:canBill', function(amount, targetId)
    terminatePurchase()
end)

RegisterNetEvent('fpwn_customs:resetVehicle')
AddEventHandler('fpwn_customs:resetVehicle', function(vehProps)
    ClearVehicleCustomPrimaryColour(vehPedIsIn)
    ClearVehicleCustomSecondaryColour(vehPedIsIn)
    SetVehicleInteriorColour(vehPedIsIn, interiorColorOld)
    ESX.Game.SetVehicleProperties(vehPedIsIn, vehProps)
    terminatePurchase()
end)

--------------------------------------------------------------------------------
--   NOUVELLE INTERFACE DE CUSTOMISATION (design fb-custom, couleurs Parislife)
--   Remplace le menu RageUI. Toute la logique mécano est gardée :
--   accès selon le métier, prix calculés avec le prix du véhicule,
--   bénéfice de l'entreprise, facture au client le plus proche.
--------------------------------------------------------------------------------

if not math.round then
    math.round = function(v) return math.floor((tonumber(v) or 0) + 0.5) end
end

local PLC = {
    open    = false,  -- interface affichée
    waiting = false,  -- facture envoyée, en attente du paiement
    snap    = nil,    -- état du véhicule à l'ouverture (pour tout remettre)
    cam     = nil, camAngle = 0.0, camDist = 5.5, camActive = false,
    horn    = false,
    onlyPerf = false,
}

local function Notify(msg)
    MecaNotify(msg, 'Mécano')
end

local function JobIn(list, name)
    if type(list) == 'table' then
        for _, v in ipairs(list) do if v == name then return true end end
        return false
    end
    return list == name
end

-- Le métier n'a accès qu'aux performances ? (même règle que l'ancien menu)
local function IsOnlyPerf()
    local job = PlayerData.job and PlayerData.job.name or ''
    if JobIn(Config.FullAccessJobs, job) then return false end
    return JobIn(Config.OnlyUpgradeJob, job)
end

local PERF_TYPES = { engine = true, freins = true, transmission = true, suspension = true, turbo = true }

-- ------------------------------------------------------------------ état du véhicule
local MOD_LIST = {
    { mod = 0,  label = 'Spoiler' },            { mod = 1,  label = 'Pare-choc avant' },
    { mod = 2,  label = 'Pare-choc arrière' },  { mod = 3,  label = 'Bas de caisse' },
    { mod = 4,  label = "Pot d'échappement" },  { mod = 7,  label = 'Capot' },
    { mod = 10, label = 'Toit' },               { mod = 14, label = 'Klaxon' },
}
local UPG_LIST = {
    { mod = 11, cfg = 1, label = 'Moteur' },     { mod = 13, cfg = 2, label = 'Transmission' },
    { mod = 12, cfg = 3, label = 'Freins' },     { mod = 15, cfg = 4, label = 'Suspension' },
}

local function ReadState(veh)
    local st = { mods = {}, neons = {} }
    for _, m in ipairs(MOD_LIST) do st.mods[m.mod] = GetVehicleMod(veh, m.mod) end
    for _, m in ipairs(UPG_LIST) do st.mods[m.mod] = GetVehicleMod(veh, m.mod) end
    st.turbo      = IsToggleModOn(veh, 18) and true or false
    st.xenon      = IsToggleModOn(veh, 22) and true or false
    st.wheelType  = GetVehicleWheelType(veh)
    st.wheel      = GetVehicleMod(veh, 23)
    st.wheelBack  = GetVehicleMod(veh, 24)
    st.tint       = GetVehicleWindowTint(veh)
    st.plate      = GetVehicleNumberPlateTextIndex(veh)
    st.c1, st.c2  = GetVehicleColours(veh)
    st.pearl, st.wheelColor = GetVehicleExtraColours(veh)
    st.hasCust1   = GetIsVehiclePrimaryColourCustom(veh)
    st.hasCust2   = GetIsVehicleSecondaryColourCustom(veh)
    st.cust1      = { GetVehicleCustomPrimaryColour(veh) }
    st.cust2      = { GetVehicleCustomSecondaryColour(veh) }
    for i = 0, 3 do st.neons[i] = IsVehicleNeonLightEnabled(veh, i) and true or false end
    st.neonColor  = { GetVehicleNeonLightsColour(veh) }
    local ok, r, g, b = GetVehicleXenonLightsCustomColor(veh)
    st.xenonCustom = ok and { r, g, b } or nil
    st.xenonColor  = GetVehicleXenonLightsColour(veh)
    return st
end

local function SameRGB(a, b)
    return a and b and a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
end

local function ApplyState(veh, st)
    if not st or not DoesEntityExist(veh) then return end
    SetVehicleModKit(veh, 0)
    SetVehicleWheelType(veh, st.wheelType)
    for mod, v in pairs(st.mods) do SetVehicleMod(veh, mod, v, false) end
    SetVehicleMod(veh, 23, st.wheel, false)
    SetVehicleMod(veh, 24, st.wheelBack, false)
    ToggleVehicleMod(veh, 18, st.turbo)
    ToggleVehicleMod(veh, 22, st.xenon)
    SetVehicleWindowTint(veh, st.tint)
    SetVehicleNumberPlateTextIndex(veh, st.plate)
    ClearVehicleCustomPrimaryColour(veh); ClearVehicleCustomSecondaryColour(veh)
    SetVehicleColours(veh, st.c1, st.c2)
    if st.hasCust1 then SetVehicleCustomPrimaryColour(veh, table.unpack(st.cust1)) end
    if st.hasCust2 then SetVehicleCustomSecondaryColour(veh, table.unpack(st.cust2)) end
    SetVehicleExtraColours(veh, st.pearl, st.wheelColor)
    for i = 0, 3 do SetVehicleNeonLightEnabled(veh, i, st.neons[i]) end
    SetVehicleNeonLightsColour(veh, table.unpack(st.neonColor))
    if st.xenonCustom then
        SetVehicleXenonLightsCustomColor(veh, table.unpack(st.xenonCustom))
    else
        ClearVehicleXenonLightsCustomColor(veh)
        SetVehicleXenonLightsColour(veh, st.xenonColor)
    end
    SetVehicleDoorsShut(veh, false)
end

-- ------------------------------------------------------------------ panier & prix
-- Même calcul que l'ancien menu : calcModPrice(pourcentage) selon le prix du véhicule
local function BuildCart(veh)
    local old, new = PLC.snap, ReadState(veh)
    local cart = {}
    local function add(key, label, parcel) cart[key] = { label = label, price = calcModPrice(parcel) } end
    local bodyPrice = 0.35

    for _, m in ipairs(MOD_LIST) do
        if new.mods[m.mod] ~= old.mods[m.mod] then add('mod' .. m.mod, m.label, bodyPrice) end
    end
    for _, m in ipairs(UPG_LIST) do
        local lvl = new.mods[m.mod]
        if lvl ~= old.mods[m.mod] and lvl > old.mods[m.mod] then
            local prices = Config.upgrades[m.cfg].items.price
            add('mod' .. m.mod, m.label .. ' niv. ' .. (lvl + 1), prices[lvl + 2] or prices[#prices])
        end
    end
    if new.turbo and not old.turbo then add('turbo', 'Turbo', Config.upgrades[5].items.price[2]) end
    if new.wheelType ~= old.wheelType or new.wheel ~= old.wheel then add('wheels', 'Jantes', bodyPrice) end
    if new.tint ~= old.tint then add('tint', 'Teinte des vitres', Config.windowTints.price) end
    if new.plate ~= old.plate then add('plate', 'Plaque', bodyPrice) end

    local cp = Config.colorParts
    if new.hasCust1 ~= old.hasCust1 or (new.hasCust1 and not SameRGB(new.cust1, old.cust1)) then
        add('color1', 'Couleur primaire', cp.customPrimaryColorPrice)
    end
    if new.hasCust2 ~= old.hasCust2 or (new.hasCust2 and not SameRGB(new.cust2, old.cust2)) then
        add('color2', 'Couleur secondaire', cp.customSecondaryColorPrice)
    end
    if new.pearl ~= old.pearl then add('pearl', 'Nacrage', cp.pearlescentColorPrice) end
    if new.wheelColor ~= old.wheelColor then add('wheelColor', 'Couleur des jantes', cp.wheelColorPrice) end

    if new.xenon and not old.xenon then add('xenon', 'Phares xénon', Config.xenon.price or bodyPrice) end
    if new.xenon and not SameRGB(new.xenonCustom, old.xenonCustom) then
        add('xenonColor', 'Couleur des phares', Config.xenon.price or bodyPrice)
    end

    local anyNeon = false
    for i = 0, 3 do
        if new.neons[i] then anyNeon = true end
        if new.neons[i] and not old.neons[i] then add('neon' .. i, 'Néon', Config.neons[1].price) end
    end
    if anyNeon and not SameRGB(new.neonColor, old.neonColor) then
        add('neonColor', 'Couleur des néons', Config.neons[5].price)
    end

    -- même structure que l'ancien panier (shopCart) pour garder calcCartValue / la facture
    for k in pairs(shopCart) do shopCart[k] = nil end
    for k, v in pairs(cart) do shopCart[k] = { label = v.label, modType = -1, index = 0, price = v.price } end
    calcCartValue()
    return totalCartValue
end

local function PushBalance()
    if not PLC.open or not vehPedIsIn then return end
    SendNUIMessage({ type = 'setBalance', value = BuildCart(vehPedIsIn) })
end

-- ------------------------------------------------------------------ caméra
local function CamUpdate()
    if not PLC.cam or not vehPedIsIn then return end
    local c = GetEntityCoords(vehPedIsIn)
    SetCamCoord(PLC.cam, c.x + PLC.camDist * math.cos(PLC.camAngle), c.y + PLC.camDist * math.sin(PLC.camAngle), c.z + 1.0)
    PointCamAtCoord(PLC.cam, c.x, c.y, c.z)
end

local function CamDestroy()
    if PLC.cam and DoesCamExist(PLC.cam) then
        RenderScriptCams(false, true, 400, true, false)
        DestroyCam(PLC.cam, false)
    end
    PLC.cam, PLC.camActive = nil, false
end

-- ------------------------------------------------------------------ ouverture / fermeture
function OpenCustomUI()
    if PLC.waiting then
        lsMenuIsShowed = true
        return Notify('~o~Une facture est déjà en attente de paiement.')
    end
    local veh = vehPedIsIn
    if not veh or not DoesEntityExist(veh) then lsMenuIsShowed = false return end

    PLC.snap     = ReadState(veh)
    PLC.onlyPerf = IsOnlyPerf()
    canClose     = false

    -- liste des jantes par catégorie (on remet le type d'origine juste après)
    local wheelCategories = { [0] = 'Sport', 'Muscle', 'Lowrider', 'SUV', 'Tout-terrain', 'Tuner', 'Moto',
        'Haut de gamme', "Benny's Originals", "Benny's Bespoke", 'Open Wheel', 'Street', 'Track' }
    local isBike, totalWheels = IsThisModelABike(GetEntityModel(veh)), {}
    for cat = 0, 12 do
        if not isBike or cat == 6 or cat == 0 then
            totalWheels[cat + 1] = { name = wheelCategories[cat] or ('Catégorie ' .. cat), wheels = {} }
            SetVehicleWheelType(veh, cat)
            for i = 0, GetNumVehicleMods(veh, 23) - 1 do
                local n = GetLabelText(GetModTextLabel(veh, 23, i))
                table.insert(totalWheels[cat + 1].wheels, { index = i, name = (n ~= 'NULL' and n) or ('Jante ' .. (i + 1)) })
            end
        end
    end
    SetVehicleWheelType(veh, PLC.snap.wheelType)
    SetVehicleMod(veh, 23, PLC.snap.wheel, false)

    local mods = {
        engineModCount       = GetNumVehicleMods(veh, 11),
        brakeModCount        = GetNumVehicleMods(veh, 12),
        transmissionModCount = GetNumVehicleMods(veh, 13),
        suspensionModCount   = GetNumVehicleMods(veh, 15),
        turbo                = PLC.snap.turbo,
        currentEngineMod       = GetVehicleMod(veh, 11),
        currentBrakeMod        = GetVehicleMod(veh, 12),
        currentTransmissionMod = GetVehicleMod(veh, 13),
        currentSuspensionMod   = GetVehicleMod(veh, 15),
        currentNeons = { back = PLC.snap.neons[0], front = PLC.snap.neons[3], left = PLC.snap.neons[2], right = PLC.snap.neons[1] },
        window = PLC.snap.tint, MaxWindow = GetNumVehicleWindowTints(),
        currentCategoryWheel = PLC.snap.wheelType,
        totalWheels = totalWheels,
        carrosserie = {
            MaxRoof = GetNumVehicleMods(veh, 10),        currentRoof = GetVehicleMod(veh, 10),
            MaxExaust = GetNumVehicleMods(veh, 4),       currentExaust = GetVehicleMod(veh, 4),
            MaxSpoiler = GetNumVehicleMods(veh, 0),      currentSpoiler = GetVehicleMod(veh, 0),
            MaxCapot = GetNumVehicleMods(veh, 7),        currentCapot = GetVehicleMod(veh, 7),
            MaxHorn = GetNumVehicleMods(veh, 14),        currentHorn = GetVehicleMod(veh, 14),
            MaxFrontBumper = GetNumVehicleMods(veh, 1),  currentFrontBumper = GetVehicleMod(veh, 1),
            MaxBackBumper = GetNumVehicleMods(veh, 2),   currentBackBumper = GetVehicleMod(veh, 2),
            MaxSideskirt = GetNumVehicleMods(veh, 3),    currentSideskirt = GetVehicleMod(veh, 3),
            currentPlate = PLC.snap.plate,               MaxPlate = GetNumberOfVehicleNumberPlates(),
        }
    }

    FreezeEntityPosition(veh, true)
    PLC.open = true
    lsMenuIsShowed = true
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'showMenu', mods = mods, price = { performances = 0, allPrice = 0 }, logoShow = true, onlyPerf = PLC.onlyPerf })
    SendNUIMessage({ type = 'setBalance', value = 0 })
end

-- restore = true : on remet le véhicule comme avant (annulation)
function CloseCustomUI(restore)
    if PLC.open then
        SendNUIMessage({ type = 'hideMenu' })
    end
    SetNuiFocus(false, false)
    CamDestroy()
    PLC.open, PLC.horn = false, false
    if restore then PLC.waiting = false end
    if vehPedIsIn and DoesEntityExist(vehPedIsIn) then
        if restore and PLC.snap then ApplyState(vehPedIsIn, PLC.snap) end
        if not PLC.waiting then FreezeEntityPosition(vehPedIsIn, false) end
        SetVehicleDoorsShut(vehPedIsIn, false)
    end
    if not PLC.waiting then
        lsMenuIsShowed = false
        terminatePurchase()
    end
end

-- ------------------------------------------------------------------ paiement
local function EndWaiting(paid)
    if not PLC.waiting then return end
    PLC.waiting = false
    local veh = vehPedIsIn
    if veh and DoesEntityExist(veh) then
        if not paid and PLC.snap then ApplyState(veh, PLC.snap) end
        FreezeEntityPosition(veh, false)
    end
    if paid then
        canClose = true
        finishPurchase()
        Notify('~g~Paiement reçu~s~, la customisation est validée.')
    else
        terminatePurchase()
        Notify('~r~Facture refusée ou expirée~s~, le véhicule a été remis comme avant.')
    end
    PLC.snap = nil
    lsMenuIsShowed = false
end

RegisterNetEvent('fpwn_customs:valider')
AddEventHandler('fpwn_customs:valider', function() EndWaiting(true) end)

RegisterNetEvent('fpwn_customs:refused')
AddEventHandler('fpwn_customs:refused', function() EndWaiting(false) end)

-- ------------------------------------------------------------------ callbacks de l'interface
RegisterNUICallback('log', function(_, cb) cb('ok') end)

RegisterNUICallback('setCustom', function(data, cb)
    cb('ok')
    local veh = vehPedIsIn
    if not PLC.open or not veh or not DoesEntityExist(veh) then return end
    if PLC.onlyPerf and not PERF_TYPES[data.type] and data.type ~= 'hornSound' and data.type ~= 'light' then return end
    SetVehicleModKit(veh, 0)
    local lvl = tonumber(data.level)
    local t = data.type
    if t == 'turbo' then ToggleVehicleMod(veh, 18, data.state and true or false)
    elseif t == 'suspension' then SetVehicleMod(veh, 15, lvl, false)
    elseif t == 'transmission' then SetVehicleMod(veh, 13, lvl, false)
    elseif t == 'freins' then SetVehicleMod(veh, 12, lvl, false)
    elseif t == 'engine' then SetVehicleMod(veh, 11, lvl, false)
    elseif t == 'window' then SetVehicleWindowTint(veh, math.floor((lvl or 0) + 1))
    elseif t == 'types' then SetVehicleWheelType(veh, lvl); SetVehicleMod(veh, 23, 0, false)
    elseif t == 'wheel' then
        if lvl == -1 then SetVehicleMod(veh, 23, -1, false) else SetVehicleMod(veh, 23, lvl, false) end
        if IsThisModelABike(GetEntityModel(veh)) then SetVehicleMod(veh, 24, lvl, false) end
    elseif t == 'roof' then SetVehicleMod(veh, 10, lvl, false)
    elseif t == 'pot' then SetVehicleMod(veh, 4, lvl, false)
    elseif t == 'spoiler' then SetVehicleMod(veh, 0, lvl, false)
    elseif t == 'capot' then SetVehicleMod(veh, 7, lvl, false)
    elseif t == 'horn' then SetVehicleMod(veh, 14, lvl, false)
    elseif t == 'frontBumper' then SetVehicleMod(veh, 1, lvl, false)
    elseif t == 'backBumper' then SetVehicleMod(veh, 2, lvl, false)
    elseif t == 'BasCaisse' then SetVehicleMod(veh, 3, lvl, false)
    elseif t == 'plaque' then SetVehicleNumberPlateTextIndex(veh, lvl)
    elseif t == 'hornSound' then PLC.horn = (data.action == 'start')
    elseif t == 'light' then
        local _, lightsOn = GetVehicleLightsState(veh)
        SetVehicleLights(veh, lightsOn == 1 and 1 or 2)
    end
    PushBalance()
end)

local function RGB(str)
    local r, g, b = string.match(tostring(str or ''), 'rgb%((%d+),%s*(%d+),%s*(%d+)%)')
    return tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
end

RegisterNUICallback('setColor', function(data, cb)
    cb('ok')
    local veh = vehPedIsIn
    if not PLC.open or PLC.onlyPerf or not veh or not DoesEntityExist(veh) then return end
    local t = data.type
    if t == 1 or t == 'principal' then SetVehicleCustomPrimaryColour(veh, RGB(data.color))
    elseif t == 2 or t == 'secondary' then SetVehicleCustomSecondaryColour(veh, RGB(data.color))
    elseif t == 'nacrage' then
        local _, wheelColor = GetVehicleExtraColours(veh)
        SetVehicleExtraColours(veh, data.color and GetPearlColorFromRGB(RGB(data.color)) or 0, wheelColor)
    elseif t == 'checkboxXenonLight' then ToggleVehicleMod(veh, 22, data.state and true or false)
    elseif t == 'XenonLightColor' then SetVehicleXenonLightsCustomColor(veh, RGB(data.color))
    elseif t == 'NeonsPos' then
        local map = { pos1 = 2, pos2 = 0, pos3 = 1, pos4 = 3 }
        if map[data.position] then SetVehicleNeonLightEnabled(veh, map[data.position], data.state and true or false) end
    elseif t == 'NeonsColor' then SetVehicleNeonLightsColour(veh, RGB(data.color))
    elseif t == 'WheelColor' then
        local pearl = GetVehicleExtraColours(veh)
        SetVehicleExtraColours(veh, pearl, GetPearlColorFromRGB(RGB(data.color)))
    end
    PushBalance()
end)

RegisterNUICallback('doors', function(data, cb)
    local veh = vehPedIsIn
    if veh and DoesEntityExist(veh) then
        for d = 0, 5 do
            if data.doorsOpened then SetVehicleDoorOpen(veh, d, false, false) else SetVehicleDoorShut(veh, d, false) end
        end
    end
    cb({ status = 'success' })
end)

RegisterNUICallback('hideMenu', function(_, cb)
    cb('ok')
    CloseCustomUI(true)
    Notify('Customisation annulée.')
end)

RegisterNUICallback('confirm', function(_, cb)
    cb('ok')
    local veh = vehPedIsIn
    if not veh or not DoesEntityExist(veh) then return CloseCustomUI(true) end
    local total = BuildCart(veh)
    if total <= 0 then
        CloseCustomUI(false)
        return Notify('Aucune modification à facturer.')
    end
    local player, distance = ESX.Game.GetClosestPlayer()
    if player == -1 or distance > 3.0 then
        Notify('~r~Aucun client à proximité~s~ (3 m max) : rien n\'a été facturé.')
        return CloseCustomUI(true)
    end
    PLC.waiting = true
    PLC.token = (PLC.token or 0) + 1
    local token = PLC.token
    CloseCustomUI(false)
    TriggerServerEvent('ryze:sendBilling', GetPlayerServerId(player), totalCartValue, shopProfit)
    Notify(('Facture de ~b~%s €~s~ envoyée, en attente du paiement...'):format(totalCartValue))
    -- si le client ne répond pas (la facture expire au bout de 15 s chez lui)
    SetTimeout(20000, function()
        if PLC.token == token then EndWaiting(false) end
    end)
end)

RegisterNUICallback('startCameraControl', function(data, cb)
    PLC.camActive = true
    if (not PLC.cam or not DoesCamExist(PLC.cam)) and vehPedIsIn then
        PLC.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        PLC.camAngle = math.rad(GetEntityHeading(vehPedIsIn) + 90.0)
        CamUpdate()
        SetCamActive(PLC.cam, true)
        RenderScriptCams(true, true, 400, true, false)
    end
    cb({})
end)

RegisterNUICallback('stopCameraControl', function(_, cb) PLC.camActive = false cb({}) end)

RegisterNUICallback('updateCameraPosition', function(data, cb)
    if PLC.camActive then
        PLC.camAngle = PLC.camAngle - ((tonumber(data.deltaX) or 0) * 0.01)
        CamUpdate()
    end
    cb({})
end)

RegisterNUICallback('updateCameraZoom', function(data, cb)
    PLC.camDist = math.min(9.0, math.max(3.0, PLC.camDist - (tonumber(data.delta) or 0) * 0.1))
    CamUpdate()
    cb({})
end)

-- klaxon pendant l'essai
CreateThread(function()
    while true do
        if PLC.horn and vehPedIsIn and DoesEntityExist(vehPedIsIn) then
            SoundVehicleHornThisFrame(vehPedIsIn)
            Wait(0)
        else
            Wait(250)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if PLC.open or PLC.waiting then
        SetNuiFocus(false, false)
        CamDestroy()
        if vehPedIsIn and DoesEntityExist(vehPedIsIn) then
            if PLC.snap and not canClose then ApplyState(vehPedIsIn, PLC.snap) end
            FreezeEntityPosition(vehPedIsIn, false)
        end
    end
end)

-- Couleur nacrée GTA la plus proche d'une couleur RVB (repris de fb-custom)
function GetPearlColorFromRGB(r, g, b)
    r, g, b = tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
    local pearl = {
        { 0, 0, 0, 0 }, { 1, 245, 245, 245 }, { 2, 99, 115, 128 }, { 3, 99, 98, 92 }, { 4, 181, 181, 181 },
        { 5, 132, 132, 132 }, { 6, 225, 225, 225 }, { 7, 132, 148, 165 }, { 8, 138, 101, 99 }, { 9, 189, 191, 153 },
        { 10, 190, 190, 190 }, { 27, 255, 0, 0 }, { 28, 191, 0, 0 }, { 29, 190, 33, 33 }, { 30, 222, 15, 45 },
        { 31, 173, 17, 17 }, { 64, 0, 0, 255 }, { 65, 0, 57, 160 }, { 66, 0, 106, 196 }, { 67, 0, 152, 234 },
        { 68, 44, 94, 145 }, { 55, 0, 255, 0 }, { 56, 98, 166, 10 }, { 57, 45, 66, 32 }, { 42, 255, 255, 0 },
        { 43, 255, 201, 31 }, { 44, 219, 135, 45 }, { 46, 255, 191, 0 }, { 88, 255, 255, 255 }, { 89, 252, 239, 199 },
        { 120, 140, 0, 255 }, { 135, 255, 128, 0 }, { 136, 255, 192, 203 },
    }
    local best, bestD = 0, math.huge
    for _, c in ipairs(pearl) do
        local d = (r - c[2]) ^ 2 + (g - c[3]) ^ 2 + (b - c[4]) ^ 2
        if d < bestD then best, bestD = c[1], d end
    end
    return best
end
