local T = Config.Tablette
if not T then return end

PV = PV or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine, decode = PV.now, PV.oneLine, PV.decode
local A = PV.access

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local ok, err = pcall(function()
        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_plaintes` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `number` VARCHAR(30) NOT NULL,
            `kind` VARCHAR(20) NOT NULL DEFAULT 'plainte',
            `status` VARCHAR(20) NOT NULL DEFAULT 'enregistree',
            `org` VARCHAR(40) NOT NULL DEFAULT '',
            `plaignant` LONGTEXT NULL,
            `nom_k` VARCHAR(80) NOT NULL DEFAULT '',
            `mec` VARCHAR(300) NOT NULL DEFAULT '',
            `infraction` VARCHAR(120) NOT NULL DEFAULT '',
            `lieu` VARCHAR(160) NOT NULL DEFAULT '',
            `faits_at` INT UNSIGNED NULL,
            `faits` TEXT NULL,
            `assignee` VARCHAR(100) NOT NULL DEFAULT '',
            `assignee_id` VARCHAR(100) NOT NULL DEFAULT '',
            `dossier_id` INT UNSIGNED NULL,
            `signatures` LONGTEXT NULL,
            `author` VARCHAR(100) NOT NULL,
            `author_id` VARCHAR(100) NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            `updated_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uniq_number` (`number`),
            KEY `idx_status` (`status`, `id`),
            KEY `idx_nom` (`nom_k`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_rapports` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `number` VARCHAR(30) NOT NULL,
            `status` VARCHAR(12) NOT NULL DEFAULT 'brouillon',
            `org` VARCHAR(40) NOT NULL DEFAULT '',
            `nature` VARCHAR(120) NOT NULL DEFAULT '',
            `lieu` VARCHAR(160) NOT NULL DEFAULT '',
            `started_at` INT UNSIGNED NULL,
            `ended_at` INT UNSIGNED NULL,
            `moyens` VARCHAR(300) NOT NULL DEFAULT '',
            `agents` LONGTEXT NULL,
            `personnes` LONGTEXT NULL,
            `deroulement` TEXT NULL,
            `suites` VARCHAR(120) NOT NULL DEFAULT '',
            `pv_number` VARCHAR(40) NOT NULL DEFAULT '',
            `signature` LONGTEXT NULL,
            `author` VARCHAR(100) NOT NULL,
            `author_id` VARCHAR(100) NOT NULL,
            `author_grade` VARCHAR(100) NOT NULL DEFAULT '',
            `created_at` INT UNSIGNED NOT NULL,
            `updated_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uniq_number` (`number`),
            KEY `idx_status` (`status`, `id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_tevents` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `kind` VARCHAR(12) NOT NULL,
            `ref_id` INT UNSIGNED NOT NULL,
            `text` VARCHAR(500) NOT NULL,
            `author` VARCHAR(100) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_ref` (`kind`, `ref_id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_permis` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(100) NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `license` VARCHAR(40) NOT NULL DEFAULT '',
            `delta` INT NOT NULL DEFAULT 0,
            `until_at` INT UNSIGNED NULL,
            `closed` TINYINT(1) NOT NULL DEFAULT 0,
            `motif` VARCHAR(300) NOT NULL DEFAULT '',
            `pv_number` VARCHAR(40) NOT NULL DEFAULT '',
            `author` VARCHAR(100) NOT NULL,
            `author_org` VARCHAR(40) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_ident` (`identifier`, `id`),
            KEY `idx_until` (`closed`, `until_at`)) %s]]):format(opts))
    end)
    if not ok then print(('^1[shado_pv] Tablette : tables impossibles à créer (%s)^7'):format(tostring(err))) end
end)

local function th(ctx, key, default)
    if ctx.boss then return 0 end
    return A.threshold(ctx.scope, ctx.identifier, key, default)
end

local function isMember(ctx) return ctx.org ~= nil end
local function isJustice(ctx) return JX.isJustice(ctx) end
local function featureOn(ctx, key) return ctx.scope == nil or A.feature(ctx.scope, key) end

local function rights(ctx)
    local r = {}
    local member = isMember(ctx)
    local justice = isJustice(ctx)
    local P = T.permis
    r.plaintes = (T.plaintes.enabled ~= false) and (member or justice) and featureOn(ctx, 'plaintes')
    r.plainteWrite = r.plaintes and member and (ctx.boss or ctx.grade >= th(ctx, 'tab.plainte', 0))
    r.rapports = (T.rapports.enabled ~= false) and member and featureOn(ctx, 'rapports')
    r.rapportWrite = r.rapports and (ctx.boss or ctx.grade >= th(ctx, 'tab.rapport', 0))
    r.permis = (P.enabled ~= false) and (member or justice) and featureOn(ctx, 'permis')
    if r.permis then
        local g = member and ctx.grade or 0
        r.points = member and (ctx.boss or g >= th(ctx, 'permis.points', P.gradePoints or 0)) or justice
        r.retention = member and (ctx.boss or g >= th(ctx, 'permis.retention', P.gradeRetention or 0)) or justice
        r.suspend = member and (ctx.boss or g >= th(ctx, 'permis.suspend', P.gradeSuspend or 2)) or (ctx.jrole == 'siege' or ctx.jrole == 'parquet')
        r.restore = member and (ctx.boss or g >= th(ctx, 'permis.restore', P.gradeRestore or 4)) or (ctx.jrole == 'siege' or ctx.jrole == 'parquet')
    end
    local S = T.siv or {}
    r.siv = (S.enabled ~= false) and (member or justice) and featureOn(ctx, 'siv')
    if r.siv then
        local g = member and ctx.grade or 0
        local mag = ctx.jrole == 'siege' or ctx.jrole == 'parquet'
        r.sivFlag = member and (ctx.boss or g >= th(ctx, 'siv.flag', S.gradeFlag or 0)) or false
        r.sivLift = member and (ctx.boss or g >= th(ctx, 'siv.lift', S.gradeLift or 1)) or mag
        r.sivImpound = member and (ctx.boss or g >= th(ctx, 'siv.impound', S.gradeImpound or 0)) or false
        r.sivRelease = member and (ctx.boss or g >= th(ctx, 'siv.release', S.gradeRelease or 2)) or mag
        r.sivInsurance = member and (ctx.boss or g >= th(ctx, 'siv.insurance', S.gradeInsurance or 0)) or false
        r.sivFine = member and (ctx.boss or g >= th(ctx, 'siv.fine', S.gradeFine or 0)) or false
    end
    local CI = T.cic or {}
    r.cic = (CI.enabled ~= false) and member and featureOn(ctx, 'cic')
    r.cicCommand = false
    local member_ = isMember(ctx)
    r.journal = r.cic and (T.cic.journal == nil or T.cic.journal.enabled ~= false)
    r.stats = r.cic and PV.canSeeStats ~= nil and PV.canSeeStats(ctx) or false
    r.fiche = ((T.fiche == nil or T.fiche.enabled ~= false)) and (member_ or isJustice(ctx))
    r.fpr = PV.fprCanRead ~= nil and PV.fprCanRead(ctx) or false
    r.training = PV.trainingCanUse ~= nil and PV.trainingCanUse(ctx) or false
    r.consult = (member_ or isJustice(ctx)) and PV.canSeeConsults and PV.canSeeConsults(ctx) or false
    r.cabinet = (T.cabinet == nil or T.cabinet.enabled ~= false) and ctx.jrole == 'avocat'
    return r
