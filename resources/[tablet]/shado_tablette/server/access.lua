local PV = PV
local decode, now, oneLine = PV.decode, PV.now, PV.oneLine

local A = {}
PV.access = A

local settingsCache = {}
local grantsCache = {}

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local ok, err = pcall(function()
        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_settings` (
            `scope` VARCHAR(60) NOT NULL,
            `data` LONGTEXT NULL,
            `updated_by` VARCHAR(100) NOT NULL DEFAULT '',
            `updated_at` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`scope`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_grants` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `scope` VARCHAR(60) NOT NULL,
            `identifier` VARCHAR(100) NOT NULL,
            `cap` VARCHAR(80) NOT NULL,
            `allow` TINYINT(1) NOT NULL,
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `created_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uniq_grant` (`scope`, `identifier`, `cap`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_audit` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `scope` VARCHAR(60) NOT NULL,
            `actor` VARCHAR(100) NOT NULL,
            `action` VARCHAR(20) NOT NULL,
            `text` VARCHAR(400) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_scope` (`scope`, `id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_notifs` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(100) NOT NULL,
            `cat` VARCHAR(12) NOT NULL DEFAULT 'systeme',
            `kind` VARCHAR(12) NOT NULL DEFAULT 'info',
            `title` VARCHAR(120) NOT NULL DEFAULT '',
            `text` VARCHAR(600) NOT NULL DEFAULT '',
            `dossier_id` INT UNSIGNED NULL,
            `pv_id` INT UNSIGNED NULL,
            `at` INT UNSIGNED NULL,
            `created_at` INT UNSIGNED NOT NULL,
            `read_at` INT UNSIGNED NULL,
            PRIMARY KEY (`id`),
            KEY `idx_ident` (`identifier`, `read_at`)) %s]]):format(opts))

        for _, r in ipairs(MySQL.query.await('SELECT `scope`, `data` FROM `shado_pv_settings`') or {}) do
            settingsCache[r.scope] = decode(r.data, {})
        end
        for _, r in ipairs(MySQL.query.await('SELECT `scope`, `identifier`, `cap`, `allow` FROM `shado_pv_grants`') or {}) do
            grantsCache[r.scope] = grantsCache[r.scope] or {}
            grantsCache[r.scope][r.identifier] = grantsCache[r.scope][r.identifier] or {}
            grantsCache[r.scope][r.identifier][r.cap] = tonumber(r.allow) == 1
        end

        local t = now()
        MySQL.update.await('DELETE FROM `shado_pv_notifs` WHERE (`read_at` IS NOT NULL AND `read_at` < ?) OR `created_at` < ?', { t - 30 * 86400, t - 90 * 86400 })
        MySQL.update.await('DELETE FROM `shado_pv_audit` WHERE `at` < ?', { t - 180 * 86400 })
    end)
    if not ok then print(('^1[shado_pv] Droits : initialisation impossible (%s)^7'):format(tostring(err))) end
end)

function A.setting(scope, key, default)
    local s = scope and settingsCache[scope]
    local v = s and tonumber(s[key])
    if v ~= nil then return v end
    return default
end

PV.setting = A.setting

function A.managerMin(jobName)
    return PV.bossGrade(jobName)
end

function A.isManager(jobName, grade)
    local mm = A.managerMin(jobName)
    return mm ~= nil and grade >= mm
end

function A.grantsOf(scope, identifier)
    local g = scope and grantsCache[scope]
    return g and g[identifier] or {}
end

function A.threshold(scope, identifier, key, default)
    local g = A.grantsOf(scope, identifier)[key]
    if g == true then return 0 end
    if g == false then return 99 end
    return A.setting(scope, key, default)
end

function A.feature(scope, key)
    return A.setting(scope, 'feature.' .. key, 1) ~= 0
end

local function audit(scope, actor, action, text)
    ShadoLog('Réglages · ' .. tostring(action), ('%s\nPar %s'):format(tostring(text), tostring(actor)))
    MySQL.insert.await('INSERT INTO `shado_pv_audit` (`scope`, `actor`, `action`, `text`, `at`) VALUES (?, ?, ?, ?, ?)',
        { scope, actor, action, oneLine(text, 400), now() })
end
A.audit = audit

local CATS = { pv = true, dossier = true, gav = true, audience = true, mandat = true, defense = true, acces = true, systeme = true }
local KINDS = { info = true, warn = true, danger = true, ok = true, audience = true }

local function findSource(identifier)
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        if x and x.identifier == identifier then return tonumber(id) end
    end
