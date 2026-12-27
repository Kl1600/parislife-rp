if not PRLF_Core.IsEnabled("location") then return end

ESX = exports["es_extended"]:getSharedObject()

-- =========================================================
-- CONFIG
-- =========================================================

-- Nom de la ressource qui contient :
-- exports("RegisterKey", function(plate, target) ...)
local KEY_RESOURCE = "vConcessjob"

local COOLDOWN_SECONDS = 10
local SPAWN_CONFIRM_TIMEOUT = 30

-- =========================================================
-- STOCKAGE
-- =========================================================

-- [source] = os.time()
local playerCooldowns = {}

-- [source] = true
local activeRentals = {}

-- [source] = true
local passerParCheck = {}

-- [source] = {
--     vehicleName = "...",
--     plate = "...",
--     createdAt = os.time()
-- }
local pendingRentals = {}

-- =========================================================
-- UTILITAIRES
-- =========================================================

local function Trim(value)
    if type(value) ~= "string" then
        return value
    end

    return value:gsub("^%s*(.-)%s*$", "%1")
end

local function FindVehicleInCatalogues(vehicleName)
    if type(vehicleName) ~= "string" or vehicleName == "" then
        return nil
    end

    -- Catalogue global
    if ConfigLoc.Catalogue then
        for _, category in pairs(ConfigLoc.Catalogue) do
            for _, veh in pairs(category) do
                if veh.name == vehicleName then
                    return veh.price, veh.name
                end
            end
        end
    end

    -- Catalogues spécifiques aux locations
    if ConfigLoc.Locations then
        for _, loc in pairs(ConfigLoc.Locations) do
            if loc.catalogue then
                for _, category in pairs(loc.catalogue) do
                    for _, veh in pairs(category) do
                        if veh.name == vehicleName then
                            return veh.price, veh.name
                        end
                    end
                end
            end
        end
    end

    return nil
end

local function GenerateRentalPlate(src)
    -- Exemple : LOC12345
    -- On vérifie qu'elle n'existe pas déjà dans owned_vehicles.
    local randomPart = math.random(10000, 99999)
    local plate = ("LOC%05d"):format(randomPart)

    MySQL.Async.fetchScalar(
        "SELECT COUNT(*) FROM owned_vehicles WHERE plate = @plate",
        {
            ["@plate"] = plate
        },
        function(count)
            if count and tonumber(count) > 0 then
                -- Très improbable, mais on réessaie.
                GenerateRentalPlate(src)
            end
        end
    )

    return plate
end

local function GenerateUniqueRentalPlate()
    local plate

    repeat
        plate = ("LOC%05d"):format(math.random(0, 99999))

        local result = MySQL.Sync.fetchScalar(
            "SELECT COUNT(*) FROM owned_vehicles WHERE plate = @plate",
            {
                ["@plate"] = plate
            }
        )

        if not result or tonumber(result) == 0 then
            return plate
        end
    until false
end

-- =========================================================
-- CALLBACK : VERIFICATION ARGENT
-- =========================================================

ESX.RegisterServerCallback("ryze:clochardOUNon", function(source, cb, vehicleName)

    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer then
        cb(false)
        return
    end

    if type(vehicleName) ~= "string" or vehicleName == "" then
        cb(false)
        return
    end

    local realPrice = FindVehicleInCatalogues(vehicleName)

    if not realPrice then
        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) véhicule inconnu : %s"):format(
            xPlayer.getName(),
            src,
            tostring(vehicleName)
        ))

        cb(false)
        return
    end

    local bankAccount = xPlayer.getAccount("bank")

    if not bankAccount then
        print(("[PRLF_Loc] ^1ERREUR^0 : compte bancaire introuvable pour %s (ID:%d)"):format(
            xPlayer.getName(),
            src
        ))

        cb(false)
        return
    end

    local bankMoney = bankAccount.money

    -- Le joueur doit obligatoirement passer par ce callback
    -- avant d'appeler buyLocationVeh.
    passerParCheck[src] = true

    cb(bankMoney >= realPrice)
end)

-- =========================================================
-- ACHAT / LOCATION
-- =========================================================

