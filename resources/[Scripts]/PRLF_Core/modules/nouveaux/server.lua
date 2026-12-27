local _ENV = PRLF_Core.Env("nouveaux") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("nouveaux") then return end

-- =====================================================================
--  PRLF_Core : « Nouveau Parisien » (serveur)
--  Temps de jeu lu dans prlf_player_activity (module « retour »), compté ensuite chaque minute.
--  Le statut est partagé avec les autres joueurs (state bag « prlfNewbie »).
-- =====================================================================
local Config = ConfigNouveaux
local ESX = exports['es_extended']:getSharedObject()
local newbies = {} -- [src] = minutes déjà jouées

local function playedMinutes(identifier)
    local ok, v = pcall(MySQL.scalar.await, 'SELECT `play_min` FROM `prlf_player_activity` WHERE `identifier` = ?', { identifier })
    return ok and tonumber(v) or 0
end

local function setStatus(src, minutes)
    local left = (Config.Minutes or 60) - minutes
    if left > 0 then
        newbies[src] = minutes
        Player(src).state:set('prlfNewbie', { left = left }, true)
    else
        newbies[src] = nil
        Player(src).state:set('prlfNewbie', nil, true)
    end
end

AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    src = tonumber(src)
    xPlayer = xPlayer or ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    -- laisse le module « retour » créer la fiche d'un tout nouveau joueur
    SetTimeout(3000, function()
        if GetPlayerName(src) then setStatus(src, playedMinutes(xPlayer.identifier)) end
    end)
end)

-- chaque minute de jeu compte ; le statut disparaît tout seul au bout de l'heure
CreateThread(function()
    while true do
        Wait(60000)
        for src, minutes in pairs(newbies) do
            if GetPlayerName(src) then setStatus(src, minutes + 1) else newbies[src] = nil end
        end
    end
end)

AddEventHandler('playerDropped', function() newbies[source] = nil end)

-- redémarrage de la ressource : on reprend les joueurs déjà connectés
CreateThread(function()
    Wait(5000)
    for _, x in pairs(ESX.GetExtendedPlayers()) do setStatus(x.source, playedMinutes(x.identifier)) end
end)
