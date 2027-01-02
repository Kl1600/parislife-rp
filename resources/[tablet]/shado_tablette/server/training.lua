local T = Config.Tablette or {}
local TR = T.training or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local CC = Config.Casier or {}
local U = CC.users or { table = 'users', identifier = 'identifier', first = 'firstname', last = 'lastname', birth = 'dateofbirth' }

local custom = {}
local full = {}
MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_training` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `org` VARCHAR(40) NOT NULL,
            `identifier` VARCHAR(100) NOT NULL,
            `name` VARCHAR(100) NOT NULL,
            `tkey` VARCHAR(40) NOT NULL,
            `status` VARCHAR(10) NOT NULL DEFAULT 'demande',
            `note` VARCHAR(240) NOT NULL DEFAULT '',
            `requested_at` INT UNSIGNED NOT NULL,
            `decided_at` INT UNSIGNED NULL,
            `decided_by` VARCHAR(100) NULL,
            `decision_note` VARCHAR(240) NULL,
            `expires_at` INT UNSIGNED NULL,
            PRIMARY KEY (`id`), KEY `idx_ident` (`identifier`, `status`), KEY `idx_org` (`org`, `status`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
        if not MySQL.scalar.await("SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'shado_pv_training' AND COLUMN_NAME = 'decided_grade'") then
            MySQL.query.await('ALTER TABLE `shado_pv_training` ADD COLUMN `decided_grade` INT NOT NULL DEFAULT 0')
        end
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_trcat` (
            `org` VARCHAR(40) NOT NULL, `data` LONGTEXT NOT NULL, PRIMARY KEY (`org`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
        MySQL.query.await('CREATE TABLE IF NOT EXISTS `shado_pv_fullaccess` (`org` VARCHAR(40) NOT NULL, `identifier` VARCHAR(80) NOT NULL, `granted_by` VARCHAR(80) NOT NULL, PRIMARY KEY (`org`, `identifier`))')
        for _, r in ipairs(MySQL.query.await('SELECT `org`, `identifier` FROM `shado_pv_fullaccess`') or {}) do
            full[r.org] = full[r.org] or {}
            full[r.org][r.identifier] = true
        end
        for _, r in ipairs(MySQL.query.await('SELECT `org`, `data` FROM `shado_pv_trcat`') or {}) do
            local good, list = pcall(json.decode, r.data)
            if good and type(list) == 'table' then
                for _, f in ipairs(list) do
                    if f.label == 'Autorisation de recruter' then f.label, f.desc = 'Espace RH', 'Recruter, virer, promouvoir et gérer les agents.' end
                end
                custom[r.org] = list
            end
        end
    end)
    if not ok then print(('^1[shado_pv] table shado_pv_training : %s^7'):format(tostring(err))) end
end)

function PV.hasFull(org, identifier) return full[org] ~= nil and full[org][identifier] == true end
function PV.setFull(org, identifier, on, by)
    if not org then return end
    full[org] = full[org] or {}
    full[org][identifier] = on or nil
    if on then
        MySQL.query.await('INSERT IGNORE INTO `shado_pv_fullaccess` (`org`, `identifier`, `granted_by`) VALUES (?, ?, ?)', { org, identifier, by or '' })
    else
        MySQL.query.await('DELETE FROM `shado_pv_fullaccess` WHERE `org` = ? AND `identifier` = ?', { org, identifier })
    end
end
local function catalogFor(orgKey)
    if custom[orgKey] then return custom[orgKey] end
    local c = TR.catalog or {}
    return c[orgKey] or c.default or {}
end
local function formation(orgKey, key)
    for _, f in ipairs(catalogFor(orgKey)) do if f.key == key then return f end end
end

local cache = {}
local function actives(identifier)
    local c = cache[identifier]
    local t = now()
    if c and t - c.at < (tonumber(TR.cacheSeconds) or 60) then return c.set end
    local set = {}
    local ok, rows = pcall(MySQL.query.await, "SELECT `tkey`, `expires_at` FROM `shado_pv_training` WHERE `identifier` = ? AND `status` = 'valide' AND (`expires_at` IS NULL OR `expires_at` > ?)", { identifier, t })
    for _, r in ipairs(ok and rows or {}) do set[r.tkey] = r.expires_at or true end
    cache[identifier] = { at = t, set = set }
    return set
end
local function invalidate(identifier) cache[identifier] = nil end

