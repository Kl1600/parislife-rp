ESX = nil

enos_conc = {
    catevehi = {},
    listecatevehi = {},
}

local enService = false
local BillingProps = nil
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

function MenuF6Concess()
    local f6concess = RageUI.CreateMenu("", "Societe: " .. "~b~Ay-Luxury")

    RageUI.Visible(f6concess, not RageUI.Visible(f6concess))
    while f6concess do
        Citizen.Wait(0)
        RageUI.IsVisible(f6concess, function()
            RageUI.Checkbox(
                "👔 Prendre son service",
                "Prends ton service.",
                enService,
                {},
                {
                    onChecked = function()
                        if not enService then
                            enService = true
                            TriggerServerEvent('ayluxury:service', true)
                        end
                    end,
                    onUnChecked = function()
                        if enService then
                            enService = false
                            TriggerServerEvent('ayluxury:service', false)
                        end
                    end
                }
            )

            RageUI.Button("⚡ Annonces d'ouverture", nil, { RightLabel = "→→" }, enService and not cooldown, {
                onSelected = function()
                    TriggerServerEvent('eConcess:Ouvert')
                    cooldowncool(1200)
                end
            })


            RageUI.Button("⚡ Annonces de fermeture", nil, { RightLabel = "→→" }, enService and not cooldown, {
                onSelected = function()
                    TriggerServerEvent('eConcess:Fermer')
                    cooldowncool(1200)
                end
            })

            RageUI.Button("⚡ Annonces Personnalisée", nil, { RightLabel = "→→" }, enService and not cooldown, {
                onSelected = function()
                    RageUI.Visible(f6concess, false)
                    local msg = KeyboardInput("Message", "", 100)
                    TriggerServerEvent('eConcess:Perso', msg)
                    cooldowncool(1200)
                end
            })

            RageUI.Button("⚡ Facturation", nil, { RightLabel = "→→" }, enService, {
                onSelected = function()
                RageUI.Visible(f6concess, false)
                local player, distance = ESX.Game.GetClosestPlayer()
                    local raison = ""
                    local montant = 0
                    AddTextEntry("FMMC_MPM_NA", "Objet de la facture")
                    DisplayOnscreenKeyboard(1, "FMMC_MPM_NA", "Donnez le motif de la facture :", "", "", "", "", 30)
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
                            DisplayOnscreenKeyboard(1, "FMMC_MPM_NA", "Indiquez le montant de la facture :", "", "", "",
                                "", 30)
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
                                    BillingProps = CreateObject(`bzzz_prop_payment_terminal`, coords.x, coords.y,
                                        coords.z, true, true, false)
                                    AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0,
                                        -54.0, 220.0, 43.0, false, false, false, false, 1, true)
                                    TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0,
                                        false, false, false)
                                end

                                Wait(2000)
                                if result then
                                    montant = result
                                    result = nil
                                    if player ~= -1 and distance <= 3.0 then
                                        TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(player),
                                            'society_cardealer', ('Concessionnaire'), montant)
                                        ConcessNotify('Vous avez envoyé une facture de ~g~' ..
                                            montant .. '€~s~\nRaison : ~b~' .. raison, 'Facture envoyée')
                                        Wait(5000)
                                    else
                                        ConcessNotify("~r~Probleme~s~: Aucuns joueurs proche")
                                    end
                                end
                                DeleteEntity(BillingProps)
                                ClearPedTasks(PlayerPedId())
                                BillingProps = nil
                            end
                        end
                    end
                end
            })
        end)

        if not RageUI.Visible(f6concess) then
            f6concess = RMenu:DeleteType("Concessionnaire", true)
        end
    end
end

Keys.Register('F6', 'Concess', 'Ouvrir le menu Concessionnaire', function()
    if ESX.PlayerData.job and ESX.PlayerData.job.name == 'cardealer' then
        MenuF6Concess()
    end
end)

local isBusy = false

-- Parcourt TOUS les véhicules (voitures, hélicos, avions, bateaux...)
local function EnumerateVehicles()
    return coroutine.wrap(function()
        local handle, vehicle = FindFirstVehicle()
        if not handle or handle == -1 then return end
        local success
        repeat
            coroutine.yield(vehicle)
            success, vehicle = FindNextVehicle(handle)
        until not success
        EndFindVehicle(handle)
    end)
