local C = ConfigUrssaf
local T = Config.Tablette or {}
local RH = T.rh or {}
local sessions, lastReminder, actions = {}, {}, {}

local function fail(m) return { error = m } end
local function ok(t) t = t or {} t.ok = true return t end
local function int(v) return math.floor(tonumber(v) or 0) end
local function text(v, max) return PV.oneLine(tostring(v or ''), max) end
local function eur(n) return ('%d €'):format(int(n)) end
local function q(sql, args) return MySQL.query.await(sql, args or {}) or {} end
local function one(sql, args) return MySQL.single.await(sql, args or {}) end
local function val(sql, args) return MySQL.scalar.await(sql, args or {}) end
local function run(sql, args) return MySQL.update.await(sql, args or {}) end
local function add(sql, args) return MySQL.insert.await(sql, args or {}) end

local URSSAF_ONLY = {}
for name in ('people file flag note bill discount penalty levy levyAll bills planCreate plans planAct companies contribute controls control controlOpen controlClose remind print stats'):gmatch('%a+') do
    URSSAF_ONLY[name] = true
end
URSSAF_ONLY.billCompany = true
URSSAF_ONLY.companyList = true
URSSAF_ONLY.companyLog = true

local function serviceOf(identifier)
    return val('SELECT `service` FROM `shado_pref_service` WHERE `identifier` = ?', { identifier }) or C.ServiceParDefaut or 'prefecture'
end

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pref_service` (`identifier` VARCHAR(100) NOT NULL, `service` VARCHAR(12) NOT NULL,
        PRIMARY KEY (`identifier`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local tables = {
        [[`shado_urssaf_log` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `identifier` VARCHAR(100) NOT NULL, `kind` VARCHAR(20) NOT NULL,
            `text` VARCHAR(255) NOT NULL, `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL, `seen` TINYINT NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`), KEY `idx_ident` (`identifier`))]],
        [[`shado_urssaf_pay` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `identifier` VARCHAR(100) NOT NULL, `amount` BIGINT NOT NULL,
            `label` VARCHAR(160) NOT NULL, `kind` VARCHAR(20) NOT NULL, `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`), KEY `idx_at` (`at`), KEY `idx_ident` (`identifier`, `kind`))]],
        [[`shado_urssaf_plans` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `identifier` VARCHAR(100) NOT NULL, `bill_id` INT NOT NULL,
            `label` VARCHAR(160) NOT NULL, `total` BIGINT NOT NULL, `part` BIGINT NOT NULL, `remaining` INT NOT NULL, `every_h` INT NOT NULL,
            `next_at` INT UNSIGNED NOT NULL, `fails` INT NOT NULL DEFAULT 0, `state` VARCHAR(10) NOT NULL DEFAULT 'actif',
            `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`id`), KEY `idx_state` (`state`, `next_at`))]],
        [[`shado_urssaf_controls` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `kind` VARCHAR(12) NOT NULL, `target` VARCHAR(100) NOT NULL,
            `label` VARCHAR(120) NOT NULL, `motif` VARCHAR(200) NOT NULL, `state` VARCHAR(8) NOT NULL DEFAULT 'ouvert',
            `conclusion` VARCHAR(250) NOT NULL DEFAULT '', `amount` BIGINT NOT NULL DEFAULT 0, `agent` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL, `closed_at` INT UNSIGNED NULL, PRIMARY KEY (`id`), KEY `idx_state` (`state`))]],
        [[`shado_urssaf_notes` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `scope` VARCHAR(10) NOT NULL, `ref` VARCHAR(100) NOT NULL,
            `text` VARCHAR(250) NOT NULL, `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`id`), KEY `idx_ref` (`scope`, `ref`))]],
        [[`shado_urssaf_flags` (`identifier` VARCHAR(100) NOT NULL, `status` VARCHAR(16) NOT NULL, `agent` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`identifier`))]],
        [[`shado_urssaf_news` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `title` VARCHAR(80) NOT NULL, `body` VARCHAR(1500) NOT NULL,
            `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`id`))]],
        [[`shado_urssaf_reads` (`news_id` INT UNSIGNED NOT NULL, `identifier` VARCHAR(100) NOT NULL, `name` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`news_id`, `identifier`))]],
        [[`shado_urssaf_items` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `type` VARCHAR(10) NOT NULL, `title` VARCHAR(90) NOT NULL,
            `detail` VARCHAR(250) NOT NULL DEFAULT '', `due` VARCHAR(70) NOT NULL DEFAULT '', `done` TINYINT NOT NULL DEFAULT 0,
            `agent` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL, PRIMARY KEY (`id`), KEY `idx_type` (`type`, `done`))]],
    }
    for _, t in ipairs(tables) do
        MySQL.query.await(('CREATE TABLE IF NOT EXISTS %s %s'):format(t, opts))
    end
    local added = run('INSERT INTO `addon_account` (`name`,`label`,`shared`) SELECT ?, ?, 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `addon_account` WHERE `name` = ?)',
        { C.Societe, 'Préfecture', C.Societe })
    if added and added > 0 then
        print('^3[urssaf] compte ' .. C.Societe .. ' créé : redémarre le serveur une fois pour que esx_addonaccount le charge.^7')
    end
end)

local function log(identifier, kind, msg, agent, seen)
    ShadoLog('URSSAF · ' .. tostring(kind), ('%s\nDossier : %s\nAgent : %s'):format(tostring(msg), tostring(identifier), tostring(agent or '-')), nil, 'prefecture')
    add('INSERT INTO `shado_urssaf_log` (`identifier`,`kind`,`text`,`agent`,`at`,`seen`) VALUES (?,?,?,?,?,?)',
        { identifier, kind, text(msg, 240), agent, os.time(), seen and 1 or 0 })
end

local function payment(identifier, amount, label, kind, agent)
    add('INSERT INTO `shado_urssaf_pay` (`identifier`,`amount`,`label`,`kind`,`agent`,`at`) VALUES (?,?,?,?,?,?)',
        { identifier, amount, text(label, 150), kind, agent, os.time() })
end

local function notify(identifier, msg, title)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if not x then return false end
    LBP.notify(x.source, title or 'URSSAF', msg)
    TriggerClientEvent('ox_lib:notify', x.source, { title = title or 'URSSAF', description = msg, type = 'inform', duration = 10000 })
    return true
end

local function fullName(first, last) return (('%s %s'):format(first or '', last or '')):gsub('^%s+', ''):gsub('%s+$', '') end

local function person(identifier)
    return one('SELECT `identifier`,`firstname`,`lastname`,`job`,`job_grade` FROM `users` WHERE `identifier` = ?', { identifier })
end

