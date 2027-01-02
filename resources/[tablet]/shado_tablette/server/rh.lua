local T = Config.Tablette
if not T or not T.rh or T.rh.enabled == false then return end

PV = PV or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local RH = T.rh
local CC = Config.Casier or {}
local U = CC.users or { table = 'users', identifier = 'identifier', first = 'firstname', last = 'lastname', birth = 'dateofbirth' }
local UJ = RH.users or { job = 'job', grade = 'job_grade' }

local suspended = {}
local sessions = {}

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local ok, err = pcall(function()
        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_accounts` (
            `identifier` VARCHAR(100) NOT NULL,
            `login` VARCHAR(80) NOT NULL,
            `card_no` VARCHAR(12) NOT NULL,
            `pass_hash` CHAR(64) NULL,
            `pass_salt` VARCHAR(32) NOT NULL DEFAULT '',
            `temp` TINYINT(1) NOT NULL DEFAULT 0,
            `status` VARCHAR(10) NOT NULL DEFAULT 'active',
            `suspended_reason` VARCHAR(200) NOT NULL DEFAULT '',
            `session_open` TINYINT(1) NOT NULL DEFAULT 0,
            `last_login` INT UNSIGNED NULL,
            `fails` INT UNSIGNED NOT NULL DEFAULT 0,
            `locked_until` INT UNSIGNED NOT NULL DEFAULT 0,
            `reset_at` INT UNSIGNED NULL,
            `reset_msg` VARCHAR(200) NOT NULL DEFAULT '',
            PRIMARY KEY (`identifier`),
            UNIQUE KEY `uniq_login` (`login`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_acc_log` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `method` VARCHAR(30) NOT NULL,
            `result` VARCHAR(8) NOT NULL,
            `detail` VARCHAR(200) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `idx_ident` (`identifier`, `id`)) %s]]):format(opts))

        MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 0')
        for _, r in ipairs(MySQL.query.await("SELECT `identifier`, `suspended_reason` FROM `shado_pv_accounts` WHERE `status` = 'suspended'") or {}) do
            suspended[r.identifier] = r.suspended_reason ~= '' and r.suspended_reason or 'Compte suspendu par la hiérarchie.'
        end
    end)
    if not ok then print(('^1[shado_pv] Comptes : initialisation impossible (%s)^7'):format(tostring(err))) end
end)

function PV.accountBlocked(identifier)
    local m = suspended[identifier]
    if not m then return nil end
    return ('Votre accès à la tablette est suspendu : %s'):format(m)
end

local ACC = { ['à'] = 'a', ['â'] = 'a', ['ä'] = 'a', ['é'] = 'e', ['è'] = 'e', ['ê'] = 'e', ['ë'] = 'e', ['î'] = 'i', ['ï'] = 'i', ['ô'] = 'o', ['ö'] = 'o', ['ù'] = 'u', ['û'] = 'u', ['ü'] = 'u', ['ç'] = 'c', ['ÿ'] = 'y', ['ñ'] = 'n' }
local function slug(s)
    s = tostring(s or ''):lower()
    for k, v in pairs(ACC) do s = s:gsub(k, v) end
    s = s:gsub('[^%w]+', '.')
    s = s:gsub('^%.+', '')
    s = s:gsub('%.+$', '')
    return s
end

