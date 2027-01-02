local T = Config.Tablette
if not T or not T.cic or T.cic.enabled == false then return end

PV = PV or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local A = PV.access
local C = T.cic

local DEFAULT_STATUSES = {
    { key = 'dispo',   label = 'Disponible',   color = '#18753c' },
    { key = 'route',   label = 'En route',     color = '#d67200' },
    { key = 'place',   label = 'Sur place',    color = '#7b4bd0' },
    { key = 'pause',   label = 'Indisponible', color = '#6b7280' },
    { key = 'urgence', label = 'URGENCE',      color = '#e1000f' },
}
local DEFAULT_PRIOS = {
    { key = 1, label = 'Urgent', color = '#e1000f' },
    { key = 2, label = 'Normal', color = '#d67200' },
    { key = 3, label = 'Différé', color = '#0a76f6' },
}
local STATUSES = (type(C.statuses) == 'table' and #C.statuses > 0) and C.statuses or DEFAULT_STATUSES
local PRIOS = (type(C.priorities) == 'table' and #C.priorities > 0) and C.priorities or DEFAULT_PRIOS
local STATUS_OK = {}
for _, s in ipairs(STATUSES) do STATUS_OK[s.key] = true end
local FIRST_STATUS = STATUSES[1].key
local STATUS_LABEL = {}
for _, st in ipairs(STATUSES) do STATUS_LABEL[st.key] = st.label end
local BUSY_STATUS = (C.assignStatus and STATUS_OK[C.assignStatus]) and C.assignStatus or (STATUS_OK.route and 'route' or FIRST_STATUS)

local RULES = C.rules or {}
local OP_DEFAULT = { enabled = true, short = 'CO', title = 'Responsable du centre', minGrade = 0, overrideGrade = 4 }
local OP = C.operator or {}

local function opCfg(org)
    local c = {}
    for k, v in pairs(OP_DEFAULT) do c[k] = v end
    for k, v in pairs(OP.default or {}) do c[k] = v end
    for k, v in pairs((OP.orgs or {})[org] or {}) do c[k] = v end
    if OP.enabled == false then c.enabled = false end
    return c
end
PV.cicOpCfg = opCfg

local units = {}
local calls = {}
local history = {}
local seats = {}
local reqs = {}
local outcomes = {}
local released = {}
local seq = 0
local panics = {}
local member = {}
local PAT = C.patrols or {}
local MAX_CREW = tonumber(PAT.maxCrew) or 4
local KINDS = (type(PAT.kinds) == 'table' and #PAT.kinds > 0) and PAT.kinds or { 'Patrouille', 'Contrôle routier', 'Intervention', 'Îlotage', 'Surveillance', 'Autre' }
local function kindOk(k) for _, x in ipairs(KINDS) do if x == k then return true end end return false end

local function rights(ctx) return PV.tabletteRights(ctx) end
local function th(ctx, key, default)
    if ctx.boss then return 0 end
    return A.threshold(ctx.scope, ctx.identifier, key, default)
end

local function init(org)
    units[org] = units[org] or {}
    calls[org] = calls[org] or {}
    history[org] = history[org] or {}
    outcomes[org] = outcomes[org] or {}
    member[org] = member[org] or {}
end

local function myUnit(org, identifier)
    local u = units[org][identifier]
    if u then return u, true end
    local lid = member[org][identifier]
    if lid and units[org][lid] then return units[org][lid], false end
    return nil
end
local function crewOf(org, u)
    local out = {}
    for ident, lid in pairs(member[org]) do
        if lid == u.identifier then out[#out + 1] = ident end
    end
    table.sort(out)
    return out
end
local function involve(org, c, u)
    c.involved = c.involved or {}
    c.involved[u.identifier] = { name = u.name, callsign = u.callsign }
    for ident, info in pairs(u.crewInfo or {}) do
        if member[org][ident] == u.identifier then c.involved[ident] = { name = info.name, callsign = u.callsign } end
    end
end
local function rekey(org, u, newId, newName, newGrade)
    if panics[org] and panics[org][u.identifier] then panics[org][newId] = panics[org][u.identifier] panics[org][u.identifier] = nil panics[org][newId].id = newId end
    units[org][u.identifier] = nil
    for _, c in pairs(calls[org]) do
        if c.units[u.identifier] then c.units[u.identifier] = nil c.units[newId] = true end
    end
    for ident, lid in pairs(member[org]) do
        if lid == u.identifier then member[org][ident] = newId end
    end
    member[org][newId] = nil
    u.identifier, u.name, u.gradeLabel = newId, newName, newGrade or u.gradeLabel
    units[org][newId] = u
    if u.callId == nil then return end
end
local function dissolve(org, u)
    for ident, lid in pairs(member[org]) do
        if lid == u.identifier then member[org][ident] = nil end
    end
    for _, c in pairs(calls[org]) do c.units[u.identifier] = nil end
    units[org][u.identifier] = nil
end
local function leaveUnit(org, identifier, names)
    names = names or (units[org][identifier] or {}).crewInfo
    if member[org][identifier] then member[org][identifier] = nil return end
    local u = units[org][identifier]
    if not u then return end
    local crew = crewOf(org, u)
    if #crew == 0 then dissolve(org, u) return end
    local nid = crew[1]
    local info = (names or {})[nid] or {}
    rekey(org, u, nid, info.name or nid, info.gradeLabel)
end

local function seatMin(ctx) return th(ctx, 'cic.seatMin', opCfg(ctx.org).minGrade or 0) end
local function seatOverride(ctx) return th(ctx, 'cic.seatOverride', opCfg(ctx.org).overrideGrade or 99) end
local function commandGrade(ctx) return th(ctx, 'cic.command', C.gradeCommand or 2) end

local function isHolder(ctx)
    local s = seats[ctx.org]
    return s ~= nil and s.identifier == ctx.identifier
end
local function eligible(ctx) return ctx.boss == true or ctx.grade >= seatMin(ctx) end
local function isRank(ctx) return ctx.boss == true or ctx.grade >= seatOverride(ctx) end

local function canCommand(ctx)
    local opc = opCfg(ctx.org)
    if not opc.enabled then return ctx.boss == true or ctx.grade >= commandGrade(ctx) end
    if isHolder(ctx) then return true end
    if OP.rankCanCommand ~= false and isRank(ctx) then return true end
    if not seats[ctx.org] and OP.vacantFallback ~= false and (ctx.boss == true or ctx.grade >= commandGrade(ctx)) then return true end
    return false
end

local function need(ctx)
    local r = rights(ctx)
    if not r.cic then return nil end
    init(ctx.org)
    r.cicCommand = canCommand(ctx)
    return r
end

local function coordsOf(identifier)
    local x = ESX.GetPlayerFromIdentifier and ESX.GetPlayerFromIdentifier(identifier)
    if not x then return nil end
    local c = GetEntityCoords(GetPlayerPed(x.source))
    return { x = c.x, y = c.y }
end

local J = C.journal or {}
MySQL.ready(function()
    pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_cic_log` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `org` VARCHAR(40) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `text` VARCHAR(320) NOT NULL,
            `author` VARCHAR(100) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`), KEY `idx_org_at` (`org`, `at`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
end)
local function jlog(org, kind, text, by)
    ShadoLog('Centre opérationnel · ' .. tostring(kind), text .. (by and by ~= '' and ('\nPar ' .. by) or ''), nil, org)
    if J.enabled == false then return end
    MySQL.insert('INSERT INTO `shado_pv_cic_log` (`org`, `at`, `kind`, `text`, `author`) VALUES (?, ?, ?, ?, ?)', { org, now(), kind, oneLine(text, 300), oneLine(by or '', 100) })
end

local function orgPlayers(org)
    local list, jobs = {}, {}
    for _, j in ipairs((Config.Orgs[org] or {}).jobs or {}) do jobs[j] = true end
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        local job = x and (x.getJob and x.getJob() or x.job)
        if job and jobs[job.name] then list[#list + 1] = { src = tonumber(id), identifier = x.identifier, grade = tonumber(job.grade) or 0 } end
    end
    return list
end

local PA = C.panic or {}
local lastPanic = {}
local function panicWait(identifier)
    local left = lastPanic[identifier] and (lastPanic[identifier] + (PA.cooldown or 900) - now()) or 0
    if left > 0 then return ('Alerte déjà envoyée : prochain /panic dans %d min.'):format(math.ceil(left / 60)) end
end

local function panicStart(org, u)
    if PA.enabled == false then return end
    lastPanic[u.identifier] = now()
    panics[org] = panics[org] or {}
    local pos = coordsOf(u.identifier) or { x = 0, y = 0 }
    local oc = Config.Orgs[org] or {}
    local a = { id = u.identifier, callsign = u.callsign, name = u.name, x = pos.x, y = pos.y, at = now(), org = org, orgLabel = oc.short or oc.label or org }
    panics[org][u.identifier] = a
    jlog(org, 'panique', ('ALERTE URGENCE — %s (%s)'):format(u.callsign, u.name), u.name)
    pcall(function()
        PV.discord('panic', ('URGENCE — %s %s'):format(a.orgLabel, tostring(u.callsign)), ('**%s** demande de l\'aide.'):format(tostring(u.name)),
            { { 'Service', a.orgLabel }, { 'Indicatif', tostring(u.callsign) }, { 'Position', ('X %d · Y %d'):format(a.x or 0, a.y or 0) } }, u.identifier)
    end)
    local targets = (PA.allServices == false) and { org } or {}
    if PA.allServices ~= false then
        for key in pairs(Config.Orgs) do
            if not PA.services or #PA.services == 0 then targets[#targets + 1] = key
            else for _, k in ipairs(PA.services) do if k == key then targets[#targets + 1] = key end end end
        end
    end
    for _, key in ipairs(targets) do
        for _, p in ipairs(orgPlayers(key)) do
            do
                TriggerClientEvent('shado_pv:cicPanic', p.src, { id = a.id, self = p.identifier == u.identifier, callsign = a.callsign, name = a.name, x = a.x, y = a.y, org = a.orgLabel, sound = PA.sound ~= false, blip = PA.blip ~= false, notify = PA.notifyCenter ~= false,
                    soundName = PA.soundName, soundSet = PA.soundSet, soundSeconds = PA.soundSeconds, soundInterval = PA.soundInterval, blipSprite = PA.blipSprite, blipColor = PA.blipColor, blipSeconds = PA.blipSeconds })
                if PA.notifyCenter ~= false then
                    PV.pushNotify(p.identifier, { cat = 'systeme', kind = 'danger', title = ('NOUVEAU PANIC — %s %s'):format(a.orgLabel, a.callsign), text = ('%s demande de l\'aide. Position marquée sur votre GPS.'):format(a.name) })
                end
            end
        end
    end
end
local function panicEnd(org, id, by)
    if not (panics[org] and panics[org][id]) then return end
    local a = panics[org][id]
    panics[org][id] = nil
    jlog(org, 'panique', ('Alerte levée — %s'):format(a.callsign), by)
    for key in pairs(Config.Orgs) do
        for _, p in ipairs(orgPlayers(key)) do TriggerClientEvent('shado_pv:cicPanicEnd', p.src, { id = id }) end
    end
end

local function dropPlayer(identifier)
    for org in pairs(units) do
        if units[org][identifier] or member[org][identifier] then leaveUnit(org, identifier) end
    end
    for org, s in pairs(seats) do
        if s.identifier == identifier and OP.releaseOnLogout ~= false then seats[org] = nil end
    end
    for org, r in pairs(reqs) do
        if r.identifier == identifier then reqs[org] = nil end
    end
end
AddEventHandler('playerDropped', function()
    local x = ESX.GetPlayerFromId(source)
    if x then dropPlayer(x.identifier) end
end)
RegisterNetEvent('shado_pv:logout', function()
    local x = ESX.GetPlayerFromId(source)
    if x then dropPlayer(x.identifier) end
end)

local function purge(org)
    local ttl = (C.callTtlMinutes or 180) * 60
    for id, c in pairs(calls[org] or {}) do
        if now() - c.at > ttl then calls[org][id] = nil end
    end
end

local handover = {}
local function opNotify(org, title, text, kind)
    local s = seats[org]
    local n = { cat = 'systeme', kind = kind or 'info', title = title, text = text }
    if s then PV.pushNotify(s.identifier, n) else PV.notifyOrg(org, C.gradeCommand or 2, n) end
end

local function transfer(org, ctxLike, by)
    seats[org] = { identifier = ctxLike.identifier, name = ctxLike.name, grade = ctxLike.grade, gradeLabel = ctxLike.gradeLabel, since = now() }
    reqs[org] = nil
    jlog(org, 'poste', ('%s prend le poste %s'):format(ctxLike.name, opCfg(org).short), ctxLike.name)
    if by then outcomes[org][ctxLike.identifier] = { accepted = true, by = by, at = now() } end
end

local function checkRequest(org)
    local r = reqs[org]
    if not r then return end
    if now() - r.at <= (OP.requestTtl or 120) then return end
    if OP.timeoutGrants == true then
        transfer(org, r, 'délai dépassé')
    else
        outcomes[org][r.identifier] = { accepted = false, expired = true, at = now() }
        reqs[org] = nil
    end
end

local function unitOut(u, selfId)
    local pos = coordsOf(u.identifier) or { x = 0, y = 0 }
    return { id = u.identifier, callsign = u.callsign, name = u.name, gradeLabel = u.gradeLabel, status = u.status, mission = u.mission,
        callId = u.callId, x = pos.x, y = pos.y, since = u.since, self = u.identifier == selfId or member[u.org][selfId] == u.identifier,
        leader = u.identifier == selfId,
        operator = seats[u.org] ~= nil and seats[u.org].identifier == u.identifier,
        vehicle = u.vehicle or '', plate = u.plate or '', sector = u.sector or '', kind = u.kind or '', note = u.note or '', crew = (function()
            local out = {}
            for _, ident in ipairs(crewOf(u.org, u)) do
                local m = (u.crewInfo or {})[ident] or {}
                out[#out + 1] = { id = ident, name = m.name or ident, gradeLabel = m.gradeLabel or '', self = ident == selfId }
            end
            return out
        end)() }
end

local function seatView(ctx)
    local opc = opCfg(ctx.org)
    local out = { enabled = opc.enabled, short = opc.short, title = opc.title }
    if not opc.enabled then return out end
    local s, r = seats[ctx.org], reqs[ctx.org]
    local holder = isHolder(ctx)
    local rank = isRank(ctx)
    if s then
        out.holder = { name = s.name, gradeLabel = s.gradeLabel, since = s.since, self = holder }
    end
    out.minGrade, out.overrideGrade = seatMin(ctx), seatOverride(ctx)
    out.eligible = eligible(ctx)
    out.canTake = not s and out.eligible
    out.canOverride = s ~= nil and not holder and rank and OP.directOverride ~= false and (ctx.boss == true or ctx.grade > s.grade)
    out.canRequest = s ~= nil and not holder and out.eligible and not out.canOverride and (r == nil or r.identifier == ctx.identifier)
    out.canRelease = s ~= nil and (holder or (rank and OP.rankCanRelease ~= false))
    if r then
        local ttl = math.max(0, (OP.requestTtl or 120) - (now() - r.at))
        out.request = { name = r.name, gradeLabel = r.gradeLabel, at = r.at, ttl = ttl, mine = r.identifier == ctx.identifier }
        out.canAnswer = r.identifier ~= ctx.identifier and ((holder and OP.holderCanAccept ~= false) or (rank and OP.rankCanGrant ~= false))
    end
    out.handover = handover[ctx.org]
    local o = outcomes[ctx.org][ctx.identifier]
    if o then out.outcome = o outcomes[ctx.org][ctx.identifier] = nil end
    return out
end

local DISPO_OF = { dispo = 'dispo', route = 'occupe', place = 'occupe', urgence = 'occupe', pause = 'indispo' }
local synced = {}

local function syncDispo()
    local seen = {}
    for org, list in pairs(units) do
        for leader, u in pairs(list) do
            local people = crewOf(org, u)
            people[#people + 1] = leader
            for _, ident in ipairs(people) do
                seen[ident] = true
                if synced[ident] ~= u.status then
                    synced[ident] = u.status
                    PV.statusSet(ident, DISPO_OF[u.status] or 'occupe')
                end
            end
        end
    end
    for ident in pairs(synced) do
        if not seen[ident] then
            synced[ident] = nil
            PV.statusSet(ident, 'dispo')
        end
    end
end

function PV.cicDispoChanged(identifier, key)
    local wanted = (key == 'dispo' and 'dispo') or (key == 'occupe' and BUSY_STATUS) or 'pause'
    if not STATUS_OK[wanted] then return end
    for org in pairs(units) do
        local u, leader = myUnit(org, identifier)
        if u then
            if u.status == 'urgence' or (not leader and PAT.crewCanStatus == false) then return end
            if key == 'occupe' and DISPO_OF[u.status] == 'occupe' then return end
            if u.status ~= wanted then u.status, u.since = wanted, now() end
            syncDispo()
            PV.statusSet(identifier, key)
            return
        end
    end
end

function PV.cicAlertTake(identifier, al)
    for org in pairs(units) do
        local u, leader = myUnit(org, identifier)
        if u then
            if u.status == 'urgence' then return false, 'Votre patrouille est en urgence.' end
            if not leader and PAT.crewCanStatus == false then return false, 'Seul le chef de patrouille peut prendre l\'alerte.' end
            calls[org] = calls[org] or {}
            local c
            for _, call in pairs(calls[org]) do
                if call.alertId == al.id then c = call break end
            end
            if not c then
                seq = seq + 1
                c = { id = seq, alertId = al.id, prio = math.min(#PRIOS, al.urgent and 1 or 2),
                    title = oneLine(al.label, 80), address = oneLine(al.street or '', 100), note = '',
                    x = al.x, y = al.y, status = 'open', by = 'Alerte dispatch', at = now(), units = {} }
                calls[org][c.id] = c
            end
            if u.callId and u.callId ~= c.id then
                local old = calls[org][u.callId]
                if old then old.units[u.identifier] = nil end
            end
            c.units[u.identifier] = true
            c.firstAt = c.firstAt or now()
            involve(org, c, u)
            u.callId, u.status, u.since = c.id, BUSY_STATUS, now()
            u.mission = oneLine('Se dirige vers : ' .. c.title .. (c.address ~= '' and (' · ' .. c.address) or ''), 140)
            jlog(org, 'affectation', ('%s se dirige vers l\'appel #%d — %s'):format(u.callsign, c.id, c.title), u.callsign)
            syncDispo()
            return true
        end
    end
    return false, 'Rejoignez une patrouille au centre opérationnel pour prendre l\'alerte.'
end

CreateThread(function()
    while true do
        Wait(1000)
        syncDispo()
    end
end)

register('t_cicState', function(ctx)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    local org = ctx.org
    purge(org)
    checkRequest(org)
    local opc = opCfg(org)
    if opc.enabled and OP.autoFirst ~= false and not seats[org] and eligible(ctx) and (not released[ctx.identifier] or now() - released[ctx.identifier] > 300) then
        transfer(org, { identifier = ctx.identifier, name = ctx.name, grade = ctx.grade, gradeLabel = ctx.jlabel or ctx.gradeLabel or '' })
        r.cicCommand = canCommand(ctx)
    end
    local list, mine = {}, nil
    for _, u in pairs(units[org]) do
        u.org = org
        local o = unitOut(u, ctx.identifier)
        list[#list + 1] = o
        if o.self then mine = o end
    end
    table.sort(list, function(a, b) return a.callsign < b.callsign end)
    local out = {}
    for id, c in pairs(calls[org]) do
        local names = {}
        for ident in pairs(c.units) do
            local u = units[org][ident]
            if u then names[#names + 1] = u.callsign end
        end
        table.sort(names)
        out[#out + 1] = { id = id, prio = c.prio, title = c.title, address = c.address, note = c.note, x = c.x, y = c.y, status = c.status, units = names, by = c.by, at = c.at }
    end
    table.sort(out, function(a, b) if a.prio ~= b.prio then return a.prio < b.prio end return a.at > b.at end)
    local canCreate = RULES.createCall ~= 'operator' or r.cicCommand
    return { units = list, calls = out, me = mine, command = r.cicCommand == true, history = history[org],
        radio = (C.radio or {})[org] or C.defaultRadio, map = C.map, now = now(), seat = seatView(ctx), dispo = PV.statusGet and PV.statusGet(ctx.identifier),
        panics = (function() local l = {} for _, list in pairs(panics) do for _, a in pairs(list) do l[#l + 1] = a end end table.sort(l, function(a, b) return a.at > b.at end) return l end)(), statuses = STATUSES, priorities = PRIOS, patrol = { kinds = KINDS, maxCrew = MAX_CREW }, refresh = C.refreshSeconds or 5, canCreate = canCreate, selfAssign = RULES.selfAssign ~= false }
end)

register('t_cicJoin', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    if PAT.enabled == false and false then return fail('Création de patrouille désactivée.') end
    if member[ctx.org][ctx.identifier] then return fail('Vous faites déjà partie d\'une patrouille : quittez-la d\'abord.') end
    local cs = oneLine(p.callsign, C.maxCallsign or 12):upper()
    if #cs < 2 then return fail('Indiquez un indicatif (2 caractères minimum).') end
    local kind = oneLine(p.kind, 40)
    if #kind < 2 then return fail('Indiquez le type de patrouille.') end
    local vehicle = oneLine(p.vehicle, 40)
    local plate = (PAT.plate == true) and oneLine(p.plate, 12):upper() or ''
    local sector = oneLine(p.sector, 60)
    if PAT.vehicleRequired ~= false and #vehicle < 2 then return fail('Indiquez le véhicule de la patrouille.') end
    if PAT.sectorRequired ~= false and #sector < 2 then return fail('Indiquez le secteur de patrouille.') end
    for ident, u in pairs(units[ctx.org]) do
        if u.callsign == cs and ident ~= ctx.identifier then return fail('Cet indicatif est déjà utilisé par une autre unité.') end
    end
    units[ctx.org][ctx.identifier] = { identifier = ctx.identifier, org = ctx.org, callsign = cs, name = ctx.name, gradeLabel = ctx.jlabel or ctx.gradeLabel or '',
        status = FIRST_STATUS, mission = '', since = now(), vehicle = vehicle, plate = plate, sector = sector, kind = kind, note = oneLine(p.note, 200), crewInfo = {} }
    jlog(ctx.org, 'service', ('Patrouille %s (%s) prend le service — %s, %s'):format(cs, ctx.name, kind, sector), ctx.name)
    return { ok = true }
end)

register('t_cicLeave', function(ctx)
    if not need(ctx) then return fail('Accès refusé.') end
    local u = units[ctx.org][ctx.identifier]
    if u then jlog(ctx.org, 'service', ('Patrouille %s (%s) quitte le service'):format(u.callsign, ctx.name), ctx.name) end
    if u then u.crewInfo = u.crewInfo or {} end
    leaveUnit(ctx.org, ctx.identifier, u and u.crewInfo or nil)
    return { ok = true }
end)

register('t_cicStatus', function(ctx, p)
    if not need(ctx) then return fail('Accès refusé.') end
    local u, leader = myUnit(ctx.org, ctx.identifier)
    if not u then return fail('Vous n\'êtes pas en service dans une unité.') end
    if not leader and PAT.crewCanStatus == false then return fail('Seul le chef de patrouille peut changer le statut.') end
    local st = tostring(p.status or u.status)
    if not STATUS_OK[st] then return fail('Statut inconnu.') end
    if st ~= u.status then
        if st == 'urgence' then
            local wait = panicWait(u.identifier)
            if wait then return fail(wait) end
        end
        local was = u.status
        u.status, u.since = st, now()
        if J.logStatus ~= false then jlog(ctx.org, 'statut', ('%s : %s → %s'):format(u.callsign, (STATUS_LABEL[was] or was), (STATUS_LABEL[st] or st)), ctx.name) end
        if st == 'urgence' then panicStart(ctx.org, u) elseif was == 'urgence' then panicEnd(ctx.org, u.identifier, ctx.name) end
        if st == 'place' and u.callId then
            local cc = calls[ctx.org][u.callId]
            if cc then cc.onsiteAt = cc.onsiteAt or now() cc.firstAt = cc.firstAt or now() involve(ctx.org, cc, u) end
        end
    end
    if p.mission ~= nil then u.mission = oneLine(p.mission, 140) end
    if st == FIRST_STATUS and u.callId then
        local c = calls[ctx.org][u.callId]
        if c then c.units[u.identifier] = nil end
        u.callId = nil
    end
    syncDispo()
    return { ok = true }
end)

register('t_cicCall', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    if RULES.createCall == 'operator' and not r.cicCommand then return fail('Seul le poste de régulation peut enregistrer un appel.') end
    local title = oneLine(p.title, 80)
    if #title < 3 then return fail('Indiquez la nature de l\'appel.') end
    local prio = math.max(1, math.min(#PRIOS, tonumber(p.prio) or 2))
    local pos = p.here and coordsOf(ctx.identifier) or nil
    seq = seq + 1
    calls[ctx.org][seq] = { id = seq, prio = prio, title = title, address = oneLine(p.address, 100), note = oneLine(p.note, 300),
        x = pos and pos.x or nil, y = pos and pos.y or nil, status = 'open', by = ctx.name, at = now(), units = {} }
    jlog(ctx.org, 'appel', ('Appel #%d enregistré — %s (priorité %d)'):format(seq, title, prio), ctx.name)
    return { ok = true, id = seq }
end)

register('t_cicAssign', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    local c = calls[ctx.org][tonumber(p.call)]
    if not c then return fail('Appel introuvable ou déjà clôturé.') end
    local mu = myUnit(ctx.org, ctx.identifier)
    local target = tostring(p.unit or (mu and mu.identifier) or ctx.identifier)
    if mu and target == mu.identifier then
        if not r.cicCommand and RULES.selfAssign == false then return fail('Les affectations sont gérées par le poste de régulation.') end
    elseif not r.cicCommand then
        return fail('Seul le poste de régulation peut affecter une autre unité.')
    end
    local u = units[ctx.org][target]
    if not u then return fail('Unité introuvable.') end
    if p.remove then
        c.units[target] = nil
        if u.callId == c.id then u.callId, u.status, u.since = nil, FIRST_STATUS, now() end
        return { ok = true }
    end
    if u.callId and u.callId ~= c.id then
        local old = calls[ctx.org][u.callId]
        if old then old.units[target] = nil end
    end
    c.units[target] = true
    c.firstAt = c.firstAt or now()
    involve(ctx.org, c, u)
    u.callId, u.status, u.since = c.id, BUSY_STATUS, now()
    jlog(ctx.org, 'affectation', ('%s affectée à l\'appel #%d — %s'):format(u.callsign, c.id, c.title), ctx.name)
    if target ~= ctx.identifier then PV.pushNotify(target, { cat = 'systeme', kind = 'warn', title = 'Nouvelle affectation', text = ('%s : appel #%d — %s%s'):format(u.callsign, c.id, c.title, c.address ~= '' and (' (' .. (c.address or '') .. ')') or '') }) end
    return { ok = true }
end)

register('t_cicClose', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    local id = tonumber(p.id)
    local c = calls[ctx.org][id]
    if not c then return fail('Appel introuvable.') end
    local own = RULES.closeOwnCall ~= false and (c.by == ctx.name or c.units[ctx.identifier])
    if not (r.cicCommand or own) then return fail('Vous ne pouvez pas clôturer cet appel.') end
    for ident in pairs(c.units) do
        local u = units[ctx.org][ident]
        if u and u.callId == id then u.callId, u.status, u.since = nil, FIRST_STATUS, now() end
    end
    for ident in pairs(c.units) do
        local u = units[ctx.org][ident]
        if u then involve(ctx.org, c, u) end
    end
    calls[ctx.org][id] = nil
    if PV.statsRecord then pcall(PV.statsRecord, ctx.org, c, ctx.name, oneLine(p.result, 120)) end
    jlog(ctx.org, 'cloture', ('Appel #%d clôturé — %s%s'):format(id, c.title, oneLine(p.result, 120) ~= '' and (' : ' .. oneLine(p.result, 120)) or ''), ctx.name)
    table.insert(history[ctx.org], 1, { id = id, title = c.title, prio = c.prio, result = oneLine(p.result, 120), by = ctx.name, at = now() })
    while #history[ctx.org] > (C.historyKeep or 15) do table.remove(history[ctx.org]) end
    return { ok = true }
end)

register('t_cicKick', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    if not r.cicCommand then return fail('Réservé au poste de régulation.') end
    local target = tostring(p.id or '')
    if not units[ctx.org][target] then return fail('Unité introuvable.') end
    dissolve(ctx.org, units[ctx.org][target])
    return { ok = true }
end)

local function opNeed(ctx)
    local r = need(ctx)
    if not r then return nil, 'Accès refusé.' end
    local opc = opCfg(ctx.org)
    if not opc.enabled then return nil, 'Aucun poste de régulation n\'est défini pour votre service.' end
    return r, opc
end

local function me(ctx) return { identifier = ctx.identifier, name = ctx.name, grade = ctx.grade, gradeLabel = ctx.jlabel or ctx.gradeLabel or '' } end

register('t_cicSeatTake', function(ctx)
    local r, opc = opNeed(ctx)
    if not r then return fail(opc) end
    local s = seats[ctx.org]
    if s and s.identifier == ctx.identifier then return fail(('Vous tenez déjà le poste %s.'):format(opc.short)) end
    if not eligible(ctx) then return fail(('Grade insuffisant pour occuper le poste %s (grade %d minimum).'):format(opc.short, seatMin(ctx))) end
    if not s then
        transfer(ctx.org, me(ctx))
        return { ok = true }
    end
    if isRank(ctx) and OP.directOverride ~= false and (ctx.boss or ctx.grade > s.grade) then
        outcomes[ctx.org][s.identifier] = nil
        transfer(ctx.org, me(ctx))
        return { ok = true, direct = true }
    end
    return fail(('Le poste %s est tenu par %s. Envoyez une demande de reprise.'):format(opc.short, s.name))
end)

register('t_cicSeatRequest', function(ctx)
    local r, opc = opNeed(ctx)
    if not r then return fail(opc) end
    local s = seats[ctx.org]
    if not s then return fail('Le poste est libre : prenez-le directement.') end
    if s.identifier == ctx.identifier then return fail('Vous tenez déjà ce poste.') end
    if not eligible(ctx) then return fail(('Grade insuffisant pour occuper le poste %s (grade %d minimum).'):format(opc.short, seatMin(ctx))) end
    checkRequest(ctx.org)
    local cur = reqs[ctx.org]
    if cur and cur.identifier ~= ctx.identifier then return fail(('Une demande de %s est déjà en cours.'):format(cur.name)) end
    reqs[ctx.org] = { identifier = ctx.identifier, name = ctx.name, grade = ctx.grade, gradeLabel = ctx.jlabel or ctx.gradeLabel or '', at = now() }
    jlog(ctx.org, 'poste', ('%s demande le poste %s'):format(ctx.name, opc.short), ctx.name)
    PV.pushNotify(s.identifier, { cat = 'systeme', kind = 'warn', title = ('Demande du poste %s'):format(opc.short), text = ('%s demande à reprendre le poste. Répondez depuis le Centre opérationnel.'):format(ctx.name) })
    outcomes[ctx.org][ctx.identifier] = nil
    return { ok = true }
end)

register('t_cicSeatCancel', function(ctx)
    if not need(ctx) then return fail('Accès refusé.') end
    local cur = reqs[ctx.org]
    if cur and cur.identifier == ctx.identifier then reqs[ctx.org] = nil end
    return { ok = true }
end)

register('t_cicSeatAnswer', function(ctx, p)
    local r, opc = opNeed(ctx)
    if not r then return fail(opc) end
    checkRequest(ctx.org)
    local cur = reqs[ctx.org]
    if not cur then return fail('Cette demande n\'existe plus.') end
    if cur.identifier == ctx.identifier then return fail('Vous ne pouvez pas répondre à votre propre demande.') end
    local holder, rank = isHolder(ctx), isRank(ctx)
    if not ((holder and OP.holderCanAccept ~= false) or (rank and OP.rankCanGrant ~= false)) then return fail('Seul le titulaire du poste ou un gradé habilité peut répondre.') end
    if p.accept then
        transfer(ctx.org, cur, ctx.name)
    else
        outcomes[ctx.org][cur.identifier] = { accepted = false, by = ctx.name, at = now() }
        reqs[ctx.org] = nil
    end
    return { ok = true }
end)

register('t_cicSeatRelease', function(ctx)
    local r, opc = opNeed(ctx)
    if not r then return fail(opc) end
    local s = seats[ctx.org]
    if not s then return { ok = true } end
    if s.identifier ~= ctx.identifier and not (isRank(ctx) and OP.rankCanRelease ~= false) then return fail('Seul le titulaire ou un gradé habilité peut libérer le poste.') end
    released[s.identifier] = now()
    jlog(ctx.org, 'poste', ('%s libère le poste %s'):format(s.name, opc.short), ctx.name)
    seats[ctx.org] = nil
    reqs[ctx.org] = nil
    return { ok = true }
end)

register('t_cicCrewJoin', function(ctx, p)
    if not need(ctx) then return fail('Accès refusé.') end
    local org = ctx.org
    if units[org][ctx.identifier] or member[org][ctx.identifier] then return fail('Vous êtes déjà dans une patrouille : quittez-la d\'abord.') end
    local u = units[org][tostring(p.unit or '')]
    if not u then return fail('Patrouille introuvable.') end
    if #crewOf(org, u) + 1 >= MAX_CREW then return fail(('Patrouille complète (%d agents maximum).'):format(MAX_CREW)) end
    member[org][ctx.identifier] = u.identifier
    u.crewInfo = u.crewInfo or {}
    u.crewInfo[ctx.identifier] = { name = ctx.name, gradeLabel = ctx.jlabel or ctx.gradeLabel or '' }
    return { ok = true }
end)

register('t_cicCrewKick', function(ctx, p)
    if not need(ctx) then return fail('Accès refusé.') end
    local u = units[ctx.org][ctx.identifier]
    local target = tostring(p.id or '')
    if not u or member[ctx.org][target] ~= ctx.identifier then return fail('Seul le chef de patrouille peut retirer un équipier.') end
    member[ctx.org][target] = nil
    if u.crewInfo then u.crewInfo[target] = nil end
    return { ok = true }
end)

local function triggerPanicFor(org, identifier, by)
    local u = myUnit(org, identifier)
    local wait = panicWait(u and u.identifier or identifier)
    if wait then return false, wait end
    if u then
        if u.status ~= 'urgence' then u.status, u.since = 'urgence', now() end
        panicStart(org, u)
    else
        panicStart(org, { identifier = identifier, callsign = (by or 'AGENT'):upper():sub(1, 14), name = by or '' })
    end
    return true
end

register('t_cicPanic', function(ctx)
    if not need(ctx) then return fail('Accès refusé.') end
    if PA.enabled == false then return fail('L\'alerte urgence est désactivée.') end
    local ok, msg = triggerPanicFor(ctx.org, ctx.identifier, ctx.name)
    if not ok then return fail(msg) end
    return { ok = true }
end)

register('t_cicPanicEnd', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    local id = tostring(p.id or '')
    local mu = myUnit(ctx.org, ctx.identifier)
    local own = id == ctx.identifier or (mu and mu.identifier == id)
    local pOrg
    for key, list in pairs(panics) do if list[id] then pOrg = key end end
    if not pOrg then return { ok = true } end
    if not (own or (r.cicCommand and pOrg == ctx.org)) then return fail('Seule la patrouille concernée ou le poste de régulation de son service peut lever l\'alerte.') end
    local u = units[pOrg] and units[pOrg][id]
    if u and u.status == 'urgence' then u.status, u.since = FIRST_STATUS, now() end
    panicEnd(pOrg, id, ctx.name)
    return { ok = true }
end)

RegisterNetEvent('shado_pv:cicPanicKey', function()
    local src = source
    local x = ESX.GetPlayerFromId(src)
    local job = x and (x.getJob and x.getJob() or x.job)
    local org = job and PV.jobToOrg[job.name]
    if not org then return end
    init(org)
    local ok, msg = triggerPanicFor(org, x.identifier, x.getName and x.getName() or '')
    if not ok and msg then PV.toast(src, msg, 'warn', 'Centre opérationnel') end
end)

local function dayRange(p)
    local from = tonumber(p.from)
    local to = tonumber(p.to)
    if not from then
        local t = os.date('*t', now())
        from = os.time({ year = t.year, month = t.month, day = t.day, hour = 0, min = 0, sec = 0 })
    end
    return from, to or (from + 86400)
end

local function journalRows(ctx, p, limit)
    local from, to = dayRange(p)
    local sql, args = 'SELECT `at`, `kind`, `text`, `author` FROM `shado_pv_cic_log` WHERE `org` = ? AND `at` >= ? AND `at` < ?', { ctx.org, from, to }
    local kind = oneLine(p.kind, 16)
    if kind ~= '' then sql = sql .. ' AND `kind` = ?' args[#args + 1] = kind end
    sql = sql .. ' ORDER BY `at` ASC, `id` ASC LIMIT ' .. limit
    return MySQL.query.await(sql, args) or {}, from, to
end

register('t_cicJournal', function(ctx, p)
    local r = need(ctx)
    if not r or not PV.tabletteRights(ctx).journal then return fail('Accès refusé.') end
    local rows, from, to = journalRows(ctx, p, tonumber(J.listLimit) or 500)
    return { list = rows, from = from, to = to, canNote = true }
end)

register('t_cicJournalExport', function(ctx, p)
    local r = need(ctx)
    if not r or not PV.tabletteRights(ctx).journal then return fail('Accès refusé.') end
    if J.export == false then return fail('L\'export est désactivé.') end
    local rows, from = journalRows(ctx, p, tonumber(J.exportMax) or 2000)
    local lines = { ('MAIN COURANTE — %s — %s'):format(((Config.Orgs[ctx.org] or {}).label or ctx.org), os.date('%d/%m/%Y', from)), '' }
    for _, e in ipairs(rows) do
        lines[#lines + 1] = ('%s | %-11s | %s%s'):format(os.date('%H:%M:%S', e.at), (e.kind or ''):upper(), e.text, (e.author or '') ~= '' and (' (' .. e.author .. ')') or '')
    end
    PV.logConsult(ctx, 'journal', 'Export main courante ' .. os.date('%d/%m/%Y', from))
    return { text = table.concat(lines, '\n'), filename = ('main-courante-%s-%s.txt'):format(ctx.org, os.date('%Y%m%d', from)) }
end)

register('t_cicJournalNote', function(ctx, p)
    local r = need(ctx)
    if not r then return fail('Accès refusé.') end
    local text = oneLine(p.text, 300)
    if #text < 3 then return fail('Saisissez la note (3 caractères minimum).') end
    jlog(ctx.org, 'note', text, ctx.name)
    return { ok = true }
end)

register('t_cicHandover', function(ctx, p)
    local r, opc = opNeed(ctx)
    if not r then return fail(opc) end
    if not isHolder(ctx) and not isRank(ctx) then return fail('Réservé au titulaire du poste.') end
    local text = oneLine(p.text, 400)
    handover[ctx.org] = text ~= '' and { text = text, by = ctx.name, at = now() } or nil
    if text ~= '' then jlog(ctx.org, 'releve', ('Consignes de relève (%s) : %s'):format(opc.short, text), ctx.name) end
    return { ok = true }
end)

local PH = C.phone or {}
local function newExternalCall(org, d)
    init(org)
    seq = seq + 1
    calls[org][seq] = { id = seq, prio = d.prio or 1, title = oneLine(d.title, 80), address = '', note = oneLine(d.note, 300),
        x = d.x, y = d.y, status = 'open', by = d.by or 'Appel téléphonique', at = now(), units = {}, ext = true }
    jlog(org, 'externe', ('Appel #%d (%s) — %s'):format(seq, d.by or 'téléphone', d.title), d.by)
    opNotify(org, 'Nouvel appel du public', ('%s%s'):format(d.title, d.note and d.note ~= '' and (' — ' .. oneLine(d.note, 100)) or ''), 'danger')
    return seq
end

local function playerPos(src)
    if not src then return nil end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local c = GetEntityCoords(ped)
    return c.x, c.y
end

local function playerName(src)
    local x = src and ESX.GetPlayerFromId(src)
    return x and (x.getName and x.getName() or x.name) or 'Appelant inconnu'
end

local function orgsOfCompany(company)
    local map = ((PH.lbPhone or {}).companies or {})[company]
    if map then return type(map) == 'table' and map or { map } end
    local o = PV.jobToOrg[company]
    return o and { o } or {}
end

local lastCall = {}
local function fromPhone(kind, company, src, number, message, coords, anonymous)
    if PH.enabled == false or (PH.lbPhone or {}).enabled == false then return end
    local orgs = orgsOfCompany(company)
    if #orgs == 0 then return end
    local cfg = kind == 'message' and (PH.messages or {}) or (PH.calls or {})
    if cfg.enabled == false then return end
    local key = ('%s:%s'):format(kind, number or src or '?')
    if kind == 'call' and lastCall[key] and now() - lastCall[key] < (cfg.dedupe or 45) then return end
    lastCall[key] = now()
    local x, y
    if coords and coords.x then x, y = coords.x, coords.y else x, y = playerPos(src) end
    local who = anonymous and 'Appelant anonyme' or playerName(src)
    local label = kind == 'message' and 'Message au service' or 'Appel entrant'
    for _, org in ipairs(orgs) do
        newExternalCall(org, { prio = cfg.prio or (kind == 'call' and 1 or 2), title = label .. (number and (' — ' .. number) or ''), note = (kind == 'message' and message or ('Appelant : ' .. who)), x = x, y = y, by = who })
    end
end

AddEventHandler('lb-phone:newCompanyMessage', function(d)
    if type(d) ~= 'table' or d.sentByEmployee then return end
    local src
    pcall(function() src = exports[LBP.resource() or 'lb-phone']:GetSourceFromNumber(d.sender) end)
    if src == false then src = nil end
    fromPhone('message', tostring(d.company or ''), src, (not d.anonymous) and tostring(d.sender or '') or nil, tostring(d.message or ''), d.coords, d.anonymous)
end)

AddEventHandler('lb-phone:newCall', function(call)
    if type(call) ~= 'table' or not call.company then return end
    local num, src
    local caller = call.caller
    if type(caller) == 'table' then num, src = caller.number, caller.source else num = caller end
    if not src and num then pcall(function() src = exports[LBP.resource() or 'lb-phone']:GetSourceFromNumber(tostring(num)) end) end
    if src == false then src = nil end
    local hidden = call.hideCallerId == true
    fromPhone('call', tostring(call.company), src, (not hidden and num) and tostring(num) or nil, nil, nil, hidden)
end)

local function emergencyCall(src, number, message)
    if PH.enabled == false then return false end
    local def = (PH.numbers or {})[tostring(number or ''):lower():gsub('%s', '')]
    if not def then return false end
    if not PV.rate('phone:' .. tostring(src), PH.rateMax or 5, 60) then return false end
    local x, y = playerPos(src)
    local who = playerName(src)
    for _, org in ipairs(def.orgs or {}) do
        newExternalCall(org, { prio = def.prio or 1, title = (def.label or ('Appel ' .. number)), note = tostring(message or ''), x = x, y = y, by = who })
    end
    return true
end
exports('EmergencyCall', emergencyCall)

exports('IsOnDuty', function(src)
    local x = ESX.GetPlayerFromId(src)
    if not x then return false end
    local job = x.getJob and x.getJob() or x.job
    return PV.dutyIsOn(x.identifier, job.name) == true
end)

local prlfCalls = {}
local PRLF_JOBS = { pn = 'police' }

exports('DispatchCall', function(key, job, data)
    if type(data) ~= 'table' then return false end
    job = tostring(job or '')
    local org = PV.jobToOrg[PRLF_JOBS[job] or job]
    if not org then return false end
    key = tostring(key)
    prlfCalls[key] = prlfCalls[key] or {}
    if prlfCalls[key][org] then return true end
    local c = data.coords or {}
    local prio = ({ high = 1, medium = 2, low = 3 })[data.priority] or 2
    local n = newExternalCall(org, { prio = prio, title = tostring(data.title or 'Appel'),
        note = tostring(data.description or ''), x = c.x, y = c.y, by = 'Dispatch' })
    calls[org][n].address = oneLine(data.address, 80)
    prlfCalls[key][org] = n
    return true
end)

exports('DispatchTaken', function(key, takenBy)
    for org, n in pairs(prlfCalls[tostring(key)] or {}) do
        local call = calls[org] and calls[org][n]
        if call then
            call.note = oneLine(('Pris par %s — %s'):format(takenBy, call.note or ''), 300)
            jlog(org, 'externe', ('Appel #%d pris par %s'):format(n, takenBy), takenBy)
            opNotify(org, 'Appel pris', ('#%d %s — %s'):format(n, call.title, takenBy), 'info')
        end
    end
end)

RegisterNetEvent('shado_pv:emergencyCall', function(number, message)
    if PH.allowClientEvent == false then return end
    emergencyCall(source, number, message)
end)
