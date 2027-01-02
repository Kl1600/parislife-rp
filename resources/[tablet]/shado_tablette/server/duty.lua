local D = Config.Duty
if not D or D.enabled == false then return end

PV = PV or {}

local now, oneLine = PV.now, PV.oneLine
local srcIdent = {}

local function fail(msg) return { error = msg } end

MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_duty` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `job` VARCHAR(50) NOT NULL,
            `identifier` VARCHAR(100) NOT NULL,
            `name` VARCHAR(100) NOT NULL,
            `grade_label` VARCHAR(100) NOT NULL DEFAULT '',
            `start_at` INT UNSIGNED NOT NULL,
            `end_at` INT UNSIGNED NULL,
            `last_seen` INT UNSIGNED NOT NULL,
            `auto` TINYINT(1) NOT NULL DEFAULT 0,
            `ended_by` VARCHAR(100) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `idx_job` (`job`, `start_at`),
            KEY `idx_ident` (`identifier`, `end_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])

        local online = {}
        for _, id in ipairs(GetPlayers()) do
            local x = ESX.GetPlayerFromId(tonumber(id))
            if x then online[x.identifier] = true end
        end
        for _, r in ipairs(MySQL.query.await('SELECT `id`, `identifier` FROM `shado_pv_duty` WHERE `end_at` IS NULL') or {}) do
            if not online[r.identifier] then
                MySQL.update.await('UPDATE `shado_pv_duty` SET `end_at` = GREATEST(`start_at`, `last_seen`), `auto` = 1 WHERE `id` = ?', { r.id })
            end
        end
        if D.keepDays and D.keepDays > 0 then
            MySQL.update.await('DELETE FROM `shado_pv_duty` WHERE `end_at` IS NOT NULL AND `end_at` < ?', { now() - D.keepDays * 86400 })
        end
    end)
    if not ok then print(('^1[shado_pv] Pointeuse : initialisation impossible (%s)^7'):format(tostring(err))) end
end)

local function periodStarts()
    local t = now()
    local d = os.date('*t', t)
    local wd = (d.wday + 5) % 7
    return {
        day = os.time({ year = d.year, month = d.month, day = d.day, hour = 0 }),
        week = os.time({ year = d.year, month = d.month, day = d.day - wd, hour = 0 }),
        month = os.time({ year = d.year, month = d.month, day = 1, hour = 0 }),
        total = 0,
    }, t
end

local function secsExpr(from, t)
    return ('SUM(GREATEST(0, CAST(COALESCE(`end_at`, %d) AS SIGNED) - CAST(GREATEST(`start_at`, %d) AS SIGNED)))'):format(t, from)
end

local function jobAllowed(job)
    if not D.jobs or #D.jobs == 0 then return true end
    for _, j in ipairs(D.jobs) do if j == job then return true end end
    return false
end

local function canAll(ctx)
    if ctx.boss or ctx.canConfig then return true end
    return D.viewAllGrade ~= nil and ctx.grade >= D.viewAllGrade
end

local function closeRow(id, by, auto, endAt)
    MySQL.update.await('UPDATE `shado_pv_duty` SET `end_at` = GREATEST(`start_at`, ?), `auto` = ?, `ended_by` = ? WHERE `id` = ? AND `end_at` IS NULL',
        { endAt or now(), auto and 1 or 0, by or '', id })
end

local function openRow(identifier)
    return MySQL.single.await('SELECT * FROM `shado_pv_duty` WHERE `identifier` = ? AND `end_at` IS NULL ORDER BY `id` DESC LIMIT 1', { identifier })
end

local function closeAllFor(identifier, auto, by)
    for _, r in ipairs(MySQL.query.await('SELECT `id` FROM `shado_pv_duty` WHERE `identifier` = ? AND `end_at` IS NULL', { identifier }) or {}) do
        closeRow(r.id, by, auto)
    end
end

local DUTY_MSG = 'Prenez votre service sur la tablette (pointeuse) avant de faire cette action.'
local function required() return D.required ~= false end

function PV.dutyIsOn(identifier, job)
    if not required() or not jobAllowed(job) then return true end
    local open = openRow(identifier)
    return open ~= nil and open.job == job
end

function PV.dutyGate(identifier, job)
    if not PV.dutyIsOn(identifier, job) then return DUTY_MSG end
end

function PV.dutySet(src, identifier, job, name, grade, on)
    srcIdent[src] = identifier
    local open = openRow(identifier)
    if open and (not on or open.job ~= job) then closeRow(open.id, '', false) open = nil end
    if on and not open then
        local t = now()
        MySQL.insert.await('INSERT INTO `shado_pv_duty` (`job`, `identifier`, `name`, `grade_label`, `start_at`, `last_seen`) VALUES (?, ?, ?, ?, ?, ?)',
            { job, identifier, oneLine(name, 100), oneLine(grade, 100), t, t })
    end