RegisterServerEvent("ryze:buyLocationVeh")
AddEventHandler("ryze:buyLocationVeh", function(vehicleName)

    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer then
        return
    end

    local playerName = xPlayer.getName()

    -- -----------------------------------------------------
    -- VALIDATION NOM VEHICULE
    -- -----------------------------------------------------

    if type(vehicleName) ~= "string" or vehicleName == "" then
        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) nom véhicule invalide"):format(
            playerName,
            src
        ))
        return
    end

    -- -----------------------------------------------------
    -- VERIFICATION CALLBACK
    -- -----------------------------------------------------

    if not passerParCheck[src] then
        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) n'est pas passé par le callback"):format(
            playerName,
            src
        ))
        return
    end

    -- On consomme le check.
    passerParCheck[src] = nil

    -- -----------------------------------------------------
    -- COOLDOWN
    -- -----------------------------------------------------

    local now = os.time()

    if playerCooldowns[src] then

        local elapsed = now - playerCooldowns[src]

        if elapsed < COOLDOWN_SECONDS then

            local remaining = COOLDOWN_SECONDS - elapsed

            PRLF_Core.NotifyPlayer(src,
                ("~r~Attendez %d secondes avant de relouer."):format(remaining)
            )

            return
        end
    end

    -- -----------------------------------------------------
    -- LOCATION DEJA ACTIVE
    -- -----------------------------------------------------

    if activeRentals[src] then

        PRLF_Core.NotifyPlayer(src,
            "~r~Vous avez déjà un véhicule de location actif."
        )

        return
    end

    -- -----------------------------------------------------
    -- VEHICULE EXISTANT DANS LE CATALOGUE
    -- -----------------------------------------------------

    local realPrice = FindVehicleInCatalogues(vehicleName)

    if not realPrice then

        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) véhicule inexistant : %s"):format(
            playerName,
            src,
            tostring(vehicleName)
        ))

        return
    end

    -- -----------------------------------------------------
    -- VERIFICATION ARGENT
    -- -----------------------------------------------------

    local bankAccount = xPlayer.getAccount("bank")

    if not bankAccount then
        return
    end

    local bankMoney = bankAccount.money

    if bankMoney < realPrice then

        print(("[PRLF_Loc] ^1 : %s (ID:%d) argent insuffisant (a:%d / besoin:%d)"):format(
            playerName,
            src,
            bankMoney,
            realPrice
        ))

        PRLF_Core.NotifyPlayer(src,
            "~r~Vous n'avez pas assez d'argent."
        )

        return
    end

    -- -----------------------------------------------------
    -- GENERATION PLAQUE
    -- -----------------------------------------------------

    local plate = GenerateUniqueRentalPlate()

    if not plate then

        print(("[PRLF_Loc] ^1ERREUR^0 : impossible de générer une plaque pour %s (ID:%d)"):format(
            playerName,
            src
        ))

        return
    end

    -- -----------------------------------------------------
    -- PAIEMENT
    -- -----------------------------------------------------

    xPlayer.removeAccountMoney("bank", realPrice)

    playerCooldowns[src] = now

    -- -----------------------------------------------------
    -- LOCATION EN ATTENTE
    -- -----------------------------------------------------

    pendingRentals[src] = {
        vehicleName = vehicleName,
        plate = plate,
        createdAt = now
    }

    -- On ne met activeRentals à true qu'après confirmation
    -- du spawn côté client.
    -- Cela évite de bloquer le joueur si le spawn échoue.

    TriggerClientEvent(
        "ryze:locationConfirmed",
        src,
        vehicleName,
        plate
    )

    print(("[PRLF_Loc] ^2PAIEMENT OK^0 : %s (ID:%d) loue %s | Plaque: %s | Prix: %d€"):format(
        playerName,
        src,
        vehicleName,
        plate,
        realPrice
    ))
end)

-- =========================================================
-- CONFIRMATION DU SPAWN + ATTRIBUTION DES CLES
-- =========================================================