local function named(list, key, field)
    local ids, seen, map = {}, {}, {}
    for _, r in ipairs(list) do
        if not seen[r[key]] then seen[r[key]] = true ids[#ids + 1] = r[key] end
    end
    if #ids > 0 then
        for _, u in ipairs(q('SELECT `identifier`,`firstname`,`lastname` FROM `users` WHERE `identifier` IN (?)', { ids })) do
            map[u.identifier] = fullName(u.firstname, u.lastname)
        end
    end
    for _, r in ipairs(list) do
        local job = tostring(r[key]):match('^job:(.+)$')
        r[field] = job and (val('SELECT `label` FROM `jobs` WHERE `name` = ?', { job }) or job) or map[r[key]] or 'Inconnu'
    end
    return list
end

local function sharedAccount(name)
    local done, settled = promise.new(), false
    local function finish(a)
        if settled then return end
        settled = true
        done:resolve(a or false)
    end
    TriggerEvent('esx_addonaccount:getSharedAccount', name, finish)
    if not settled then
        SetTimeout(2000, function()
            if settled then return end
            print(('^3[urssaf] compte %s sans réponse : vérifiez que esx_addonaccount est démarré.^7'):format(name))
            finish(false)
        end)
    end
    local account = Citizen.Await(done)
    return account or nil
end

local BANK = "CAST(JSON_UNQUOTE(JSON_EXTRACT(`accounts`, '$.bank')) AS SIGNED)"

local function bank(identifier, delta)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then
        if delta < 0 then
            if not C.DecouvertAutorise and x.getAccount('bank').money < -delta then return false end
            x.removeAccountMoney('bank', -delta)
        else
            x.addAccountMoney('bank', delta)
        end
        return true
    end
    local guard = (C.DecouvertAutorise or delta >= 0) and '' or (' AND %s + %d >= 0'):format(BANK, math.floor(delta))
    return run(("UPDATE `users` SET `accounts` = JSON_SET(`accounts`, '$.bank', %s + ?) WHERE `identifier` = ?"):format(BANK) .. guard,
        { delta, identifier }) == 1
end

-- Débiteur d'une facture : une personne, ou une entreprise (« job:nom »).
local function debit(identifier, amount)
    local job = identifier:match('^job:(.+)$')
    if not job then return bank(identifier, -amount) end
    local acc = sharedAccount('society_' .. job)
    if not acc or (not C.DecouvertAutorise and acc.money < amount) then return false end
    acc.removeMoney(amount)
    return true
end

local function pay(billId, amount, agent, kind)
    local b = one('SELECT * FROM `billing` WHERE `id` = ?', { billId })
    if not b then return nil, 'Facture déjà réglée.', true end
    local due = int(b.amount)
    amount = amount and math.min(int(amount), due) or due
    if amount < 1 then return nil, 'Montant invalide.' end
    local society
    if b.target_type == 'society' then
        society = sharedAccount(b.target)
        if not society then return nil, 'Compte société introuvable : ' .. tostring(b.target) end
    end
    local taken
    if amount == due then
        taken = run('DELETE FROM `billing` WHERE `id` = ? AND `amount` = ?', { b.id, b.amount })
    else
        taken = run('UPDATE `billing` SET `amount` = `amount` - ? WHERE `id` = ? AND `amount` = ?', { amount, b.id, b.amount })
    end
    if taken ~= 1 then return nil, 'La facture a changé, réessaie.' end
    if not debit(b.identifier, amount) then
        if amount == due then
            add('INSERT INTO `billing` (`id`,`identifier`,`sender`,`target_type`,`target`,`label`,`amount`) VALUES (?,?,?,?,?,?,?)',
                { b.id, b.identifier, b.sender, b.target_type, b.target, b.label, b.amount })
        else
            run('UPDATE `billing` SET `amount` = `amount` + ? WHERE `id` = ?', { amount, b.id })
        end
        return nil, 'Prélèvement impossible (solde insuffisant ou compte introuvable).'
    end
    if society then society.addMoney(amount) else bank(b.target, amount) end
    payment(b.identifier, amount, b.label, kind, agent)
    local seen = notify(b.identifier, ('Prélèvement de %s : %s'):format(eur(amount), b.label))
    log(b.identifier, kind, ('%s : %s'):format(b.label, eur(amount)), agent, seen)
    return amount
end

-- Une facture d'entreprise est mise au nom du patron : il la paie de sa poche.
local function bossBill(identifier, label)
    local job = identifier:match('^job:(.+)$')
    if not job then return identifier, label end
    local boss = val("SELECT u.`identifier` FROM `users` u JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade` WHERE u.`job` = ? AND g.`name` = 'boss' LIMIT 1", { job })
    if not boss then return identifier, label end
    local name = val('SELECT `label` FROM `jobs` WHERE `name` = ?', { job }) or job
    return boss, ('%s : %s'):format(name, label)
end

-- Anciennes factures « job:nom » encore impayées.
MySQL.ready(function()
    for _, b in ipairs(q("SELECT `id`,`identifier`,`label` FROM `billing` WHERE `identifier` LIKE 'job:%'") or {}) do
        local identifier, label = bossBill(b.identifier, b.label)
        if identifier ~= b.identifier then run('UPDATE `billing` SET `identifier` = ?, `label` = ? WHERE `id` = ?', { identifier, label, b.id }) end
    end
end)

local function createBill(identifier, sender, label, amount)
    identifier, label = bossBill(identifier, label)
    add('INSERT INTO `billing` (`identifier`,`sender`,`target_type`,`target`,`label`,`amount`) VALUES (?,?,?,?,?,?)',
        { identifier, sender, 'society', C.Societe, label, amount })
    local seen = notify(identifier, ('Nouvelle facture : %s (%s). Payez-la depuis votre menu de factures.'):format(label, eur(amount)))
    log(identifier, 'facture', ('%s : %s'):format(label, eur(amount)), 'URSSAF', seen)
end

local function hashOf(salt, password) return val('SELECT SHA2(CONCAT(?, ?), 256)', { salt, password }) end

local function random(alphabet, n)
    local out = {}
    for i = 1, n do
        local k = math.random(1, #alphabet)
        out[i] = alphabet:sub(k, k)
    end
    return table.concat(out)
end

local function account(identifier, name)
    local a = one('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { identifier })
    if a then return a end
    local base = tostring(name or ''):lower():gsub('[^%w]+', '.'):gsub('^%.+', ''):gsub('%.+$', '')
    if base == '' then base = 'agent' end
    local login, n = base, 1
    while val('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ?', { login }) do
        n = n + 1
        login = ('%s.%d'):format(base, n)
    end
    run('INSERT IGNORE INTO `shado_pv_accounts` (`identifier`, `login`, `card_no`) VALUES (?, ?, ?)', { identifier, login, random('0123456789', 8) })
    return one('SELECT * FROM `shado_pv_accounts` WHERE `identifier` = ?', { identifier })
end

local function matricule(identifier) return PV.matriculeFor(identifier, 'PREF') end

local function hasCard(src)
    if not RH.cardItem then return true end
    local done, count = pcall(function() return exports.ox_inventory:Search(src, 'count', RH.cardItem) end)
    return done and (tonumber(count) or 0) > 0
end

local function validPassword(new)
    local min = RH.minPassword or 6
    if #new < min then return ('Le mot de passe doit comporter au moins %d caractères.'):format(min) end
    if #new > 64 then return 'Mot de passe trop long (64 caractères maximum).' end
end

local function validLogin(identifier, value)
    local login = tostring(value or ''):lower():gsub('%s+', '')
    if #login < 3 or #login > 24 or not login:match('^[%w%._%-]+$') then return nil, 'Identifiant : 3 à 24 caractères (lettres, chiffres, point, tiret).' end
    if val('SELECT 1 FROM `shado_pv_accounts` WHERE `login` = ? AND `identifier` <> ?', { login, identifier }) then return nil, 'Cet identifiant est déjà pris.' end
    return login
end

local function setPassword(identifier, new)
    local salt = random('0123456789abcdef', 16)
    run('UPDATE `shado_pv_accounts` SET `pass_salt` = ?, `pass_hash` = ?, `temp` = 0, `fails` = 0, `locked_until` = 0 WHERE `identifier` = ?',
        { salt, hashOf(salt, new), identifier })
end

local function action(name, opts, fn) actions[name] = { fn = fn, opts = opts or {} } end
-- Relance, prélèvement et échéancier, repris tels quels par la justice (recouvrement.lua).
function PV.prefAction(name, u, p) return actions[name].fn(u, p) end
local PUBLIC = { public = true }
local CHEF = { chef = true }

local function onDuty(identifier)
    return one('SELECT `start_at` FROM `shado_pv_duty` WHERE `identifier` = ? AND `job` = ? AND `end_at` IS NULL ORDER BY `id` DESC LIMIT 1', { identifier, C.Job })
end

action('init', PUBLIC, function(u)
    local a = account(u.id, u.name)
    local profile = PV.profileGet and PV.profileGet(u.id) or nil
    return {
        login = a.login, hasPassword = a.pass_hash ~= nil, cardNo = a.card_no,
        name = u.name, grade = u.gradeLabel, matricule = matricule(u.id), photo = profile and profile.photo or nil,
        chef = u.chef, urssaf = u.urssaf, pref = u.pref, service = u.service,
        canBill = u.boss or u.grade >= C.GradeFacture, canLevy = u.boss or u.grade >= C.GradePrelevement, canDiscount = u.boss or u.grade >= C.GradeRemise,
        rate = C.TauxCotisation, penalty = C.Majoration, maxParts = C.MaxEcheances,
    }
end)

action('login', PUBLIC, function(u, p)
    if not PV.rate('login:' .. u.src, RH.loginRateMax or 8, 60) then return fail('Trop de tentatives : patientez une minute.') end
    local a = account(u.id, u.name)
    if a.status == 'suspended' then return fail('Votre accès à la tablette est suspendu.') end
    local t = os.time()
    if p.method == 'password' then
        if a.locked_until > t then return fail(('Compte verrouillé jusqu\'à %s.'):format(os.date('%H:%M', a.locked_until))) end
        if not a.pass_hash then return fail('Aucun mot de passe défini : utilisez votre carte pour le créer.') end
        local typed = tostring(p.login or ''):lower():gsub('%s+', '')
        if (typed ~= a.login:lower() and typed ~= matricule(u.id):lower()) or hashOf(a.pass_salt, tostring(p.password or '')) ~= a.pass_hash then
            local n, max = a.fails + 1, RH.maxFails or 5
            if n >= max then
                run('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = ? WHERE `identifier` = ?', { t + (RH.lockMinutes or 5) * 60, u.id })
                return fail(('Trop de tentatives : compte verrouillé %d minutes.'):format(RH.lockMinutes or 5))
            end
            run('UPDATE `shado_pv_accounts` SET `fails` = ? WHERE `identifier` = ?', { n, u.id })
            return fail(('Identifiant ou mot de passe incorrect (%d/%d).'):format(n, max))
        end
    else
        if RH.passwordRequired and a.pass_hash then return fail('Ce compte exige son mot de passe.') end
        if not hasCard(u.src) then return fail('Carte professionnelle introuvable sur vous.') end
    end
    run('UPDATE `shado_pv_accounts` SET `fails` = 0, `locked_until` = 0, `session_open` = 1, `last_login` = ? WHERE `identifier` = ?', { t, u.id })
    local must = a.temp == 1 or (RH.passwordRequired == true and not a.pass_hash)
    sessions[u.src] = { id = u.id, must = must }
    log(u.id, 'connexion', p.method == 'password' and 'Identifiant et mot de passe' or 'Carte professionnelle', u.name, true)
    return ok({ mustChange = must })
end)

action('setup', PUBLIC, function(u, p)
    if not PV.rate('login:' .. u.src, RH.loginRateMax or 8, 60) then return fail('Trop de tentatives : patientez une minute.') end
    local a = account(u.id, u.name)
    if a.status == 'suspended' then return fail('Votre accès à la tablette est suspendu.') end
    if a.pass_hash then return fail('Ce compte est déjà configuré.') end
    if not hasCard(u.src) then return fail('Carte professionnelle introuvable sur vous.') end
    local login, err = validLogin(u.id, p.login)
    if not login then return fail(err) end
    local new = tostring(p.new or '')
    local bad = validPassword(new)
    if bad then return fail(bad) end
    run('UPDATE `shado_pv_accounts` SET `login` = ?, `last_login` = ? WHERE `identifier` = ?', { login, os.time(), u.id })
    setPassword(u.id, new)
    sessions[u.src] = { id = u.id }
    return ok({ login = login })
end)

action('forgot', PUBLIC, function(u, p)
    local a = account(u.id, u.name)
    if a.reset_at and os.time() - a.reset_at < (RH.resetCooldown or 600) then return fail('Une demande est déjà en cours.') end
    run('UPDATE `shado_pv_accounts` SET `reset_at` = ?, `reset_msg` = ? WHERE `identifier` = ?', { os.time(), text(p.message, 190), u.id })
    return ok({ msg = 'Demande transmise à la hiérarchie.' })
end)

action('logout', PUBLIC, function(u)
    sessions[u.src] = nil
    run('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { u.id })
    return ok()
end)

action('password', nil, function(u, p)
    local a = account(u.id, u.name)
    local new = tostring(p.new or '')
    local bad = validPassword(new)
    if bad then return fail(bad) end
    local s = sessions[u.src]
    if a.pass_hash and not s.must and hashOf(a.pass_salt, tostring(p.old or '')) ~= a.pass_hash then return fail('Mot de passe actuel incorrect.') end
    setPassword(u.id, new)
    s.must = false
    return ok({ msg = 'Mot de passe enregistré.' })
end)

action('rename', nil, function(u, p)
    local a = account(u.id, u.name)
    if not a.pass_hash or hashOf(a.pass_salt, tostring(p.password or '')) ~= a.pass_hash then return fail('Mot de passe incorrect.') end
    local login, err = validLogin(u.id, p.login)
    if not login then return fail(err) end
    run('UPDATE `shado_pv_accounts` SET `login` = ? WHERE `identifier` = ?', { login, u.id })
    return ok({ login = login, msg = 'Identifiant modifié.' })
end)

local function collectedSince(from)
    return int(val('SELECT COALESCE(SUM(`amount`),0) FROM `shado_urssaf_pay` WHERE `at` >= ?', { from }))
end

local function midnight()
    local d = os.date('*t')
    return os.time({ year = d.year, month = d.month, day = d.day, hour = 0 })
end

action('home', nil, function(u)
    local due = one('SELECT COALESCE(SUM(`amount`),0) total, COUNT(*) n, COUNT(DISTINCT `identifier`) people FROM `billing`')
    local duty = onDuty(u.id)
    if not u.urssaf then
        due = { total = 0, n = 0, people = 0 }
    end
    return {
        due = int(due.total), bills = int(due.n), debtors = int(due.people),
        today = u.urssaf and collectedSince(midnight()) or 0, week = u.urssaf and collectedSince(os.time() - 7 * 86400) or 0,
        plans = int(val("SELECT COUNT(*) FROM `shado_urssaf_plans` WHERE `state` = 'actif'")),
        controls = int(val("SELECT COUNT(*) FROM `shado_urssaf_controls` WHERE `state` = 'ouvert'")),
        unread = int(val('SELECT COUNT(*) FROM `shado_urssaf_news` n WHERE NOT EXISTS (SELECT 1 FROM `shado_urssaf_reads` r WHERE r.`news_id` = n.`id` AND r.`identifier` = ?)', { u.id })),
        onDuty = int(val('SELECT COUNT(*) FROM `shado_pv_duty` WHERE `job` = ? AND `end_at` IS NULL', { C.Job })),
        since = duty and duty.start_at or nil,
    }
end)

action('people', nil, function(_, p)
    local search = tostring(p.q or ''):sub(1, 50)
    local totals, ids = {}, {}
    for _, r in ipairs(q('SELECT `identifier`, COUNT(*) n, SUM(`amount`) total FROM `billing` GROUP BY `identifier`')) do
        totals[r.identifier] = { n = int(r.n), total = int(r.total) }
        ids[#ids + 1] = r.identifier
    end
    local flags = {}
    for _, r in ipairs(q('SELECT `identifier`,`status` FROM `shado_urssaf_flags`')) do flags[r.identifier] = r.status end
    local sql, args = 'SELECT `identifier`,`firstname`,`lastname` FROM `users`', {}
    local nom, prenom = text(p.nom, 50), text(p.prenom, 50)
    if nom ~= '' or prenom ~= '' then
        sql = sql .. ' WHERE `lastname` LIKE ? AND `firstname` LIKE ?'
        args = { nom .. '%', prenom .. '%' }
    elseif search ~= '' then
        sql = sql .. " WHERE CONCAT_WS(' ',`firstname`,`lastname`) LIKE ? OR CONCAT_WS(' ',`lastname`,`firstname`) LIKE ?"
        args = { '%' .. search .. '%', '%' .. search .. '%' }
    elseif p.debtors then
        if #ids == 0 then return { list = {} } end
        sql = sql .. ' WHERE `identifier` IN (?)'
        args = { ids }
    end
    local list = {}
    for _, r in ipairs(q(sql .. ' LIMIT 200', args)) do
        local t = totals[r.identifier]
        if t or not p.debtors or nom ~= '' or prenom ~= '' then
            list[#list + 1] = { id = r.identifier, name = fullName(r.firstname, r.lastname), n = t and t.n or 0, total = t and t.total or 0, flag = flags[r.identifier] }
        end
    end
    table.sort(list, function(a, b) if a.total ~= b.total then return a.total > b.total end return a.name < b.name end)
    return { list = list }
end)

local function section(cfg, identifier, cols)
    if not cfg then return nil end
    local done, rows = pcall(MySQL.query.await, ('SELECT %s FROM `%s` WHERE `%s` = ?'):format(cols, cfg.table, cfg.owner), { identifier })
    if not done then return { missing = true } end
    return { rows = rows or {} }
end

action('file', nil, function(_, p)
    local r = person(p.id)
    if not r then return fail('Personne introuvable.') end
    local V, L = C.Vehicules, C.Logements
    local veh = section(V, r.identifier, V and ('`%s` plate, `%s` props'):format(V.plate, V.props))
    if veh and veh.rows then
        for _, v in ipairs(veh.rows) do
            local done, props = pcall(json.decode, v.props or '')
            v.model = done and type(props) == 'table' and props.model or nil
            v.props = nil
        end
    end
    local flag = one('SELECT `status` FROM `shado_urssaf_flags` WHERE `identifier` = ?', { r.identifier })
    return {
        id = r.identifier, name = fullName(r.firstname, r.lastname), job = val('SELECT `label` FROM `jobs` WHERE `name` = ?', { r.job }) or r.job,
        flag = flag and flag.status or 'normal',
        paid = int(val('SELECT COALESCE(SUM(`amount`),0) FROM `shado_urssaf_pay` WHERE `identifier` = ?', { r.identifier })),
        bills = q('SELECT `id`,`label`,`amount` FROM `billing` WHERE `identifier` = ? ORDER BY `id` DESC', { r.identifier }),
        vehicles = veh,
        homes = section(L, r.identifier, L and ('`%s` label'):format(L.label)),
        notes = q("SELECT `text`,`agent`,`at` FROM `shado_urssaf_notes` WHERE `scope` = 'personne' AND `ref` = ? ORDER BY `id` DESC LIMIT 20", { r.identifier }),
        history = q("SELECT `kind`,`text`,`agent`,`at` FROM `shado_urssaf_log` WHERE `identifier` = ? AND `kind` <> 'connexion' ORDER BY `id` DESC LIMIT 25", { r.identifier }),
    }
end)

local FLAGS = { normal = true, surveillance = true, contentieux = true }
action('flag', nil, function(u, p)
    local r = person(p.id)
    if not r or not FLAGS[p.status] then return fail('Demande invalide.') end
    run('REPLACE INTO `shado_urssaf_flags` (`identifier`,`status`,`agent`,`at`) VALUES (?,?,?,?)', { r.identifier, p.status, u.name, os.time() })
    log(r.identifier, 'statut', 'Dossier classé : ' .. p.status, u.name, true)
    return ok({ msg = 'Statut mis à jour.' })
end)

action('note', nil, function(u, p)
    local scope = p.scope == 'controle' and 'controle' or 'personne'
    local msg = text(p.text, 240)
    if msg == '' or tostring(p.ref or '') == '' then return fail('Observation vide.') end
    add('INSERT INTO `shado_urssaf_notes` (`scope`,`ref`,`text`,`agent`,`at`) VALUES (?,?,?,?,?)', { scope, tostring(p.ref):sub(1, 100), msg, u.name, os.time() })
    return ok({ msg = 'Observation ajoutée.' })
end)

action('remind', nil, function(u, p)
    local r = person(p.id)
    if not r then return fail('Personne introuvable.') end
    if os.time() - (lastReminder[r.identifier] or 0) < 300 then return fail('Une relance a déjà été envoyée il y a moins de 5 minutes.') end
    local total = int(val('SELECT SUM(`amount`) FROM `billing` WHERE `identifier` = ?', { r.identifier }))
    if total <= 0 then return fail('Aucun impayé.') end
    lastReminder[r.identifier] = os.time()
    local msg = ('Relance : vous avez %s de factures impayées. Payez-les depuis votre menu de factures.'):format(eur(total))
    local seen = notify(r.identifier, msg, u.title)
    log(r.identifier, 'relance', msg, u.name, seen)
    return ok({ msg = seen and 'Relance envoyée.' or 'Relance enregistrée, elle sera reçue à sa connexion.' })
end)

action('bill', { grade = C.GradeFacture }, function(u, p)
    local r = person(p.id)
    if not r then return fail('Personne introuvable.') end
    local amount, label = int(p.amount), text(p.label, 90)
    if label == '' then return fail('Indiquez un motif.') end
    if amount < 1 or amount > C.MontantMax then return fail('Montant invalide.') end
    createBill(r.identifier, u.id, label, amount)
    return ok({ msg = 'Facture créée.' })
end)

local function ownBill(id)
    return one('SELECT * FROM `billing` WHERE `id` = ? AND `target` = ?', { int(id), C.Societe })
end

action('discount', { grade = C.GradeRemise }, function(u, p)
    local b = ownBill(p.bill)
    if not b then return fail('Seules les factures URSSAF peuvent être remisées.') end
    local percent = int(p.percent)
    if percent < 1 or percent > 100 then return fail('Remise entre 1 et 100 %.') end
    local rest = int(b.amount) - math.floor(int(b.amount) * percent / 100)
    local changed = rest < 1 and run('DELETE FROM `billing` WHERE `id` = ?', { b.id }) or run('UPDATE `billing` SET `amount` = ? WHERE `id` = ?', { rest, b.id })
    if changed ~= 1 then return fail('Facture déjà réglée.') end
    log(b.identifier, 'remise', ('%s : remise de %d %%'):format(b.label, percent), u.name, notify(b.identifier, ('Remise de %d %% sur : %s'):format(percent, b.label)))
    return ok({ msg = rest < 1 and 'Facture annulée.' or 'Remise appliquée.' })
end)

action('penalty', { grade = C.GradePrelevement }, function(u, p)
    local b = one('SELECT * FROM `billing` WHERE `id` = ?', { int(p.bill) })
    if not b then return fail('Facture déjà réglée.') end
    local label = text('Majoration : ' .. b.label, 90)
    if val('SELECT 1 FROM `billing` WHERE `identifier` = ? AND `label` = ?', { b.identifier, label }) then return fail('Une majoration existe déjà sur cette facture.') end
    local extra = math.max(1, math.floor(int(b.amount) * C.Majoration / 100))
    createBill(b.identifier, u.id, label, extra)
    return ok({ msg = 'Majoration de ' .. eur(extra) .. ' ajoutée.' })
end)

action('levy', { grade = C.GradePrelevement }, function(u, p)
    local paid, err = pay(int(p.bill), nil, u.name, 'prélèvement')
    if not paid then return fail(err) end
    return ok({ msg = eur(paid) .. ' prélevés.' })
end)

action('levyAll', { grade = C.GradePrelevement }, function(u, p)
    local sum, missed = 0, 0
    for _, b in ipairs(q('SELECT `id` FROM `billing` WHERE `identifier` = ? ORDER BY `id`', { tostring(p.id or '') })) do
        local paid = pay(b.id, nil, u.name, 'prélèvement')
        if paid then sum = sum + paid else missed = missed + 1 end
    end
    if sum == 0 then return fail('Rien n\'a pu être prélevé.') end
    return ok({ msg = missed > 0 and ('%s prélevés, %d facture(s) restante(s).'):format(eur(sum), missed) or (eur(sum) .. ' prélevés.') })
end)

action('bills', nil, function()
    return { list = named(q('SELECT `id`,`label`,`amount`,`identifier` person,`target` FROM `billing` ORDER BY `amount` DESC LIMIT 200'), 'person', 'name') }
end)

action('planCreate', { grade = C.GradePrelevement }, function(u, p)
    local b = one('SELECT * FROM `billing` WHERE `id` = ?', { int(p.bill) })
    if not b then return fail('Facture déjà réglée.') end
    local parts, every, total = int(p.parts), int(p.hours), int(b.amount)
    if parts < 2 or parts > C.MaxEcheances then return fail(('Entre 2 et %d échéances.'):format(C.MaxEcheances)) end
    if every < 1 or every > 720 then return fail('Intervalle entre 1 et 720 heures.') end
    if total < parts then return fail('Montant trop faible pour ce découpage.') end
    if val("SELECT 1 FROM `shado_urssaf_plans` WHERE `bill_id` = ? AND `state` IN ('actif','suspendu')", { b.id }) then return fail('Un échéancier existe déjà pour cette facture.') end
    local part = math.floor(total / parts)
    add('INSERT INTO `shado_urssaf_plans` (`identifier`,`bill_id`,`label`,`total`,`part`,`remaining`,`every_h`,`next_at`,`agent`,`at`) VALUES (?,?,?,?,?,?,?,?,?,?)',
        { b.identifier, b.id, text(b.label, 150), total, part, parts, every, os.time() + every * 3600, u.name, os.time() })
    log(b.identifier, 'échéancier', ('%s : %d × %s'):format(b.label, parts, eur(part)), u.name,
        notify(b.identifier, ('Échéancier accordé : %d prélèvements de %s, toutes les %d h.'):format(parts, eur(part), every), u.title))
    return ok({ msg = 'Échéancier créé.' })
end)

action('plans', nil, function()
    return { list = named(q("SELECT *, (SELECT `amount` FROM `billing` WHERE `billing`.`id` = `shado_urssaf_plans`.`bill_id`) `due` FROM `shado_urssaf_plans` ORDER BY FIELD(`state`,'actif','suspendu','termine','annule'), `next_at` LIMIT 100"), 'identifier', 'name') }
end)

local function processPlan(plan)
    local amount = plan.remaining > 1 and int(plan.part) or nil
    local paid, _, gone = pay(plan.bill_id, amount, plan.agent, 'échéance')
    if gone then
        run("UPDATE `shado_urssaf_plans` SET `state` = 'termine', `remaining` = 0 WHERE `id` = ?", { plan.id })
    elseif paid then
        local left = plan.remaining - 1
        run('UPDATE `shado_urssaf_plans` SET `remaining` = ?, `fails` = 0, `state` = ? WHERE `id` = ?', { left, left > 0 and 'actif' or 'termine', plan.id })
        local due = int(val('SELECT `amount` FROM `billing` WHERE `id` = ?', { plan.bill_id }))
        notify(plan.identifier, ('Échéancier : %s prélevés sur %s, reste %s.'):format(eur(int(plan.total) - due), eur(plan.total), eur(due)))
    else
        local fails = plan.fails + 1
        run('UPDATE `shado_urssaf_plans` SET `fails` = ?, `state` = ? WHERE `id` = ?', { fails, fails >= 3 and 'suspendu' or 'actif', plan.id })
    end
    return paid
end

action('planAct', { grade = C.GradePrelevement }, function(_, p)
    local plan = one('SELECT * FROM `shado_urssaf_plans` WHERE `id` = ?', { int(p.id) })
    if not plan or (plan.state ~= 'actif' and plan.state ~= 'suspendu') then return fail('Échéancier terminé.') end
    if p.act == 'cancel' then
        run("UPDATE `shado_urssaf_plans` SET `state` = 'annule' WHERE `id` = ?", { plan.id })
        return ok({ msg = 'Échéancier annulé.' })
    end
    if p.act == 'resume' then
        run("UPDATE `shado_urssaf_plans` SET `state` = 'actif', `fails` = 0, `next_at` = ? WHERE `id` = ?", { os.time() + plan.every_h * 3600, plan.id })
        return ok({ msg = 'Échéancier relancé.' })
    end
    run('UPDATE `shado_urssaf_plans` SET `next_at` = ? WHERE `id` = ?', { os.time() + plan.every_h * 3600, plan.id })
    if not processPlan(plan) then return fail('Échéance non prélevée (solde insuffisant ?).') end
    return ok({ msg = 'Échéance prélevée.' })
end)

CreateThread(function()
    while true do
        Wait(60000)
        local done, err = pcall(function()
            for _, plan in ipairs(q("SELECT * FROM `shado_urssaf_plans` WHERE `state` = 'actif' AND `next_at` <= ? LIMIT 25", { os.time() })) do
                run('UPDATE `shado_urssaf_plans` SET `next_at` = ? WHERE `id` = ?', { os.time() + plan.every_h * 3600, plan.id })
                processPlan(plan)
            end
        end)
        if not done then print('^1[urssaf] échéanciers : ' .. tostring(err) .. '^7') end
    end
end)

local function excluded(job)
    for _, j in ipairs(C.JobsExclus or {}) do if j == job then return true end end
    return false
end

local function company(job)
    local row = one([[SELECT COUNT(*) n, COALESCE(SUM(g.`salary`),0) mass FROM `users` u
        LEFT JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade` WHERE u.`job` = ?]], { job })
    local last = val("SELECT MAX(`at`) FROM `shado_urssaf_pay` WHERE `identifier` = ? AND `kind` = 'cotisation'", { 'job:' .. job })
    local mass = int(row.mass)
    return { job = job, staff = int(row.n), mass = mass, due = math.floor(mass * C.TauxCotisation / 100), last = last,
        ready = not last or os.time() - int(last) >= C.DelaiCotisationHeures * 3600 }
end

action('companyList', nil, function()
    local list = {}
    for _, j in ipairs(q('SELECT `name`,`label` FROM `jobs` ORDER BY `label`')) do
        if not excluded(j.name) then list[#list + 1] = { job = j.name, label = j.label } end
    end
    return { list = list }
end)

action('companies', nil, function()
    local staff, last, unpaid = {}, {}, {}
    for _, r in ipairs(q([[SELECT u.`job`, COUNT(*) n, COALESCE(SUM(g.`salary`),0) mass FROM `users` u
        LEFT JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade` GROUP BY u.`job`]])) do
        staff[r.job] = r
    end
    for _, r in ipairs(q("SELECT `identifier`, MAX(`at`) t FROM `shado_urssaf_pay` WHERE `kind` = 'cotisation' GROUP BY `identifier`")) do
        last[r.identifier] = r.t
    end
    for _, r in ipairs(q("SELECT `identifier`, SUM(`amount`) total FROM `billing` WHERE `identifier` LIKE 'job:%' GROUP BY `identifier`")) do
        unpaid[r.identifier] = int(r.total)
    end
    local hasAccounts = GetResourceState('esx_addonaccount') == 'started'
    local list = {}
    for _, j in ipairs(q('SELECT `name`,`label` FROM `jobs` ORDER BY `label`')) do
        if not excluded(j.name) then
            local row, key = staff[j.name], 'job:' .. j.name
            local mass = int(row and row.mass)
            local acc = nil
            if hasAccounts then
                local before = GetGameTimer()
                acc = sharedAccount('society_' .. j.name)
                if not acc and GetGameTimer() - before >= 1900 then hasAccounts = false end
            end
            list[#list + 1] = { job = j.name, label = j.label, staff = int(row and row.n), mass = mass,
                due = math.floor(mass * C.TauxCotisation / 100), last = last[key], unpaid = unpaid[key] or 0,
                balance = acc and int(acc.money) or nil,
                ready = not last[key] or os.time() - int(last[key]) >= C.DelaiCotisationHeures * 3600 }
        end
    end
    return { list = list }
end)

local function levyCompany(job, amount, label, kind, agent)
    local from, to = sharedAccount('society_' .. job), sharedAccount(C.Societe)
    if not from then return 'Cette entreprise n\'a pas de compte société.' end
    if not to then return 'Compte URSSAF non chargé, redémarrez le serveur.' end
    if not C.DecouvertAutorise and int(from.money) < amount then return 'Trésorerie insuffisante : ' .. eur(from.money) .. '.' end
    from.removeMoney(amount)
    to.addMoney(amount)
    payment('job:' .. job, amount, label, kind, agent)
    log('job:' .. job, kind, ('%s : %s'):format(label, eur(amount)), agent, true)
end

action('billCompany', { grade = C.GradeFacture }, function(u, p)
    local job = tostring(p.job or '')
    local name = not excluded(job) and val('SELECT `label` FROM `jobs` WHERE `name` = ?', { job })
    if not name then return fail('Entreprise introuvable.') end
    local amount, label = int(p.amount), text(p.label, 90)
    if label == '' then return fail('Indiquez un motif.') end
    if amount < 1 or amount > C.MontantMax then return fail('Montant invalide.') end
    createBill('job:' .. job, u.id, label, amount)
    return ok({ msg = 'Facture envoyée à ' .. name .. '.' })
end)

local busy = {}
action('contribute', { grade = C.GradePrelevement }, function(u, p)
    local job = tostring(p.job or '')
    if excluded(job) or busy[job] then return fail('Action impossible.') end
    busy[job] = true
    local done, res = pcall(function()
        local c = company(job)
        if c.due < 1 then return fail('Aucune cotisation à percevoir.') end
        if not c.ready then return fail(('Déjà cotisé : une fois toutes les %d h.'):format(C.DelaiCotisationHeures)) end
        local err = levyCompany(job, c.due, 'Cotisation ' .. job, 'cotisation', u.name)
        if err then return fail(err) end
        return ok({ msg = eur(c.due) .. ' de cotisation encaissés.' })
    end)
    busy[job] = nil
    if not done then error(res) end
    return res
end)

action('controls', nil, function()
    return { list = q("SELECT * FROM `shado_urssaf_controls` ORDER BY `state` = 'ouvert' DESC, `id` DESC LIMIT 80") }
end)

action('controlOpen', nil, function(u, p)
    local motif = text(p.motif, 190)
    if motif == '' then return fail('Indiquez le motif du contrôle.') end
    local kind, target, label = 'personne', tostring(p.target or ''), nil
    if p.kind == 'entreprise' then
        kind = 'entreprise'
        label = val('SELECT `label` FROM `jobs` WHERE `name` = ?', { target })
    else
        local r = person(target)
        label = r and fullName(r.firstname, r.lastname)
    end
    if not label then return fail('Cible introuvable.') end
    local id = add('INSERT INTO `shado_urssaf_controls` (`kind`,`target`,`label`,`motif`,`agent`,`at`) VALUES (?,?,?,?,?,?)', { kind, target, label, motif, u.name, os.time() })
    local ident = kind == 'personne' and target or ('job:' .. target)
    log(ident, 'contrôle', 'Contrôle ouvert : ' .. motif, u.name, kind ~= 'personne' or notify(target, 'Un contrôle URSSAF a été ouvert à votre encontre.'))
    return ok({ msg = 'Contrôle ouvert.', id = id })
end)

action('control', nil, function(_, p)
    local c = one('SELECT * FROM `shado_urssaf_controls` WHERE `id` = ?', { int(p.id) })
    if not c then return fail('Contrôle introuvable.') end
    c.notes = q("SELECT `text`,`agent`,`at` FROM `shado_urssaf_notes` WHERE `scope` = 'controle' AND `ref` = ? ORDER BY `id` DESC", { tostring(c.id) })
    return c
end)

action('controlClose', { grade = C.GradePrelevement }, function(u, p)
    local c = one("SELECT * FROM `shado_urssaf_controls` WHERE `id` = ? AND `state` = 'ouvert'", { int(p.id) })
    if not c then return fail('Contrôle déjà clos.') end
    local conclusion, amount = text(p.conclusion, 240), int(p.amount)
    if conclusion == '' then return fail('Rédigez la conclusion.') end
    if amount < 0 or amount > C.MontantMax then return fail('Montant invalide.') end
    if run("UPDATE `shado_urssaf_controls` SET `state` = 'clos', `conclusion` = ?, `amount` = ?, `closed_at` = ? WHERE `id` = ? AND `state` = 'ouvert'",
        { conclusion, amount, os.time(), c.id }) ~= 1 then return fail('Contrôle déjà clos.') end
    if amount > 0 then
        local label = ('Redressement contrôle n°%d'):format(c.id)
        if c.kind == 'personne' then
            createBill(c.target, u.id, label, amount)
        else
            local err = levyCompany(c.target, amount, label, 'redressement', u.name)
            if err then
                run("UPDATE `shado_urssaf_controls` SET `state` = 'ouvert', `conclusion` = '', `amount` = 0, `closed_at` = NULL WHERE `id` = ?", { c.id })
                return fail(err)
            end
        end
    end
    return ok({ msg = 'Contrôle clos.' })
end)

local function dutyCall(name, u, p)
    local fn = PV.dutyApi and PV.dutyApi[name]
    if not fn then return fail('La pointeuse est désactivée.') end
    return fn({ identifier = u.id, name = u.name, job = C.Job, jobLabel = 'Préfecture', gradeLabel = u.gradeLabel,
        grade = u.grade, boss = u.boss, canConfig = u.chef }, p, u.src)
end
for act, name in pairs({ dutyState = 'duty_state', dutyToggle = 'duty_toggle', dutyAll = 'duty_all', dutyMember = 'duty_member', dutyForce = 'duty_force' }) do
    action(act, nil, function(u, p) return dutyCall(name, u, p) end)
end

local function stamp(t) return os.date('%d/%m/%Y', t) end

local function issue(u, kind, title, number, sections)
    local doc = { kind = kind, title = title, number = number, head = { 'RÉPUBLIQUE FRANÇAISE', 'URSSAF — Parislife' },
        meta = { { 'Date', stamp(os.time()) }, { 'Agent', u.name } }, sections = sections,
        signatures = { { label = 'L\'agent de recouvrement', name = u.name } } }
    doc.item = C.ItemDocument
    local id, err = PV.documents.issue(u.src, { identifier = u.id, name = u.name }, doc)
    if not id then return fail(err) end
    return ok({ msg = 'Document imprimé : il est dans votre inventaire.' })
end

action('print', nil, function(u, p)
    local r = person(p.id)
    if not r then return fail('Personne introuvable.') end
    local name = fullName(r.firstname, r.lastname)
    local bills = q('SELECT `label`,`amount` FROM `billing` WHERE `identifier` = ? ORDER BY `id`', { r.identifier })
    local total, rows = 0, {}
    for _, b in ipairs(bills) do
        total = total + int(b.amount)
        rows[#rows + 1] = { b.label, eur(b.amount) }
    end
    local number = ('URS-%s-%04d'):format(os.date('%y%m%d'), math.random(0, 9999))
    local who = { title = 'Redevable', kv = { { 'Nom', name } } }
    local detail = { title = 'Sommes dues', table = { cols = { 'Motif', 'Montant' }, rows = rows } }
    if p.kind == 'attestation' then
        if total > 0 then return fail('Impossible : des factures sont impayées.') end
        return issue(u, 'attestation', 'Attestation de régularité', number,
            { who, { title = 'Attestation', lines = { name .. ' est à jour de ses paiements à la date du ' .. stamp(os.time()) .. '.' } } })
    end
    if total == 0 then return fail('Aucun impayé à notifier.') end
    if p.kind == 'demeure' then
        log(r.identifier, 'mise en demeure', 'Mise en demeure de ' .. eur(total), u.name, notify(r.identifier, 'Une mise en demeure URSSAF vous a été adressée.'))
        return issue(u, 'demeure', 'Mise en demeure', number, { who, detail,
            { title = 'Notification', lines = { ('Vous êtes mis en demeure de régler la somme de %s sous 48 heures.'):format(eur(total)),
                ('À défaut, un prélèvement forcé et une majoration de %d %% pourront être appliqués.'):format(C.Majoration) } } })
    end
    rows[#rows + 1] = { 'TOTAL', eur(total) }
    return issue(u, 'releve', 'Relevé de compte', number, { who, detail })
end)

action('duty', nil, function(u, p)
    if p.toggle then PV.dutySet(u.src, u.id, C.Job, u.name, u.gradeLabel, onDuty(u.id) == nil) end
    local week = os.time() - 7 * 86400
    local now = os.time()
    local sum = ('SUM(GREATEST(0, CAST(COALESCE(`end_at`, %d) AS SIGNED) - CAST(GREATEST(`start_at`, %d) AS SIGNED)))'):format(now, week)
    local where, args = '`job` = ?', { C.Job }
    if not u.chef then where, args = where .. ' AND `identifier` = ?', { C.Job, u.id } end
    local open = onDuty(u.id)
    return {
        since = open and open.start_at or nil,
        totals = q(('SELECT `identifier`, MAX(`name`) name, %s secs, MAX(`end_at` IS NULL) live FROM `shado_pv_duty` WHERE %s GROUP BY `identifier` ORDER BY secs DESC'):format(sum, where), args),
        mine = q('SELECT `start_at`,`end_at` FROM `shado_pv_duty` WHERE `job` = ? AND `identifier` = ? ORDER BY `id` DESC LIMIT 12', { C.Job, u.id }),
    }
end)

action('news', nil, function(u)
    local list = q([[SELECT n.*, (SELECT COUNT(*) FROM `shado_urssaf_reads` r WHERE r.`news_id` = n.`id`) readers,
        EXISTS(SELECT 1 FROM `shado_urssaf_reads` r WHERE r.`news_id` = n.`id` AND r.`identifier` = ?) mine
        FROM `shado_urssaf_news` n ORDER BY n.`id` DESC LIMIT 30]], { u.id })
    if u.chef then
        for _, n in ipairs(list) do n.names = q('SELECT `name` FROM `shado_urssaf_reads` WHERE `news_id` = ? ORDER BY `at`', { n.id }) end
    end
    return { list = list }
end)

action('newsAdd', CHEF, function(u, p)
    local title, body = text(p.title, 75), tostring(p.body or ''):sub(1, 1400)
    if title == '' or body == '' then return fail('Titre et texte obligatoires.') end
    add('INSERT INTO `shado_urssaf_news` (`title`,`body`,`agent`,`at`) VALUES (?,?,?,?)', { title, body, u.name, os.time() })
    for _, x in ipairs(ESX.GetExtendedPlayers('job', C.Job)) do notify(x.identifier, 'Nouvelle note de service : ' .. title) end
    return ok({ msg = 'Note publiée.' })
end)

action('newsRead', nil, function(u, p)
    run('INSERT IGNORE INTO `shado_urssaf_reads` (`news_id`,`identifier`,`name`,`at`) SELECT `id`, ?, ?, ? FROM `shado_urssaf_news` WHERE `id` = ?',
        { u.id, u.name, os.time(), int(p.id) })
    return ok({ msg = 'Lecture signée.' })
end)

action('newsDelete', CHEF, function(_, p)
    run('DELETE FROM `shado_urssaf_news` WHERE `id` = ?', { int(p.id) })
    run('DELETE FROM `shado_urssaf_reads` WHERE `news_id` = ?', { int(p.id) })
    return ok({ msg = 'Note supprimée.' })
end)

local function gradesOf()
    return q('SELECT `grade`,`label`,`name` FROM `job_grades` WHERE `job_name` = ? ORDER BY `grade`', { C.Job })
end

action('staff', nil, function(u)
    local labels = {}
    for _, g in ipairs(gradesOf()) do labels[g.grade] = g.label end
    local online, duty = {}, {}
    for _, x in ipairs(ESX.GetExtendedPlayers()) do online[x.identifier] = true end
    for _, r in ipairs(q('SELECT `identifier` FROM `shado_pv_duty` WHERE `job` = ? AND `end_at` IS NULL', { C.Job })) do duty[r.identifier] = true end
    local list = {}
    for _, r in ipairs(q('SELECT `identifier`,`firstname`,`lastname`,`job_grade` FROM `users` WHERE `job` = ? ORDER BY `job_grade` DESC, `lastname`', { C.Job })) do
        local m = { id = r.identifier, name = fullName(r.firstname, r.lastname), grade = r.job_grade, gradeLabel = labels[r.job_grade] or tostring(r.job_grade),
            matricule = matricule(r.identifier), online = online[r.identifier] == true, duty = duty[r.identifier] == true, me = r.identifier == u.id,
            service = serviceOf(r.identifier) }
        if u.chef then
            local a = one('SELECT `login`,`status`,`last_login`,`reset_at`,`reset_msg` FROM `shado_pv_accounts` WHERE `identifier` = ?', { r.identifier })
            if a then m.login, m.status, m.lastLogin, m.reset, m.resetMsg = a.login, a.status, a.last_login, a.reset_at ~= nil, a.reset_msg end
        end
        list[#list + 1] = m
    end
    return { list = list, grades = u.chef and gradesOf() or nil }
end)

local function hasGrade(grade)
    return val('SELECT 1 FROM `job_grades` WHERE `job_name` = ? AND `grade` = ?', { C.Job, grade }) ~= nil
end

local function setJob(identifier, job, grade)
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if not x and PV.staffChange then PV.staffChange(identifier, job, grade) end
    if x then x.setJob(job, grade) end
    run('UPDATE `users` SET `job` = ?, `job_grade` = ? WHERE `identifier` = ?', { job, grade, identifier })
end

action('staffAct', CHEF, function(u, p)
    local r = person(p.id)
    if not r or r.job ~= C.Job then return fail('Agent introuvable.') end
    if r.identifier == u.id then return fail('Impossible sur votre propre compte.') end
    if not u.boss and int(r.job_grade) >= u.grade then return fail('Grade trop élevé pour vous.') end
    local name = fullName(r.firstname, r.lastname)
    if p.act == 'grade' then
        local grade = int(p.grade)
        if not hasGrade(grade) or (not u.boss and grade >= u.grade) then return fail('Grade non autorisé.') end
        setJob(r.identifier, C.Job, grade)
        log(r.identifier, 'rh', ('%s : nouveau grade %d'):format(name, grade), u.name, notify(r.identifier, 'Votre grade a été modifié.'))
        return ok({ msg = 'Grade modifié.' })
    end
    if p.act == 'fire' then
        PV.dutySet(u.src, r.identifier, C.Job, name, '', false)
        setJob(r.identifier, RH.unemployedJob or 'unemployed', 0)
        run('DELETE FROM `shado_pref_service` WHERE `identifier` = ?', { r.identifier })
        run("UPDATE `shado_pv_accounts` SET `status` = 'active', `suspended_reason` = '' WHERE `identifier` = ?", { r.identifier })
        log(r.identifier, 'rh', name .. ' : licenciement', u.name, notify(r.identifier, 'Vous avez été licencié de la préfecture.'))
        return ok({ msg = 'Agent licencié.' })
    end
    if p.act == 'service' then
        local service = p.service == 'urssaf' and 'urssaf' or 'prefecture'
        run('REPLACE INTO `shado_pref_service` (`identifier`,`service`) VALUES (?,?)', { r.identifier, service })
        log(r.identifier, 'rh', ('%s : affectation %s'):format(name, service), u.name, notify(r.identifier, 'Votre affectation a changé.', 'Préfecture'))
        return ok({ msg = 'Affectation modifiée.' })
    end
    account(r.identifier, name)
    if p.act == 'newcard' then
        run('UPDATE `shado_pv_accounts` SET `card_no` = ? WHERE `identifier` = ?', { random('0123456789', 8), r.identifier })
        log(r.identifier, 'rh', name .. ' : nouvelle carte professionnelle', u.name, true)
        return ok({ msg = 'Nouvelle carte émise.' })
    end
    if p.act == 'close' then
        run('UPDATE `shado_pv_accounts` SET `session_open` = 0 WHERE `identifier` = ?', { r.identifier })
        for src, s in pairs(sessions) do if s.id == r.identifier then sessions[src] = nil end end
        log(r.identifier, 'rh', name .. ' : session fermée', u.name, true)
        return ok({ msg = 'Session fermée.' })
    end
    if p.act == 'dismiss' then
        run("UPDATE `shado_pv_accounts` SET `reset_at` = NULL, `reset_msg` = '' WHERE `identifier` = ?", { r.identifier })
        return ok({ msg = 'Demande classée.' })
    end
    if p.act == 'reset' then
        local temp = random('0123456789', 6)
        setPassword(r.identifier, temp)
        run('UPDATE `shado_pv_accounts` SET `temp` = 1, `reset_at` = NULL WHERE `identifier` = ?', { r.identifier })
        return ok({ password = temp })
    end
    if p.act == 'suspend' or p.act == 'restore' then
        local status = p.act == 'suspend' and 'suspended' or 'active'
        run('UPDATE `shado_pv_accounts` SET `status` = ? WHERE `identifier` = ?', { status, r.identifier })
        for src, s in pairs(sessions) do if s.id == r.identifier and status == 'suspended' then sessions[src] = nil end end
        log(r.identifier, 'rh', ('%s : accès %s'):format(name, status == 'suspended' and 'suspendu' or 'rétabli'), u.name, true)
        return ok({ msg = 'Accès mis à jour.' })
    end
    return fail('Action inconnue.')
end)

local function distance(a, b)
    return #(GetEntityCoords(GetPlayerPed(a)) - GetEntityCoords(GetPlayerPed(b)))
end

action('nearby', CHEF, function(u)
    local list = {}
    for _, x in ipairs(ESX.GetExtendedPlayers('job', RH.unemployedJob or 'unemployed')) do
        if x.source ~= u.src and distance(u.src, x.source) <= 5.0 then list[#list + 1] = { id = x.source, name = x.getName() } end
    end
    return { list = list }
end)

action('hire', CHEF, function(u, p)
    local x = ESX.GetPlayerFromId(int(p.target))
    if not x or x.job.name ~= (RH.unemployedJob or 'unemployed') or distance(u.src, x.source) > 5.0 then return fail('Cette personne n\'est plus recrutable.') end
    local grade = int(p.grade)
    if not hasGrade(grade) or (not u.boss and grade >= u.grade) then return fail('Grade non autorisé.') end
    setJob(x.identifier, C.Job, grade)
    run("UPDATE `shado_pv_accounts` SET `status` = 'active' WHERE `identifier` = ?", { x.identifier })
    log(x.identifier, 'rh', x.getName() .. ' : recrutement', u.name, notify(x.identifier, 'Bienvenue à la préfecture.'))
    return ok({ msg = 'Recrutement effectué.' })
end)

action('stats', nil, function(u)
    local days, start = {}, midnight()
    for i = 6, 0, -1 do
        local from = start - i * 86400
        days[#days + 1] = { label = os.date('%d/%m', from + 3600), amount = int(val('SELECT COALESCE(SUM(`amount`),0) FROM `shado_urssaf_pay` WHERE `at` >= ? AND `at` < ?', { from, from + 86400 })) }
    end
    local week = os.time() - 7 * 86400
    return {
        days = days,
        kinds = q('SELECT `kind` label, SUM(`amount`) amount FROM `shado_urssaf_pay` WHERE `at` >= ? GROUP BY `kind` ORDER BY amount DESC', { week }),
        agents = u.chef and q('SELECT `agent` label, SUM(`amount`) amount FROM `shado_urssaf_pay` WHERE `at` >= ? GROUP BY `agent` ORDER BY amount DESC LIMIT 8', { week }) or nil,
        debtors = named(q('SELECT `identifier`, SUM(`amount`) amount FROM `billing` GROUP BY `identifier` ORDER BY amount DESC LIMIT 8'), 'identifier', 'label'),
    }
end)

action('journal', CHEF, function(_, p)
    local search = '%' .. tostring(p.q or ''):sub(1, 50) .. '%'
    return { list = q('SELECT `kind`,`text`,`agent`,`at` FROM `shado_urssaf_log` WHERE `text` LIKE ? OR `agent` LIKE ? OR `kind` LIKE ? ORDER BY `id` DESC LIMIT 150', { search, search, search }) }
end)

local ITEM_TYPES = { apply = true, desk = true, tasks = true, messages = true, claims = true, contacts = true }

action('profile', nil, function(u)
    return { profile = PV.profileGet and PV.profileGet(u.id) or {} }
end)

action('profileSave', nil, function(u, p)
    if not PV.profileSave then return fail('Profil indisponible.') end
    if not PV.rate('profile:' .. u.id, 6, 60) then return fail('Trop de modifications : patientez une minute.') end
    local profile, err = PV.profileSave(u.id, p)
    if not profile then return fail(err) end
    return ok({ profile = profile, msg = 'Profil enregistré.' })
end)

action('directory', nil, function(u)
    local list = {}
    for _, r in ipairs(q('SELECT `identifier`,`firstname`,`lastname`,`job_grade` FROM `users` WHERE `job` = ? ORDER BY `job_grade` DESC, `lastname` LIMIT 100', { C.Job })) do
        local p = PV.profileGet and PV.profileGet(r.identifier) or {}
        local label = val('SELECT `label` FROM `job_grades` WHERE `job_name` = ? AND `grade` = ?', { C.Job, r.job_grade })
        list[#list + 1] = { name = fullName(r.firstname, r.lastname), grade = label or '', phone = p.phone or '', email = p.email or '', duty = onDuty(r.identifier) ~= nil }
    end
    return { list = list }
end)

action('activity', nil, function(u)
    local from = os.time() - 7 * 86400
    local paid = one('SELECT COALESCE(SUM(`amount`),0) total, COUNT(*) n FROM `shado_urssaf_pay` WHERE `agent` = ? AND `at` >= ?', { u.name, from })
    local secs = 0
    for _, d in ipairs(q('SELECT `start_at`,`end_at` FROM `shado_pv_duty` WHERE `identifier` = ? AND `job` = ? AND `start_at` >= ?', { u.id, C.Job, from })) do
        secs = secs + math.max(0, int(d.end_at or os.time()) - int(d.start_at))
    end
    return {
        week = int(paid.total), ops = int(paid.n), secs = secs,
        controls = int(val("SELECT COUNT(*) FROM `shado_urssaf_controls` WHERE `agent` = ? AND `state` = 'ouvert'", { u.name })),
        list = q('SELECT `kind`,`text`,`at` FROM `shado_urssaf_log` WHERE `agent` = ? ORDER BY `id` DESC LIMIT 30', { u.name }),
    }
end)

action('items', nil, function(u, p)
    local kind = tostring(p.type or '')
    if kind == 'apply' and not u.chef then return fail('Réservé à la hiérarchie.') end
    if not ITEM_TYPES[kind] then return fail('Liste inconnue.') end
    if kind == 'claims' and not u.urssaf then return fail('Réservé au service URSSAF.') end
    return { list = q('SELECT `id`,`title`,`detail`,`due`,`agent`,`at` FROM `shado_urssaf_items` WHERE `type` = ? AND `done` = 0 ORDER BY `id` DESC LIMIT 100', { kind }) }
end)

action('itemAdd', nil, function(u, p)
    local kind = tostring(p.type or '')
    if not ITEM_TYPES[kind] then return fail('Liste inconnue.') end
    if kind == 'claims' and not u.urssaf then return fail('Réservé au service URSSAF.') end
    if not PV.rate('item:' .. u.src, 10, 60) then return fail('Trop d\'ajouts : patientez une minute.') end
    local title = text(p.title, 80)
    if #title < 3 then return fail('Indiquez un objet (3 caractères minimum).') end
    add('INSERT INTO `shado_urssaf_items` (`type`,`title`,`detail`,`due`,`agent`,`at`) VALUES (?,?,?,?,?,?)',
        { kind, title, text(p.detail, 240), text(p.due, 60), u.name, os.time() })
    return ok({ msg = 'Ajouté.' })
end)

action('itemDone', nil, function(u, p)
    local kind = val('SELECT `type` FROM `shado_urssaf_items` WHERE `id` = ?', { int(p.id) })
    if not u.chef and kind == 'apply' then return fail('Réservé à la hiérarchie.') end
    if kind == 'claims' and not u.urssaf then return fail('Réservé au service URSSAF.') end
    run('UPDATE `shado_urssaf_items` SET `done` = 1 WHERE `id` = ?', { int(p.id) })
    return ok({ msg = 'Terminé.' })
end)

action('itemDelete', CHEF, function(_, p)
    run('DELETE FROM `shado_urssaf_items` WHERE `id` = ?', { int(p.id) })
    return ok({ msg = 'Supprimé.' })
end)

local RH_KINDS = { rh_warn = true, rh_train = true, rh_note = true }

local function member(identifier)
    local r = person(identifier)
    if r and r.job == C.Job then return r end
end

action('rhOverview', CHEF, function(u)
    local from, labels = os.time() - 7 * 86400, {}
    local grades = q('SELECT `grade`,`label`,`salary` FROM `job_grades` WHERE `job_name` = ? ORDER BY `grade`', { C.Job })
    for _, g in ipairs(grades) do labels[g.grade] = g.label end
    local online = {}
    for _, x in ipairs(ESX.GetExtendedPlayers()) do online[x.identifier] = true end
    local list = {}
    for _, r in ipairs(q('SELECT `identifier`,`firstname`,`lastname`,`job_grade` FROM `users` WHERE `job` = ? ORDER BY `job_grade` DESC, `lastname` LIMIT 100', { C.Job })) do
        local secs = 0
        for _, d in ipairs(q('SELECT `start_at`,`end_at` FROM `shado_pv_duty` WHERE `identifier` = ? AND `job` = ? AND `start_at` >= ?', { r.identifier, C.Job, from })) do
            secs = secs + math.max(0, int(d.end_at or os.time()) - int(d.start_at))
        end
        local a = one('SELECT `status`,`temp`,`reset_at`,`reset_msg` FROM `shado_pv_accounts` WHERE `identifier` = ?', { r.identifier }) or {}
        list[#list + 1] = { id = r.identifier, name = fullName(r.firstname, r.lastname), grade = labels[r.job_grade] or tostring(r.job_grade), secs = secs,
            level = r.job_grade, matricule = matricule(r.identifier), online = online[r.identifier] == true, self = r.identifier == u.id,
            suspended = a.status == 'suspended', temp = a.temp == 1, reset = a.reset_at ~= nil, resetMsg = a.reset_msg,
            warns = int(val("SELECT COUNT(*) FROM `shado_urssaf_notes` WHERE `scope` = 'rh_warn' AND `ref` = ?", { r.identifier })),
            trainings = int(val("SELECT COUNT(*) FROM `shado_urssaf_notes` WHERE `scope` = 'rh_train' AND `ref` = ?", { r.identifier })) }
    end
    return { list = list, grades = grades, boss = u.boss, me = u.grade }
end)

action('rhFile', CHEF, function(_, p)
    local r = member(p.id)
    if not r then return fail('Agent introuvable.') end
    return { name = fullName(r.firstname, r.lastname),
        list = q('SELECT `id`,`scope`,`text`,`agent`,`at` FROM `shado_urssaf_notes` WHERE `ref` = ? AND `scope` IN (?) ORDER BY `id` DESC LIMIT 100', { r.identifier, { 'rh_warn', 'rh_train', 'rh_note' } }) }
end)

action('rhAdd', CHEF, function(u, p)
    local r = member(p.id)
    if not r then return fail('Agent introuvable.') end
    if r.identifier == u.id then return fail('Impossible sur votre propre dossier.') end
    if not u.boss and int(r.job_grade) >= u.grade then return fail('Grade trop élevé pour vous.') end
    local kind, note = tostring(p.kind or ''), text(p.text, 240)
    if not RH_KINDS[kind] or #note < 3 then return fail('Saisie incomplète.') end
    add('INSERT INTO `shado_urssaf_notes` (`scope`,`ref`,`text`,`agent`,`at`) VALUES (?,?,?,?,?)', { kind, r.identifier, note, u.name, os.time() })
    local name = fullName(r.firstname, r.lastname)
    log(r.identifier, 'rh', name .. (kind == 'rh_warn' and ' : avertissement' or kind == 'rh_train' and ' : formation' or ' : note au dossier'), u.name,
        kind ~= 'rh_warn' or notify(r.identifier, 'Un avertissement a été ajouté à votre dossier.'))
    return ok({ msg = 'Ajouté au dossier.' })
end)

action('rhDelete', CHEF, function(u, p)
    if not u.boss then return fail('Réservé au responsable.') end
    run('DELETE FROM `shado_urssaf_notes` WHERE `id` = ? AND `scope` IN (?)', { int(p.id), { 'rh_warn', 'rh_train', 'rh_note' } })
    return ok({ msg = 'Supprimé.' })
end)

action('rhSalary', CHEF, function(u, p)
    if not u.boss then return fail('Seul le responsable peut modifier les salaires.') end
    if (RH.salary or {}).enabled == false then return fail('La modification des salaires est désactivée.') end
    local grade, amount = int(p.grade), int(p.salary)
    if not hasGrade(grade) then return fail('Grade introuvable.') end
    local max = tonumber((RH.salary or {}).max) or 50000
    if amount < 0 or amount > max then return fail(('Salaire entre 0 et %d €.'):format(max)) end
    run('UPDATE `job_grades` SET `salary` = ? WHERE `job_name` = ? AND `grade` = ?', { amount, C.Job, grade })
    local jobs = ESX.GetJobs and ESX.GetJobs() or ESX.Jobs
    local grades = jobs and jobs[C.Job] and jobs[C.Job].grades
    local g = grades and (grades[tostring(grade)] or grades[grade])
    if g then g.salary = amount end
    log(u.id, 'rh', ('Salaire du grade %d : %d €'):format(grade, amount), u.name, true)
    return ok({ msg = 'Salaire mis à jour.' })
end)

action('rhStats', CHEF, function(_, p)
    local r = member(p.id)
    if not r then return fail('Agent introuvable.') end
    local now, today = os.time(), midnight()
    local function since(from)
        local secs = 0
        for _, d in ipairs(q('SELECT `start_at`,`end_at` FROM `shado_pv_duty` WHERE `identifier` = ? AND `job` = ? AND (`end_at` IS NULL OR `end_at` > ?)', { r.identifier, C.Job, from })) do
            secs = secs + math.max(0, int(d.end_at or now) - math.max(from, int(d.start_at)))
        end
        return secs
    end
    return { day = since(today), week = since(now - 7 * 86400), month = since(now - 30 * 86400), total = since(0),
        sessions = q('SELECT `start_at`,`end_at` FROM `shado_pv_duty` WHERE `identifier` = ? AND `job` = ? ORDER BY `id` DESC LIMIT 10', { r.identifier, C.Job }) }
end)

action('rhAccount', CHEF, function(_, p)
    local r = member(p.id)
    if not r then return fail('Agent introuvable.') end
    local a = account(r.identifier, fullName(r.firstname, r.lastname))
    return { login = a.login, status = a.status, cardNo = a.card_no, lastLogin = a.last_login, hasPassword = a.pass_hash ~= nil,
        history = q('SELECT `kind`,`text`,`at` FROM `shado_urssaf_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 15', { r.identifier }) }
end)

local function dispatch(src, name, p)
    local x = ESX.GetPlayerFromId(src)
    if not x then return fail('Joueur introuvable.') end
    local act = actions[name]
    if not act then return fail('Action inconnue.') end
    if name ~= 'logout' and x.job.name ~= C.Job then return fail('Accès réservé à la préfecture.') end
    local boss = x.job.grade_name == 'boss'
    local u = { src = src, id = x.identifier, name = x.getName(), grade = x.job.grade, gradeLabel = x.job.grade_label, boss = boss, chef = boss or x.job.grade >= C.GradeChef }
    u.service = serviceOf(u.id)
    u.urssaf = C.UrssafPourPrefecture or u.chef or u.service == 'urssaf'
    u.pref = u.chef or u.service == 'prefecture'
    local opts = act.opts
    if not opts.public then
        local s = sessions[src]
        if not s or s.id ~= u.id then return { error = 'Authentifiez-vous sur la tablette.', login = true } end
        if s.must and name ~= 'password' then return fail('Choisissez d\'abord un nouveau mot de passe.') end
        if opts.chef and not u.chef then return fail('Réservé à la hiérarchie.') end
        if opts.grade and u.grade < opts.grade and not boss then return fail('Grade insuffisant.') end
        if URSSAF_ONLY[name] and not u.urssaf then return fail('Réservé au service URSSAF.') end
        if opts.pref and not u.pref then return fail('Réservé au service Préfecture.') end
    end
    return act.fn(u, type(p) == 'table' and p or {})
end

ESX.RegisterServerCallback('shado_urssaf:req', function(src, cb, name, p)
    local started = GetGameTimer()
    local done, res = pcall(dispatch, src, name, p)
    local took = GetGameTimer() - started
    if took > 500 then print(('^3[urssaf] lent : %s (%d ms)^7'):format(tostring(name), took)) end
    if not done then
        print(('^1[urssaf] %s : %s^7'):format(tostring(name), tostring(res)))
        return cb(fail('Erreur interne, voir la console serveur.'))
    end
    cb(res)
end)

AddEventHandler('playerDropped', function() sessions[source] = nil end)

AddEventHandler('esx:playerLoaded', function(_, x)
    SetTimeout(15000, function()
        for _, r in ipairs(q('SELECT `id`,`text` FROM `shado_urssaf_log` WHERE `identifier` = ? AND `seen` = 0', { x.identifier })) do
            notify(x.identifier, r.text)
            run('UPDATE `shado_urssaf_log` SET `seen` = 1 WHERE `id` = ?', { r.id })
        end
    end)
end)

-- Points d'entrée pour server/prefecture_services.lua
PREF = { sharedAccount = sharedAccount, excluded = excluded, action = action, fail = fail, ok = ok, int = int, text = text, q = q, one = one, val = val, run = run, add = add,
    log = log, pay = pay, notify = notify, person = person, fullName = fullName }