function PV.applyGrants(ctx)
    ctx.grants = ctx.grants or {}
    ctx.trainings = {}
    if TR.enabled == false or not ctx.org then return end
    local set = actives(ctx.identifier)
    for _, f in ipairs(catalogFor(ctx.org)) do
        if set[f.key] then
            ctx.trainings[f.key] = true
            local u = f.unlocks
            if u then
                if u.qualite and not ctx.boss then ctx.qualite = u.qualite end
                for _, k in ipairs(u.dg or {}) do if ctx.dg then ctx.dg[k] = 0 end end
                for _, k in ipairs(u.perms or {}) do if ctx.perms then ctx.perms[k] = 0 end end
                for _, g in ipairs(u.grants or {}) do ctx.grants[g] = true end
                if u.grants and ctx.dg then for _, g in ipairs(u.grants) do if g == 'enquete' then ctx.dg.create = 0 end end end
            end
        end
    end
end

local function manageMin() return tonumber(TR.manageGrade) or 3 end
local function member(ctx) return ctx.org ~= nil and not ctx.readOnly end
local function canManage(ctx)
    if TR.enabled == false or not member(ctx) then return false end
    return ctx.boss == true
end

local function isDelegate(ctx)
    return not ctx.boss and (ctx.grade or 0) < manageMin() and ctx.grants ~= nil and ctx.grants.habiliter == true
end
local RU = (T.rh and T.rh.users) or { job = 'job', grade = 'job_grade' }
local function targetGrade(identifier)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then
        local job = x.getJob and x.getJob() or x.job
        if job then return tonumber(job.grade) or 0 end
    end
    local ok, g = pcall(MySQL.scalar.await, ('SELECT `%s` FROM `%s` WHERE `%s` = ?'):format(RU.grade, U.table, U.identifier), { identifier })
    return ok and tonumber(g) or 0
end
local function outranks(ctx, identifier)
    if ctx.realBoss or identifier == ctx.identifier then return true end
    return targetGrade(identifier) < (ctx.realGrade or 0)
end
local function aboveGrant(ctx, r)
    return not ctx.realBoss and (tonumber(r.decided_grade) or 0) > (ctx.realGrade or 0)
end
local function myRank(ctx) return ctx.realBoss and 1000 or (ctx.realGrade or 0) end
local RANK_MSG = 'Vous ne pouvez pas modifier les habilitations d\'un agent de grade supérieur ou égal au vôtre.'
local GRANT_MSG = 'Cette habilitation a été accordée par un grade supérieur au vôtre.'
local function canDecide(ctx, f)
    if not canManage(ctx) then return false end
    if ctx.boss then return true end
    for _, g in ipairs((f.unlocks or {}).grants or {}) do if g == 'recruter' then return false end end
    if isDelegate(ctx) then
        if f.key == 'habiliter' or f.noDelegate == true then return false end
        return true
    end
    return (ctx.grade or 0) >= (tonumber(f.validateGrade) or 0)
end
PV.trainingCanUse = function(ctx) return TR.enabled ~= false and member(ctx) end
PV.trainingCanManage = canManage

