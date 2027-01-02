local J = Config.Justice
if not J or not J.enabled then return end

PV = PV or {}

local decode, now, str, oneLine = PV.decode, PV.now, PV.str, PV.oneLine
local DAY = 86400

MySQL.ready(function()
    local ok, err = pcall(function()
        local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_dossiers` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `year` SMALLINT NOT NULL,
                `seq` INT UNSIGNED NOT NULL,
                `number` VARCHAR(40) NOT NULL,
                `org` VARCHAR(40) NOT NULL,
                `procedure_no` VARCHAR(64) NOT NULL DEFAULT '',
                `title` VARCHAR(200) NOT NULL DEFAULT '',
                `infractions` VARCHAR(300) NOT NULL DEFAULT '',
                `status` VARCHAR(16) NOT NULL DEFAULT 'enquete',
                `suspect` LONGTEXT NULL,
                `suspect_nom` VARCHAR(80) NOT NULL DEFAULT '',
                `suspect_prenom` VARCHAR(80) NOT NULL DEFAULT '',
                `suspect_naissance` VARCHAR(20) NOT NULL DEFAULT '',
                `gav` LONGTEXT NULL,
                `gav_active` TINYINT(1) NOT NULL DEFAULT 0,
                `lawyer_request` TINYINT(1) NOT NULL DEFAULT 0,
                `decision` LONGTEXT NULL,
                `parquet_id` VARCHAR(100) NULL,
                `parquet_name` VARCHAR(100) NULL,
                `juge_id` VARCHAR(100) NULL,
                `juge_name` VARCHAR(100) NULL,
                `created_id` VARCHAR(100) NOT NULL,
                `created_name` VARCHAR(100) NOT NULL,
                `created_at` INT UNSIGNED NOT NULL,
                `updated_at` INT UNSIGNED NOT NULL,
                `closed_at` INT UNSIGNED NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `uniq_year_seq` (`year`, `seq`),
                KEY `idx_status` (`status`),
                KEY `idx_org` (`org`),
                KEY `idx_suspect` (`suspect_nom`, `suspect_prenom`)
            ) %s]]):format(opts))

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_links` (
                `dossier_id` INT UNSIGNED NOT NULL,
                `pv_id` INT UNSIGNED NOT NULL,
                `defense` TINYINT(1) NOT NULL DEFAULT 0,
                `added_at` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`dossier_id`, `pv_id`),
                KEY `idx_pv` (`pv_id`)
            ) %s]]):format(opts))
        pcall(MySQL.query.await, 'ALTER TABLE `shado_pv_links` DROP INDEX `uniq_pv`')
        pcall(MySQL.query.await, 'ALTER TABLE `shado_pv_links` ADD INDEX `idx_pv` (`pv_id`)')

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_events` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `dossier_id` INT UNSIGNED NOT NULL,
                `kind` VARCHAR(30) NOT NULL,
                `vis` VARCHAR(10) NOT NULL DEFAULT 'all',
                `author_id` VARCHAR(100) NOT NULL,
                `author` VARCHAR(100) NOT NULL,
                `role` VARCHAR(80) NOT NULL DEFAULT '',
                `text` TEXT NULL,
                `data` LONGTEXT NULL,
                `created_at` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`id`),
                KEY `idx_dossier` (`dossier_id`)
            ) %s]]):format(opts))

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_lawyers` (
                `dossier_id` INT UNSIGNED NOT NULL,
                `lawyer_id` VARCHAR(100) NOT NULL,
                `lawyer_name` VARCHAR(100) NOT NULL,
                `kind` VARCHAR(10) NOT NULL DEFAULT 'choisi',
                `status` VARCHAR(10) NOT NULL DEFAULT 'pending',
                `by_name` VARCHAR(100) NOT NULL DEFAULT '',
                `created_at` INT UNSIGNED NOT NULL,
                `accepted_at` INT UNSIGNED NULL,
                PRIMARY KEY (`dossier_id`, `lawyer_id`),
                KEY `idx_lawyer` (`lawyer_id`)
            ) %s]]):format(opts))

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_audiences` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `dossier_id` INT UNSIGNED NOT NULL,
                `kind` VARCHAR(40) NOT NULL,
                `starts_at` INT UNSIGNED NOT NULL,
                `room` VARCHAR(80) NOT NULL DEFAULT '',
                `status` VARCHAR(10) NOT NULL DEFAULT 'prevue',
                `note` VARCHAR(300) NOT NULL DEFAULT '',
                `created_name` VARCHAR(100) NOT NULL DEFAULT '',
                `created_at` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`id`),
                KEY `idx_dossier` (`dossier_id`),
                KEY `idx_start` (`starts_at`)
            ) %s]]):format(opts))

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_mandats` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `dossier_id` INT UNSIGNED NOT NULL,
                `kind` VARCHAR(20) NOT NULL,
                `person` LONGTEXT NULL,
                `nom_k` VARCHAR(80) NOT NULL DEFAULT '',
                `prenom_k` VARCHAR(80) NOT NULL DEFAULT '',
                `naissance` VARCHAR(20) NOT NULL DEFAULT '',
                `note` VARCHAR(400) NOT NULL DEFAULT '',
                `status` VARCHAR(10) NOT NULL DEFAULT 'actif',
                `issued_by` VARCHAR(100) NOT NULL,
                `issuer_role` VARCHAR(80) NOT NULL DEFAULT '',
                `issued_at` INT UNSIGNED NOT NULL,
                `expires_at` INT UNSIGNED NULL,
                `closed_at` INT UNSIGNED NULL,
                PRIMARY KEY (`id`),
                KEY `idx_dossier` (`dossier_id`),
                KEY `idx_person` (`nom_k`, `prenom_k`)
            ) %s]]):format(opts))

        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `shado_pv_casier` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `dossier_id` INT UNSIGNED NOT NULL,
                `dossier_no` VARCHAR(40) NOT NULL,
                `person` LONGTEXT NULL,
                `nom_k` VARCHAR(80) NOT NULL DEFAULT '',
                `prenom_k` VARCHAR(80) NOT NULL DEFAULT '',
                `naissance` VARCHAR(20) NOT NULL DEFAULT '',
                `juridiction` VARCHAR(120) NOT NULL DEFAULT '',
                `infraction` VARCHAR(300) NOT NULL DEFAULT '',
                `verdict` VARCHAR(20) NOT NULL DEFAULT 'culpabilite',
                `peines` LONGTEXT NULL,
                `magistrat` VARCHAR(100) NOT NULL DEFAULT '',
                `decided_at` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`id`),
                KEY `idx_person` (`nom_k`, `prenom_k`),
                KEY `idx_dossier` (`dossier_id`)
            ) %s]]):format(opts))
    end)
    if not ok then
        print(('^1[shado_pv] Impossible de créer les tables Justice : %s^7'):format(tostring(err)))
    end
end)

