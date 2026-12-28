Core.RegisterAddon("coffrejob", "server")
local registeredStashes = {}
local coffresById = {}
local cachedCoffres
local DbCoffres = {} -- ParislifeRP : coffres créés en jeu (/coffres), chargés depuis prlf_coffres
local ConfigOverrides = {} -- ParislifeRP : coffres de la config déplacés / supprimés depuis le menu staff

local function normalizeCoords(coords)
    if type(coords) == 'vector3' then
        return vector3(coords.x, coords.y, coords.z)
    elseif type(coords) == 'table' then
        return vector3(coords.x or coords[1], coords.y or coords[2], coords.z or coords[3])
    elseif type(coords) == 'number' then
        return vector3(coords, 0.0, 0.0)
    end
end

local function makeSerializable(list)
    local serialized = {}
    for _, coffre in ipairs(list) do
        serialized[#serialized + 1] = {
            id = coffre.id,
            label = coffre.label,
            job = coffre.job,
            grades = coffre.grades,
            requireDuty = coffre.requireDuty,
            coords = { x = coffre.coords.x, y = coffre.coords.y, z = coffre.coords.z },
            radius = coffre.radius,
            slots = coffre.slots,
            weight = coffre.weight,
        }
    end
    return serialized
end

local function buildCoffres()
    local coffres = {}

    for index, coffre in ipairs(CoffresJob or {}) do
        local normalized = {
            id = coffre.id or ('coffre_' .. tostring(index)),
            label = coffre.label or coffre.id or ('coffre_' .. tostring(index)),
            job = coffre.job,
            grades = coffre.grades,
            requireDuty = coffre.requireDuty,
            coords = normalizeCoords(coffre.coords),
            radius = coffre.radius,
            slots = coffre.slots,
            weight = coffre.weight,
        }
        normalized.origin = 'config'

        -- ParislifeRP : coffre de la config déplacé ou supprimé depuis le menu staff
        local ov = ConfigOverrides[normalized.id]
        if ov then
            if ov.deleted then
                normalized.coords = nil
            elseif ov.x then
                normalized.coords = vector3(ov.x + 0.0, ov.y + 0.0, ov.z + 0.0)
            end
        end

        if normalized.coords then
            normalized.radius = normalized.radius or 2.0
            normalized.slots = normalized.slots or 50
            normalized.weight = normalized.weight or 500000

            coffres[#coffres + 1] = normalized

            if not normalized.job then
                print(('[PL-CoffreJob] Coffre "%s" has no job configured; players will not be able to access it.'):format(normalized.id))
            end
        end
    end

    -- ParislifeRP : coffres créés en jeu par le staff
    for _, c in ipairs(DbCoffres) do
        local minGrade = tonumber(c.min_grade) or 0
        coffres[#coffres + 1] = {
            id = c.id,
            label = c.label,
            job = c.job,
            grades = { min = minGrade },
            minGrade = minGrade,
            coords = vector3(c.x + 0.0, c.y + 0.0, c.z + 0.0),
            radius = 2.0,
            slots = 50,
            weight = 500000,
            origin = 'created',
        }
    end

    for index, coffre in ipairs(coffres) do
        if coffre.grades and #coffre.grades > 0 then
            local lookup = {}
            for _, grade in ipairs(coffre.grades) do
                if type(grade) == 'string' then
                    lookup[grade:lower()] = true
                else
                    lookup[grade] = true
                end
            end
            coffre._gradeLookup = lookup
        end

        if not coffre.coords then
            coffre.coords = vector3(0.0, 0.0, 0.0)
        end

        coffre.id = coffre.id or ('coffre_' .. tostring(index))
        coffre.label = coffre.label or coffre.id
        coffre.radius = coffre.radius or 2.0
        coffre.slots = coffre.slots or 50
        coffre.weight = coffre.weight or 500000
    end

    coffresById = {}
    for _, coffre in ipairs(coffres) do
        coffresById[coffre.id] = coffre
    end

    cachedCoffres = coffres
    TriggerClientEvent('ryze_coffrejob:client:updateCoffres', -1, makeSerializable(coffres))
end

local function getCoffres()
    if not cachedCoffres then
        buildCoffres()
    end
    return cachedCoffres
end

local function serializeCoffres()
    return makeSerializable(getCoffres())
end

local function coffreHasJob(coffre)
    if not coffre then return false end
    if type(coffre.job) == 'string' then
        return coffre.job ~= ''
    elseif type(coffre.job) == 'table' then
        return next(coffre.job) ~= nil
    end
    return false
end

local function minGradeFrom(grades)
    if grades == nil or grades == false then return nil end
    if type(grades) == 'number' then return grades end
    if type(grades) == 'table' then
        if grades.min ~= nil then return tonumber(grades.min) or 0 end
        local minv
        for _, v in pairs(grades) do
            if type(v) == 'number' then
                minv = (minv and math.min(minv, v)) or v
            end
        end
        return minv
    end
    return nil
end

local function registerCoffres()
    if Config.Inventory ~= 'ox_inventory' then return true end
    if GetResourceState('ox_inventory') ~= 'started' then return false end

    for _, coffre in ipairs(getCoffres()) do
        if coffreHasJob(coffre) and not registeredStashes[coffre.id] then
            local owner  = coffre.owner
            if owner == nil then owner = false end

            local groups
            if type(coffre.job) == 'string' then
                local minGrade = minGradeFrom(coffre.grades)
                if minGrade ~= nil then
                    groups = { [coffre.job] = minGrade }
                else
                end
            elseif type(coffre.job) == 'table' then
                local g = {}
                local hasAny = false
                for _, jobName in pairs(coffre.job) do
                    if type(jobName) == 'string' then
                        local minGrade = minGradeFrom(coffre.grades)
                        if minGrade ~= nil then
                            g[jobName] = minGrade
                            hasAny = true
                        end
                    end
                end
                if hasAny then groups = g end
            end

            local coords = coffre.coords

            -- ParislifeRP : ox_inventory peut être « started » sans avoir encore
            -- publié ses exports (chargement asynchrone) -> pcall + nouvel essai plus tard
            local ok, err = pcall(function()
                exports.ox_inventory:RegisterStash(
                    coffre.id,
                    coffre.label,
                    coffre.slots,
                    coffre.weight,
                    owner,
                    groups,
                    coords
                )
            end)

            if not ok then
                return false -- ox_inventory pas prêt : on réessaiera
            end
            registeredStashes[coffre.id] = true
        end
    end
    return true
end

-- enregistre les coffres en réessayant tant qu'ox_inventory n'est pas prêt (max ~30 s)
local registering = false
local function registerCoffresWhenReady()
    if registering then return end
    registering = true
    CreateThread(function()
        for _ = 1, 30 do
            if registerCoffres() then break end
            Wait(1000)
        end
        registering = false
    end)
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        cachedCoffres = nil
        coffresById = {}
        registeredStashes = {}
        registerCoffresWhenReady()
    elseif resource == 'ox_inventory' then
        -- ox_inventory redémarré : ses coffres ont été effacés, on les recrée
        registeredStashes = {}
        registerCoffresWhenReady()
    end
end)