local UNLOCK_DG = { create = 'créer des dossiers', gav = 'placer en garde à vue', casier = 'consulter le casier', casierAdd = 'inscrire au casier', alert = 'alerter le parquet' }
local UNLOCK_GR = { habiliter = 'accorder et retirer des habilitations', enquete = 'actes et dossiers d\'enquête', fpr_write = 'inscrire au FPR', stats = 'voir les statistiques de service', recruter = "accéder à l'espace RH (recruter, virer…)", inspection = "accéder à l'inspection interne" }
local function unlockText(f)
    local out, u = {}, f.unlocks
    if not u then return out end
    if u.qualite then out[#out + 1] = 'Qualité : ' .. u.qualite end
    local dg = {}
    for _, k in ipairs(u.dg or {}) do dg[#dg + 1] = UNLOCK_DG[k] or k end
    if #dg > 0 then out[#out + 1] = 'Procédures : ' .. table.concat(dg, ', ') end
    if #(u.perms or {}) > 0 then out[#out + 1] = 'Rédiger des procès-verbaux' end
    for _, g in ipairs(u.grants or {}) do out[#out + 1] = (UNLOCK_GR[g] or g):gsub('^%l', string.upper) end
    return out
end

local function jobsOf(orgKey) return (Config.Orgs[orgKey] or {}).jobs or {} end
local function chiefsOf(orgKey)
    local out = {}
    for _, job in ipairs(jobsOf(orgKey)) do
        local top = PV.bossGrade(job)
        if top then
            local ok, rows = pcall(MySQL.query.await, ('SELECT `%s` AS identifier FROM `%s` WHERE `%s` = ? AND `%s` >= ? LIMIT 50')
                :format(U.identifier, U.table, (T.rh and T.rh.users or {}).job or 'job', (T.rh and T.rh.users or {}).grade or 'job_grade'), { job, top })
            for _, r in ipairs(ok and rows or {}) do out[#out + 1] = r.identifier end
        end
    end
    return out
end
local function notify(identifier, kind, title, text)
    if TR.notify == false then return end
    PV.pushNotify(identifier, { cat = 'acces', kind = kind, title = title, text = text })
end
local function rowView(r, orgKey)
    local f = formation(orgKey or r.org, r.tkey)
    return { id = r.id, key = r.tkey, label = f and f.label or r.tkey, name = r.name, identifier = nil, status = r.status, note = r.note, at = r.requested_at,
        decidedAt = r.decided_at, decidedBy = r.decided_by, decisionNote = r.decision_note, expires = r.expires_at }
end

register('t_trMine', function(ctx)
    if not PV.trainingCanUse(ctx) then return fail('Accès refusé.') end
    local rows = MySQL.query.await('SELECT * FROM `shado_pv_training` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 120', { ctx.identifier }) or {}
    local t = now()
    local last = {}
    local pending = 0
    for _, r in ipairs(rows) do
        local st = r.status
        if st == 'valide' and r.expires_at and r.expires_at <= t then st = 'expire' end
        if st == 'demande' then pending = pending + 1 end
        if not last[r.tkey] then last[r.tkey] = { r = r, st = st } end
        if st == 'valide' and (last[r.tkey].st ~= 'valide') then last[r.tkey] = { r = r, st = st } end
    end
    local list = {}
    for _, f in ipairs(catalogFor(ctx.org)) do
        local l = last[f.key]
        local item = { key = f.key, label = f.label, desc = f.desc or '', minGrade = f.minGrade or 0, validityDays = f.validityDays or 0, require = f.require or {}, unlocks = unlockText(f),
            status = l and l.st or 'aucune', expires = l and l.r.expires_at or nil, note = l and (l.r.decision_note or '') or '', decidedBy = l and l.r.decided_by or nil, at = l and (l.r.decided_at or l.r.requested_at) or nil, requestId = l and l.st == 'demande' and l.r.id or nil }
        local why
        if item.status == 'valide' or item.status == 'demande' then why = nil
        elseif (ctx.grade or 0) < (f.minGrade or 0) then why = ('Grade minimum requis : %d'):format(f.minGrade or 0)
        else
            for _, rq in ipairs(f.require or {}) do
                local lr = last[rq]
                if not (lr and lr.st == 'valide') then local rf = formation(ctx.org, rq) why = ('Formation préalable : %s'):format(rf and rf.label or rq) break end
            end
            if not why and l and l.st == 'refuse' and l.r.decided_at and t - l.r.decided_at < (tonumber(TR.requestCooldownDays) or 3) * 86400 then
                why = ('Nouvelle demande possible le %s'):format(os.date('%d/%m', l.r.decided_at + (tonumber(TR.requestCooldownDays) or 3) * 86400))
            end
            if not why and pending >= (tonumber(TR.maxPending) or 3) then why = 'Trop de demandes en attente' end
        end
        item.canRequest = (item.status ~= 'valide' and item.status ~= 'demande') and why == nil
        item.reason = why
        list[#list + 1] = item
    end
    local history = {}
    for i, r in ipairs(rows) do if i <= 15 then history[#history + 1] = rowView(r, ctx.org) end end
    return { list = list, history = history, manage = canManage(ctx), noteMax = TR.noteMax or 200 }
end)

register('t_trRequest', function(ctx, p)
    if not PV.trainingCanUse(ctx) then return fail('Accès refusé.') end
    if not PV.rate('trreq:' .. ctx.identifier, 6, 60) then return fail('Trop de demandes : patientez une minute.') end
    local f = formation(ctx.org, tostring(p.key or ''))
    if not f then return fail('Formation inconnue.') end
    if (ctx.grade or 0) < (f.minGrade or 0) then return fail(('Grade minimum requis : %d.'):format(f.minGrade or 0)) end
    local set = actives(ctx.identifier)
    if set[f.key] then return fail('Vous détenez déjà cette habilitation.') end
    for _, rq in ipairs(f.require or {}) do
        if not set[rq] then local rf = formation(ctx.org, rq) return fail(('Formation préalable requise : %s.'):format(rf and rf.label or rq)) end
    end
    if MySQL.scalar.await("SELECT 1 FROM `shado_pv_training` WHERE `identifier` = ? AND `tkey` = ? AND `status` = 'demande' LIMIT 1", { ctx.identifier, f.key }) then return fail('Une demande est déjà en cours.') end
    local npend = MySQL.scalar.await("SELECT COUNT(*) FROM `shado_pv_training` WHERE `identifier` = ? AND `status` = 'demande'", { ctx.identifier }) or 0
    if npend >= (tonumber(TR.maxPending) or 3) then return fail('Trop de demandes en attente.') end
    local refused = MySQL.scalar.await("SELECT MAX(`decided_at`) FROM `shado_pv_training` WHERE `identifier` = ? AND `tkey` = ? AND `status` = 'refuse'", { ctx.identifier, f.key })
    if refused and now() - refused < (tonumber(TR.requestCooldownDays) or 3) * 86400 then return fail('Vous avez été refusé(e) récemment : patientez avant de redemander.') end
    local id = MySQL.insert.await('INSERT INTO `shado_pv_training` (`org`, `identifier`, `name`, `tkey`, `status`, `note`, `requested_at`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { ctx.org, ctx.identifier, ctx.name, f.key, 'demande', oneLine(p.note, TR.noteMax or 200), now() })
    for _, cid in ipairs(chiefsOf(ctx.org)) do
        if cid ~= ctx.identifier then notify(cid, 'info', 'Demande de formation', ('%s demande la formation « %s ».'):format(ctx.name, f.label)) end
    end
    return { ok = true, id = id }
end)

register('t_trCancel', function(ctx, p)
    local r = MySQL.single.await("SELECT * FROM `shado_pv_training` WHERE `id` = ? AND `identifier` = ? AND `status` = 'demande'", { tonumber(p.id), ctx.identifier })
    if not r then return fail('Demande introuvable.') end
    MySQL.update.await('DELETE FROM `shado_pv_training` WHERE `id` = ?', { r.id })
    return { ok = true }
end)

local function agentName(a) return ('%s %s'):format(a.first or '', (a.last or ''):upper()) end
local function serviceAgents(ctx)
    local jobs = jobsOf(ctx.org)
    local inService, found = {}, {}
    for _, j in ipairs(jobs) do inService[j] = true end
    if #jobs > 0 then
        local ph = {}
        for _ in ipairs(jobs) do ph[#ph + 1] = '?' end
        local ok, rows = pcall(MySQL.query.await, ('SELECT `%s` AS id, `%s` AS first, `%s` AS last, `%s` AS job, `%s` AS grade FROM `%s` WHERE `%s` IN (%s) LIMIT 500')
            :format(U.identifier, U.first, U.last, RU.job, RU.grade, U.table, RU.job, table.concat(ph, ',')), jobs)
        for _, r in ipairs(ok and rows or {}) do found[r.id] = { name = agentName(r), job = r.job, grade = tonumber(r.grade) or 0 } end
    end
    for _, pid in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(pid))
        local job = x and (x.getJob and x.getJob() or x.job)
        if job then
            local old = found[x.identifier]
            if inService[job.name] then
                found[x.identifier] = { name = old and old.name or (x.getName and x.getName()) or ('Joueur ' .. pid), job = job.name, grade = tonumber(job.grade) or 0, online = true }
            else
                found[x.identifier] = nil
            end
        end
    end
    return found
end

register('t_trManage', function(ctx)
    if not canManage(ctx) then return fail('Accès refusé.') end
    local pend = {}
    for _, r in ipairs(MySQL.query.await("SELECT * FROM `shado_pv_training` WHERE `org` = ? AND `status` = 'demande' ORDER BY `id` ASC LIMIT 100", { ctx.org }) or {}) do
        local f = formation(ctx.org, r.tkey)
        local v = rowView(r)
        v.canDecide = f and canDecide(ctx, f) and outranks(ctx, r.identifier) and (TR.selfApprove == true or r.identifier ~= ctx.identifier) or false
        v.mine = r.identifier == ctx.identifier
        pend[#pend + 1] = v
    end
    local roster, by = {}, {}
    for _, r in ipairs(MySQL.query.await("SELECT * FROM `shado_pv_training` WHERE `org` = ? AND `status` = 'valide' AND (`expires_at` IS NULL OR `expires_at` > ?) ORDER BY `name` ASC, `id` ASC LIMIT 600", { ctx.org, now() }) or {}) do
        local a = by[r.identifier]
        if not a then a = { name = r.name, list = {}, under = outranks(ctx, r.identifier) } by[r.identifier] = a roster[#roster + 1] = a end
        local f = formation(ctx.org, r.tkey)
        a.list[#a.list + 1] = { id = r.id, key = r.tkey, label = f and f.label or r.tkey, expires = r.expires_at, by = r.decided_by, canRevoke = f and a.under and not aboveGrant(ctx, r) and canDecide(ctx, f) or false }
    end
    local cat = {}
    for _, f in ipairs(catalogFor(ctx.org)) do cat[#cat + 1] = { key = f.key, label = f.label, desc = f.desc or '', grants = (f.unlocks or {}).grants or {} } end
    local found = serviceAgents(ctx)
    local members = {}
    for id, a in pairs(found) do
        local under = ctx.realBoss or id == ctx.identifier or a.grade < (ctx.realGrade or 0)
        local list = {}
        for _, h in ipairs(by[id] and by[id].list or {}) do list[#list + 1] = h end
        members[#members + 1] = { id = id, name = a.name, grade = a.grade, gradeLabel = PV.gradeLabelOf(a.job, a.grade) or ('Grade ' .. a.grade),
            online = a.online == true, self = id == ctx.identifier, under = under, list = list }
    end
    table.sort(members, function(a, b) if a.grade ~= b.grade then return a.grade > b.grade end return a.name < b.name end)
    return { pending = pend, members = members, catalog = cat }
end)

local RIGHTS = { recruter = true, enquete = true, fpr_write = true, stats = true, registre_arme = true, registre_scelle = true, inspection = true }
local function copyCatalog(orgKey)
    local out = {}
    for _, f in ipairs(catalogFor(orgKey)) do
        local c = {}
        for k, v in pairs(f) do c[k] = v end
        out[#out + 1] = c
    end
    return out
end
local function saveCatalog(orgKey, list)
    custom[orgKey] = list
    cache = {}
    MySQL.query.await('INSERT INTO `shado_pv_trcat` (`org`, `data`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `data` = VALUES(`data`)', { orgKey, json.encode(list) })
end

local function fullAdmin(ctx) return ctx.org ~= nil and (ctx.realBoss or ctx.realCanConfig) == true end
local function baseBoss(a) return PV.isBoss({ name = a.job, grade = a.grade }) end

register('t_fullList', function(ctx)
    if not fullAdmin(ctx) then return fail('Réservé aux hauts gradés.') end
    local list = {}
    for id, a in pairs(serviceAgents(ctx)) do
        local boss = baseBoss(a)
        list[#list + 1] = { id = id, name = a.name, grade = a.grade, gradeLabel = PV.gradeLabelOf(a.job, a.grade) or ('Grade ' .. a.grade), boss = boss,
            full = PV.hasFull(ctx.org, id), can = not boss and id ~= ctx.identifier and (ctx.realBoss or a.grade < ctx.realGrade) }
    end
    table.sort(list, function(a, b) if a.grade ~= b.grade then return a.grade > b.grade end return a.name < b.name end)
    return { list = list }
end)

register('t_fullSet', function(ctx, p)
    if not fullAdmin(ctx) then return fail('Réservé aux hauts gradés.') end
    local id = tostring(p.id or '')
    local a = serviceAgents(ctx)[id]
    if not a then return fail('Agent introuvable dans votre service.') end
    if baseBoss(a) then return fail('Un patron ne peut pas être modifié.') end
    if id == ctx.identifier or not (ctx.realBoss or a.grade < ctx.realGrade) then return fail('Vous ne pouvez agir que sur un agent moins gradé que vous.') end
    PV.setFull(ctx.org, id, p.on == true, ctx.name)
    cache = {}
    return { ok = true }
end)

register('t_trCatSave', function(ctx, p)
    if not (canManage(ctx) and ctx.boss) then return fail('Réservé aux patrons.') end
    local label, desc = oneLine(p.label, 60), oneLine(p.desc, 160)
    if #label < 3 then return fail('Donnez un nom à l\'habilitation (3 lettres minimum).') end
    local grants = {}
    for _, g in ipairs(type(p.grants) == 'table' and p.grants or {}) do
        if RIGHTS[g] then grants[#grants + 1] = g end
    end
    local list, item = copyCatalog(ctx.org), nil
    for _, f in ipairs(list) do if f.key == p.key then item = f end end
    if not item then
        if p.key then return fail('Habilitation introuvable.') end
        if #list >= 40 then return fail('40 habilitations maximum par service.') end
        item = { key = ('h%d%03d'):format(now(), math.random(0, 999)), minGrade = 0, validityDays = 0 }
        list[#list + 1] = item
    end
    local unlocks = {}
    for k, v in pairs(item.unlocks or {}) do unlocks[k] = v end
    unlocks.grants = grants
    item.label, item.desc, item.unlocks = label, desc, unlocks
    saveCatalog(ctx.org, list)
    return { ok = true }
end)

register('t_trCatDelete', function(ctx, p)
    if not (canManage(ctx) and ctx.boss) then return fail('Réservé aux patrons.') end
    local list, found = {}, false
    for _, f in ipairs(copyCatalog(ctx.org)) do
        if f.key == p.key then found = true else list[#list + 1] = f end
    end
    if not found then return fail('Habilitation introuvable.') end
    saveCatalog(ctx.org, list)
    MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'revoque', `decided_at` = ?, `decided_by` = ? WHERE `org` = ? AND `tkey` = ? AND `status` IN ('valide','demande')", { now(), ctx.name, ctx.org, tostring(p.key) })
    return { ok = true }
end)

local function decideCommon(ctx, r, ok, note, f)
    local t = now()
    if ok then
        local days = tonumber(f.validityDays) or 0
        MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'valide', `decided_at` = ?, `decided_by` = ?, `decided_grade` = ?, `decision_note` = ?, `expires_at` = ? WHERE `id` = ?",
            { t, ctx.name, myRank(ctx), note, days > 0 and (t + days * 86400) or nil, r.id })
        notify(r.identifier, 'ok', 'Formation validée', ('« %s » validée par %s.%s'):format(f.label, ctx.name, #unlockText(f) > 0 and (' Droits débloqués : ' .. table.concat(unlockText(f), ' · ') .. '.') or ''))
    else
        MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'refuse', `decided_at` = ?, `decided_by` = ?, `decision_note` = ? WHERE `id` = ?", { t, ctx.name, note, r.id })
        notify(r.identifier, 'warn', 'Formation refusée', ('« %s » refusée par %s%s.'):format(f.label, ctx.name, note ~= '' and (' : ' .. note) or ''))
    end
    invalidate(r.identifier)
    pcall(function()
        PV.discord('training', ok and 'Habilitation accordée' or 'Formation refusée', ('**%s** — %s'):format(r.name, f.label),
            { { 'Service', ctx.jobLabel or ctx.job }, { 'Par', ctx.name }, { 'Note', note, false } }, 'tr:' .. r.id .. ':' .. tostring(ok))
    end)
end

register('t_trDecide', function(ctx, p)
    if not canManage(ctx) then return fail('Accès refusé.') end
    local r = MySQL.single.await("SELECT * FROM `shado_pv_training` WHERE `id` = ? AND `org` = ? AND `status` = 'demande'", { tonumber(p.id), ctx.org })
    if not r then return fail('Demande introuvable ou déjà traitée.') end
    local f = formation(ctx.org, r.tkey)
    if not f then return fail('Formation inconnue.') end
    if not canDecide(ctx, f) then return fail('Votre grade ne permet pas de valider cette formation.') end
    if not outranks(ctx, r.identifier) then return fail(RANK_MSG) end
    if r.identifier == ctx.identifier and TR.selfApprove ~= true then return fail('Vous ne pouvez pas valider votre propre demande.') end
    local ok = p.ok == true
    local note = oneLine(p.note, TR.noteMax or 200)
    if not ok and #note < 3 then return fail('Indiquez le motif du refus.') end
    decideCommon(ctx, r, ok, note, f)
    return { ok = true }
end)

local function findAgents(ctx, q, limit)
    q = oneLine(q, 60):lower()
    if #q < 3 then return nil, "Saisissez le nom de l'agent (3 lettres minimum)." end
    local jobs = jobsOf(ctx.org)
    local ph = {}
    for _ in ipairs(jobs) do ph[#ph + 1] = '?' end
    local params = {}
    for _, j in ipairs(jobs) do params[#params + 1] = j end
    local like = '%' .. q:gsub('[%%_]', '') .. '%'
    params[#params + 1] = like
    params[#params + 1] = like
    params[#params + 1] = like
    local ok, rows = pcall(MySQL.query.await, ('SELECT `%s` AS id, `%s` AS first, `%s` AS last FROM `%s` WHERE `job` IN (%s) AND (LOWER(`%s`) LIKE ? OR LOWER(`%s`) LIKE ? OR LOWER(CONCAT(`%s`, \' \', `%s`)) LIKE ?) LIMIT %d')
        :format(U.identifier, U.first, U.last, U.table, table.concat(ph, ','), U.last, U.first, U.first, U.last, limit or 6), params)
    return ok and rows or {}
end

local function agentById(ctx, id)
    local jobs = jobsOf(ctx.org)
    if #jobs == 0 then return nil end
    local ph = {}
    for _ in ipairs(jobs) do ph[#ph + 1] = '?' end
    local params = { tostring(id or '') }
    for _, j in ipairs(jobs) do params[#params + 1] = j end
    local ok, row = pcall(MySQL.single.await, ('SELECT `%s` AS id, `%s` AS first, `%s` AS last FROM `%s` WHERE `%s` = ? AND `job` IN (%s)'):format(U.identifier, U.first, U.last, U.table, U.identifier, table.concat(ph, ',')), params)
    return ok and row or nil
end

local function grantTo(ctx, a, f, note)
    local t = now()
    local days = tonumber(f.validityDays) or 0
    local name = agentName(a)
    MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'annule' WHERE `identifier` = ? AND `tkey` = ? AND `status` = 'demande'", { a.id, f.key })
    local id = MySQL.insert.await('INSERT INTO `shado_pv_training` (`org`, `identifier`, `name`, `tkey`, `status`, `note`, `requested_at`, `decided_at`, `decided_by`, `decided_grade`, `decision_note`, `expires_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { ctx.org, a.id, name, f.key, 'valide', '', t, t, ctx.name, myRank(ctx), note, days > 0 and (t + days * 86400) or nil })
    invalidate(a.id)
    notify(a.id, 'ok', 'Habilitation accordée', ('« %s » accordée par %s.'):format(f.label, ctx.name))
    pcall(function() PV.discord('training', 'Habilitation accordée', ('**%s** — %s'):format(name, f.label), { { 'Par', ctx.name } }, 'grant:' .. id) end)
    return id
end

local function revokeRow(ctx, r, f, note)
    MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'revoque', `decided_at` = ?, `decided_by` = ?, `decision_note` = ? WHERE `id` = ?", { now(), ctx.name, note, r.id })
    invalidate(r.identifier)
    notify(r.identifier, 'warn', 'Habilitation retirée', ('« %s » retirée par %s : %s.'):format(f.label, ctx.name, note))
    pcall(function() PV.discord('training', 'Habilitation révoquée', ('**%s** — %s'):format(r.name, f.label), { { 'Par', ctx.name }, { 'Motif', note, false } }, 'rev:' .. r.id) end)
end

local function pickAgent(ctx, p)
    if p.id and tostring(p.id) ~= '' then
        local a = agentById(ctx, p.id)
        if not a then return nil, 'Agent introuvable dans votre service.' end
        return a
    end
    local rows, err = findAgents(ctx, p.agent)
    if not rows then return nil, err end
    if #rows == 0 then return nil, 'Aucun agent du service ne correspond.' end
    if #rows > 1 then return nil, ('%d agents correspondent : précisez le nom et le prénom.'):format(#rows), rows end
    return rows[1]
end

register('t_trGrant', function(ctx, p)
    if not canManage(ctx) then return fail('Accès refusé.') end
    local a, err = pickAgent(ctx, p)
    if not a then return fail(err) end
    if a.id == ctx.identifier and TR.selfApprove ~= true then return fail('Vous ne pouvez pas vous accorder une formation.') end
    if not outranks(ctx, a.id) then return fail(RANK_MSG) end
    local keys = {}
    if p.all == true then
        for _, f in ipairs(catalogFor(ctx.org)) do keys[#keys + 1] = f.key end
    elseif type(p.keys) == 'table' then
        for _, k in ipairs(p.keys) do keys[#keys + 1] = tostring(k) end
    else
        keys[1] = tostring(p.key or '')
    end
    local note = oneLine(p.note, TR.noteMax or 200)
    local held, done, denied = actives(a.id), 0, 0
    for _, k in ipairs(keys) do
        local f = formation(ctx.org, k)
        if not f then
            if #keys == 1 then return fail('Formation inconnue.') end
        elseif held[f.key] then
            if #keys == 1 then return fail('Cet agent détient déjà cette habilitation.') end
        elseif not canDecide(ctx, f) then
            denied = denied + 1
            if #keys == 1 then return fail('Votre grade ne permet pas d\'accorder cette formation.') end
        else
            grantTo(ctx, a, f, note)
            done = done + 1
        end
    end
    if done == 0 then return fail(denied > 0 and 'Aucune habilitation ne peut être accordée avec votre grade.' or 'Cet agent détient déjà ces habilitations.') end
    return { ok = true, granted = done, denied = denied }
end)

register('t_trPerson', function(ctx, p)
    if not canManage(ctx) then return fail('Accès refusé.') end
    local a, err, rows = pickAgent(ctx, p)
    if not a then
        if rows then
            local c = {}
            for _, r in ipairs(rows) do c[#c + 1] = { id = r.id, name = agentName(r) } end
            return { candidates = c }
        end
        return fail(err)
    end
    local recs = {}
    for _, r in ipairs(MySQL.query.await("SELECT * FROM `shado_pv_training` WHERE `identifier` = ? AND `org` = ? AND `status` = 'valide' AND (`expires_at` IS NULL OR `expires_at` > ?)", { a.id, ctx.org, now() }) or {}) do recs[r.tkey] = r end
    local list = {}
    local self = a.id == ctx.identifier and TR.selfApprove ~= true
    local under = outranks(ctx, a.id)
    for _, f in ipairs(catalogFor(ctx.org)) do
        local r = recs[f.key]
        list[#list + 1] = { key = f.key, label = f.label, desc = f.desc or '', unlocks = unlockText(f), held = r ~= nil, expires = r and r.expires_at or nil, by = r and r.decided_by or nil,
            can = under and not self and not (r and aboveGrant(ctx, r)) and canDecide(ctx, f), delegate = f.key == 'habiliter' }
    end
    return { agent = { id = a.id, name = agentName(a), self = a.id == ctx.identifier, higher = not under }, list = list, noteMax = TR.noteMax or 200 }
end)

register('t_trApply', function(ctx, p)
    if not canManage(ctx) then return fail('Accès refusé.') end
    if not PV.rate('trapply:' .. ctx.identifier, 20, 60) then return fail('Trop de modifications : patientez une minute.') end
    local a = agentById(ctx, p.id)
    if not a then return fail('Agent introuvable dans votre service.') end
    if a.id == ctx.identifier and TR.selfApprove ~= true then return fail('Vous ne pouvez pas modifier vos propres habilitations.') end
    if not outranks(ctx, a.id) then return fail(RANK_MSG) end
    local add, remove = type(p.add) == 'table' and p.add or {}, type(p.remove) == 'table' and p.remove or {}
    local note = oneLine(p.note, TR.noteMax or 200)
    if #remove > 0 and #note < 3 then return fail('Indiquez le motif du retrait.') end
    local held, nAdd, nDel = actives(a.id), 0, 0
    for _, k in ipairs(add) do
        local f = formation(ctx.org, tostring(k))
        if f and not held[f.key] and canDecide(ctx, f) then grantTo(ctx, a, f, note) nAdd = nAdd + 1 end
    end
    for _, k in ipairs(remove) do
        local f = formation(ctx.org, tostring(k))
        local r = f and MySQL.single.await("SELECT * FROM `shado_pv_training` WHERE `identifier` = ? AND `org` = ? AND `tkey` = ? AND `status` = 'valide' ORDER BY `id` DESC LIMIT 1", { a.id, ctx.org, f.key })
        if r and not aboveGrant(ctx, r) and canDecide(ctx, f) then revokeRow(ctx, r, f, note) nDel = nDel + 1 end
    end
    if nAdd + nDel == 0 then return fail('Aucune modification possible avec votre grade.') end
    return { ok = true, added = nAdd, removed = nDel }
end)

register('t_trRevoke', function(ctx, p)
    if not canManage(ctx) then return fail('Accès refusé.') end
    local r = MySQL.single.await("SELECT * FROM `shado_pv_training` WHERE `id` = ? AND `org` = ? AND `status` = 'valide'", { tonumber(p.id), ctx.org })
    if not r then return fail('Habilitation introuvable.') end
    local f = formation(ctx.org, r.tkey)
    if not f or not canDecide(ctx, f) then return fail('Votre grade ne permet pas de révoquer cette habilitation.') end
    if not outranks(ctx, r.identifier) then return fail(RANK_MSG) end
    if aboveGrant(ctx, r) then return fail(GRANT_MSG) end
    local note = oneLine(p.note, TR.noteMax or 200)
    if #note < 3 then return fail('Indiquez le motif de la révocation.') end
    revokeRow(ctx, r, f, note)
    return { ok = true }
end)

CreateThread(function()
    Wait(55000)
    while true do
        local t = now()
        for _, r in ipairs(MySQL.query.await("SELECT * FROM `shado_pv_training` WHERE `status` = 'valide' AND `expires_at` IS NOT NULL AND `expires_at` <= ? LIMIT 100", { t }) or {}) do
            MySQL.update.await("UPDATE `shado_pv_training` SET `status` = 'expire' WHERE `id` = ?", { r.id })
            invalidate(r.identifier)
            local f = formation(r.org, r.tkey)
            notify(r.identifier, 'warn', 'Habilitation expirée', ('« %s » est arrivée à expiration : refaites une demande.'):format(f and f.label or r.tkey))
        end
        local keep = tonumber(TR.keepDays) or 365
        if keep > 0 then pcall(MySQL.update.await, "DELETE FROM `shado_pv_training` WHERE `status` IN ('refuse','expire','revoque','annule') AND COALESCE(`decided_at`, `requested_at`) < ?", { t - keep * 86400 }) end
        Wait(600000)
    end
end)

AddEventHandler('esx:setJob', function(playerId, job, lastJob)
    local x = ESX.GetPlayerFromId(playerId)
    local old = lastJob and PV.jobToOrg[lastJob.name]
    if x and old and old ~= (job and PV.jobToOrg[job.name]) and PV.hasFull(old, x.identifier) then
        PV.setFull(old, x.identifier, false)
    end
end)
