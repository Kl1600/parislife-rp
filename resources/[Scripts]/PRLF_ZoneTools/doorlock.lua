-- =====================================================================
--  PRLF_ZoneTools : création de portes (ox_doorlock) depuis le menu staff
--
--  ox_doorlock réserve /doorlock à la permission « command.doorlock ».
--  Quand un staff autorisé clique sur « Portes (doorlock) » dans Outils staff,
--  on lui donne cette permission pour sa session seulement (retirée à sa
--  déconnexion), puis on ouvre l'outil de création d'ox_doorlock.
--
--  À mettre une fois dans server.cfg :
--      add_ace resource.PRLF_ZoneTools command.add_ace allow
--      add_ace resource.PRLF_ZoneTools command.remove_ace allow
-- =====================================================================

-- Grades wolf-admin autorisés à créer / modifier des portes (f = Fondateur, gs = G.S).
local DOORLOCK_GROUPS = { f = true, gs = true }

local granted = {}  -- [src] = principal (identifier.license:xxx) à qui on a donné la permission

local function notify(src, msg)
    TriggerClientEvent('esx:showNotification', src, msg)
end

local function staffGroup(src)
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    return ok and group or nil
end

local function licenseOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id end
    end
    return nil
end

local function canManageAces()
    local res = 'resource.' .. GetCurrentResourceName()
    return IsPrincipalAceAllowed(res, 'command.add_ace') and IsPrincipalAceAllowed(res, 'command.remove_ace')
end

RegisterNetEvent('prlf_doorlock:open', function()
    local src = source
    if GetResourceState('ox_doorlock') ~= 'started' then
        notify(src, '~r~Le script des portes (ox_doorlock) n\'est pas démarré.')
        return
    end

    -- déjà autorisé (ex. admin ESX) : on ouvre directement
    if IsPlayerAceAllowed(src, 'command.doorlock') then
        TriggerClientEvent('prlf_doorlock:openMenu', src)
        return
    end

    if not DOORLOCK_GROUPS[staffGroup(src) or ''] then
        notify(src, '~r~Ton grade ne permet pas de créer des portes.')
        return
    end

    if not canManageAces() then
        notify(src, '~o~Outil pas encore activé : il manque une ligne dans le server.cfg (voir la console).')
        print(('[Doorlock] Ajouter dans server.cfg : add_ace resource.%s command.add_ace allow  et  add_ace resource.%s command.remove_ace allow')
            :format(GetCurrentResourceName(), GetCurrentResourceName()))
        return
    end

    local license = licenseOf(src)
    if not license then
        notify(src, '~r~Licence introuvable, impossible d\'ouvrir l\'outil.')
        return
    end

    local principal = 'identifier.' .. license
    ExecuteCommand(('add_ace %s command.doorlock allow'):format(principal))
    granted[src] = principal
    print(('[Doorlock] Accès création de portes donné à %s pour sa session'):format(GetPlayerName(src)))
    SetTimeout(250, function()
        TriggerClientEvent('prlf_doorlock:openMenu', src)
    end)
end)

AddEventHandler('playerDropped', function()
    local src = source
    local principal = granted[src]
    if principal then
        granted[src] = nil
        ExecuteCommand(('remove_ace %s command.doorlock allow'):format(principal))
    end
end)

-- sécurité : si la ressource s'arrête, on retire toutes les permissions données
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, principal in pairs(granted) do
        ExecuteCommand(('remove_ace %s command.doorlock allow'):format(principal))
    end
    granted = {}
end)
