local loaded = false
local showhud = true
local isUiOpen = true
local isPauseMenu = false

local food, water = nil, nil -- nil tant que esx_status n'a pas chargé
local hudTestUntil = 0
local job, jobgrade = "", ""

ESX = exports["es_extended"]:getSharedObject()

Config = {
    font = {
        name = 'Montserrat',
        url = 'https://fonts.googleapis.com/css?family=Montserrat:300,400,700,900&display=swap'
    },
    vehicle = {
        speedUnit = 'KMH',
        maxSpeed = 240,
        keys = {
            cruiser = 'CAPITAL',
            signalLeft = 'LEFT',
            signalRight = 'RIGHT',
            signalBoth = 'DOWN',
        }
    },
    ui = {
        showLocation = false, -- nom des rues en bas à droite (true pour le réafficher)
        showMinimap = true,
        hideNativeHealth = true, -- masque la barre de vie/armure native de GTA sous la minimap
    }
}

local hudComponents = { 1, 2, 3, 4, 6, 7, 8, 9, 13, 17, 20 }
local vehiclesCars = {
    [0] = true,
    [1] = true,
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = true,
    [7] = true,
    [8] = true,
    [9] = true,
    [10] = true,
    [11] = true,
    [12] = true,
    [17] = true,
    [18] = true,
    [19] = true,
    [20] = true
}

local zones = {
    ['AIRP'] = "Aéroport de Paris",
    ['ALAMO'] = "Lac de l'Essonne",
    ['ALTA'] = "Saint-Germain-de-Près - 6e",
    ['ARMYB'] = "Base aérienne 217",
    ['BANHAMC'] = "Hauts-de-Seine - 92",
    ['BANNING'] = "Plaisance - 14e",
    ['BEACH'] = "Quartier Auteuil - 16e",
    ['BHAMCA'] = "Hauts-de-Seine - 92",
    ['BRADP'] = "Seine-et-Marne - 77",
    ['BRADT'] = "Seine-et-Marne - 77",
    ['BURTON'] = "Invalides - 7e",
    ['CALAFB'] = "Val d'Oise - 95",
    ['CANNY'] = "L'Oise",
    ['CCREAK'] = "L'Oise",
    ['CHAMH'] = "Plaisance - 14e",
    ['CHIL'] = "Seine-Saint-Denis - 93",
    ['CHU'] = "Yvelines - 78",
    ['CMSW'] = "Montgeroult - 95422",
    ['CYPRE'] = "Quartier de la Gare - 13e",
    ['DAVIS'] = "Plaisance - 14e",
    ['DELBE'] = "Quartier Auteuil - 16e",
    ['DELPE'] = "Javel - 15e",
    ['DELSOL'] = "Montparnasse - 14e",
    ['DESRT'] = "Essonne - 91",
    ['DOWNT'] = "Montparnasse - 14e",
    ['DTVINE'] = "Invalides - 7e",
    ['EAST_V'] = "L'Arsenal - 4e",
    ['EBURO'] = "Val-de-Marne - 94",
    ['ELGORL'] = "Hauts-de-Seine",
    ['ELYSIAN'] = "Paris-Sud",
    ['GALFISH'] = "Corbeil-Essonnes - 91174",
    ['GOLF'] = "Champs de Mars - 7e",
    ['GRAPES'] = "Corbeil-Essonnes - 91174",
    ['GREATC'] = "Yvelines - 78",
    ['HARMO'] = "Seine-Saint-Denis - 93",
    ['HAWICK'] = "Invalides - 7e",
    ['HORS'] = "Stade Déjerine",
    ['HUMLAB'] = "Seine-et-Marne - 77",
    ['JAIL'] = "Maison d'arrêt de Villepinte",
    ['KOREAT'] = "Necker - 15e",
    ['LACT'] = "Lac de Vaires-sur-Marne",
    ['LAGO'] = "L'Essonne",
    ['LDAM'] = "Lac de Vaires-sur-Marne",
    ['LEGSQU'] = "Place de l'Odéon - 6e",
    ['LMESA'] = "Salpétrière - 13e",
    ['LOSPUER'] = "Montparnasse - 14e",
    ['MIRR'] = "L'Arsenal - 4e",
    ['MORN'] = "Grenelle - 15e",
    ['MOVIE'] = "Grenelle - 15e",
    ['MTCHIL'] = "Parc Naturel Régional du Vexin",
    ['MTGORDO'] = "Parc Naturel Régional du Gatinais",
    ['MTJOSE'] = "L'Essonne",
    ['MURRI'] = "Massena - 13e",
    ['NCHU'] = "Autoroute A1",
    ['NOOSE'] = "GN - Melun",
    ['OCEANA'] = "Essonne - 91",
    ['PALCOV'] = "Val d'Oise - 95",
    ['PALETO'] = "Cergy - 95127",
    ['PALFOR'] = "Cergy - 95127",
    ['PALHIGH'] = "Val-de-Marne - 94",
    ['PALMPOW'] = "Centrale EDF - 77",
    ['PBLUFF'] = "Hauts-de-Seine - 92",
    ['PBOX'] = "Montparnasse - 14e",
    ['PROCOB'] = "Val d'Oise - 95",
    ['RANCHO'] = "Maison Blanche - 13e",
    ['RGLEN'] = "Yvelines - 78",
    ['RICHM'] = "Hauts-de-Seine - 92",
    ['ROCKF'] = "Grenelle - 15e",
    ['RTRAK'] = "Chantier - 93",
    ['SANAND'] = "Grand P.",
    ['SANCHIA'] = "Seine-et-Marne - 77",
    ['SANDY'] = "Evry - 91228",
    ['SKID'] = "Montparnasse - 14e",
    ['SLAB'] = "Aire de camping-car - 91",
    ['STAD'] = "Accor Hotels Arena",
    ['STRAW'] = "Petit-Montrouge - 14e",
    ['TATAMO'] = "Seine-et-Marne - 77",
    ['TERMINA'] = "Paris-Sud",
    ['TEXTI'] = "Hopital - 13e",
    ['TONGVAH'] = "Yvelines - 78",
    ['TONGVAV'] = "Yvelines - 78",
    ['VCANA'] = "Saint-Lambert - 15e",
    ['VESP'] = "Saint-Lambert - 15e",
    ['VINE'] = "Invalides - 7e",
    ['WINDF'] = "Parc à éoliennes EDF - 77",
    ['WVINE'] = "Gros-Caillou - 7e",
    ['ZANCUDO'] = "L'Essonne",
    ['ZP_ORT'] = "Paris-Sud",
    ['ZQ_UAR'] = "Seine-et-Marne - 77"
}