end

function PV.pushNotify(identifier, n)
    if not identifier or identifier == '' then return false end
    local cat = CATS[n.cat] and n.cat or 'systeme'
    local kind = KINDS[n.kind] and n.kind or 'info'
    local title = oneLine(n.title, 120)
    local text = oneLine(n.text, 600)
    local ts = now()
    local id = MySQL.insert.await(
        'INSERT INTO `shado_pv_notifs` (`identifier`, `cat`, `kind`, `title`, `text`, `dossier_id`, `pv_id`, `at`, `created_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { identifier, cat, kind, title, text, n.dossierId, n.pvId, n.at, ts })
    local src = findSource(identifier)
    if src then
        TriggerClientEvent('shado_pv:notify', src, {
            id = id, cat = cat, kind = kind, title = title, text = text,
            dossierId = n.dossierId, pvId = n.pvId, at = n.at, ts = ts,
        })
        LBP.notify(src, title, text)
    end
    return src ~= nil
end

function PV.notifyOrg(orgKey, minGrade, n, exceptIdentifier)
    local count = 0
    local org = Config.Orgs[orgKey]
    if not org then return 0 end
    local jobs = {}
    for _, j in ipairs(org.jobs) do jobs[j] = true end
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        local job = x and (x.getJob and x.getJob() or x.job)
        if job and jobs[job.name] and (tonumber(job.grade) or 0) >= (minGrade or 0) and x.identifier ~= exceptIdentifier then
            if PV.pushNotify(x.identifier, n) then count = count + 1 end
        end
    end
    return count
end

ESX.RegisterServerCallback('shado_pv:n_list', function(src, cb)
    local x = ESX.GetPlayerFromId(src)
    if not x then return cb({ list = {}, unread = 0 }) end
    local rows = MySQL.query.await('SELECT `id`, `cat`, `kind`, `title`, `text`, `dossier_id`, `pv_id`, `at`, `created_at`, `read_at` FROM `shado_pv_notifs` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 80', { x.identifier }) or {}
    local list = {}
    for _, r in ipairs(rows) do
        list[#list + 1] = {
            id = r.id, cat = r.cat, kind = r.kind, title = r.title, text = r.text,
            dossierId = r.dossier_id, pvId = r.pv_id, at = r.at, ts = r.created_at, read = r.read_at ~= nil,
        }
    end
    local unread = MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_notifs` WHERE `identifier` = ? AND `read_at` IS NULL', { x.identifier }) or 0
    cb({ list = list, unread = unread })
end)

ESX.RegisterServerCallback('shado_pv:n_read', function(src, cb, p)
    local x = ESX.GetPlayerFromId(src)
    if not x then return cb({ ok = false }) end
    p = type(p) == 'table' and p or {}
    if p.all then
        MySQL.update.await('UPDATE `shado_pv_notifs` SET `read_at` = ? WHERE `identifier` = ? AND `read_at` IS NULL', { now(), x.identifier })
    elseif tonumber(p.id) then
        MySQL.update.await('UPDATE `shado_pv_notifs` SET `read_at` = ? WHERE `id` = ? AND `identifier` = ? AND `read_at` IS NULL', { now(), tonumber(p.id), x.identifier })
    end
    cb({ ok = true, unread = MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_notifs` WHERE `identifier` = ? AND `read_at` IS NULL', { x.identifier }) or 0 })
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    SetTimeout(10000, function()
        xPlayer = ESX.GetPlayerFromId(playerId) or xPlayer
        if not xPlayer then return end
        local n = MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_notifs` WHERE `identifier` = ? AND `read_at` IS NULL', { xPlayer.identifier }) or 0
        if n > 0 then
            TriggerClientEvent('shado_pv:notify', playerId, {
                cat = 'systeme', kind = 'info', title = 'Boîte de réception',
                text = ('Vous avez %d notification%s non lue%s.'):format(n, n > 1 and 's' or '', n > 1 and 's' or ''), ts = now(),
            })
        end
    end)
end)

local function gradeText(job, g)
    return ('%s (%d)'):format(PV.gradeLabelOf(job, g) or 'Grade', g)
end

local function rowsFor(ctx)
    local rows = {}
    local scope = ctx.scope

    local function grade(group, key, label, default, individual)
        rows[#rows + 1] = { kind = 'grade', group = group, key = key, label = label, default = default, value = A.setting(scope, key, default), individual = individual or false }
    end
    local function toggle(group, key, label, default)
        local d = default and 1 or 0
        rows[#rows + 1] = { kind = 'toggle', group = group, key = key, label = label, default = d, value = A.setting(scope, key, d) }
    end

    if ctx.org then
        local org = ctx.orgCfg
        local J = Config.Justice
        local judicialOn = ctx.judicial and J and J.enabled

        local F = 'Fonctionnalités du service'
        if Config.Copies.enabled then toggle(F, 'feature.copies', 'Copies papier des procès-verbaux', true) end
        toggle(F, 'feature.casier', ctx.judicial and 'Casier et fichier des personnes' or 'Fichier des personnes', true)
        if judicialOn then
            toggle(F, 'feature.gav', 'Gardes à vue et prolongations', true)
            toggle(F, 'feature.parquetAlert', 'Alerte au parquet', true)
        end

        local G = 'Procès-verbaux'
        grade(G, 'perms.view', 'Ouvrir le logiciel et consulter les PV', org.perms.view or 0, false)
        grade(G, 'perms.create', 'Rédiger des procès-verbaux', org.perms.create or 0, true)
        grade(G, 'perms.editOthers', 'Voir et modifier les brouillons des collègues', org.perms.editOthers or 99, true)
        grade(G, 'perms.delete', 'Supprimer des procès-verbaux', org.perms.delete or 99, true)
        if Config.Copies.enabled then
            grade(G, 'copy', 'Remettre une copie papier à une personne', Config.Copies.minGrade and Config.Copies.minGrade[scope] or 0, true)
        end

        if judicialOn then
            local D = 'Procédure judiciaire'
            grade(D, 'dossier.create', 'Ouvrir et gérer un dossier judiciaire', J.createGrade or 2, true)
            grade(D, 'dossier.gav', 'Placer en garde à vue et demander une prolongation', J.gavGrade or 4, true)
            grade(D, 'dossier.alertParquet', 'Prévenir le parquet', 0, true)
            grade(D, 'dossier.casier', 'Consulter le casier judiciaire et le fichier des personnes', J.casierGrade or 2, true)
            grade(D, 'dossier.casierAdd', 'Ajouter une inscription manuelle au casier', Config.Casier and Config.Casier.addGrade or 4, true)
        elseif not ctx.judicial then
            grade('Fichier des personnes', 'dossier.casier', 'Consulter le fichier des personnes (identité, permis, PV)', 0, true)
        end

        if PV.tabletteRows then PV.tabletteRows(ctx, grade, toggle) end

        for _, t in ipairs(Config.Types) do
            local base = t.access and t.access[scope]
            if base ~= nil then grade('Types de PV — ' .. (t.category or 'Autres'), 'type.' .. t.key, t.label, base, true) end
        end
    elseif PV.justiceSchema then
        for _, r in ipairs(PV.justiceSchema(ctx.job)) do
            r.kind = 'grade'
            rows[#rows + 1] = r
        end
    end
    return rows
end
A.rowsFor = rowsFor

local function gradeChoices(jobName)
    local top = PV.topGrade(jobName) or 0
    local list = {}
    for g = 0, top do list[#list + 1] = { grade = g, label = PV.gradeLabelOf(jobName, g) or ('Grade ' .. g) } end
    return list
end

local function jobsOfScope(ctx)
    if ctx.org then return Config.Orgs[ctx.org].jobs end
    return { ctx.job }
end

local function managerOnly(src)
    local ctx, err = PV.getContext(src)
    if not ctx then return nil, err end
    local denied = PV.dutyGate and PV.dutyGate(ctx.identifier, ctx.job)
    if denied then return nil, denied end
    if not ctx.canConfig then return nil, 'Réservé aux plus hauts grades de votre métier.' end
    return ctx
end

local function notifyScope(ctx, n, except)
    if ctx.org then
        PV.notifyOrg(ctx.org, 0, n, except)
    else
        for _, id in ipairs(GetPlayers()) do
            local x = ESX.GetPlayerFromId(tonumber(id))
            local job = x and (x.getJob and x.getJob() or x.job)
            if job and job.name == ctx.job and x.identifier ~= except then PV.pushNotify(x.identifier, n) end
        end
    end
end

ESX.RegisterServerCallback('shado_pv:s_get', function(src, cb)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    cb({
        scope = ctx.scope, jobLabel = ctx.jobLabel, rows = rowsFor(ctx), grades = gradeChoices(ctx.job),
        you = ctx.grade, members = ctx.org ~= nil,
    })
end)

ESX.RegisterServerCallback('shado_pv:s_save', function(src, cb, p)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}
    local values = type(p.values) == 'table' and p.values or {}

    local top = PV.topGrade(ctx.job) or 0
    local mm = A.managerMin(ctx.job) or 0
    local own = ctx.boss and top or math.min(top, ctx.grade)

    local new, changes = {}, {}
    for _, r in ipairs(rowsFor(ctx)) do
        local v = tonumber(values[r.key])
        if v then
            v = math.floor(v)
            if r.kind == 'toggle' then
                v = v ~= 0 and 1 or 0
            else
                local maxv = (r.key == 'perms.view' or r.key:sub(1, 5) == 'role.') and math.min(mm, own) or own
                v = math.max(0, math.min(maxv, v))
            end
            new[r.key] = v
            if v ~= r.value then
                local fmt = function(x) return r.kind == 'toggle' and (x == 1 and 'activé' or 'désactivé') or gradeText(ctx.job, x) end
                changes[#changes + 1] = ('%s : %s → %s'):format(r.label, fmt(r.value), fmt(v))
            end
        end
    end

    if #changes == 0 then return cb({ ok = true, changes = 0 }) end

    settingsCache[ctx.scope] = new
    MySQL.query.await(
        'INSERT INTO `shado_pv_settings` (`scope`, `data`, `updated_by`, `updated_at`) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `data` = VALUES(`data`), `updated_by` = VALUES(`updated_by`), `updated_at` = VALUES(`updated_at`)',
        { ctx.scope, json.encode(new), ctx.name, now() })
    for i = 1, math.min(#changes, 12) do audit(ctx.scope, ctx.name, 'regle', changes[i]) end
    if #changes > 12 then audit(ctx.scope, ctx.name, 'regle', ('… et %d autres modifications'):format(#changes - 12)) end

    PV.logWebhook('Règles d\'accès modifiées', ('**%s**\n%d modification(s) par **%s**'):format(ctx.jobLabel, #changes, ctx.name))
    notifyScope(ctx, {
        cat = 'acces', kind = 'info', title = 'Règles d\'accès modifiées',
        text = ('%s a modifié %d règle%s d\'accès de votre service.'):format(ctx.name, #changes, #changes > 1 and 's' or ''),
    }, ctx.identifier)
    cb({ ok = true, changes = #changes })
end)

ESX.RegisterServerCallback('shado_pv:s_reset', function(src, cb)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    settingsCache[ctx.scope] = nil
    MySQL.update.await('DELETE FROM `shado_pv_settings` WHERE `scope` = ?', { ctx.scope })
    audit(ctx.scope, ctx.name, 'regle', 'Retour aux règles par défaut')
    PV.logWebhook('Règles d\'accès réinitialisées', ('**%s** par **%s**'):format(ctx.jobLabel, ctx.name))
    notifyScope(ctx, { cat = 'acces', kind = 'warn', title = 'Règles d\'accès réinitialisées', text = ('%s a rétabli les règles par défaut de votre service.'):format(ctx.name) }, ctx.identifier)
    cb({ ok = true })
end)

ESX.RegisterServerCallback('shado_pv:s_members', function(src, cb)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    if not ctx.org then return cb({ list = {} }) end

    local u = Config.Casier and Config.Casier.users
    if not u then return cb({ list = {} }) end
    local jobs = jobsOfScope(ctx)
    local marks = {}
    for i = 1, #jobs do marks[i] = '?' end
    local q = ('SELECT `%s` AS id, `%s` AS first, `%s` AS last, `%s` AS job, `%s` AS grade FROM `%s` WHERE `%s` IN (%s) ORDER BY `%s` DESC, `%s` LIMIT 120')
        :format(u.identifier, u.first, u.last, u.job or 'job', u.grade or 'job_grade', u.table, u.job or 'job', table.concat(marks, ','), u.grade or 'job_grade', u.last)
    local ok, rows = pcall(function() return MySQL.query.await(q, jobs) end)
    if not ok then return cb({ list = {}, warning = 'Lecture des agents impossible (voir Config.Casier.users).' }) end

    local online = {}
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        if x then online[x.identifier] = true end
    end

    local list = {}
    for _, r in ipairs(rows or {}) do
        local g = tonumber(r.grade) or 0
        list[#list + 1] = {
            id = r.id, name = ('%s %s'):format(r.first or '', (r.last or ''):upper()), grade = g,
            gradeLabel = PV.gradeLabelOf(r.job, g) or ('Grade ' .. g), online = online[r.id] == true,
            self = r.id == ctx.identifier, grants = A.grantsOf(ctx.scope, r.id),
        }
    end
    cb({ list = list })
end)

ESX.RegisterServerCallback('shado_pv:s_grant', function(src, cb, p)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    if not ctx.org then return cb({ error = 'Les habilitations individuelles concernent les services de police.' }) end
    p = type(p) == 'table' and p or {}

    local target, cap, state = tostring(p.identifier or ''), tostring(p.cap or ''), tostring(p.state or '')
    if state ~= 'allow' and state ~= 'deny' and state ~= 'inherit' then return cb({ error = 'État invalide.' }) end

    local row
    for _, r in ipairs(rowsFor(ctx)) do
        if r.key == cap and r.individual then row = r end
    end
    if not row then return cb({ error = 'Capacité inconnue.' }) end
    if target == ctx.identifier then return cb({ error = 'Vous ne pouvez pas modifier vos propres habilitations.' }) end

    local u = Config.Casier.users
    local jobs = jobsOfScope(ctx)
    local marks = {}
    for i = 1, #jobs do marks[i] = '?' end
    local params = { target }
    for _, j in ipairs(jobs) do params[#params + 1] = j end
    local q = ('SELECT `%s` AS first, `%s` AS last, `%s` AS grade, `%s` AS job FROM `%s` WHERE `%s` = ? AND `%s` IN (%s)')
        :format(u.first, u.last, u.grade or 'job_grade', u.job or 'job', u.table, u.identifier, u.job or 'job', table.concat(marks, ','))
    local ok, m = pcall(function() return MySQL.single.await(q, params) end)
    if not ok or not m then return cb({ error = 'Cet agent ne fait pas partie de votre service.' }) end

    local tgrade = tonumber(m.grade) or 0
    local top = PV.topGrade(m.job) or 0
    if tgrade >= top then return cb({ error = 'Les droits du chef de service ne peuvent pas être modifiés.' }) end
    if tgrade >= ctx.realGrade and not ctx.realBoss then return cb({ error = 'Vous ne pouvez gérer que les agents de grade inférieur au vôtre.' }) end

    local name = ('%s %s'):format(m.first or '', (m.last or ''):upper())
    grantsCache[ctx.scope] = grantsCache[ctx.scope] or {}
    grantsCache[ctx.scope][target] = grantsCache[ctx.scope][target] or {}
    if state == 'inherit' then
        grantsCache[ctx.scope][target][cap] = nil
        MySQL.update.await('DELETE FROM `shado_pv_grants` WHERE `scope` = ? AND `identifier` = ? AND `cap` = ?', { ctx.scope, target, cap })
    else
        local allow = state == 'allow'
        grantsCache[ctx.scope][target][cap] = allow
        MySQL.query.await('INSERT INTO `shado_pv_grants` (`scope`, `identifier`, `cap`, `allow`, `by_name`, `created_at`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `allow` = VALUES(`allow`), `by_name` = VALUES(`by_name`), `created_at` = VALUES(`created_at`)',
            { ctx.scope, target, cap, allow and 1 or 0, ctx.name, now() })
    end

    local verb = state == 'allow' and 'Habilitation accordée' or state == 'deny' and 'Habilitation retirée' or 'Habilitation rétablie par défaut'
    audit(ctx.scope, ctx.name, 'habilitation', ('%s : %s — %s'):format(verb, row.label, name))
    PV.pushNotify(target, {
        cat = 'acces', kind = state == 'allow' and 'ok' or (state == 'deny' and 'warn' or 'info'),
        title = verb, text = ('%s — %s (par %s)'):format(row.label, state == 'inherit' and 'règle du grade' or (state == 'allow' and 'vous y avez accès' or 'accès retiré'), ctx.name),
    })
    cb({ ok = true })
end)

ESX.RegisterServerCallback('shado_pv:s_audit', function(src, cb)
    local ctx, err = managerOnly(src)
    if not ctx then return cb({ error = err }) end
    local rows = MySQL.query.await('SELECT `actor`, `action`, `text`, `at` FROM `shado_pv_audit` WHERE `scope` = ? ORDER BY `id` DESC LIMIT 80', { ctx.scope }) or {}
    local list = {}
    for _, r in ipairs(rows) do list[#list + 1] = { actor = r.actor, action = r.action, text = r.text, at = r.at } end
    cb({ list = list })
end)
