-- =====================================================================
--  PRLF_AntiProps : bloque côté serveur (OneSync) les objets interdits
--  et le spam d'objets, avant qu'ils n'apparaissent chez les joueurs.
-- =====================================================================
AntiProps.Webhook = GetConvar('prlf_antiprops_webhook', '')

local blocked = {}
for _, m in ipairs(AntiProps.Blacklist) do
    blocked[type(m) == 'number' and m or GetHashKey(m)] = true
end

local spam = {}       -- [src] = { count, since }
local alerted = {}    -- [src] = true (une seule alerte / expulsion par joueur)

local function playerLabel(src)
    local lic = GetPlayerIdentifierByType(src, 'license') or '?'
    local discord = GetPlayerIdentifierByType(src, 'discord') or '?'
    return ('%s (ID %s | %s | %s)'):format(GetPlayerName(src) or '?', src, lic, discord)
end

local function alert(msg)
    print('^1[PRLF_AntiProps]^7 ' .. msg)
    if AntiProps.Webhook ~= '' then
        PerformHttpRequest(AntiProps.Webhook, function() end, 'POST',
            json.encode({ username = 'Anti-Props', content = msg }), { ['Content-Type'] = 'application/json' })
    end
end

AddEventHandler('entityCreating', function(entity)
    if GetEntityType(entity) ~= 3 then return end -- objets uniquement
    local owner = NetworkGetEntityOwner(entity)
    local model = GetEntityModel(entity)

    -- objet interdit
    if blocked[model] then
        CancelEvent()
        if owner and owner > 0 and not alerted[owner] then
            alerted[owner] = true
            alert(('Objet interdit (modèle %s) bloqué, créé par %s'):format(model, playerLabel(owner)))
            if AntiProps.KickOnBlacklist then
                SetTimeout(500, function() DropPlayer(owner, AntiProps.KickMessage) end)
            end
        end
        return
    end

    -- spam d'objets
    if owner and owner > 0 then
        local now = os.time()
        local s = spam[owner]
        if not s or now - s.since > AntiProps.SpamSeconds then
            s = { count = 0, since = now }
            spam[owner] = s
        end
        s.count = s.count + 1
        if s.count > AntiProps.SpamMax then
            CancelEvent()
            if s.count == AntiProps.SpamMax + 1 then
                alert(('Spam d\'objets bloqué (%d+ en %ds, dernier modèle %s) : %s'):format(
                    AntiProps.SpamMax, AntiProps.SpamSeconds, model, playerLabel(owner)))
            end
        end
    end
end)

-- qui a fait apparaître chaque objet (pour /trouverprop)
local creators = {} -- [netId] = { src, name, license }
AddEventHandler('entityCreated', function(entity)
    if not DoesEntityExist(entity) or GetEntityType(entity) ~= 3 then return end
    local owner = NetworkGetEntityOwner(entity)
    if owner and owner > 0 then
        creators[NetworkGetNetworkIdFromEntity(entity)] = {
            src = owner, name = GetPlayerName(owner) or '?',
            license = GetPlayerIdentifierByType(owner, 'license') or '?',
        }
    end
end)
AddEventHandler('entityRemoved', function(entity)
    creators[NetworkGetNetworkIdFromEntity(entity)] = nil
end)

RegisterNetEvent('prlf_antiprops:find', function(netId, model, name, dist)
    local src = source
    if not IsPlayerAceAllowed(src, AntiProps.FindAce) then return end
    local lines = {}
    lines[#lines + 1] = ('Modèle : ~y~%s~s~ (hash %s)'):format(name or 'inconnu', tostring(model))
    if blocked[tonumber(model) or 0] then lines[#lines + 1] = '~r~Objet interdit (blacklist)~s~' end
    if netId then
        local c = creators[netId]
        if c then
            local online = GetPlayerName(c.src) and ' (connecté)' or ' (déconnecté)'
            lines[#lines + 1] = ('Créé par : ~o~%s~s~ ID %s%s'):format(c.name, c.src, online)
            lines[#lines + 1] = c.license
        else
            local owner = NetworkGetEntityOwner(NetworkGetEntityFromNetworkId(netId))
            lines[#lines + 1] = owner and owner > 0
                and ('Contrôlé par : ~o~%s~s~ ID %s (créateur inconnu)'):format(GetPlayerName(owner) or '?', owner)
                or 'Créateur inconnu'
        end
    else
        lines[#lines + 1] = 'Objet de la map (pas créé par un joueur)'
    end
    lines[#lines + 1] = ('Distance : %.1f m'):format(tonumber(dist) or 0)
    TriggerClientEvent('prlf_antiprops:found', src, table.concat(lines, '\n'))
end)

AddEventHandler('playerDropped', function()
    spam[source] = nil
    alerted[source] = nil
end)

-- /nettoyerprops : supprime les objets interdits encore présents sur la map
RegisterCommand('nettoyerprops', function(src)
    if src ~= 0 and not IsPlayerAceAllowed(src, AntiProps.CleanAce) then return end
    local n = 0
    for _, obj in ipairs(GetAllObjects()) do
        if DoesEntityExist(obj) and blocked[GetEntityModel(obj)] then
            DeleteEntity(obj)
            n = n + 1
        end
    end
    TriggerClientEvent('prlf_antiprops:clean', -1) -- objets locaux : chaque joueur nettoie chez lui
    local msg = ('%d objet(s) interdit(s) supprimé(s) côté serveur, nettoyage lancé chez tous les joueurs.'):format(n)
    if src == 0 then print('[PRLF_AntiProps] ' .. msg) else TriggerClientEvent('chat:addMessage', src, { args = { 'Anti-Props', msg } }) end
end, false)