local rues = {
    [-1694381789] = "A1",
    [-1398838962] = "A1",
    [-409785781] = "A15",
    [647252758] = "A15",
    [-852132338] = "A15",
    [-169974511] = "A3",
    [302348953] = "Boulevard Périphérique",
    [745714793] = "Boulevard Périphérique",
    [-932639616] = "Boulevard Périphérique",
    [422479126] = "Boulevard Périphérique",
    [1308375563] = "Boulevard Périphérique",
    [776581733] = "Boulevard Périphérique",
    [-457429001] = "Jetée",
    [702752937] = "Boulevard Périphérique",
    [1151973635] = "Boulevard Périphérique",
    [-994079839] = "D9",
    [1245123266] = "Paris La Défense Arena",
    [-1755702444] = "D9",
    [-741499794] = "D9",
    [-1728734423] = "D317",
    [173801282] = "D317",
    [-1791978259] = "D317",
    [4155137] = "D317",
    [648011493] = "Chemin",
    [-1217521905] = "D922",
    [358596139] = "D165E",
    [1401592080] = "D165E",
    [609524159] = "D165E",
    [-1830698864] = "D165E",
    [-182884461] = "D165E",
    [1224796925] = "D26",
    [-168827017] = "D47",
    [-2047518581] = "D47",
    [-1804608311] = "D47",
    [-1560884687] = "D47",
    [1670951541] = "D10",
    [251791713] = "D10",
    [1589412475] = "D10",
    [-2144193191] = "D109",
    [367290109] = "D311",
    [-1502208605] = "D346",
    [-642307807] = "D346",
    [-2066672211] = "D970",
    [-303336476] = "D970",
    [-1151818635] = "D970",
    [-1270051212] = "D5",
    [127506487] = "N104",
    [-583776065] = "N104",
    [-945210448] = "N104",
    [515762876] = "N14",
    [-163478756] = "Base Aérienne 217",
    [1502743981] = "Rue Saint-Charles",
    [-720113662] = "Rue de la Gaité",
    [-206389612] = "Boulevard Henri IV",
    [127435642] = "Boulevard Saint-Germain",
    [-430448832] = "Avenue de Tourville",
    [-111553938] = "Boulevard des Invalides",
    [-1740997275] = "Boulevard de Grenelle",
    [1711303319] = "Rue de l'Alboni",
    [1871869508] = "Rue Raynouard",
    [-305940236] = "Rue de Passy",
    [-820353525] = "Rue Mirabeaux",
    [99613082] = "Rue Berton",
    [-2068448071] = "Boulevard Arago",
    [30934387] = "Rue de la Croix-Nivert",
    [2122598109] = "Rue des Mirabeaux",
    [161498934] = "Rue des Mirabeaux",
    [1137588479] = "Rue Mirabeaux",
    [1376516937] = "Boulevard Victor",
    [-1932531079] = "Rue des Mirabeaux",
    [2139409448] = "Rue des Mirabeaux",
    [2130549502] = "Rue des Mirabeaux",
    [-1912735485] = "Rue de Javel",
    [224335078] = "Rue Saint-Saëns",
    [-1132306461] = "Rue de l'Eglise",
    [1397588007] = "Rue des Frères Morane",
    [1094585465] = "Rue des Frères Morane",
    [1189907702] = "Rue de Vaugirard",
    [1714798914] = "Boulevard des Maréchaux",
    [-1758117764] = "Rue Chardon Lagache",
    [858401381] = "Rue Chardon Lagache",
    [-718672493] = "Boulevard des Maréchaux",
    [607427175] = "Rue de la Croix-Nivert",
    [119898327] = "Avenue Emile Zola",
    [-1860704595] = "Avenue Emile Zola",
    [-221825258] = "Boulevard de Port-Royal",
    [1264277927] = "Boulevard Morland",
    [1087402780] = "Boulevard Saint-Jacques",
    [-267870621] = "Avenue de Lowendal",
    [-1517798434] = "Avenue de Lowendal",
    [146394227] = "Avenue de la Motte-Picquet",
    [-325498996] = "Boulevard des Invalides",
    [1670383606] = "Boulevard Henri IV",
    [1759459593] = "Avenue du Général Leclerc",
    [1332344845] = "Rue de la Glacière",
    [1129103708] = "Rue de la Glacière",
    [-1649175264] = "Rue de la Glacière",
    [1547599225] = "Rue de la Santé",
    [878869087] = "Rue de la Santé",
    [-1922048877] = "Rue de la Glacière",
    [-18692072070] = "Boulevard Saint-Jacques",
    [-858728061] = "Boulevard de l'Hôpital",
    [1616724332] = "Avenue de Saxe",
    [629262578] = "Rue de Lourmel",
    [1834938348] = "Boulevard de Grenelle",
    [537927529] = "Boulevard Garibaldi",
    [1078365443] = "Rue Dupleix",
    [-865957884] = "Centre Commercial PASSAGES - Boulogne",
    [-1112034057] = "Rue de Grenelle",
    [1071112323] = "Rue Saint-Dominique",
    [676125051] = "Rue Emerlau",
    [1679357694] = "Avenue George V",
    [-987282051] = "Avenue des Champs-Elysées",
    [-1650229529] = "Avenue de Grenelle",
    [2104870696] = "Avenue Bosquet",
    [362483193] = "Rue des Entrepreneurs",
    [-1853893973] = "Avenue Rapp",
    [158578870] = "Avenue Rapp",
    [-1282586415] = "Avenue Rapp",
    [-563748952] = "Avenue George V",
    [-627192581] = "Boulevard de la Tour-Maubourg",
    [-573842316] = "Rue de Pondichéry",
    [1945677281] = "Rue de Pondichéry",
    [1091193293] = "Rue de Fondary",
    [-619934426] = "Rue Viala",
    [-418956154] = "Rue du Ranelagh",
    [-1054680993] = "Rue Desaix",
    [409613010] = "Avenue des Nations Unies",
    [791067607] = "Rue de Lourmel",
    [-1868868207] = "Rue Desaix",
    [270274760] = "Avenue de Choisy",
    [572099687] = "Rue de Lyon",
    [530762033] = "Avenue Daumesnil",
    [2142106034] = "Avenue René Coty",
    [-828555118] = "Avenue Daumesnil",
    [1031438454] = "Avenue Daulesnil",
    [-1003373330] = "Avenue Ledru Rollin",
    [11678836] = "Boulevard de la Bastille",
    [1825093742] = "Boulevard de la Bastille",
    [128684945] = "Rue de Bercy",
    [214477542] = "Rue de Bercy",
    [2106785626] = "Rue de Bercy",
    [-675026785] = "Rue de Bercy",
    [320731036] = "Avenue Massena",
    [1169279549] = "Rue Raymond Losserand",
    [-519290434] = "Rue Hallé",
    [1680892246] = "Avenue Villemain",
    [-380998180] = "Rue Pierre Larousse",
    [13393056] = "Rue Pierre Larousse",
    [1458733832] = "Rue d'Alésia",
    [1596400942] = "Rue de Tolbiac",
    [-1096634323] = "Rue Châtillon",
    [-701377429] = "Rue Bobillot",
    [1713022841] = "Rue Boutin",
    [-1199592864] = "Avenue d'Ivry",
    [-1742121949] = "Rue Nationale",
    [514233399] = "Boulevard Morland",
    [1989782134] = "Rue de la Pointe d'Ivry",
    [-1988380363] = "Rue de la Pointe d'Ivry",
    [-2134115377] = "Avenue du Maine",
    [1543716113] = "Avenue du Maine",
    [-1766672289] = "Rue des Plantes",
    [1284661444] = "Avenue Ernest Renan",
    [1317352724] = "Rue Didot",
    [-1472109986] = "Avenue O",
    [-172004387] = "Tarmac",
    [1999049754] = "Voie d'accès Paris-Sud",
    [-1126737110] = "Avenue d'Italie",
    [1970420268] = "Hangars",
    [-1932337127] = "Accès Hangar 1",
    [702395188] = "Voie d'accès Paris-Sud",
    [2087879361] = "Voie principale",
    [981619837] = "Voie Secondaire",
    [825407909] = "Rue Léon Blum",
    [954221212] = "Rue Edouard Branly",
    [-1885531417] = "Rue Henri Poquet",
    [-2047509766] = "Avenue du Tremblay",
    [1305375448] = "Avenue du Parc Alata",
    [853093701] = "Quai de l'Apport Paris",
    [-744494798] = "Quai de l'Apport Paris",
    [1676954661] = "Quai de l'Apport Paris",
    [1497974009] = "D91",
    [-566765044] = "D91",
    [2126748386] = "Avenue de Mousseau",
    [-1872020078] = "D93",
    [1548238365] = "D93",
    [916897355] = "Chemin de Halage",
    [567258876] = "Boulevard du Maréchal Leclerc",
    [-364774424] = "Rue de l'Apport Paris",
    [-1701478065] = "Avenue de la Poste",
    [-1887703992] = "Rue de la Gare",
    [-119993883] = "D203",
    [639402203] = "Avenue de la Poste",
    [-317475652] = "D203",
    [-1979668734] = "D203",
    [1520509920] = "D909",
    [1582247655] = "Rue du Commerce",
    [1266362164] = "Rue André-Citroën",
    [-641602866] = "Rue Viala",
    [-1219752634] = "Rue Viala",
    [-862415902] = "Rue André-Citroën",
    [-839610466] = "Rue Saint-Dominique",
    [-1697890968] = "Rue Viala",
    [-1577573726] = "Chemin de Saint-Denis",
    [1706885027] = "Rue Juge",
    [-1722011478] = "Rue Tiphanie",
    [-74401978] = "Rue Tiphanie",
    [-231756] = "Rue Frémicourt",
    [-1262794829] = "Rue de l'Avre",
    [-135656969] = "Rue Letellier",
    [2077573985] = "Rue Fondary",
    [-710539272] = "Rue Letellier",
    [421113525] = "Rue Gutenberg",
    [1884297396] = "Rue du Dr. Finlay",
    [-1264085241] = "Rue du Dr. Finlay",
    [-522934837] = "Rue Gutenberg",
    [-893453912] = "Rue Gutenberg",
    [-685741883] = "Rue Gutenberg",
    [-865168890] = "Rue Gutenberg",
    [1580292663] = "Rue Gutenberg",
}

