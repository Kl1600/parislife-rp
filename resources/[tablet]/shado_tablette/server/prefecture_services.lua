-- Outils de la Préfecture : dossiers citoyens, cartes grises / véhicules, permis de conduire.
local P = PREF
local C = ConfigUrssaf
local T = Config.Tablette or {}
local S, D = T.siv or {}, T.permis or {}
local CC = Config.Casier or {}
local V, L = S.vehicles or C.Vehicules, CC.licenses
local action, fail, ok, int, text, q, one, val, run, add = P.action, P.fail, P.ok, P.int, P.text, P.q, P.one, P.val, P.run, P.add

local LABEL = {}
for _, l in ipairs(D.licenses or {}) do LABEL[l.key] = l.label end
local START = D.startPoints or 12

local function can(u, key) return u.boss or u.grade >= ((C.Prefecture or {})[key] or 0) end

-- Action Préfecture, avec grade minimum facultatif.
local function pref(name, key, fn)
    action(name, { pref = true }, function(u, p)
        if key and not can(u, key) then return fail('Grade insuffisant.') end
        return fn(u, p)
    end)
end

local function norm(plate) return (tostring(plate or ''):upper():gsub('[^%w]', '')) end
local PLATE_SQL = "REPLACE(REPLACE(UPPER(`%s`), ' ', ''), '-', '')"

local function safe(fn, default)
    local done, res = pcall(fn)
    if done then return res end
    print('^3[prefecture] ' .. tostring(res) .. '^7')
    return default
end

local function vehiclesWhere(where, args)
    local rows = safe(function()
        return q(('SELECT `%s` plate, `%s` owner, `%s` props FROM `%s` WHERE %s LIMIT 40'):format(V.plate, V.owner, V.props, V.table, where), args)
    end, {})
    for _, v in ipairs(rows) do
        local done, props = pcall(json.decode, v.props or '')
        v.model = done and type(props) == 'table' and props.model or nil
        v.props = nil
        local k = norm(v.plate)
        v.pound = val('SELECT 1 FROM `shado_pv_siv_pound` WHERE `plate_k` = ? AND `released_at` IS NULL', { k }) ~= nil
        v.flags = int(val("SELECT COUNT(*) FROM `shado_pv_siv_flags` WHERE `plate_k` = ? AND `status` = 'active'", { k }))
    end
    return rows
end

