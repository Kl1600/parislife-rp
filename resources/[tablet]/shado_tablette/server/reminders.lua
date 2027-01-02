local T = Config.Tablette or {}
local RM = T.remind or {}
local now, oneLine = PV.now, PV.oneLine

MySQL.ready(function()
    pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_remind` (
            `kind` VARCHAR(16) NOT NULL,
            `ref_id` INT UNSIGNED NOT NULL,
            `stamp` INT UNSIGNED NOT NULL DEFAULT 0,
            `n` INT UNSIGNED NOT NULL DEFAULT 1,
            `last_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`kind`, `ref_id`, `stamp`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
end)

local function sent(kind, ref, stamp)
    return MySQL.single.await('SELECT `n`, `last_at` FROM `shado_pv_remind` WHERE `kind` = ? AND `ref_id` = ? AND `stamp` = ?', { kind, ref, stamp or 0 })
end
local function mark(kind, ref, stamp)
    MySQL.update.await('INSERT INTO `shado_pv_remind` (`kind`, `ref_id`, `stamp`, `n`, `last_at`) VALUES (?, ?, ?, 1, ?) ON DUPLICATE KEY UPDATE `n` = `n` + 1, `last_at` = VALUES(`last_at`)',
        { kind, ref, stamp or 0, now() })
end