end

PV.tabletteRights = rights

function PV.tabletteRows(ctx, grade, toggle)
    if not ctx.org then return end
    local P = T.permis
    toggle('Fonctionnalités du service', 'feature.plaintes', 'Bureau des plaintes', true)
    toggle('Fonctionnalités du service', 'feature.rapports', 'Rapports d\'intervention', true)
    toggle('Fonctionnalités du service', 'feature.permis', 'Permis de conduire (points, rétention, suspension)', true)
    grade('Bureau des plaintes', 'tab.plainte', 'Enregistrer et traiter les plaintes', 0, true)
    grade('Rapports d\'intervention', 'tab.rapport', 'Rédiger des rapports d\'intervention', 0, true)
    grade('Permis de conduire', 'permis.points', 'Retirer des points', P.gradePoints or 0, true)
    grade('Permis de conduire', 'permis.retention', 'Retenir le permis (rétention immédiate)', P.gradeRetention or 0, true)
    grade('Permis de conduire', 'permis.suspend', 'Suspendre le permis (durée)', P.gradeSuspend or 2, true)
    local CI = T.cic or {}
    toggle('Fonctionnalités du service', 'feature.cic', 'Centre opérationnel (unités, appels, carte)', true)
    local OPC = PV.cicOpCfg and PV.cicOpCfg(ctx.org) or {}
    grade('Centre opérationnel', 'cic.seatMin', ('Occuper le poste de régulation (%s)'):format(OPC.short or 'TN'), OPC.minGrade or 0, true)
    grade('Centre opérationnel', 'cic.seatOverride', ('Accorder / reprendre le poste %s (haut gradé)'):format(OPC.short or 'TN'), OPC.overrideGrade or 4, true)
    grade('Centre opérationnel', 'cic.command', 'Commander sans tenir le poste (repli si poste libre)', CI.gradeCommand or 2, true)
    local S = T.siv or {}
    toggle('Fonctionnalités du service', 'feature.siv', 'Système d\'immatriculation des véhicules (SIV)', true)
    grade('Système d\'immatriculation (SIV)', 'siv.flag', 'Inscrire un véhicule au fichier des véhicules recherchés', S.gradeFlag or 0, true)
    grade('Système d\'immatriculation (SIV)', 'siv.lift', 'Radier une inscription (retrouvé, erreur)', S.gradeLift or 1, true)
    grade('Système d\'immatriculation (SIV)', 'siv.impound', 'Mettre un véhicule en fourrière', S.gradeImpound or 0, true)
    grade('Système d\'immatriculation (SIV)', 'siv.release', 'Lever une mise en fourrière', S.gradeRelease or 2, true)
    grade('Système d\'immatriculation (SIV)', 'siv.insurance', 'Renseigner une assurance', S.gradeInsurance or 0, true)
    grade('Système d\'immatriculation (SIV)', 'siv.fine', 'Verbaliser (amende)', S.gradeFine or 0, true)
    grade('Permis de conduire', 'permis.restore', 'Restituer le permis / rendre des points', P.gradeRestore or 4, true)
end

function PV.matriculeFor(identifier, prefix)
    local h = 7
    for i = 1, #identifier do h = (h * 31 + identifier:byte(i)) % 900000 end
    return ('%s-%06d'):format(prefix, h + 100000)
end

local function matricule(ctx)
    return PV.matriculeFor(ctx.identifier, ctx.orgCfg and ctx.orgCfg.short or (ctx.jrole == 'avocat' and 'T' or 'MJ'))
end

local SERVICES = {
    police = { title = 'Police nationale', sub = 'Carte professionnelle', tone = 'pn' },
    gendarmerie = { title = 'Gendarmerie nationale', sub = 'Carte professionnelle', tone = 'gn' },
    municipale = { title = 'Police municipale', sub = 'Carte professionnelle', tone = 'pm' },
}

function PV.buildCard(o)
    local svc = SERVICES[o.org or ''] or {}
    local cc = ((T.cards or {})[o.org or ''] or (o.jrole and (T.cards or {})[o.jrole]) or {})
    local base = {
        service = o.orgCfg and o.orgCfg.label or (o.jrole == 'avocat' and 'Barreau de Paris' or o.jobLabel),
        title = svc.title or (o.jrole == 'avocat' and 'Barreau de Paris' or 'Ministère de la Justice'),
        sub = svc.sub or 'Carte professionnelle',
        tone = svc.tone or (o.jrole == 'avocat' and 'barreau' or 'mj'),
        idLabel = o.jrole == 'avocat' and 'N° de toque' or nil,
        matricule = o.matricule, grade = o.gradeLabel, name = o.name, cardNo = o.cardNo, canAdmin = o.canAdmin == true,
    }
    for _, k in ipairs({ 'service', 'title', 'sub', 'tone', 'idLabel' }) do
        if cc[k] ~= nil and cc[k] ~= '' then base[k] = cc[k] end
    end
    return base