end

local function GetClosestVehicleAny(coords, maxDistance)
    local closestVehicle, closestDistance = nil, maxDistance
    for vehicle in EnumerateVehicles() do
        local dist = #(coords - GetEntityCoords(vehicle))
        if dist < closestDistance then
            closestVehicle, closestDistance = vehicle, dist
        end
    end
    return closestVehicle
end

local function FlashLights(vehicle, times)
    CreateThread(function()
        for i = 1, times do
            SetVehicleLights(vehicle, 2)
            Wait(100)
            SetVehicleLights(vehicle, 0)
            Wait(100)
        end
    end)
end

-- Anti-spam : délai entre deux appuis sur U + limite de notifs
local lastKeyPress = 0
local keyNotifTimes = {}

local function KeyNotify(msg)
    local now = GetGameTimer()
    local window = ConcessKeyNotifWindow or 10000

    -- on ne garde que les notifs récentes
    for i = #keyNotifTimes, 1, -1 do
        if now - keyNotifTimes[i] > window then
            table.remove(keyNotifTimes, i)
        end
    end

    -- trop de notifs d'affilée : on n'en envoie plus
    if #keyNotifTimes >= (ConcessKeyNotifMax or 3) then
        keyNotifTimes[#keyNotifTimes + 1] = now -- le spam prolonge le blocage
        return
    end

    keyNotifTimes[#keyNotifTimes + 1] = now
    ConcessNotify(msg)
end

function OpenCloseVehicle()
    if isBusy then return end

    local playerPed = PlayerPedId()
    local vehicle

    if IsPedInAnyVehicle(playerPed, false) then
        vehicle = GetVehiclePedIsIn(playerPed, false)
    else
        vehicle = GetClosestVehicleAny(GetEntityCoords(playerPed), 10.0)
    end

    if not vehicle or vehicle == 0 then
        KeyNotify("Aucun véhicule à proximité. 🚗")
        return
    end

    isBusy = true

    ESX.TriggerServerCallback('ddx_vehiclelock:mykey', function(gotkey)
        isBusy = false

        if not gotkey then
            KeyNotify("Vous n'avez pas les clés de ce véhicule. 🔑")
            return
        end

        local locked = GetVehicleDoorLockStatus(vehicle)
        local isLocking = (locked == 1 or locked == 0)

        SetVehicleDoorsLocked(vehicle, isLocking and 2 or 1)
        TriggerServerEvent('InteractSound_SV:PlayOnSource', isLocking and 'lock' or 'unlock', 1.0)
        FlashLights(vehicle, 2)

        KeyNotify(isLocking and "Vous avez ~r~fermé~s~ le véhicule. 🔒" or "Vous avez ~g~ouvert~s~ le véhicule. 🔓")
    end, GetVehicleNumberPlateText(vehicle))
end

Keys.Register('U', 'Clé', 'Ouvrir/Fermer le véhicule', function()
    -- Anti-spam : on ignore les appuis trop rapprochés
    local now = GetGameTimer()
    if isBusy or now - lastKeyPress < (ConcessKeyCooldown or 1000) then return end
    lastKeyPress = now

    local dict = "anim@mp_player_intmenu@key_fob@"
    RequestAnimDict(dict)

    local timeout = 0
    while not HasAnimDictLoaded(dict) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end

    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(PlayerPedId(), dict, "fob_click_fp", 8.0, 8.0, -1, 48, 1, false, false, false)
    end

    OpenCloseVehicle()
end)

Citizen.CreateThread(function()
    RequestIpl('shr_int') -- Load walls and floor

    local interiorID = 7170
    LoadInterior(interiorID)
    EnableInteriorProp(interiorID, 'csr_beforeMission') -- Load large window
    RefreshInterior(interiorID)
end)

function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
    AddTextEntry('FMMC_KEY_TIP1', TextEntry)
    blockinput = true
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", ExampleText, "", "", "", MaxStringLenght)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Wait(500)
        blockinput = false
        return result
    else
        Wait(500)
        blockinput = false
        return nil
    end
end

function cooldowncool(time)
    cooldown = true
    Citizen.SetTimeout(time, function()
        cooldown = false
    end)
end