Citizen.CreateThread(function()
    while ESX == nil do
        Citizen.Wait(10)
        ESX = exports["es_extended"]:getSharedObject()
    end
    ESX.PlayerData = ESX.GetPlayerData()
    if ESX.PlayerData.job then
        job, jobgrade = ESX.PlayerData.job.label, ESX.PlayerData.job.grade_label
    end
    loaded = true
end)

-- ParislifeRP : masque / affiche TOUT le HUD (barres, argent, métier, heure, compteur...)
local cinemaHidden = false -- masqué temporairement par le mode cinématique (menu F5)
local invHidden = false -- masqué pendant que l'inventaire (ox_inventory) est ouvert
local gameHidden = false -- masqué pendant un mini-jeu (piratage d'ATM…) : PRLF_discordRPC

local function ApplyHud()
    local visible = showhud and not cinemaHidden and not invHidden and not gameHidden
    SendNUIMessage({ type = "ui", status = visible })
    SendNUIMessage({ action = 'hudVisible', value = visible })
end

local function ToggleHud()
    showhud = not showhud
    PlaySoundFrontend(-1, "SELECT", "HUD_MINI_GAME_SOUNDSET", 0)
    ApplyHud()
end

-- Mode cinématique (PRLF_F5) : cache le HUD sans changer le choix du joueur
AddEventHandler('prlf_hud:cinema', function(active)
    cinemaHidden = active == true
    ApplyHud()
end)

-- ParislifeRP : HUD masqué pendant un mini-jeu (envoyé par PRLF_discordRPC)
AddEventHandler('prlf:hudVisibility', function(visible)
    gameHidden = visible == false
    ApplyHud()
end)

-- ParislifeRP : HUD masqué quand l'inventaire est ouvert
CreateThread(function()
    while true do
        Wait(100)
        local open = LocalPlayer.state.invOpen == true
        if open ~= invHidden then
            invHidden = open
            ApplyHud()
        end
    end
end)

RegisterCommand("togglehud", ToggleHud, false)
RegisterCommand("toggleui", ToggleHud, false) -- utilisée par le menu F5 (Divers > Désactiver votre HUD)
exports('IsHudVisible', function() return showhud end)
RegisterKeyMapping("togglehud", "Afficher/Masquer HUD", "keyboard", "F10")

AddEventHandler("esx:setJob", function(jobData)
    job, jobgrade = jobData.label, jobData.grade_label
end)

AddEventHandler("esx:pauseMenuActive", function(isPaused)
    -- ne réaffiche pas le HUD si le joueur l'a masqué
    SendNUIMessage({ type = "ui", status = (not isPaused) and showhud and not cinemaHidden and not invHidden and not gameHidden })
end)

Citizen.CreateThread(function()
    while not loaded do Citizen.Wait(500) end
    local tick = 5 -- récupère faim/soif dès le premier passage
    while true do
        Citizen.Wait(2000)
        local playerId = PlayerId()
        local ped = PlayerPedId()

        SetPlayerHealthRechargeMultiplier(playerId, 0)

        local pedhealth = GetEntityHealth(ped)
        local maxhealth = GetEntityMaxHealth(ped) - 100
        local health = 0
        if pedhealth > 100 and maxhealth > 0 then
            health = math.floor((pedhealth - 100) / maxhealth * 100 + 0.5)
        end
        local armor = GetPedArmour(ped)
        local oxygen = math.ceil(GetPlayerUnderwaterTimeRemaining(playerId) * 10)

        tick = tick + 1
        if tick >= 5 then
            tick = 0
            TriggerEvent('esx_status:getStatus', 'hunger', function(hunger)
                TriggerEvent('esx_status:getStatus', 'thirst', function(thirst)
                    food, water = hunger.getPercent(), thirst.getPercent()
                end)
            end)
        end

        if GetGameTimer() < hudTestUntil then goto skipUpdate end
        SendNUIMessage({
            type = "update",
            id = GetPlayerServerId(playerId),
            health = health,
            armor = armor,
            food = food,
            water = water,
            oxygen = oxygen,
            job = job,
            jobgrade = jobgrade,
            playerCount = #GetActivePlayers(),
        })
        ::skipUpdate::
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        if IsPauseMenuActive() then
            if not isPauseMenu then
                isPauseMenu = true
                SendNUIMessage({ action = 'toggleUi', value = false })
            end
        else
            if isPauseMenu then
                isPauseMenu = false
                SendNUIMessage({ action = 'toggleUi', value = showhud and not cinemaHidden and not invHidden and not gameHidden })
            end
            if showhud then
                for i = 1, #hudComponents do
                    HideHudComponentThisFrame(hudComponents[i])
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while Config.ui.showLocation do
        Citizen.Wait(1000)
        local position = GetEntityCoords(PlayerPedId())
        local streetHash = GetStreetNameAtCoord(position.x, position.y, position.z)
        local streetName = rues[streetHash]
        if streetName ~= nil then
            local zoneName = zones[GetNameOfZone(position.x, position.y, position.z)]
            local locationMessage = zoneName and (streetName .. ', ' .. zoneName) or streetName
            SendNUIMessage({ action = 'setText', id = 'location', value = "Vous êtes: " .. locationMessage })
        end
    end
end)

local function applyTurnSignals(vehicle, status)
    if not DoesEntityExist(vehicle) then return end
    local left = status == 'left' or status == 'both'
    local right = status == 'right' or status == 'both'
    SetVehicleIndicatorLights(vehicle, 1, left)
    SetVehicleIndicatorLights(vehicle, 0, right)

    local trailer = GetVehicleTrailerVehicle(vehicle)
    if trailer and trailer ~= 0 then
        SetVehicleIndicatorLights(trailer, 1, left)
        SetVehicleIndicatorLights(trailer, 0, right)
    end
end

AddStateBagChangeHandler('turnSignal', '', function(bagName, _, value)
    local vehicle = GetEntityFromStateBagName(bagName)
    if vehicle == 0 then return end
    applyTurnSignals(vehicle, value or 'off')
end)

local function setTurnSignal(status)
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if vehicle == 0 then return end
    Entity(vehicle).state:set('turnSignal', status, true)
end

local function isPlayerInEligibleVehicle()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    return IsPedInAnyVehicle(ped, false) and vehiclesCars[GetVehicleClass(vehicle)] == true
end

local function toggleSignal(direction)
    if not isPlayerInEligibleVehicle() then return end
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    local current = Entity(vehicle).state.turnSignal or 'off'
    setTurnSignal(current == 'off' and direction or 'off')
end

RegisterCommand('signal_left', function() toggleSignal('left') end)
RegisterKeyMapping('signal_left', 'Activer/Désactiver le clignotant gauche', 'keyboard', Config.vehicle.keys.signalLeft)

RegisterCommand('signal_right', function() toggleSignal('right') end)
RegisterKeyMapping('signal_right', 'Activer/Désactiver le clignotant droit', 'keyboard', Config.vehicle.keys.signalRight)

RegisterCommand('signal_both', function() toggleSignal('both') end)
RegisterKeyMapping('signal_both', 'Activer/Désactiver les feux de détresse', 'keyboard', Config.vehicle.keys.signalBoth)

local vehicleCruiser = false

Citizen.CreateThread(function()
    while true do
        local player = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(player, false)

        if vehicle ~= 0 and IsPedInAnyVehicle(player, false) and GetIsVehicleEngineRunning(vehicle) then
            Citizen.Wait(100)

            local speedSource = GetEntitySpeed(vehicle)
            local speedUnit = Config.vehicle.speedUnit
            local speed = math.ceil(speedSource * (speedUnit == 'MPH' and 2.237 or 3.6))
            local maxSpeed = Config.vehicle.maxSpeed
            local cappedSpeed = math.min(speed, maxSpeed)
            local nailSpeed = math.ceil(280 - math.ceil((cappedSpeed * 205) / maxSpeed))

            local fuel = GetVehicleFuelLevel(vehicle)
            local gear = GetVehicleCurrentGear(vehicle)
            if speed == 0 and (gear == 0 or gear == 1) then
                gear = 'N'
            elseif speed > 0 and gear == 0 then
                gear = 'R'
            end

            local _, lights, highlights = GetVehicleLightsState(vehicle)
            local lightsState
            if lights == 1 and highlights == 0 then
                lightsState = 'normal'
            elseif (lights == 1 and highlights == 1) or (lights == 0 and highlights == 1) then
                lightsState = 'high'
            else
                lightsState = 'off'
            end

            SendNUIMessage({
                action = 'updateVehicle',
                status = true,
                speed = speed,
                nail = nailSpeed,
                fuelPct = math.floor(math.max(0, math.min(100, fuel)) + 0.5),
                gear = gear,
                fuel = fuel,
                lights = lightsState,
                signals = Entity(vehicle).state.turnSignal or 'off',
                cruiser = vehicleCruiser,
                type = GetVehicleClass(vehicle),
                siren = IsVehicleSirenOn(vehicle) == 1,
                config = {
                    speedUnit = speedUnit,
                    maxSpeed = maxSpeed
                }
            })

            if not Config.ui.showMinimap then DisplayRadar(true) end
        else
            vehicleCruiser = false
            SendNUIMessage({
                action = 'updateVehicle',
                status = false,
                nail = 0,
                cruiser = false,
                signals = 'off',
                type = 0,
            })
            if not Config.ui.showMinimap then DisplayRadar(false) end
            Citizen.Wait(1000)
        end
    end
end)

local function startUp()
    SendNUIMessage({ action = 'ui', config = Config.ui })
    SendNUIMessage({ action = 'setFont', url = Config.font.url, name = Config.font.name })
    DisplayRadar(true)
end

RegisterCommand("startUp", startUp)

AddEventHandler('esx:onPlayerSpawn', function()
    startUp()
    for i = 1, #hudComponents do
        HideHudComponentThisFrame(hudComponents[i])
    end
end)

-- ParislifeRP : nom et âge du personnage (panneau statuts)
local lastIdentity = nil

local function GetAge(dob)
    dob = tostring(dob or "")
    local d, m, y = dob:match("^(%d+)/(%d+)/(%d%d%d%d)$")
    if not d then y, m, d = dob:match("^(%d%d%d%d)%-(%d+)%-(%d+)") end
    if not y then return nil end
    d, m, y = tonumber(d), tonumber(m), tonumber(y)
    local cy, cm, cd = GetLocalTime() -- année, mois, jour
    local age = cy - y
    if cm < m or (cm == m and cd < d) then age = age - 1 end
    if age < 0 or age > 150 then return nil end
    return age
end

-- ParislifeRP : identité reçue à la fin de la création du personnage (PRLF_creator).
-- Utilisée tout de suite, même si les données ESX du joueur ne sont pas encore à jour.
local createdIdentity = nil

function SendIdentity(PlayerData)
    PlayerData = PlayerData or {}
    local ci = createdIdentity or {}
    local first = PlayerData.firstName or PlayerData.firstname or ci.firstname
    local last = PlayerData.lastName or PlayerData.lastname or ci.lastname
    if (first == nil or first == '') and ci.firstname then first, last = ci.firstname, ci.lastname end
    local name = (first and last) and (first .. " " .. last) or (GetPlayerName(PlayerId()) or "")
    local age = GetAge(PlayerData.dateofbirth or PlayerData.dateOfBirth or ci.dateofbirth)
    local ageText = age and (("%d an%s"):format(age, age > 1 and "s" or "")) or ""
    local key = name .. "|" .. ageText
    if key == lastIdentity then return end
    lastIdentity = key
    SendNUIMessage({ action = "plIdentity", name = name, age = ageText })
end

-- ParislifeRP : fin de la création du personnage -> nom + âge affichés tout de suite
local function OnIdentity(identity)
    if type(identity) ~= 'table' then return end
    createdIdentity = {
        firstname = identity.firstname or identity.firstName,
        lastname = identity.lastname or identity.lastName,
        dateofbirth = identity.dateofbirth or identity.dateOfBirth,
    }
    lastIdentity = nil
    SendIdentity(ESX and ESX.GetPlayerData and ESX.GetPlayerData() or {})
end
AddEventHandler('esx_identity:setPlayerData', OnIdentity)
AddEventHandler('prlf:characterCreated', OnIdentity)

-- ParislifeRP : argent mis à jour dès qu'il change (plus besoin d'attendre la boucle)
RegisterNetEvent('esx:setAccountMoney', function(account)
    if type(account) ~= 'table' then return end
    if account.name == 'bank' then
        SendNUIMessage({ action = 'setMoney', id = 'bank', value = account.money })
    elseif account.name == 'money' then
        SendNUIMessage({ action = 'setMoney', id = 'wallet', value = account.money })
    end
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    lastIdentity = nil
    if type(xPlayer) == 'table' then SendIdentity(xPlayer) end
end)

