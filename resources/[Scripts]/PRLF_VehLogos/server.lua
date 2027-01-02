-- =====================================================================
--  PRLF_VehLogos (serveur) : logos posés sur les véhicules, rangés par plaque.
--  Outil TEMPORAIRE : voir fxmanifest.lua pour le supprimer.
-- =====================================================================

local logosByPlate = {}   -- [plaque] = { { id, logo, ox, oy, oz, yaw, size, mirror }, ... }
local validLogo = {}
for _, l in ipairs(Config.Logos) do validLogo[l.name] = true end

local function cleanPlate(p)
    return (tostring(p or ''):gsub('^%s+', ''):gsub('%s+$', ''):upper())
end

local function publish()
    GlobalState.prlfVehLogos = logosByPlate
end

local function isStaff(src)
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    if not ok or type(group) ~= 'string' or group == '' or group == 'user' then return false end
    if Config.Groups then return Config.Groups[group] == true end
    return true
end

local function num(v, min, max, def)
    v = tonumber(v)
    if not v or v ~= v then return def end
    if v < min then return min elseif v > max then return max end
    return v
end

local function load()
    local rows = MySQL.query.await('SELECT `id`, `plate`, `logo`, `data` FROM `prlf_vehlogos`') or {}
    logosByPlate = {}
    for _, r in ipairs(rows) do
        local d = json.decode(r.data or '{}') or {}
        local plate = cleanPlate(r.plate)
        logosByPlate[plate] = logosByPlate[plate] or {}
        table.insert(logosByPlate[plate], {
            id = r.id, logo = r.logo,
            ox = d.ox or 0.0, oy = d.oy or 0.0, oz = d.oz or 0.0,
            yaw = d.yaw or 0.0, pitch = d.pitch or 90.0, roll = d.roll or 0.0, size = d.size or 0.6, mirror = d.mirror == true,
        })
    end
    publish()
    print(('[VehLogos] %d logo(s) chargé(s)'):format(#rows))
end

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `prlf_vehlogos` (
        `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
        `plate` VARCHAR(16) NOT NULL,
        `logo` VARCHAR(40) NOT NULL,
        `data` VARCHAR(255) NOT NULL,
        `created_by` VARCHAR(100) NOT NULL DEFAULT '',
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_plate` (`plate`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
    load()
end)

local function cleanData(l)
    return {
        ox = num(l.ox, -4.0, 4.0, 0.0), oy = num(l.oy, -8.0, 8.0, 0.0), oz = num(l.oz, -2.0, 3.0, 0.0),
        yaw = num(l.yaw, -720.0, 720.0, 0.0), pitch = num(l.pitch, -360.0, 360.0, 90.0), roll = num(l.roll, -360.0, 360.0, 0.0),
        size = num(l.size, 0.1, 3.0, 0.6), mirror = l.mirror == true,
    }
end

lib.callback.register('prlf_vehlogos:canUse', function(src)
    return isStaff(src)
end)

-- pose d'un ou plusieurs logos (plusieurs = les deux côtés d'un coup)
lib.callback.register('prlf_vehlogos:add', function(src, plate, list)
    if not isStaff(src) then return false, 'Réservé au staff.' end
    plate = cleanPlate(plate)
    if plate == '' or #plate > 16 or type(list) ~= 'table' or #list == 0 or #list > 2 then
        return false, 'Données invalides.'
    end
    local current = logosByPlate[plate] or {}
    if #current + #list > Config.MaxPerVehicle then
        return false, ('Maximum %d logos par véhicule.'):format(Config.MaxPerVehicle)
    end

    for _, l in ipairs(list) do
        if type(l) ~= 'table' or not validLogo[l.logo] then return false, 'Logo inconnu.' end
    end

    local name = GetPlayerName(src) or '?'
    for _, l in ipairs(list) do
        local d = cleanData(l)
        local id = MySQL.insert.await('INSERT INTO `prlf_vehlogos` (`plate`, `logo`, `data`, `created_by`) VALUES (?, ?, ?, ?)',
            { plate, l.logo, json.encode(d), name })
        if id then
            d.id, d.logo = id, l.logo
            current[#current + 1] = d
        end
    end
    logosByPlate[plate] = current
    publish()
    print(('[VehLogos] %s a posé %d logo(s) sur %s'):format(name, #list, plate))
    return true
end)

lib.callback.register('prlf_vehlogos:remove', function(src, plate, id)
    if not isStaff(src) then return false, 'Réservé au staff.' end
    plate = cleanPlate(plate)
    local current = logosByPlate[plate]
    if not current then return false, 'Aucun logo sur ce véhicule.' end

    if id == 'all' then
        MySQL.update.await('DELETE FROM `prlf_vehlogos` WHERE `plate` = ?', { plate })
        logosByPlate[plate] = nil
    else
        id = tonumber(id)
        for i, l in ipairs(current) do
            if l.id == id then
                MySQL.update.await('DELETE FROM `prlf_vehlogos` WHERE `id` = ?', { id })
                table.remove(current, i)
                break
            end
        end
        if #current == 0 then logosByPlate[plate] = nil end
    end
    publish()
    print(('[VehLogos] %s a retiré un logo de %s'):format(GetPlayerName(src) or '?', plate))
    return true
end)

-- déplacement / modification d'un logo déjà posé
lib.callback.register('prlf_vehlogos:update', function(src, plate, id, l)
    if not isStaff(src) then return false, 'Réservé au staff.' end
    plate = cleanPlate(plate)
    id = tonumber(id)
    if type(l) ~= 'table' then return false, 'Données invalides.' end
    for _, cur in ipairs(logosByPlate[plate] or {}) do
        if cur.id == id then
            local d = cleanData(l)
            MySQL.update.await('UPDATE `prlf_vehlogos` SET `data` = ? WHERE `id` = ?', { json.encode(d), id })
            for k, v in pairs(d) do cur[k] = v end
            publish()
            return true
        end
    end
    return false, 'Logo introuvable.'
end)
