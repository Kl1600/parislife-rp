local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("boutique") then return end

if Boutique.Framework == "esx" then
    ESX = nil
    Citizen.CreateThread(function()
        while ESX == nil do
            TriggerEvent(Boutique.getSharedObject, function(obj) ESX = obj end)
            Citizen.Wait(500)
        end
    end)
elseif Boutique.Framework == "newEsx" then
    ESX = exports[Boutique.Extended_Name]:getSharedObject()
end

RegisterNUICallback("boutique:testVehicle", function(data, cb)
    local InZone = vector3(-71.227455, 82.352547, 71.719109)
    local distance = #(GetEntityCoords(PlayerPedId()) - InZone)
    if distance > 100.0 then
        Notify("~r~Vous devez aller au concessionnaire pour tester le véhicule.")
        cb(false)
        return
    end

    state = false
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    SendNUIMessage({ type = "toggleState", state = state })

    posessaie = GetEntityCoords(PlayerPedId())

    local car = GetHashKey(data.model)
    RequestModel(car)
    while not HasModelLoaded(car) do
        RequestModel(car)
        Citizen.Wait(0)
    end
    local x, y, z = table.unpack(GetEntityCoords(GetPlayerPed(-1), false))

    local vehicle = CreateVehicle(car, Boutique.TestVeh.PositionStart, true, false)

    Boutique.TestVeh.Function(vehicle)

    Notify(Boutique.TestVeh.NotificationsStart)

    local timer = Boutique.TestVeh.Timer
    local breakable = false
    breakable = false
    while not breakable do
        Wait(1000)
        timer = timer - 1

        for i, notify in ipairs(Boutique.TestVeh.Notifications) do
            if timer == notify.time then
                Notify(notify.message)
            end
        end

        if timer <= 0 then
            DeleteEntity(vehicle)
            SetEntityCoords(PlayerPedId(), posessaie)
            breakable = true
            break
        end
    end

    state = true
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    SendNUIMessage({ type = "toggleState", state = state })

    cb(true)
end)

RegisterNUICallback("boutique:buyVehicle", function(data, cb)
    TriggerServerEvent("boutique:buyItem", "vehicle", data.index)
    cb(true)
end)

RegisterNUICallback("boutique:buyHelicopter", function(data, cb)
    TriggerServerEvent("boutique:buyItem", "helicopter", data.index)
    cb(true)
end)

RegisterNUICallback("boutique:testHelicopter", function(data, cb)
    -- Test helicopter: spawn at position and auto-delete after timer
    state = false
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    SendNUIMessage({ type = "toggleState", state = state })

    local car = GetHashKey(data.model)
    RequestModel(car)
    while not HasModelLoaded(car) do
        RequestModel(car)
        Citizen.Wait(0)
    end

    local vehicle = CreateVehicle(car, Boutique.TestVeh.PositionStart, true, false)
    if DoesEntityExist(vehicle) then
        SetEntityAsMissionEntity(vehicle, true, true)
        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        SetVehicleDoorsLocked(vehicle, 4)
    end

    Notify(Boutique.TestVeh.NotificationsStart)

    local timer = Boutique.TestVeh.Timer
    local breakable = false
    while not breakable do
        Wait(1000)
        timer = timer - 1
        for i, notify in ipairs(Boutique.TestVeh.Notifications) do
            if timer == notify.time then
                Notify(notify.message)
            end
        end
        if timer <= 0 then
            DeleteEntity(vehicle)
            breakable = true
            break
        end
    end

    state = true
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    SendNUIMessage({ type = "toggleState", state = state })
    cb(true)
end)

RegisterNUICallback("boutique:buyWeapon", function(data, cb)
    TriggerServerEvent("boutique:buyItem", "weapon", data.index)
    cb(true)
end)

RegisterNUICallback("boutique:buyMoney", function(data, cb)
    TriggerServerEvent("boutique:buyItem", "money", data.index)
    cb(true)
end)

--RegisterNUICallback("boutique:useCodePromo", function(data, cb)
--    print(json.encode(data))
--    cb(true)
--end)

RegisterNUICallback("boutique:buyCase", function(data, cb)
    TriggerServerEvent("boutique:rollCase", data.caseIndex)
    cb(true)
end)

RegisterNUICallback("boutique:winCase", function(data, cb)
    TriggerServerEvent("boutique:claimCase", data.sell)
    cb(true)
end)

RegisterNetEvent("boutique:startCaseSpin")
AddEventHandler("boutique:startCaseSpin", function(caseIndex, winIndex)
    SendNUIMessage({
        type = "startCaseSpin",
        caseIndex = caseIndex,
        winIndex = winIndex
    })
end)

local state = false
RegisterNUICallback("boutique:hide", function(data, cb)
    state = false
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    SendNUIMessage({ type = "toggleState", state = false })
    cb(true)
end)