local function randStr(alphabet, n)
    local out = {}
    for i = 1, n do
        local k = math.random(1, #alphabet)
        out[i] = alphabet:sub(k, k)
    end
    return table.concat(out)
end

local function hashOf(salt, password)
    return MySQL.scalar.await('SELECT SHA2(CONCAT(?, ?), 256)', { salt, password })
end

local function cardNumber()
    for _ = 1, 10 do
        local n = ('%04d%04d'):format(math.random(0, 9999), math.random(0, 9999))
        if not MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `card_no` = ?', { n }) then return n end
    end
    return ('%04d%04d'):format(math.random(0, 9999), math.random(0, 9999))
end

local function logEntry(identifier, method, result, detail)
    MySQL.insert.await('INSERT INTO `shado_pv_acc_log` (`identifier`, `at`, `method`, `result`, `detail`) VALUES (?, ?, ?, ?, ?)',
        { identifier, now(), method, result, oneLine(detail, 200) })
    MySQL.update.await(([[DELETE FROM `shado_pv_acc_log` WHERE `identifier` = ? AND `id` NOT IN
        (SELECT `id` FROM (SELECT `id` FROM `shado_pv_acc_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT %d) AS keep)]]):format(math.max(5, math.floor(tonumber(((Config.Tablette or {}).rh or {}).historyKeep) or 80))), { identifier, identifier })
end

local function ensureAccount(identifier, fullName)
    local acc = MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { identifier })
    if acc then return acc end
    local base = slug(fullName)
    if base == '' then base = 'agent' end
    local login, n = base, 1
    while MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ?', { login }) do
        n = n + 1
        login = ('%s.%d'):format(base, n)
    end
    MySQL.query.await('INSERT IGNORE INTO `shado_pv_accounts` (`identifier`, `login`, `card_no`) VALUES (?, ?, ?)', { identifier, login, cardNumber() })
    return MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { identifier })
end

function PV.accountFor(ctx) return ensureAccount(ctx.identifier, ctx.name) end

local function accountView(a)
    return {
        login = a.login, cardNo = a.card_no, status = a.status, suspendedReason = a.suspended_reason,
        hasPassword = a.pass_hash ~= nil, temp = a.temp == 1, sessionOpen = a.session_open == 1,
        lastLogin = a.last_login, resetAt = a.reset_at, resetMsg = a.reset_msg,
    }
end

local function notifyPlayer(identifier, msg)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then PV.toast(x.source, msg, 'info', 'Ressources humaines'); LBP.notify(x.source, 'Ressources humaines', msg) end
end

local function fmtDate(ts) return os.date('%d/%m/%Y %H:%M', ts) end

register('t_accState', function(ctx)
    local a = ensureAccount(ctx.identifier, ctx.name)
    local v = accountView(a)
    v.passwordRequired = RH.passwordRequired == true
    return v
end)

local function hasCardItem(ctx)
    if not RH.cardItem then return true end
    local ok, item = pcall(function() return ctx.xPlayer.getInventoryItem(RH.cardItem) end)
    if ok and item and (item.count or 0) > 0 then return true end
    local ok2, count = pcall(function() return exports.ox_inventory:Search(ctx.src, 'count', RH.cardItem) end)
    return ok2 and (tonumber(count) or 0) > 0
end

register('t_accLogin', function(ctx, p)
    if not PV.rate('login:' .. tostring(ctx.src or ctx.identifier), (RH.loginRateMax or 8), 60) then return fail('Trop de tentatives : patientez une minute.') end
    local a = ensureAccount(ctx.identifier, ctx.name)
    local t = now()
    local mustChange, reason = false, nil
    if p.method == 'password' then
        if a.locked_until > t then
            logEntry(ctx.identifier, 'Identifiant / mot de passe', 'ÉCHEC', 'Tentative pendant le verrouillage')
            return fail(('Compte verrouillé jusqu\'à %s.'):format(os.date('%H:%M', a.locked_until)))
        end
        local typed = tostring(p.login or ''):lower():gsub('%s+', '')
        local mat = (PV.matriculeFor and PV.matriculeFor(ctx.identifier, ctx.orgCfg and ctx.orgCfg.short or (ctx.jrole == 'avocat' and 'T' or 'MJ')) or ''):lower()
        local pw = tostring(p.password or '')
        local maxFails = RH.maxFails or 5
        local function bad(detail)
            local n = a.fails + 1
            if n >= maxFails then
                MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = ? WHERE `identifier` = ?', { t + (RH.lockMinutes or 5) * 60, ctx.identifier })
                logEntry(ctx.identifier, 'Identifiant / mot de passe', 'ÉCHEC', ('%s (%d/%d) — compte verrouillé %d min'):format(detail, maxFails, maxFails, RH.lockMinutes or 5))
                return fail(('Trop de tentatives : compte verrouillé %d minutes.'):format(RH.lockMinutes or 5))
            end
            MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = ? WHERE `identifier` = ?', { n, ctx.identifier })
            logEntry(ctx.identifier, 'Identifiant / mot de passe', 'ÉCHEC', ('%s (%d/%d)'):format(detail, n, maxFails))
            return fail(('Identifiant ou mot de passe incorrect (%d/%d).'):format(n, maxFails))
        end
        if typed ~= a.login:lower() and typed ~= mat then return bad('Identifiant inconnu') end
        if not a.pass_hash then return fail('Aucun mot de passe défini : connectez-vous avec votre carte, puis créez-le.') end
        if hashOf(a.pass_salt, pw) ~= a.pass_hash then return bad('Mot de passe erroné') end
        MySQL.update.await('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = 0 WHERE `identifier` = ?', { ctx.identifier })
        logEntry(ctx.identifier, 'Identifiant / mot de passe', 'OK', ('Identifiant %s'):format(a.login))
        if a.temp == 1 then mustChange, reason = true, 'Votre mot de passe est provisoire : choisissez-en un nouveau.' end
    else
        if RH.passwordRequired and a.pass_hash then
            logEntry(ctx.identifier, 'Carte professionnelle', 'ÉCHEC', 'Mot de passe exigé pour ce compte')
            return fail('Ce compte exige son mot de passe : la carte seule ne suffit pas.')
        end
        if not hasCardItem(ctx) then
            logEntry(ctx.identifier, 'Carte professionnelle', 'ÉCHEC', 'Carte non présentée')
            return fail('Carte professionnelle introuvable sur vous.')
        end
        logEntry(ctx.identifier, 'Carte professionnelle', 'OK', ('Carte %s %s'):format(a.card_no:sub(1, 4), a.card_no:sub(5)))
        if RH.passwordRequired and not a.pass_hash then mustChange, reason = true, 'Créez votre mot de passe pour sécuriser votre compte.' end
    end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 1, `last_login` = ? WHERE `identifier` = ?', { t, ctx.identifier })
    sessions[ctx.src] = ctx.identifier
    return { ok = true, mustChange = mustChange, reason = reason }
end)

register('t_accSetPassword', function(ctx, p)
    local a = ensureAccount(ctx.identifier, ctx.name)
    local new = tostring(p.new or '')
    local min = RH.minPassword or 6
    if #new < min then return fail(('Le mot de passe doit comporter au moins %d caractères.'):format(min)) end
    if #new > 64 then return fail('Mot de passe trop long (64 caractères maximum).') end
    if a.pass_hash and hashOf(a.pass_salt, tostring(p.old or '')) ~= a.pass_hash then
        logEntry(ctx.identifier, 'Changement de mot de passe', 'ÉCHEC', 'Mot de passe actuel erroné')
        return fail('Mot de passe actuel incorrect.')
    end
    local salt = randStr('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `pass_salt` = ?, `pass_hash` = ?, `temp` = 0, `fails` = 0, `locked_until` = 0 WHERE `identifier` = ?', { salt, hashOf(salt, new), ctx.identifier })
    logEntry(ctx.identifier, 'Changement de mot de passe', 'OK', 'Mot de passe modifié par son titulaire')
    if PV.discord then PV.discord('account', 'Mot de passe modifié', ('**%s**'):format(ctx.name or ctx.identifier), { { 'Identifiant', a.login }, { 'Joueur', ctx.name }, { 'Service', 'Police' } }) end
    return { ok = true }
end)

local function checkLogin(identifier, value)
    local login = tostring(value or ''):lower():gsub('%s+', '')
    if #login < 3 or #login > 24 or not login:match('^[%w%._%-]+$') then
        return nil, 'Identifiant : 3 à 24 caractères (lettres, chiffres, point, tiret).'
    end
    if MySQL.scalar.await('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ? AND `identifier` <> ?', { login, identifier }) then
        return nil, 'Cet identifiant est déjà pris.'
    end
    return login
end

register('t_accSetup', function(ctx, p)
    if not PV.rate('login:' .. tostring(ctx.src or ctx.identifier), (RH.loginRateMax or 8), 60) then return fail('Trop de tentatives : patientez une minute.') end
    local a = ensureAccount(ctx.identifier, ctx.name)
    if a.pass_hash then return fail('Ce compte est déjà configuré.') end
    if not hasCardItem(ctx) then return fail('Carte professionnelle introuvable sur vous.') end
    local login, err = checkLogin(ctx.identifier, p.login)
    if not login then return fail(err) end
    local new, min = tostring(p.new or ''), RH.minPassword or 6
    if #new < min then return fail(('Le mot de passe doit comporter au moins %d caractères.'):format(min)) end
    if #new > 64 then return fail('Mot de passe trop long (64 caractères maximum).') end
    local salt = randStr('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `login` = ?, `pass_salt` = ?, `pass_hash` = ?, `temp` = 0, `fails` = 0, `locked_until` = 0, `session_open` = 1, `last_login` = ? WHERE `identifier` = ?', { login, salt, hashOf(salt, new), now(), ctx.identifier })
    sessions[ctx.src] = ctx.identifier
    logEntry(ctx.identifier, 'Création du compte', 'OK', ('Identifiant %s'):format(login))
    if PV.discord then PV.discord('account', 'Compte tablette créé', ('**%s**'):format(ctx.name or ctx.identifier), { { 'Identifiant', login }, { 'Joueur', ctx.name }, { 'Service', 'Police' } }) end
    return { ok = true, login = login }
end)

register('t_accSetLogin', function(ctx, p)
    if not PV.rate('login:' .. tostring(ctx.src or ctx.identifier), (RH.loginRateMax or 8), 60) then return fail('Trop de tentatives : patientez une minute.') end
    local a = ensureAccount(ctx.identifier, ctx.name)
    if not a.pass_hash or hashOf(a.pass_salt, tostring(p.password or '')) ~= a.pass_hash then
        logEntry(ctx.identifier, "Changement d'identifiant", 'ÉCHEC', 'Mot de passe erroné')
        return fail('Mot de passe incorrect.')
    end
    local login, err = checkLogin(ctx.identifier, p.login)
    if not login then return fail(err) end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `login` = ? WHERE `identifier` = ?', { login, ctx.identifier })
    logEntry(ctx.identifier, "Changement d'identifiant", 'OK', ('%s → %s'):format(a.login, login))
    if PV.discord then PV.discord('account', 'Identifiant modifié', ('**%s**'):format(ctx.name or ctx.identifier), { { 'Ancien identifiant', a.login }, { 'Nouvel identifiant', login }, { 'Joueur', ctx.name }, { 'Service', 'Police' } }) end
    return { ok = true, login = login }
end)

register('t_accRequestReset', function(ctx, p)
    local a = ensureAccount(ctx.identifier, ctx.name)
    if a.reset_at and now() - a.reset_at < (tonumber(((Config.Tablette or {}).rh or {}).resetCooldown) or 600) then return fail('Une demande est déjà en cours. Patientez quelques minutes.') end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `reset_at` = ?, `reset_msg` = ? WHERE `identifier` = ?', { now(), oneLine(p.message, 200), ctx.identifier })
    logEntry(ctx.identifier, 'Demande de réinitialisation', 'OK', 'Demande transmise à la hiérarchie')
    return { ok = true }
end)

register('t_accLogout', function(ctx)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { ctx.identifier })
    sessions[ctx.src] = nil
    return { ok = true }
end)

RegisterNetEvent('shado_pv:logout', function()
    local src = source
    local x = ESX.GetPlayerFromId(src)
    if x then MySQL.update('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { x.identifier }) end
    sessions[src] = nil
end)

AddEventHandler('playerDropped', function()
    local src = source
    local id = sessions[src]
    if id then MySQL.update('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { id }) end
    sessions[src] = nil
end)

local function rhJobs(ctx)
    local jobs = {}
    if ctx.orgCfg and ctx.orgCfg.jobs then
        for _, j in ipairs(ctx.orgCfg.jobs) do jobs[#jobs + 1] = j end
    else
        jobs[1] = ctx.job
    end
    return jobs
end

local function inJobs(jobs, job)
    for _, j in ipairs(jobs) do if j == job then return true end end
    return false
end

function PV.rhAllowed(ctx)
    if RH.enabled == false then return false end
    if ctx.boss then return true end
    if ctx.grants and ctx.grants.recruter then return true end
    if ctx.canConfig then return true end
    return RH.gradeManage ~= nil and ctx.grade >= RH.gradeManage
end

function PV.canHire(ctx)
    if RH.enabled == false or ctx.readOnly then return false end
    return PV.rhAllowed(ctx) or (ctx.grants ~= nil and ctx.grants.recruter == true)
end

local function needRh(ctx)
    if not PV.rhAllowed(ctx) then return false end
    return true
end

local function jobSalary(job, grade)
    local ok, jobs = pcall(function() return ESX.GetJobs and ESX.GetJobs() or ESX.Jobs end)
    local j = ok and jobs and jobs[job]
    local g = j and j.grades and (j.grades[tostring(grade)] or j.grades[grade])
    return g and tonumber(g.salary) or nil
end

local function placeholders(n) return (('?,'):rep(n):gsub(',$', '')) end

local function memberRow(ctx, id)
    local jobs = rhJobs(ctx)
    local row = MySQL.single.await(('SELECT `%s` AS identifier, `%s` AS first, `%s` AS last, `%s` AS job, `%s` AS grade FROM `%s` WHERE `%s` = ? AND `%s` IN (%s)')
        :format(U.identifier, U.first, U.last, UJ.job, UJ.grade, U.table, U.identifier, UJ.job, placeholders(#jobs)), { id, table.unpack(jobs) })
    return row
end

local function nameOf(row) return (('%s %s'):format(row.first or '', (row.last or ''):upper()):gsub('^%s+', '')) end

local function prefixOf(ctx) return ctx.orgCfg and ctx.orgCfg.short or (ctx.jrole == 'avocat' and 'T' or 'MJ') end

local function memberView(ctx, row, acc)
    local online = ESX.GetPlayerFromIdentifier(row.identifier) ~= nil
    return {
        id = row.identifier, name = nameOf(row), job = row.job, grade = tonumber(row.grade) or 0,
        gradeLabel = PV.gradeLabelOf(row.job, row.grade) or ('Grade ' .. tostring(row.grade)),
        salary = jobSalary(row.job, row.grade), online = online,
        matricule = PV.matriculeFor(row.identifier, prefixOf(ctx)),
        status = acc and acc.status or 'active', hasPassword = acc and acc.pass_hash ~= nil or false, temp = acc and acc.temp == 1 or false,
        resetAt = acc and acc.reset_at or nil, resetMsg = acc and acc.reset_msg or '', sessionOpen = acc and acc.session_open == 1 or false,
        self = row.identifier == ctx.identifier,
    }
end

local function gradesOf(job)
    local out = {}
    local j = ESX.GetJobs and ESX.GetJobs()[job]
    if j and j.grades then
        for k, g in pairs(j.grades) do
            out[#out + 1] = { grade = tonumber(g.grade or k) or 0, label = g.label or g.name or tostring(k), salary = tonumber(g.salary) or 0 }
        end
        table.sort(out, function(x, y) return x.grade < y.grade end)
    end
    return out
end

register('t_rhList', function(ctx)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local jobs = rhJobs(ctx)
    local rows = MySQL.query.await(([[SELECT u.`%s` AS identifier, u.`%s` AS first, u.`%s` AS last, u.`%s` AS job, u.`%s` AS grade,
            a.`status`, a.`pass_hash`, a.`temp`, a.`reset_at`, a.`reset_msg`, a.`session_open`
        FROM `%s` u LEFT JOIN `shado_pv_accounts` a ON a.`identifier` = u.`%s`
        WHERE u.`%s` IN (%s) ORDER BY u.`%s` DESC, u.`%s` ASC LIMIT 400]])
        :format(U.identifier, U.first, U.last, UJ.job, UJ.grade, U.table, U.identifier, UJ.job, placeholders(#jobs), UJ.grade, U.last), jobs) or {}
    local list, requests = {}, {}
    for _, r in ipairs(rows) do
        local v = memberView(ctx, r, r)
        list[#list + 1] = v
        if v.resetAt then requests[#requests + 1] = { id = v.id, name = v.name, matricule = v.matricule, at = v.resetAt, msg = v.resetMsg } end
    end
    local top = PV.topGrade and PV.topGrade(jobs[1]) or nil
    return { list = list, requests = requests, jobLabel = ctx.jobLabel, top = top, fullAdmin = ctx.org ~= nil and (ctx.realBoss or ctx.realCanConfig) == true, me = { grade = ctx.realGrade, boss = ctx.realBoss == true } }
end)

local function applyJob(identifier, job, grade)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then
        x.setJob(job, grade)
    else
        MySQL.update.await(('UPDATE `%s` SET `%s` = ?, `%s` = ? WHERE `%s` = ?'):format(U.table, UJ.job, UJ.grade, U.identifier), { job, grade, identifier })
    end
end

local function jobExists(job, grade)
    if ESX.DoesJobExist then
        local ok, r = pcall(ESX.DoesJobExist, job, grade)
        return ok and r == true
    end
    return PV.gradeLabelOf(job, grade) ~= nil
end

register('t_rhGrades', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    local list = gradesOf(row.job)
    for _, g in ipairs(list) do g.allowed = ctx.realBoss == true or g.grade < ctx.realGrade end
    return { grades = list, current = tonumber(row.grade) or 0, me = ctx.realGrade }
end)

local SAL = RH.salary or {}
local function salaryRights(ctx)
    if SAL.enabled == false then return false end
    if ctx.boss then return true end
    return ctx.grade >= (tonumber(SAL.minGrade) or tonumber(RH.gradeManage) or 4)
end

register('t_rhSalaries', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    local can = salaryRights(ctx)
    local list = gradesOf(row.job)
    for _, g in ipairs(list) do
        g.editable = can and (ctx.realBoss == true or g.grade < ctx.realGrade)
    end
    return { grades = list, current = tonumber(row.grade) or 0, me = ctx.realGrade, can = can, max = tonumber(SAL.max) or 50000 }
end)

register('t_rhSetSalary', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    if not salaryRights(ctx) then return fail('Votre grade ne permet pas de modifier les salaires.') end
    if not PV.rate('salary:' .. ctx.identifier, 20, 60) then return fail('Trop de modifications : patientez une minute.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    local grade, amount = tonumber(p.grade), tonumber(p.salary)
    if not grade or not amount then return fail('Valeur invalide.') end
    grade, amount = math.floor(grade), math.floor(amount)
    if amount < 0 then return fail('Le salaire ne peut pas être négatif.') end
    local max = tonumber(SAL.max) or 50000
    if amount > max then return fail(('Salaire limité à %d € par grade.'):format(max)) end
    if not ctx.realBoss and grade >= ctx.realGrade then return fail('Vous ne pouvez pas modifier le salaire d\'un grade égal ou supérieur au vôtre.') end
    if not jobExists(row.job, grade) then return fail('Ce grade n\'existe pas.') end
    local jobs = ESX.GetJobs and ESX.GetJobs() or ESX.Jobs
    local g = jobs and jobs[row.job] and jobs[row.job].grades and (jobs[row.job].grades[tostring(grade)] or jobs[row.job].grades[grade])
    if not g then return fail('Grade introuvable.') end
    local old = tonumber(g.salary) or 0
    if old == amount then return { ok = true, salary = amount } end
    MySQL.update.await(('UPDATE `%s` SET `salary` = ? WHERE `job_name` = ? AND `grade` = ?'):format(SAL.table or 'job_grades'), { amount, row.job, grade })
    g.salary = amount
    local label = PV.gradeLabelOf(row.job, grade) or tostring(grade)
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('Salaire du grade %s : %d € → %d € (par %s)'):format(label, old, amount, ctx.name))
    PV.logConsult(ctx, 'rh', ('Salaire %s/%s : %d → %d'):format(row.job, label, old, amount))
    pcall(function()
        PV.discord('promotion', 'Salaire modifié', ('Grade **%s** (%s)'):format(label, row.job),
            { { 'Ancien salaire', old .. ' €' }, { 'Nouveau salaire', amount .. ' €' }, { 'Par', ctx.name } }, row.job .. ':' .. grade .. ':' .. amount)
    end)
    return { ok = true, salary = amount, label = label }
end)

local DV = RH.doubleValidation or {}
local pendingRh = {}
local pendSeq = 0
local function scopeOf(ctx) return ctx.org or ctx.jrole or 'x' end

local function execMove(byName, row, cur, new)
    applyJob(row.identifier, row.job, new)
    local up = new > cur
    local label = PV.gradeLabelOf(row.job, new) or tostring(new)
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('%s : %s (par %s)'):format(up and 'Promotion' or 'Rétrogradation', label, byName))
    notifyPlayer(row.identifier, up and ('Vous avez été promu : %s.'):format(label) or ('Vous avez été rétrogradé : %s.'):format(label))
    pcall(function()
        PV.discord(up and 'promotion' or 'demotion', up and 'Promotion' or 'Rétrogradation', ('**%s** — %s'):format(nameOf(row), label),
            { { 'Service', row.job }, { 'Ancien grade', PV.gradeLabelOf(row.job, cur) or tostring(cur) }, { 'Nouveau grade', label }, { 'Par', byName } }, row.identifier .. ':' .. tostring(new))
    end)
    return label
end

local function execFire(byName, row, motif)
    applyJob(row.identifier, RH.unemployedJob or 'unemployed', 0)
    pcall(function() MySQL.update.await('UPDATE `shado_pv_duty` SET `end_at` = GREATEST(`start_at`, `last_seen`), `auto` = 1, `ended_by` = ? WHERE `identifier` = ? AND `end_at` IS NULL', { byName, row.identifier }) end)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { row.identifier })
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('Licenciement par %s — %s'):format(byName, motif))
    notifyPlayer(row.identifier, 'Vous avez été licencié de votre service.')
    pcall(function()
        PV.discord('fire', 'Licenciement', ('**%s** a été licencié(e).'):format(nameOf(row)),
            { { 'Service', row.job }, { 'Grade', PV.gradeLabelOf(row.job, tonumber(row.grade) or 0) or tostring(row.grade) }, { 'Motif', motif, false }, { 'Par', byName } }, row.identifier)
    end)
end

local function needsSecond(ctx, action, cur)
    if DV.enabled == false or DV.enabled == nil then return false end
    if ctx.realBoss and DV.bossBypass ~= false then return false end
    if action == 'fire' and DV.fire == false then return false end
    if action == 'demote' and DV.demote == false then return false end
    return cur >= (tonumber(DV.minTargetGrade) or 4)
end

local function queue(ctx, entry)
    local sc = scopeOf(ctx)
    pendingRh[sc] = pendingRh[sc] or {}
    for _, e in pairs(pendingRh[sc]) do
        if e.targetId == entry.targetId and e.action == entry.action then return fail('Une demande identique est déjà en attente de validation.') end
    end
    pendSeq = pendSeq + 1
    entry.id, entry.by, entry.byId, entry.at = pendSeq, ctx.name, ctx.identifier, now()
    pendingRh[sc][pendSeq] = entry
    PV.logConsult(ctx, 'rh', ('Validation demandée : %s %s'):format(entry.action, entry.targetName))
    return { ok = true, pending = true, message = 'Action soumise : un second responsable doit la valider.' }
end

local function pendingList(ctx)
    local sc, list, ttl = scopeOf(ctx), {}, (tonumber(DV.ttlMinutes) or 120) * 60
    for id, e in pairs(pendingRh[sc] or {}) do
        if now() - e.at > ttl then pendingRh[sc][id] = nil else list[#list + 1] = e end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

register('t_rhPending', function(ctx)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local out = {}
    local canDecide = ctx.boss or ctx.grade >= (tonumber(DV.approveGrade) or 4)
    for _, e in ipairs(pendingList(ctx)) do
        out[#out + 1] = { id = e.id, action = e.action, targetName = e.targetName, fromLabel = e.fromLabel, toLabel = e.toLabel, motif = e.motif, by = e.by, at = e.at, mine = e.byId == ctx.identifier }
    end
    return { list = out, canDecide = canDecide }
end)

register('t_rhDecide', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local id = tonumber(p.id)
    local e = id and (pendingRh[scopeOf(ctx)] or {})[id]
    if not e then return fail('Cette demande n\'existe plus.') end
    if not (ctx.boss or ctx.grade >= (tonumber(DV.approveGrade) or 4)) then return fail('Grade insuffisant pour valider.') end
    if e.byId == ctx.identifier and not (DV.selfApprove == true) then return fail('Un second responsable doit valider votre demande.') end
    pendingRh[scopeOf(ctx)][id] = nil
    if not p.accept then
        PV.pushNotify(e.byId, { cat = 'systeme', kind = 'warn', title = 'Demande refusée', text = ('%s a refusé : %s %s.'):format(ctx.name, e.action == 'fire' and 'licenciement de' or 'rétrogradation de', e.targetName) })
        return { ok = true }
    end
    local row = memberRow(ctx, e.targetId)
    if not row then return fail('L\'agent n\'est plus dans votre service.') end
    if e.action == 'fire' then execFire(('%s (validé par %s)'):format(e.by, ctx.name), row, e.motif)
    else
        local cur = tonumber(row.grade) or 0
        if cur ~= e.fromGrade then return fail('Le grade de l\'agent a changé depuis la demande.') end
        execMove(('%s (validé par %s)'):format(e.by, ctx.name), row, cur, e.toGrade)
    end
    PV.pushNotify(e.byId, { cat = 'systeme', kind = 'ok', title = 'Demande validée', text = ('%s a validé : %s.'):format(ctx.name, e.targetName) })
    return { ok = true }
end)

register('t_rhPromote', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    if row.identifier == ctx.identifier then return fail('Vous ne pouvez pas modifier votre propre grade.') end
    local cur = tonumber(row.grade) or 0
    if not ctx.realBoss and cur >= ctx.realGrade then return fail('Vous ne pouvez pas agir sur un agent de grade supérieur ou égal au vôtre.') end
    local new = tonumber(p.grade)
    if not new then new = cur + (tonumber(p.dir) == -1 and -1 or 1) end
    if new == cur then return fail('L\'agent a déjà ce grade.') end
    if new < 0 then return fail('Cet agent est déjà au grade le plus bas.') end
    if not ctx.realBoss and new >= ctx.realGrade then return fail('Vous ne pouvez pas attribuer un grade égal ou supérieur au vôtre.') end
    if not jobExists(row.job, new) then return fail('Ce grade n\'existe pas.') end
    if new < cur and needsSecond(ctx, 'demote', cur) then
        return queue(ctx, { action = 'demote', targetId = row.identifier, targetName = nameOf(row), fromGrade = cur, toGrade = new,
            fromLabel = PV.gradeLabelOf(row.job, cur) or tostring(cur), toLabel = PV.gradeLabelOf(row.job, new) or tostring(new), motif = '' })
    end
    local label = execMove(ctx.name, row, cur, new)
    return { ok = true, grade = new, gradeLabel = label }
end)

register('t_rhFire', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    if row.identifier == ctx.identifier then return fail('Vous ne pouvez pas vous licencier vous-même.') end
    if not ctx.realBoss and (tonumber(row.grade) or 0) >= ctx.realGrade then return fail('Vous ne pouvez pas licencier un agent de grade supérieur ou égal au vôtre.') end
    local motif = oneLine(p.motif, 200)
    if #motif < 3 then return fail('Indiquez le motif du licenciement.') end
    if needsSecond(ctx, 'fire', tonumber(row.grade) or 0) then
        return queue(ctx, { action = 'fire', targetId = row.identifier, targetName = nameOf(row), fromGrade = tonumber(row.grade) or 0,
            fromLabel = PV.gradeLabelOf(row.job, tonumber(row.grade) or 0) or '', toLabel = 'Licenciement', motif = motif })
    end
    execFire(ctx.name, row, motif)
    return { ok = true }
end)

register('t_rhNearby', function(ctx)
    if not PV.canHire(ctx) then return fail('Accès refusé.') end
    local jobs = rhJobs(ctx)
    local me = GetEntityCoords(GetPlayerPed(ctx.src))
    local reach = RH.nearbyDistance or 8.0
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local tsrc = tonumber(id)
        if tsrc ~= ctx.src then
            local x = ESX.GetPlayerFromId(tsrc)
            if x then
                local d = #(me - GetEntityCoords(GetPlayerPed(tsrc)))
                local job = x.getJob and x.getJob() or x.job
                if d <= reach and not (job and inJobs(jobs, job.name)) then
                    list[#list + 1] = { src = tsrc, name = x.getName and x.getName() or ('Joueur ' .. tsrc), job = job and (job.label or job.name) or '', distance = math.floor(d * 10) / 10 }
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    local grades = {}
    for _, g in ipairs(gradesOf(jobs[1])) do
        if ctx.realBoss or g.grade < ctx.realGrade or g.grade == 0 then grades[#grades + 1] = { grade = g.grade, label = g.label } end
    end
    return { list = list, grades = grades, jobLabel = ctx.jobLabel }
end)

register('t_rhHire', function(ctx, p)
    if not PV.canHire(ctx) then return fail('Accès refusé.') end
    local tsrc = tonumber(p.target)
    local x = tsrc and ESX.GetPlayerFromId(tsrc)
    if not x then return fail('Ce joueur n\'est plus connecté.') end
    local me = GetEntityCoords(GetPlayerPed(ctx.src))
    if #(me - GetEntityCoords(GetPlayerPed(tsrc))) > (RH.nearbyDistance or 8.0) + 2.0 then return fail('Ce joueur n\'est plus à proximité.') end
    local jobs = rhJobs(ctx)
    local job = jobs[1]
    local grade = math.max(0, math.floor(tonumber(p.grade) or 0))
    if not ctx.realBoss and grade > 0 and grade >= ctx.realGrade then return fail('Vous ne pouvez pas recruter à votre grade ou au-dessus.') end
    if not jobExists(job, grade) then return fail('Grade inexistant.') end
    local cur = x.getJob and x.getJob() or x.job
    if cur and inJobs(jobs, cur.name) then return fail('Cet agent fait déjà partie du service.') end
    x.setJob(job, grade)
    if PV.setFull then PV.setFull(ctx.org, x.identifier, false) end
    ensureAccount(x.identifier, x.getName and x.getName() or '')
    logEntry(x.identifier, 'Ressources humaines', 'OK', ('Recrutement : %s (par %s)'):format(PV.gradeLabelOf(job, grade) or grade, ctx.name))
    PV.toast(tsrc, ('Vous avez été recruté : %s.'):format(PV.gradeLabelOf(job, grade) or ''), 'ok', 'Ressources humaines')
    return { ok = true }
end)

local function periodStarts()
    local t = now()
    local d = os.date('*t', t)
    local wd = (d.wday + 5) % 7
    return {
        day = os.time({ year = d.year, month = d.month, day = d.day, hour = 0 }),
        week = os.time({ year = d.year, month = d.month, day = d.day - wd, hour = 0 }),
        month = os.time({ year = d.year, month = d.month, day = 1, hour = 0 }),
    }, t
end

register('t_rhStats', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    local jobs = rhJobs(ctx)
    local st, t = periodStarts()
    local function span(from) return ('COALESCE(SUM(GREATEST(0, CAST(COALESCE(`end_at`, %d) AS SIGNED) - CAST(GREATEST(`start_at`, %d) AS SIGNED))), 0)'):format(t, from) end
    local out = { name = nameOf(row), gradeLabel = PV.gradeLabelOf(row.job, row.grade) or '', salary = jobSalary(row.job, row.grade), day = 0, week = 0, month = 0, total = 0, count = 0, sessions = {} }
    pcall(function()
        local args = { table.unpack(jobs) }
        args[#args + 1] = row.identifier
        local a = MySQL.single.await(('SELECT COUNT(*) AS n, %s AS day, %s AS week, %s AS month, %s AS total FROM `shado_pv_duty` WHERE `job` IN (%s) AND `identifier` = ?')
            :format(span(st.day), span(st.week), span(st.month), span(0), placeholders(#jobs)), args) or {}
        out.count, out.day, out.week, out.month, out.total = tonumber(a.n) or 0, tonumber(a.day) or 0, tonumber(a.week) or 0, tonumber(a.month) or 0, tonumber(a.total) or 0
        for _, r in ipairs(MySQL.query.await(('SELECT `start_at`, `end_at`, `auto` FROM `shado_pv_duty` WHERE `job` IN (%s) AND `identifier` = ? ORDER BY `id` DESC LIMIT 10'):format(placeholders(#jobs)), args) or {}) do
            out.sessions[#out.sessions + 1] = { start = r.start_at, ['end'] = r.end_at, auto = r.auto == 1 }
        end
    end)
    return out
end)

register('t_rhAccount', function(ctx, p)
    if not needRh(ctx) then return fail('Accès refusé.') end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return fail('Agent introuvable dans votre service.') end
    local acc = ensureAccount(row.identifier, nameOf(row))
    local mat = PV.matriculeFor(row.identifier, prefixOf(ctx))
    local history = {}
    for _, h in ipairs(MySQL.query.await('SELECT `at`, `method`, `result`, `detail` FROM `shado_pv_acc_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 15', { row.identifier }) or {}) do
        history[#history + 1] = { at = h.at, method = h.method, result = h.result, detail = h.detail }
    end
    local v = memberView(ctx, row, acc)
    return {
        member = v, account = accountView(acc), history = history,
        card = PV.buildCard and PV.buildCard({ org = ctx.org, orgCfg = ctx.orgCfg, jrole = ctx.jrole, jobLabel = ctx.jobLabel, name = nameOf(row), gradeLabel = v.gradeLabel, matricule = mat, cardNo = acc.card_no }) or nil,
    }
end)

local function target(ctx, p)
    if not needRh(ctx) then return nil, 'Accès refusé.' end
    local row = memberRow(ctx, tostring(p.id or ''))
    if not row then return nil, 'Agent introuvable dans votre service.' end
    if not ctx.realBoss and (tonumber(row.grade) or 0) >= ctx.realGrade and row.identifier ~= ctx.identifier then return nil, 'Vous ne pouvez pas agir sur un agent de grade supérieur ou égal au vôtre.' end
    return row
end

register('t_rhReset', function(ctx, p)
    local row, err = target(ctx, p)
    if not row then return fail(err) end
    local acc = ensureAccount(row.identifier, nameOf(row))
    local code = randStr(((Config.Tablette or {}).rh or {}).tempCharset or 'ABCDEFGHJKMNPQRSTUVWXYZ23456789', tonumber(((Config.Tablette or {}).rh or {}).tempLength) or 8)
    local salt = randStr('0123456789abcdef', 16)
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `pass_salt` = ?, `pass_hash` = ?, `temp` = 1, `fails` = 0, `locked_until` = 0, `reset_at` = NULL, `reset_msg` = \'\' WHERE `identifier` = ?', { salt, hashOf(salt, code), row.identifier })
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('Mot de passe réinitialisé par %s'):format(ctx.name))
    notifyPlayer(row.identifier, 'Votre mot de passe a été réinitialisé : demandez le code provisoire à votre hiérarchie.')
    return { code = code, account = accountView(MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { row.identifier })) }
end)

register('t_rhSuspend', function(ctx, p)
    local row, err = target(ctx, p)
    if not row then return fail(err) end
    if row.identifier == ctx.identifier then return fail('Vous ne pouvez pas suspendre votre propre compte.') end
    ensureAccount(row.identifier, nameOf(row))
    if p.suspend == false then
        MySQL.update.await("UPDATE `shado_pv_accounts` SET `status` = 'active', `suspended_reason` = '' WHERE `identifier` = ?", { row.identifier })
        suspended[row.identifier] = nil
        logEntry(row.identifier, 'Ressources humaines', 'OK', ('Compte réactivé par %s'):format(ctx.name))
        notifyPlayer(row.identifier, 'Votre accès à la tablette a été rétabli.')
    else
        local motif = oneLine(p.motif, 200)
        if #motif < 3 then return fail('Indiquez le motif de la suspension.') end
        MySQL.update.await("UPDATE `shado_pv_accounts` SET `status` = 'suspended', `suspended_reason` = ?, `session_open` = 0 WHERE `identifier` = ?", { motif, row.identifier })
        suspended[row.identifier] = motif
        logEntry(row.identifier, 'Ressources humaines', 'OK', ('Compte suspendu par %s — %s'):format(ctx.name, motif))
        local x = ESX.GetPlayerFromIdentifier(row.identifier)
        if x then TriggerClientEvent('shado_pv:forceLogout', x.source, 'Votre accès à la tablette a été suspendu.') end
    end
    return { account = accountView(MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { row.identifier })) }
end)

register('t_rhNewCard', function(ctx, p)
    local row, err = target(ctx, p)
    if not row then return fail(err) end
    ensureAccount(row.identifier, nameOf(row))
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `card_no` = ? WHERE `identifier` = ?', { cardNumber(), row.identifier })
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('Nouvelle carte professionnelle émise par %s'):format(ctx.name))
    local acc = MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { row.identifier })
    return { account = accountView(acc), cardNo = acc.card_no }
end)

register('t_rhCloseSession', function(ctx, p)
    local row, err = target(ctx, p)
    if not row then return fail(err) end
    MySQL.update.await('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { row.identifier })
    logEntry(row.identifier, 'Ressources humaines', 'OK', ('Session fermée par %s'):format(ctx.name))
    local x = ESX.GetPlayerFromIdentifier(row.identifier)
    if x then TriggerClientEvent('shado_pv:forceLogout', x.source, 'Votre session a été fermée par votre hiérarchie.') end
    return { account = accountView(MySQL.single.await('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { row.identifier })) }
end)

register('t_rhDismissReset', function(ctx, p)
    local row, err = target(ctx, p)
    if not row then return fail(err) end
    MySQL.update.await("UPDATE `shado_pv_accounts` SET `reset_at` = NULL, `reset_msg` = '' WHERE `identifier` = ?", { row.identifier })
    return { ok = true }
end)