RegisterServerEvent("ryze:confirmRentalSpawn")
AddEventHandler("ryze:confirmRentalSpawn", function(plate)

    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer then
        return
    end

    local playerName = xPlayer.getName()

    -- -----------------------------------------------------
    -- VERIFICATION LOCATION EN ATTENTE
    -- -----------------------------------------------------

    local rental = pendingRentals[src]

    if not rental then

        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) aucune location en attente"):format(
            playerName,
            src
        ))

        return
    end

    -- -----------------------------------------------------
    -- TIMEOUT
    -- -----------------------------------------------------

    if os.time() - rental.createdAt > SPAWN_CONFIRM_TIMEOUT then

        print(("[PRLF_Loc] ^1ERREUR^0 : confirmation trop tardive de %s (ID:%d)"):format(
            playerName,
            src
        ))

        pendingRentals[src] = nil

        PRLF_Core.NotifyPlayer(src,
            "~r~La location a expiré. Contactez un administrateur."
        )

        return
    end

    -- -----------------------------------------------------
    -- VERIFICATION PLAQUE
    -- -----------------------------------------------------

    plate = Trim(plate)

    if type(plate) ~= "string" or plate == "" then

        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) plaque invalide"):format(
            playerName,
            src
        ))

        return
    end

    if plate ~= rental.plate then

        print(("[PRLF_Loc] ^1ANTI-CHEAT^0 : %s (ID:%d) mauvaise plaque ! Attendue:%s Reçue:%s"):format(
            playerName,
            src,
            rental.plate,
            plate
        ))

        return
    end

    -- -----------------------------------------------------
    -- VERIFICATION RESSOURCE DE CLES
    -- -----------------------------------------------------

    if GetResourceState(KEY_RESOURCE) ~= "started" then

        print(("[PRLF_Loc] ^1ERREUR^0 : la ressource de clés '%s' n'est pas démarrée."):format(
            KEY_RESOURCE
        ))

        PRLF_Core.NotifyPlayer(src,
            "~r~Erreur : système de clés indisponible."
        )

        pendingRentals[src] = nil
        activeRentals[src] = nil

        return
    end

    -- -----------------------------------------------------
    -- ATTRIBUTION DES CLES
    -- -----------------------------------------------------

    local success = pcall(function()
        exports[KEY_RESOURCE]:RegisterKey(plate, src)
    end)

    if not success then

        print(("[PRLF_Loc] ^1ERREUR^0 : impossible de donner les clés à %s (ID:%d)"):format(
            playerName,
            src
        ))

        PRLF_Core.NotifyPlayer(src,
            "~r~Erreur lors de l'attribution des clés."
        )

        pendingRentals[src] = nil
        activeRentals[src] = nil

        return
    end

    -- -----------------------------------------------------
    -- LOCATION ACTIVE
    -- -----------------------------------------------------

    activeRentals[src] = true
    pendingRentals[src] = nil

    print(("[PRLF_Loc] ^2CLES DONNEES^0 : %s (ID:%d) | Véhicule:%s | Plaque:%s"):format(
        playerName,
        src,
        rental.vehicleName,
        plate
    ))
end)

-- =========================================================
-- ECHEC DU SPAWN
-- =========================================================

RegisterServerEvent("ryze:rentalSpawnFailed")
AddEventHandler("ryze:rentalSpawnFailed", function()

    local src = source

    pendingRentals[src] = nil
    activeRentals[src] = nil

    print(("[PRLF_Loc] Spawn échoué pour ID:%d"):format(src))
end)

-- =========================================================
-- FIN DE LOCATION
-- =========================================================

RegisterServerEvent("ryze:releaseLocationVeh")
AddEventHandler("ryze:releaseLocationVeh", function()

    local src = source

    activeRentals[src] = nil
    pendingRentals[src] = nil
end)

-- =========================================================
-- NETTOYAGE JOUEUR
-- =========================================================

AddEventHandler("playerDropped", function()

    local src = source

    playerCooldowns[src] = nil
    activeRentals[src] = nil
    passerParCheck[src] = nil
    pendingRentals[src] = nil
end)

-- =========================================================
-- SECURITE : NETTOYAGE DES LOCATIONS EN ATTENTE
-- =========================================================

CreateThread(function()

    while true do

        Wait(10000)

        local now = os.time()

        for src, rental in pairs(pendingRentals) do

            if rental.createdAt and (now - rental.createdAt) > SPAWN_CONFIRM_TIMEOUT then

                pendingRentals[src] = nil

                if GetPlayerName(src) then
                    PRLF_Core.NotifyPlayer(src,
                        "~r~Votre location a expiré."
                    )
                end

                print(("[PRLF_Loc] Location en attente expirée pour ID:%d"):format(src))
            end
        end
    end
end)