-- ParislifeRP : classe chaque véhicule en « voiture » ou « moto » pour trier
-- l'onglet VÉHICULES/MOTOS. Détection automatique par la classe GTA du modèle
-- (8 = moto), quads compris ; on peut forcer avec type = 'moto' ou 'voiture'
-- sur une ligne de Boutique.Vehicles.
local QUADS = { blazer = true, blazer2 = true, blazer3 = true, blazer4 = true, blazer5 = true, verus = true, outlaw = false }

function VehiclesWithKind()
    local list = {}
    for i, v in ipairs(Boutique.Vehicles) do
        local copy = {}
        for k, val in pairs(v) do copy[k] = val end
        local kind = v.type
        if kind ~= 'moto' and kind ~= 'voiture' then
            local model = tostring(v.model or ''):lower()
            if QUADS[model] or GetVehicleClassFromName(GetHashKey(model)) == 8 or GetVehicleClassFromName(GetHashKey(model)) == 13 then
                kind = 'moto'
            else
                kind = 'voiture'
            end
        end
        copy.kind = kind
        list[i] = copy
    end
    return list
end

-- Construit la liste de l'onglet "NOUVEAUTÉS" à partir de Boutique.NewItems
-- (config.lua) en résolvant label/img/coins depuis les tables d'origine.
local function BuildNewItems()
    local sourceTables = {
        vehicle = Boutique.Vehicles,
        helicopter = Boutique.Helicopters,
        weapon = Boutique.Weapons,
        money = Boutique.Money,
        case = Boutique.Cases,
    }

    local items = {}
    for _, entry in ipairs(Boutique.NewItems or {}) do
        local source = sourceTables[entry.type]
        local data = source and source[entry.index]
        if data then
            table.insert(items, {
                type = entry.type,
                index = entry.index - 1, -- le NUI attend un index 0-based
                label = data.label,
                img = data.img,
                coins = data.coins,
            })
        end
    end

    return items
end

-- Récupère le type VIP du joueur via l'export du script VIP externe,
-- et le convertit en libellé lisible pour l'affichage dans la boutique.
local function GetVipLabel()
    local ok, vipType = pcall(function()
        return exports[Boutique.VipResource]:GetVIP()
    end)

    if not ok or not vipType then
        return "Aucun"
    end

    return Boutique.VipLabels[vipType] or vipType
end

if Boutique.CommandActive then
    RegisterCommand(Boutique.CmdName, function()
        state = not state

        if (state) then
            TriggerServerEvent("WSCSWSDDDFDFFS")
            TriggerServerEvent("OPSEGKGKOEPPOEGKKEOPOEP")
            SendNUIMessage({ type = "setBoutiqueName", name = Boutique.Name })
            SendNUIMessage({ type = "setVehicles", vehicles = VehiclesWithKind() })
            SendNUIMessage({ type = "setHelicopters", helicopters = Boutique.Helicopters })
            SendNUIMessage({ type = "setWeapons", weapons = Boutique.Weapons, vipWeapons = Boutique.VipWeapons or {} })
            SendNUIMessage({ type = "setMoney", money = Boutique.Money })
            SendNUIMessage({ type = "setTebex", tebex = Boutique.Tebex })
            SendNUIMessage({ type = "setCases", cases = Boutique.Cases })
            SendNUIMessage({ type = "setNewItems", newItems = BuildNewItems() })
            SendNUIMessage({ type = "setVip", vip = GetVipLabel() })
        end

        SendNUIMessage({ type = "toggleState", state = state })
        SetNuiFocus(state, state)
        SetNuiFocusKeepInput(false) -- la molette doit aller à la boutique, pas au jeu
    end, false)
end
if Boutique.OpenKeyActive then
    RegisterKeyMapping(Boutique.CmdName, Boutique.DescKeyParameter, Boutique.defaultMapper, Boutique.KeyOpen)
end

RegisterNetEvent("ReceiveBoutiqueId")
AddEventHandler("ReceiveBoutiqueId", function(id)
    SendNUIMessage({ type = "setStoreCode", storeCode = id })
end)

RegisterNetEvent("ReceivePlayerCredit")
AddEventHandler("ReceivePlayerCredit", function(coins)
    SendNUIMessage({ type = "setCoins", coins = coins })
end)

RegisterNetEvent("b:Notify")
AddEventHandler("b:Notify", function(notify)
    Notify(notify)
end)

-- =====================================================================
--  RÉCOMPENSE DU JOUR (roue gratuite)
-- =====================================================================
RegisterNUICallback("boutique:dailyStatus", function(_, cb)
    local status = lib.callback.await("boutique:dailyStatus", false) or { enabled = false }
    status.segments = Boutique.Daily and Boutique.Daily.segments or {}
    cb(status)
end)

RegisterNUICallback("boutique:dailySpin", function(_, cb)
    cb(lib.callback.await("boutique:dailySpin", false) or { ok = false })
end)