function PV.justiceSchema(jobName)
    local def = J.jobs and J.jobs[jobName]
    local rows, list = {}, {}
    if not def then return rows end
    for key, entry in pairs(def) do
        if key ~= 'boss' then list[#list + 1] = { base = tonumber(key), entry = entry } end
    end
    table.sort(list, function(a, b) return a.base < b.base end)
    table.remove(list, 1)
    for _, it in ipairs(list) do
        local k = 'role.' .. it.base
        rows[#rows + 1] = {
            group = 'Fonctions par grade', key = k,
            label = 'Fonction : ' .. (it.entry.label or it.entry.role),
            value = PV.setting(jobName, k, it.base), default = it.base,
        }
    end
    return rows
end

function PV.justiceRole(jobName, grade)
    local def = J.jobs and J.jobs[jobName]
    if not def then return nil end
    local best, bestGrade, bestKey
    for key, entry in pairs(def) do
        local g
        if key == 'boss' then g = PV.topGrade(jobName) else g = PV.setting(jobName, 'role.' .. tostring(key), tonumber(key)) end
        g = tonumber(g)
        if g and g <= grade and (not bestGrade or g > bestGrade or (g == bestGrade and key == 'boss')) then best, bestGrade, bestKey = entry, g, key end
    end
    if not best then
        local lowest
        for key, entry in pairs(def) do
            local base = key == 'boss' and math.huge or tonumber(key)
            if base and (not lowest or base < lowest.base) then lowest = { base = base, entry = entry } end
        end
        if not lowest then return nil end
        best, bestGrade, bestKey = lowest.entry, tonumber(lowest.base) or 0, nil
    end
    return {
        role = best.role,
        label = (J.sqlLabels ~= false and PV.gradeLabelOf(jobName, bestGrade)) or best.label or best.role,
        chief = best.chief == true or bestKey == 'boss',
    }
end

local function isJustice(ctx) return ctx.jrole == 'parquet' or ctx.jrole == 'siege' or ctx.jrole == 'greffier' end
local function isMagistrat(ctx) return ctx.jrole == 'parquet' or ctx.jrole == 'siege' end
local function isOpj(ctx) return ctx.org ~= nil and ctx.judicial == true end
local function canWriteDossier(ctx, d)
    return isOpj(ctx) and d.org == ctx.org and (ctx.boss or ctx.grade >= ctx.dg.create)
end

local ACC = {
    ['à'] = 'a', ['â'] = 'a', ['ä'] = 'a', ['á'] = 'a', ['é'] = 'e', ['è'] = 'e', ['ê'] = 'e', ['ë'] = 'e',
    ['î'] = 'i', ['ï'] = 'i', ['ô'] = 'o', ['ö'] = 'o', ['ù'] = 'u', ['û'] = 'u', ['ü'] = 'u', ['ç'] = 'c',
    ['œ'] = 'oe', ['ñ'] = 'n', ['À'] = 'a', ['Â'] = 'a', ['É'] = 'e', ['È'] = 'e', ['Ê'] = 'e', ['Ë'] = 'e',
    ['Î'] = 'i', ['Ï'] = 'i', ['Ô'] = 'o', ['Ù'] = 'u', ['Û'] = 'u', ['Ü'] = 'u', ['Ç'] = 'c',
}
local function norm(s)
    s = tostring(s or ''):gsub(utf8.charpattern, function(c) return ACC[c] or c end)
    return (s:lower():gsub('[^%w]', ''))
end

PV.norm = norm

local function birthKey(s) return (tostring(s or ''):gsub('[^%d]', '')) end

local function personKeys(p)
    p = type(p) == 'table' and p or {}
    return norm(p.nom), norm(p.prenom), tostring(p.naissance or ''):sub(1, 20)
end

local function personName(p)
    p = type(p) == 'table' and p or {}
    return ((p.nom or '') .. ' ' .. (p.prenom or '')):gsub('^%s+', ''):gsub('%s+$', '')
end

local function inList(list, value)
    for _, v in ipairs(list or {}) do if v == value then return true end end
    return false
end

local function labelOf(list, key)
    for _, v in ipairs(list or {}) do if v.key == key then return v.label end end
    return key
end

local function playerRole(xPlayer)
    local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
    if not job then return nil end
    local jr = PV.justiceRole(job.name, tonumber(job.grade) or 0)
    if jr then return jr.role end
    local orgKey = PV.jobToOrg[job.name]
    if orgKey and Config.Orgs[orgKey].judicial ~= false then return 'opj', orgKey end
    return nil
end

local function classify(msg)
    local m = msg:lower()
    local function has(...)
        for _, w in ipairs({ ... }) do
            if m:find(w, 1, true) then return true end
        end
        return false
    end
    if has('échéance', 'échue', 'moins de') then return 'gav', 'danger', 'Garde à vue' end
    if has('audience') then return 'audience', 'audience', 'Audience' end
    if has('mandat') then return 'mandat', 'danger', 'Mandat' end
    if has('garde à vue', 'prolongation', 'déférée') then return 'gav', 'warn', 'Garde à vue' end
    if has('maître', 'avocat', 'défense', 'entretien') then return 'defense', 'info', 'Défense' end
    if has('jugement') then return 'dossier', 'ok', 'Jugement' end
    return 'dossier', 'info', 'Dossier'
end

local function dossierIdOf(msg)
    local no = msg:match('(%u+%-%d%d%-%d+)')
    return no and MySQL.scalar.await('SELECT `id` FROM `shado_pv_dossiers` WHERE `number` = ?', { no }) or nil
end

local function buildNotice(msg, opts)
    opts = opts or {}
    local cat, kind, title = classify(msg)
    return {
        cat = opts.cat or cat, kind = opts.kind or kind, title = opts.title or title,
        text = msg, dossierId = opts.dossierId or dossierIdOf(msg), at = opts.at,
    }
end

local function notifyIdentifier(identifier, msg, opts)
    if not identifier or identifier == '' then return end
    PV.pushNotify(identifier, buildNotice(msg, opts))
end

local function notifyRole(role, msg, orgKey, opts)
    local n = buildNotice(msg, opts)
    local online = 0
    for _, id in ipairs(GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(tonumber(id))
        if xPlayer then
            local r, o = playerRole(xPlayer)
            if r == role and (not orgKey or o == orgKey) then
                PV.pushNotify(xPlayer.identifier, n)
                online = online + 1
            end
        end
    end
    return online
end

local function refresh(dossierId)
    for _, id in ipairs(GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(tonumber(id))
        if xPlayer and playerRole(xPlayer) then
            TriggerClientEvent('shado_pv:jrefresh', tonumber(id), { id = dossierId })
        end
    end
end

local function gavOf(d) return decode(d.gav, nil) end
local function gavActive(d) return d.gav_active == 1 end

local function lawyerRow(dossierId, identifier)
    return MySQL.single.await('SELECT * FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `lawyer_id` = ?',
        { dossierId, identifier })
end

local function accessOf(ctx, d)
    if isOpj(ctx) then
        if d.org == ctx.org then return 'full' end
        if ctx.shared[d.org] and d.status ~= 'enquete' then return 'full' end
        return nil
    end
    if isJustice(ctx) then
        if d.status ~= 'enquete' or gavActive(d) then return 'full' end
        return nil
    end
    if ctx.jrole == 'avocat' then
        local w = lawyerRow(d.id, ctx.identifier)
        if w and w.status ~= 'declined' then return 'full', w end
        if d.lawyer_request == 1 and gavActive(d) then return 'limited', w end
        return nil
    end
    return nil
end

local function loadDossier(ctx, id)
    id = tonumber(id)
    if not id then return nil, 'Dossier introuvable.' end
    local d = MySQL.single.await('SELECT * FROM `shado_pv_dossiers` WHERE `id` = ?', { id })
    if not d then return nil, 'Dossier introuvable.' end
    local access, w = accessOf(ctx, d)
    if not access then return nil, 'Accès refusé.' end
    return d, access, w
end

local function actionsOf(ctx, d, access, w)
    local a = {}
    local function add(k) a[#a + 1] = k end
    local st = d.status
    local gav = gavOf(d)
    if access == 'full' then add('print') end
    local active = gavActive(d)
    local open = st == 'parquet' or st == 'instruction' or st == 'audience'

    if access == 'limited' then
        if ctx.jrole == 'avocat' then
            add('accept')
            if ctx.boss then add('assign') end
        end
        return a
    end

    if canWriteDossier(ctx, d) then
        add('note'); add('defense'); add('mandatExec')
        if st == 'enquete' then
            add('edit'); add('link'); add('transmit'); add('designate')
            if ctx.feat.parquetAlert and (ctx.boss or ctx.grade >= ctx.dg.alert) then add('alertParquet') end
            if ctx.feat.gav and not active and (ctx.boss or ctx.grade >= ctx.dg.gav) then add('gavPlace') end
        end
        if ctx.boss and st == 'enquete' then add('remove') end
        if active then
            add('gavRights'); add('designate'); add('gavLift')
            if ctx.feat.gav and (ctx.boss or ctx.grade >= ctx.dg.gav) and not gav.prolongPending
                and (gav.prolongations or 0) < (J.gav.maxProlongations or 1) then add('gavProlong') end
        end
    end

    if ctx.jrole == 'parquet' then
        add('note'); add('noteJustice'); add('defense'); add('mandat')
        if st == 'parquet' then add('take'); add('prosecute'); add('instruct'); add('complement'); add('dismiss') end
        if open then add('audienceNew') end
        if active then add('gavLift') if gav.prolongPending then add('gavDecide') end end
        if ctx.jchief and (st == 'juge' or st == 'classe') then add('reopen') end
    elseif ctx.jrole == 'siege' then
        add('note'); add('noteJustice'); add('mandat')
        if st == 'instruction' then add('take'); add('refer'); add('nonlieu') end
        if open then add('audienceNew') end
        if st == 'audience' then add('judge') end
        if ctx.jchief and (st == 'juge' or st == 'classe') then add('reopen') end
    elseif ctx.jrole == 'greffier' then
        add('noteJustice')
        if open then add('audienceNew') end
    elseif ctx.jrole == 'avocat' and w then
        if ctx.boss and d.lawyer_request == 1 then add('assign') end
        if w.status == 'pending' then add('respond')
        elseif w.status == 'accepted' then
            add('note'); add('conclusions'); add('interview')
            if st ~= 'classe' and st ~= 'juge' then add('liberty') end
        end
    end

    if access == 'full' and (canWriteDossier(ctx, d) or ctx.jrole == 'parquet' or ctx.jrole == 'siege' or ctx.jrole == 'greffier'
        or (ctx.jrole == 'avocat' and w and w.status == 'accepted')) then
        add('notify')
    end

    local seen, uniq = {}, {}
    for _, k in ipairs(a) do if not seen[k] then seen[k] = true uniq[#uniq + 1] = k end end
    return uniq
end

local function visibleEvent(ctx, ev)
    if ev.vis == 'private' then return ev.author_id == ctx.identifier end
    if ev.vis == 'justice' then return isJustice(ctx) end
    if ev.vis == 'police' then return isOpj(ctx) or isMagistrat(ctx) end
    return true
end

local function dlight(d)
    local gav = gavOf(d)
    return {
        id = d.id, number = d.number, org = d.org, procedure = d.procedure_no, title = d.title,
        status = d.status, infractions = d.infractions, suspect = decode(d.suspect, {}),
        gav = gav and {
            status = gav.status, startedAt = gav.startedAt, endsAt = gav.endsAt,
            prolongations = gav.prolongations or 0, prolongPending = gav.prolongPending or false,
            duration = gav.duration, prolongProposed = gav.prolongProposed, convocation = gav.convocation,
            outcome = gav.outcome, endedAt = gav.endedAt, releasedBy = gav.releasedBy, pvNumber = gav.pvNumber,
        } or nil,
        createdAt = d.created_at, updatedAt = d.updated_at, closedAt = d.closed_at,
        createdBy = d.created_name, parquet = d.parquet_name, juge = d.juge_name,
        lawyerRequest = d.lawyer_request == 1,
        pvCount = tonumber(d.pv_count), lawyerCount = tonumber(d.lawyer_count), nextAudience = d.next_aud,
    }
end

local function mandatOut(m)
    local status = m.status
    if status == 'actif' and m.expires_at and m.expires_at < now() then status = 'expire' end
    return {
        id = m.id, dossierId = m.dossier_id, kind = m.kind, person = decode(m.person, {}), note = m.note,
        status = status, issuedBy = m.issued_by, issuerRole = m.issuer_role, issuedAt = m.issued_at,
        expiresAt = m.expires_at, closedAt = m.closed_at,
    }
end

local function audienceOut(a)
    return {
        id = a.id, dossierId = a.dossier_id, kind = a.kind, startsAt = a.starts_at, room = a.room,
        status = a.status, note = a.note, createdBy = a.created_name,
        number = a.number, title = a.title, suspect = a.suspect and (function()
            local s = decode(a.suspect, {})
            return { nom = s.nom or '', prenom = s.prenom or '' }
        end)() or nil,
    }
end

local function roleLabel(ctx)
    if ctx.jrole then return ctx.jlabel or ctx.jrole end
    if ctx.org then return (ctx.qualite ~= '' and ctx.qualite) or ctx.gradeLabel end
    return ''
end

local function addEvent(dossierId, kind, ctx, text, vis, data)
    MySQL.insert.await(
        'INSERT INTO `shado_pv_events` (`dossier_id`, `kind`, `vis`, `author_id`, `author`, `role`, `text`, `data`, `created_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { dossierId, kind, vis or 'all', ctx.identifier, ctx.name, oneLine(roleLabel(ctx), 80),
          str(text or '', 4000), data and json.encode(data) or '', now() })
end

local function touch(id, fields)

    local sets, params = { '`updated_at` = ?' }, { now() }
    for col, val in pairs(fields or {}) do
        sets[#sets + 1] = ('`%s` = ?'):format(col)
        params[#params + 1] = val
    end
    params[#params + 1] = id
    MySQL.update.await(('UPDATE `shado_pv_dossiers` SET %s WHERE `id` = ?'):format(table.concat(sets, ', ')), params)
end

local function reload(id) return MySQL.single.await('SELECT * FROM `shado_pv_dossiers` WHERE `id` = ?', { id }) end

local function makeNumber(year, seq)
    local fmt = J.numberFormat or 'PROC-{yy}-{seq}'
    local map = { yy = ('%02d'):format(year % 100), yyyy = tostring(year), seq = ('%05d'):format(seq) }
    return (fmt:gsub('{(%w+)}', function(k) return map[k] or '' end))
end

local function fail(msg) return { error = msg } end

local function register(name, fn)
    ESX.RegisterServerCallback('shado_pv:' .. name, function(src, cb, p)
        local ctx, err = PV.getContext(src)
        if not ctx then return cb(fail(err)) end
        if PV.dutyGate and name:sub(1, 5) ~= 't_acc' then
            local denied = PV.dutyGate(ctx.identifier, ctx.job)
            if denied then return cb(fail(denied)) end
        end
        p = type(p) == 'table' and p or {}
        local ok, res = pcall(fn, ctx, p, src)
        if not ok then
            print(('^1[shado_pv] %s : %s^7'):format(name, tostring(res)))
            return cb(fail('Erreur interne.'))
        end
        cb(res or fail('Erreur.'))
    end)
end

PV.JX = { register = register, fail = fail }

local function guard(ctx, id, action)
    local d, access, w = loadDossier(ctx, id)
    if not d then return nil, access end
    if not inList(actionsOf(ctx, d, access, w), action) then
        return nil, "Cette action n'est pas possible pour votre rôle ou à ce stade de la procédure."
    end
    return d, access, w
end

local function full(ctx, d, access, w)
    local out = dlight(d)
    out.actions = actionsOf(ctx, d, access, w)
    out.access = access
    out.lawyers, out.pvs, out.audiences, out.mandats, out.events = {}, {}, {}, {}, {}
    out.decision = decode(d.decision, nil)
    out.myLawyer = w and { status = w.status, kind = w.kind } or nil

    if access == 'limited' then

        out.procedure = ''
        out.infractions = ''
        out.limited = true
        local gav = gavOf(d)
        if gav then out.gav.motif = gav.motif end
        return out
    end

    local gav = gavOf(d)
    if gav then out.gav = gav end

    for _, l in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_lawyers` WHERE `dossier_id` = ? ORDER BY `created_at`', { d.id }) or {}) do
        if l.status ~= 'declined' or ctx.jrole ~= 'avocat' then
            out.lawyers[#out.lawyers + 1] = { name = l.lawyer_name, kind = l.kind, status = l.status, by = l.by_name, at = l.created_at, mine = l.lawyer_id == ctx.identifier }
        end
    end

    local rows = MySQL.query.await([[SELECT p.`id`, p.`number`, p.`type`, p.`objet`, p.`status`, p.`author`, p.`org`, p.`closed_at`, l.`defense`
        FROM `shado_pv_links` l JOIN `shado_pv` p ON p.`id` = l.`pv_id` WHERE l.`dossier_id` = ? ORDER BY p.`id`]], { d.id }) or {}
    for _, r in ipairs(rows) do
        if ctx.jrole ~= 'avocat' or (r.defense == 1 and r.status == 'closed') then
            out.pvs[#out.pvs + 1] = { id = r.id, number = r.number, type = r.type, objet = r.objet, status = r.status,
                author = r.author, org = r.org, closedAt = r.closed_at, defense = r.defense == 1 }
        end
    end

    for _, a in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_audiences` WHERE `dossier_id` = ? ORDER BY `starts_at`', { d.id }) or {}) do
        out.audiences[#out.audiences + 1] = audienceOut(a)
    end
    for _, m in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_mandats` WHERE `dossier_id` = ? ORDER BY `id` DESC', { d.id }) or {}) do
        out.mandats[#out.mandats + 1] = mandatOut(m)
    end
    for _, e in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_events` WHERE `dossier_id` = ? ORDER BY `id` DESC LIMIT 300', { d.id }) or {}) do
        if visibleEvent(ctx, e) then
            out.events[#out.events + 1] = {
                id = e.id, kind = e.kind, vis = e.vis, author = e.author, role = e.role, text = e.text,
                data = decode(e.data, nil), at = e.created_at, mine = e.author_id == ctx.identifier,
            }
        end
    end
    return out
end

function PV.justiceInit(ctx)
    local modules = {}
    if isOpj(ctx) or isJustice(ctx) or ctx.jrole == 'avocat' then
        modules[#modules + 1] = 'dossiers'
        modules[#modules + 1] = 'audiences'
    end
    local casierOn = ctx.feat == nil or ctx.feat.casier ~= false
    local casierFull = casierOn and ((isOpj(ctx) and (ctx.boss or ctx.grade >= ctx.dg.casier)) or isJustice(ctx))
    local casierLimited = casierOn and (not casierFull) and ctx.org ~= nil and not ctx.judicial and (ctx.boss or ctx.grade >= ctx.dg.casier)
    if casierFull or casierLimited then modules[#modules + 1] = 'casier' end
    local casierAdd = casierFull and (isJustice(ctx) or (isOpj(ctx) and (ctx.boss or ctx.grade >= ctx.dg.casierAdd)))

    return {
        role = ctx.jrole or (isOpj(ctx) and 'opj' or nil),
        label = ctx.jlabel or ctx.qualite,
        chief = ctx.jchief or false,
        modules = modules,
        canCreate = isOpj(ctx) and (ctx.boss or ctx.grade >= ctx.dg.create),
        boss = ctx.boss or false,
        jobLabel = ctx.jobLabel,
        canAudience = isJustice(ctx),
        casierLimited = casierLimited and true or false,
        casierAdd = casierAdd and true or false,
        canMandat = isMagistrat(ctx),
        conf = {
            tribunal = J.tribunal, parquet = J.parquet,
            gav = { rights = J.gav.rights, outcomes = J.gav.outcomes, duration = J.gav.duration, durations = J.gav.durations, prolongation = J.gav.prolongation, prolongations = J.gav.prolongations, maxProlongations = J.gav.maxProlongations },
            hearings = J.hearings, classementMotifs = J.classementMotifs,
            mandatKinds = J.mandatKinds, peineKinds = J.peineKinds, parquetAlerts = J.parquetAlerts,
        },
    }
end

register('j_list', function(ctx, p)
    local where, params = {}, {}
    local view = p.view

    if isOpj(ctx) then
        local shared = {}
        for key in pairs(ctx.shared) do shared[#shared + 1] = key end
        params[#params + 1] = ctx.org
        if #shared > 0 then
            local marks = {}
            for i, key in ipairs(shared) do marks[i] = '?' params[#params + 1] = key end
            where[#where + 1] = ("(d.`org` = ? OR (d.`org` IN (%s) AND d.`status` <> 'enquete'))"):format(table.concat(marks, ','))
        else
            where[#where + 1] = 'd.`org` = ?'
        end
    elseif isJustice(ctx) then
        where[#where + 1] = "(d.`status` <> 'enquete' OR d.`gav_active` = 1)"
    elseif ctx.jrole == 'avocat' then
        if view == 'requests' then
            where[#where + 1] = "(d.`lawyer_request` = 1 AND d.`gav_active` = 1)"
        else
            where[#where + 1] = "d.`id` IN (SELECT `dossier_id` FROM `shado_pv_lawyers` WHERE `lawyer_id` = ? AND `status` <> 'declined')"
            params[#params + 1] = ctx.identifier
        end
    else
        return fail('Accès refusé.')
    end

    if view == 'gav' then where[#where + 1] = 'd.`gav_active` = 1' end
    if view == 'todo' then
        if ctx.jrole == 'parquet' then where[#where + 1] = "(d.`status` = 'parquet' OR d.`gav_active` = 1)"
        elseif ctx.jrole == 'siege' then where[#where + 1] = "d.`status` IN ('instruction', 'audience')"
        elseif ctx.jrole == 'greffier' then where[#where + 1] = "d.`status` IN ('parquet', 'instruction', 'audience')"
        elseif isOpj(ctx) then where[#where + 1] = "d.`status` = 'enquete'" end
    end
    if type(p.status) == 'string' and p.status ~= '' then
        where[#where + 1] = 'd.`status` = ?'
        params[#params + 1] = p.status
    end
    if p.mine == true then
        where[#where + 1] = '(d.`created_id` = ? OR d.`parquet_id` = ? OR d.`juge_id` = ?)'
        for _ = 1, 3 do params[#params + 1] = ctx.identifier end
    end
    if type(p.q) == 'string' and p.q:gsub('%s', '') ~= '' then
        local like = '%' .. p.q:sub(1, 60):gsub('[\\%%_]', '\\%0') .. '%'
        where[#where + 1] = '(d.`number` LIKE ? OR d.`title` LIKE ? OR d.`procedure_no` LIKE ? OR d.`infractions` LIKE ? OR d.`suspect_nom` LIKE ? OR d.`suspect_prenom` LIKE ?)'
        for _ = 1, 6 do params[#params + 1] = like end
    end

    local sql = ([[SELECT d.*,
        (SELECT COUNT(*) FROM `shado_pv_links` WHERE `dossier_id` = d.`id`) AS pv_count,
        (SELECT COUNT(*) FROM `shado_pv_lawyers` WHERE `dossier_id` = d.`id` AND `status` = 'accepted') AS lawyer_count,
        (SELECT MIN(`starts_at`) FROM `shado_pv_audiences` WHERE `dossier_id` = d.`id` AND `status` = 'prevue' AND `starts_at` >= %d) AS next_aud
        FROM `shado_pv_dossiers` d WHERE %s ORDER BY d.`gav_active` DESC, d.`updated_at` DESC LIMIT %d]]):format(
        now() - 3600, table.concat(where, ' AND '), math.floor(J.listLimit or 120))

    local list = {}
    for _, d in ipairs(MySQL.query.await(sql, params) or {}) do
        local light = dlight(d)
        if view == 'requests' and ctx.jrole == 'avocat' then
            light.procedure, light.infractions = '', ''
        end
        list[#list + 1] = light
    end
    return { list = list }
end)

register('j_get', function(ctx, p)
    local d, access, w = loadDossier(ctx, p.id)
    if not d then return fail(access) end
    return { dossier = full(ctx, d, access, w) }
end)

local function cleanSuspect(p) return PV.cleanPerson(p) end

local function suspectCols(person)
    local nom, prenom, naiss = personKeys(person)
    return nom, prenom, naiss
end

local function linkPv(dossierId, pvId, pvType)
    local defense = J.defenseTypes and J.defenseTypes[pvType] and 1 or 0
    local ok = pcall(MySQL.insert.await,
        'INSERT INTO `shado_pv_links` (`dossier_id`, `pv_id`, `defense`, `added_at`) VALUES (?, ?, ?, ?)',
        { dossierId, pvId, defense, now() })
    return ok
end

register('j_create', function(ctx, p)
    if not isOpj(ctx) or not (ctx.boss or ctx.grade >= ctx.dg.create) then return fail("Votre grade ne permet pas d'ouvrir un dossier.") end

    local pv
    if p.pvId then
        pv = PV.fetchPv(tonumber(p.pvId))
        if not pv or not PV.canViewPv(ctx, pv) or pv.org ~= ctx.org then return fail('Procès-verbal introuvable.') end
        if p.another ~= true then
            local already = MySQL.scalar.await('SELECT `dossier_id` FROM `shado_pv_links` WHERE `pv_id` = ? ORDER BY `dossier_id` LIMIT 1', { pv.id })
            if already then return { dossierId = already, existing = true } end
        end
    end

    local suspect = cleanSuspect(p.suspect or (pv and decode(pv.person, {})) or {})
    local title = oneLine(p.title ~= '' and p.title or (pv and pv.objet) or '', 200)
    if title == '' then return fail('Donnez un intitulé au dossier.') end
    local procedure = oneLine(p.procedure ~= '' and p.procedure or (pv and pv.procedure_no) or '', 64)
    local infractions = oneLine(p.infractions ~= '' and p.infractions or (pv and pv.infraction) or '', 300)

    local year = tonumber(os.date('%Y'))
    local ts = now()
    local nom, prenom, naiss = suspectCols(suspect)

    for _ = 1, 8 do
        local seq = (MySQL.scalar.await('SELECT MAX(`seq`) FROM `shado_pv_dossiers` WHERE `year` = ?', { year }) or 0) + 1
        local auto = procedure == ''
        local procNo = auto and PV.makeProcedureNo(ctx.org, year, 5000 + seq) or procedure
        local ok, id = pcall(MySQL.insert.await,
            [[INSERT INTO `shado_pv_dossiers`
              (`year`, `seq`, `number`, `org`, `procedure_no`, `title`, `infractions`, `status`, `suspect`,
               `suspect_nom`, `suspect_prenom`, `suspect_naissance`, `created_id`, `created_name`, `created_at`, `updated_at`)
              VALUES (?, ?, ?, ?, ?, ?, ?, 'enquete', ?, ?, ?, ?, ?, ?, ?, ?)]],
            { year, seq, makeNumber(year, seq), ctx.org, procNo, title, infractions, json.encode(suspect),
              nom, prenom, naiss, ctx.identifier, ctx.name, ts, ts })
        if ok and id then
            addEvent(id, 'create', ctx, ('Ouverture du dossier « %s ».'):format(title))
            if pv then
                linkPv(id, pv.id, pv.type)
                addEvent(id, 'pv_link', ctx, ('PV n° %s rattaché au dossier.'):format(pv.number))
            end

            if auto and pv and (pv.procedure_no or '') == '' then
                MySQL.update.await('UPDATE `shado_pv` SET `procedure_no` = ? WHERE `id` = ? AND `status` = \'draft\'', { procNo, pv.id })
            end
            if not auto then
                local others = MySQL.query.await('SELECT `id`, `number`, `type` FROM `shado_pv` WHERE `org` = ? AND `procedure_no` = ?', { ctx.org, procedure }) or {}
                for _, o in ipairs(others) do
                    if linkPv(id, o.id, o.type) then addEvent(id, 'pv_link', ctx, ('PV n° %s rattaché au dossier.'):format(o.number)) end
                end
            end
            PV.logWebhook('Dossier ouvert', ('**%s** — %s\nPar **%s**'):format(makeNumber(year, seq), title, ctx.name))
            return { dossierId = id }
        end
    end
    return fail("Impossible de créer le dossier.")
end)

register('j_update', function(ctx, p)
    local d, err = guard(ctx, p.id, 'edit')
    if not d then return fail(err) end
    local suspect = cleanSuspect(p.suspect)
    local nom, prenom, naiss = suspectCols(suspect)
    local title = oneLine(p.title, 200)
    if title == '' then return fail('Donnez un intitulé au dossier.') end
    touch(d.id, {
        title = title, procedure_no = oneLine(p.procedure, 64), infractions = oneLine(p.infractions, 300),
        suspect = json.encode(suspect), suspect_nom = nom, suspect_prenom = prenom, suspect_naissance = naiss,
    })
    addEvent(d.id, 'edit', ctx, 'Informations du dossier modifiées.')
    refresh(d.id)
    return { ok = true }
end)

register('j_link', function(ctx, p)
    local d, err = guard(ctx, p.id, 'link')
    if not d then return fail(err) end
    local pv = PV.fetchPv(tonumber(p.pvId))
    if not pv or pv.org ~= d.org or not PV.canViewPv(ctx, pv) then return fail('Procès-verbal introuvable.') end
    if MySQL.scalar.await('SELECT 1 FROM `shado_pv_links` WHERE `dossier_id` = ? AND `pv_id` = ?', { d.id, pv.id }) then
        return fail('Ce PV est déjà rattaché à ce dossier.')
    end
    linkPv(d.id, pv.id, pv.type)
    touch(d.id, {})
    addEvent(d.id, 'pv_link', ctx, ('PV n° %s rattaché au dossier.'):format(pv.number))
    refresh(d.id)
    return { ok = true }
end)

register('j_unlink', function(ctx, p)
    local d, err = guard(ctx, p.id, 'link')
    if not d then return fail(err) end
    local pv = PV.fetchPv(tonumber(p.pvId))
    if not pv then return fail('Procès-verbal introuvable.') end
    MySQL.update.await('DELETE FROM `shado_pv_links` WHERE `dossier_id` = ? AND `pv_id` = ?', { d.id, pv.id })
    addEvent(d.id, 'pv_link', ctx, ('PV n° %s retiré du dossier.'):format(pv.number))
    refresh(d.id)
    return { ok = true }
end)

register('j_defense', function(ctx, p)
    local d, err = guard(ctx, p.id, 'defense')
    if not d then return fail(err) end
    local pvId = tonumber(p.pvId)
    if not pvId then return fail('Procès-verbal introuvable.') end
    local value = p.value == true and 1 or 0
    MySQL.update.await('UPDATE `shado_pv_links` SET `defense` = ? WHERE `dossier_id` = ? AND `pv_id` = ?', { value, d.id, pvId })
    local pv = PV.fetchPv(pvId)
    addEvent(d.id, 'defense', ctx, ('PV n° %s %s à la défense.'):format(pv and pv.number or '?', value == 1 and 'communiqué' or 'retiré de la communication'))
    refresh(d.id)
    return { ok = true }
end)

function PV.onFinalize(ctx, row)
    if not row.procedure_no or row.procedure_no == '' then return end
    local d = MySQL.single.await(
        "SELECT * FROM `shado_pv_dossiers` WHERE `org` = ? AND `procedure_no` = ? AND `status` IN ('enquete', 'parquet') ORDER BY `id` DESC LIMIT 1",
        { row.org, row.procedure_no })
    if d and linkPv(d.id, row.id, row.type) then
        addEvent(d.id, 'pv_link', ctx, ('PV n° %s rattaché automatiquement (même procédure).'):format(row.number))
        touch(d.id, {})
        refresh(d.id)
    end
end

function PV.onDelete(row)
    MySQL.update.await('DELETE FROM `shado_pv_links` WHERE `pv_id` = ?', { row.id })
end

function PV.defenseCanSee(ctx, pvId)
    return MySQL.scalar.await([[SELECT 1 FROM `shado_pv_links` l JOIN `shado_pv_lawyers` w ON w.`dossier_id` = l.`dossier_id`
        WHERE l.`pv_id` = ? AND l.`defense` = 1 AND w.`lawyer_id` = ? AND w.`status` = 'accepted' LIMIT 1]],
        { pvId, ctx.identifier }) ~= nil
end

register('j_forPv', function(ctx, p)
    local list = {}
    for _, r in ipairs(MySQL.query.await('SELECT `dossier_id` FROM `shado_pv_links` WHERE `pv_id` = ? ORDER BY `dossier_id`', { tonumber(p.pvId) }) or {}) do
        local d = loadDossier(ctx, r.dossier_id)
        if d then list[#list + 1] = { id = d.id, number = d.number, title = d.title } end
    end
    return { dossierId = list[1] and list[1].id or nil, dossiers = list }
end)

register('j_pvlist', function(ctx, p)

    if not isOpj(ctx) then return fail('Accès refusé.') end
    local rows = MySQL.query.await([[SELECT `id`, `number`, `type`, `objet`, `procedure_no` FROM `shado_pv`
        WHERE `org` = ? AND `status` = 'closed' AND `id` NOT IN (SELECT `pv_id` FROM `shado_pv_links` WHERE `dossier_id` = ?)
        ORDER BY `id` DESC LIMIT 60]], { ctx.org, tonumber(p.id) or 0 }) or {}
    local list = {}
    for _, r in ipairs(rows) do
        list[#list + 1] = { id = r.id, number = r.number, type = r.type, objet = r.objet, procedure = r.procedure_no }
    end
    return { list = list }
end)

local NOTE_KINDS = {
    note = true, observation = true, conclusions = true, liberty = true, requisitions = true,
    ordonnance = true, interview = true,
}

register('j_note', function(ctx, p)
    local kind = NOTE_KINDS[p.kind] and p.kind or 'note'
    local action = (kind == 'conclusions' or kind == 'liberty' or kind == 'interview') and kind
        or ((p.vis == 'justice') and 'noteJustice' or 'note')
    local d, err = guard(ctx, p.id, action)
    if not d then

        if p.vis == 'private' then d, err = loadDossier(ctx, p.id) end
        if not d then return fail(err) end
    end

    local text = str(p.text, 4000)
    if text == '' then return fail('Le texte est vide.') end

    local vis = 'all'
    if p.vis == 'private' then vis = 'private'
    elseif p.vis == 'justice' and isJustice(ctx) then vis = 'justice'
    elseif p.vis == 'police' and (isOpj(ctx) or isMagistrat(ctx)) then vis = 'police' end

    if ctx.jrole == 'avocat' and vis ~= 'private' then
        kind = (kind == 'note') and 'observation' or kind
    elseif kind == 'observation' or kind == 'conclusions' or kind == 'liberty' or kind == 'interview' then
        if ctx.jrole ~= 'avocat' then kind = 'note' end
    end
    if kind == 'requisitions' and ctx.jrole ~= 'parquet' then kind = 'note' end
    if kind == 'ordonnance' and ctx.jrole ~= 'siege' then kind = 'note' end

    addEvent(d.id, kind, ctx, text, vis)
    touch(d.id, {})

    if vis == 'all' then
        if kind == 'interview' then
            notifyIdentifier(d.created_id, ('%s demande un entretien confidentiel — %s.'):format(ctx.name, d.number))
            if gavActive(d) then notifyRole('opj', ('Maître %s demande un entretien confidentiel (%s).'):format(ctx.name, d.number), d.org) end
        elseif ctx.jrole == 'avocat' then
            notifyIdentifier(d.created_id, ('Nouvelle intervention de la défense sur %s.'):format(d.number))
            if d.parquet_id then notifyIdentifier(d.parquet_id, ('Nouvelle intervention de la défense sur %s.'):format(d.number)) end
            if d.juge_id then notifyIdentifier(d.juge_id, ('Nouvelle intervention de la défense sur %s.'):format(d.number)) end
        end
    end
    refresh(d.id)
    return { ok = true }
end)

register('j_transmit', function(ctx, p)
    local d, err = guard(ctx, p.id, 'transmit')
    if not d then return fail(err) end
    if J.requirePvToTransmit then
        local n = MySQL.scalar.await([[SELECT COUNT(*) FROM `shado_pv_links` l JOIN `shado_pv` v ON v.`id` = l.`pv_id`
            WHERE l.`dossier_id` = ? AND v.`status` = 'closed']], { d.id }) or 0
        if n < 1 then return fail('Rattachez au moins un procès-verbal clôturé avant de transmettre au parquet.') end
    end
    touch(d.id, { status = 'parquet' })
    addEvent(d.id, 'transmit', ctx, str(p.text, 1000) ~= '' and str(p.text, 1000) or 'Dossier transmis au parquet.')
    notifyRole('parquet', ('Nouveau dossier transmis : %s — %s'):format(d.number, d.title))
    PV.logWebhook('Dossier transmis au parquet', ('**%s** — %s\nPar **%s**'):format(d.number, d.title, ctx.name))
    refresh(d.id)
    return { ok = true }
end)

local function newRights()
    local items = {}
    for _, r in ipairs(J.gav.rights) do items[r.key] = { notified = false, requested = false } end
    return items
end

local function hookGav(action, d, person)
    if J.Hooks and J.Hooks.onGav then pcall(J.Hooks.onGav, { action = action, dossier = d.number, dossierId = d.id, person = person }) end
end

local function fmtDur(sec)
    local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
    if h == 0 then return ('%d min'):format(m) end
    if m == 0 then return ('%d h'):format(h) end
    return ('%d h %02d'):format(h, m)
end

local function pickDuration(list, wanted, fallback)
    wanted = tonumber(wanted)
    if wanted then
        for _, v in ipairs(list or {}) do
            if v == wanted then return wanted end
        end
    end
    return fallback
end

local function validHearing(h)
    h = type(h) == 'table' and h or {}
    if not inList((function() local k = {} for _, x in ipairs(J.hearings) do k[#k + 1] = x.key end return k end)(), h.kind) then
        return nil, "Type d'audience invalide."
    end
    local startsAt = tonumber(h.startsAt)
    if not startsAt or startsAt < now() - 3600 or startsAt > now() + 365 * DAY then
        return nil, "Date d'audience invalide."
    end
    return { kind = h.kind, startsAt = math.floor(startsAt), room = oneLine(h.room, 80), note = oneLine(h.note, 300) }
end

local function createAudience(ctx, d, h)
    return MySQL.insert.await(
        'INSERT INTO `shado_pv_audiences` (`dossier_id`, `kind`, `starts_at`, `room`, `status`, `note`, `created_name`, `created_at`) VALUES (?, ?, ?, ?, \'prevue\', ?, ?, ?)',
        { d.id, h.kind, h.startsAt, h.room, h.note, ctx.name, now() })
end

register('j_gavPvs', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavPlace')
    if not d then return fail(err) end
    local rows = MySQL.query.await([[SELECT `id`, `number`, `type`, `objet`, `infraction`, `person` FROM `shado_pv`
        WHERE `org` = ? AND `status` = 'closed'
        ORDER BY `id` DESC LIMIT 60]], { ctx.org }) or {}
    local list = {}
    for _, r in ipairs(rows) do
        list[#list + 1] = { id = r.id, number = r.number, type = r.type, objet = r.objet, infraction = r.infraction, person = decode(r.person, {}) }
    end
    return { list = list }
end)

register('j_gavPlace', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavPlace')
    if not d then return fail(err) end
    local motif = oneLine(p.motif, 300)
    if motif == '' then return fail('Indiquez le motif de la garde à vue.') end

    local pv
    if tonumber(p.pvId) then
        pv = PV.fetchPv(tonumber(p.pvId))
        if not pv or pv.org ~= d.org or not PV.canViewPv(ctx, pv) then return fail('Procès-verbal introuvable.') end
    end

    local suspect = decode(d.suspect, {})
    local person = (type(p.person) == 'table' and p.person.nom and p.person.nom ~= '') and cleanSuspect(p.person)
        or (pv and cleanSuspect(decode(pv.person, {}))) or suspect
    if (person.nom or '') == '' then return fail("Renseignez l'identité de la personne gardée à vue.") end

    local ts = now()
    local maxDuration = J.gav.duration or 7200
    for _, v in ipairs(J.gav.durations or {}) do if v > maxDuration then maxDuration = v end end
    local startedAt = tonumber(p.startsAt) and math.floor(tonumber(p.startsAt)) or ts
    if startedAt < ts - 86400 or startedAt > ts + 3600 then
        return fail('Le début de la garde à vue doit être récent (24 h maximum dans le passé).')
    end
    local endsAt = tonumber(p.endsAt) and math.floor(tonumber(p.endsAt))
        or (startedAt + pickDuration(J.gav.durations, p.duration, J.gav.duration or 7200))
    if endsAt <= startedAt then return fail('La fin de la garde à vue doit être postérieure au début.') end
    if endsAt - startedAt > maxDuration then return fail(('La durée ne peut pas dépasser %s.'):format(fmtDur(maxDuration))) end
    local duration = endsAt - startedAt

    local items = newRights()
    local notified = {}
    for _, key in ipairs(type(p.rights) == 'table' and p.rights or {}) do
        if items[key] and not items[key].notified then
            items[key].notified, items[key].at = true, ts
            notified[#notified + 1] = labelOf(J.gav.rights, key)
        end
    end
    local gav = {
        status = 'active', person = person, motif = motif, startedAt = startedAt, duration = duration,
        endsAt = endsAt, prolongations = 0, prolongPending = false,
        rights = { notifiedAt = ts, items = items }, by = ctx.name, byId = ctx.identifier,
        pvId = pv and pv.id or nil, pvNumber = pv and pv.number or nil,
    }
    local nom, prenom, naiss = suspectCols(person)
    touch(d.id, { gav = json.encode(gav), gav_active = 1, suspect = json.encode(person),
        suspect_nom = nom, suspect_prenom = prenom, suspect_naissance = naiss })
    if pv then
        local linkedHere = MySQL.scalar.await('SELECT 1 FROM `shado_pv_links` WHERE `dossier_id` = ? AND `pv_id` = ?', { d.id, pv.id })
        if not linkedHere then
            linkPv(d.id, pv.id, pv.type)
            addEvent(d.id, 'pv_link', ctx, ('PV n° %s rattaché au dossier.'):format(pv.number))
        end
    end
    addEvent(d.id, 'gav_start', ctx, ('Placement en garde à vue de %s pour %s — %s%s'):format(personName(person), fmtDur(duration), motif,
        pv and (' (PV n° ' .. pv.number .. ')') or ''))
    if #notified > 0 then addEvent(d.id, 'rights', ctx, 'Droits notifiés : ' .. table.concat(notified, ', ') .. '.', 'all') end
    notifyRole('parquet', ('Garde à vue débutée : %s (%s) — %s'):format(personName(person), d.number, fmtDur(duration)))
    PV.logWebhook('Garde à vue', ('**%s** placé(e) en GAV\n%s\nPar **%s**'):format(personName(person), motif, ctx.name))
    PV.discord('gav', 'Garde à vue', ('**%s** placé(e) en garde à vue.'):format(personName(person)),
        { { 'Dossier', d.number }, { 'Durée', fmtDur(duration) }, { 'Motif', motif, false }, { 'Par', ctx.name } }, 'start:' .. d.id)
    hookGav('start', d, person)
    refresh(d.id)
    return { ok = true }
end)

register('j_gavRights', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavRights')
    if not d then return fail(err) end
    local gav = gavOf(d)
    local item = gav and gav.rights and gav.rights.items and gav.rights.items[p.key]
    if not item then return fail('Droit inconnu.') end
    local field = p.field == 'requested' and 'requested' or 'notified'
    item[field] = p.value == true
    item.at = now()
    gav.rights.items[p.key] = item

    local label = labelOf(J.gav.rights, p.key)
    touch(d.id, { gav = json.encode(gav) })
    addEvent(d.id, 'rights', ctx, field == 'notified'
        and ('Droit notifié : %s.'):format(label)
        or ('La personne %s : %s.'):format(item.requested and 'demande' or 'ne demande plus', label), 'all')

    if p.key == 'avocat' and field == 'requested' and item.requested then
        local has = MySQL.scalar.await("SELECT 1 FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` IN ('accepted', 'pending') LIMIT 1", { d.id })
        if not has and d.lawyer_request ~= 1 then
            touch(d.id, { lawyer_request = 1 })
            addEvent(d.id, 'lawyer_request', ctx, "Demande d'avocat commis d'office.")
            notifyRole('avocat', ("Demande d'avocat commis d'office — %s, GAV en cours."):format(personName(gav.person)))
        end
    end
    refresh(d.id)
    return { ok = true }
end)

register('j_gavProlong', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavProlong')
    if not d then return fail(err) end
    local gav = gavOf(d)
    gav.prolongPending = true
    gav.prolongReason = oneLine(p.text, 300)
    gav.prolongProposed = pickDuration(J.gav.prolongations, p.duration, J.gav.prolongation or 3600)
    touch(d.id, { gav = json.encode(gav) })
    addEvent(d.id, 'gav_prolong_req', ctx, ('Demande de prolongation de la garde à vue (%s). %s'):format(fmtDur(gav.prolongProposed), gav.prolongReason))
    local msg = ('Prolongation de GAV demandée : %s (%s) — %s'):format(personName(gav.person), d.number, fmtDur(gav.prolongProposed))
    notifyRole('parquet', msg)
    notifyRole('siege', msg)
    refresh(d.id)
    return { ok = true }
end)

register('j_gavDecide', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavDecide')
    if not d then return fail(err) end
    local gav = gavOf(d)
    if not gav or not gav.prolongPending then return fail('Aucune demande de prolongation.') end
    gav.prolongPending = false
    gav.prolongProposed = nil
    local text = oneLine(p.text, 300)
    if p.accept == true then
        local granted = pickDuration(J.gav.prolongations, p.duration, gav.prolongProposed or J.gav.prolongation or 3600)
        gav.endsAt = gav.endsAt + granted
        gav.prolongations = (gav.prolongations or 0) + 1
        gav.warned, gav.expired = false, false
        addEvent(d.id, 'gav_prolong', ctx, ('Prolongation de la garde à vue autorisée pour %s. %s'):format(fmtDur(granted), text))
        notifyIdentifier(gav.byId, ('Prolongation de GAV autorisée de %s — %s'):format(fmtDur(granted), d.number))
        PV.discord('gav_long', 'Garde à vue prolongée', ('**%s** — prolongation de %s accordée.'):format(personName(gav.person), fmtDur(granted)),
            { { 'Dossier', d.number }, { 'Prolongations', tostring(gav.prolongations) }, { 'Décidé par', ctx.name } }, 'prolong:' .. d.id .. ':' .. tostring(gav.prolongations))
    else
        addEvent(d.id, 'gav_prolong', ctx, 'Prolongation de la garde à vue refusée. ' .. text)
        notifyIdentifier(gav.byId, ('Prolongation de GAV refusée — %s'):format(d.number))
    end
    touch(d.id, { gav = json.encode(gav) })
    refresh(d.id)
    return { ok = true }
end)

register('j_gavLift', function(ctx, p)
    local d, err = guard(ctx, p.id, 'gavLift')
    if not d then return fail(err) end
    local outcome
    for _, o in ipairs(J.gav.outcomes) do if o.key == p.outcome then outcome = o end end
    if not outcome then return fail('Issue de garde à vue invalide.') end

    local hearing
    if outcome.key == 'convocation' then
        local herr
        hearing, herr = validHearing(p.hearing)
        if not hearing then return fail(herr or 'Indiquez la date de la convocation.') end
    end

    local releasedBy = tostring(ctx.src or '')

    local gav = gavOf(d)
    gav.status, gav.outcome, gav.endedAt, gav.prolongPending = 'ended', outcome.key, now(), false
    gav.releasedBy = releasedBy
    local fields = { gav = json.encode(gav), gav_active = 0, lawyer_request = 0 }
    if outcome.key == 'defere' and d.status == 'enquete' then fields.status = 'parquet' end
    if hearing then
        gav.convocation = { at = hearing.startsAt, kind = hearing.kind, room = hearing.room }
        fields.gav = json.encode(gav)
        if d.status == 'enquete' then fields.status = 'audience' end
        createAudience(ctx, d, hearing)
    end
    touch(d.id, fields)
    addEvent(d.id, 'gav_end', ctx, ('%s. Libéré(e) par ID %s. %s'):format(outcome.label, releasedBy, oneLine(p.text, 300)))
    if hearing then
        local when = os.date('%d/%m/%Y à %H:%M', hearing.startsAt)
        addEvent(d.id, 'audience', ctx, ('Convocation remise : %s le %s.'):format(labelOf(J.hearings, hearing.kind), when))
        local msg = ('Convocation (COPJ) remise — %s (%s) : %s le %s.'):format(personName(gav.person), d.number, labelOf(J.hearings, hearing.kind), when)
        local opts = { cat = 'audience', kind = 'audience', title = 'Convocation fixée par l\'OPJ', at = hearing.startsAt, dossierId = d.id }
        notifyRole('parquet', msg, nil, opts)
        notifyRole('siege', msg, nil, opts)
    end
    if outcome.key == 'defere' then
        notifyRole('parquet', ('Personne déférée : %s (%s)'):format(personName(gav.person), d.number))
    end
    hookGav('end', d, gav.person)
    refresh(d.id)
    return { ok = true }
end)

register('j_lawyers', function(ctx)
    if not isOpj(ctx) and not (ctx.jrole == 'avocat' and ctx.boss) then return fail('Accès refusé.') end
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(tonumber(id))
        if xPlayer and playerRole(xPlayer) == 'avocat' then
            list[#list + 1] = { id = tonumber(id), name = PV.rpName(xPlayer) }
        end
    end
    return { list = list }
end)

register('j_designate', function(ctx, p)
    local d, err = guard(ctx, p.id, 'designate')
    if not d then return fail(err) end

    if p.mode == 'choisi' then
        local target = tonumber(p.target)
        local xT = target and ESX.GetPlayerFromId(target)
        if not xT or playerRole(xT) ~= 'avocat' then return fail("Cet avocat n'est pas disponible.") end
        if lawyerRow(d.id, xT.identifier) then return fail('Cet avocat est déjà rattaché au dossier.') end
        local name = PV.rpName(xT)
        MySQL.insert.await(
            "INSERT INTO `shado_pv_lawyers` (`dossier_id`, `lawyer_id`, `lawyer_name`, `kind`, `status`, `by_name`, `created_at`) VALUES (?, ?, ?, 'choisi', 'pending', ?, ?)",
            { d.id, xT.identifier, name, ctx.name, now() })
        touch(d.id, {})
        addEvent(d.id, 'lawyer_designate', ctx, ('Avocat choisi : Maître %s (en attente de réponse).'):format(name))
        TriggerClientEvent('shado_pv:notify', target, ('%s vous désigne comme avocat — %s. Ouvrez /%s pour répondre.'):format(ctx.name, d.number, Config.Command or 'tablette'))
    else
        if MySQL.scalar.await("SELECT 1 FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` = 'accepted' LIMIT 1", { d.id }) then
            return fail('Un avocat est déjà désigné.')
        end
        touch(d.id, { lawyer_request = 1 })
        addEvent(d.id, 'lawyer_request', ctx, "Demande d'avocat commis d'office.")
        notifyRole('avocat', ("Demande d'avocat commis d'office — %s (dossier %s)."):format(personName(decode(d.suspect, {})), d.number))
    end
    refresh(d.id)
    return { ok = true }
end)

register('j_assign', function(ctx, p)
    local d, err = guard(ctx, p.id, 'assign')
    if not d then return fail(err) end
    local target = tonumber(p.target)
    local xT = target and ESX.GetPlayerFromId(target)
    if not xT or playerRole(xT) ~= 'avocat' then return fail("Cet avocat n'est pas disponible.") end
    if lawyerRow(d.id, xT.identifier) then return fail('Cet avocat est déjà rattaché au dossier.') end
    local name = PV.rpName(xT)
    MySQL.insert.await(
        "INSERT INTO `shado_pv_lawyers` (`dossier_id`, `lawyer_id`, `lawyer_name`, `kind`, `status`, `by_name`, `created_at`) VALUES (?, ?, ?, 'commis', 'pending', ?, ?)",
        { d.id, xT.identifier, name, ctx.name, now() })
    touch(d.id, {})
    addEvent(d.id, 'lawyer_designate', ctx, ("Commis d'office : Maître %s désigné(e) par le bâtonnier."):format(name))
    TriggerClientEvent('shado_pv:notify', target, ("Le bâtonnier vous désigne d'office — %s. Ouvrez /%s pour répondre."):format(d.number, Config.Command or 'tablette'))
    refresh(d.id)
    return { ok = true }
end)

register('j_delete', function(ctx, p)
    local d, err = guard(ctx, p.id, 'remove')
    if not d then return fail(err) end
    for _, t in ipairs({ 'shado_pv_links', 'shado_pv_events', 'shado_pv_lawyers', 'shado_pv_audiences', 'shado_pv_mandats' }) do
        MySQL.update.await(('DELETE FROM `%s` WHERE `dossier_id` = ?'):format(t), { d.id })
    end
    MySQL.update.await('DELETE FROM `shado_pv_dossiers` WHERE `id` = ?', { d.id })
    if PV.attachPurge then PV.attachPurge('dossier', d.id) end
    PV.logWebhook('Dossier supprimé', ('**%s** — %s\nPar **%s**'):format(d.number, d.title, ctx.name))
    refresh(d.id)
    return { ok = true }
end)

register('j_lawyerRespond', function(ctx, p)
    if ctx.jrole ~= 'avocat' then return fail('Accès refusé.') end
    local d, access, w = loadDossier(ctx, p.id)
    if not d then return fail(access) end

    local accept = p.accept == true
    if w and w.status == 'pending' then
        MySQL.update.await('UPDATE `shado_pv_lawyers` SET `status` = ?, `accepted_at` = ? WHERE `dossier_id` = ? AND `lawyer_id` = ?',
            { accept and 'accepted' or 'declined', now(), d.id, ctx.identifier })
    elseif not w and access == 'limited' then
        if not accept then return { ok = true } end
        if MySQL.scalar.await("SELECT 1 FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` = 'accepted' LIMIT 1", { d.id }) then
            return fail('Un autre avocat a déjà pris cette demande.')
        end
        MySQL.insert.await(
            "INSERT INTO `shado_pv_lawyers` (`dossier_id`, `lawyer_id`, `lawyer_name`, `kind`, `status`, `by_name`, `created_at`, `accepted_at`) VALUES (?, ?, ?, 'commis', 'accepted', 'Commis d''office', ?, ?)",
            { d.id, ctx.identifier, ctx.name, now(), now() })
    else
        return fail('Aucune demande en attente.')
    end

    if accept then
        touch(d.id, { lawyer_request = 0 })
        addEvent(d.id, 'lawyer_accept', ctx, ('Maître %s prend en charge la défense.'):format(ctx.name))
        notifyIdentifier(d.created_id, ('Maître %s est désigné(e) — %s.'):format(ctx.name, d.number))
        local gav = gavOf(d)
        if gav and gav.byId then notifyIdentifier(gav.byId, ('Maître %s arrive pour la GAV — %s.'):format(ctx.name, d.number)) end
    else
        addEvent(d.id, 'lawyer_decline', ctx, ('Maître %s décline la défense.'):format(ctx.name))
        notifyIdentifier(d.created_id, ('Maître %s a décliné — %s.'):format(ctx.name, d.number))
    end
    refresh(d.id)
    return { ok = true }
end)

local alertCooldown = {}

register('j_alertParquet', function(ctx, p)
    local d, err = guard(ctx, p.id, 'alertParquet')
    if not d then return fail(err) end

    local reason
    for _, r in ipairs(J.parquetAlerts or {}) do
        if r.key == p.reason then reason = r end
    end
    if not reason then return fail('Motif invalide.') end

    local t = now()
    if alertCooldown[d.id] and t - alertCooldown[d.id] < 60 then
        return fail('Le parquet vient déjà d\'être prévenu pour ce dossier.')
    end
    alertCooldown[d.id] = t

    local urgent = p.urgent == true
    local text = oneLine(p.text, 300)
    local msg = ('%s — %s (%s)%s'):format(reason.label, d.title, d.number, text ~= '' and (' : ' .. text) or '')
    local opts = { cat = 'dossier', kind = urgent and 'danger' or 'warn', title = urgent and 'URGENT · Parquet' or 'Parquet à prévenir', dossierId = d.id }

    local online = 0
    if d.parquet_id and d.parquet_id ~= '' then
        notifyIdentifier(d.parquet_id, msg, opts)
        online = 1
    else
        online = notifyRole('parquet', msg, nil, opts)
    end
    addEvent(d.id, 'note', ctx, ('Parquet prévenu%s — %s.%s'):format(urgent and ' (urgent)' or '', reason.label, text ~= '' and (' ' .. text) or ''))
    PV.logWebhook('Parquet prévenu', ('**%s** — %s\n%s par **%s**'):format(d.number, d.title, reason.label, ctx.name))
    refresh(d.id)
    return { ok = true, online = online }
end)

local NOTIFY_TARGETS = {
    opj = { 'parquet', 'siege', 'avocat', 'greffe' },
    parquet = { 'opj', 'siege', 'avocat', 'greffe' },
    siege = { 'parquet', 'opj', 'avocat', 'greffe' },
    greffier = { 'parquet', 'siege', 'opj' },
    avocat = { 'parquet', 'siege', 'opj', 'greffe' },
}
local NOTIFY_LABEL = { parquet = 'Parquet', siege = 'Siège', opj = 'Service enquêteur', avocat = 'Défense', greffe = 'Greffe' }
local NOTIFY_REASONS_DEFAULT = {
    { key = 'info', label = 'Information' },
    { key = 'elements', label = 'Éléments nouveaux' },
    { key = 'gav_fin', label = 'Fin de garde à vue imminente' },
    { key = 'prolong', label = 'Demande de prolongation' },
    { key = 'presenter', label = 'Personne à présenter' },
    { key = 'audience', label = 'Audience / convocation' },
    { key = 'communication', label = 'Demande de communication du dossier' },
    { key = 'urgence', label = 'Urgence' },
}

local NCFG = (Config.Tablette and Config.Tablette.notify) or {}
local NOTIFY_REASONS = (type(NCFG.reasons) == 'table' and #NCFG.reasons > 0) and NCFG.reasons or NOTIFY_REASONS_DEFAULT
if type(NCFG.targets) == 'table' then for k, v in pairs(NCFG.targets) do NOTIFY_TARGETS[k] = v end end
if type(NCFG.labels) == 'table' then for k, v in pairs(NCFG.labels) do NOTIFY_LABEL[k] = v end end
local NOTIFY_COOLDOWN = tonumber(NCFG.cooldown) or 20

local function notifyConf(ctx)
    local list = {}
    for _, k in ipairs(NOTIFY_TARGETS[ctx.jrole or ''] or {}) do list[#list + 1] = { key = k, label = NOTIFY_LABEL[k] } end
    return { targets = list, reasons = NOTIFY_REASONS }
end

local notifyCooldown = {}
register('j_notify', function(ctx, p)
    local d, err = guard(ctx, p.id, 'notify')
    if not d then return fail(err) end
    local allowed = {}
    for _, k in ipairs(NOTIFY_TARGETS[ctx.jrole or ''] or {}) do allowed[k] = true end
    local targets, seen = {}, {}
    for _, k in ipairs(type(p.targets) == 'table' and p.targets or {}) do
        if allowed[k] and not seen[k] then seen[k] = true targets[#targets + 1] = k end
    end
    if #targets == 0 then return fail('Choisissez au moins un destinataire.') end
    local reason
    for _, r in ipairs(NOTIFY_REASONS) do if r.key == p.reason then reason = r end end
    if not reason then return fail('Motif invalide.') end

    local t = now()
    local ck = ('%s:%s'):format(d.id, ctx.identifier)
    if notifyCooldown[ck] and t - notifyCooldown[ck] < NOTIFY_COOLDOWN then return fail('Patientez quelques secondes avant un nouvel envoi.') end
    notifyCooldown[ck] = t

    local urgent = p.urgent == true or reason.key == 'urgence'
    local text = oneLine(p.text, 300)
    local msg = ('%s — %s (%s), de la part de %s%s'):format(reason.label, d.title, d.number, ctx.name, text ~= '' and (' : ' .. text) or '')
    local opts = { cat = 'dossier', kind = urgent and 'danger' or 'warn', title = urgent and 'URGENT · Dossier' or 'Dossier à suivre', dossierId = d.id }
    local online, names = 0, {}
    local function toId(id)
        if id and id ~= '' and id ~= ctx.identifier then notifyIdentifier(id, msg, opts) online = online + 1 end
    end
    for _, k in ipairs(targets) do
        names[#names + 1] = NOTIFY_LABEL[k]
        if k == 'parquet' then
            if d.parquet_id and d.parquet_id ~= '' then toId(d.parquet_id) else online = online + notifyRole('parquet', msg, nil, opts) end
        elseif k == 'siege' then
            if d.juge_id and d.juge_id ~= '' then toId(d.juge_id) else online = online + notifyRole('siege', msg, nil, opts) end
        elseif k == 'opj' then
            if d.created_id and d.created_id ~= '' then toId(d.created_id) else online = online + notifyRole('opj', msg, d.org, opts) end
        elseif k == 'greffe' then
            online = online + notifyRole('greffier', msg, nil, opts)
        elseif k == 'avocat' then
            for _, l in ipairs(MySQL.query.await("SELECT `lawyer_id` FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` = 'accepted'", { d.id }) or {}) do toId(l.lawyer_id) end
        end
    end
    addEvent(d.id, 'notify', ctx, ('Prévenu : %s%s — %s.%s'):format(table.concat(names, ', '), urgent and ' (urgent)' or '', reason.label, text ~= '' and (' ' .. text) or ''))
    touch(d.id, {})
    refresh(d.id)
    return { ok = true, online = online }
end)

local notifyParties
register('j_take', function(ctx, p)
    local d, err = guard(ctx, p.id, 'take')
    if not d then return fail(err) end
    if ctx.jrole == 'parquet' then
        touch(d.id, { parquet_id = ctx.identifier, parquet_name = ctx.name })
        addEvent(d.id, 'take', ctx, ('%s prend en charge le dossier.'):format(ctx.name))
        notifyIdentifier(d.created_id, ('Dossier %s pris en charge par %s (parquet).'):format(d.number, ctx.name), nil)
    else
        touch(d.id, { juge_id = ctx.identifier, juge_name = ctx.name })
        addEvent(d.id, 'take', ctx, ("%s est désigné(e) juge d'instruction."):format(ctx.name))
        notifyParties(d, ("Dossier %s : %s est désigné(e) juge d'instruction."):format(d.number, ctx.name), nil, ctx.identifier)
    end
    refresh(d.id)
    return { ok = true }
end)

function notifyParties(d, msg, opts, except)
    local seen = {}
    local function to(id)
        if id and id ~= '' and id ~= except and not seen[id] then
            seen[id] = true
            notifyIdentifier(id, msg, opts)
        end
    end
    to(d.created_id); to(d.parquet_id); to(d.juge_id)
    for _, l in ipairs(MySQL.query.await("SELECT `lawyer_id` FROM `shado_pv_lawyers` WHERE `dossier_id` = ? AND `status` = 'accepted'", { d.id }) or {}) do
        to(l.lawyer_id)
    end
end

register('j_decide', function(ctx, p)
    local decision = p.decision
    local map = {
        classement = 'dismiss', poursuite = 'prosecute', information = 'instruct', complement = 'complement',
        nonlieu = 'nonlieu', renvoi = 'refer',
    }
    local action = map[decision]
    if not action then return fail('Décision inconnue.') end
    local d, err = guard(ctx, p.id, action)
    if not d then return fail(err) end

    local text = str(p.text, 2000)
    local by = ctx.jrole == 'parquet' and { parquet_id = ctx.identifier, parquet_name = ctx.name } or { juge_id = ctx.identifier, juge_name = ctx.name }

    if decision == 'classement' or decision == 'nonlieu' then
        local motif = oneLine(p.motif, 200)
        if motif == '' then return fail('Indiquez le motif.') end
        by.status, by.closed_at = 'classe', now()
        touch(d.id, by)
        addEvent(d.id, 'decision', ctx, ('%s — %s. %s'):format(decision == 'classement' and 'Classement sans suite' or 'Ordonnance de non-lieu', motif, text))
        notifyParties(d, ('Dossier %s : %s.'):format(d.number, decision == 'classement' and 'classement sans suite' or 'non-lieu'), nil, ctx.identifier)
    elseif decision == 'complement' then
        if text == '' then return fail("Précisez les actes d'enquête demandés.") end
        by.status = 'enquete'
        touch(d.id, by)
        addEvent(d.id, 'decision', ctx, "Complément d'enquête demandé : " .. text)
        notifyIdentifier(d.created_id, ("Complément d'enquête demandé par le parquet — %s."):format(d.number))
    elseif decision == 'information' then
        by.status = 'instruction'
        touch(d.id, by)
        addEvent(d.id, 'decision', ctx, "Ouverture d'une information judiciaire. " .. text)
        notifyRole('siege', ("Nouvelle information judiciaire à instruire : %s — %s"):format(d.number, d.title))
        notifyParties(d, ("Information judiciaire ouverte — %s."):format(d.number), nil, ctx.identifier)
    else
        local h, herr = validHearing(p.hearing)
        if not h then return fail(herr) end
        createAudience(ctx, d, h)
        by.status = 'audience'
        touch(d.id, by)
        local when = os.date('%d/%m/%Y à %H:%M', h.startsAt)
        addEvent(d.id, 'decision', ctx, ('%s : %s le %s. %s'):format(
            decision == 'poursuite' and 'Poursuites engagées' or 'Renvoi devant le tribunal', labelOf(J.hearings, h.kind), when, text))
        notifyRole('siege', ('Nouvelle audience : %s le %s (%s)'):format(labelOf(J.hearings, h.kind), when, d.number), nil, { at = h.startsAt, title = 'Nouvelle audience', dossierId = d.id })
        notifyParties(d, ('Dossier %s : audience fixée le %s.'):format(d.number, when), { at = h.startsAt, title = 'Audience fixée', dossierId = d.id }, ctx.identifier)
    end
    PV.logWebhook('Décision judiciaire', ('**%s** — %s\n%s par **%s**'):format(d.number, d.title, decision, ctx.name))
    refresh(d.id)
    return { ok = true }
end)

register('j_reopen', function(ctx, p)
    local d, err = guard(ctx, p.id, 'reopen')
    if not d then return fail(err) end
    touch(d.id, { status = 'parquet' })
    MySQL.update.await('UPDATE `shado_pv_dossiers` SET `closed_at` = NULL WHERE `id` = ?', { d.id })
    addEvent(d.id, 'reopen', ctx, 'Dossier rouvert. ' .. oneLine(p.text, 300))
    notifyRole('parquet', ('Dossier rouvert : %s'):format(d.number))
    refresh(d.id)
    return { ok = true }
end)

register('j_audiences', function(ctx, p)
    local where, params = {}, {}
    if isJustice(ctx) then
        where[#where + 1] = '1 = 1'
    elseif isOpj(ctx) then
        where[#where + 1] = 'd.`org` = ?'
        params[#params + 1] = ctx.org
    elseif ctx.jrole == 'avocat' then
        where[#where + 1] = "d.`id` IN (SELECT `dossier_id` FROM `shado_pv_lawyers` WHERE `lawyer_id` = ? AND `status` = 'accepted')"
        params[#params + 1] = ctx.identifier
    else
        return fail('Accès refusé.')
    end
    if p.scope == 'past' then
        where[#where + 1] = 'a.`starts_at` < ?'
        params[#params + 1] = now() - 3600
    elseif p.scope ~= 'all' then
        where[#where + 1] = 'a.`starts_at` >= ?'
        params[#params + 1] = now() - 3600
    end
    local order = p.scope == 'past' and 'DESC' or 'ASC'
    local rows = MySQL.query.await(([[SELECT a.*, d.`number`, d.`title`, d.`suspect`
        FROM `shado_pv_audiences` a JOIN `shado_pv_dossiers` d ON d.`id` = a.`dossier_id`
        WHERE %s ORDER BY a.`starts_at` %s LIMIT 150]]):format(table.concat(where, ' AND '), order), params) or {}
    local list = {}
    for _, a in ipairs(rows) do list[#list + 1] = audienceOut(a) end
    return { list = list }
end)

register('j_audienceSave', function(ctx, p)
    local d, err = guard(ctx, p.dossierId or p.id, 'audienceNew')
    if not d then return fail(err) end
    local h, herr = validHearing(p)
    if not h then return fail(herr) end
    createAudience(ctx, d, h)
    touch(d.id, {})
    local when = os.date('%d/%m/%Y à %H:%M', h.startsAt)
    addEvent(d.id, 'audience', ctx, ('%s programmée le %s%s.'):format(labelOf(J.hearings, h.kind), when, h.room ~= '' and (' — ' .. h.room) or ''))
    notifyParties(d, ('Dossier %s : %s le %s.'):format(d.number, labelOf(J.hearings, h.kind), when), { at = h.startsAt, title = 'Audience fixée', dossierId = d.id }, ctx.identifier)
    refresh(d.id)
    return { ok = true }
end)

register('j_audienceSet', function(ctx, p)
    if not isJustice(ctx) then return fail('Accès refusé.') end
    local a = MySQL.single.await('SELECT * FROM `shado_pv_audiences` WHERE `id` = ?', { tonumber(p.id) })
    if not a then return fail('Audience introuvable.') end
    local d = loadDossier(ctx, a.dossier_id)
    if not d then return fail('Accès refusé.') end
    if a.status ~= 'prevue' then return fail('Cette audience est déjà clôturée.') end

    local status = p.status
    if status ~= 'tenue' and status ~= 'renvoyee' and status ~= 'annulee' then return fail('Statut invalide.') end
    MySQL.update.await('UPDATE `shado_pv_audiences` SET `status` = ? WHERE `id` = ?', { status, a.id })

    if status == 'renvoyee' then
        local h, herr = validHearing({ kind = a.kind, startsAt = p.startsAt, room = p.room or a.room, note = 'Renvoi' })
        if not h then
            MySQL.update.await("UPDATE `shado_pv_audiences` SET `status` = 'prevue' WHERE `id` = ?", { a.id })
            return fail(herr)
        end
        createAudience(ctx, d, h)
        addEvent(d.id, 'audience', ctx, ('Audience renvoyée au %s. %s'):format(os.date('%d/%m/%Y à %H:%M', h.startsAt), oneLine(p.text, 300)))
        notifyParties(d, ('Dossier %s : audience renvoyée au %s.'):format(d.number, os.date('%d/%m/%Y à %H:%M', h.startsAt)), { at = h.startsAt, title = 'Audience renvoyée', dossierId = d.id }, ctx.identifier)
    else
        addEvent(d.id, 'audience', ctx, status == 'tenue' and 'Audience tenue.' or 'Audience annulée.')
        if status == 'annulee' then
            notifyParties(d, ('Dossier %s : audience du %s annulée.'):format(d.number, os.date('%d/%m/%Y à %H:%M', a.starts_at)), { kind = 'warn', title = 'Audience annulée', dossierId = d.id }, ctx.identifier)
        end
    end
    touch(d.id, {})
    refresh(d.id)
    return { ok = true }
end)

local function cleanPeines(list)
    local out, kinds = {}, {}
    for _, k in ipairs(J.peineKinds) do kinds[k.key] = true end
    for _, p in ipairs(type(list) == 'table' and list or {}) do
        if type(p) == 'table' and kinds[p.kind] and #out < 8 then
            local item = { kind = p.kind, sursis = p.sursis == true, text = oneLine(p.text, 200) }
            if p.kind == 'amende' then item.amount = math.max(0, math.min(1000000, math.floor(tonumber(p.amount) or 0))) end
            if p.kind == 'prison' or p.kind == 'permis' then item.months = math.max(0, math.min(600, math.floor(tonumber(p.months) or 0))) end
            if p.kind == 'tig' then item.hours = math.max(0, math.min(400, math.floor(tonumber(p.hours) or 0))) end
            out[#out + 1] = item
        end
    end
    return out
end

local function peineText(p)
    local label = labelOf(J.peineKinds, p.kind)
    local sursis = p.sursis and ' avec sursis' or ''
    if p.kind == 'amende' then return ('%s : %d €%s'):format(label, p.amount or 0, sursis) end
    if p.kind == 'prison' then return ('%s : %d mois%s'):format(label, p.months or 0, p.sursis and ' avec sursis' or ' ferme') end
    if p.kind == 'permis' then return ('%s : %d mois%s'):format(label, p.months or 0, sursis) end
    if p.kind == 'tig' then return ('%s : %d heures'):format(label, p.hours or 0) end
    return label .. (p.text ~= '' and (' : ' .. p.text) or '')
end

local STATUS_LABEL = { enquete = 'Enquête', parquet = 'Parquet', instruction = 'Instruction', audience = 'Audience', juge = 'Jugé', classe = 'Classé' }
local MANDAT_STATUS = { actif = 'En vigueur', expire = 'Expiré', execute = 'Exécuté', annule = 'Annulé' }
local AUDIENCE_STATUS = { prevue = 'Prévue', tenue = 'Tenue', annulee = 'Annulée', renvoyee = 'Renvoyée' }
local LAWYER_STATUS = { accepted = 'Accepté', pending = 'En attente', declined = 'Refusé' }
local VERDICT = { culpabilite = 'Déclaré(e) coupable', relaxe = 'Relaxe', dispense = 'Dispense de peine' }

local function stamp(ts) return ts and os.date('%d/%m/%Y à %H:%M', ts) or '—' end
local function day(ts) return ts and os.date('%d/%m/%Y', ts) or '—' end

local function kvRows(rows)
    local out = {}
    for _, r in ipairs(rows) do
        if r[2] ~= nil and tostring(r[2]) ~= '' then out[#out + 1] = { r[1], tostring(r[2]) } end
    end
    return out
end

local function personRows(p)
    p = p or {}
    return kvRows({
        { 'Nom', (p.nom or ''):upper() }, { 'Prénom', p.prenom }, { 'Né(e) le', p.naissance },
        { 'Lieu de naissance', p.lieu_naissance }, { 'Nationalité', p.nationalite },
        { 'Profession', p.profession }, { 'Adresse', p.adresse }, { 'Téléphone', p.telephone },
    })
end

local function identity(p)
    p = p or {}
    local parts = { personName(p) }
    if (p.naissance or '') ~= '' then parts[#parts + 1] = ('né(e) le %s%s'):format(p.naissance, (p.lieu_naissance or '') ~= '' and (' à ' .. p.lieu_naissance) or '') end
    if (p.nationalite or '') ~= '' then parts[#parts + 1] = 'de nationalité ' .. p.nationalite end
    if (p.adresse or '') ~= '' then parts[#parts + 1] = 'demeurant ' .. p.adresse end
    return table.concat(parts, ', ')
end

local function newDoc(kind, title, number, head)
    return { kind = kind, title = title, number = number or '', head = { 'RÉPUBLIQUE FRANÇAISE', head or J.tribunal or '' }, meta = {}, sections = {}, signatures = {} }
end

local function meta(doc, key, value)
    if value ~= nil and tostring(value) ~= '' then doc.meta[#doc.meta + 1] = { key, tostring(value) } end
end

local function add(doc, title, body)
    local has = (body.lines and #body.lines > 0) or (body.kv and #body.kv > 0) or (body.table and #body.table.rows > 0)
    if has then doc.sections[#doc.sections + 1] = { title = title, lines = body.lines, kv = body.kv, table = body.table } end
end

local function signature(doc, label, name)
    doc.signatures[#doc.signatures + 1] = { label = label, name = name or '' }
end

local function peineLines(peines)
    local lines = {}
    for _, pe in ipairs(peines or {}) do lines[#lines + 1] = pe.kind == 'texte' and pe.text or peineText(pe) end
    return lines
end

local function eventRows(events, filter, limit)
    local rows = {}
    for i = #events, 1, -1 do
        local e = events[i]
        if not filter or filter(e) then
            rows[#rows + 1] = { stamp(e.at), e.role and e.role ~= '' and ('%s — %s'):format(e.author, e.role) or e.author, e.text }
            if #rows >= (limit or 150) then break end
        end
    end
    return rows
end

local function rightsRows(gav)
    local rows = {}
    for _, r in ipairs(J.gav.rights) do
        local it = gav.rights and gav.rights.items and gav.rights.items[r.key] or {}
        rows[#rows + 1] = { r.label, it.notified and 'Notifié' or 'Non notifié', it.requested and 'Demandé' or '—' }
    end
    return rows
end

local function gavKv(gav, d)
    return kvRows({
        { 'État', gav.status == 'active' and 'En cours' or 'Terminée' },
        { 'Début', stamp(gav.startedAt) },
        { 'Échéance', stamp(gav.endsAt) },
        { 'Durée choisie par l\'OPJ', gav.duration and fmtDur(gav.duration) or nil },
        { 'Prolongations', ('%d / %d'):format(gav.prolongations or 0, J.gav.maxProlongations or 1) },
        { 'Motif', gav.motif },
        { 'Placée par', gav.by },
        { 'Issue', gav.outcome and labelOf(J.gav.outcomes, gav.outcome) or nil },
        { 'Fin de la mesure', gav.endedAt and stamp(gav.endedAt) or nil },
        { 'Convocation', gav.convocation and ('%s le %s'):format(labelOf(J.hearings, gav.convocation.kind), stamp(gav.convocation.at)) or nil },
    })
end

local DOCS = {}

DOCS.dossier = function(d, _, ctx, access, w)
    local o = full(ctx, d, access, w)
    local org = Config.Orgs[d.org]
    local doc = newDoc('dossier', 'Fiche de procédure', d.number, 'Dossier de procédure judiciaire')
    meta(doc, 'Intitulé', o.title)
    meta(doc, 'Procédure', o.procedure)
    meta(doc, 'Service enquêteur', org and org.label)
    meta(doc, 'État', STATUS_LABEL[o.status] or o.status)
    meta(doc, 'Ouvert le', stamp(o.createdAt))
    meta(doc, 'Mis à jour le', stamp(o.updatedAt))
    if o.closedAt then meta(doc, 'Clos le', stamp(o.closedAt)) end

    add(doc, 'Personne mise en cause', { kv = personRows(o.suspect) })
    add(doc, 'Infractions', { lines = { (o.infractions or '') ~= '' and o.infractions or 'Non précisées' } })

    local people = {
        { 'Enquêteur', o.createdBy or '—', 'Service enquêteur' },
        { 'Parquet', (o.parquet or '') ~= '' and o.parquet or 'Non affecté', '' },
        { 'Juge', (o.juge or '') ~= '' and o.juge or '—', '' },
    }
    for _, l in ipairs(o.lawyers) do
        people[#people + 1] = { l.kind == 'commis' and 'Avocat commis d\'office' or 'Avocat', l.name, LAWYER_STATUS[l.status] or l.status }
    end
    add(doc, 'Intervenants', { table = { cols = { 'Fonction', 'Nom', 'Statut' }, rows = people } })

    if o.gav then
        add(doc, 'Garde à vue', { kv = gavKv(o.gav, d) })
        add(doc, 'Droits de la personne gardée à vue', { table = { cols = { 'Droit', 'Notification', 'Demande' }, rows = rightsRows(o.gav) } })
    end

    local pvs = {}
    for _, x in ipairs(o.pvs) do
        local t = PV.typesByKey[x.type]
        pvs[#pvs + 1] = { x.number, t and t.label or x.type, x.objet or '', Config.Orgs[x.org] and Config.Orgs[x.org].short or x.org, x.author, x.closedAt and day(x.closedAt) or 'Brouillon', x.defense and 'Oui' or '' }
    end
    add(doc, 'Pièces de procédure', { table = { cols = { 'N°', 'Type', 'Objet', 'Service', 'Auteur', 'Clôturé le', 'Défense' }, rows = pvs } })

    local mandats = {}
    for _, m in ipairs(o.mandats) do
        mandats[#mandats + 1] = { labelOf(J.mandatKinds, m.kind), personName(m.person), MANDAT_STATUS[m.status] or m.status, ('%s%s'):format(m.issuedBy or '', m.issuerRole and (' · ' .. m.issuerRole) or ''), stamp(m.expiresAt) }
    end
    add(doc, 'Mandats', { table = { cols = { 'Nature', 'Personne', 'État', 'Délivré par', 'Valable jusqu\'au' }, rows = mandats } })

    local auds = {}
    for _, a in ipairs(o.audiences) do
        auds[#auds + 1] = { stamp(a.startsAt), labelOf(J.hearings, a.kind), a.room or '', AUDIENCE_STATUS[a.status] or a.status, a.note or '' }
    end
    add(doc, 'Audiences', { table = { cols = { 'Date', 'Nature', 'Lieu', 'État', 'Observations' }, rows = auds } })

    if o.decision then
        local lines = { VERDICT[o.decision.verdict] or o.decision.verdict }
        for _, l in ipairs(peineLines(o.decision.peines)) do lines[#lines + 1] = l end
        if (o.decision.motifs or '') ~= '' then lines[#lines + 1] = 'Motifs : ' .. o.decision.motifs end
        add(doc, ('Décision rendue le %s par %s'):format(day(o.decision.at), o.decision.magistrat or '—'), { lines = lines })
    end

    add(doc, 'Chronologie de la procédure', { table = { cols = { 'Date', 'Auteur', 'Événement' }, rows = eventRows(o.events) } })
    return doc
end

DOCS.gav = function(d, _, ctx, access, w)
    local o = full(ctx, d, access, w)
    local gav = o.gav
    if not gav then return nil end
    local doc = newDoc('gav', 'Notification de garde à vue', d.number, 'Procès-verbal de notification des droits')
    meta(doc, 'Dossier', ('%s — %s'):format(d.number, d.title))
    meta(doc, 'Début de la mesure', stamp(gav.startedAt))
    meta(doc, 'Échéance', stamp(gav.endsAt))
    add(doc, 'Personne gardée à vue', { kv = personRows(gav.person) })
    add(doc, 'Mesure', { kv = gavKv(gav, d) })
    if (gav.prolongReason or '') ~= '' then add(doc, 'Éléments justifiant la prolongation', { lines = { gav.prolongReason } }) end
    add(doc, 'Droits notifiés', { table = { cols = { 'Droit', 'Notification', 'Demande' }, rows = rightsRows(gav) } })
    local lawyers = {}
    for _, l in ipairs(o.lawyers) do lawyers[#lawyers + 1] = { l.name, l.kind == 'commis' and 'Commis d\'office' or 'Choisi', LAWYER_STATUS[l.status] or l.status } end
    add(doc, 'Assistance d\'un avocat', { table = { cols = { 'Avocat', 'Désignation', 'Statut' }, rows = lawyers } })
    add(doc, 'Déroulement de la mesure', { table = { cols = { 'Date', 'Auteur', 'Événement' }, rows = eventRows(o.events, function(e) return e.kind:find('^gav') or e.kind == 'rights' or e.kind:find('^lawyer') end) } })
    signature(doc, 'L\'officier de police judiciaire', gav.by)
    signature(doc, 'La personne gardée à vue', personName(gav.person))
    if (gav.prolongations or 0) > 0 then signature(doc, 'Visa du parquet', o.parquet) end
    return doc
end

DOCS.jugement = function(d, _, ctx, access, w)
    local o = full(ctx, d, access, w)
    local dec = o.decision
    if not dec then return nil end
    local doc = newDoc('jugement', 'Jugement', d.number, J.tribunal)
    meta(doc, 'Au nom du peuple français', '')
    meta(doc, 'Dossier', ('%s — %s'):format(d.number, d.title))
    meta(doc, 'Rendu le', stamp(dec.at))
    meta(doc, 'Magistrat', dec.magistrat)
    meta(doc, 'Procédure', o.procedure)
    add(doc, 'Personne jugée', { kv = personRows(o.suspect) })
    add(doc, 'Infractions reprochées', { lines = { (o.infractions or '') ~= '' and o.infractions or 'Non précisées' } })
    local auds = {}
    for _, a in ipairs(o.audiences) do
        if a.status == 'tenue' then auds[#auds + 1] = { stamp(a.startsAt), labelOf(J.hearings, a.kind), a.room or '' } end
    end
    add(doc, 'Audiences tenues', { table = { cols = { 'Date', 'Nature', 'Lieu' }, rows = auds } })
    if (dec.motifs or '') ~= '' then add(doc, 'Motifs de la décision', { lines = { dec.motifs } }) end
    local lines = { VERDICT[dec.verdict] or dec.verdict }
    for _, l in ipairs(peineLines(dec.peines)) do lines[#lines + 1] = l end
    if dec.verdict == 'culpabilite' then lines[#lines + 1] = 'La présente condamnation est inscrite au casier judiciaire.' end
    add(doc, 'Dispositif', { lines = lines })
    signature(doc, 'Le magistrat', dec.magistrat)
    signature(doc, 'Le greffier', '')
    return doc
end

DOCS.mandat = function(d, id)
    local m = MySQL.single.await('SELECT * FROM `shado_pv_mandats` WHERE `id` = ? AND `dossier_id` = ?', { id, d.id })
    if not m then return nil end
    local o = mandatOut(m)
    local doc = newDoc('mandat', labelOf(J.mandatKinds, o.kind), d.number, J.tribunal)
    meta(doc, 'Dossier', ('%s — %s'):format(d.number, d.title))
    meta(doc, 'Procédure', d.procedure_no)
    meta(doc, 'Délivré le', stamp(o.issuedAt))
    meta(doc, 'Valable jusqu\'au', stamp(o.expiresAt))
    meta(doc, 'État', MANDAT_STATUS[o.status] or o.status)
    add(doc, 'Personne visée', { kv = personRows(o.person) })
    add(doc, 'Infractions', { lines = { (d.infractions or '') ~= '' and d.infractions or 'Non précisées' } })
    if (o.note or '') ~= '' then add(doc, 'Motif du mandat', { lines = { o.note } }) end
    add(doc, 'Autorité', { kv = kvRows({ { 'Délivré par', o.issuedBy }, { 'Fonction', o.issuerRole }, { 'Clos le', o.closedAt and stamp(o.closedAt) or nil } }) })
    add(doc, 'Mentions', { lines = { 'Ce mandat est exécutoire sur l\'ensemble du territoire. Les forces de l\'ordre sont requises de le mettre à exécution.' } })
    signature(doc, o.issuerRole or 'Le magistrat', o.issuedBy)
    return doc
end

DOCS.audience = function(d, id, ctx, access, w)
    local o = full(ctx, d, access, w)
    local a
    for _, x in ipairs(o.audiences) do
        if x.id == id then a = x end
    end
    if not a then return nil end
    local doc = newDoc('audience', 'Convocation à l\'audience', d.number, J.tribunal)
    meta(doc, 'Nature', labelOf(J.hearings, a.kind))
    meta(doc, 'Date et heure', stamp(a.startsAt))
    meta(doc, 'Lieu', a.room)
    meta(doc, 'État', AUDIENCE_STATUS[a.status] or a.status)
    add(doc, 'Personne convoquée', { kv = personRows(o.suspect) })
    add(doc, 'Affaire', { kv = kvRows({ { 'Dossier', ('%s — %s'):format(d.number, d.title) }, { 'Procédure', o.procedure }, { 'Infractions', o.infractions } }) })
    local people = {
        { 'Parquet', (o.parquet or '') ~= '' and o.parquet or 'Non affecté' },
        { 'Juge', (o.juge or '') ~= '' and o.juge or '—' },
    }
    for _, l in ipairs(o.lawyers) do people[#people + 1] = { 'Avocat', l.name } end
    add(doc, 'Intervenants', { table = { cols = { 'Fonction', 'Nom' }, rows = people } })
    if (a.note or '') ~= '' then add(doc, 'Observations', { lines = { a.note } }) end
    add(doc, 'Mentions', { lines = {
        'La personne convoquée est tenue de se présenter à la date et au lieu indiqués, munie d\'une pièce d\'identité.',
        'Elle peut se faire assister d\'un avocat. À défaut de comparution, la décision pourra être rendue en son absence.',
    } })
    signature(doc, 'Pour la juridiction', (o.juge or '') ~= '' and o.juge or o.parquet)
    signature(doc, 'La personne convoquée', personName(o.suspect))
    return doc
end

local function casierDoc(profile, ctx)
    local p = profile.person
    local doc = newDoc('casier', profile.limited and 'Fiche d\'identification' or 'Fiche personne et casier judiciaire', '', 'Fichier des personnes')
    meta(doc, 'Personne', personName(p))
    meta(doc, 'Consulté par', ctx.name)
    meta(doc, 'Consulté le', stamp(now()))
    local rows = personRows(p)
    if profile.age then rows[#rows + 1] = { 'Âge', profile.age .. ' ans' } end
    if p.sexe then rows[#rows + 1] = { 'Sexe', p.sexe } end
    if p.taille then rows[#rows + 1] = { 'Taille', p.taille .. ' cm' } end
    rows[#rows + 1] = { 'Fichier population', profile.game and 'Citoyen enregistré' or 'Hors fichier' }
    add(doc, 'Identité', { kv = rows })
    if profile.licenses then
        local lic = {}
        for _, l in ipairs(profile.licenses) do lic[#lic + 1] = { l.label or l.type } end
        add(doc, 'Permis et licences', { table = { cols = { 'Titre' }, rows = lic } })
    end
    if profile.wanted then add(doc, 'Alerte', { lines = { 'Personne recherchée : un mandat est en vigueur.' } }) end
    if not profile.limited then
        local mandats = {}
        for _, m in ipairs(profile.mandats) do
            mandats[#mandats + 1] = { labelOf(J.mandatKinds, m.kind), m.dossierNo or '', ('%s%s'):format(m.issuedBy or '', m.issuerRole and (' · ' .. m.issuerRole) or ''), stamp(m.expiresAt) }
        end
        add(doc, 'Mandats en vigueur', { table = { cols = { 'Nature', 'Dossier', 'Délivré par', 'Valable jusqu\'au' }, rows = mandats } })
        local sentences = {}
        for _, s in ipairs(profile.sentences) do
            sentences[#sentences + 1] = { day(s.at), s.juridiction or '', s.infraction or '', table.concat(peineLines(s.peines), ' ; '), s.manual and 'Inscription manuelle' or (s.dossierNo or '') }
        end
        if #sentences == 0 then add(doc, 'Casier judiciaire', { lines = { 'Néant — aucune inscription au casier.' } })
        else add(doc, 'Casier judiciaire', { table = { cols = { 'Date', 'Juridiction', 'Infraction', 'Sanction', 'Référence' }, rows = sentences } }) end
        local procs = {}
        for _, x in ipairs(profile.dossiers) do procs[#procs + 1] = { x.number, x.title, STATUS_LABEL[x.status] or x.status } end
        add(doc, 'Procédures en cours', { table = { cols = { 'Dossier', 'Intitulé', 'État' }, rows = procs } })
    end
    local pvs = {}
    for _, x in ipairs(profile.pvs) do pvs[#pvs + 1] = { x.number, x.typeLabel, x.objet or '', x.orgShort, x.author or '', day(x.at) } end
    add(doc, 'Procès-verbaux', { table = { cols = { 'N°', 'Type', 'Objet', 'Service', 'Auteur', 'Date' }, rows = pvs } })
    return doc
end

register('j_judge', function(ctx, p)
    local d, err = guard(ctx, p.id, 'judge')
    if not d then return fail(err) end
    if p.mode == 'delibere' then
        local h, herr = validHearing({ kind = 'delibere', startsAt = p.startsAt, room = p.room, note = 'Rendu de la décision' })
        if not h then return fail(herr or 'Indiquez la date du délibéré.') end
        local current = tonumber(p.audienceId)
        if current then
            MySQL.update.await("UPDATE `shado_pv_audiences` SET `status` = 'tenue' WHERE `id` = ? AND `dossier_id` = ?", { current, d.id })
        else
            MySQL.update.await("UPDATE `shado_pv_audiences` SET `status` = 'tenue' WHERE `dossier_id` = ? AND `status` = 'prevue' ORDER BY `starts_at` LIMIT 1", { d.id })
        end
        createAudience(ctx, d, h)
        touch(d.id, { juge_id = d.juge_id or ctx.identifier, juge_name = d.juge_name or ctx.name })
        local when = os.date('%d/%m/%Y à %H:%M', h.startsAt)
        addEvent(d.id, 'audience', ctx, ('Affaire mise en délibéré — décision attendue le %s. %s'):format(when, str(p.motifs, 500)))
        notifyParties(d, ('Dossier %s : affaire mise en délibéré, décision le %s.'):format(d.number, when), { at = h.startsAt, title = 'Mise en délibéré', dossierId = d.id }, ctx.identifier)
        refresh(d.id)
        return { ok = true }
    end

    local verdict = p.verdict
    if verdict ~= 'culpabilite' and verdict ~= 'relaxe' and verdict ~= 'dispense' then return fail('Verdict invalide.') end
    local peines = verdict == 'culpabilite' and cleanPeines(p.peines) or {}
    if verdict == 'culpabilite' and #peines == 0 then return fail('Prononcez au moins une peine.') end
    local motifs = str(p.motifs, 3000)

    local suspect = decode(d.suspect, {})
    local ts = now()
    local decision = { verdict = verdict, peines = peines, motifs = motifs, at = ts, magistrat = ctx.name, jurisdiction = J.tribunal }

    touch(d.id, { status = 'juge', closed_at = ts, decision = json.encode(decision), juge_id = d.juge_id or ctx.identifier, juge_name = d.juge_name or ctx.name })

    local aid = tonumber(p.audienceId)
    if aid then
        MySQL.update.await("UPDATE `shado_pv_audiences` SET `status` = 'tenue' WHERE `id` = ? AND `dossier_id` = ?", { aid, d.id })
    else
        MySQL.update.await("UPDATE `shado_pv_audiences` SET `status` = 'tenue' WHERE `dossier_id` = ? AND `status` = 'prevue' ORDER BY `starts_at` LIMIT 1", { d.id })
    end

    local lines = {}
    for _, pe in ipairs(peines) do lines[#lines + 1] = peineText(pe) end
    local verdictLabel = verdict == 'culpabilite' and 'Déclaré(e) coupable' or (verdict == 'relaxe' and 'Relaxe' or 'Dispense de peine')
    addEvent(d.id, 'jugement', ctx, ('%s. %s %s'):format(verdictLabel, table.concat(lines, ' · '), motifs), 'all', decision)

    if verdict == 'culpabilite' then
        local nom, prenom, naiss = suspectCols(suspect)
        MySQL.insert.await(
            'INSERT INTO `shado_pv_casier` (`dossier_id`, `dossier_no`, `person`, `nom_k`, `prenom_k`, `naissance`, `juridiction`, `infraction`, `verdict`, `peines`, `magistrat`, `decided_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            { d.id, d.number, json.encode(suspect), nom, prenom, naiss, J.tribunal, d.infractions, verdict, json.encode(peines), ctx.name, ts })

        for _, pe in ipairs(peines) do
            if pe.kind == 'amende' and not pe.sursis and (pe.amount or 0) > 0 then
                local who = PV.billing.find(suspect.nom, suspect.prenom, suspect.naissance)
                local billId, why = PV.billing.send(who, ctx, 'Amende jugement ' .. d.number, pe.amount)
                PV.billing.report(ctx, billId and 'Amende envoyée en facture au condamné.' or ('Jugement enregistré sans facture : ' .. why .. '.'), billId ~= nil)
            end
        end
    end

    MySQL.update.await("UPDATE `shado_pv_mandats` SET `status` = 'annule', `closed_at` = ? WHERE `dossier_id` = ? AND `status` = 'actif' AND `kind` IN ('recherche', 'amener')", { ts, d.id })

    if J.Hooks and J.Hooks.onSentence then
        pcall(J.Hooks.onSentence, { dossier = d.number, dossierId = d.id, person = suspect, verdict = verdict, peines = peines, magistrat = ctx.name })
    end
    notifyParties(d, ('Jugement rendu — %s : %s.'):format(d.number, verdictLabel), nil, ctx.identifier)
    PV.logWebhook('Jugement', ('**%s** — %s\n%s\n%s\nPar **%s**'):format(d.number, d.title, verdictLabel, table.concat(lines, '\n'), ctx.name))
    refresh(d.id)
    return { ok = true }
end)

register('j_mandatSave', function(ctx, p)
    local d, err = guard(ctx, p.id, 'mandat')
    if not d then return fail(err) end
    local kind
    for _, k in ipairs(J.mandatKinds) do if k.key == p.kind then kind = k end end
    if not kind or not inList(kind.roles, ctx.jrole) then return fail('Ce type de mandat ne relève pas de votre fonction.') end

    local suspect = decode(d.suspect, {})
    local person = (type(p.person) == 'table' and p.person.nom and p.person.nom ~= '') and cleanSuspect(p.person) or suspect
    if (person.nom or '') == '' then return fail('Identité de la personne visée manquante.') end

    local days = math.max(1, math.min(J.mandatMaxDays or 60, math.floor(tonumber(p.days) or 30)))
    local nom, prenom, naiss = suspectCols(person)
    local ts = now()
    MySQL.insert.await(
        'INSERT INTO `shado_pv_mandats` (`dossier_id`, `kind`, `person`, `nom_k`, `prenom_k`, `naissance`, `note`, `status`, `issued_by`, `issuer_role`, `issued_at`, `expires_at`) VALUES (?, ?, ?, ?, ?, ?, ?, \'actif\', ?, ?, ?, ?)',
        { d.id, kind.key, json.encode(person), nom, prenom, naiss, oneLine(p.note, 400), ctx.name, roleLabel(ctx), ts, ts + days * DAY })
    touch(d.id, {})
    addEvent(d.id, 'mandat', ctx, ('%s décerné contre %s (validité %d jours). %s'):format(kind.label, personName(person), days, oneLine(p.note, 400)))
    notifyRole('opj', ('%s : %s — dossier %s'):format(kind.label, personName(person), d.number))
    PV.logWebhook(kind.label, ('Contre **%s** — %s\nPar **%s**'):format(personName(person), d.number, ctx.name))
    if J.Hooks and J.Hooks.onMandat then pcall(J.Hooks.onMandat, { kind = kind.key, person = person, dossier = d.number }) end
    refresh(d.id)
    return { ok = true }
end)

register('j_mandatSet', function(ctx, p)
    local m = MySQL.single.await('SELECT * FROM `shado_pv_mandats` WHERE `id` = ?', { tonumber(p.id) })
    if not m then return fail('Mandat introuvable.') end
    local d, access, w = loadDossier(ctx, m.dossier_id)
    if not d then return fail('Accès refusé.') end
    if m.status ~= 'actif' then return fail('Ce mandat est déjà clos.') end

    local ts = now()
    if p.status == 'execute' then
        if not isOpj(ctx) then return fail('Seuls les enquêteurs exécutent un mandat.') end
        MySQL.update.await("UPDATE `shado_pv_mandats` SET `status` = 'execute', `closed_at` = ? WHERE `id` = ?", { ts, m.id })
        addEvent(d.id, 'mandat', ctx, ('%s exécuté par %s. %s'):format(labelOf(J.mandatKinds, m.kind), ctx.name, oneLine(p.text, 300)))
        notifyIdentifier(d.parquet_id, ('Mandat exécuté — %s'):format(d.number))
        notifyIdentifier(d.juge_id, ('Mandat exécuté — %s'):format(d.number))
    elseif p.status == 'annule' then
        if not isMagistrat(ctx) then return fail('Seul un magistrat peut annuler un mandat.') end
        MySQL.update.await("UPDATE `shado_pv_mandats` SET `status` = 'annule', `closed_at` = ? WHERE `id` = ?", { ts, m.id })
        addEvent(d.id, 'mandat', ctx, ('%s annulé. %s'):format(labelOf(J.mandatKinds, m.kind), oneLine(p.text, 300)))
    else
        return fail('Statut invalide.')
    end
    refresh(d.id)
    return { ok = true }
end)

local CC = Config.Casier or {}

local function likeEsc(s)
    return (tostring(s or ''):gsub('[\\%%_]', '\\%0'))
end

local function parseBirth(s)
    s = tostring(s or '')
    local y, m, d = s:match('^(%d%d%d%d)[%-/%.](%d%d?)[%-/%.](%d%d?)')
    if not y then d, m, y = s:match('^(%d%d?)[%-/%.](%d%d?)[%-/%.](%d%d%d%d)') end
    if not y then return nil end
    return tonumber(y), tonumber(m), tonumber(d)
end

local function birthCanon(s)
    local y, m, d = parseBirth(s)
    if y then return ('%04d%02d%02d'):format(y, m, d) end
    return (tostring(s or ''):gsub('[^%d]', ''))
end

local function birthFmt(s)
    local y, m, d = parseBirth(s)
    if y then return ('%02d/%02d/%04d'):format(d, m, y) end
    return tostring(s or '')
end

local function ageOf(s)
    local y, m, d = parseBirth(s)
    if not y then return nil end
    local t = os.date('*t')
    local age = t.year - y
    if t.month < m or (t.month == m and t.day < d) then age = age - 1 end
    return age >= 0 and age or nil
end

local warnedUsers = false
local function gameUsers(rawNom, rawPrenom)
    local u = CC.users
    if not u then return {} end
    local q = ('SELECT `%s` AS id, `%s` AS first, `%s` AS last, `%s` AS birth, `%s` AS sex, `%s` AS height FROM `%s` WHERE `%s` LIKE ? AND `%s` LIKE ? ORDER BY `%s`, `%s` LIMIT 25')
        :format(u.identifier, u.first, u.last, u.birth, u.sex, u.height, u.table, u.last, u.first, u.last, u.first)
    local ok, rows = pcall(function()
        return MySQL.query.await(q, { likeEsc(rawNom) .. '%', rawPrenom ~= '' and (likeEsc(rawPrenom) .. '%') or '%' })
    end)
    if not ok then
        if not warnedUsers then
            warnedUsers = true
            print('^3[shado_pv] Fichier des personnes : lecture de la table des joueurs impossible, vérifiez Config.Casier.users.^7')
        end
        return {}
    end
    return rows or {}
end

local function licensesOf(identifier)
    local L = CC.licenses
    if not L or not identifier then return nil end
    local ok, rows = pcall(function()
        return MySQL.query.await(('SELECT ul.`%s` AS ltype, l.`label` AS llabel FROM `%s` ul LEFT JOIN `%s` l ON l.`type` = ul.`%s` WHERE ul.`%s` = ?')
            :format(L.type, L.table, L.labels, L.type, L.owner), { identifier })
    end)
    if not ok then
        ok, rows = pcall(function()
            return MySQL.query.await(('SELECT `%s` AS ltype FROM `%s` WHERE `%s` = ?'):format(L.type, L.table, L.owner), { identifier })
        end)
    end
    if not ok then return nil end
    local list = {}
    for _, r in ipairs(rows or {}) do list[#list + 1] = { type = r.ltype, label = r.llabel or r.ltype } end
    return list
end

local drivingSet = {}
for _, k in ipairs(CC.driving or {}) do drivingSet[k] = true end

local KINDS = { condamnation = 'culpabilite', contravention = 'contravention', mention = 'mention', avertissement = 'avertissement' }

local function casierRights(ctx)
    local on = ctx.feat == nil or ctx.feat.casier ~= false
    local full = on and ((isOpj(ctx) and (ctx.boss or ctx.grade >= ctx.dg.casier)) or isJustice(ctx))
    local limited = on and (not full) and ctx.org ~= nil and not ctx.judicial and (ctx.boss or ctx.grade >= ctx.dg.casier)
    local add = full and (isJustice(ctx) or (isOpj(ctx) and (ctx.boss or ctx.grade >= ctx.dg.casierAdd)))
    local del = full and ((isJustice(ctx) and ctx.jchief) or (isOpj(ctx) and ctx.boss))
    return full, limited and true or false, add and true or false, del and true or false
end

local function searchCasier(ctx, p)
    local full, limited, canAdd, canDelete = casierRights(ctx)
    if not full and not limited then return fail('Accès refusé.') end

    local rawNom, rawPrenom = oneLine(p.nom, 60), oneLine(p.prenom, 60)
    local nom, prenom = norm(rawNom), norm(rawPrenom)
    if #nom < 2 then return fail('Saisissez au moins 2 lettres du nom.') end
    local likeNom = nom .. '%'
    local likePrenom = prenom ~= '' and (prenom .. '%') or '%'
    local naiss = birthCanon(p.naissance)

    local order = {}
    local function birthOk(nb)
        local bc = birthCanon(nb)
        return naiss == '' or bc == '' or bc == naiss
    end
    local function slot(person, nk, pk, bc)
        for _, pr in ipairs(order) do
            if pr._nk == nk and pr._pk == pk and (pr._bc == bc or bc == '' or pr._bc == '') then
                if pr._bc == '' and bc ~= '' then pr._bc = bc end
                return pr
            end
        end
        local pr = { _nk = nk, _pk = pk, _bc = bc, person = person, sentences = {}, mandats = {}, dossiers = {}, pvs = {} }
        order[#order + 1] = pr
        return pr
    end

    for _, u in ipairs(gameUsers(rawNom, rawPrenom)) do
        if birthOk(u.birth) then
            local sex = tostring(u.sex or ''):lower()
            local pr = slot({
                nom = u.last or '', prenom = u.first or '', naissance = birthFmt(u.birth),
                sexe = (sex == 'm' and 'Homme') or (sex == 'f' and 'Femme') or nil,
                taille = tonumber(u.height),
            }, norm(u.last), norm(u.first), birthCanon(u.birth))
            pr.game, pr._id, pr.age = true, u.id, ageOf(u.birth)
        end
    end

    if full then
        for _, c in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_casier` WHERE `nom_k` LIKE ? AND `prenom_k` LIKE ? ORDER BY `decided_at` DESC LIMIT 200', { likeNom, likePrenom }) or {}) do
            if birthOk(c.naissance) then
                local s = slot(decode(c.person, {}), c.nom_k, c.prenom_k, birthCanon(c.naissance))
                s.sentences[#s.sentences + 1] = {
                    id = c.id, manual = (tonumber(c.dossier_id) or 0) == 0, kind = c.verdict,
                    dossierNo = c.dossier_no, at = c.decided_at, juridiction = c.juridiction, infraction = c.infraction,
                    verdict = c.verdict, peines = decode(c.peines, {}), magistrat = c.magistrat,
                }
            end
        end
        for _, m in ipairs(MySQL.query.await("SELECT m.*, d.`number` FROM `shado_pv_mandats` m JOIN `shado_pv_dossiers` d ON d.`id` = m.`dossier_id` WHERE m.`status` = 'actif' AND (m.`expires_at` IS NULL OR m.`expires_at` >= ?) AND m.`nom_k` LIKE ? AND m.`prenom_k` LIKE ? LIMIT 50", { now(), likeNom, likePrenom }) or {}) do
            if birthOk(m.naissance) then
                local s = slot(decode(m.person, {}), m.nom_k, m.prenom_k, birthCanon(m.naissance))
                local out = mandatOut(m)
                out.dossierNo = m.number
                s.mandats[#s.mandats + 1] = out
            end
        end
        for _, d in ipairs(MySQL.query.await("SELECT `id`, `org`, `number`, `title`, `status`, `infractions`, `suspect`, `suspect_nom`, `suspect_prenom`, `suspect_naissance` FROM `shado_pv_dossiers` WHERE `status` NOT IN ('classe', 'juge') AND `suspect_nom` LIKE ? AND `suspect_prenom` LIKE ? LIMIT 200", { likeNom, likePrenom }) or {}) do
            if birthOk(d.suspect_naissance) and (isJustice(ctx) or d.org == ctx.org) then
                local s = slot(decode(d.suspect, {}), norm(d.suspect_nom), norm(d.suspect_prenom), birthCanon(d.suspect_naissance))
                s.dossiers[#s.dossiers + 1] = { id = d.id, number = d.number, title = d.title, status = d.status, infractions = d.infractions }
            end
        end
    else
        for _, m in ipairs(MySQL.query.await("SELECT `person`, `nom_k`, `prenom_k`, `naissance` FROM `shado_pv_mandats` WHERE `status` = 'actif' AND (`expires_at` IS NULL OR `expires_at` >= ?) AND `nom_k` LIKE ? AND `prenom_k` LIKE ? LIMIT 50", { now(), likeNom, likePrenom }) or {}) do
            if birthOk(m.naissance) then
                slot(decode(m.person, {}), m.nom_k, m.prenom_k, birthCanon(m.naissance)).wanted = true
            end
        end
    end

    for _, row in ipairs(MySQL.query.await('SELECT `id`, `org`, `number`, `status`, `type`, `objet`, `infraction`, `person`, `author`, `author_id`, `created_at`, `closed_at` FROM `shado_pv` WHERE `person` LIKE ? ORDER BY `id` DESC LIMIT 300', { '%' .. likeEsc(rawNom) .. '%' }) or {}) do
        local pe = decode(row.person, {})
        local nk, pk = norm(pe.nom), norm(pe.prenom)
        if nk ~= '' and nk:find('^' .. nom) and (prenom == '' or pk:find('^' .. prenom)) and birthOk(pe.naissance) and PV.canViewPv(ctx, row) then
            local pr = slot({
                nom = pe.nom or '', prenom = pe.prenom or '', naissance = birthFmt(pe.naissance),
                lieu_naissance = pe.lieu_naissance, nationalite = pe.nationalite,
            }, nk, pk, birthCanon(pe.naissance))
            local t = PV.typesByKey[row.type]
            local oc = Config.Orgs[row.org]
            pr.pvs[#pr.pvs + 1] = {
                id = row.id, number = row.number, status = row.status, type = row.type,
                typeLabel = t and t.label or row.type, org = row.org, orgShort = oc and oc.short or row.org,
                objet = row.objet, infraction = row.infraction, author = row.author, at = row.closed_at or row.created_at,
            }
        end
    end

    local list = {}
    for _, pr in ipairs(order) do
        if #list >= 30 then break end
        if pr.game and pr._id then
            pr.licenses = licensesOf(pr._id)
            if pr.licenses then
                pr.driving = false
                for _, l in ipairs(pr.licenses) do if drivingSet[l.type] then pr.driving = true end end
            end
        end
        if not pr.age then pr.age = ageOf(pr.person.naissance) end
        pr.person.naissance = birthFmt(pr.person.naissance)
        table.sort(pr.sentences, function(a, b) return (a.at or 0) > (b.at or 0) end)
        table.sort(pr.pvs, function(a, b) return (a.at or 0) > (b.at or 0) end)
        pr.wanted = pr.wanted or #pr.mandats > 0
        pr.limited = limited
        pr._nk, pr._pk, pr._bc, pr._id = nil, nil, nil, nil
        list[#list + 1] = pr
    end

    PV.logWebhook('Consultation du casier', ('**%s %s** consulté par **%s**'):format(rawNom, rawPrenom, ctx.name))
    return { list = list, limited = limited, canAdd = canAdd, canDelete = canDelete }
end

register('j_casier', searchCasier)

register('j_printables', function(ctx, p)
    local d, access = loadDossier(ctx, p.id)
    if not d then return fail(access) end
    if access ~= 'full' then return fail('Accès refusé.') end
    local list = { { key = 'dossier', label = 'Fiche de procédure complète', sub = d.number } }
    local gav = gavOf(d)
    if gav then list[#list + 1] = { key = 'gav', label = 'Notification de garde à vue', sub = personName(gav.person) } end
    if d.decision then list[#list + 1] = { key = 'jugement', label = 'Jugement', sub = d.number } end
    for _, m in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_mandats` WHERE `dossier_id` = ? ORDER BY `id`', { d.id }) or {}) do
        local o = mandatOut(m)
        list[#list + 1] = { key = 'mandat:' .. o.id, label = labelOf(J.mandatKinds, o.kind), sub = personName(o.person) }
    end
    for _, a in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_audiences` WHERE `dossier_id` = ? ORDER BY `starts_at`', { d.id }) or {}) do
        list[#list + 1] = { key = 'audience:' .. a.id, label = 'Convocation — ' .. labelOf(J.hearings, a.kind), sub = stamp(a.starts_at) }
    end
    return { list = list }
end)

register('j_print', function(ctx, p, src)
    local kind, ref = tostring(p.doc or ''):match('^(%a+):?(%d*)$')
    if not kind then return fail('Document inconnu.') end

    local doc
    if kind == 'casier' then
        local person = type(p.person) == 'table' and p.person or {}
        local res = searchCasier(ctx, { nom = person.nom, prenom = person.prenom, naissance = person.naissance })
        if res.error then return res end
        local nk, pk = norm(person.nom), norm(person.prenom)
        for _, pr in ipairs(res.list) do
            if norm(pr.person.nom) == nk and norm(pr.person.prenom) == pk then doc = casierDoc(pr, ctx) break end
        end
    else
        local d, access, w = loadDossier(ctx, p.id)
        if not d then return fail(access) end
        if access ~= 'full' then return fail('Accès refusé.') end
        local build = DOCS[kind]
        doc = build and build(d, tonumber(ref), ctx, access, w)
    end
    if not doc then return fail('Document indisponible.') end

    local id, err = PV.documents.issue(src, ctx, doc)
    if not id then return fail(err) end
    return { ok = true }
end)

register('j_casierAdd', function(ctx, p)
    local _, _, canAdd = casierRights(ctx)
    if not canAdd then return fail('Vous ne pouvez pas ajouter d\'inscription au casier.') end

    local person = PV.cleanPerson(p.person)
    local nk, pk = norm(person.nom), norm(person.prenom)
    if #nk < 2 or #pk < 1 then return fail('Identité de la personne incomplète.') end
    local kind = KINDS[tostring(p.kind or '')]
    if not kind then return fail('Type d\'inscription invalide.') end
    local infraction = oneLine(p.infraction, 300)
    if infraction == '' then return fail('Indiquez l\'infraction ou le motif.') end

    local at = tonumber(p.at) or now()
    at = math.max(0, math.min(math.floor(at), now() + 86400))
    local juridiction = oneLine(p.juridiction, 120)
    if juridiction == '' then juridiction = (ctx.orgCfg and ctx.orgCfg.label) or J.tribunal or '' end
    local peine = oneLine(p.peine, 200)
    local peines = {}
    if peine ~= '' then peines[1] = { kind = 'texte', text = peine } end

    MySQL.insert.await('INSERT INTO `shado_pv_casier` (`dossier_id`, `dossier_no`, `person`, `nom_k`, `prenom_k`, `naissance`, `juridiction`, `infraction`, `verdict`, `peines`, `magistrat`, `decided_at`) VALUES (0, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { 'INSCRIPTION', json.encode(person), nk, pk, person.naissance, juridiction, infraction, kind, json.encode(peines), ctx.name, at })
    PV.logWebhook('Inscription au casier', ('**%s %s** — %s (%s)\nPar **%s**'):format(person.nom, person.prenom, infraction, p.kind, ctx.name))
    return { ok = true }
end)

register('j_casierDelete', function(ctx, p)
    local _, _, _, canDelete = casierRights(ctx)
    if not canDelete then return fail('Seul un responsable peut supprimer une inscription.') end
    local id = tonumber(p.id)
    if not id then return fail('Inscription introuvable.') end
    local row = MySQL.single.await('SELECT `id`, `nom_k`, `prenom_k`, `infraction` FROM `shado_pv_casier` WHERE `id` = ? AND `dossier_id` = 0', { id })
    if not row then return fail('Seules les inscriptions manuelles peuvent être supprimées.') end
    MySQL.update.await('DELETE FROM `shado_pv_casier` WHERE `id` = ?', { id })
    PV.logWebhook('Inscription supprimée du casier', ('%s %s — %s\nPar **%s**'):format(row.nom_k, row.prenom_k, row.infraction, ctx.name))
    return { ok = true }
end)

local reminded = {}
CreateThread(function()
    Wait(20000)
    local firstPass = true
    while true do
        local ok, err = pcall(function()
            local t = now()
            local rows = MySQL.query.await("SELECT a.`id`, a.`dossier_id`, a.`kind`, a.`starts_at`, a.`room`, d.`number`, d.`created_id`, d.`parquet_id`, d.`juge_id` FROM `shado_pv_audiences` a JOIN `shado_pv_dossiers` d ON d.`id` = a.`dossier_id` WHERE a.`status` = 'prevue' AND a.`starts_at` > ? AND a.`starts_at` <= ?", { t, t + 86400 }) or {}
            for _, a in ipairs(rows) do
                local flags = reminded[a.id] or {}
                reminded[a.id] = flags
                local left = a.starts_at - t
                local tag, title
                if left <= 3600 then
                    flags['24h'] = true
                    tag, title = '1h', 'Audience dans moins d\'une heure'
                else
                    tag, title = '24h', 'Audience dans les 24 h'
                end
                if not flags[tag] then
                    flags[tag] = true
                    if not firstPass then
                        local when = os.date('%d/%m/%Y à %H:%M', a.starts_at)
                        local msg = ('%s — %s (%s)%s'):format(labelOf(J.hearings, a.kind), when, a.number, a.room ~= '' and (' · ' .. a.room) or '')
                        notifyParties({ id = a.dossier_id, created_id = a.created_id, parquet_id = a.parquet_id, juge_id = a.juge_id },
                            msg, { cat = 'audience', kind = 'audience', title = title, at = a.starts_at, dossierId = a.dossier_id })
                    end
                end
            end
        end)
        if not ok then print(('^1[shado_pv] Rappels d\'audience : %s^7'):format(tostring(err))) end
        firstPass = false
        Wait(60000)
    end
end)

CreateThread(function()
    Wait(15000)
    while true do
        local ok, err = pcall(function()
            local rows = MySQL.query.await('SELECT * FROM `shado_pv_dossiers` WHERE `gav_active` = 1') or {}
            local t = now()
            for _, d in ipairs(rows) do
                local gav = gavOf(d)
                if gav and gav.status == 'active' then
                    local left = (gav.endsAt or 0) - t
                    local who = personName(gav.person)
                    if left <= 0 and not gav.expired then
                        gav.expired = true
                        MySQL.update.await('UPDATE `shado_pv_dossiers` SET `gav` = ? WHERE `id` = ?', { json.encode(gav), d.id })
                        notifyIdentifier(gav.byId, ("La garde à vue de %s est arrivée à échéance — %s. Levez-la ou obtenez une prolongation."):format(who, d.number))
                        notifyRole('parquet', ('Garde à vue échue : %s (%s)'):format(who, d.number))
                        PV.discord('gav_expired', 'Garde à vue échue', ('**%s** — la garde à vue est arrivée à échéance.'):format(who),
                            { { 'Dossier', d.number }, { 'Responsable', gav.by or '' } }, 'expired:' .. d.id .. ':' .. tostring(gav.endsAt))
                        refresh(d.id)
                    elseif gav.startedAt and not gav.longSent and left > 0 and t - gav.startedAt >= ((Config.Discord or {}).gavLongAfter or 21600) then
                        gav.longSent = true
                        MySQL.update.await('UPDATE `shado_pv_dossiers` SET `gav` = ? WHERE `id` = ?', { json.encode(gav), d.id })
                        PV.discord('gav_long', 'Garde à vue longue', ('**%s** est en garde à vue depuis %d h %02d.'):format(who, math.floor((t - gav.startedAt) / 3600), math.floor((t - gav.startedAt) % 3600 / 60)),
                            { { 'Dossier', d.number }, { 'Fin prévue', os.date('%d/%m %H:%M', gav.endsAt or t) } }, 'long:' .. d.id)
                    elseif left > 0 and left <= (J.gav.warnBefore or 3600) and not gav.warned then
                        gav.warned = true
                        MySQL.update.await('UPDATE `shado_pv_dossiers` SET `gav` = ? WHERE `id` = ?', { json.encode(gav), d.id })
                        notifyIdentifier(gav.byId, ('Il reste moins de %d min de garde à vue pour %s — %s.'):format(math.ceil(left / 60), who, d.number))
                    end
                end
            end
        end)
        if not ok then print(('^1[shado_pv] surveillance GAV : %s^7'):format(tostring(err))) end
        Wait(60000)
    end
end)

for k, v in pairs({
    register = register, fail = fail, isOpj = isOpj, isJustice = isJustice, notifyRole = notifyRole,
    gameUsers = gameUsers, licensesOf = licensesOf, notifyConf = notifyConf,
    casierRights = casierRights, loadDossier = loadDossier, canWriteDossier = canWriteDossier, addEvent = addEvent, isMagistrat = isMagistrat,
}) do PV.JX[k] = v end