local function holds(identifier)
    local list = {}
    for _, l in ipairs(D.licenses or {}) do
        local n = L and safe(function()
            return val(('SELECT COUNT(*) FROM `%s` WHERE `%s` = ? AND `%s` = ?'):format(L.table, L.owner, L.type), { identifier, l.key })
        end, 0) or 0
        list[#list + 1] = { key = l.key, label = l.label, valid = int(n) > 0 }
    end
    return list
end

pref('prefHome', nil, function(u)
    return {
        vehicles = safe(function() return int(val(('SELECT COUNT(*) FROM `%s`'):format(V.table))) end, 0),
        pound = int(val('SELECT COUNT(*) FROM `shado_pv_siv_pound` WHERE `released_at` IS NULL')),
        suspended = int(val("SELECT COUNT(*) FROM `shado_pv_permis` WHERE `closed` = 0 AND `kind` IN ('retention','suspension','annulation')")),
        desk = int(val("SELECT COUNT(*) FROM `shado_urssaf_items` WHERE `type` = 'desk' AND `done` = 0")),
    }
end)

local function onlineMap()
    local map = {}
    for _, x in ipairs(ESX.GetExtendedPlayers()) do map[x.identifier] = x end
    return map
end

-- Sans recherche : les joueurs connectés. Avec recherche : tous les personnages.
pref('citizens', nil, function(_, p)
    local search = tostring(p.q or ''):sub(1, 50)
    local online, list = onlineMap(), {}
    local sql, args = 'SELECT `identifier`,`firstname`,`lastname` FROM `users`', {}
    local nom, prenom = text(p.nom, 50), text(p.prenom, 50)
    if nom ~= '' or prenom ~= '' then
        sql = sql .. ' WHERE `lastname` LIKE ? AND `firstname` LIKE ? ORDER BY `lastname` LIMIT 60'
        args = { nom .. '%', prenom .. '%' }
    elseif #search >= 2 then
        local like = '%' .. search .. '%'
        sql = sql .. " WHERE CONCAT_WS(' ',`firstname`,`lastname`) LIKE ? OR CONCAT_WS(' ',`lastname`,`firstname`) LIKE ? ORDER BY `lastname` LIMIT 60"
        args = { like, like }
    else
        local ids = {}
        for id in pairs(online) do ids[#ids + 1] = id end
        if #ids == 0 then return { list = list } end
        sql = sql .. ' WHERE `identifier` IN (?) ORDER BY `lastname`'
        args = { ids }
    end
    for _, r in ipairs(q(sql, args)) do
        list[#list + 1] = { id = r.identifier, name = P.fullName(r.firstname, r.lastname), online = online[r.identifier] ~= nil, phone = LBP.number(r.identifier) }
    end
    return { list = list }
end)

pref('citizen', nil, function(u, p)
    local r = P.person(p.id)
    if not r then return fail('Personne introuvable.') end
    local birth = safe(function() return val('SELECT `dateofbirth` FROM `users` WHERE `identifier` = ?', { r.identifier }) end)
    local first = safe(function() return val('SELECT `firstname` FROM `users` WHERE `identifier` = ?', { r.identifier }) end) or ''
    local last = safe(function() return val('SELECT `lastname` FROM `users` WHERE `identifier` = ?', { r.identifier }) end) or ''
    local casier = safe(function()
        return q('SELECT `infraction`, `verdict`, `decided_at` FROM `shado_pv_casier` WHERE `nom_k` = ? AND `prenom_k` = ? ORDER BY `decided_at` DESC LIMIT 15', { PV.norm(last), PV.norm(first) })
    end, {})
    local wanted = safe(function() return #PV.fprMatch(last, first, r.identifier) end, 0)
    return {
        casier = casier, wanted = wanted,
        id = r.identifier, name = P.fullName(r.firstname, r.lastname), birth = birth,
        online = ESX.GetPlayerFromIdentifier(r.identifier) ~= nil,
        sex = safe(function() return val('SELECT `sex` FROM `users` WHERE `identifier` = ?', { r.identifier }) end),
        height = safe(function() return val('SELECT `height` FROM `users` WHERE `identifier` = ?', { r.identifier }) end),
        phone = PV.profileGet and PV.profileGet(r.identifier).phone or '',
        grade = val('SELECT `label` FROM `job_grades` WHERE `job_name` = ? AND `grade` = ?', { r.job, r.job_grade }),
        bank = safe(function()
            local x = ESX.GetPlayerFromIdentifier(r.identifier)
            if x then return x.getAccount('bank').money end
            return val("SELECT JSON_UNQUOTE(JSON_EXTRACT(`accounts`, '$.bank')) FROM `users` WHERE `identifier` = ?", { r.identifier })
        end),
        photo = PV.profileGet and PV.profileGet(r.identifier).photo or '',
        job = val('SELECT `label` FROM `jobs` WHERE `name` = ?', { r.job }) or r.job,
        points = PV.pointsOf and PV.pointsOf(r.identifier) or START, maxPoints = START, licenses = holds(r.identifier),
        history = q('SELECT `kind`,`license`,`delta`,`motif`,`author`,`at` FROM `shado_pv_permis` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 20', { r.identifier }),
        vehicles = vehiclesWhere(('`%s` = ?'):format(V.owner), { r.identifier }),
        notes = q("SELECT `text`,`agent`,`at` FROM `shado_urssaf_notes` WHERE `scope` = 'pref' AND `ref` = ? ORDER BY `id` DESC LIMIT 20", { r.identifier }),
    }
end)

pref('prefNote', nil, function(u, p)
    local r, msg = P.person(p.id), text(p.text, 240)
    if not r or msg == '' then return fail('Observation vide.') end
    add("INSERT INTO `shado_urssaf_notes` (`scope`,`ref`,`text`,`agent`,`at`) VALUES ('pref',?,?,?,?)", { r.identifier, msg, u.name, os.time() })
    return ok({ msg = 'Observation ajoutée.' })
end)

-- Permis de conduire (mêmes tables que les tablettes police et justice).
local function logPermis(u, id, kind, license, delta, untilAt, motif)
    add('INSERT INTO `shado_pv_permis` (`identifier`,`kind`,`license`,`delta`,`until_at`,`motif`,`author`,`author_org`,`at`) VALUES (?,?,?,?,?,?,?,?,?)',
        { id, kind, license, delta, untilAt, motif, u.name, C.Job, os.time() })
end

local function removeLicense(id, key)
    run(('DELETE FROM `%s` WHERE `%s` = ? AND `%s` = ?'):format(L.table, L.owner, L.type), { id, key })
end

local NEED = { grant = 'delivrer', restore = 'restituer', suspend = 'suspendre', points = 'points', givePoints = 'restituer' }
pref('licenseAct', nil, function(u, p)
    local key = NEED[p.act]
    if not key then return fail('Action inconnue.') end
    if not can(u, key) then return fail('Grade insuffisant.') end
    local r = P.person(p.id)
    if not r then return fail('Personne introuvable.') end
    if r.identifier == u.id then return fail('Impossible sur votre propre dossier.') end
    local motif = text(p.motif, 300)
    if #motif < 3 then return fail('Indiquez le motif.') end
    local id = r.identifier
    local function done(msg)
        P.log(id, 'permis', msg .. ' (' .. motif .. ')', u.name, P.notify(id, msg, 'Préfecture'))
        return ok({ msg = msg })
    end
    if p.act == 'points' or p.act == 'givePoints' then
        local before, n = PV.pointsOf(id), int(p.points)
        local max = p.act == 'points' and math.min(before, D.maxPointsAtOnce or 6) or START - before
        if n < 1 or n > max then return fail(('Nombre de points invalide (%d au maximum).'):format(math.max(0, max))) end
        if p.act == 'givePoints' then
            logPermis(u, id, 'points_rendus', '', n, nil, motif)
            return done(('%d point(s) rendu(s).'):format(n))
        end
        logPermis(u, id, 'points', '', -n, nil, motif)
        if before - n <= 0 and L then
            for _, l in ipairs(holds(id)) do
                if l.valid then
                    removeLicense(id, l.key)
                    logPermis(u, id, 'invalidation', l.key, 0, nil, 'Solde de points nul : permis invalidé.')
                end
            end
        end
        return done(('%d point(s) retiré(s).'):format(n))
    end
    local lic = tostring(p.license or '')
    if not L or not LABEL[lic] then return fail('Type de permis invalide.') end
    local has = false
    for _, l in ipairs(holds(id)) do if l.key == lic then has = l.valid end end
    if p.act == 'suspend' then
        local months, max = int(p.months), D.maxSuspensionMonths or 36
        if not has then return fail('Cette personne ne détient pas ce permis.') end
        if months < 1 or months > max then return fail(('Durée de 1 à %d mois.'):format(max)) end
        removeLicense(id, lic)
        logPermis(u, id, 'suspension', lic, 0, os.time() + months * 30 * 86400, motif)
        return done(('%s : suspendu %d mois.'):format(LABEL[lic], months))
    end
    if has then return fail('Ce permis est déjà valide.') end
    local blocked = val("SELECT 1 FROM `shado_pv_permis` WHERE `identifier` = ? AND `license` = ? AND `closed` = 0 AND `kind` IN ('retention','suspension','annulation')", { id, lic })
    if p.act == 'grant' and blocked then return fail('Permis sous le coup d\'une mesure : utilisez « Restituer ».') end
    if PV.pointsOf(id) <= 0 then
        if p.act == 'grant' then
            logPermis(u, id, 'reset', '', 0, nil, motif)
        else
            return fail('Solde de points nul : la personne doit repasser son permis.')
        end
    end
    run(('INSERT INTO `%s` (`%s`,`%s`) VALUES (?,?)'):format(L.table, L.type, L.owner), { lic, id })
    run("UPDATE `shado_pv_permis` SET `closed` = 1 WHERE `identifier` = ? AND `license` = ? AND `closed` = 0 AND `kind` IN ('retention','suspension','annulation')", { id, lic })
    logPermis(u, id, p.act == 'grant' and 'delivrance' or 'restitution', lic, 0, nil, motif)
    return done(('%s : %s.'):format(LABEL[lic], p.act == 'grant' and 'délivré' or 'restitué'))
end)

-- Cartes grises / véhicules.
local function findVehicle(plate)
    local k = norm(plate)
    if #k < 2 then return nil end
    return vehiclesWhere(PLATE_SQL:format(V.plate) .. ' = ?', { k })[1], k
end

pref('vehicleSearch', nil, function(_, p)
    local k = norm(p.q)
    if #k < 2 then return { list = {} } end
    local list = vehiclesWhere(PLATE_SQL:format(V.plate) .. ' LIKE ?', { '%' .. k .. '%' })
    for _, v in ipairs(list) do
        local r = P.person(v.owner)
        v.ownerName = r and P.fullName(r.firstname, r.lastname) or 'Société ou inconnu'
    end
    return { list = list }
end)

pref('vehicle', nil, function(_, p)
    local v, k = findVehicle(p.plate)
    if not v then return fail('Véhicule introuvable.') end
    local r = P.person(v.owner)
    v.ownerName = r and P.fullName(r.firstname, r.lastname) or 'Société ou inconnu'
    v.insurance = one('SELECT `insurer`,`policy`,`status`,`valid_until` FROM `shado_pv_siv_insur` WHERE `plate_k` = ?', { k })
    v.opposition = q("SELECT `id`,`kind`,`motif`,`by_name`,`at` FROM `shado_pv_siv_flags` WHERE `plate_k` = ? AND `status` = 'active'", { k })
    v.history = q("SELECT `text`,`agent`,`at` FROM `shado_urssaf_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 15", { 'veh:' .. k })
    return v
end)

pref('vehicleTransfer', 'immatriculation', function(u, p)
    local v, k = findVehicle(p.plate)
    local r = P.person(p.owner)
    if not v or not r then return fail('Véhicule ou titulaire introuvable.') end
    if v.owner == r.identifier then return fail('Cette personne est déjà titulaire.') end
    if v.owner == u.id or r.identifier == u.id then return fail('Impossible pour vous-même.') end
    if v.flags > 0 or v.pound then return fail('Mutation bloquée : opposition ou fourrière en cours.') end
    if run(('UPDATE `%s` SET `%s` = ? WHERE `%s` = ? AND `%s` = ?'):format(V.table, V.owner, V.plate, V.owner), { r.identifier, v.plate, v.owner }) < 1 then
        return fail('Mutation impossible.')
    end
    local msg = ('Carte grise %s : nouveau titulaire %s'):format(v.plate, P.fullName(r.firstname, r.lastname))
    P.log('veh:' .. k, 'carte grise', msg, u.name, true)
    P.log(r.identifier, 'carte grise', msg, u.name, P.notify(r.identifier, msg, 'Préfecture'))
    return ok({ msg = 'Mutation enregistrée.' })
end)

pref('vehicleInsurance', 'assurance', function(u, p)
    local v, k = findVehicle(p.plate)
    local insurer = text(p.insurer, 60)
    if not v or insurer == '' then return fail('Indiquez l\'assureur.') end
    local status = (p.status == 'expiree' or p.status == 'resiliee') and p.status or 'valide'
    run([[INSERT INTO `shado_pv_siv_insur` (`plate_k`,`insurer`,`policy`,`valid_until`,`status`,`set_by`,`at`) VALUES (?,?,?,NULL,?,?,?)
        ON DUPLICATE KEY UPDATE `insurer` = VALUES(`insurer`), `policy` = VALUES(`policy`), `valid_until` = NULL, `status` = VALUES(`status`), `set_by` = VALUES(`set_by`), `at` = VALUES(`at`)]],
        { k, insurer, text(p.policy, 40), status, u.name, os.time() })
    P.log('veh:' .. k, 'assurance', ('%s : %s (%s)'):format(v.plate, insurer, status), u.name, true)
    return ok({ msg = 'Assurance enregistrée.' })
end)

pref('vehicleOppose', 'opposition', function(u, p)
    local v, k = findVehicle(p.plate)
    local motif = text(p.motif, 300)
    if not v or #motif < 3 then return fail('Indiquez le motif.') end
    add("INSERT INTO `shado_pv_siv_flags` (`plate_k`,`plate`,`kind`,`motif`,`by_name`,`by_org`,`at`) VALUES (?,?,'opposition',?,?,?,?)",
        { k, v.plate, motif, u.name, C.Job, os.time() })
    P.log('veh:' .. k, 'opposition', v.plate .. ' : opposition (' .. motif .. ')', u.name, true)
    return ok({ msg = 'Opposition inscrite.' })
end)

pref('vehicleLift', 'opposition', function(u, p)
    local f = one("SELECT * FROM `shado_pv_siv_flags` WHERE `id` = ? AND `status` = 'active' AND `by_org` = ?", { int(p.id), C.Job })
    if not f then return fail('Seules les oppositions de la préfecture peuvent être levées ici.') end
    run("UPDATE `shado_pv_siv_flags` SET `status` = 'lifted', `lifted_by` = ?, `lifted_at` = ? WHERE `id` = ?", { u.name, os.time(), f.id })
    P.log('veh:' .. f.plate_k, 'opposition', f.plate .. ' : opposition levée', u.name, true)
    return ok({ msg = 'Opposition levée.' })
end)

-- Impression des titres remis au citoyen.
pref('prefPrint', nil, function(u, p)
    local doc
    if p.kind == 'carte' then
        local v = findVehicle(p.plate)
        local r = v and P.person(v.owner)
        if not r then return fail('Titulaire introuvable.') end
        doc = { title = 'Certificat d\'immatriculation', number = v.plate, sections = { { title = 'Titulaire', kv = { { 'Nom', P.fullName(r.firstname, r.lastname) }, { 'Immatriculation', v.plate } } } } }
    else
        local r = P.person(p.id)
        if not r then return fail('Personne introuvable.') end
        local rows = {}
        for _, l in ipairs(holds(r.identifier)) do rows[#rows + 1] = { l.label, l.valid and 'Valide' or 'Non détenu' } end
        doc = { title = 'Relevé de permis de conduire', number = 'PREF-' .. os.date('%y%m%d%H%M'), sections = {
            { title = 'Titulaire', kv = { { 'Nom', P.fullName(r.firstname, r.lastname) }, { 'Points', ('%d / %d'):format(PV.pointsOf(r.identifier), START) } } },
            { title = 'Catégories', table = { cols = { 'Permis', 'État' }, rows = rows } } } }
    end
    doc.kind, doc.head = 'releve', { 'RÉPUBLIQUE FRANÇAISE', 'Préfecture — Parislife' }
    doc.meta = { { 'Date', os.date('%d/%m/%Y') }, { 'Agent', u.name } }
    doc.signatures = { { label = 'Le préfet', name = u.name } }
    doc.item = ConfigUrssaf.ItemDocument
    local id, err = PV.documents.issue(u.src, { identifier = u.id, name = u.name }, doc)
    if not id then return fail(err) end
    return ok({ msg = 'Document imprimé : il est dans votre inventaire.' })
end)

-- Journal des entreprises : argent des comptes société, recrutements, grades et départs.
MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_urssaf_company_log` (
        `id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `job` VARCHAR(60) NOT NULL, `kind` VARCHAR(16) NOT NULL,
        `text` VARCHAR(220) NOT NULL, `amount` BIGINT NOT NULL DEFAULT 0, `at` INT UNSIGNED NOT NULL,
        PRIMARY KEY (`id`), KEY `idx_job` (`job`, `id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
    run('DELETE FROM `shado_urssaf_company_log` WHERE `at` < ?', { os.time() - 60 * 86400 })
end)

local function record(job, kind, msg, amount)
    if not job or job == 'unemployed' then return end
    MySQL.insert('INSERT INTO `shado_urssaf_company_log` (`job`,`kind`,`text`,`amount`,`at`) VALUES (?,?,?,?,?)',
        { job, kind, text(msg, 220), amount or 0, os.time() })
end

local function nameOf(identifier)
    local r = P.person(identifier)
    return r and P.fullName(r.firstname, r.lastname) or identifier
end

local function changed(name, job, grade, oldJob, oldGrade, label)
    if job ~= oldJob then
        record(oldJob, 'depart', name .. ' : a quitté l\'entreprise (licenciement ou démission)')
        record(job, 'recrutement', ('%s : recruté (%s)'):format(name, label))
    elseif grade ~= oldGrade then
        local up = grade > oldGrade
        record(job, up and 'promotion' or 'retrogradation', ('%s : %s (%s)'):format(name, up and 'promu' or 'rétrogradé', label))
    end
end

AddEventHandler('esx:setJob', function(src, job, lastJob)
    local x = ESX.GetPlayerFromId(src)
    if not x or not job or not lastJob then return end
    changed(x.getName(), job.name, job.grade, lastJob.name, lastJob.grade, job.grade_label or job.grade)
end)

-- Joueur hors ligne : appelé par la tablette avant l'écriture en base.
function PV.staffChange(identifier, job, grade)
    local r = P.person(identifier)
    if not r then return end
    changed(nameOf(identifier), job, int(grade), r.job, int(r.job_grade), 'grade ' .. int(grade))
end

local balances = {}
CreateThread(function()
    Wait(15000)
    while true do
        if GetResourceState('esx_addonaccount') == 'started' then
            local ok, err = pcall(function()
                for _, j in ipairs(q("SELECT `name` FROM `addon_account` WHERE `shared` = 1 AND `name` LIKE 'society\\_%'")) do
                    local job = j.name:sub(9)
                    local acc = P.sharedAccount(j.name)
                    if acc and acc.money then
                        local now, old = int(acc.money), balances[job]
                        if old and now ~= old then
                            local diff = now - old
                            record(job, diff > 0 and 'entree' or 'sortie', ('%s de %d € (solde : %d €)'):format(diff > 0 and 'Entrée' or 'Sortie', math.abs(diff), now), diff)
                        end
                        balances[job] = now
                    end
                end
            end)
            if not ok then print(('^1[urssaf] journal entreprises : %s^7'):format(tostring(err))) end
        end
        Wait(10000)
    end
end)

P.action('companyLog', nil, function(_, p)
    local job, kind = text(p.job, 60), text(p.kind, 16)
    local sql, args = 'SELECT l.`job`, l.`kind`, l.`text`, l.`at` FROM `shado_urssaf_company_log` l WHERE 1=1', {}
    if job ~= '' then sql = sql .. ' AND l.`job` = ?' args[#args + 1] = job end
    if kind == 'argent' then sql = sql .. " AND l.`kind` IN ('entree','sortie')"
    elseif kind == 'personnel' then sql = sql .. " AND l.`kind` NOT IN ('entree','sortie')" end
    local companies, labels = {}, {}
    for _, j in ipairs(q('SELECT `name`,`label` FROM `jobs` ORDER BY `label`')) do
        labels[j.name] = j.label
        if not P.excluded(j.name) then companies[#companies + 1] = { job = j.name, label = j.label } end
    end
    local list = q(sql .. ' ORDER BY l.`id` DESC LIMIT 150', args)
    for _, r in ipairs(list) do r.company = labels[r.job] or r.job end
    return { list = list, companies = companies }
end)
