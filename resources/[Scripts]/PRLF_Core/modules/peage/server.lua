if not PRLF_Core.IsEnabled("peage") then return end

ESX = exports["es_extended"]:getSharedObject()

local function IsExempt(xPlayer)
    if not xPlayer.job then return false end
    for _, job in ipairs(ConfigPeage.ExemptJobs) do
        if xPlayer.job.name == job then
            return true
        end
    end
    return false
end

-- Prévient tous les joueurs des jobs configurés (ConfigPeage.TabletNotifyJobs) via
-- leur tablette (lb-tablet) qu'une barrière de péage a été forcée, avec la
-- localisation du véhicule et sa plaque.
local function NotifyPoliceViaTablet(plate, label, vehCoords)
    if GetResourceState('PRLF_discordRPC') ~= 'started' then return end

    local description = "Une barrière de péage a été forcée."
    if plate and plate ~= "" then
        description = description .. " Plaque : " .. plate
    end

    local coords = vehCoords or (ConfigPeage.Points[1] and ConfigPeage.Points[1].barrierCoords) or vector3(0.0, 0.0, 0.0)

    for _, job in ipairs(ConfigPeage.TabletNotifyJobs) do
        exports['PRLF_discordRPC']:AddDispatch({
            job         = job,
            priority    = "medium",
            title       = "Barrière de péage forcée",
            description = description,
            code        = "10-70",
            location = {
                label  = label or "Péage",
                coords = coords,
            },
            time = 300,
        })
    end
end

RegisterServerEvent('peage:pay')
AddEventHandler('peage:pay', function(index, plate)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local point = ConfigPeage.Points[index]
    if not point then return end

    -- Sécurité : vérifie que le joueur est bien à proximité du point annoncé
    -- (empêche de déclencher l'event depuis n'importe où).
    local ped = GetPlayerPed(src)
    local pedCoords = GetEntityCoords(ped)
    if #(pedCoords - point.coords) > ConfigPeage.InteractDistance + 2.0 then
        return
    end

    if IsExempt(xPlayer) then
        TriggerClientEvent('peage:notify', src, "Vous êtes exempté de péage.", "BLEU")
        TriggerClientEvent('peage:openBarrier', -1, index)
        return
    end

    if xPlayer.getAccount('bank').money < ConfigPeage.Price then
        TriggerClientEvent('peage:notify', src, "Fonds insuffisants sur votre compte en banque.", "BLEU")
        return
    end

    xPlayer.removeAccountMoney('bank', ConfigPeage.Price)

    -- La barrière se lève pour tout le monde présent au même point (comme un
    -- vrai péage : les véhicules derrière peuvent aussi passer pendant qu'elle
    -- est ouverte).
    TriggerClientEvent('peage:openBarrier', -1, index)

    print(("[peage] %s a payé le péage '%s' (%d€)"):format(xPlayer.identifier, point.label or ("#" .. index), ConfigPeage.Price))
end)

--------------------------------------------------------------------------------
--                COMMANDE STAFF : FORCER UNE BARRIÈRE
--------------------------------------------------------------------------------

RegisterCommand('forcerpeage', function(source, args)
    if source == 0 then return end -- pas depuis la console serveur
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local group = (xPlayer.getGroup and xPlayer.getGroup()) or xPlayer.group
    if not (ConfigPeage.StaffGroups and ConfigPeage.StaffGroups[group]) then return end

    local index = tonumber(args[1])
    if not index or not ConfigPeage.Points[index] then
        TriggerClientEvent('peage:notify', source, "Usage : /forcerpeage <numéro>", "BLEU")
        return
    end

    TriggerClientEvent('peage:openBarrier', -1, index)
    TriggerClientEvent('peage:notify', source, ("Barrière %d forcée."):format(index), "BLEU")
    print(("[peage] %s a forcé la barrière #%d"):format(xPlayer.identifier, index))

    NotifyPoliceViaTablet(nil, ConfigPeage.Points[index].label)
end, false)

--------------------------------------------------------------------------------
--                TOUCHE N (staff) : forcer la barrière la plus proche
--------------------------------------------------------------------------------

-- Limite le nombre de fois qu'un joueur peut forcer une barrière (touche N),
-- pour éviter le spam de notifications sur les tablettes.
local forceUsage = {} -- [identifier] = { count = n, resetAt = timestamp }

local function CanForce(identifier)
    local usage = forceUsage[identifier]
    local now = os.time()

    if not usage or now >= usage.resetAt then
        forceUsage[identifier] = { count = 1, resetAt = now + (ConfigPeage.ForceCooldownMinutes * 60) }
        return true
    end

    if usage.count < ConfigPeage.ForceMaxUses then
        usage.count = usage.count + 1
        return true
    end

    return false, usage.resetAt - now
end

RegisterServerEvent('peage:forceNearby')
AddEventHandler('peage:forceNearby', function(index, plate, vehCoords)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if not ConfigPeage.Points[index] then return end

    local allowed, remainingSeconds = CanForce(xPlayer.identifier)
    if not allowed then
        local minutesLeft = math.ceil(remainingSeconds / 60)
        TriggerClientEvent('peage:notify', src, ("Vous avez atteint la limite de forçages. Réessayez dans %d min."):format(minutesLeft), "BLEU")
        return
    end

    TriggerClientEvent('peage:openBarrier', -1, index)
    print(("[peage] %s a forcé la barrière #%d (touche N)"):format(xPlayer.identifier, index))

    NotifyPoliceViaTablet(plate, ConfigPeage.Points[index].label, vehCoords)
end)
