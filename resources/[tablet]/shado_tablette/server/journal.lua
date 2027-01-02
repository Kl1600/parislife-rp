local P = PREF
local J = { Depot = 50000, Retrait = 50000, Liquide = 30000, Sale = 1, Cumul = 150000, CumulMinutes = 30, ScanMinutes = 5 }
for k, v in pairs(ConfigUrssaf.Journal or {}) do J[k] = v end
local V, L = ConfigUrssaf.Vehicules, ConfigUrssaf.Logements
local flows = {}

local function money(n) return ('%d €'):format(math.floor(n)) end

local function add(identifier, name, cat, level, title, detail, amount)
    ShadoLog('Journal Civil · ' .. tostring(title), ('%s\n%s'):format(tostring(name or identifier or 'Inconnu'), tostring(detail or '')), nil, 'prefecture')
    if not name and identifier then
        local r = P.person(identifier)
        name = r and P.fullName(r.firstname, r.lastname) or identifier
    end
    P.add('INSERT INTO `shado_civil_journal` (`identifier`,`name`,`cat`,`level`,`title`,`detail`,`amount`,`at`) VALUES (?,?,?,?,?,?,?,?)',
        { identifier or '', name or 'Inconnu', cat, level, P.text(title, 100), P.text(detail, 240), math.floor(amount or 0), os.time() })
    if level >= 3 then
        for _, x in ipairs(ESX.GetExtendedPlayers('job', ConfigUrssaf.Job)) do
            LBP.notify(x.source, 'Journal Civil', ('%s : %s'):format(name or 'Inconnu', title))
        end
    end
end

local function flow(src, account, amount, reason, incoming)
    local x = ESX.GetPlayerFromId(src)
    amount = tonumber(amount) or 0
    if not x or amount <= 0 then return end
    local id, name = x.identifier, x.getName()
    local label = account == 'bank' and 'en banque' or account == 'money' and 'en liquide' or 'en argent sale'
    local limit = account == 'black_money' and J.Sale or account == 'money' and J.Liquide or incoming and J.Depot or J.Retrait
    local motif = 'Motif : ' .. tostring(reason or 'non précisé')
    CreateThread(function()
        if amount >= limit and (incoming or account == 'bank') then
            local level = (account == 'black_money' or amount >= limit * 4) and 3 or 2
            add(id, name, 'argent', level, (incoming and 'Entrée' or 'Sortie') .. ' de ' .. money(amount) .. ' ' .. label, motif, amount)
        end
        if incoming and account ~= 'black_money' and amount < limit then
            local f, t = flows[id], os.time()
            if not f or t - f.from > J.CumulMinutes * 60 then f = { from = t, total = 0, n = 0 } flows[id] = f end
            f.total, f.n = f.total + amount, f.n + 1
            if f.total >= J.Cumul and f.n >= 3 then
                add(id, name, 'argent', 3, 'Fractionnement possible : ' .. money(f.total), ('%d entrées en moins de %d minutes'):format(f.n, J.CumulMinutes), f.total)
                flows[id] = nil
            end
        end
    end)
end

AddEventHandler('esx:addAccountMoney', function(src, account, amount, reason) flow(src, account, amount, reason, true) end)
AddEventHandler('esx:removeAccountMoney', function(src, account, amount, reason) flow(src, account, amount, reason, false) end)

AddEventHandler('esx:setJob', function(src, job, last)
    local x = ESX.GetPlayerFromId(src)
    if not x or not job or not last or job.name == last.name then return end
    local id, name = x.identifier, x.getName()
    CreateThread(function() add(id, name, 'emploi', 1, 'Changement d\'emploi', (last.label or last.name) .. ' → ' .. (job.label or job.name)) end)
end)

