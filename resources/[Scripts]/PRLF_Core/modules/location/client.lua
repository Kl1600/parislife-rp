if not PRLF_Core.IsEnabled("location") then return end

ESX = exports["es_extended"]:getSharedObject()

-- Pont pour déclencher une notif dNotif depuis le serveur (dNotif n'a pas
-- de code serveur, seulement des exports côté client).
RegisterNetEvent('prlfloc:dNotifIcon')
AddEventHandler('prlfloc:dNotifIcon', function(message, icon, time, color)
    PRLF_Core.Notify(message)
end)

local PlayerData = {}

local openMenuFor = nil
local lastSpawnedLocVeh = nil
local pendingRental = nil

-- =========================================================
-- ESX
-- =========================================================

CreateThread(function()
    while not ESX.IsPlayerLoaded() do
        Wait(500)
    end

    PlayerData = ESX.GetPlayerData()
end)

AddEventHandler("esx:playerLoaded", function(xPlayer)
    PlayerData = xPlayer
    ESX.PlayerData = xPlayer
end)

AddEventHandler("esx:setJob", function(job)
    if not ESX.PlayerData then
        ESX.PlayerData = {}
    end

    ESX.PlayerData.job = job
end)

-- =========================================================
-- VERIFICATION SPAWN
-- =========================================================

local function IsSpawnBlocked(coords, radius)
    local vehicles = ESX.Game.GetVehiclesInArea(
        coords,
        radius or 3.0
    )

    return #vehicles > 0
end

-- =========================================================
-- BLIPS
-- =========================================================

CreateThread(function()

    for i, loc in pairs(ConfigLoc.Locations) do

        if loc.blip and loc.blip.coords then

            local b = AddBlipForCoord(loc.blip.coords)

            SetBlipSprite(
                b,
                loc.blip.sprite or 326
            )

            SetBlipScale(
                b,
                loc.blip.scale or 0.7
            )

            SetBlipColour(
                b,
                loc.blip.color or 3
            )

            SetBlipAsShortRange(b, true)

            BeginTextCommandSetBlipName("STRING")

            AddTextComponentSubstringPlayerName(
                loc.blip.name or loc.label or "Location"
            )

            EndTextCommandSetBlipName(b)
        end
    end
end)

-- =========================================================
-- PEDS
-- =========================================================

CreateThread(function()

    for i, loc in pairs(ConfigLoc.Locations) do

        if loc.ped
        and loc.ped.model
        and loc.ped.pos then

            local model = joaat(loc.ped.model)

            RequestModel(model)

            while not HasModelLoaded(model) do
                Wait(20)
            end

            local p = loc.ped.pos

            local ped = CreatePed(
                4,
                model,
                p.x,
                p.y,
                p.z,
                p.w,
                false,
                true
            )

            SetBlockingOfNonTemporaryEvents(
                ped,
                true
            )

            FreezeEntityPosition(
                ped,
                true
            )

            SetEntityInvincible(
                ped,
                true
            )

            SetModelAsNoLongerNeeded(model)
        end
    end
end)

-- =========================================================
-- PROMPT NUI (visible jusqu'à 15m, au-dessus de la tête du PNJ)
-- =========================================================

local promptVisible = false

local function HideLocationPrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "location" })
        promptVisible = false
    end
end

local function ShowLocationPrompt(loc)
    -- bulle dessinée par le jeu (même design que la zone AFK) : ne bouge pas, taille fixe
    HideLocationPrompt() -- retire l'ancienne bulle de l'interface si elle était affichée
    PRLF_Core.DrawPill(loc.interact.coords + vector3(0.0, 0.0, 1.15), 'E', 'Location de Véhicules')
end

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        HideLocationPrompt()
        if openMenuFor then SetNuiFocus(false, false) end
    end
end)

-- =========================================================
-- MENU LOCATION (NUI, verre fumé)
-- =========================================================

local function Notif(msg)
    PRLF_Core.Notify(msg)
end

local CATEGORY_ORDER = {
    { key = "Voitures", label = "Voitures" },
    { key = "Motos",    label = "Motos" },
    { key = "Bateaux",  label = "Bateaux" },
}