local function chiefs(orgKey, minGrade)
    local org = Config.Orgs[orgKey]
    local out = {}
    if not org or #(org.jobs or {}) == 0 then return out end
    local ph = {}
    for _ in ipairs(org.jobs) do ph[#ph + 1] = '?' end
    local params = { minGrade }
    for _, j in ipairs(org.jobs) do params[#params + 1] = j end
    local ok, rows = pcall(MySQL.query.await, ('SELECT `identifier` FROM `users` WHERE `job_grade` >= ? AND `job` IN (%s) LIMIT 200'):format(table.concat(ph, ',')), params)
    for _, r in ipairs(ok and rows or {}) do out[#out + 1] = r.identifier end
    return out
end

local function parties(d)
    local list, seen = {}, {}
    for _, id in ipairs({ d.created_id or '', d.parquet_id or '', d.juge_id or '' }) do
        if id ~= '' and not seen[id] then seen[id] = true list[#list + 1] = id end
    end
    return list
end

local function plaintes()
    local C = RM.plaintes or {}
    if C.enabled == false then return end
    local sts = C.statuses or { 'enregistree', 'traitement' }
    local ph = {}
    for _ in ipairs(sts) do ph[#ph + 1] = '?' end
    local t = now()
    local params = {}
    for _, s in ipairs(sts) do params[#params + 1] = s end
    params[#params + 1] = t - (tonumber(C.afterDays) or 3) * 86400
    local rows = MySQL.query.await(('SELECT `id`, `number`, `org`, `status`, `infraction`, `assignee_id`, `updated_at` FROM `shado_pv_plaintes` WHERE `status` IN (%s) AND `updated_at` <= ? ORDER BY `updated_at` ASC LIMIT 100'):format(table.concat(ph, ',')), params) or {}
    for _, r in ipairs(rows) do
        local s = sent('plainte', r.id, 0)
        local due = not s or (s.n < (tonumber(C.maxReminders) or 3) and t - s.last_at >= (tonumber(C.repeatDays) or 2) * 86400)
        if due then
            local days = math.floor((t - r.updated_at) / 86400)
            local n = { cat = 'systeme', kind = 'warn', title = 'Plainte sans suite' }
            n.text = ('%s%s : aucune évolution depuis %d jour%s (%s).'):format(r.number, r.infraction ~= '' and (' — ' .. r.infraction) or '', days, days > 1 and 's' or '', r.status == 'enregistree' and 'non prise en charge' or 'en traitement')
            local to, seen = {}, {}
            if (r.assignee_id or '') ~= '' then to[#to + 1] = r.assignee_id seen[r.assignee_id] = true end
            if C.orgChief ~= false or #to == 0 then
                for _, id in ipairs(chiefs(r.org, tonumber(C.minGrade) or 2)) do if not seen[id] then seen[id] = true to[#to + 1] = id end end
            end
            for _, id in ipairs(to) do PV.pushNotify(id, n) end
            mark('plainte', r.id, 0)
        end
    end
end

local function mandats()
    local C = RM.mandats or {}
    if C.enabled == false then return end
    local t = now()
    local lead = (tonumber(C.beforeHours) or 48) * 3600
    local rows = MySQL.query.await("SELECT m.`id`, m.`kind`, m.`nom_k`, m.`prenom_k`, m.`expires_at`, d.`id` AS `did`, d.`number`, d.`created_id`, d.`parquet_id`, d.`juge_id` FROM `shado_pv_mandats` m JOIN `shado_pv_dossiers` d ON d.`id` = m.`dossier_id` WHERE m.`status` = 'actif' AND m.`expires_at` IS NOT NULL AND m.`expires_at` <= ? LIMIT 200", { t + lead }) or {}
    for _, m in ipairs(rows) do
        local expired = m.expires_at <= t
        local kind = expired and 'mand_exp' or 'mand_soon'
        if (not expired or C.expiredToo ~= false) and not sent(kind, m.id, m.expires_at) then
            local who = ('%s %s'):format((m.nom_k or ''):upper(), m.prenom_k or '')
            local left = m.expires_at - t
            local n = { cat = 'mandat', kind = expired and 'danger' or 'warn', dossierId = m.did, at = m.expires_at,
                title = expired and 'Mandat expiré' or 'Mandat bientôt expiré',
                text = expired and ('Le mandat (%s) visant %s est arrivé à expiration — dossier %s.'):format(m.kind, who, m.number)
                    or ('Le mandat (%s) visant %s expire dans %d h — dossier %s.'):format(m.kind, who, math.max(1, math.ceil(left / 3600)), m.number) }
            for _, id in ipairs(parties(m)) do PV.pushNotify(id, n) end
            mark(kind, m.id, m.expires_at)
        end
    end
end

local function audiences()
    local C = RM.audiences or {}
    if C.enabled == false or C.tomorrow == false then return end
    local d = os.date('*t')
    if d.hour < (tonumber(C.hour) or 18) then return end
    local t0 = os.time({ year = d.year, month = d.month, day = d.day + 1, hour = 0 })
    local rows = MySQL.query.await("SELECT a.`id`, a.`kind`, a.`starts_at`, a.`room`, d.`id` AS `did`, d.`number`, d.`created_id`, d.`parquet_id`, d.`juge_id` FROM `shado_pv_audiences` a JOIN `shado_pv_dossiers` d ON d.`id` = a.`dossier_id` WHERE a.`status` = 'prevue' AND a.`starts_at` >= ? AND a.`starts_at` < ? LIMIT 200", { t0, t0 + 86400 }) or {}
    for _, a in ipairs(rows) do
        if not sent('aud_demain', a.id, a.starts_at) then
            local label = a.kind
            for _, h in ipairs(Config.Justice.hearings or {}) do if h.key == a.kind then label = h.label end end
            local n = { cat = 'audience', kind = 'audience', dossierId = a.did, at = a.starts_at, title = 'Audience demain',
                text = ('%s demain à %s — dossier %s%s.'):format(label, os.date('%H:%M', a.starts_at), a.number, a.room ~= '' and (' · ' .. a.room) or '') }
            local list = parties(a)
            for _, l in ipairs(MySQL.query.await("SELECT `lawyer_id` FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` = 'accepted'", { a.did }) or {}) do list[#list + 1] = l.lawyer_id end
            for _, id in ipairs(list) do PV.pushNotify(id, n) end
            mark('aud_demain', a.id, a.starts_at)
        end
    end
end

CreateThread(function()
    if RM.enabled == false then return end
    Wait(40000)
    while true do
        for name, fn in pairs({ plaintes = plaintes, mandats = mandats, audiences = audiences }) do
            local ok, err = pcall(fn)
            if not ok then print(('^1[shado_pv] Rappels (%s) : %s^7'):format(name, tostring(err))) end
        end
        pcall(MySQL.update.await, 'DELETE FROM `shado_pv_remind` WHERE `last_at` < ?', { now() - 90 * 86400 })
        Wait(math.max(60, tonumber(RM.interval) or 300) * 1000)
    end
end)
