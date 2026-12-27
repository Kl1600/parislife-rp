local _ENV = PRLF_Core.Env("speedzones") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("speedzones") then return end

-- =====================================================================
--  PRLF_Core : limitations de vitesse par zone (serveur)
--
--  /limitezone create <vitesse> [nom]   commence une zone : place les points un par un
--                                       (E = point à ta position, X = retirer le dernier)
--  /limitezone point                    ajoute un point (comme E)
--  /limitezone undo                     retire le dernier point (comme X)
--  /limitezone save                     enregistre la zone (3 points minimum)
--  /limitezone cancel                   abandonne la zone en cours
--  /limitezone remove                   supprime la zone où tu te trouves
--  /limitezone list                     liste les zones
--  /limitezone show                     affiche / masque les zones (murs + carte)
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local Config = ConfigSpeedzones

local zones = {}            -- [id] = { id, name, speed, points = { {x,y,z}, ... } }

local function list()
    local t = {}
    for _, z in pairs(zones) do t[#t + 1] = z end
    table.sort(t, function(a, b) return a.id < b.id end)
    return t
end

local function sync(target)
    TriggerClientEvent('prlf_speedzones:sync', target or -1, list())
end

local function isAdmin(src)
    if src == 0 then return true end
    local xPlayer = ESX.GetPlayerFromId(src)
    local group = xPlayer and xPlayer.getGroup and xPlayer.getGroup()
    for _, g in ipairs(Config.AdminGroups) do
        if group == g then return true end
    end
    return false
end

local function reply(src, msg)
    if src == 0 then return print((msg:gsub('~%a~', ''))) end
    PRLF_Core.NotifyPlayer(src, msg, 'Circulation', 6000)
end

-- point dans un polygone (2D, méthode du rayon)
local function inside(points, x, y)
    local inPoly, j = false, #points
    for i = 1, #points do
        local xi, yi, xj, yj = points[i].x, points[i].y, points[j].x, points[j].y
        if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then inPoly = not inPoly end
        j = i
    end
    return inPoly
end

local function area(points)
    local a, j = 0.0, #points
    for i = 1, #points do
        a = a + (points[j].x + points[i].x) * (points[j].y - points[i].y)
        j = i
    end
    return math.abs(a / 2)
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_speedzones_poly` (
            `id`     INT          NOT NULL AUTO_INCREMENT,
            `name`   VARCHAR(60)  NOT NULL DEFAULT 'Zone',
            `speed`  INT          NOT NULL,
            `points` LONGTEXT     NOT NULL,
            PRIMARY KEY (`id`)
        )
    ]])

    for _, r in ipairs(MySQL.query.await('SELECT * FROM `prlf_speedzones_poly`') or {}) do
        local pts = json.decode(r.points or '[]') or {}
        if #pts >= 3 then zones[r.id] = { id = r.id, name = r.name, speed = r.speed, points = pts } end
    end

    print(('[prlf_speedzones] %d zone(s) chargée(s) (aucune limite hors zone)'):format(#list()))
    sync()
end)

RegisterNetEvent('prlf_speedzones:request', function() sync(source) end)

-- Enregistrement d'une zone dessinée par un admin
RegisterNetEvent('prlf_speedzones:save', function(data)
    local src = source
    if not isAdmin(src) then return end
    local speed = math.floor(tonumber(data and data.speed) or 0)
    local name = tostring(data and data.name or ''):sub(1, 60)
    local pts = {}
    for _, p in ipairs(type(data) == 'table' and data.points or {}) do
        local x, y, z = tonumber(p.x), tonumber(p.y), tonumber(p.z)
        if x and y and z then pts[#pts + 1] = { x = x, y = y, z = z } end
    end
    if speed < 10 or speed > 400 then return reply(src, "~r~Vitesse invalide (10 à 400 km/h).") end
    if #pts < 3 or #pts > 200 then return reply(src, "~r~Il faut entre 3 et 200 points.") end
    if name == '' then name = ('Zone %d km/h'):format(speed) end

    local id = MySQL.insert.await('INSERT INTO `prlf_speedzones_poly` (`name`, `speed`, `points`) VALUES (?, ?, ?)',
        { name, speed, json.encode(pts) })
    if not id then return reply(src, "~r~Erreur lors de l'enregistrement.") end
    zones[id] = { id = id, name = name, speed = speed, points = pts }
    sync()
    TriggerClientEvent('prlf_speedzones:editDone', src)
    reply(src, ("Zone ~g~#%d~s~ enregistrée : ~b~%s~s~, %d km/h, %d points."):format(id, name, speed, #pts))
end)

RegisterCommand('limitezone', function(src, args)
    if not isAdmin(src) then return reply(src, "~r~Vous n'avez pas la permission.") end
    local action = (args[1] or ''):lower()

    if action == 'create' or action == 'add' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        local speed = tonumber(args[2])
        if not speed or speed < 10 or speed > 400 then
            return reply(src, "Usage : ~b~/limitezone create <vitesse> [nom]~s~\nEx. ~b~/limitezone create 110 Centre-ville")
        end
        local name = table.concat(args, ' ', 3)
        TriggerClientEvent('prlf_speedzones:editStart', src, math.floor(speed), name)
        return

    elseif action == 'point' or action == 'undo' or action == 'save' or action == 'cancel' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        TriggerClientEvent('prlf_speedzones:edit', src, action)
        return

    elseif action == 'remove' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        local c = GetEntityCoords(GetPlayerPed(src))
        local best, bestArea
        for _, z in pairs(zones) do
            if inside(z.points, c.x, c.y) then
                local a = area(z.points)
                if not best or a < bestArea then best, bestArea = z, a end
            end
        end
        if not best then return reply(src, "~r~Tu n'es dans aucune zone.") end
        MySQL.update.await('DELETE FROM `prlf_speedzones_poly` WHERE `id` = ?', { best.id })
        zones[best.id] = nil
        sync()
        return reply(src, ("Zone ~r~#%d~s~ (%s) supprimée."):format(best.id, best.name))

    elseif action == 'list' then
        local t = list()
        if #t == 0 then return reply(src, "Aucune zone. Hors zone : ~b~aucune limite~s~.") end
        local lines = {}
        for _, z in ipairs(t) do lines[#lines + 1] = ('~b~#%d~s~ %s : %d km/h (%d points)'):format(z.id, z.name, z.speed, #z.points) end
        return reply(src, "Hors zone : ~b~aucune limite~s~\n" .. table.concat(lines, '\n'))

    elseif action == 'show' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        TriggerClientEvent('prlf_speedzones:toggleShow', src)
        return
    end

    reply(src, "Commandes :\n~b~/limitezone create <vitesse> [nom]~s~\n~b~/limitezone save~s~ / ~b~cancel~s~ / ~b~undo~s~\n~b~/limitezone remove~s~\n~b~/limitezone list~s~\n~b~/limitezone show~s~")
end, false)