-- Lecture par lots : même contenu qu'un SELECT complet, sans résultat géant.
-- `key` doit être la clé unique de la table ; `alias` est son nom dans le SELECT.
local PAGE = 900
local function paged(select, key, alias, fn)
    local last
    while true do
        local where = last == nil and ('%s IS NOT NULL'):format(key) or ('%s > ?'):format(key)
        local rows = MySQL.query.await(('%s WHERE %s ORDER BY %s LIMIT %d'):format(select, where, key, PAGE), last ~= nil and { last } or {})
        if not rows then error('lecture incomplète : ' .. select) end
        for _, r in ipairs(rows) do fn(r) end
        if #rows < PAGE then return end
        last = rows[#rows][alias]
        Wait(0)
    end
end

local function read()
    local now = {}
    local function load(sql, fn)
        local done, rows = pcall(MySQL.query.await, sql)
        if not done then return false end
        for _, r in ipairs(rows) do fn(r) end
        return true
    end
    local cars = pcall(paged, ('SELECT `%s` p, `%s` o FROM `%s`'):format(V.plate, V.owner, V.table), ('`%s`'):format(V.plate), 'p', function(r)
        now['v:' .. r.p] = tostring(r.o or '')
    end)
    local homes = load(('SELECT `id`, `%s` o FROM `%s`'):format(L.owner, L.table), function(r) now['p:' .. r.id] = tostring(r.o or '') end)
    if not homes then
        homes = load(('SELECT `%s` n, `%s` o FROM `%s`'):format(L.label, L.owner, L.table), function(r)
            now[('p:%s|%s'):format(r.n, r.o)] = tostring(r.o or '')
        end)
    end
    -- si la lecture des citoyens échoue, on garde les lots déjà lus
    pcall(paged, 'SELECT `identifier` i, `firstname` f, `lastname` l FROM `users`', '`identifier`', 'i', function(r) now['n:' .. r.i] = P.fullName(r.f, r.l) end)
    return now, { v = cars, p = homes }
end

local function put(k, v) P.run('REPLACE INTO `shado_civil_snap` (`k`,`v`) VALUES (?,?)', { k, v }) end

local function scan()
    local old, count = {}, 0
    paged('SELECT `k`,`v` FROM `shado_civil_snap`', '`k`', 'k', function(r) old[r.k] = r.v count = count + 1 end)
    local now, loaded = read()
    for k, v in pairs(now) do
        local before, kind, ref = old[k], k:sub(1, 1), k:sub(3)
        if before ~= v then
            put(k, v)
            if count > 0 then
                if kind == 'v' then
                    if before then add(v, nil, 'vehicule', 2, 'Changement de propriétaire : ' .. ref, 'Ancien titulaire : ' .. (now['n:' .. before] or before))
                    else add(v, nil, 'vehicule', 1, 'Nouveau véhicule : ' .. ref, 'Première inscription constatée') end
                elseif kind == 'p' then
                    local label = ref:match('^(.-)|') or ('n° ' .. ref)
                    if before then add(v, nil, 'logement', 2, 'Changement de propriétaire du bien ' .. label, 'Ancien titulaire : ' .. (now['n:' .. before] or before))
                    else add(v, nil, 'logement', 1, 'Acquisition du bien ' .. label, 'Nouveau titulaire') end
                elseif before then
                    add(ref, v, 'identite', 2, 'Changement d\'identité', before .. ' → ' .. v)
                else
                    add(ref, v, 'identite', 1, 'Nouveau citoyen recensé', v)
                end
            end
        end
    end
    for k, v in pairs(old) do
        if not now[k] and loaded[k:sub(1, 1)] then
            P.run('DELETE FROM `shado_civil_snap` WHERE `k` = ?', { k })
            local car = k:sub(1, 1) == 'v'
            add(v, nil, car and 'vehicule' or 'logement', 2, car and ('Véhicule radié : ' .. k:sub(3)) or 'Bien sorti du patrimoine', 'Disparu du registre')
        end
    end
end

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_civil_journal` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `identifier` VARCHAR(100) NOT NULL,
        `name` VARCHAR(100) NOT NULL, `cat` VARCHAR(12) NOT NULL, `level` TINYINT NOT NULL, `title` VARCHAR(110) NOT NULL,
        `detail` VARCHAR(250) NOT NULL, `amount` BIGINT NOT NULL DEFAULT 0, `at` INT UNSIGNED NOT NULL, `done_by` VARCHAR(100) NULL,
        PRIMARY KEY (`id`), KEY `idx_ident` (`identifier`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_civil_snap` (`k` VARCHAR(190) NOT NULL, `v` VARCHAR(190) NOT NULL,
        PRIMARY KEY (`k`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
    CreateThread(function()
        Wait(20000)
        while true do
            local done, err = pcall(scan)
            if not done then print('^1[journal civil] ' .. tostring(err) .. '^7') end
            Wait(J.ScanMinutes * 60000)
        end
    end)
end)

P.action('civil', { pref = true }, function(_, p)
    local like = '%' .. P.text(p.q, 40) .. '%'
    local where, args = '(`name` LIKE ? OR `title` LIKE ?)', { like, like }
    if p.cat and p.cat ~= '' then where = where .. ' AND `cat` = ?' args[#args + 1] = p.cat end
    if P.int(p.level) > 0 then where = where .. ' AND `level` >= ?' args[#args + 1] = P.int(p.level) end
    return {
        list = P.q('SELECT * FROM `shado_civil_journal` WHERE ' .. where .. ' ORDER BY `id` DESC LIMIT 80', args),
        stats = P.one('SELECT COUNT(*) total, COALESCE(SUM(`level` = 3 AND `done_by` IS NULL), 0) hot, COALESCE(SUM(`level` = 2 AND `done_by` IS NULL), 0) warn FROM `shado_civil_journal` WHERE `at` > ?', { os.time() - 86400 }),
    }
end)

P.action('civilDone', { pref = true }, function(u, p)
    P.run('UPDATE `shado_civil_journal` SET `done_by` = ? WHERE `id` = ?', { u.name, P.int(p.id) })
    return P.ok({ msg = 'Signalement traité.' })
end)

P.action('releveTotal', { pref = true }, function(u, p)
    local r = P.one('SELECT `identifier`,`firstname`,`lastname`,`job`,`accounts` FROM `users` WHERE `identifier` = ?', { p.id })
    if not r then return P.fail('Personne introuvable.') end
    local function rows(sql, fn)
        local done, list = pcall(MySQL.query.await, sql, { r.identifier })
        local out = {}
        for _, x in ipairs(done and list or {}) do out[#out + 1] = fn(x) end
        if #out == 0 then out[1] = { 'Néant', '—' } end
        return out
    end
    local function part(title, a, b, list) return { title = title, table = { cols = { a, b }, rows = list } } end
    local acc = json.decode(r.accounts or '{}') or {}
    local name = P.fullName(r.firstname, r.lastname)
    local doc = {
        kind = 'releve', title = 'Relevé de situation civile', head = { 'RÉPUBLIQUE FRANÇAISE', 'Préfecture — Parislife' },
        number = ('PREF-%s-%04d'):format(os.date('%y%m%d'), math.random(0, 9999)),
        meta = { { 'Date', os.date('%d/%m/%Y à %H:%M') }, { 'Agent', u.name }, { 'Diffusion', 'Usage administratif' } },
        sections = {
            { title = 'Identité', kv = { { 'Nom', name }, { 'Emploi', P.val('SELECT `label` FROM `jobs` WHERE `name` = ?', { r.job }) or r.job }, { 'Compte bancaire', money(acc.bank or 0) } } },
            part('Permis et licences', 'Titre', 'État', rows('SELECT `type` t FROM `user_licenses` WHERE `owner` = ?', function(x) return { x.t, 'Détenu' } end)),
            part('Véhicules immatriculés', 'Plaque', 'Registre', rows(('SELECT `%s` p FROM `%s` WHERE `%s` = ?'):format(V.plate, V.table, V.owner), function(x) return { x.p, 'Inscrit' } end)),
            part('Logements', 'Bien', 'Registre', rows(('SELECT `%s` n FROM `%s` WHERE `%s` = ?'):format(L.label, L.table, L.owner), function(x) return { x.n, 'Inscrit' } end)),
            part('Sommes dues', 'Motif', 'Montant', rows('SELECT `label`,`amount` FROM `billing` WHERE `identifier` = ?', function(x) return { x.label, money(x.amount) } end)),
            part('Journal Civil', 'Événement', 'Date', rows('SELECT `title`,`at` FROM `shado_civil_journal` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 15', function(x) return { x.title, os.date('%d/%m/%Y %H:%M', x.at) } end)),
        },
        signatures = { { label = 'L\'agent instructeur', name = u.name }, { label = 'Le Préfet' } },
        item = ConfigUrssaf.ItemDocument,
    }
    local id, err = PV.documents.issue(u.src, { identifier = u.id, name = u.name }, doc)
    if not id then return P.fail(err) end
    return P.ok({ msg = 'Relevé imprimé : il est dans votre inventaire.' })
end)