local function CloseLocationMenu(fromNui)
    if not openMenuFor then return end
    openMenuFor = nil
    SetNuiFocus(false, false)
    if not fromNui then
        SendNUIMessage({ action = "closeMenu" })
    end
end

local function RentFailed(msg)
    if msg then Notif(msg) end
    SendNUIMessage({ action = "rentFailed" })
end

local function OpenLocationMenu(index)
    local loc = ConfigLoc.Locations[index]
    if not loc then return end

    local cat = loc.catalogue or ConfigLoc.Catalogue or {}
    local categories = {}

    for _, c in ipairs(CATEGORY_ORDER) do
        local isBoatCat = (c.key == "Bateaux")
        -- Bateaux uniquement aux locations bateau, voitures/motos ailleurs
        if (loc.IsBoat and isBoatCat) or (not loc.IsBoat and not isBoatCat) then
            local list = cat[c.key]
            if list and #list > 0 then
                local vehicles = {}
                for _, v in ipairs(list) do
                    vehicles[#vehicles + 1] = { label = v.label, name = v.name, price = v.price, image = v.image }
                end
                categories[#categories + 1] = { name = c.key, label = c.label, vehicles = vehicles }
            end
        end
    end

    openMenuFor = index

    SendNUIMessage({
        action = "openMenu",
        label = loc.label or "Location",
        categories = categories,
    })
    SetNuiFocus(true, true)

    -- Fermeture automatique si le joueur s'éloigne ou meurt
    CreateThread(function()
        while openMenuFor == index do
            local ped = PlayerPedId()
            if IsEntityDead(ped) or #(GetEntityCoords(ped) - loc.interact.coords) >= (ConfigLoc.DrawDistance or 20.0) then
                CloseLocationMenu(false)
                break
            end
            Wait(500)
        end
    end)
end

RegisterNUICallback("loc_close", function(_, cb)
    CloseLocationMenu(true)
    cb("ok")
end)

RegisterNUICallback("loc_rent", function(data, cb)
    cb("ok")

    local index = openMenuFor
    local loc = index and ConfigLoc.Locations[index]
    local vehicleName = data and data.name

    if not loc or type(vehicleName) ~= "string" then
        return RentFailed()
    end

    -- ANTI DOUBLE CLIC
    if pendingRental then
        return RentFailed("Une location est déjà en cours.")
    end

    -- VERIFICATION ARGENT SERVEUR
    ESX.TriggerServerCallback("ryze:clochardOUNon", function(canBuy)
        if openMenuFor ~= index then return end

        if not canBuy then
            return RentFailed("Tu n'as pas assez d'argent !")
        end

        -- ZONE DE SPAWN
        if IsSpawnBlocked(loc.spawn.coords, 3.0) then
            return RentFailed("La zone de spawn est occupée, dégage le véhicule.")
        end

        -- LOCATION EN ATTENTE
        local rental = { vehicleName = vehicleName, locationIndex = index }
        pendingRental = rental

        -- Sécurité : si le serveur refuse sans répondre (cooldown...),
        -- on libère la location en attente au bout de 15 secondes.
        SetTimeout(15000, function()
            if pendingRental == rental then pendingRental = nil end
        end)

        -- ACHAT
        TriggerServerEvent("ryze:buyLocationVeh", vehicleName)
        CloseLocationMenu(false)
    end, vehicleName)
end)

-- =========================================================
-- LOCATION CONFIRMEE PAR LE SERVEUR
-- =========================================================

RegisterNetEvent("ryze:locationConfirmed")
AddEventHandler(
    "ryze:locationConfirmed",
    function(vehicleName, plate)

        -- -----------------------------------------------------
        -- VERIFICATION DE LA LOCATION
        -- -----------------------------------------------------

        if not pendingRental then

            return
        end

        if pendingRental.vehicleName ~= vehicleName then

            pendingRental = nil

            return
        end

        local locIndex = pendingRental.locationIndex

        local loc = ConfigLoc.Locations[locIndex]

        pendingRental = nil

        if not loc then

            TriggerServerEvent(
                "ryze:rentalSpawnFailed"
            )

            return
        end

        -- -----------------------------------------------------
        -- VERIFICATION SPAWN
        -- -----------------------------------------------------

        if IsSpawnBlocked(
            loc.spawn.coords,
            3.0
        ) then

            Notif("La zone de spawn est occupée.")

            TriggerServerEvent(
                "ryze:rentalSpawnFailed"
            )

            return
        end

        -- -----------------------------------------------------
        -- SPAWN VEHICULE
        -- -----------------------------------------------------

        ESX.Game.SpawnVehicle(
            vehicleName,
            loc.spawn.coords,
            loc.spawn.heading or 0.0,
            function(veh)

                if not DoesEntityExist(veh) then

                    PRLF_Core.Notify("Erreur lors de la création du véhicule.")

                    TriggerServerEvent(
                        "ryze:rentalSpawnFailed"
                    )

                    return
                end

                lastSpawnedLocVeh = veh

                -- -------------------------------------------------
                -- PLAQUE FOURNIE PAR LE SERVEUR
                -- -------------------------------------------------

                SetVehicleNumberPlateText(
                    veh,
                    plate
                )

                -- Petite attente pour laisser GTA appliquer la plaque
                Wait(100)

                -- -------------------------------------------------
                -- VERIFICATION PLAQUE
                -- -------------------------------------------------

                local spawnedPlate =
                    GetVehicleNumberPlateText(veh)

                spawnedPlate = spawnedPlate:gsub(
                    "^%s*(.-)%s*$",
                    "%1"
                )

                -- -------------------------------------------------
                -- SI LA PLAQUE EST CORRECTE
                -- -------------------------------------------------

                if spawnedPlate ~= plate then

                    print(
                        ("[PRLF_Loc] ^1ERREUR PLAQUE^0 : serveur=%s client=%s"):format(
                            plate,
                            spawnedPlate
                        )
                    )

                    DeleteVehicle(veh)

                    lastSpawnedLocVeh = nil

                    TriggerServerEvent(
                        "ryze:rentalSpawnFailed"
                    )

                    PRLF_Core.Notify("Erreur lors de l'attribution du véhicule.")

                    return
                end

                -- -------------------------------------------------
                -- JOUEUR DANS LE VEHICULE
                -- -------------------------------------------------

                TaskWarpPedIntoVehicle(
                    PlayerPedId(),
                    veh,
                    -1
                )

                -- -------------------------------------------------
                -- CONFIRMATION AU SERVEUR
                -- Le serveur donnera ensuite les clés.
                -- -------------------------------------------------

                TriggerServerEvent(
                    "ryze:confirmRentalSpawn",
                    plate
                )
            end
        )
    end
)

-- =========================================================
-- SURVEILLANCE DU VEHICULE
-- =========================================================

CreateThread(function()

    while true do

        Wait(5000)

        if lastSpawnedLocVeh then

            if not DoesEntityExist(
                lastSpawnedLocVeh
            ) then

                lastSpawnedLocVeh = nil

                TriggerServerEvent(
                    "ryze:releaseLocationVeh"
                )
            end
        end
    end
end)

-- =========================================================
-- INTERACTION AVEC LES LOCATIONS
-- =========================================================

CreateThread(function()

    while true do

        local sleep = 1000

        local ped = PlayerPedId()

        local pCoords = GetEntityCoords(ped)

        local closestIndex = nil
        local closestDist = 9999.0

        for i, loc in pairs(ConfigLoc.Locations) do

            local d = #(
                pCoords - loc.interact.coords
            )

            if d < closestDist then

                closestDist = d
                closestIndex = i
            end
        end

        if closestIndex then

            local loc =
                ConfigLoc.Locations[closestIndex]

            if closestDist <= (
                ConfigLoc.DrawDistance or 20.0
            ) then

                sleep = 0

                if openMenuFor then

                    HideLocationPrompt()

                elseif closestDist <= (
                    ConfigLoc.PromptDistance or 15.0
                ) then

                    ShowLocationPrompt(loc)

                    if closestDist <= (
                        ConfigLoc.OpenDistance or 2.0
                    ) and IsControlJustPressed(
                        1,
                        51
                    ) then

                        HideLocationPrompt()

                        OpenLocationMenu(
                            closestIndex
                        )
                    end
                else

                    HideLocationPrompt()
                end
            else

                HideLocationPrompt()
            end
        else

            HideLocationPrompt()
        end

        Wait(sleep)
    end
end)