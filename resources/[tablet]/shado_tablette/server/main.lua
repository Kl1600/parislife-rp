MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[
            CREATE TABLE IF NOT EXISTS `shado_pv` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `org` VARCHAR(40) NOT NULL,
                `year` SMALLINT NOT NULL,
                `seq` INT UNSIGNED NOT NULL,
                `number` VARCHAR(40) NOT NULL,
                `status` VARCHAR(10) NOT NULL DEFAULT 'draft',
                `type` VARCHAR(64) NOT NULL,
                `procedure_no` VARCHAR(64) NOT NULL DEFAULT '',
                `affaire` VARCHAR(160) NOT NULL DEFAULT '',
                `infraction` VARCHAR(160) NOT NULL DEFAULT '',
                `objet` VARCHAR(200) NOT NULL DEFAULT '',
                `unit` VARCHAR(400) NOT NULL DEFAULT '',
                `person` LONGTEXT NULL,
                `extra` LONGTEXT NULL,
                `content` LONGTEXT NULL,
                `signatures` LONGTEXT NULL,
                `author_id` VARCHAR(100) NOT NULL,
                `author` VARCHAR(100) NOT NULL,
                `author_grade` VARCHAR(100) NOT NULL DEFAULT '',
                `author_qualite` VARCHAR(150) NOT NULL DEFAULT '',
                `created_at` INT UNSIGNED NOT NULL,
                `updated_at` INT UNSIGNED NOT NULL,
                `closed_at` INT UNSIGNED NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `uniq_org_year_seq` (`org`, `year`, `seq`),
                KEY `idx_author` (`author_id`),
                KEY `idx_status` (`status`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        ]])

        MySQL.query.await([[
            CREATE TABLE IF NOT EXISTS `shado_pv_copies` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `pv_id` INT UNSIGNED NOT NULL,
                `holder_id` VARCHAR(100) NOT NULL,
                `holder_name` VARCHAR(100) NOT NULL,
                `issued_by` VARCHAR(100) NOT NULL,
                `created_at` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`id`),
                KEY `idx_pv` (`pv_id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        ]])
    end)
    if not ok then
        print(('^1[shado_pv] Impossible de créer les tables : %s^7'):format(tostring(err)))
    end
end)

PV = PV or {}

local function now() return os.time() end

local function decode(raw, default)
    if type(raw) ~= 'string' or raw == '' then return default end
    local ok, value = pcall(json.decode, raw)
    if ok and type(value) == 'table' then return value end
    return default
end

local function utf8cut(value, max)
    if #value <= max then return value end
    local s = value:sub(1, max)
    local i = #s
    while i > 0 do
        local b = s:byte(i)
        if b >= 0x80 and b < 0xC0 then i = i - 1 else break end
    end
    if i > 0 then
        local b = s:byte(i)
        local need = b >= 0xF0 and 4 or b >= 0xE0 and 3 or b >= 0xC0 and 2 or 1
        if #s - i + 1 < need then s = s:sub(1, i - 1) end
    end
    return s
end

local function str(value, max)
    if type(value) ~= 'string' then return '' end
    value = value:gsub('\r', ''):gsub('%c', function(c) return c == '\n' and c or '' end)
    value = value:gsub('^%s+', ''):gsub('%s+$', '')
    return utf8cut(value, max)
end

local function oneLine(value, max)
    return (str(value, max):gsub('[\n\t]', ' '))
end

local typesByKey = {}
for _, t in ipairs(Config.Types or {}) do typesByKey[t.key] = t end

local cadresByKey = {}
for _, c in ipairs(Config.Cadres or {}) do cadresByKey[c.key] = c end

local function logWebhook(title, description)
    if ShadoLogActive() then return ShadoLog(title, description) end
    if not Config.Webhook or Config.Webhook == '' then return end
    PerformHttpRequest(Config.Webhook, function() end, 'POST', json.encode({
        username = 'SHADO PV',
        embeds = { { title = title, description = description, color = 3447003, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') } },
    }), { ['Content-Type'] = 'application/json' })
end

local jobToOrg = {}
for key, org in pairs(Config.Orgs) do
    for _, job in ipairs(org.jobs or {}) do jobToOrg[job] = key end
end

local function rpName(xPlayer)
    local first = xPlayer.get and xPlayer.get('firstName')
    local last = xPlayer.get and xPlayer.get('lastName')
    if first and last and first ~= '' and last ~= '' then
        return ('%s %s'):format(first, last:upper())
    end
    return xPlayer.getName and xPlayer.getName() or GetPlayerName(xPlayer.source)
end

local topCache = {}

local function jobsTable()
    if ESX.GetJobs then return ESX.GetJobs() or {} end
    return ESX.Jobs or {}
end

function PV.topGrade(name)
    local job = jobsTable()[name]
    local top
    if job and job.grades then
        for key in pairs(job.grades) do
            local g = tonumber(key)
            if g and (not top or g > top) then top = g end
        end
    end
    if top then return top end
    if topCache[name] == nil then
        local ok, row = pcall(MySQL.single.await, 'SELECT MAX(`grade`) AS g FROM `job_grades` WHERE `job_name` = ?', { name })
        topCache[name] = ok and row and tonumber(row.g) or false
    end
    return topCache[name] or nil
end

function PV.gradeLabelOf(name, grade)
    local job = jobsTable()[name]
    local g = job and job.grades and (job.grades[tostring(grade)] or job.grades[grade])
    return g and g.label or nil
end

function PV.bossGrade(name)
    local top = PV.topGrade(name)
    if not top then return nil end
    local list, seen = {}, {}
    local job = jobsTable()[name]
    for key in pairs(job and job.grades or {}) do
        local g = tonumber(key)
        if g and not seen[g] then seen[g] = true; list[#list + 1] = g end
    end
    if #list == 0 then
        local ok, rows = pcall(MySQL.query.await, 'SELECT DISTINCT `grade` AS g FROM `job_grades` WHERE `job_name` = ?', { name })
        for _, r in ipairs(ok and rows or {}) do list[#list + 1] = tonumber(r.g) end
    end
    if #list == 0 then return top end
    table.sort(list, function(a, b) return a > b end)
    return list[math.min(Config.BossGrades or 3, #list)]
end

function PV.isBoss(job)
    if tostring(job.grade_name or '') == 'boss' then return true end
    local min = PV.bossGrade(job.name)
    return min ~= nil and (tonumber(job.grade) or 0) >= min
end

function PV.toast(src, text, kind, title)
    TriggerClientEvent('shado_pv:notify', src, { cat = 'systeme', kind = kind or 'info', title = title or 'Tablette', text = text })
end

local function A() return PV.access end

local function qualiteFor(org, grade)
    local label
    for _, q in ipairs(org.qualites or {}) do
        if grade >= q.grade then label = q.label end
    end
    return label
end

local function getContext(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil, 'Joueur introuvable.' end

    local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
    if not job then return nil, 'Accès refusé.' end

    if Config.RequireDuty and (job.onDuty == false or tostring(job.name):sub(1, 3) == 'off') then
        return nil, 'Vous devez être en service.'
    end

    local identifier = xPlayer.identifier
    if PV.accountBlocked then
        local blocked = PV.accountBlocked(identifier)
        if blocked then return nil, blocked end
    end
    local grade = tonumber(job.grade) or 0
    local ctx = {
        src = src,
        xPlayer = xPlayer,
        identifier = identifier,
        job = job.name,
        grade = grade,
        gradeLabel = job.grade_label or job.grade_name or '',
        name = rpName(xPlayer),
        shared = {},
        boss = PV.isBoss(job),
        jobLabel = job.label or job.name,
    }
    ctx.canConfig = A().isManager(job.name, grade)

    local orgKey = jobToOrg[job.name]
    ctx.realBoss, ctx.realGrade, ctx.realCanConfig = ctx.boss, grade, ctx.canConfig
    if not ctx.boss and orgKey and PV.hasFull and PV.hasFull(orgKey, identifier) then
        grade = math.max(grade, PV.topGrade(job.name) or grade)
        ctx.boss, ctx.grade, ctx.canConfig = true, grade, true
    end
    local rankGrade = grade
    if ctx.boss then
        ctx.grade = math.max(ctx.grade, PV.topGrade(job.name) or ctx.grade)
    end
    local jr = (not orgKey) and PV.justiceRole and PV.justiceRole(job.name, grade) or nil
    if orgKey then
        local org = Config.Orgs[orgKey]
        local acc = A()
        local function th(key, default) return acc.threshold(orgKey, identifier, key, default) end
        local perms = {
            view = acc.setting(orgKey, 'perms.view', org.perms.view or 0),
            create = th('perms.create', org.perms.create or 0),
            editOthers = th('perms.editOthers', org.perms.editOthers or 99),
            delete = th('perms.delete', org.perms.delete or 99),
        }
        if not (Config.Tablette and Config.Tablette.allGrades ~= false) and grade < perms.view and not ctx.canConfig then return nil, 'Accès refusé.' end
        ctx.org, ctx.orgCfg, ctx.perms = orgKey, org, perms
        ctx.judicial = org.judicial ~= false
        ctx.scope = orgKey
        local J = Config.Justice
        local judicialOn = ctx.judicial and J and J.enabled
        ctx.feat = {
            copies = Config.Copies.enabled and acc.feature(orgKey, 'copies'),
            casier = acc.feature(orgKey, 'casier'),
            gav = judicialOn and acc.feature(orgKey, 'gav') or false,
            parquetAlert = judicialOn and acc.feature(orgKey, 'parquetAlert') or false,
        }
        ctx.copyMin = ctx.feat.copies and th('copy', Config.Copies.minGrade and Config.Copies.minGrade[orgKey] or 0) or nil
        ctx.dg = {
            create = th('dossier.create', J and J.createGrade or 2),
            gav = th('dossier.gav', J and J.gavGrade or 4),
            alert = th('dossier.alertParquet', 0),
            casier = th('dossier.casier', (org.judicial == false) and 0 or (J and J.casierGrade or 2)),
            casierAdd = th('dossier.casierAdd', Config.Casier and Config.Casier.addGrade or 4),
        }
        ctx.qualite = qualiteFor(org, rankGrade) or ''
        local top = PV.topGrade(job.name)
        if tostring(job.grade_name or '') == 'boss' or (top and rankGrade >= top) then ctx.qualite = org.bossQualite or ctx.qualite end
        if PV.applyGrants then PV.applyGrants(ctx) end
    elseif jr then
        ctx.readOnly = true
        ctx.perms = {}
        ctx.jrole, ctx.jlabel, ctx.jchief = jr.role, jr.label, (jr.chief == true) or ctx.boss
        ctx.scope = job.name
        ctx.qualite = jr.label
    elseif Config.ReadOnlyJobs and Config.ReadOnlyJobs[job.name] then
        ctx.readOnly = true
        ctx.perms = {}
    else
        return nil, 'Accès refusé.'
    end

    ctx.canConfig = ctx.canConfig and ctx.scope ~= nil

    for key, org in pairs(Config.Orgs) do
        for _, shared in ipairs(org.shareWith or {}) do
            if shared == job.name then ctx.shared[key] = true end
        end
    end

    return ctx
end

local function allowedTypes(ctx)
    local list = {}
    if ctx.readOnly then return list end
    if not ctx.boss and ctx.grade < (ctx.perms.create or 0) then return list end
    local enq = {}
    if ctx.grants and ctx.grants.enquete then
        for _, c in ipairs((Config.TypeGrades or {}).enqueteCategories or {}) do enq[c] = true end
    end
    for _, t in ipairs(Config.Types) do
        local base = t.access and t.access[ctx.org]
        local min = base ~= nil and A().threshold(ctx.org, ctx.identifier, 'type.' .. t.key, base) or nil
        if min ~= nil and (ctx.boss or ctx.grade >= min or enq[t.category or ''] == true) then list[#list + 1] = t.key end
    end
    return list
end

local function canCopy(ctx)
    if ctx.readOnly or not Config.Copies.enabled then return false end
    local min = ctx.copyMin
    return ctx.boss or (min ~= nil and ctx.grade >= min)
end

local function canView(ctx, row)
    if ctx.jrole == 'avocat' then
        return row.status == 'closed' and PV.defenseCanSee ~= nil and PV.defenseCanSee(ctx, row.id)
    end
    if ctx.readOnly then return row.status == 'closed' end
    if row.org == ctx.org then
        return row.status == 'closed' or row.author_id == ctx.identifier or ctx.boss or ctx.grade >= (ctx.perms.editOthers or 99)
    end
    return row.status == 'closed' and ctx.shared[row.org] == true
end

local function canEdit(ctx, row)
    if ctx.readOnly or row.org ~= ctx.org or row.status ~= 'draft' then return false end
    if not ctx.boss and ctx.grade < (ctx.perms.create or 0) then return false end
    return row.author_id == ctx.identifier or ctx.boss or ctx.grade >= (ctx.perms.editOthers or 99)
end

local function canDelete(ctx, row)
    if ctx.readOnly or row.org ~= ctx.org then return false end
    if ctx.boss or ctx.grade >= (ctx.perms.delete or 99) then return true end
    return row.status == 'draft' and row.author_id == ctx.identifier
end

local function out(row, ctx, light)
    local pv = {
        id = row.id,
        seq = row.seq,
        org = row.org,
        number = row.number,
        status = row.status,
        type = row.type,
        procedure = row.procedure_no,
        affaire = row.affaire,
        infraction = row.infraction,
        objet = row.objet,
        unit = row.unit,
        person = decode(row.person, {}),
        extra = decode(row.extra, {}),
        author = row.author,
        authorGrade = row.author_grade,
        authorQualite = row.author_qualite,
        createdAt = row.created_at,
        updatedAt = row.updated_at,
        closedAt = row.closed_at,
        canEdit = ctx and canEdit(ctx, row) or false,
        canDelete = ctx and canDelete(ctx, row) or false,
        mine = ctx and row.author_id == ctx.identifier or false,
    }
    if light then
        pv.signatures = {}
    else
        pv.content = row.content or ''
        pv.signatures = decode(row.signatures, {})
    end
    return pv
end

local function fetch(id)
    if type(id) ~= 'number' then return nil end
    return MySQL.single.await('SELECT * FROM `shado_pv` WHERE `id` = ?', { id })
end

local function fetchVisible(ctx, id)
    local row = fetch(id)
    if not row then return nil, 'Procès-verbal introuvable.' end
    if not canView(ctx, row) then return nil, 'Accès refusé.' end
    return row
end

local function fetchEditable(ctx, id)
    local row, err = fetchVisible(ctx, id)
    if not row then return nil, err end
    if not canEdit(ctx, row) then return nil, 'Ce procès-verbal ne peut pas être modifié.' end
    return row
end

local function makeNumber(org, year, seq)
    local fmt = org.numberFormat or '{prefix}-{yy}-{seq}'
    local map = {
        prefix = org.prefix or '',
        yy = ('%02d'):format(year % 100),
        yyyy = tostring(year),
        seq = ('%05d'):format(seq),
    }
    return (fmt:gsub('{(%w+)}', function(k) return map[k] or '' end))
end

local PROC_LETTER = { police = 'P', gendarmerie = 'G', municipale = 'M' }
local function makeProcedureNo(orgKey, year, seq)
    return ('%s %02d %03d %04d/%d'):format(PROC_LETTER[orgKey] or 'P', year % 100, tonumber(os.date('%j')), seq, seq % 9 + 1)
end

local function cleanPerson(p)
    p = type(p) == 'table' and p or {}
    return {
        civilite = p.civilite == 'Mme' and 'Mme' or 'M.',
        nom = oneLine(p.nom, 60),
        prenom = oneLine(p.prenom, 60),
        naissance = oneLine(p.naissance, 20),
        lieu_naissance = oneLine(p.lieu_naissance, 80),
        nationalite = oneLine(p.nationalite, 40),
        adresse = oneLine(p.adresse, 160),
        telephone = oneLine(p.telephone, 30),
        profession = oneLine(p.profession, 80),
    }
end

local function cleanExtra(e)
    e = type(e) == 'table' and e or {}
    local cadre = type(e.cadre) == 'string' and cadresByKey[e.cadre] and e.cadre or ''
    return {
        cadre = cadre,
        date_faits = oneLine(e.date_faits, 60),
        lieu_faits = oneLine(e.lieu_faits, 160),
        vehicule = oneLine(e.vehicule, 120),
        intro = oneLine(e.intro, 500),
        sigLabel = oneLine(e.sigLabel, 60),
        authorName = oneLine(e.authorName, 80),
        authorGrade = oneLine(e.authorGrade, 80),
        typeLabel = oneLine(e.typeLabel, 80),
        cadreText = oneLine(e.cadreText, 160),
    }
end

local function cleanContent(content)
    return str(content, Config.MaxContentLength or 30000)
end

local function validSignature(sig)
    return type(sig) == 'string' and #sig <= 400000
        and sig:match('^data:image/png;base64,[%w+/=]+$') ~= nil
end

PV.validSignature = validSignature

local function listQuery(ctx, filters)
    filters = type(filters) == 'table' and filters or {}
    local where, params = {}, {}

    local vis = {}
    if ctx.jrole == 'avocat' then

        vis[#vis + 1] = [[(`status` = 'closed' AND `id` IN (SELECT l.`pv_id` FROM `shado_pv_links` l
            JOIN `shado_pv_lawyers` w ON w.`dossier_id` = l.`dossier_id`
            WHERE w.`lawyer_id` = ? AND w.`status` = 'accepted' AND l.`defense` = 1))]]
        params[#params + 1] = ctx.identifier
    elseif ctx.readOnly then
        vis[#vis + 1] = "`status` = 'closed'"
    else
        if ctx.boss or ctx.grade >= (ctx.perms.editOthers or 99) then
            vis[#vis + 1] = '`org` = ?'
            params[#params + 1] = ctx.org
        else
            vis[#vis + 1] = "(`org` = ? AND (`status` = 'closed' OR `author_id` = ?))"
            params[#params + 1] = ctx.org
            params[#params + 1] = ctx.identifier
        end
        local shared = {}
        for key in pairs(ctx.shared) do shared[#shared + 1] = key end
        if #shared > 0 then
            local marks = {}
            for i, key in ipairs(shared) do marks[i] = '?' params[#params + 1] = key end
            vis[#vis + 1] = ("(`status` = 'closed' AND `org` IN (%s))"):format(table.concat(marks, ','))
        end
    end
    where[#where + 1] = '(' .. table.concat(vis, ' OR ') .. ')'

    if type(filters.type) == 'string' and filters.type ~= '' then
        where[#where + 1] = '`type` = ?'
        params[#params + 1] = filters.type
    end
    if filters.status == 'draft' or filters.status == 'closed' then
        where[#where + 1] = '`status` = ?'
        params[#params + 1] = filters.status
    end
    if filters.mine == true then
        where[#where + 1] = '`author_id` = ?'
        params[#params + 1] = ctx.identifier
    end
    if type(filters.q) == 'string' and filters.q:gsub('%s', '') ~= '' then
        local like = '%' .. filters.q:sub(1, 60):gsub('[\\%%_]', '\\%0') .. '%'
        where[#where + 1] = '(`number` LIKE ? OR `objet` LIKE ? OR `affaire` LIKE ? OR `procedure_no` LIKE ? OR `infraction` LIKE ? OR `author` LIKE ? OR `person` LIKE ?)'
        for _ = 1, 7 do params[#params + 1] = like end
    end

    local sql = ('SELECT * FROM `shado_pv` WHERE %s ORDER BY `id` DESC LIMIT %d'):format(
        table.concat(where, ' AND '), math.floor(Config.ListLimit or 150))
    return MySQL.query.await(sql, params) or {}
end

local function dutyContext(src)
    local ctx, err = getContext(src)
    if not ctx then return nil, err end
    local denied = PV.dutyGate and PV.dutyGate(ctx.identifier, ctx.job)
    if denied then return nil, denied end
    return ctx
end

ESX.RegisterServerCallback('shado_pv:init', function(src, cb)
    local ctx, err = getContext(src)
    if not ctx then return cb({ error = err }) end

    local list = {}
    for _, row in ipairs(listQuery(ctx, {})) do list[#list + 1] = out(row, ctx, true) end

    cb({
        me = {
            name = ctx.name, org = ctx.org, gradeLabel = ctx.jlabel or ctx.gradeLabel, qualite = ctx.qualite,
            jrole = ctx.jrole, boss = ctx.boss, jobLabel = ctx.jobLabel,
        },
        justice = PV.justiceInit and PV.justiceInit(ctx) or nil,
        perms = {
            readOnly = ctx.readOnly or false,
            canCreate = not ctx.readOnly and #allowedTypes(ctx) > 0,
            canCopy = canCopy(ctx),
            canConfig = ctx.canConfig == true,
            personSignMandatory = Config.PersonSignMandatory ~= false,
            types = allowedTypes(ctx),
        },
        list = list,
    })
end)

ESX.RegisterServerCallback('shado_pv:list', function(src, cb, payload)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    local list = {}
    for _, row in ipairs(listQuery(ctx, payload)) do list[#list + 1] = out(row, ctx, true) end
    cb({ list = list })
end)

ESX.RegisterServerCallback('shado_pv:get', function(src, cb, payload)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    local row, rerr = fetchVisible(ctx, payload and payload.id)
    if not row then return cb({ error = rerr }) end
    cb({ pv = out(row, ctx) })
end)

ESX.RegisterServerCallback('shado_pv:create', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    if type(p) ~= 'table' then return cb({ error = 'Requête invalide.' }) end

    local t = typesByKey[p.type]
    local allowed = false
    for _, key in ipairs(allowedTypes(ctx)) do if key == p.type then allowed = true end end
    if not t or not allowed then return cb({ error = 'Votre grade ne permet pas de rédiger ce type de procès-verbal.' }) end

    local year = tonumber(os.date('%Y'))
    local ts = now()
    local person, extra = cleanPerson(p.person), cleanExtra(p.extra)

    for _ = 1, 8 do
        local seq = (MySQL.scalar.await('SELECT MAX(`seq`) FROM `shado_pv` WHERE `org` = ? AND `year` = ?',
            { ctx.org, year }) or 0) + 1
        local number = makeNumber(ctx.orgCfg, year, seq)
        local procedure = oneLine(p.procedure, 64)
        if procedure == '' or procedure == '__PROC__' then procedure = makeProcedureNo(ctx.org, year, seq) end

        local ok, id = pcall(MySQL.insert.await,
            [[INSERT INTO `shado_pv`
              (`org`, `year`, `seq`, `number`, `status`, `type`, `procedure_no`, `affaire`, `infraction`, `objet`, `unit`,
               `person`, `extra`, `content`, `signatures`, `author_id`, `author`, `author_grade`, `author_qualite`,
               `created_at`, `updated_at`)
              VALUES (?, ?, ?, ?, 'draft', ?, ?, ?, ?, ?, ?, ?, ?, ?, '{}', ?, ?, ?, ?, ?, ?)]],
            { ctx.org, year, seq, number, t.key, procedure, oneLine(p.affaire, 160),
              oneLine(p.infraction, 160), oneLine(p.objet, 200), str(p.unit, 400),
              json.encode(person), json.encode(extra), (cleanContent(p.content):gsub('__PROC__', procedure)),
              ctx.identifier, ctx.name, ctx.gradeLabel, ctx.qualite, ts, ts })

        if ok and id then
            return cb({ pv = out(fetch(id), ctx) })
        end

    end
    cb({ error = 'Impossible de créer le procès-verbal.' })
end)

ESX.RegisterServerCallback('shado_pv:save', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    if type(p) ~= 'table' then return cb({ error = 'Requête invalide.' }) end
    local row, rerr = fetchEditable(ctx, p.id)
    if not row then return cb({ error = rerr }) end

    MySQL.update.await(
        [[UPDATE `shado_pv` SET `procedure_no` = ?, `affaire` = ?, `infraction` = ?, `objet` = ?, `unit` = ?,
          `person` = ?, `extra` = ?, `content` = ?, `updated_at` = ? WHERE `id` = ? AND `status` = 'draft']],
        { oneLine(p.procedure, 64), oneLine(p.affaire, 160), oneLine(p.infraction, 160), oneLine(p.objet, 200),
          str(p.unit, 400), json.encode(cleanPerson(p.person)), json.encode(cleanExtra(p.extra)),
          cleanContent(p.content), now(), row.id })

    cb({ pv = out(fetch(row.id), ctx) })
end)

ESX.RegisterServerCallback('shado_pv:signOfficer', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}
    local row, rerr = fetchEditable(ctx, p.id)
    if not row then return cb({ error = rerr }) end
    if not validSignature(p.signature) then return cb({ error = 'Signature invalide.' }) end

    local sigs = decode(row.signatures, {})
    sigs.officer = { data = p.signature, name = ctx.name, at = now() }
    MySQL.update.await('UPDATE `shado_pv` SET `signatures` = ?, `updated_at` = ? WHERE `id` = ?',
        { json.encode(sigs), now(), row.id })
    cb({ pv = out(fetch(row.id), ctx) })
end)

ESX.RegisterServerCallback('shado_pv:finalize', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}
    local row, rerr = fetchEditable(ctx, p.id)
    if not row then return cb({ error = rerr }) end

    local sigs = decode(row.signatures, {})
    if not sigs.officer then return cb({ error = 'Signez d\'abord le procès-verbal en tant qu\'officier.' }) end

    if Config.PersonSignMandatory ~= false then
        local person = decode(row.person, {})
        if (person.nom or '') ~= '' and not (sigs.person and sigs.person.data) then
            return cb({ error = 'La personne mise en cause ou entendue doit signer le procès-verbal avant sa clôture.' })
        end
    elseif Config.RequirePersonSign then
        local t = typesByKey[row.type]
        local person = decode(row.person, {})
        if not (t and t.personSign == false) and (person.nom or '') ~= '' and not sigs.person then
            return cb({ error = 'La personne doit signer, ou son refus de signer doit être consigné.' })
        end
    end

    local ts = now()
    MySQL.update.await('UPDATE `shado_pv` SET `status` = \'closed\', `closed_at` = ?, `updated_at` = ? WHERE `id` = ?',
        { ts, ts, row.id })

    logWebhook('Procès-verbal clôturé', ('**%s** — %s\nPar **%s**'):format(row.number, row.objet, ctx.name))
    if row.author_id ~= ctx.identifier then
        PV.pushNotify(row.author_id, {
            cat = 'pv', kind = 'ok', title = 'Procès-verbal clôturé', pvId = row.id,
            text = ('%s — %s a été clôturé par %s.'):format(row.number, row.objet ~= '' and row.objet or 'sans objet', ctx.name),
        })
    end
    if PV.onFinalize then pcall(PV.onFinalize, ctx, row) end
    cb({ pv = out(fetch(row.id), ctx) })
end)

ESX.RegisterServerCallback('shado_pv:delete', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}
    local row, rerr = fetchVisible(ctx, p.id)
    if not row then return cb({ error = rerr }) end
    if not canDelete(ctx, row) then return cb({ error = 'Vous ne pouvez pas supprimer ce procès-verbal.' }) end

    MySQL.update.await('DELETE FROM `shado_pv` WHERE `id` = ?', { row.id })
    if PV.attachPurge then PV.attachPurge('pv', row.id) end
    MySQL.update.await('DELETE FROM `shado_pv_copies` WHERE `pv_id` = ?', { row.id })
    if PV.onDelete then pcall(PV.onDelete, row) end
    if row.author_id ~= ctx.identifier then
        PV.pushNotify(row.author_id, {
            cat = 'pv', kind = 'warn', title = 'Procès-verbal supprimé',
            text = ('%s — %s a été supprimé par %s.'):format(row.number, row.objet ~= '' and row.objet or 'sans objet', ctx.name),
        })
    end
    logWebhook('Procès-verbal supprimé', ('**%s** — %s\nPar **%s**'):format(row.number, row.objet, ctx.name))
    cb({ ok = true })
end)

local function distanceTo(src, target)
    local a, b = GetPlayerPed(src), GetPlayerPed(target)
    if not a or a == 0 or not b or b == 0 then return math.huge end
    return #(GetEntityCoords(a) - GetEntityCoords(b))
end

local function nearbyTarget(src, target)
    target = tonumber(target)
    if not target or not GetPlayerName(target) then return nil end
    if target == src and not Config.Debug then return nil end
    if distanceTo(src, target) > (Config.NearbyDistance or 4.0) + 1.0 then return nil end
    return target
end

local function nameOf(target)
    local xPlayer = ESX.GetPlayerFromId(target)
    if xPlayer then return rpName(xPlayer) end
    return GetPlayerName(target) or 'Individu'
end

ESX.RegisterServerCallback('shado_pv:nearby', function(src, cb)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end

    local players = {}
    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        if target ~= src or Config.Debug then
            local dist = distanceTo(src, target)
            if dist <= (Config.NearbyDistance or 4.0) then
                players[#players + 1] = {
                    id = target,
                    name = Config.ShowNamesInNearby and nameOf(target) or 'Individu',
                    dist = math.floor(dist * 10 + 0.5) / 10,
                }
            end
        end
    end
    table.sort(players, function(a, b) return a.dist < b.dist end)
    cb({ players = players })
end)

local function formatBirth(value)
    value = tostring(value or '')
    local y, m, d = value:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)')
    if y then return ('%s/%s/%s'):format(d, m, y) end
    return value
end

ESX.RegisterServerCallback('shado_pv:identity', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx or ctx.readOnly then return cb({ error = err or 'Accès refusé.' }) end

    local target = nearbyTarget(src, type(p) == 'table' and p.target)
    if not target then return cb({ error = 'Cette personne n\'est plus à proximité.' }) end

    local xPlayer = ESX.GetPlayerFromId(target)
    if not xPlayer then return cb({ error = 'Identité introuvable.' }) end

    local sex = xPlayer.get and xPlayer.get('sex')
    cb({
        identity = {
            nom = xPlayer.get and xPlayer.get('lastName') or '',
            prenom = xPlayer.get and xPlayer.get('firstName') or '',
            naissance = formatBirth(xPlayer.get and xPlayer.get('dateofbirth')),
            civilite = (sex == 'f' or sex == 'F') and 'Mme' or 'M.',
            telephone = LBP.number(target) or '',
        },
    })
end)

local pendingSign = {}

ESX.RegisterServerCallback('shado_pv:show', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx or ctx.readOnly then return cb({ error = err or 'Accès refusé.' }) end
    p = type(p) == 'table' and p or {}

    local row, rerr = fetchVisible(ctx, p.id)
    if not row then return cb({ error = rerr }) end
    local target = nearbyTarget(src, p.target)
    if not target or target == src then return cb({ error = 'Cette personne n\'est plus à proximité.' }) end

    TriggerClientEvent('shado_pv:view', target, { mode = 'readonly', pv = out(row, nil) })
    cb({ ok = true })
end)

ESX.RegisterServerCallback('shado_pv:requestSign', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}

    local row, rerr = fetchEditable(ctx, p.id)
    if not row then return cb({ error = rerr }) end
    local target = nearbyTarget(src, p.target)
    if not target or target == src then return cb({ error = 'Cette personne n\'est plus à proximité.' }) end

    local t = typesByKey[row.type]
    if t and t.personSign == false and Config.PersonSignMandatory == false then return cb({ error = 'Ce type de procès-verbal n\'a pas de signature de la personne.' }) end

    pendingSign[target] = {
        pvId = row.id, requester = src,
        expires = now() + (Config.SignRequestTimeout or 120),
    }
    TriggerClientEvent('shado_pv:view', target, { mode = 'sign', pv = out(row, nil) })
    cb({ ok = true })
end)

ESX.RegisterServerCallback('shado_pv:signSubmit', function(src, cb, p)
    p = type(p) == 'table' and p or {}
    local req = pendingSign[src]
    if not req or req.pvId ~= p.id then return cb({ error = 'Aucune demande de signature en cours.' }) end
    pendingSign[src] = nil

    local requester = req.requester
    local function notify(kind, title, msg, pvId)
        local rx = GetPlayerName(requester) and ESX.GetPlayerFromId(requester)
        if rx then PV.pushNotify(rx.identifier, { cat = 'pv', kind = kind, title = title, text = msg, pvId = pvId }) end
    end

    if p.cancel then return cb({ ok = true }) end
    if req.expires < now() then return cb({ error = 'La demande de signature a expiré.' }) end

    local row = fetch(req.pvId)
    if not row or row.status ~= 'draft' then return cb({ error = 'Ce procès-verbal n\'est plus modifiable.' }) end

    local name = nameOf(src)
    local sigs = decode(row.signatures, {})

    if p.refused and Config.PersonSignMandatory ~= false then
        return cb({ error = 'La signature est obligatoire.' })
    elseif p.refused then
        sigs.person = { refused = true, name = name, at = now() }
    else
        if not validSignature(p.signature) then return cb({ error = 'Signature invalide.' }) end
        sigs.person = { data = p.signature, name = name, at = now() }
    end

    MySQL.update.await('UPDATE `shado_pv` SET `signatures` = ?, `updated_at` = ? WHERE `id` = ?',
        { json.encode(sigs), now(), row.id })

    if p.refused then
        notify('warn', 'Signature refusée', ('%s a refusé de signer le PV n° %s.'):format(name, row.number), row.id)
    else
        notify('ok', 'Procès-verbal signé', ('%s a signé le PV n° %s.'):format(name, row.number), row.id)
    end
    if GetPlayerName(requester) then TriggerClientEvent('shado_pv:refresh', requester, { id = row.id }) end
    cb({ ok = true })
end)

ESX.RegisterServerCallback('shado_pv:giveCopy', function(src, cb, p)
    local ctx, err = dutyContext(src)
    if not ctx then return cb({ error = err }) end
    p = type(p) == 'table' and p or {}
    local isPrint = p.target == 'print'
    if not isPrint and not canCopy(ctx) then return cb({ error = 'Vous ne pouvez pas remettre de copie.' }) end

    local row, rerr = fetchVisible(ctx, p.id)
    if not row then return cb({ error = rerr }) end
    if isPrint then
        if row.status ~= 'closed' then
            return cb({ error = 'Clôturez le procès-verbal avant de l\'imprimer.' })
        end
        if PV.documents.throttle(src) then return cb({ error = 'Trop d\'impressions en peu de temps. Patientez un instant.' }) end
    elseif Config.Copies.requireClosed and row.status ~= 'closed' then
        return cb({ error = 'Le procès-verbal doit être clôturé.' })
    end

    local isSelf = p.target == 'self' or isPrint
    local target = isSelf and src or nearbyTarget(src, p.target)
    if not target then return cb({ error = 'Cette personne n\'est plus à proximité.' }) end

    local holder = ESX.GetPlayerFromId(target)
    if not holder then return cb({ error = 'Joueur introuvable.' }) end

    if not isPrint and Config.Copies.onePerPerson and MySQL.scalar.await(
        'SELECT 1 FROM `shado_pv_copies` WHERE `pv_id` = ? AND `holder_id` = ?', { row.id, holder.identifier }) then
        return cb({ error = 'Cette personne possède déjà une copie.' })
    end

    local item = Config.Copies.item
    if not exports.ox_inventory:Items(item) then return cb({ error = ('Objet « %s » absent d\'ox_inventory : ajoutez-le dans data/items.lua puis redémarrez le serveur.'):format(item) }) end
    if not exports.ox_inventory:CanCarryItem(target, item, 1) then
        return cb({ error = 'Inventaire plein.' })
    end

    local holderName = rpName(holder)
    local issuedBy = ctx.name
    if not isPrint then
        local custom = oneLine(p.holderName, 80)
        if custom ~= '' then holderName = custom end
        custom = oneLine(p.issuedBy, 80)
        if custom ~= '' then issuedBy = custom end
    end
    local ts = now()
    local copyId = MySQL.insert.await(
        'INSERT INTO `shado_pv_copies` (`pv_id`, `holder_id`, `holder_name`, `issued_by`, `created_at`) VALUES (?, ?, ?, ?, ?)',
        { row.id, holder.identifier, holderName, issuedBy, ts })
    if not copyId then return cb({ error = 'Erreur lors de la création de la copie.' }) end

    local added = exports.ox_inventory:AddItem(target, item, 1, {
        copy_id = copyId,
        label = ('Copie de PV n° %s'):format(row.number),
        description = ('%s du PV n° %s'):format(isPrint and 'Impression' or 'Copie', row.number),
    })
    if not added then
        MySQL.update.await('DELETE FROM `shado_pv_copies` WHERE `id` = ?', { copyId })
        return cb({ error = 'Impossible de remettre la copie.' })
    end

    if not isSelf then
        PV.pushNotify(holder.identifier, {
            cat = 'pv', kind = 'ok', title = 'Copie de procès-verbal',
            text = ('%s vous a remis une copie du PV n° %s. Elle est dans votre inventaire.'):format(ctx.name, row.number), pvId = row.id,
        })
    end
    cb({ ok = true, self = isSelf, holder = holderName })
end)

ESX.RegisterServerCallback('shado_pv:readCopy', function(src, cb, p)
    p = type(p) == 'table' and p or {}
    local copyId = tonumber(p.copyId)
    if not copyId then return cb({ error = 'Document illisible.' }) end

    local slots = exports.ox_inventory:Search(src, 'slots', Config.Copies.item) or {}
    local owns = false
    for _, slot in ipairs(slots) do
        if slot.metadata and tonumber(slot.metadata.copy_id) == copyId then owns = true break end
    end
    if not owns then return cb({ error = 'Document illisible.' }) end

    local copy = MySQL.single.await('SELECT * FROM `shado_pv_copies` WHERE `id` = ?', { copyId })
    local row = copy and fetch(copy.pv_id)
    if not row then return cb({ error = 'Ce document n\'existe plus.' }) end

    local pv = out(row, nil)
    pv.copyInfo = { id = copy.id, holder = copy.holder_name, issuedBy = copy.issued_by, at = copy.created_at }
    cb({ pv = pv })
end)

PV.getContext = getContext
PV.makeProcedureNo = makeProcedureNo
PV.decode, PV.now, PV.str, PV.oneLine = decode, now, str, oneLine
PV.cleanPerson = cleanPerson
PV.logWebhook = logWebhook
PV.rpName = rpName
PV.fetchPv = fetch
PV.canViewPv = canView
PV.nameOf = nameOf
PV.typesByKey = typesByKey
PV.jobToOrg = jobToOrg

PV.STATUSES = {
    { key = 'dispo',   label = 'Disponible',    color = '#1b8a3a' },
    { key = 'occupe',  label = 'Occupé(e)',     color = '#b3590d' },
    { key = 'pause',   label = 'En pause',      color = '#6e6e6e' },
    { key = 'indispo', label = 'Indisponible',  color = '#c62828' },
}
local statusByIdent = {}

function PV.statusGet(identifier)
    local s = statusByIdent[identifier]
    return s and s.key or 'dispo'
end

function PV.statusSet(identifier, key)
    key = tostring(key or '')
    for _, s in ipairs(PV.STATUSES) do
        if s.key == key then statusByIdent[identifier] = { key = key, at = now() }; return true end
    end
    return false
end

function PV.statusLabel(key)
    for _, s in ipairs(PV.STATUSES) do if s.key == key then return s.label, s.color end end
    return 'Disponible', '#1b8a3a'
end

function PV.statusClear(identifier)
    statusByIdent[identifier] = nil
end

AddEventHandler('playerDropped', function()
    local src = source
    pendingSign[src] = nil
    for target, req in pairs(pendingSign) do
        if req.requester == src then pendingSign[target] = nil end
    end
    local x = ESX.GetPlayerFromId(src)
    if x then PV.statusClear(x.identifier) end
end)

CreateThread(function()
    while true do
        Wait(30000)
        local t = now()
        for target, req in pairs(pendingSign) do
            if req.expires < t then pendingSign[target] = nil end
        end
    end
end)
