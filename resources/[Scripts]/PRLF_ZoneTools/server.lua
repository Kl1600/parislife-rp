-- =====================================================================
--  PRLF_ZoneTools : création de zones safe en jeu
--
--  Menu staff > Outils staff > Zones safe :
--      placer 4 points, nommer la zone, liste de toutes les zones
--      (celles de la config PRLF_ZoneSafe et celles créées en jeu)
--
--  Commande (raccourci) :
--  /zonesafe              ajoute un point à ta position (il en faut 4)
--                         au 4e point, la zone est créée (/zonesafe <nom> pour la nommer)
--  /zonesafe annuler      efface les points en cours
--  /zonesafe liste        liste les zones créées en jeu
--  /zonesafe supprimer N  supprime la zone numéro N
--
--  Les zones créées en jeu sont enregistrées en base (table prlf_zonesafe)
--  et ajoutées à PRLF_ZoneSafe au démarrage (fichier Unlocked/zones_custom.lua).
-- =====================================================================

-- Grades wolf-admin autorisés à créer / supprimer (f = Fondateur, gs = G.S). Ajouter un grade ici pour l'autoriser.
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

local function staffGroup(src)
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    return ok and group or nil
end

local function canUse(src)
    if src == 0 then return true end
    return ALLOWED_GROUPS[staffGroup(src) or ''] == true
end

local function canView(src)
    local g = staffGroup(src)
    return g ~= nil and g ~= 'user' and g ~= 'mtnoir'
end

-- ------------------------------------------------------------------ base de données
local customZones = {}

