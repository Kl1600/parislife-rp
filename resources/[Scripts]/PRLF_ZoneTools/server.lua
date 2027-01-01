-- =====================================================================
--  PRLF_ZoneTools : création de zones safe en jeu
--
--  /zonesafe              ajoute un point à ta position (il en faut 4)
--                         au 4e point, la zone est créée et enregistrée
--  /zonesafe annuler      efface les points en cours
--  /zonesafe liste        liste les zones créées avec la commande
--  /zonesafe supprimer N  supprime la zone numéro N
--
--  Les zones sont enregistrées en base (table prlf_zonesafe) et ajoutées
--  au script PRLF_ZoneSafe au démarrage (fichier Unlocked/zones_custom.lua).
-- =====================================================================

-- Grades wolf-admin autorisés (f = Fondateur, gs = G.S). Ajouter un grade ici pour l'autoriser.
local ALLOWED_GROUPS = { f = true, gs = true }

local POINTS_NEEDED   = 4
local HEIGHT_BELOW    = 3.0   -- mètres sous le point le plus bas
local HEIGHT_ABOVE    = 15.0  -- mètres au-dessus du point le plus haut
local ZONE_RESOURCE   = 'PRLF_ZoneSafe'

local pending = {}  -- [src] = { {x,y,z}, ... }

local function notify(src, msg)
    if src == 0 then print('[ZoneSafe] ' .. msg:gsub('~.~', '')) return end
    TriggerClientEvent('esx:showNotification', src, msg)
end

local function canUse(src)
    if src == 0 then return true end
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    return ok and group ~= nil and ALLOWED_GROUPS[group] == true
end

-- ------------------------------------------------------------------ base de données
local function publish(rows)
    local list = {}
    for _, r in ipairs(rows or {}) do
        local ok, pts = pcall(json.decode, r.points)
        if ok and type(pts) == 'table' and #pts >= 3 then
            list[#list + 1] = { id = r.id, name = r.name, points = pts, minZ = r.minZ, maxZ = r.maxZ }
        end
    end
    GlobalState.prlfZoneSafe = list
    return list
end

local function loadZones()
    return publish(MySQL.query.await('SELECT id, name, points, minZ, maxZ FROM prlf_zonesafe ORDER BY id'))
end

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS prlf_zonesafe (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(64) NOT NULL,
            points LONGTEXT NOT NULL,
            minZ FLOAT NOT NULL,
            maxZ FLOAT NOT NULL,
            created_by VARCHAR(100) NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    local list = loadZones()
    print(('[ZoneSafe] %d zone(s) safe créée(s) en jeu chargée(s).'):format(#list))
end)

-- ------------------------------------------------------------------ appliquer (redémarre PRLF_ZoneSafe)
local function applyZones(src)
    loadZones()
    if IsPrincipalAceAllowed('resource.' .. GetCurrentResourceName(), 'command.restart') then
        SetTimeout(1000, function() ExecuteCommand('restart ' .. ZONE_RESOURCE) end)
        notify(src, '~g~Zones safe mises à jour pour tout le monde.')
    else
        notify(src, '~o~Zone enregistrée. Elle sera active après : restart ' .. ZONE_RESOURCE)
        print(('[ZoneSafe] Pour appliquer automatiquement, ajouter dans server.cfg : add_ace resource.%s command.restart allow')
            :format(GetCurrentResourceName()))
    end
end

-- ------------------------------------------------------------------ commande
RegisterCommand('zonesafe', function(src, args)
    if not canUse(src) then
        notify(src, '~r~Tu n\'as pas la permission de créer des zones safe.')
        return
    end
    local action = args[1] and args[1]:lower() or nil

    if action == 'annuler' then
        pending[src] = nil
        TriggerClientEvent('prlf_zonetools:points', src, {})
        notify(src, '~y~Points de la zone en cours effacés.')
        return
    end

    if action == 'liste' then
        local list = loadZones()
        if #list == 0 then notify(src, 'Aucune zone safe créée avec la commande.') return end
        for _, z in ipairs(list) do
            local p = z.points[1]
            notify(src, ('Zone ~b~%d~s~ : %s (%.0f, %.0f)'):format(z.id, z.name, p.x, p.y))
        end
        return
    end

    if action == 'supprimer' then
        local id = tonumber(args[2])
        if not id then notify(src, '~r~Utilisation : /zonesafe supprimer <numéro> (voir /zonesafe liste)') return end
        local affected = MySQL.update.await('DELETE FROM prlf_zonesafe WHERE id = ?', { id })
        if affected and affected > 0 then
            notify(src, ('~g~Zone %d supprimée.'):format(id))
            applyZones(src)
        else
            notify(src, ('~r~Aucune zone numéro %d.'):format(id))
        end
        return
    end

    if src == 0 then
        print('[ZoneSafe] Les points se placent en jeu (position du joueur).')
        return
    end

    -- ajouter un point à la position du joueur
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local c = GetEntityCoords(ped)
    pending[src] = pending[src] or {}
    local pts = pending[src]
    pts[#pts + 1] = { x = c.x + 0.0, y = c.y + 0.0, z = c.z + 0.0 }
    TriggerClientEvent('prlf_zonetools:points', src, pts)

    if #pts < POINTS_NEEDED then
        notify(src, ('~b~Point %d/%d~s~ placé. Va au point suivant et refais /zonesafe.'):format(#pts, POINTS_NEEDED))
        return
    end

    -- 4e point : créer la zone
    local minZ, maxZ = math.huge, -math.huge
    local flat = {}
    for i, p in ipairs(pts) do
        if p.z < minZ then minZ = p.z end
        if p.z > maxZ then maxZ = p.z end
        flat[i] = { x = p.x, y = p.y }
    end
    minZ, maxZ = minZ - HEIGHT_BELOW, maxZ + HEIGHT_ABOVE

    local name = args[1] and table.concat(args, ' ') or ('Zone safe ' .. os.date('%d/%m %H:%M'))
    local id = MySQL.insert.await('INSERT INTO prlf_zonesafe (name, points, minZ, maxZ, created_by) VALUES (?, ?, ?, ?, ?)',
        { name:sub(1, 64), json.encode(flat), minZ, maxZ, GetPlayerName(src) })
    pending[src] = nil
    TriggerClientEvent('prlf_zonetools:points', src, {})

    if not id then
        notify(src, '~r~Erreur : la zone n\'a pas pu être enregistrée.')
        return
    end
    notify(src, ('~g~Zone safe %d créée~s~ (%s).'):format(id, name))
    print(('[ZoneSafe] Zone %d « %s » créée par %s'):format(id, name, GetPlayerName(src)))
    applyZones(src)
end, false)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)
