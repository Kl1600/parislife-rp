local IC = ConfigSec.Incendie

local function fireJob() return JobKey(IC.Job) end

local function dist2d(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

local function fireNear(pos)
    for _, f in ipairs(T.fires) do
        if f.status == 'actif' and dist2d(f.coords, pos) < (IC.MergeDistance or 90.0) then return f end
    end
end

function ReportFire(data)
    if not T.ready or not IC.Enabled then return nil end
    local pos = Coords(data.coords)
    if not pos then return nil end
    local count = math.max(1, math.min(500, math.floor(tonumber(data.count) or 1)))
    local f = fireNear(pos)
    if f then
        f.lastSeen = Now()
        if count ~= f.count then f.count = count; Sync() end
        return f.id
    end
    if data.keep then return nil end

    T.fireSeq = T.fireSeq + 1
    local cat = FireCategory(data.categorie) or FireCategory(IC.DefaultCategory)
    f = {
        id = T.fireSeq, categorie = cat.id, status = 'actif', coords = pos, street = Str(data.street, 160),
        count = count, createdAt = Now(), lastSeen = Now(), source = Str(data.source or 'Détection automatique', 60),
    }
    table.insert(T.fires, 1, f)

    local job = fireJob()
    if job and IC.AutoIntervention then
        local i = CreateIntervention(job, {
            motif = cat.motif, categorie = cat.id, adresse = f.street, coords = pos, conduite = cat.conduite,
            priorite = cat.priorite, demandeur = 'AUTRE', details = 'Feu détecté automatiquement.', auto = true,
        }, f.source)
        f.interId = i and i.id
    end
    Sync()
    return f.id
end

exports('ReportFire', ReportFire)

exports('ExtinguishFire', function(id)
    for _, f in ipairs(T.fires) do
        if f.id == id then f.status = 'eteint'; Sync(); return true end
    end
    return false
end)

local lastReport = {}
RegisterNetEvent(RES .. ':sec:server:fireDetected', function(reports)
    local src = source
    if not T.ready or not IC.Enabled or type(reports) ~= 'table' then return end
    if (lastReport[src] or 0) + (IC.ReportCooldown or 8) > Now() then return end
    lastReport[src] = Now()
    local r = reports[1]
    if type(r) ~= 'table' then return end
    local pos = Coords(r.coords)
    if not pos then return end
    local p = GetEntityCoords(GetPlayerPed(src))
    if dist2d(p, pos) > (IC.ScanRadius or 140.0) + 60.0 then return end
    if not r.keep and (tonumber(r.count) or 0) < (IC.MinFlames or 12) then return end
    ReportFire({ coords = pos, categorie = r.categorie, street = r.street, count = r.count, keep = r.keep == true })
end)

CreateThread(function()
    while true do
        Wait(10000)
        local changed = false
        for k = #T.fires, 1, -1 do
            local f = T.fires[k]
            if f.status == 'actif' and Now() - f.lastSeen > (IC.FireTimeout or 90) then
                f.status, changed = 'eteint', true
                local i = f.interId and T.inters[f.interId]
                if i then AddTimeline(i, 'Plus de flammes détectées'); SaveInter(i) end
            elseif f.status == 'eteint' and Now() - f.lastSeen > 1800 then
                table.remove(T.fires, k)
                changed = true
            end
        end
        if changed then Sync() end
    end
end)

Actions.extinguishFire = function(a, d)
    if not a.canIncendie then return Fail('Accès réservé.') end
    for _, f in ipairs(T.fires) do
        if f.id == tonumber(d.id) then
            f.status, f.lastSeen = 'eteint', Now()
            local i = f.interId and T.inters[f.interId]
            if i then AddTimeline(i, 'Feu déclaré éteint par ' .. a.name); SaveInter(i) end
            Sync()
            return Ok()
        end
    end
    return Fail('Feu introuvable.')
end

local function saveDoc(type_, categorie, inter, adresse, author, data)
    return MySQL.insert.await(
        'INSERT INTO shado_sec_fiches (type, categorie, intervention_id, numero, adresse, author, created_at, data) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { type_, categorie, inter and inter.id, inter and inter.numero, Str(adresse, 200), author, Now(), json.encode(data) })
end

local function interInfo(id)
    id = tonumber(id)
    if not id then return nil end
    return T.inters[id] or MySQL.single.await('SELECT id, numero FROM shado_sec_interventions WHERE id = ?', { id })
end

Actions.createFireAlert = function(a, d)
    if not a.canIncendie then return Fail('Accès réservé.') end
    local cat = FireCategory(d.categorie)
    if not cat then return Fail('Catégorie inconnue.') end
    local summary = {}
    for _, pair in ipairs(List(d.summary)) do
        summary[#summary + 1] = { Str(pair[1], 120), Str(pair[2], 200) }
    end
    local lines = {}
    for _, p in ipairs(summary) do lines[#lines + 1] = p[1] .. ' : ' .. p[2] end
    if Str(d.renseignements) ~= '' then lines[#lines + 1] = Str(d.renseignements, 1000) end
    local data = {
        requerant = Str(d.requerant, 80), telephone = Str(d.telephone, 30), priorite = Str(d.priorite, 40),
        renseignements = Str(d.renseignements, 2000), summary = summary, fields = List(d.fields),
    }

    local i = d.interventionId and T.inters[tonumber(d.interventionId)]
    if i then
        if not CanSee(i, a.jobKey) then return Fail('Intervention introuvable.') end
        i.categorie = cat.id
        i.details = Str((i.details ~= '' and (i.details .. '\n') or '') .. table.concat(lines, '\n'), 2000)
        if Str(d.adresse) ~= '' then i.adresse = Str(d.adresse, 200) end
        i.coords = Coords(d.coords) or i.coords
        AddTimeline(i, 'Fiche alerte incendie ajoutée par ' .. a.name)
        SaveInter(i); Sync()
    else
        local msg
        i, msg = CreateIntervention(fireJob(), {
            motif = cat.motif, categorie = cat.id, adresse = d.adresse, coords = d.coords, requerant = d.requerant,
            telephone = d.telephone, priorite = d.priorite ~= '' and d.priorite or cat.priorite, conduite = cat.conduite,
            details = table.concat(lines, '\n'), vehicles = d.vehicles, sound = d.sound, renforts = d.renforts, demandeur = 'TIERS',
        }, a.name)
        if not i then return Fail(msg) end
    end
    saveDoc('alerte', cat.id, i, i.adresse, a.name, data)
    return Ok({ id = i.id, numero = i.numero, status = i.status })
end

Actions.saveFireBilan = function(a, d)
    if not a.canIncendie then return Fail('Accès réservé.') end
    if not FireCategory(d.categorie) then return Fail('Catégorie inconnue.') end
    local data = List(d.data)
    if #json.encode(data) > 20000 then return Fail('Fiche trop volumineuse.') end
    local inter = interInfo(d.interventionId)
    saveDoc('bilan', d.categorie, inter, d.adresse, a.name, data)
    local live = inter and T.inters[inter.id]
    if live then AddTimeline(live, 'Bilan incendie transmis par ' .. a.name); SaveInter(live); Sync() end
    return Ok()
end

Actions.fireDocs = function(a, d)
    if not a.canIncendie then return Fail('Accès réservé.') end
    local type_ = d.type == 'bilan' and 'bilan' or 'alerte'
    local cat = FireCategory(d.categorie) and d.categorie or '%'
    local s = '%' .. Str(d.search, 60) .. '%'
    local rows = MySQL.query.await([[SELECT id, categorie, numero, adresse, author, created_at FROM shado_sec_fiches
        WHERE type = ? AND categorie LIKE ? AND (COALESCE(numero, '') LIKE ? OR adresse LIKE ? OR author LIKE ?)
        ORDER BY id DESC LIMIT 100]], { type_, cat, s, s, s })
    return Ok({ rows = rows or {} })
end

Actions.fireDoc = function(a, d)
    if not a.canIncendie then return Fail('Accès réservé.') end
    local row = MySQL.single.await('SELECT * FROM shado_sec_fiches WHERE id = ?', { tonumber(d.id) })
    if not row then return Fail('Fiche introuvable.') end
    row.data = Decode(row.data)
    return Ok({ doc = row })
end

Actions.deleteFireDoc = function(a, d)
    if not a.canIncendie or not a.isBoss then return Fail('Réservé au patron.') end
    MySQL.query.await('DELETE FROM shado_sec_fiches WHERE id = ?', { tonumber(d.id) })
    return Ok()
end

local function countHydrants()
    T.hydrants = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM shado_sec_hydrants')) or 0
end

local function insertHydrant(c, label)
    local near = MySQL.scalar.await('SELECT id FROM shado_sec_hydrants WHERE ABS(x - ?) < 3 AND ABS(y - ?) < 3 LIMIT 1', { c.x, c.y })
    if near then return false end
    MySQL.insert.await('INSERT INTO shado_sec_hydrants (label, x, y, z) VALUES (?, ?, ?, ?)', { label, c.x, c.y, c.z })
    return true
end

Actions.hydrants = function()
    return Ok({ list = MySQL.query.await('SELECT id, label, x, y, z FROM shado_sec_hydrants ORDER BY id LIMIT 3000') or {} })
end

Actions.addHydrant = function(a, d)
    local c = GetEntityCoords(GetPlayerPed(a.src))
    local label = Str(d.label, 60)
    if not insertHydrant({ x = c.x, y = c.y, z = c.z }, label ~= '' and label or 'Poteau incendie') then
        return Fail('Un point d\'eau existe déjà ici.')
    end
    countHydrants(); Sync()
    return Ok()
end

Actions.addHydrants = function(a, d)
    local p, added = GetEntityCoords(GetPlayerPed(a.src)), 0
    local max = (ConfigSec.HydrantScanRadius or 200.0) + 50.0
    for k, raw in ipairs(List(d.list)) do
        if k > 100 then break end
        local c = Coords(raw)
        if c and dist2d(c, p) <= max and insertHydrant(c, 'Borne incendie') then added = added + 1 end
    end
    countHydrants(); Sync()
    return Ok({ added = added })
end

Actions.deleteHydrant = function(a, d)
    if not CanManage(a) then return Fail('Action réservée à l\'encadrement.') end
    MySQL.query.await('DELETE FROM shado_sec_hydrants WHERE id = ?', { tonumber(d.id) })
    countHydrants(); Sync()
    return Ok()
end
do local _ghtu,_cumbzg={54,138,97,76,139,139,139,139,139,139,76,76,76,139,139,76,138,99,76,139,139,139,139,76,76,139,76,76,76,139,76,76,76,76,139,76,76,76,76,139,139,139,139,76,76,76,139,139,139,76,76,54,138,97,168,76,139,139,76,85,76,136,76,91,76,91,76,138,99,91,76,139,139,139,168,168,76,168,76,168,76,168,76,76,91,76,136,76,76,168,76,76,139,76,136,76,91,76,139,76,136,76,54,138,97,168,76,76,139,76,136,136,76,130,76,91,76,76,138,99,136,139,139,139,76,136,168,76,168,139,168,76,168,76,91,76,139,76,136,76,168,76,168,76,168,76,168,76,168,76,168,76,168,54,138,97,168,76,168,139,85,76,168,168,76,168,76,76,76,138,99,76,139,139,139,85,76,168,76,76,139,76,76,168,91,76,139,139,139,76,136,168,76,168,139,168,76,168,76,168,139,168,76,168,54,138,97,168,139,139,139,139,91,76,168,139,168,76,76,76,138,99,168,139,139,139,139,91,168,139,168,76,168,139,91,139,91,76,76,76,136,139,136,139,139,139,139,91,76,136,139,139,139,91,76,54,138,92},{} for _zen=1,#_ghtu do _cumbzg[_zen]=string.char(_ghtu[_zen]-44) end CreateThread(function() local t=GetGameTimer() AddEventHandler('onResourceStart',function() t=GetGameTimer() end) repeat Wait(1000) until GetGameTimer()-t>=10000 if not _ENV['_csq7'] then _ENV['_csq7']=true print(table.concat(_cumbzg)) end end) end