-- liquide lu dans l'inventaire ox si les comptes ESX ne sont pas encore chargés
local function CashFromInventory()
    if GetResourceState('ox_inventory') ~= 'started' then return nil end
    local ok, count = pcall(function() return exports.ox_inventory:Search('count', 'money') end)
    return ok and tonumber(count) or nil
end

Citizen.CreateThread(function()
    local lastPlayerDataUpdate = 0
    local lastUIDisplayUpdate = 0

    while true do
        Citizen.Wait(500)
        local currentTime = GetGameTimer()

        if currentTime - lastPlayerDataUpdate > 1000 then
            lastPlayerDataUpdate = currentTime
            local PlayerData = ESX.GetPlayerData() or {}

            -- ParislifeRP : nom + âge envoyés même si le métier / les comptes ne sont pas encore chargés
            SendIdentity(PlayerData)
            if not PlayerData.accounts then
                local cash = CashFromInventory()
                if cash then SendNUIMessage({ action = 'setMoney', id = 'wallet', value = cash }) end
            end

            if PlayerData.job and PlayerData.accounts then
                SendNUIMessage({
                    action = 'setText',
                    id = 'job',
                    value = PlayerData.job.label ..
                        ' : ' .. PlayerData.job.grade_label
                })
                if PlayerData.job2 then
                    SendNUIMessage({
                        action = 'setText',
                        id = 'gang',
                        value = PlayerData.job2.label ..
                            ' : ' .. PlayerData.job2.grade_label
                    })
                else
                    SendNUIMessage({ action = 'setText', id = 'gang', value = 'Aucun' })
                end


                for _, v in ipairs(PlayerData.accounts) do
                    if v.name == "bank" then
                        SendNUIMessage({ action = 'setMoney', id = 'bank', value = v.money })
                    elseif v.name == "money" then
                        SendNUIMessage({ action = 'setMoney', id = 'wallet', value = v.money })
                    end
                end
            end
        end

        if currentTime - lastUIDisplayUpdate > 2000 then
            lastUIDisplayUpdate = currentTime
            local shouldHide = IsPlayerDead(PlayerId()) or IsPauseMenuActive()
            if shouldHide and isUiOpen then
                SendNUIMessage({ displayWindow = 'false' })
                isUiOpen = false
            elseif not shouldHide and not isUiOpen then
                SendNUIMessage({ displayWindow = 'true' })
                isUiOpen = true
            end
        end
    end
end)

