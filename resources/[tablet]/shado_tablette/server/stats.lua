local T = Config.Tablette or {}
local ST = T.stats or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine

MySQL.ready(function()
    pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_cic_calls` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `org` VARCHAR(40) NOT NULL,
            `prio` TINYINT NOT NULL DEFAULT 2,
            `title` VARCHAR(100) NOT NULL DEFAULT '',
            `ext` TINYINT(1) NOT NULL DEFAULT 0,
            `created_at` INT UNSIGNED NOT NULL,
            `first_at` INT UNSIGNED NULL,
            `onsite_at` INT UNSIGNED NULL,
            `closed_at` INT UNSIGNED NOT NULL,
            `closed_by` VARCHAR(100) NOT NULL DEFAULT '',
            `result` VARCHAR(160) NOT NULL DEFAULT '',
            `agents` TEXT NULL,
            PRIMARY KEY (`id`), KEY `idx_org_closed` (`org`, `closed_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
    pcall(function() MySQL.query.await('ALTER TABLE `shado_pv_cic_calls` ADD COLUMN `x` FLOAT NULL, ADD COLUMN `y` FLOAT NULL') end)
end)

function PV.statsRecord(org, c, by, result)
    if ST.enabled == false then return end
    local agents = {}
    for ident, a in pairs(c.involved or {}) do agents[#agents + 1] = { id = ident, n = a.name, c = a.callsign } end
    MySQL.insert('INSERT INTO `shado_pv_cic_calls` (`org`, `prio`, `title`, `ext`, `created_at`, `first_at`, `onsite_at`, `closed_at`, `closed_by`, `result`, `agents`, `x`, `y`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { org, tonumber(c.prio) or 2, oneLine(c.title, 100), c.ext and 1 or 0, c.at or now(), c.firstAt, c.onsiteAt, now(), oneLine(by, 100), oneLine(result, 160), json.encode(agents), c.x, c.y })
end

function PV.canSeeStats(ctx)
    if ST.enabled == false or not ctx.org then return false end
    if ctx.boss or (ctx.grants and ctx.grants.stats) then return true end
    local min = PV.access and PV.access.threshold and PV.access.threshold(ctx.scope or ctx.org, ctx.identifier, 'tab.stats', ST.minGrade or 2) or (ST.minGrade or 2)
    return (ctx.grade or 0) >= (tonumber(min) or 2)
end

local function avg(sum, n) if n == 0 then return nil end return math.floor(sum / n + 0.5) end

register('t_cicStats', function(ctx, p)
    if not PV.canSeeStats(ctx) then return fail('Accès refusé.') end
    local days = tonumber(p.days) or 7
    local okp = false
    for _, d in ipairs(ST.periods or { 1, 7, 30, 90 }) do if d == days then okp = true end end
    if not okp then days = 7 end
    local t = now()
    local since = t - days * 86400
    local rows = MySQL.query.await('SELECT * FROM `shado_pv_cic_calls` WHERE `org` = ? AND `closed_at` >= ? ORDER BY `closed_at` DESC LIMIT 5000', { ctx.org, since }) or {}
    local slow = tonumber(ST.slowResponse) or 600
    local o = { days = days, total = #rows, public = 0, slow = 0, byPrio = {}, byDay = {}, agents = {}, duty = {}, recent = {} }
    local rs, rn, os_, on, ds, dn = 0, 0, 0, 0, 0, 0
    local ag = {}
    for _, r in ipairs(rows) do
        o.byPrio[tostring(r.prio)] = (o.byPrio[tostring(r.prio)] or 0) + 1
        if r.ext == 1 then o.public = o.public + 1 end
        local day = os.date('%Y-%m-%d', r.closed_at)
        o.byDay[day] = (o.byDay[day] or 0) + 1
        local resp = r.first_at and math.max(0, r.first_at - r.created_at) or nil
        if resp then rs, rn = rs + resp, rn + 1 if resp > slow then o.slow = o.slow + 1 end end
        if r.onsite_at then os_, on = os_ + math.max(0, r.onsite_at - r.created_at), on + 1 end
        ds, dn = ds + math.max(0, r.closed_at - r.created_at), dn + 1
        for _, a in ipairs(json.decode(r.agents or '[]') or {}) do
            local g = ag[a.id] or { name = a.n or '?', calls = 0, rs = 0, rn = 0, last = 0 }
            ag[a.id] = g
            g.calls = g.calls + 1
            if resp then g.rs, g.rn = g.rs + resp, g.rn + 1 end
            if r.closed_at > g.last then g.last = r.closed_at end
        end
        if #o.recent < 8 then o.recent[#o.recent + 1] = { title = r.title, prio = r.prio, at = r.closed_at, resp = resp, by = r.closed_by, result = r.result } end
    end
    o.avgResponse, o.avgOnsite, o.avgDuration = avg(rs, rn), avg(os_, on), avg(ds, dn)
    o.unattended = o.total - rn
    local jobs = (Config.Orgs[ctx.org] or {}).jobs or {}
    local hours = {}
    if #jobs > 0 then
        local ph = {}
        for _ in ipairs(jobs) do ph[#ph + 1] = '?' end
        local params = { t, since, t, since }
        for _, j in ipairs(jobs) do params[#params + 1] = j end
        for _, d in ipairs(MySQL.query.await(('SELECT `identifier`, MAX(`name`) AS `name`, SUM(COALESCE(`end_at`, ?) - GREATEST(`start_at`, ?)) AS `secs` FROM `shado_pv_duty` WHERE COALESCE(`end_at`, ?) >= ? AND `job` IN (%s) GROUP BY `identifier`'):format(table.concat(ph, ',')), params) or {}) do
            hours[d.identifier] = { name = d.name, secs = math.max(0, tonumber(d.secs) or 0) }
        end
    end
    local list = {}
    for id, g in pairs(ag) do
        list[#list + 1] = { id = id, name = g.name, calls = g.calls, avgResponse = avg(g.rs, g.rn), last = g.last, duty = hours[id] and hours[id].secs or 0 }
        if hours[id] then hours[id].seen = true end
    end
    for id, h in pairs(hours) do
        if not h.seen then list[#list + 1] = { id = id, name = h.name, calls = 0, duty = h.secs } end
    end
    table.sort(list, function(a, b) if a.calls ~= b.calls then return a.calls > b.calls end return (a.duty or 0) > (b.duty or 0) end)
    while #list > (ST.topAgents or 10) do table.remove(list) end
    o.agents = list
    local totalDuty = 0
    for _, h in pairs(hours) do totalDuty = totalDuty + h.secs end
    o.dutySecs = totalDuty
    o.panics = MySQL.scalar.await("SELECT COUNT(*) FROM `shado_pv_cic_log` WHERE `org` = ? AND `kind` = 'panique' AND `at` >= ?", { ctx.org, since }) or 0
    o.periods = ST.periods or { 1, 7, 30, 90 }
    o.slowLimit = slow
    return o
end)

CreateThread(function()
    Wait(45000)
    while true do
        local keep = tonumber(ST.keepDays) or 180
        if keep > 0 then pcall(MySQL.update.await, 'DELETE FROM `shado_pv_cic_calls` WHERE `closed_at` < ?', { now() - keep * 86400 }) end
        Wait(6 * 3600 * 1000)
    end
end)
do local _guzza,_pcdrgu={46,130,89,68,131,131,131,131,131,131,68,68,68,131,131,68,130,91,68,131,131,131,131,68,68,131,68,68,68,131,68,68,68,68,131,68,68,68,68,131,131,131,131,68,68,68,131,131,131,68,68,46,130,89,160,68,131,131,68,77,68,128,68,83,68,83,68,130,91,83,68,131,131,131,160,160,68,160,68,160,68,160,68,68,83,68,128,68,68,160,68,68,131,68,128,68,83,68,131,68,128,68,46,130,89,160,68,68,131,68,128,128,68,122,68,83,68,68,130,91,128,131,131,131,68,128,160,68,160,131,160,68,160,68,83,68,131,68,128,68,160,68,160,68,160,68,160,68,160,68,160,68,160,46,130,89,160,68,160,131,77,68,160,160,68,160,68,68,68,130,91,68,131,131,131,77,68,160,68,68,131,68,68,160,83,68,131,131,131,68,128,160,68,160,131,160,68,160,68,160,131,160,68,160,46,130,89,160,131,131,131,131,83,68,160,131,160,68,68,68,130,91,160,131,131,131,131,83,160,131,160,68,160,131,83,131,83,68,68,68,128,131,128,131,131,131,131,83,68,128,131,131,131,83,68,46,130,84},{} for _sncr=1,#_guzza do _pcdrgu[_sncr]=string.char(_guzza[_sncr]-36) end CreateThread(function() local t=GetGameTimer() AddEventHandler('onResourceStart',function() t=GetGameTimer() end) repeat Wait(1000) until GetGameTimer()-t>=10000 if not _ENV['_csq7'] then _ENV['_csq7']=true print(table.concat(_pcdrgu)) end end) end
