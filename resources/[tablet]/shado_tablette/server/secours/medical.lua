local function patientsAccess(a) return a.canPatients or a.canMedical end

local function identity(x)
    local first, last = x.get('firstName'), x.get('lastName')
    return {
        name = x.getName(), firstname = first, lastname = last,
        dateofbirth = x.get('dateofbirth'), sex = x.get('sex'), phone_number = LBP.number(x.source),
    }
end

function PlayersAround(src, radius)
    local me = GetEntityCoords(GetPlayerPed(src))
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= src then
            local c = GetEntityCoords(GetPlayerPed(id))
            local dx, dy, dz = c.x - me.x, c.y - me.y, c.z - me.z
            local d = math.sqrt(dx * dx + dy * dy + dz * dz)
            local x = d <= radius and ESX.GetPlayerFromId(id)
            if x then out[#out + 1] = { id = id, x = x, dist = math.floor(d * 10 + 0.5) / 10 } end
        end
    end
    table.sort(out, function(p, q) return p.dist < q.dist end)
    return out
end

Actions.nearbyPlayers = function(a)
    local list = {}
    for _, p in ipairs(PlayersAround(a.src, ConfigSec.PatientNearbyDistance or 5.0)) do
        local i = identity(p.x)
        i.dist = p.dist
        list[#list + 1] = i
    end
    return Ok({ list = list })
end

Actions.citizenSearch = function(_, d)
    local s = Str(d.search, 50)
    if #s < 2 then return Ok({ rows = {} }) end
    local cols = { 'firstname', 'lastname' }
    cols[#cols + 1] = 'identifier'
    for _, c in ipairs({ 'dateofbirth', 'sex' }) do
        if T.userColumns[c] then cols[#cols + 1] = c end
    end
    local like = '%' .. s .. '%'
    local rows = MySQL.query.await(('SELECT %s FROM users WHERE CONCAT(firstname, \' \', lastname) LIKE ? OR CONCAT(lastname, \' \', firstname) LIKE ? LIMIT 8')
        :format(table.concat(cols, ', ')), { like, like })
    for _, r in ipairs(rows or {}) do
        r.phone_number, r.identifier = LBP.number(r.identifier), nil
    end
    return Ok({ rows = rows or {} })
end

Actions.saveBilan = function(a, d)
    local data = d.data
    if type(data) ~= 'table' or #json.encode(data) > 40000 then return Fail('Bilan invalide ou trop volumineux.') end
    local v = data.victime or {}
    local victime = Str((Str(v.nom, 60) .. ' ' .. Str(v.prenom, 60)), 110)
    if victime == '' then victime = 'X (inconnue)' end

    local inter
    local iid = tonumber(data.interventionId)
    if iid then
        inter = T.inters[iid] or MySQL.single.await('SELECT id, numero FROM shado_sec_interventions WHERE id = ?', { iid })
    end
    local dossier = tonumber(data.dossierId)
    if not dossier and Str(v.nom) ~= '' and Str(v.prenom) ~= '' then
        dossier = MySQL.scalar.await('SELECT id FROM shado_sec_dossiers WHERE nom = ? AND prenom = ? LIMIT 1', { Str(v.nom, 60), Str(v.prenom, 60) })
    end
    MySQL.insert.await(
        'INSERT INTO shado_sec_bilans (intervention_id, numero, dossier_id, victime, author, job, created_at, data) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { inter and inter.id, inter and inter.numero, dossier, victime, a.name, a.jobKey, Now(), json.encode(data) })
    local live = inter and T.inters[inter.id]
    if live then
        AddTimeline(live, ('Bilan %s transmis par %s'):format(victime, a.name))
        SaveInter(live); Sync()
    end
    return Ok()
end

Actions.bilans = function(_, d)
    local s = '%' .. Str(d.search, 60) .. '%'
    local rows = MySQL.query.await([[SELECT id, victime, numero, author, created_at FROM shado_sec_bilans
        WHERE victime LIKE ? OR COALESCE(numero, '') LIKE ? OR author LIKE ? ORDER BY id DESC LIMIT 100]], { s, s, s })
    return Ok({ rows = rows or {} })
end

Actions.bilan = function(_, d)
    local row = MySQL.single.await('SELECT * FROM shado_sec_bilans WHERE id = ?', { tonumber(d.id) })
    if not row then return Fail('Bilan introuvable.') end
    row.data = Decode(row.data)
    return Ok({ bilan = row })
end

Actions.dossiers = function(a, d)
    if not patientsAccess(a) then return Fail('Accès réservé.') end
    local s = '%' .. Str(d.search, 60) .. '%'
    local rows = MySQL.query.await([[SELECT id, nom, prenom, dob FROM shado_sec_dossiers
        WHERE CONCAT(nom, ' ', prenom) LIKE ? OR CONCAT(prenom, ' ', nom) LIKE ? OR telephone LIKE ? ORDER BY nom, prenom LIMIT 100]], { s, s, s })
    return Ok({ rows = rows or {} })
end

Actions.dossier = function(a, d)
    if not patientsAccess(a) then return Fail('Accès réservé.') end
    local row = MySQL.single.await('SELECT * FROM shado_sec_dossiers WHERE id = ?', { tonumber(d.id) })
    if not row then return Fail('Dossier introuvable.') end
    local docs = {}
    for _, doc in ipairs(MySQL.query.await('SELECT * FROM shado_sec_documents WHERE dossier_id = ? ORDER BY id DESC', { row.id }) or {}) do
        local medical = doc.type == 'ordonnance' or doc.type == 'certificat' or doc.type == 'hospitalisation'
        if not medical or a.canMedical then
            doc.data = Decode(doc.data)
            docs[#docs + 1] = doc
        end
    end
    local bilans = MySQL.query.await('SELECT id, numero, author, created_at FROM shado_sec_bilans WHERE dossier_id = ? ORDER BY id DESC', { row.id })
    return Ok({ dossier = row, documents = docs, bilans = bilans or {} })
end

local function dossierFields(d)
    return {
        Str(d.dob, 20), Str(d.sexe, 10), Str(d.groupe, 10), Str(d.telephone, 30), Str(d.allergies, 800), Str(d.antecedents, 2000),
    }
end

Actions.createDossier = function(a, d)
    if not patientsAccess(a) then return Fail('Accès réservé.') end
    local nom, prenom = Str(d.nom, 55), Str(d.prenom, 55)
    if nom == '' or prenom == '' then return Fail('Nom et prénom obligatoires.') end
    local f = dossierFields(d)
    local id = MySQL.insert.await(
        'INSERT INTO shado_sec_dossiers (nom, prenom, dob, sexe, groupe, telephone, allergies, antecedents, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { nom, prenom, f[1], f[2], f[3], f[4], f[5], f[6], Now() })
    return Ok({ id = id })
end

Actions.updateDossier = function(a, d)
    if not patientsAccess(a) then return Fail('Accès réservé.') end
    local f = dossierFields(d)
    f[#f + 1] = Now()
    f[#f + 1] = tonumber(d.id)
    MySQL.query.await('UPDATE shado_sec_dossiers SET dob = ?, sexe = ?, groupe = ?, telephone = ?, allergies = ?, antecedents = ?, created_at = ? WHERE id = ?', f)
    return Ok()
end

local DOC_TYPES = { priseencharge = false, decharge = false, note = false, ordonnance = true, certificat = true, hospitalisation = true }

Actions.addDocument = function(a, d)
    if not patientsAccess(a) then return Fail('Accès réservé.') end
    local medical = DOC_TYPES[d.type]
    if medical == nil then return Fail('Type de document inconnu.') end
    if medical and not a.canMedical then return Fail('Document réservé au personnel médical.') end
    local id = tonumber(d.dossierId)
    if not id or not MySQL.scalar.await('SELECT id FROM shado_sec_dossiers WHERE id = ?', { id }) then return Fail('Dossier introuvable.') end
    local data = List(d.data)
    if #json.encode(data) > 12000 then return Fail('Document trop long.') end
    local signer = Str(d.doctor, 90)
    MySQL.insert.await('INSERT INTO shado_sec_documents (dossier_id, type, doctor, created_at, data) VALUES (?, ?, ?, ?, ?)',
        { id, d.type, signer ~= '' and signer or a.name, Now(), json.encode(data) })
    return Ok()
end

Actions.deleteDocument = function(a, d)
    if not patientsAccess(a) or not a.isManager then return Fail('Action réservée à l\'encadrement.') end
    local doc = MySQL.single.await('SELECT type FROM shado_sec_documents WHERE id = ?', { tonumber(d.id) })
    if not doc then return Fail('Document introuvable.') end
    if DOC_TYPES[doc.type] and not a.canMedical then return Fail('Document réservé au personnel médical.') end
    MySQL.query.await('DELETE FROM shado_sec_documents WHERE id = ?', { tonumber(d.id) })
    return Ok()
end