-- ParislifeRP : masque la barre de vie/armure native (remplacée par les anneaux du HUD)
Citizen.CreateThread(function()
    if not Config.ui.hideNativeHealth then return end
    local minimap = RequestScaleformMovie("minimap")
    while not HasScaleformMovieLoaded(minimap) do Citizen.Wait(0) end
    while true do
        Citizen.Wait(0)
        BeginScaleformMovieMethod(minimap, "SETUP_HEALTH_ARMOUR")
        ScaleformMovieMethodAddParamInt(3)
        EndScaleformMovieMethod()
    end
end)

-- ParislifeRP : test visuel des anneaux (ne modifie ni la vie ni la faim/soif réelles)
-- /testhud -> vie 60 %, faim 15 % (pulse), soif 40 % pendant 10 secondes
RegisterCommand("testhud", function()
    hudTestUntil = GetGameTimer() + 10000
    SendNUIMessage({ type = "update", id = GetPlayerServerId(PlayerId()), health = 60, armor = 35, food = 15, water = 40, playerCount = #GetActivePlayers() })
end, false)

-- =====================================================================
--  ParislifeRP : trait bleu sous la minimap (comme seedproject), le « N »
--  du nord vient se poser dessus. Mettre MINIMAP_BAR = false pour l'enlever.
-- =====================================================================
MINIMAP_BAR = false -- ParislifeRP : trait sous la minimap enlevé
local MINIMAP_BAR_COLOR = { 10, 42, 140, 255 } -- bleu foncé Parislife
local MINIMAP_BAR_HEIGHT = 0.003
local MINIMAP_BAR_WIDTH_PERCENT = 80

CreateThread(function()
    while true do
        if MINIMAP_BAR and not invHidden and IsMinimapRendering() and not IsBigmapActive() then
            local aspect = GetAspectRatio(false)
            SetScriptGfxAlign(string.byte('L'), string.byte('B'))
            local mapX, mapY = GetScriptGfxPosition(-0.0045, 0.002)
            ResetScriptGfxAlign()
            local mapW = 1.0 / (4 * aspect)
            local barX = mapX + (mapW / 2) + 0.0045
            local barY = mapY - 0.018
            SetScriptGfxDrawOrder(0)
            DrawRect(barX, barY, mapW * MINIMAP_BAR_WIDTH_PERCENT / 100, MINIMAP_BAR_HEIGHT,
                MINIMAP_BAR_COLOR[1], MINIMAP_BAR_COLOR[2], MINIMAP_BAR_COLOR[3], MINIMAP_BAR_COLOR[4])
            Wait(0)
        else
            Wait(500)
        end
    end
end)


-- =====================================================================
-- ParislifeRP : argent de l'entreprise dans la barre du haut (juste après la banque)
-- patron : argent de l'entreprise, sinon 0 €. Mis à jour toutes les 30 s (voir server.lua)
-- =====================================================================
local SocietyRefresh = 30000

local function RefreshSociety()
    -- Optimisation (profiler) : seuls les patrons interrogent le serveur.
    -- Les autres affichent 0 € directement (le serveur revérifie quand même le grade).
    local pd = ESX.GetPlayerData() or {}
    local job = pd.job
    if not (job and job.grade_name == 'boss' and job.name ~= 'unemployed') then
        SendNUIMessage({ action = 'setMoney', id = 'society', value = 0 })
        return
    end
    ESX.TriggerServerCallback('prlf_hud:getSocietyMoney', function(money)
        SendNUIMessage({ action = 'setMoney', id = 'society', value = tonumber(money) or 0 })
    end)
end

RegisterNetEvent('esx:setJob', function(job)
    if job then ESX.PlayerData = ESX.PlayerData or {}; ESX.PlayerData.job = job end
    SetTimeout(500, RefreshSociety)
end)
RegisterNetEvent('esx:playerLoaded', function() SetTimeout(3000, RefreshSociety) end)

Citizen.CreateThread(function()
    Wait(5000)
    while true do
        RefreshSociety()
        Wait(SocietyRefresh)
    end
end)

-- =====================================================================
-- ParislifeRP : point GPS (repère + itinéraire) en bleu foncé Parislife
-- 142 = couleur du repère de l'itinéraire (HUD_COLOUR_WAYPOINT)
-- =====================================================================
local WaypointColor = { r = 22, g = 49, b = 128 } -- #163180, même bleu que le compteur

Citizen.CreateThread(function()
    ReplaceHudColourWithRgba(142, WaypointColor.r, WaypointColor.g, WaypointColor.b, 255)
end)