end

local baseInit = PV.justiceInit
function PV.justiceInit(ctx)
    local j = baseInit and baseInit(ctx) or {
        role = nil, label = ctx.jlabel or ctx.qualite, chief = false, modules = {}, boss = ctx.boss or false,
        jobLabel = ctx.jobLabel, conf = {},
    }
    local r = rights(ctx)
    if r.plaintes then j.modules[#j.modules + 1] = 'plaintes' end
    if r.rapports then j.modules[#j.modules + 1] = 'rapports' end
    if r.permis then j.modules[#j.modules + 1] = 'permis' end
    if r.siv then j.modules[#j.modules + 1] = 'siv' end
    if r.cic then j.modules[#j.modules + 1] = 'cic' end
    if r.journal then j.modules[#j.modules + 1] = 'journal' end
    if r.stats then j.modules[#j.modules + 1] = 'stats' end
    if r.fiche then j.modules[#j.modules + 1] = 'fiche' end
    if r.fpr then j.modules[#j.modules + 1] = 'fpr' end
    if ctx.jrole == 'parquet' or ctx.jrole == 'siege' or ctx.jrole == 'greffier' then j.modules[#j.modules + 1] = 'amendes' end
    if r.training then j.modules[#j.modules + 1] = 'training' end
    if PV.regModules then for _, k in ipairs(PV.regModules(ctx)) do j.modules[#j.modules + 1] = k end end
    if r.consult then j.modules[#j.modules + 1] = 'consult' end
    if r.cabinet then j.modules[#j.modules + 1] = 'cabinet' end
    j.tab = { sivFlag = r.sivFlag, sivLift = r.sivLift, sivImpound = r.sivImpound, sivRelease = r.sivRelease, sivInsurance = r.sivInsurance, sivFine = r.sivFine,
        plainteWrite = r.plainteWrite, rapportWrite = r.rapportWrite, points = r.points, retention = r.retention, suspend = r.suspend, restore = r.restore }
    j.conf = j.conf or {}
    j.conf.tablette = {
        plainteKinds = T.plaintes.kinds, plainteSla = T.plaintes.sla, infractions = T.plaintes.infractions,
        natures = T.rapports.natures, suites = T.rapports.suites,
        licenses = T.permis.licenses, motifs = T.permis.motifs, startPoints = T.permis.startPoints,
        sivKinds = (T.siv or {}).flagKinds, sivImpoundMotifs = (T.siv or {}).impoundMotifs, sivFineMotifs = (T.siv or {}).fineMotifs,
        sivInsurers = (T.siv or {}).insurers, cabinetModes = (T.cabinet or {}).feeModes,
        maxPoints = T.permis.maxPointsAtOnce, retentionHours = T.permis.retentionHours, maxMonths = T.permis.maxSuspensionMonths,
    }
    j.conf.tablette.ui = T.ui
    j.conf.tablette.categories = T.categories
    if JX.notifyConf then j.conf.tablette.notify = JX.notifyConf(ctx) end
    local acc = PV.accountFor and PV.accountFor(ctx) or nil
    j.card = PV.buildCard({ org = ctx.org, orgCfg = ctx.orgCfg, jrole = ctx.jrole, jobLabel = ctx.jobLabel, name = ctx.name,
        gradeLabel = ctx.jlabel or ctx.gradeLabel, matricule = matricule(ctx), cardNo = acc and acc.card_no or nil, canAdmin = ctx.canConfig })
    if acc then
        j.account = { login = acc.login, hasPassword = acc.pass_hash ~= nil, temp = acc.temp == 1, passwordRequired = (T.rh or {}).passwordRequired == true, lastLogin = acc.last_login }
    end
    if PV.profileGet then j.profile = PV.profileGet(ctx.identifier) end
    if PV.rhAllowed and PV.rhAllowed(ctx) then j.modules[#j.modules + 1] = 'rh' end
    if (PV.trainingCanManage and PV.trainingCanManage(ctx)) or (PV.canHire and PV.canHire(ctx)) then j.modules[#j.modules + 1] = 'habil' end
    if ctx.org and not ctx.readOnly and (Config.Megaphone or {}).enabled ~= false then j.modules[#j.modules + 1] = 'mega' end
    if ctx.org then
        j.modules[#j.modules + 1] = 'annuaire'
        j.status = PV.statusGet(ctx.identifier)
        j.statuses = PV.STATUSES
    end
    return j
end

local function annuaireOrgs(ctx)
    local keys, seen = {}, {}
    if ctx.org then keys[#keys + 1] = ctx.org; seen[ctx.org] = true end
    for _, k in ipairs((ctx.orgCfg and ctx.orgCfg.shareWith) or {}) do
        if Config.Orgs[k] and not seen[k] then keys[#keys + 1] = k; seen[k] = true end
    end
    return keys
end

local ANNUAIRE_EXTRA = {
    { key = 'pompiers', label = 'Sapeurs-pompiers', tab = 'Pompiers', jobs = { 'pompiers', 'pompier', 'bspp' } },
    { key = 'ambulance', label = 'SAMU / Ambulance', tab = 'SAMU', jobs = { 'ambulance', 'samu' } },
    { key = 'justice', label = 'Justice', jobs = { 'justice' } },
    { key = 'avocat', label = 'Avocats', jobs = { 'avocat' } },
}
local ANNUAIRE_TABS = { police = 'Police', gendarmerie = 'Gendarmerie', municipale = 'Municipale' }

register('t_annuaire', function(ctx, p)
    if not ctx.org then return fail('Annuaire indisponible pour ce service.') end
    local order, seen = annuaireOrgs(ctx), {}
    for _, k in ipairs(order) do seen[k] = true end
    for _, k in ipairs({ 'police', 'gendarmerie', 'municipale' }) do
        if Config.Orgs[k] and not seen[k] then order[#order + 1] = k; seen[k] = true end
    end
    for k in pairs(Config.Orgs) do
        if not seen[k] then order[#order + 1] = k; seen[k] = true end
    end

    local jobs, secours, labels, services = {}, {}, {}, {}
    for _, k in ipairs(order) do
        local o = Config.Orgs[k]
        labels[k] = o.label
        services[#services + 1] = { key = k, label = o.label, tab = ANNUAIRE_TABS[k] }
        for _, j in ipairs(o.jobs or {}) do jobs[j] = k end
    end
    for _, e in ipairs(ANNUAIRE_EXTRA) do
        if not labels[e.key] then
            labels[e.key] = e.label
            services[#services + 1] = { key = e.key, label = e.label, tab = e.tab }
            for _, j in ipairs(e.jobs) do secours[j] = e.key end
        end
    end
    local filter = tostring((p and p.service) or '')
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        if x then
            local job = x.getJob and x.getJob() or x.job
            local orgKey = job and (jobs[job.name] or secours[tostring(job.name):lower()])
            if orgKey and (filter == '' or filter == 'all' or filter == orgKey) then
                local prof = PV.profileGet and PV.profileGet(x.identifier) or {}
                list[#list + 1] = {
                    identifier = x.identifier, name = PV.rpName(x), org = orgKey, orgLabel = labels[orgKey],
                    grade = tonumber(job.grade) or 0, gradeLabel = job.grade_label or job.grade_name or '',
                    phone = prof.phone ~= '' and prof.phone or nil, self = x.identifier == ctx.identifier,
                    status = PV.statusGet(x.identifier),
                }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.org ~= b.org then return a.org < b.org end
        if a.grade ~= b.grade then return a.grade > b.grade end
        return a.name < b.name
    end)
    return { list = list, services = services, status = PV.statusGet(ctx.identifier), statuses = PV.STATUSES }
end)

register('t_statusSet', function(ctx, p)
    if not PV.statusSet(ctx.identifier, p and p.status) then return fail('Statut invalide.') end
    if PV.cicDispoChanged then PV.cicDispoChanged(ctx.identifier, p.status) end
    return { ok = true, status = PV.statusGet(ctx.identifier) }
end)

local function event(kind, id, text, author)
    MySQL.insert.await('INSERT INTO `shado_pv_tevents` (`kind`, `ref_id`, `text`, `author`, `at`) VALUES (?, ?, ?, ?, ?)',
        { kind, id, oneLine(text, 500), author or '', now() })
end

local function eventsOf(kind, id)
    local list = {}
    for _, e in ipairs(MySQL.query.await('SELECT `text`, `author`, `at` FROM `shado_pv_tevents` WHERE `kind` = ? AND `ref_id` = ? ORDER BY `id` DESC LIMIT 60', { kind, id }) or {}) do
        list[#list + 1] = { text = e.text, author = e.author, at = e.at }
    end
    return list
end

local function nextNumber(tbl, prefix)
    local yy = os.date('%y')
    local like = ('%s-%s-%%'):format(prefix, yy)
    local n = tonumber(MySQL.scalar.await(('SELECT COUNT(*) FROM `%s` WHERE `number` LIKE ?'):format(tbl), { like })) or 0
    return ('%s-%s-%04d'):format(prefix, yy, n + 1)
end

local function fold(s)
    s = tostring(s or ''):lower()
    return (s:gsub('[^%w]', ''))
end

local function likeEsc(s) return (tostring(s):gsub('[\\%%_]', '\\%0')) end

local function oneOf(list, key, value, default)
    for _, x in ipairs(list) do
        local k = type(x) == 'table' and x[key] or x
        if k == value then return k end
    end
    return default
end

local function toTs(v, default)
    v = tonumber(v)
    if not v then return default end
    return math.floor(v)
end

local PL_STATUS = { enregistree = 'Enregistrée', traitement = 'En traitement', transmise = 'Transmise au parquet', classee = 'Classée' }

local function plainteOut(r, full)
    local sigs = decode(r.signatures, {})
    local o = {
        id = r.id, number = r.number, kind = r.kind, status = r.status, org = r.org,
        plaignant = decode(r.plaignant, {}), mec = r.mec, infraction = r.infraction, lieu = r.lieu,
        faitsAt = r.faits_at, assignee = r.assignee, dossierId = r.dossier_id,
        author = r.author, createdAt = r.created_at, updatedAt = r.updated_at,
        signedPlaignant = sigs.plaignant ~= nil, signedOfficer = sigs.officer ~= nil,
    }
    if full then
        o.faits = r.faits
        o.sigs = sigs
        o.events = eventsOf('plainte', r.id)
    end
    return o
end

register('t_plaintes', function(ctx, p)
    local r = rights(ctx)
    if not r.plaintes then return fail('Accès refusé.') end
    local where, params = {}, {}
    if isJustice(ctx) then where[#where + 1] = "`status` = 'transmise'" end
    local st = tostring(p.status or '')
    if PL_STATUS[st] then where[#where + 1] = '`status` = ?'; params[#params + 1] = st end
    if p.mine then where[#where + 1] = '`author_id` = ?'; params[#params + 1] = ctx.identifier end
    local q = fold(p.q)
    if #q >= 2 then
        where[#where + 1] = '(`nom_k` LIKE ? OR `number` LIKE ? OR `infraction` LIKE ?)'
        local like = '%' .. likeEsc(q) .. '%'
        params[#params + 1] = like; params[#params + 1] = '%' .. likeEsc(tostring(p.q)) .. '%'; params[#params + 1] = '%' .. likeEsc(tostring(p.q)) .. '%'
    end
    local sql = 'SELECT * FROM `shado_pv_plaintes`' .. (#where > 0 and (' WHERE ' .. table.concat(where, ' AND ')) or '') .. ' ORDER BY `id` DESC LIMIT 120'
    local list = {}
    for _, row in ipairs(MySQL.query.await(sql, params) or {}) do list[#list + 1] = plainteOut(row, false) end
    return { list = list }
end)

register('t_plainte', function(ctx, p)
    local r = rights(ctx)
    if not r.plaintes then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_plaintes` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Plainte introuvable.') end
    if isJustice(ctx) and row.status ~= 'transmise' then return fail('Accès refusé.') end
    return { plainte = plainteOut(row, true), canWrite = r.plainteWrite }
end)

register('t_plainteCreate', function(ctx, p)
    local r = rights(ctx)
    if not r.plainteWrite then return fail('Accès refusé.') end
    local pl = PV.cleanPerson(p.plaignant)
    if pl.nom == '' or pl.prenom == '' then return fail('Identité du plaignant incomplète (nom et prénom).') end
    local faits = oneLine(p.faits, 6000)
    if #faits < 10 then return fail('Décrivez les faits (10 caractères minimum).') end
    local kind = oneOf(T.plaintes.kinds, 'key', p.kind, 'plainte')
    local ts = now()
    local number = nextNumber('shado_pv_plaintes', T.plaintes.prefix or 'PL')
    local id = MySQL.insert.await([[INSERT INTO `shado_pv_plaintes`
        (`number`, `kind`, `status`, `org`, `plaignant`, `nom_k`, `mec`, `infraction`, `lieu`, `faits_at`, `faits`, `assignee`, `assignee_id`, `signatures`, `author`, `author_id`, `created_at`, `updated_at`)
        VALUES (?, ?, 'enregistree', ?, ?, ?, ?, ?, ?, ?, ?, '', '', '{}', ?, ?, ?, ?)]],
        { number, kind, ctx.org or '', json.encode(pl), fold(pl.nom .. pl.prenom), oneLine(p.mec, 300), oneLine(p.infraction, 120),
          oneLine(p.lieu, 160), toTs(p.faitsAt, ts), faits, ctx.name, ctx.identifier, ts, ts })
    event('plainte', id, ('Enregistrée par %s (%s).'):format(ctx.name, ctx.orgCfg and ctx.orgCfg.short or ctx.job), ctx.name)
    return { id = id, number = number }
end)

register('t_plainteSign', function(ctx, p)
    local r = rights(ctx)
    if not r.plainteWrite then return fail('Accès refusé.') end
    if not PV.validSignature(p.signature) then return fail('Signature invalide.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_plaintes` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Plainte introuvable.') end
    local who = p.who == 'officer' and 'officer' or 'plaignant'
    local sigs = decode(row.signatures, {})
    local pl = decode(row.plaignant, {})
    sigs[who] = {
        data = p.signature, at = now(),
        name = who == 'officer' and ctx.name or ('%s %s'):format(pl.prenom or '', (pl.nom or ''):upper()),
    }
    MySQL.update.await('UPDATE `shado_pv_plaintes` SET `signatures` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(sigs), now(), row.id })
    event('plainte', row.id, who == 'officer' and 'Signature de l\'officier recueillie.' or 'Signature du plaignant recueillie.', ctx.name)
    return { ok = true }
end)

register('t_plainteStatus', function(ctx, p)
    local r = rights(ctx)
    if not r.plainteWrite then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_plaintes` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Plainte introuvable.') end
    local st = tostring(p.status or '')
    if not PL_STATUS[st] or st == 'enregistree' then return fail('Statut invalide.') end
    local sigs = decode(row.signatures, {})
    if not sigs.plaignant then return fail('Le plaignant doit signer sa déclaration avant tout traitement.') end
    if not sigs.officer and (st == 'transmise' or st == 'classee') then return fail('Signez la plainte en tant qu\'officier avant de la transmettre ou de la classer.') end
    local text = oneLine(p.text, 300)
    if st == 'classee' and text == '' then return fail('Indiquez le motif du classement.') end
    local assignee, assigneeId = row.assignee, row.assignee_id
    if st == 'traitement' and assignee == '' then assignee, assigneeId = ctx.name, ctx.identifier end
    MySQL.update.await('UPDATE `shado_pv_plaintes` SET `status` = ?, `assignee` = ?, `assignee_id` = ?, `updated_at` = ? WHERE `id` = ?',
        { st, assignee, assigneeId, now(), row.id })
    event('plainte', row.id, ('%s%s'):format(PL_STATUS[st], text ~= '' and (' — ' .. text) or ''), ctx.name)
    if st == 'transmise' then
        JX.notifyRole('parquet', ('Plainte %s transmise au parquet (%s).'):format(row.number, row.infraction ~= '' and row.infraction or 'faits non qualifiés'), nil, nil)
    end
    return { ok = true }
end)

register('t_plainteLink', function(ctx, p)
    local r = rights(ctx)
    if not r.plainteWrite then return fail('Accès refusé.') end
    local did = tonumber(p.dossierId)
    local d = did and MySQL.single.await('SELECT `id`, `number` FROM `shado_pv_dossiers` WHERE `id` = ?', { did })
    if not d then return fail('Dossier introuvable.') end
    MySQL.update.await('UPDATE `shado_pv_plaintes` SET `dossier_id` = ?, `updated_at` = ? WHERE `id` = ?', { d.id, now(), tonumber(p.id) })
    event('plainte', tonumber(p.id), ('Rattachée au dossier %s.'):format(d.number), ctx.name)
    return { ok = true }
end)

local function rapportOut(r, full)
    local o = {
        id = r.id, number = r.number, status = r.status, org = r.org, nature = r.nature, lieu = r.lieu,
        startedAt = r.started_at, endedAt = r.ended_at, moyens = r.moyens, suites = r.suites, pvNumber = r.pv_number,
        author = r.author, authorGrade = r.author_grade, createdAt = r.created_at, updatedAt = r.updated_at, authorId = nil,
    }
    if full then
        o.agents = decode(r.agents, {})
        o.personnes = decode(r.personnes, {})
        o.deroulement = r.deroulement
        o.signature = r.signature ~= nil and r.signature ~= '' and decode(r.signature, nil) or nil
    end
    return o
end

local PERS_ROLES = { victime = true, mis_en_cause = true, temoin = true, requerant = true, autre = true }

local function cleanList(list, max, fn)
    local out = {}
    if type(list) ~= 'table' then return out end
    for i = 1, math.min(#list, max) do
        local v = fn(list[i])
        if v then out[#out + 1] = v end
    end
    return out
end

register('t_rapports', function(ctx, p)
    local r = rights(ctx)
    if not r.rapports then return fail('Accès refusé.') end
    local where, params = {}, {}
    if p.mine then where[#where + 1] = '`author_id` = ?'; params[#params + 1] = ctx.identifier end
    if p.status == 'brouillon' or p.status == 'clos' then where[#where + 1] = '`status` = ?'; params[#params + 1] = p.status end
    where[#where + 1] = "(`status` = 'clos' OR `author_id` = ?)"; params[#params + 1] = ctx.identifier
    local q = oneLine(p.q, 60)
    if #q >= 2 then
        where[#where + 1] = '(`number` LIKE ? OR `nature` LIKE ? OR `lieu` LIKE ? OR `author` LIKE ?)'
        local like = '%' .. likeEsc(q) .. '%'
        for _ = 1, 4 do params[#params + 1] = like end
    end
    local list = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_rapports` WHERE ' .. table.concat(where, ' AND ') .. ' ORDER BY `id` DESC LIMIT 120', params) or {}) do
        list[#list + 1] = rapportOut(row, false)
    end
    return { list = list }
end)

register('t_rapport', function(ctx, p)
    local r = rights(ctx)
    if not r.rapports then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_rapports` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Rapport introuvable.') end
    if row.status ~= 'clos' and row.author_id ~= ctx.identifier then return fail('Ce brouillon appartient à un autre agent.') end
    local o = rapportOut(row, true)
    o.events = eventsOf('rapport', row.id)
    return { rapport = o, canEdit = r.rapportWrite and row.status ~= 'clos' and row.author_id == ctx.identifier,
             canDelete = row.status ~= 'clos' and (row.author_id == ctx.identifier or ctx.boss) }
end)

register('t_rapportSave', function(ctx, p)
    local r = rights(ctx)
    if not r.rapportWrite then return fail('Accès refusé.') end
    local nature = oneLine(p.nature, 120)
    if nature == '' then return fail('Indiquez la nature de l\'intervention.') end
    local lieu = oneLine(p.lieu, 160)
    if lieu == '' then return fail('Indiquez le lieu de l\'intervention.') end
    local started, ended = toTs(p.startedAt, nil), toTs(p.endedAt, nil)
    if not started then return fail('Heure de début invalide.') end
    if ended and ended < started then return fail('L\'heure de fin précède le début.') end
    local agents = cleanList(p.agents, 12, function(a)
        a = type(a) == 'table' and a or {}
        local n = oneLine(a.name, 80)
        if n == '' then return nil end
        return { name = n, grade = oneLine(a.grade, 60), unit = oneLine(a.unit, 60) }
    end)
    if #agents == 0 then agents[1] = { name = ctx.name, grade = ctx.jlabel or ctx.gradeLabel or '', unit = '' } end
    local personnes = cleanList(p.personnes, 20, function(a)
        a = type(a) == 'table' and a or {}
        local n = oneLine(a.name, 80)
        if n == '' then return nil end
        return { role = PERS_ROLES[a.role] and a.role or 'autre', name = n, note = oneLine(a.note, 200) }
    end)
    local deroulement = oneLine(p.deroulement, 8000)
    local ts = now()
    local fields = { nature, lieu, started, ended, oneLine(p.moyens, 300), json.encode(agents), json.encode(personnes), deroulement,
        oneOf(T.rapports.suites, nil, p.suites, ''), oneLine(p.pvNumber, 40) }

    local id = tonumber(p.id)
    if id then
        local row = MySQL.single.await('SELECT `status`, `author_id` FROM `shado_pv_rapports` WHERE `id` = ?', { id })
        if not row then return fail('Rapport introuvable.') end
        if row.status == 'clos' then return fail('Ce rapport est clos : il ne peut plus être modifié.') end
        if row.author_id ~= ctx.identifier then return fail('Seul l\'auteur peut modifier ce brouillon.') end
        MySQL.update.await([[UPDATE `shado_pv_rapports` SET `nature` = ?, `lieu` = ?, `started_at` = ?, `ended_at` = ?, `moyens` = ?, `agents` = ?,
            `personnes` = ?, `deroulement` = ?, `suites` = ?, `pv_number` = ?, `updated_at` = ? WHERE `id` = ?]],
            { fields[1], fields[2], fields[3], fields[4], fields[5], fields[6], fields[7], fields[8], fields[9], fields[10], ts, id })
        return { id = id }
    end
    local number = nextNumber('shado_pv_rapports', T.rapports.prefix or 'RI')
    id = MySQL.insert.await([[INSERT INTO `shado_pv_rapports`
        (`number`, `status`, `org`, `nature`, `lieu`, `started_at`, `ended_at`, `moyens`, `agents`, `personnes`, `deroulement`, `suites`, `pv_number`,
         `author`, `author_id`, `author_grade`, `created_at`, `updated_at`)
        VALUES (?, 'brouillon', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)]],
        { number, ctx.org or '', fields[1], fields[2], fields[3], fields[4], fields[5], fields[6], fields[7], fields[8], fields[9], fields[10],
          ctx.name, ctx.identifier, ctx.jlabel or ctx.gradeLabel or '', ts, ts })
    event('rapport', id, 'Brouillon créé.', ctx.name)
    return { id = id, number = number }
end)

register('t_rapportSign', function(ctx, p)
    local r = rights(ctx)
    if not r.rapportWrite then return fail('Accès refusé.') end
    if not PV.validSignature(p.signature) then return fail('Signature invalide.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_rapports` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Rapport introuvable.') end
    if row.status == 'clos' then return fail('Rapport déjà clos.') end
    if row.author_id ~= ctx.identifier then return fail('Seul l\'auteur peut signer et clore ce rapport.') end
    if (row.deroulement or '') == '' then return fail('Renseignez le déroulement de l\'intervention avant de clore.') end
    if not row.ended_at then return fail('Renseignez l\'heure de fin avant de clore le rapport.') end
    if (row.suites or '') == '' then return fail('Indiquez les suites données avant de clore le rapport.') end
    local ts = now()
    MySQL.update.await('UPDATE `shado_pv_rapports` SET `status` = \'clos\', `signature` = ?, `updated_at` = ? WHERE `id` = ?',
        { json.encode({ data = p.signature, name = ctx.name, grade = row.author_grade, at = ts }), ts, row.id })
    event('rapport', row.id, 'Rapport signé et clos.', ctx.name)
    return { ok = true }
end)

register('t_rapportDelete', function(ctx, p)
    local row = MySQL.single.await('SELECT `status`, `author_id` FROM `shado_pv_rapports` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Rapport introuvable.') end
    if row.status == 'clos' then return fail('Un rapport clos ne peut pas être supprimé.') end
    if row.author_id ~= ctx.identifier and not ctx.boss then return fail('Accès refusé.') end
    MySQL.update.await('DELETE FROM `shado_pv_rapports` WHERE `id` = ?', { tonumber(p.id) })
    MySQL.update.await('DELETE FROM `shado_pv_tevents` WHERE `kind` = \'rapport\' AND `ref_id` = ?', { tonumber(p.id) })
    return { ok = true }
end)

local P = T.permis
local LICENSE_LABEL = {}
for _, l in ipairs(P.licenses) do LICENSE_LABEL[l.key] = l.label end
local CC = Config.Casier or {}

local function pointsOf(identifier)
    local sum = tonumber(MySQL.scalar.await('SELECT COALESCE(SUM(`delta`), 0) FROM `shado_pv_permis` WHERE `identifier` = ? AND `kind` IN (\'points\', \'points_rendus\', \'invalidation\')', { identifier })) or 0
    local last = tonumber(MySQL.scalar.await('SELECT MAX(`id`) FROM `shado_pv_permis` WHERE `identifier` = ? AND `kind` = \'reset\'', { identifier }))
    if last then
        sum = tonumber(MySQL.scalar.await('SELECT COALESCE(SUM(`delta`), 0) FROM `shado_pv_permis` WHERE `identifier` = ? AND `id` > ? AND `kind` IN (\'points\', \'points_rendus\', \'invalidation\')', { identifier, last })) or 0
    end
    return math.max(0, math.min(P.startPoints, P.startPoints + sum))
end

PV.pointsOf = pointsOf

local function hasLicense(identifier, key)
    local L = CC.licenses
    if not L then return nil end
    local n = MySQL.scalar.await(('SELECT COUNT(*) FROM `%s` WHERE `%s` = ? AND `%s` = ?'):format(L.table, L.owner, L.type), { identifier, key })
    return (tonumber(n) or 0) > 0
end

local function removeLicense(identifier, key)
    local L = CC.licenses
    if not L then return false end
    MySQL.update.await(('DELETE FROM `%s` WHERE `%s` = ? AND `%s` = ?'):format(L.table, L.owner, L.type), { identifier, key })
    return true
end

local function giveLicense(identifier, key)
    local L = CC.licenses
    if not L then return false end
    if hasLicense(identifier, key) then return true end
    MySQL.insert.await(('INSERT INTO `%s` (`%s`, `%s`) VALUES (?, ?)'):format(L.table, L.type, L.owner), { key, identifier })
    return true
end

local function tellPlayer(identifier, title, text)
    local x = ESX.GetPlayerFromIdentifier and ESX.GetPlayerFromIdentifier(identifier)
    if x then PV.toast(x.source, text, 'info', title) end
end

local function personView(identifier, u)
    local holds = {}
    for _, l in ipairs(P.licenses) do
        holds[#holds + 1] = { key = l.key, label = l.label, valid = hasLicense(identifier, l.key) == true }
    end
    local hist = {}
    for _, e in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_permis` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 40', { identifier }) or {}) do
        hist[#hist + 1] = {
            id = e.id, kind = e.kind, license = e.license, licenseLabel = LICENSE_LABEL[e.license] or e.license, delta = e.delta,
            untilAt = e.until_at, closed = e.closed == 1, motif = e.motif, pvNumber = e.pv_number, author = e.author, org = e.author_org, at = e.at,
        }
    end
    return {
        ref = identifier,
        person = { nom = u and u.last or '', prenom = u and u.first or '', naissance = u and u.birth or '' },
        points = pointsOf(identifier), licenses = holds, history = hist,
    }
end

PV.permisView = personView

register('t_permisSearch', function(ctx, p)
    local r = rights(ctx)
    if not r.permis then return fail('Accès refusé.') end
    local nom, prenom = oneLine(p.nom, 60), oneLine(p.prenom, 60)
    if #nom < 2 then return fail('Saisissez au moins 2 lettres du nom.') end
    local list = {}
    for _, u in ipairs(JX.gameUsers(nom, prenom)) do
        list[#list + 1] = personView(u.id, u)
    end
    return { list = list }
end)

local function target(ctx, p)
    local ref = oneLine(p.ref, 100)
    if ref == '' then return nil, 'Personne introuvable.' end
    local u = CC.users
    local row = u and MySQL.single.await(('SELECT `%s` AS first, `%s` AS last FROM `%s` WHERE `%s` = ?'):format(u.first, u.last, u.table, u.identifier), { ref })
    if not row then return nil, 'Personne introuvable.' end
    return ref, nil, row
end

local function logPermis(identifier, ctx, kind, license, delta, untilAt, motif, pvNumber)
    return MySQL.insert.await([[INSERT INTO `shado_pv_permis` (`identifier`, `kind`, `license`, `delta`, `until_at`, `motif`, `pv_number`, `author`, `author_org`, `at`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)]],
        { identifier, kind, license or '', delta or 0, untilAt, oneLine(motif, 300), oneLine(pvNumber, 40), ctx.name, ctx.org or ctx.job or '', now() })
end

local function needMotif(p)
    local m = oneLine(p.motif, 300)
    if #m < 3 then return nil, 'Indiquez le motif.' end
    return m
end

register('t_permisPoints', function(ctx, p)
    local r = rights(ctx)
    if not r.points then return fail('Accès refusé.') end
    local ref, err = target(ctx, p)
    if not ref then return fail(err) end
    local motif, merr = needMotif(p)
    if not motif then return fail(merr) end
    local n = math.floor(tonumber(p.points) or 0)
    if n < 1 or n > P.maxPointsAtOnce then return fail(('Retrait de 1 à %d points.'):format(P.maxPointsAtOnce)) end
    local before = pointsOf(ref)
    if before <= 0 then return fail('Cette personne n\'a plus de points.') end
    n = math.min(n, before)
    logPermis(ref, ctx, 'points', '', -n, nil, motif, p.pvNumber)
    local after = pointsOf(ref)
    tellPlayer(ref, 'Permis de conduire', ('%d point(s) retiré(s). Solde : %d/%d.'):format(n, after, P.startPoints))
    if after <= 0 then
        for _, l in ipairs(P.licenses) do
            if hasLicense(ref, l.key) then
                removeLicense(ref, l.key)
                logPermis(ref, ctx, 'invalidation', l.key, 0, nil, 'Solde de points nul : permis invalidé.', p.pvNumber)
            end
        end
        tellPlayer(ref, 'Permis de conduire', 'Solde de points nul : votre permis est invalidé.')
    end
    return { view = personView(ref, nil), invalid = after <= 0 }
end)

register('t_permisRestorePoints', function(ctx, p)
    local r = rights(ctx)
    if not r.restore then return fail('Accès refusé.') end
    local ref, err = target(ctx, p)
    if not ref then return fail(err) end
    local motif, merr = needMotif(p)
    if not motif then return fail(merr) end
    local n = math.floor(tonumber(p.points) or 0)
    if n < 1 or n > P.startPoints then return fail('Nombre de points invalide.') end
    local before = pointsOf(ref)
    if before >= P.startPoints then return fail('Le solde est déjà au maximum.') end
    n = math.min(n, P.startPoints - before)
    logPermis(ref, ctx, 'points_rendus', '', n, nil, motif, p.pvNumber)
    tellPlayer(ref, 'Permis de conduire', ('%d point(s) rendu(s). Solde : %d/%d.'):format(n, pointsOf(ref), P.startPoints))
    return { view = personView(ref, nil) }
end)

register('t_permisWithdraw', function(ctx, p)
    local r = rights(ctx)
    local ref, err = target(ctx, p)
    if not ref then return fail(err) end
    local motif, merr = needMotif(p)
    if not motif then return fail(merr) end
    local lic = oneLine(p.license, 40)
    if not LICENSE_LABEL[lic] then return fail('Type de permis invalide.') end
    if not hasLicense(ref, lic) then return fail('Cette personne ne détient pas (ou plus) ce permis.') end
    local kind = tostring(p.kind or '')
    local untilAt, label
    if kind == 'retention' then
        if not r.retention then return fail('Accès refusé.') end
        untilAt = now() + (P.retentionHours or 72) * 3600
        label = ('Permis retenu pour %d h'):format(P.retentionHours or 72)
    elseif kind == 'suspension' then
        if not r.suspend then return fail('Accès refusé.') end
        local months = math.floor(tonumber(p.months) or 0)
        if months < 1 or months > (P.maxSuspensionMonths or 36) then return fail(('Durée de 1 à %d mois.'):format(P.maxSuspensionMonths or 36)) end
        untilAt = now() + months * 30 * 86400
        label = ('Permis suspendu pour %d mois'):format(months)
    elseif kind == 'annulation' then
        if not r.restore then return fail('Seul un responsable ou un magistrat peut annuler un permis.') end
        label = 'Permis annulé'
    else
        return fail('Mesure invalide.')
    end
    removeLicense(ref, lic)
    logPermis(ref, ctx, kind, lic, 0, untilAt, motif, p.pvNumber)
    tellPlayer(ref, 'Permis de conduire', ('%s (%s).'):format(label, LICENSE_LABEL[lic]))
    return { view = personView(ref, nil) }
end)

register('t_permisRestore', function(ctx, p)
    local r = rights(ctx)
    if not r.restore then return fail('Accès refusé.') end
    local ref, err = target(ctx, p)
    if not ref then return fail(err) end
    local motif, merr = needMotif(p)
    if not motif then return fail(merr) end
    local lic = oneLine(p.license, 40)
    if not LICENSE_LABEL[lic] then return fail('Type de permis invalide.') end
    if hasLicense(ref, lic) then return fail('Ce permis est déjà valide.') end
    giveLicense(ref, lic)
    MySQL.update.await('UPDATE `shado_pv_permis` SET `closed` = 1 WHERE `identifier` = ? AND `license` = ? AND `kind` IN (\'retention\', \'suspension\', \'annulation\') AND `closed` = 0', { ref, lic })
    logPermis(ref, ctx, 'restitution', lic, 0, nil, motif, p.pvNumber)
    tellPlayer(ref, 'Permis de conduire', ('Permis restitué (%s).'):format(LICENSE_LABEL[lic]))
    return { view = personView(ref, nil) }
end)

CreateThread(function()
    Wait(15000)
    while true do
        local ok, e = pcall(function()
            local rows = MySQL.query.await('SELECT * FROM `shado_pv_permis` WHERE `closed` = 0 AND `until_at` IS NOT NULL AND `until_at` <= ? AND `kind` IN (\'retention\', \'suspension\')', { now() }) or {}
            for _, r in ipairs(rows) do
                MySQL.update.await('UPDATE `shado_pv_permis` SET `closed` = 1 WHERE `id` = ?', { r.id })
                if pointsOf(r.identifier) > 0 then
                    giveLicense(r.identifier, r.license)
                    MySQL.insert.await([[INSERT INTO `shado_pv_permis` (`identifier`, `kind`, `license`, `delta`, `motif`, `author`, `author_org`, `at`)
                        VALUES (?, 'restitution', ?, 0, 'Fin de la mesure : restitution automatique.', 'Système', '', ?)]], { r.identifier, r.license, now() })
                    tellPlayer(r.identifier, 'Permis de conduire', ('Fin de la mesure : permis restitué (%s).'):format(LICENSE_LABEL[r.license] or r.license))
                end
            end
        end)
        if not ok then print(('^1[shado_pv] Permis : %s^7'):format(tostring(e))) end
        Wait(60000)
    end
end)

exports('GetLicensePoints', function(identifier) return pointsOf(identifier) end)