local function getPlayerJob(source)
  local xPlayer = ESX.GetPlayerFromId(source)
  if not xPlayer then return end

  local job = xPlayer.getJob()
  return {
      name = job and job.name or nil,
      grade = job and job.grade or 0,
      grade_name = job and job.grade_name or nil,
      onDuty = true,
  }
end

local function isGradeAllowed(jobData, coffre)
    -- ParislifeRP : coffres créés en jeu = grade minimum
    if coffre.minGrade then
        return (tonumber(jobData.grade) or 0) >= coffre.minGrade
    end
    local lookup = coffre._gradeLookup
    if not lookup then
        return true
    end

    if lookup[jobData.grade] then
        return true
    end

    if jobData.grade_name and lookup[jobData.grade_name:lower()] then
        return true
    end

    return false
end

RegisterNetEvent('ryze_coffrejob:server:requestCoffres', function()
    local src = source
    TriggerClientEvent('ryze_coffrejob:client:updateCoffres', src, serializeCoffres())
end)


OpenStorage = function(source, coffre)
    if Config.Inventory == 'ox_inventory' then
        if GetResourceState('ox_inventory') ~= 'started' then
            return false, L('stash.inventory_missing')
        end

        TriggerClientEvent('ryze_coffrejob:client:openStash', source, {
            id = coffre.id,
            label = coffre.label,
            slots = coffre.slots,
            weight = coffre.weight,
        })
        return true
    end

    return false, L('stash.inventory_missing')
end

RegisterNetEvent('ryze_coffrejob:server:openCoffre', function(coffreId)
    local src = source
    getCoffres()
    local coffre = coffresById[coffreId]

    if not coffre then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_configured'), 'error')
        return
    end

    registerCoffres()

    local job = getPlayerJob(src)
    if not job or job.name ~= coffre.job then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_authorized'), 'error')
        return
    end

    if not isGradeAllowed(job, coffre) then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_authorized'), 'error')
        return
    end

    local ped = GetPlayerPed(src)
    if not ped or not DoesEntityExist(ped) then
        return
    end

    local coords = GetEntityCoords(ped)
    local distance = #(coords - coffre.coords)
    if distance > coffre.radius then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.too_far'), 'error')
        return
    end

    local ok, err = OpenStorage(src, coffre)
    if not ok and err then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, err, 'error')
    end