local function publish(rows)
    local list = {}
    for _, r in ipairs(rows or {}) do
        local ok, pts = pcall(json.decode, r.points)
        if ok and type(pts) == 'table' and #pts >= 3 then
            list[#list + 1] = { id = r.id, name = r.name, points = pts, minZ = r.minZ, maxZ = r.maxZ }
        end
    end
    customZones = list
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

-- ------------------------------------------------------------------ zones de la config PRLF_ZoneSafe (lecture seule)
local function readConfigZones()
    local src = LoadResourceFile(ZONE_RESOURCE, 'Unlocked/config.lua')
    if not src then return {} end
    local env = setmetatable({}, { __index = _G })
    local chunk = load(src, '@' .. ZONE_RESOURCE .. '/config', 't', env)
    if not chunk or not pcall(chunk) or type(env.Config) ~= 'table' then return {} end

    local list = {}
    for name, def in pairs(env.Config.PolyZone or {}) do
        local zone = def.Zones and def.Zones[1]
        local coords = zone and zone.Coords
        if type(coords) == 'table' and #coords >= 3 then
            local pts, cx, cy = {}, 0.0, 0.0
            for i, c in ipairs(coords) do
                pts[i] = { x = c.x + 0.0, y = c.y + 0.0 }
                cx, cy = cx + c.x, cy + c.y
            end
            list[#list + 1] = {
                source = 'config', name = name, points = pts,
                center = { x = cx / #coords, y = cy / #coords, z = (zone.minZ or 30.0) + 1.0 },
                minZ = zone.minZ, maxZ = zone.maxZ,
            }
        end
    end
    for name, def in pairs(env.Config.RadiusZone or {}) do
        if def.x and def.y then
            list[#list + 1] = {
                source = 'config', name = name, radius = def.radius,
                center = { x = def.x + 0.0, y = def.y + 0.0, z = (def.z or 30.0) + 0.0 },
            }
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

local function buildList()
    local list = {}
    for _, z in ipairs(customZones) do
        local cx, cy = 0.0, 0.0
        for _, p in ipairs(z.points) do cx, cy = cx + p.x, cy + p.y end
        list[#list + 1] = {
            source = 'custom', id = z.id, name = z.name, points = z.points,
            center = { x = cx / #z.points, y = cy / #z.points, z = (z.minZ or 30.0) + HEIGHT_BELOW },
            minZ = z.minZ, maxZ = z.maxZ,
        }
    end
    for _, z in ipairs(readConfigZones()) do list[#list + 1] = z end
    return list
end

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

-- ------------------------------------------------------------------ actions (menu et commande)
local function addPoint(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local pts = pending[src] or {}
    if #pts >= POINTS_NEEDED then
        notify(src, ('~o~Les %d points sont placés : nomme la zone pour la créer, ou annule.'):format(POINTS_NEEDED))
        return pts, false
    end
    local c = GetEntityCoords(ped)
    pts[#pts + 1] = { x = c.x + 0.0, y = c.y + 0.0, z = c.z + 0.0 }
    pending[src] = pts
    TriggerClientEvent('prlf_zonetools:points', src, pts)
    return pts, true
end

local function cancelPoints(src)
    pending[src] = nil
    TriggerClientEvent('prlf_zonetools:points', src, {})
end

local function createZone(src, name)
    local pts = pending[src]
    if not pts or #pts < POINTS_NEEDED then
        notify(src, ('~r~Il faut %d points pour créer une zone.'):format(POINTS_NEEDED))
        return
    end
    name = type(name) == 'string' and name:gsub('^%s+', ''):gsub('%s+$', '') or ''
    if name == '' then name = 'Zone safe ' .. os.date('%d/%m %H:%M') end

    local minZ, maxZ = math.huge, -math.huge
    local flat = {}
    for i, p in ipairs(pts) do
        if p.z < minZ then minZ = p.z end
        if p.z > maxZ then maxZ = p.z end
        flat[i] = { x = p.x, y = p.y }
    end
    minZ, maxZ = minZ - HEIGHT_BELOW, maxZ + HEIGHT_ABOVE

    local id = MySQL.insert.await('INSERT INTO prlf_zonesafe (name, points, minZ, maxZ, created_by) VALUES (?, ?, ?, ?, ?)',
        { name:sub(1, 64), json.encode(flat), minZ, maxZ, GetPlayerName(src) })
    cancelPoints(src)
    if not id then
        notify(src, '~r~Erreur : la zone n\'a pas pu être enregistrée.')
        return
    end
    notify(src, ('~g~Zone safe %d créée~s~ (%s).'):format(id, name))
    print(('[ZoneSafe] Zone %d « %s » créée par %s'):format(id, name, GetPlayerName(src)))
    applyZones(src)
end

local function deleteZone(src, id)
    id = tonumber(id)
    if not id then return false end
    local affected = MySQL.update.await('DELETE FROM prlf_zonesafe WHERE id = ?', { id })
    if affected and affected > 0 then
        notify(src, ('~g~Zone %d supprimée.'):format(id))
        print(('[ZoneSafe] Zone %d supprimée par %s'):format(id, src == 0 and 'console' or GetPlayerName(src)))
        applyZones(src)
        return true
    end
    notify(src, ('~r~Aucune zone numéro %d (les zones de la config ne se suppriment pas ici).'):format(id))
    return false
end

-- ------------------------------------------------------------------ événements du menu staff (wolf-admin)
RegisterNetEvent('prlf_zonetools:requestList', function()
    local src = source
    if not canView(src) then return end
    TriggerClientEvent('prlf_zonetools:list', src, buildList(), canUse(src), pending[src] or {})
end)

RegisterNetEvent('prlf_zonetools:addPoint', function()
    local src = source
    if not canUse(src) then notify(src, '~r~Ton grade ne permet pas de créer des zones safe.') return end
    local pts, added = addPoint(src)
    if pts and added then notify(src, ('~b~Point %d/%d~s~ placé.'):format(#pts, POINTS_NEEDED)) end
end)

RegisterNetEvent('prlf_zonetools:cancel', function()
    cancelPoints(source)
end)

RegisterNetEvent('prlf_zonetools:create', function(name)
    local src = source
    if not canUse(src) then notify(src, '~r~Ton grade ne permet pas de créer des zones safe.') return end
    createZone(src, name)
    TriggerClientEvent('prlf_zonetools:list', src, buildList(), true, {})
end)

RegisterNetEvent('prlf_zonetools:delete', function(id)
    local src = source
    if not canUse(src) then notify(src, '~r~Ton grade ne permet pas de supprimer des zones safe.') return end
    deleteZone(src, id)
    TriggerClientEvent('prlf_zonetools:list', src, buildList(), true, pending[src] or {})
end)

-- ------------------------------------------------------------------ commande (raccourci)
RegisterCommand('zonesafe', function(src, args)
    if not canUse(src) then
        notify(src, '~r~Tu n\'as pas la permission de créer des zones safe.')
        return
    end
    local action = args[1] and args[1]:lower() or nil

    if action == 'annuler' then
        cancelPoints(src)
        notify(src, '~y~Points de la zone en cours effacés.')
        return
    end

    if action == 'liste' then
        if #customZones == 0 then notify(src, 'Aucune zone safe créée en jeu.') return end
        for _, z in ipairs(customZones) do
            local p = z.points[1]
            notify(src, ('Zone ~b~%d~s~ : %s (%.0f, %.0f)'):format(z.id, z.name, p.x, p.y))
        end
        return
    end

    if action == 'supprimer' then
        if not tonumber(args[2]) then notify(src, '~r~Utilisation : /zonesafe supprimer <numéro> (voir /zonesafe liste)') return end
        deleteZone(src, args[2])
        return
    end

    if src == 0 then
        print('[ZoneSafe] Les points se placent en jeu (position du joueur).')
        return
    end

    local pts = addPoint(src)
    if not pts then return end
    if #pts < POINTS_NEEDED then
        notify(src, ('~b~Point %d/%d~s~ placé. Va au point suivant et refais /zonesafe.'):format(#pts, POINTS_NEEDED))
        return
    end
    createZone(src, args[1] and table.concat(args, ' ') or nil)
end, false)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)
