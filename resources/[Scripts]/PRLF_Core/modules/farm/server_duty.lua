local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =====================================================================
--  ParislifeRP : prise de service obligatoire (métiers de farm)
--  L'état est gardé dans le state bag du joueur : prlfFarmDuty = nom du job (ou false)
--  Sans service : pas de récolte / traitement / vente, pas de sacs de billets,
--  pas d'annonce, pas de facture, pas de mission.
-- =====================================================================

local ESX = exports['es_extended']:getSharedObject()

function IsFarmOnDuty(src, jobName)
    local duty = Player(src).state.prlfFarmDuty
    return duty ~= nil and duty ~= false and (jobName == nil or duty == jobName)
end

local function setDuty(src, jobName)
    Player(src).state:set('prlfFarmDuty', jobName or false, true)
end

lib.callback.register('prlf_farm:setDuty', function(src, state)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job or not Config.Jobs[xPlayer.job.name] then return false end

    local jobName = xPlayer.job.name
    if state then
        if not IsFarmOnDuty(src, jobName) then
            setDuty(src, jobName)
            PRLF_Core.NotifyPlayer(src, "Vous avez ~g~pris votre service~s~.")
        end
        return true
    end

    if IsFarmOnDuty(src) then
        setDuty(src, false)
        PRLF_Core.NotifyPlayer(src, "Vous avez ~r~terminé votre service~s~.")
    end
    return false
end)

-- Changement de métier : fin de service automatique
AddEventHandler('esx:setJob', function(src, job, lastJob)
    if not job or not lastJob or job.name ~= lastJob.name then
        if IsFarmOnDuty(src) then setDuty(src, false) end
    end
end)

-- Au chargement du personnage : hors service
AddEventHandler('esx:playerLoaded', function(src)
    setDuty(src, false)
end)