end)

-- =====================================================================
--  ParislifeRP : coffres d'entreprise créés en jeu par le staff (/coffres)
--  Enregistrés dans la table SQL prlf_coffres. Les coffres de la config
--  (CoffresJob) ne changent pas.
-- =====================================================================
local STAFF_GROUPS = { admin = true, superadmin = true, owner = true } -- groupes ESX
local WOLF_GROUPS = { f = true, gs = true }                            -- grades wolf-admin (f = Fondateur, gs = G.S)

local function isStaff(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    local group = xPlayer and xPlayer.getGroup and xPlayer.getGroup()
    if group ~= nil and STAFF_GROUPS[group] == true then return true end
    local wolfGroup
    if GetResourceState('wolf-admin') == 'started' then
        local ok, g = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
        wolfGroup = ok and g or nil
        if wolfGroup and WOLF_GROUPS[wolfGroup] then return true end
        -- tout staff qui a accès à « Gestion métier » dans le menu staff peut gérer les coffres
        local ok2, can = pcall(function() return exports['wolf-admin']:HasStaffPermission(src, 'open.gestion.metier') end)
        if ok2 and can then return true end
    end
    print(('[PL-Coffres] Accès refusé à %s (groupe ESX : %s, grade staff : %s)'):format(
        GetPlayerName(src) or src, tostring(group), tostring(wolfGroup)))
    return false
end

local function reloadCoffres()
    cachedCoffres = nil
    buildCoffres()
    registerCoffres()
end

local function playerCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function findDbCoffre(id)
    for i, c in ipairs(DbCoffres) do
        if c.id == id then return c, i end
    end
end

local function findConfigCoffre(id)
    for _, c in ipairs(CoffresJob or {}) do
        if c.id == id then return c end
    end
end

local function accessText(c)
    if c.minGrade then return ('grade %d et +'):format(c.minGrade) end
    if type(c.grades) == 'table' and #c.grades > 0 then
        local list = {}
        for _, g in ipairs(c.grades) do list[#list + 1] = tostring(g) end
        return 'grades ' .. table.concat(list, ', ')
    end
    return 'tous les grades'
end

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_coffres` (
            `id`         VARCHAR(64) NOT NULL,
            `label`      VARCHAR(64) NOT NULL,
            `job`        VARCHAR(50) NOT NULL,
            `min_grade`  INT         NOT NULL DEFAULT 0,
            `x`          DOUBLE      NOT NULL,
            `y`          DOUBLE      NOT NULL,
            `z`          DOUBLE      NOT NULL,
            `created_by` VARCHAR(80) NULL,
            `created_at` TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        )
    ]])
    -- origin = 'created' (créé en jeu) ou 'config' (coffre de la config déplacé / supprimé)
    MySQL.query.await("ALTER TABLE `prlf_coffres` ADD COLUMN IF NOT EXISTS `origin` VARCHAR(10) NOT NULL DEFAULT 'created'")
    MySQL.query.await("ALTER TABLE `prlf_coffres` ADD COLUMN IF NOT EXISTS `deleted` TINYINT NOT NULL DEFAULT 0")

    local rows = MySQL.query.await('SELECT id, label, job, min_grade, x, y, z, origin, deleted FROM prlf_coffres') or {}
    DbCoffres, ConfigOverrides = {}, {}
    for _, r in ipairs(rows) do
        if r.origin == 'config' then
            ConfigOverrides[r.id] = { x = r.x, y = r.y, z = r.z, deleted = tonumber(r.deleted) == 1 }
        else
            DbCoffres[#DbCoffres + 1] = r
        end
    end
    reloadCoffres()
    print(('[PL-Coffres] %d coffre(s) créé(s) en jeu, %d coffre(s) de la config modifié(s).'):format(#DbCoffres, (function()
        local n = 0 for _ in pairs(ConfigOverrides) do n = n + 1 end return n end)()))
end)

-- liste des entreprises (jobs + grades) et de TOUS les coffres (config + créés en jeu)
lib.callback.register('prlf_coffres:data', function(src)
    if not isStaff(src) then return false end
    local jobs = MySQL.query.await('SELECT name, label FROM jobs ORDER BY label') or {}
    local grades = MySQL.query.await('SELECT job_name, grade, label FROM job_grades ORDER BY job_name, grade') or {}
    local byJob = {}
    for _, j in ipairs(jobs) do
        j.grades = {}
        byJob[j.name] = j
    end
    for _, g in ipairs(grades) do
        local j = byJob[g.job_name]
        if j then j.grades[#j.grades + 1] = { grade = g.grade, label = g.label } end
    end

    local list = {}
    for _, c in ipairs(getCoffres()) do
        local job = type(c.job) == 'string' and c.job or (type(c.job) == 'table' and c.job[1]) or ''
        list[#list + 1] = {
            id = c.id, label = c.label, job = job,
            x = c.coords.x, y = c.coords.y, z = c.coords.z,
            origin = c.origin or 'config',
            access = accessText(c),
        }
    end
    table.sort(list, function(a, b) return (a.job .. a.label) < (b.job .. b.label) end)
    return { jobs = jobs, coffres = list }
end)

lib.callback.register('prlf_coffres:create', function(src, job, label, minGrade)
    if not isStaff(src) then return false, "Réservé au staff." end
    label = tostring(label or ''):gsub('^%s+', ''):gsub('%s+$', '')
    minGrade = tonumber(minGrade) or 0
    if #label < 2 or #label > 40 then return false, "Le nom doit faire entre 2 et 40 caractères." end
    if type(job) ~= 'string' or not MySQL.scalar.await('SELECT 1 FROM jobs WHERE name = ?', { job }) then
        return false, "Entreprise introuvable."
    end
    local coords = playerCoords(src)
    if not coords then return false, "Position introuvable." end

    local id = ('prlfcoffre_%s_%d%03d'):format(job, os.time(), math.random(0, 999))
    local xPlayer = ESX.GetPlayerFromId(src)
    MySQL.insert.await('INSERT INTO prlf_coffres (id, label, job, min_grade, x, y, z, created_by, origin) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { id, label, job, minGrade, coords.x, coords.y, coords.z, xPlayer and xPlayer.identifier or nil, 'created' })
    DbCoffres[#DbCoffres + 1] = { id = id, label = label, job = job, min_grade = minGrade, x = coords.x, y = coords.y, z = coords.z }
    reloadCoffres()
    print(('[PL-Coffres] %s a créé le coffre "%s" (%s, grade min %d)'):format(GetPlayerName(src), label, job, minGrade))
    return true
end)

lib.callback.register('prlf_coffres:move', function(src, id)
    if not isStaff(src) then return false, "Réservé au staff." end
    local coords = playerCoords(src)
    if not coords then return false, "Position introuvable." end

    local c = findDbCoffre(id)
    local label
    if c then
        MySQL.update.await('UPDATE prlf_coffres SET x = ?, y = ?, z = ? WHERE id = ?', { coords.x, coords.y, coords.z, id })
        c.x, c.y, c.z = coords.x, coords.y, coords.z
        label = c.label
    else
        local cfg = findConfigCoffre(id)
        if not cfg then return false, "Coffre introuvable." end
        MySQL.insert.await([[INSERT INTO prlf_coffres (id, label, job, min_grade, x, y, z, origin, deleted)
            VALUES (?, ?, ?, 0, ?, ?, ?, 'config', 0)
            ON DUPLICATE KEY UPDATE x = VALUES(x), y = VALUES(y), z = VALUES(z), deleted = 0]],
            { id, cfg.label or id, type(cfg.job) == 'string' and cfg.job or '', coords.x, coords.y, coords.z })
        ConfigOverrides[id] = { x = coords.x, y = coords.y, z = coords.z, deleted = false }
        label = cfg.label or id
    end
    registeredStashes[id] = nil -- on ré-enregistre le coffre avec sa nouvelle position
    reloadCoffres()
    print(('[PL-Coffres] %s a déplacé le coffre "%s"'):format(GetPlayerName(src), label))
    return true
end)

lib.callback.register('prlf_coffres:delete', function(src, id)
    if not isStaff(src) then return false, "Réservé au staff." end
    -- le contenu reste enregistré dans ox_inventory (rien n'est effacé)
    local c, index = findDbCoffre(id)
    local label
    if c then
        MySQL.update.await('DELETE FROM prlf_coffres WHERE id = ?', { id })
        table.remove(DbCoffres, index)
        label = c.label
    else
        local cfg = findConfigCoffre(id)
        if not cfg then return false, "Coffre introuvable." end
        MySQL.insert.await([[INSERT INTO prlf_coffres (id, label, job, min_grade, x, y, z, origin, deleted)
            VALUES (?, ?, ?, 0, 0, 0, 0, 'config', 1)
            ON DUPLICATE KEY UPDATE deleted = 1]],
            { id, cfg.label or id, type(cfg.job) == 'string' and cfg.job or '' })
        ConfigOverrides[id] = { deleted = true }
        label = cfg.label or id
    end
    reloadCoffres()
    print(('[PL-Coffres] %s a supprimé le coffre "%s"'):format(GetPlayerName(src), label))
    return true
end)