end

local function totalsFor(job, identifier)
    local starts, t = periodStarts()
    local row = MySQL.single.await(([[SELECT %s AS day, %s AS week, %s AS month, %s AS total, COUNT(*) AS n
        FROM `shado_pv_duty` WHERE `job` = ? AND `identifier` = ?]]):format(
        secsExpr(starts.day, t), secsExpr(starts.week, t), secsExpr(starts.month, t), secsExpr(0, t)), { job, identifier }) or {}
    return {
        day = tonumber(row.day) or 0, week = tonumber(row.week) or 0,
        month = tonumber(row.month) or 0, total = tonumber(row.total) or 0,
    }, tonumber(row.n) or 0, t
end

local function sessionOut(r, t)
    local finish = r.end_at
    return {
        id = r.id, start = r.start_at, ['end'] = finish, secs = math.max(0, (finish or t) - r.start_at),
        auto = r.auto == 1 or r.auto == true, endedBy = r.ended_by ~= '' and r.ended_by or nil,
    }
end

local function sessions(job, identifier, limit)
    local t = now()
    local list = {}
    for _, r in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_duty` WHERE `job` = ? AND `identifier` = ? ORDER BY `id` DESC LIMIT ?', { job, identifier, limit }) or {}) do
        list[#list + 1] = sessionOut(r, t)
    end
    return list
end

local function duty(name, fn)
    PV.dutyApi = PV.dutyApi or {}
    PV.dutyApi[name] = fn
    ESX.RegisterServerCallback('shado_pv:' .. name, function(src, cb, p)
        local ctx, err = PV.getContext(src)
        if not ctx then return cb(fail(err)) end
        if not jobAllowed(ctx.job) then return cb(fail("La pointeuse n'est pas activée pour ce métier.")) end
        srcIdent[src] = ctx.identifier
        p = type(p) == 'table' and p or {}
        local ok, res = pcall(fn, ctx, p, src)
        if not ok then
            print(('^1[shado_pv] %s : %s^7'):format(name, tostring(res)))
            return cb(fail('Erreur interne.'))
        end
        cb(res or fail('Erreur.'))
    end)
end

duty('duty_state', function(ctx)
    local secs, n, t = totalsFor(ctx.job, ctx.identifier)
    local open = openRow(ctx.identifier)
    local last = MySQL.single.await('SELECT `end_at` FROM `shado_pv_duty` WHERE `job` = ? AND `identifier` = ? AND `end_at` IS NOT NULL ORDER BY `id` DESC LIMIT 1', { ctx.job, ctx.identifier })
    return {
        on = open ~= nil and open.job == ctx.job, since = open and open.start_at or nil, lastEnd = last and last.end_at or nil,
        secs = secs, count = n, at = t, canAll = canAll(ctx), job = ctx.job, jobLabel = ctx.jobLabel,
        sessions = sessions(ctx.job, ctx.identifier, 60),
    }
end)

duty('duty_toggle', function(ctx)
    local open = openRow(ctx.identifier)
    if open and open.job ~= ctx.job then
        closeRow(open.id, '', true)
        open = nil
    end
    if open then
        closeRow(open.id, '', false)
        local secs = math.max(0, now() - open.start_at)
        if D.webhook or ShadoLogActive() then
            PV.logWebhook('Fin de service', ('**%s** — %s\nDurée : %d min'):format(ctx.name, ctx.jobLabel, math.floor(secs / 60)))
        end
        return { on = false, session = secs }
    end
    local t = now()
    MySQL.insert.await('INSERT INTO `shado_pv_duty` (`job`, `identifier`, `name`, `grade_label`, `start_at`, `last_seen`) VALUES (?, ?, ?, ?, ?, ?)',
        { ctx.job, ctx.identifier, oneLine(ctx.name, 100), oneLine(ctx.gradeLabel, 100), t, t })
    if D.webhook or ShadoLogActive() then
        PV.logWebhook('Prise de service', ('**%s** — %s'):format(ctx.name, ctx.jobLabel))
    end
    return { on = true, since = t }
end)

duty('duty_all', function(ctx)
    if not canAll(ctx) then return fail('Accès refusé.') end
    local starts, t = periodStarts()
    local aggs = {}
    for _, r in ipairs(MySQL.query.await(([[SELECT `identifier`, %s AS day, %s AS week, %s AS month, %s AS total, COUNT(*) AS n
        FROM `shado_pv_duty` WHERE `job` = ? GROUP BY `identifier`]]):format(
        secsExpr(starts.day, t), secsExpr(starts.week, t), secsExpr(starts.month, t), secsExpr(0, t)), { ctx.job }) or {}) do
        aggs[r.identifier] = r
    end
    local list = {}
    for _, r in ipairs(MySQL.query.await([[SELECT d.* FROM `shado_pv_duty` d
        JOIN (SELECT `identifier`, MAX(`id`) AS mid FROM `shado_pv_duty` WHERE `job` = ? GROUP BY `identifier`) m ON m.mid = d.`id`]], { ctx.job }) or {}) do
        local a = aggs[r.identifier] or {}
        list[#list + 1] = {
            id = r.identifier, name = r.name, grade = r.grade_label, on = r.end_at == nil, since = r.end_at == nil and r.start_at or nil,
            lastEnd = r.end_at, day = tonumber(a.day) or 0, week = tonumber(a.week) or 0, month = tonumber(a.month) or 0,
            total = tonumber(a.total) or 0, n = tonumber(a.n) or 0,
        }
    end
    return { list = list, at = t, jobLabel = ctx.jobLabel }
end)

duty('duty_member', function(ctx, p)
    if not canAll(ctx) then return fail('Accès refusé.') end
    local id = tostring(p.id or '')
    if id == '' then return fail('Agent introuvable.') end
    local secs, n = totalsFor(ctx.job, id)
    if n == 0 then return fail('Aucun pointage pour cet agent.') end
    local open = openRow(id)
    return {
        id = id, secs = secs, count = n, on = open ~= nil and open.job == ctx.job, since = open and open.start_at or nil,
        sessions = sessions(ctx.job, id, 80),
    }
end)

duty('duty_force', function(ctx, p)
    if not canAll(ctx) then return fail('Accès refusé.') end
    local id = tostring(p.id or '')
    local open = openRow(id)
    if not open or open.job ~= ctx.job then return fail("Cet agent n'est pas en service.") end
    closeRow(open.id, ctx.name, false)
    PV.pushNotify(id, { cat = 'systeme', kind = 'warn', title = 'Fin de service', text = ('%s a mis fin à votre service.'):format(ctx.name) })
    local acc = PV.access
    if acc and acc.audit then acc.audit(ctx.scope or ctx.job, ctx.name, 'duty', ('Fin de service forcée : %s'):format(open.name)) end
    return { ok = true }
end)

local baseInit = PV.justiceInit
function PV.justiceInit(ctx)
    if not jobAllowed(ctx.job) then return baseInit and baseInit(ctx) or nil end
    local j = baseInit and baseInit(ctx) or {
        role = nil, label = ctx.jlabel or ctx.qualite, chief = false, modules = {}, boss = ctx.boss or false,
        jobLabel = ctx.jobLabel, conf = {},
    }
    j.modules[#j.modules + 1] = 'pointeuse'
    j.duty = { jobLabel = ctx.jobLabel, canAll = canAll(ctx) }
    return j
end

local function dropped(identifier)
    if identifier then closeAllFor(identifier, true) end
end

AddEventHandler('esx:playerDropped', function(playerId)
    local x = ESX.GetPlayerFromId(playerId)
    dropped(x and x.identifier or srcIdent[playerId])
    srcIdent[playerId] = nil
end)

AddEventHandler('playerDropped', function()
    local src = source
    local id = srcIdent[src]
    if id then
        SetTimeout(500, function() dropped(id) end)
        srcIdent[src] = nil
    end
end)

AddEventHandler('esx:setJob', function(src, job)
    local x = ESX.GetPlayerFromId(src)
    if not x or not job then return end
    local open = openRow(x.identifier)
    if open and open.job ~= job.name then closeRow(open.id, '', true) end
end)

CreateThread(function()
    local maxSession = (D.maxSession or 12 * 3600)
    while true do
        Wait(60000)
        local t = now()
        local online = {}
        for _, id in ipairs(GetPlayers()) do
            local x = ESX.GetPlayerFromId(tonumber(id))
            if x then online[x.identifier] = true end
        end
        for _, r in ipairs(MySQL.query.await('SELECT `id`, `identifier`, `start_at`, `last_seen` FROM `shado_pv_duty` WHERE `end_at` IS NULL') or {}) do
            if not online[r.identifier] then
                closeRow(r.id, '', true, r.last_seen)
            elseif maxSession > 0 and t - r.start_at >= maxSession then
                closeRow(r.id, '', true, r.start_at + maxSession)
            else
                MySQL.update.await('UPDATE `shado_pv_duty` SET `last_seen` = ? WHERE `id` = ?', { t, r.id })
            end
        end
    end
end)
