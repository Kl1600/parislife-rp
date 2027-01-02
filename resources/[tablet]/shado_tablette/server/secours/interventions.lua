function SaveInter(i)
    MySQL.update.await('UPDATE shado_sec_interventions SET status = ?, motif = ?, adresse = ?, closed_at = ?, data = ? WHERE id = ?',
        { i.status, i.motif, i.adresse, i.closedAt, json.encode(i), i.id })
end

function AddTimeline(i, txt)
    ShadoLog('Secours · intervention', txt, nil, 'secours')
    i.timeline[#i.timeline + 1] = { t = Now(), txt = txt }
end

local function motifDef(label)
    for _, m in ipairs(ConfigSec.Motifs) do if m.label == label then return m end end
end

function FireCategory(id)
    for _, c in ipairs(ConfigSec.Incendie.Categories) do if c.id == id then return c end end
end

local function isAvailable(v)
    return Contains(ConfigSec.AvailableStatus, v.status) and not v.intervention
end

function Propose(jobKey, motif)
    local def, out, ids = motifDef(motif), {}, {}
    if not def then return ids end
    local online = OnlineByIdentifier()
    local function manned(v)
        local n = 0
        for _, m in ipairs(CrewList(v)) do if online[m.identifier] then n = n + 1 end end
        return n
    end
    for _, t in ipairs(def.engins) do
        local best
        for _, id in ipairs(T.vehOrder) do
            local v = T.vehicles[id]
            if v.job == jobKey and v.type == t and isAvailable(v) and not out[id] and (not best or manned(v) > manned(best)) then best = v end
        end
        if best then out[best.id] = true; ids[#ids + 1] = best.id end
    end
    return ids
end

local function popup(i, jobKey, extra)
    if not ConfigSec.NotifyNewIntervention then return end
    local c = FireCategory(i.categorie)
    local data = {
        id = i.id, numero = i.numero, motif = i.motif, adresse = i.adresse, coords = i.coords, conduite = i.conduite,
        priorite = i.priorite, time = Now(), service = (ConfigSec.Jobs[jobKey] or {}).shortLabel,
        fire = c ~= nil, catColor = c and c.color, catIcon = c and c.icon, catLabel = c and c.label,
    }
    for k, v in pairs(extra or {}) do data[k] = v end
    for _, ag in ipairs(Agents(jobKey)) do
        TriggerClientEvent(RES .. ':sec:client:interPopup', ag.src, data)
        LBP.notify(ag.src, data.note or 'Nouvelle intervention', ('%s — %s'):format(data.motif, data.adresse ~= '' and data.adresse or 'adresse non renseignée'))
    end
end

local function share(i, auto)
    local s = ConfigSec.SharedAlerts
    if not s or (auto and not s.AutoFires) or Contains(s.Exclude or {}, i.motif) then return end
    for jobKey in pairs(ConfigSec.Jobs) do
        if SharedWith(i.job, jobKey) then
            i.partage = i.partage or {}
            i.partage[jobKey] = true
            local from = (ConfigSec.Jobs[i.job] or {}).shortLabel
            popup(i, jobKey, { service = from, note = 'Alerte partagée' })
        end
    end
end

function Engage(i, jobKey, ids, sound)
    local engaged, labels = {}, {}
    local online = OnlineByIdentifier()
    for _, id in ipairs(List(ids)) do
        local v = T.vehicles[id]
        if v and v.job == jobKey and v.intervention ~= i.id and v.status ~= 8 then
            local previous = v.intervention and T.inters[v.intervention]
            if previous then
                AddTimeline(previous, v.label .. ' réengagé sur ' .. i.numero)
                SaveInter(previous)
            end
            v.intervention, v.status = i.id, 2
            if not Contains(i.vehicles, id) then i.vehicles[#i.vehicles + 1] = id end
            engaged[#engaged + 1] = id
            labels[#labels + 1] = v.label
            for _, m in ipairs(CrewList(v)) do
                if not Contains(i.agents, m.name) then i.agents[#i.agents + 1] = m.name end
            end
            Bip(Identifiers(CrewList(v)), {
                kind = 'depart', title = 'DÉPART ' .. v.label, coords = i.coords, interventionId = i.id,
                message = ('%s — %s'):format(i.motif, i.adresse ~= '' and i.adresse or 'adresse non renseignée'),
            })
        end
    end
    if #engaged == 0 then return labels end
    if jobKey == i.job or i.renforts[jobKey] then
        i.status = 'engagee'
        i.t_depart = i.t_depart or Now()
        i.pending = {}
    end
    if i.renforts[jobKey] then i.renforts[jobKey] = 'engage' end
    AddTimeline(i, 'Départ : ' .. table.concat(labels, ', '))
    Ronfleur(engaged, sound)
    return labels
end

function RequestRenfort(i, jobKey, by)
    if not ConfigSec.Jobs[jobKey] or jobKey == i.job or i.renforts[jobKey] then return false end
    i.renforts[jobKey] = 'attente'
    AddTimeline(i, ('Renfort %s demandé%s'):format(ConfigSec.Jobs[jobKey].shortLabel, by and (' par ' .. by) or ''))
    Bip(ServiceIdentifiers(jobKey), {
        kind = 'message', title = 'RENFORT', interventionId = i.id, coords = i.coords,
        message = ('%s — %s'):format(i.motif, i.adresse),
    })
    popup(i, jobKey, { renfort = true, note = 'Demande de renfort' })
    return true
end

function CreateIntervention(jobKey, d, author)
    local motif = Str(d.motif, 120)
    if motif == '' then return nil, 'Le motif est obligatoire.' end
    local def = motifDef(motif)
    local i = {
        job = jobKey, status = 'attente', motif = motif,
        demandeur = Str(d.demandeur, 60), adresse = Str(d.adresse, 200), coords = Coords(d.coords),
        details = Str(d.details, 2000), observations = '', conduite = Str(d.conduite, 20), priorite = Str(d.priorite, 40),
        requerant = Str(d.requerant, 80), telephone = Str(d.telephone, 30), sound = Str(d.sound, 30),
        categorie = FireCategory(d.categorie) and d.categorie or nil,
        createdAt = Now(), createdBy = author or 'Système',
        vehicles = {}, agents = {}, timeline = {}, pending = {}, renforts = {},
    }
    if i.conduite == '' then i.conduite = def and def.conduite or 'orange' end
    i.id = MySQL.insert.await('INSERT INTO shado_sec_interventions (job, status, motif, adresse, created_at, data) VALUES (?, ?, ?, ?, ?, ?)',
        { jobKey, i.status, i.motif, i.adresse, i.createdAt, '{}' })
    i.numero = ('%s-%04d'):format(os.date('%y%m'), i.id)
    MySQL.query.await('UPDATE shado_sec_interventions SET numero = ? WHERE id = ?', { i.numero, i.id })
    T.inters[i.id] = i
    AddTimeline(i, 'Alerte créée par ' .. i.createdBy)
    popup(i, jobKey)
    share(i, d.auto)

    for _, job in ipairs(List(d.renforts)) do RequestRenfort(i, job, author) end

    local chosen = {}
    for _, id in ipairs(List(d.vehicles)) do
        local v = T.vehicles[id]
        if v and v.job == jobKey then chosen[#chosen + 1] = id end
    end

    if StationnaireMode(jobKey) then
        i.pending = chosen
        AddTimeline(i, 'Transmise au stationnaire')
        local targets = {}
        for _, s in pairs(T.stationnaires) do
            local ag = s.job == jobKey and Agent(s.src)
            if ag then targets[#targets + 1] = ag.identifier end
        end
        Bip(targets, { kind = 'message', title = 'ALERTE EN ATTENTE', message = motif, interventionId = i.id })
    else
        if #chosen == 0 then chosen = Propose(jobKey, motif) end
        if #Engage(i, jobKey, chosen, i.sound) == 0 then AddTimeline(i, 'Aucun moyen disponible : en attente') end
    end
    SaveInter(i); SaveGarde(); Sync()
    return i
end

local function visible(a, id)
    local i = T.inters[tonumber(id) or -1]
    if i and CanSee(i, a.jobKey) then return i end
end

Actions.createAlert = function(a, d)
    local i, msg = CreateIntervention(a.jobKey, d, a.name)
    if not i then return Fail(msg) end
    if d.callId then RemoveCall(a.jobKey, d.callId) end
    return Ok({ id = i.id, numero = i.numero, status = i.status })
end

Actions.stationnaireDepart = function(a, d)
    if not IsStationnaire(a) then return Fail('Prenez le poste de stationnaire.') end
    local i = visible(a, d.id)
    if not i or i.job ~= a.jobKey or i.status ~= 'attente' then return Fail('Alerte introuvable.') end
    local motif = Str(d.motif, 120)
    if motif ~= '' then i.motif = motif end
    i.observations = Str(d.observations, 2000)
    i.conduite = Str(d.conduite, 20) ~= '' and Str(d.conduite, 20) or i.conduite
    local labels = Engage(i, a.jobKey, d.vehicles, d.sound)
    if #labels == 0 then return Fail('Aucun de ces moyens n\'est engageable.') end
    SaveInter(i); SaveGarde(); Sync()
    return Ok({ labels = labels })
end

Actions.engage = function(a, d)
    local i = visible(a, d.id)
    if not i then return Fail('Intervention introuvable.') end
    local labels = Engage(i, a.jobKey, d.vehicles, d.sound or i.sound)
    if #labels == 0 then return Fail('Engin indisponible.') end
    SaveInter(i); SaveGarde(); Sync()
    return Ok()
end

Actions.disengage = function(a, d)
    local i = visible(a, d.id)
    local v = T.vehicles[d.vehicleId]
    if not i or not v or v.job ~= a.jobKey or v.intervention ~= i.id then return Fail('Engin introuvable sur cette intervention.') end
    v.intervention, v.status = nil, 1
    for k = #i.vehicles, 1, -1 do if i.vehicles[k] == v.id then table.remove(i.vehicles, k) end end
    AddTimeline(i, v.label .. ' désengagé par ' .. a.name)
    SaveInter(i); SaveGarde(); Sync()
    return Ok()
end

Actions.addNote = function(a, d)
    local i = visible(a, d.id)
    local text = Str(d.text, 500)
    if not i or text == '' then return Fail('Message non enregistré.') end
    AddTimeline(i, a.name .. ' : ' .. text)
    SaveInter(i); Sync()
    return Ok()
end

Actions.requestRenfort = function(a, d)
    local i = visible(a, d.id)
    if not i then return Fail('Intervention introuvable.') end
    if not RequestRenfort(i, d.job, a.name) then return Fail('Renfort déjà demandé.') end
    SaveInter(i); Sync()
    return Ok()
end

Actions.updateIntervention = function(a, d)
    local i = visible(a, d.id)
    if not i then return Fail('Intervention introuvable.') end
    i.adresse, i.details = Str(d.adresse, 200), Str(d.details, 2000)
    i.requerant, i.telephone, i.priorite = Str(d.requerant, 80), Str(d.telephone, 30), Str(d.priorite, 40)
    i.coords = Coords(d.coords) or i.coords
    if a.canIncendie then i.categorie = FireCategory(d.categorie) and d.categorie or nil end
    AddTimeline(i, 'Fiche modifiée par ' .. a.name)
    SaveInter(i); Sync()
    return Ok()
end

Actions.closeIntervention = function(a, d)
    local i = visible(a, d.id)
    if not i then return Fail('Intervention introuvable.') end
    if i.job ~= a.jobKey then return Fail('Seul le service propriétaire peut clôturer.') end
    i.status, i.closedAt, i.closedBy = 'cloturee', Now(), a.name
    i.crss = Str(d.crss, 8000)
    i.pending = {}
    AddTimeline(i, 'Intervention clôturée par ' .. a.name)
    for _, v in pairs(T.vehicles) do
        if v.intervention == i.id then
            v.intervention = nil
            if v.status ~= 8 then v.status = 1 end
        end
    end
    SaveInter(i)
    T.inters[i.id] = nil
    for _, f in ipairs(T.fires) do
        if f.interId == i.id then f.status = 'eteint' end
    end
    SaveGarde(); Sync()
    return Ok()
end

local function fromRow(row)
    local i = Decode(row.data)
    i.id, i.numero = row.id, row.numero
    for _, k in ipairs({ 'vehicles', 'agents', 'timeline', 'pending', 'renforts' }) do i[k] = i[k] or {} end
    return i
end

local function closedSince(a, since, limit)
    local rows = MySQL.query.await(
        "SELECT id, numero, data FROM shado_sec_interventions WHERE status = 'cloturee' AND created_at >= ? ORDER BY id DESC LIMIT " .. limit, { since }) or {}
    local out = {}
    for _, r in ipairs(rows) do
        local i = fromRow(r)
        if CanSee(i, a.jobKey) then out[#out + 1] = i end
    end
    return out
end

Actions.history = function(a, d)
    local hours = math.min(tonumber(d.hours) or 24, 168)
    local rows = closedSince(a, Now() - hours * 3600, 200)
    for k, i in ipairs(rows) do rows[k] = InterView(i, a.jobKey) end
    return Ok({ rows = rows })
end

Actions.archives = function(a, d)
    local search = '%' .. Str(d.search, 60) .. '%'
    local offset = math.max(0, math.floor(tonumber(d.offset) or 0))
    local rows = MySQL.query.await([[SELECT id, numero, data FROM shado_sec_interventions
        WHERE status = 'cloturee' AND (numero LIKE ? OR motif LIKE ? OR adresse LIKE ? OR data LIKE ?)
        ORDER BY id DESC LIMIT 2000]], { search, search, search, search }) or {}
    local out, skipped = {}, 0
    for _, r in ipairs(rows) do
        local i = fromRow(r)
        if CanSee(i, a.jobKey) then
            if skipped < offset then
                skipped = skipped + 1
            else
                out[#out + 1] = {
                    id = i.id, numero = i.numero, created_at = i.createdAt, motif = i.motif, adresse = i.adresse,
                    vehicles = i.vehicles, conduite = i.conduite, closed_by = i.closedBy,
                }
                if #out == 40 then break end
            end
        end
    end
    return Ok({ rows = out })
end

Actions.archive = function(a, d)
    local row = MySQL.single.await("SELECT id, numero, data FROM shado_sec_interventions WHERE id = ? AND status = 'cloturee'", { tonumber(d.id) })
    if not row then return Fail('Archive introuvable.') end
    local i = fromRow(row)
    if not CanSee(i, a.jobKey) then return Fail('Archive introuvable.') end
    local bilans = MySQL.query.await('SELECT id, victime, author, created_at FROM shado_sec_bilans WHERE intervention_id = ? ORDER BY id', { i.id })
    return Ok({ inter = i, bilans = bilans or {} })
end

Actions.deleteArchive = function(a, d)
    if not a.isBoss then return Fail('Réservé au patron.') end
    local r = Actions.archive(a, d)
    if not r.ok then return r end
    if r.inter.job ~= a.jobKey then return Fail('Archive d\'un autre service.') end
    MySQL.query.await('DELETE FROM shado_sec_interventions WHERE id = ?', { r.inter.id })
    return Ok()
end

Actions.stats = function(a, d)
    local span = d.hours and (tonumber(d.hours) or 24) * 3600 or (tonumber(d.days) or 7) * 86400
    local since = Now() - math.min(span, 31 * 86400)
    local function mine(i)
        if i.job == a.jobKey or (i.renforts or {})[a.jobKey] then return true end
        for _, id in ipairs(i.vehicles or {}) do
            if T.vehicles[id] and T.vehicles[id].job == a.jobKey then return true end
        end
        return false
    end
    local all = {}
    for _, i in ipairs(closedSince(a, since, 3000)) do
        if mine(i) then all[#all + 1] = i end
    end
    for _, i in pairs(T.inters) do
        if i.createdAt >= since and mine(i) then all[#all + 1] = i end
    end
    local rows = {}
    for _, i in ipairs(all) do
        rows[#rows + 1] = {
            created_at = i.createdAt, closed_at = i.closedAt, t_depart = i.t_depart, t_lieux = i.t_lieux,
            motif = i.motif, categorie = i.categorie, agents = i.agents, vehicles = i.vehicles,
        }
    end
    local by = MySQL.query.await('SELECT author, COUNT(*) AS n FROM shado_sec_bilans WHERE job = ? AND created_at >= ? GROUP BY author', { a.jobKey, since }) or {}
    local total = 0
    for _, b in ipairs(by) do total = total + tonumber(b.n) end
    return Ok({ rows = rows, bilans = total, bilansBy = by })
end

function RemoveCall(jobKey, id)
    for k, c in ipairs(T.calls) do
        if c.id == tonumber(id) and (c.job == jobKey or (ConfigSec.SharedAlerts and ConfigSec.SharedAlerts.Calls and SharedWith(c.job, jobKey))) then
            table.remove(T.calls, k)
            Sync()
            return true
        end
    end
    return false
end

Actions.dismissCall = function(a, d)
    if not RemoveCall(a.jobKey, d.id) then return Fail('Appel introuvable.') end
    return Ok()
end

function AddCall(kind, jobKey, name, message, street, coords, phone, viaPhone)
    T.callSeq = T.callSeq + 1
    local call = {
        id = T.callSeq, type = kind, job = jobKey, name = name, message = message, street = street,
        coords = coords, phone = phone, time = Now(),
    }
    T.calls[#T.calls + 1] = call
    local calls = ConfigSec.SharedAlerts and ConfigSec.SharedAlerts.Calls
    for _, ag in ipairs(Agents()) do
        if ag.jobKey == jobKey or (calls and SharedWith(jobKey, ag.jobKey)) then
            TriggerClientEvent(RES .. ':sec:client:newCall', ag.src, call)
            if not viaPhone then LBP.notify(ag.src, 'Appel ' .. kind, message) end
        end
    end
    Sync()
    return call
end

local lastCall = {}
RegisterNetEvent(RES .. ':sec:server:citizenCall', function(kind, message, _, street)
    local src = source
    local def = ConfigSec.CallCommands[tostring(kind)]
    local x = ESX.GetPlayerFromId(src)
    if not T.ready or not def or not x then return end
    message = Str(message, 400)
    if #message < 3 then return Notify(src, 'Message trop court.', 'error') end
    local wait = (lastCall[x.identifier] or 0) + (ConfigSec.CallCooldown or 60) - Now()
    if wait > 0 then return Notify(src, ('Patientez %d s avant de rappeler.'):format(wait), 'error') end
    lastCall[x.identifier] = Now()

    local c = GetEntityCoords(GetPlayerPed(src))
    local job = JobKey(def.job)
    if not job then return end
    local call = AddCall(tostring(kind), job, x.getName(), message, Str(street, 160), { x = c.x, y = c.y, z = c.z }, LBP.number(src))
    Notify(src, 'Votre appel a été transmis aux secours.', 'success')

    if ConfigSec.AutoCallToAlert then
        CreateIntervention(job, {
            motif = 'APPEL ' .. call.type, demandeur = 'TIERS', requerant = call.name, adresse = call.street,
            coords = call.coords, details = message,
        }, 'Appel ' .. call.type)
        RemoveCall(job, call.id)
    end
end)

local prlfSeen = {}
exports('DispatchSecours', function(key, jobName, data)
    if not T.ready or type(data) ~= 'table' then return false end
    local job = JobKey(tostring(jobName or ''))
    if not job then return false end
    key = tostring(key) .. ':' .. job
    if prlfSeen[key] then return true end
    prlfSeen[key] = true
    local c = data.coords or {}
    local pos = { x = c.x, y = c.y, z = c.z or 0.0 }
    local call = AddCall('Dispatch', job, tostring(data.title or 'Appel'), Str(data.description, 400),
        Str(data.address, 160), pos, nil, true)
    if ConfigSec.AutoCallToAlert then
        CreateIntervention(job, {
            motif = Str(data.title, 120), demandeur = 'TIERS', adresse = call.street,
            coords = pos, details = call.message,
        }, 'Dispatch')
        RemoveCall(job, call.id)
    end
    return true
end)

local lastPhone = {}
local function fromLbPhone(kind, company, src, number, message, coords, anonymous)
    local L = ConfigSec.LbPhone
    if not T.ready or not L or not L.Enabled then return end
    if (kind == 'call' and not L.Calls) or (kind == 'message' and not L.Messages) then return end
    local job = JobKey((L.Companies or {})[company] or company)
    if not job then return end

    if kind == 'call' then
        local key = job .. ':' .. tostring(number or src)
        if Now() - (lastPhone[key] or 0) < (L.Dedupe or 45) then return end
        lastPhone[key] = Now()
    end

    local pos
    if coords and coords.x then
        pos = { x = coords.x, y = coords.y, z = 0.0 }
    elseif src then
        local c = GetEntityCoords(GetPlayerPed(src))
        pos = { x = c.x, y = c.y, z = c.z }
    end

    local x = src and ESX.GetPlayerFromId(src)
    local name = (not anonymous and x) and x.getName() or 'Appelant anonyme'
    local shown = not anonymous and number or nil
    local text = kind == 'message' and Str(message, 400) or 'Appel téléphonique'
    if shown then text = ('%s (tél. %s)'):format(text, shown) end

    local code = company
    for k, def in pairs(ConfigSec.CallCommands) do
        if JobKey(def.job) == job then code = k end
    end

    local call = AddCall(code, job, name, text, '', pos, shown, true)
    if ConfigSec.AutoCallToAlert then
        CreateIntervention(job, {
            motif = 'APPEL ' .. call.type, demandeur = 'TIERS', requerant = name, telephone = shown,
            coords = pos, details = text,
        }, 'Appel ' .. call.type)
        RemoveCall(job, call.id)
    end
end

local function phoneSource(number)
    local src
    if number then pcall(function() src = exports[LBP.resource() or 'lb-phone']:GetSourceFromNumber(tostring(number)) end) end
    return src or nil
end

AddEventHandler('lb-phone:newCompanyMessage', function(d)
    if type(d) ~= 'table' or d.sentByEmployee then return end
    fromLbPhone('message', tostring(d.company or ''), phoneSource(d.sender), d.sender and tostring(d.sender), tostring(d.message or ''), d.coords, d.anonymous)
end)

AddEventHandler('lb-phone:newCall', function(call)
    if type(call) ~= 'table' or not call.company then return end
    local caller, num, src = call.caller, nil, nil
    if type(caller) == 'table' then num, src = caller.number, caller.source else num = caller end
    fromLbPhone('call', tostring(call.company), src or phoneSource(num), num and tostring(num), nil, nil, call.hideCallerId == true)
end)

Actions.callRegulator = function(a, d)
    local job = JobKey((ConfigSec.CallCommands['15'] or {}).job or 'ambulance')
    if not job then return Fail('Aucun service de régulation configuré.') end
    local c = GetEntityCoords(GetPlayerPed(a.src))
    AddCall('15', job, a.name, Str(d.message, 400), Str(d.street, 160), { x = c.x, y = c.y, z = c.z })
    return Ok()
end

CreateThread(function()
    while true do
        Wait(60000)
        local limit, changed = Now() - (ConfigSec.CallExpire or 30) * 60, false
        for k = #T.calls, 1, -1 do
            if T.calls[k].time < limit then table.remove(T.calls, k); changed = true end
        end
        if changed then Sync() end
    end
end)
