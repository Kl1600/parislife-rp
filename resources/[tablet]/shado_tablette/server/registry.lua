local T = Config.Tablette or {}
local RG = T.registry or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine

local TYPES = RG.types or {}
local ORDER = { 'cellule', 'transfert', 'cj', 'arme', 'lien', 'renseignement', 'requisition', 'objet', 'constat', 'scelle', 'mandat', 'note', 'inspection' }

MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_reg` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `type` VARCHAR(20) NOT NULL,
            `number` VARCHAR(30) NOT NULL DEFAULT '',
            `org` VARCHAR(40) NOT NULL DEFAULT '',
            `status` VARCHAR(20) NOT NULL,
            `title` VARCHAR(220) NOT NULL DEFAULT '',
            `data` MEDIUMTEXT NULL,
            `search` VARCHAR(400) NOT NULL DEFAULT '',
            `pkey` VARCHAR(60) NULL,
            `due_at` INT UNSIGNED NULL,
            `author` VARCHAR(100) NOT NULL,
            `author_id` VARCHAR(100) NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            `updated_at` INT UNSIGNED NOT NULL,
            `closed_at` INT UNSIGNED NULL,
            PRIMARY KEY (`id`),
            KEY `idx_type` (`type`, `status`),
            KEY `idx_due` (`due_at`),
            KEY `idx_pkey` (`type`, `pkey`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_reg_ev` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `reg_id` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL DEFAULT 'note',
            `text` VARCHAR(500) NOT NULL,
            `author` VARCHAR(100) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`), KEY `idx_reg` (`reg_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
    if not ok then print(('^1[shado_pv] registre : %s^7'):format(tostring(err))) end
end)

local function on() return RG.enabled ~= false end

local function isMember(ctx) return ctx.org ~= nil and not ctx.readOnly end

local function hasRole(ctx, role)
    if role == 'member' then return isMember(ctx) end
    if role == 'opj' then return isMember(ctx) and (ctx.boss == true or (ctx.dg ~= nil and (ctx.grade or 0) >= (ctx.dg.create or 99))) end
    if role == 'magistrat' then return JX.isMagistrat(ctx) == true end
    if role == 'inspection' then return ctx.grants ~= nil and ctx.grants.inspection == true end
    return false
end

local function canWrite(ctx, def)
    if def.habil and RG.habilGate ~= false and not ctx.boss and (ctx.grade or 0) < (def.manageGrade or 2) and not (ctx.grants and ctx.grants[def.habil]) then return false end
    for _, r in ipairs(def.write or {}) do
        if r == 'manager' then
            if isMember(ctx) and (ctx.boss or (ctx.grade or 0) >= (def.manageGrade or 3)) then return true end
        elseif hasRole(ctx, r) then return true end
    end
    return false
end

local function canManage(ctx, def)
    if ctx.boss and def.vis ~= 'inspection' then return true end
    if def.manageGrade and def.manageGrade >= 99 then return hasRole(ctx, 'inspection') end
    return ctx.org ~= nil and (ctx.grade or 0) >= (def.manageGrade or 2)
end

local function canReadType(ctx, def)
    if def.vis == 'inspection' then return hasRole(ctx, 'inspection') end
    if def.vis == 'targeted' or def.vis == 'all' then return ctx.org ~= nil or JX.isMagistrat(ctx) end
    return ctx.org ~= nil
end

local function decode(row) return PV.decode(row.data, {}) end

local function visible(ctx, def, row, data)
    if def.vis == 'inspection' then return hasRole(ctx, 'inspection') end
    if def.vis == 'all' then return ctx.org ~= nil or JX.isMagistrat(ctx) end
    if def.vis == 'targeted' then
        if JX.isMagistrat(ctx) then return true end
        if not ctx.org then return false end
        if row.org == ctx.org then return true end
        data = data or decode(row)
        return data._dest == ctx.org
    end
    return ctx.org ~= nil and row.org == ctx.org
end

local function typeOf(key) return TYPES[tostring(key or '')] end

local function orgList()
    local out = {}
    for k, v in pairs(Config.Orgs or {}) do out[#out + 1] = { k, v.label or k } end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

local function sitesFor(ctx, all)
    local out = {}
    for _, s in ipairs(RG.sites or {}) do
        if all or ctx.boss or s.org == ctx.org then out[#out + 1] = s end
    end
    return out
end

local function optionsOf(ctx, f)
    if f.options then return f.options end
    if f.optionsFrom == 'orgs' then return orgList() end
    if f.optionsFrom == 'sites' then
        local o = {}
        for _, s in ipairs(RG.sites or {}) do o[#o + 1] = { s.key, s.label } end
        return o
    end
    if f.optionsFrom == 'cells' then
        local o = {}
        for _, s in ipairs(RG.sites or {}) do
            for _, c in ipairs(s.cells or {}) do o[#o + 1] = { s.key .. ':' .. c, ('%s — %s'):format(s.label, c) } end
        end
        return o
    end
    if f.optionsFrom == 'bases' then
        local o = {}
        for _, b in ipairs(RG.requisitionBases or {}) do o[#o + 1] = { b, b } end
        return o
    end
    return {}
end

local function clip(s, max)
    max = max or 200
    if utf8.len(s) and utf8.len(s) > max then s = s:sub(1, (utf8.offset(s, max + 1) or (max + 1)) - 1) end
    return s
end

local function clean(ctx, def, values, cur)
    local out, errs = {}, nil
    values = type(values) == 'table' and values or {}
    for _, f in ipairs(def.fields) do
        if f.key then
            local v = values[f.key]
            local val
            if f.type == 'number' then
                val = tonumber(v)
                if val then val = math.max(f.min or -1e9, math.min(f.max or 1e9, math.floor(val))) end
            elseif f.type == 'datetime' then
                val = tonumber(v)
                if val then val = math.floor(val) end
                if val and (val < 946684800 or val > 4102444800) then val = nil end
            elseif f.type == 'select' then
                val = tostring(v or '')
                local ok = val == '' and not f.required
                for _, o in ipairs(optionsOf(ctx, f)) do if o[1] == val then ok = true break end end
                if not ok then val = nil end
            else
                val = tostring(v or '')
                if f.type == 'textarea' then val = val:gsub('[%z\1-\9\11-\31]', ' ') else val = val:gsub('%c', ' ') end
                val = val:gsub('^%s+', ''):gsub('%s+$', '')
                val = clip(val, f.max or 120)
            end
            if f.required and (val == nil or val == '') then return nil, ('Champ obligatoire : %s.'):format(f.label) end
            out[f.key] = val
        end
    end
    return out
end

local function fmt(def, data, opts)
    local s = def.title:gsub('{([%w_]+)}', function(k)
        local v = data[k]
        if v == nil or v == '' then return '' end
        for _, f in ipairs(def.fields) do
            if f.key == k and f.type == 'select' and f.options then
                for _, o in ipairs(f.options) do if o[1] == v then return o[2] end end
            end
        end
        if k == 'cell' then return (tostring(v):match(':(.+)$')) or tostring(v) end
        if k == 'from' or k == 'to' then
            local site, cell = tostring(v):match('^([%w_]+):?(.*)$')
            for _, st in ipairs(RG.sites or {}) do
                if st.key == site then return cell ~= '' and (st.label .. ' ' .. cell) or st.label end
            end
        end
        return tostring(v)
    end)
    s = s:gsub('%s+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    return clip(s, 200)
end

local function searchText(data)
    local parts = {}
    for _, v in pairs(data) do
        if type(v) == 'string' or type(v) == 'number' then parts[#parts + 1] = PV.norm(tostring(v)) end
    end
    table.sort(parts)
    return clip(table.concat(parts, ' '), 380)
end

local function addEvent(id, kind, text, author)
    MySQL.insert('INSERT INTO `shado_pv_reg_ev` (`reg_id`, `kind`, `text`, `author`, `at`) VALUES (?, ?, ?, ?, ?)', { id, kind, clip(oneLine(text, 500), 480), oneLine(author or '', 100), now() })
end

local function isClosed(def, status)
    for _, s in ipairs(def.statuses) do if s[1] == status then return s[4] == true end end
    return false
end

local function statusLabel(def, status)
    for _, s in ipairs(def.statuses) do if s[1] == status then return s[2] end end
    return status
end

local function rightsInit(start)
    local r = {}
    for _, d in ipairs(RG.cellRights or {}) do r[d.key] = { state = 'attente', limit = start + d.limitMin * 60 } end
    return r
end

local function nextDue(def, data, row)
    if def.rights then
        local due
        for k, r in pairs(data.rights or {}) do
            if r.state == 'attente' and (not due or r.limit < due) then due = r.limit end
        end
        return due
    end
    if def.dueField then return tonumber(data[def.dueField]) end
    if def.dueHours then return (row and row.created_at or now()) + (tonumber(data[def.dueHours]) or 48) * 3600 end
    if def.pointage then return (data._lastPoint or (row and row.created_at) or now()) + (tonumber(data[def.pointage]) or 7) * 86400 end
end

local function notifyAuthor(row, def, n)
    pcall(PV.pushNotify, row.author_id, n)
end

local function summary(def, row, data, t)
    local open = not isClosed(def, row.status)
    return {
        id = row.id, number = row.number, title = row.title, status = row.status, at = row.created_at, upd = row.updated_at,
        due = row.due_at, overdue = open and row.due_at ~= nil and row.due_at < t, author = row.author, d = data,
    }
end

PV.regModules = function(ctx)
    local out = {}
    if not on() or ctx.org == nil and not JX.isMagistrat(ctx) then return out end
    for _, k in ipairs(ORDER) do
        local def = TYPES[k]
        if def and canReadType(ctx, def) then out[#out + 1] = k end
    end
    if ctx.org and PV.canSeeStats and PV.canSeeStats(ctx) then out[#out + 1] = 'heat' end
    return out
end

PV.regAccess = function(ctx, id)
    local row = MySQL.single.await('SELECT * FROM `shado_pv_reg` WHERE `id` = ?', { tonumber(id) or 0 })
    if not row then return nil, 'Élément introuvable.' end
    local def = typeOf(row.type)
    if not def or def.attach == false then return nil, 'Pièces jointes indisponibles.' end
    if not visible(ctx, def, row) then return nil, 'Accès refusé.' end
    return { read = true, write = canWrite(ctx, def) and not isClosed(def, row.status), label = row.number }
end

register('t_regMeta', function(ctx)
    if not on() then return fail('Module désactivé.') end
    local types = {}
    for _, k in ipairs(ORDER) do
        local def = TYPES[k]
        if def and canReadType(ctx, def) then
            local fields = {}
            for _, f in ipairs(def.fields) do
                local c = {}
                for a, b in pairs(f) do c[a] = b end
                if f.key and f.type == 'select' then c.options = optionsOf(ctx, f) end
                if c.optionsFrom == 'cells' then
                    local o = {}
                    for _, st in ipairs(sitesFor(ctx)) do for _, cell in ipairs(st.cells or {}) do o[#o + 1] = { st.key .. ':' .. cell, ('%s — %s'):format(st.label, cell) } end end
                    c.options = o
                end
                fields[#fields + 1] = c
            end
            types[k] = {
                key = k, label = def.label, plural = def.plural, icon = def.icon, fields = fields, statuses = def.statuses, sub = def.sub,
                canWrite = canWrite(ctx, def), canManage = canManage(ctx, def), attach = def.attach ~= false and k ~= 'cellule', graph = def.graph == true,
                rights = def.rights == true, pointage = def.pointage ~= nil, respondDest = def.respondDest == true, noteOnClose = def.noteOnClose == true,
                confidential = def.confidential == true, ack = def.ack == true, custody = def.custody == true, exec = def.exec ~= nil,
            }
        end
    end
    local sites = {}
    for _, s in ipairs(sitesFor(ctx)) do sites[#sites + 1] = { key = s.key, label = s.label, org = s.org, cells = s.cells } end
    local cr = {}
    for _, r in ipairs(RG.cellRights or {}) do cr[#cr + 1] = { key = r.key, label = r.label, limitMin = r.limitMin } end
    return { types = types, sites = sites, cellRights = cr, orgs = orgList(), heatPeriods = (RG.heat or {}).periods or { 1, 7, 30, 90 }, org = ctx.org }
end)

local function etStatuses(def) return def.statuses end

local function ackView(ctx, def, data)
    if not def.ack then return nil end
    local acks = type(data._acks) == 'table' and data._acks or {}
    local list, n = {}, 0
    for _, a in pairs(acks) do n = n + 1; list[#list + 1] = { n = a.n, at = a.at } end
    table.sort(list, function(a, b) return (a.at or 0) < (b.at or 0) end)
    return { n = n, mine = acks[ctx.identifier] ~= nil, list = canManage(ctx, def) and list or nil }
end

register('t_regList', function(ctx, p)
    local def = typeOf(p.type)
    if not on() or not def or not canReadType(ctx, def) then return fail('Accès refusé.') end
    if not PV.rate('reglist:' .. ctx.identifier, 120, 60) then return fail('Trop de requêtes.') end
    local q = PV.norm(p.q)
    local sql, args = 'SELECT * FROM `shado_pv_reg` WHERE `type` = ?', { p.type }
    if def.vis == 'org' then sql = sql .. ' AND `org` = ?'; args[#args + 1] = ctx.org or '' end
    if #q >= 2 then sql = sql .. ' AND `search` LIKE ?'; args[#args + 1] = '%' .. q:gsub('[%%_]', '') .. '%' end
    local want = tostring(p.status or '')
    local closed = {}
    for _, s in ipairs(def.statuses) do if s[4] then closed[#closed + 1] = s[1] end end
    sql = sql .. ' ORDER BY `id` DESC LIMIT 300'
    local rows = MySQL.query.await(sql, args) or {}
    local list, t = {}, now()
    for _, r in ipairs(rows) do
        local data = decode(r)
        if visible(ctx, def, r, data) then
            local cl = isClosed(def, r.status)
            if want == '' or (want == 'open' and not cl) or (want == 'closed' and cl) or want == r.status then
                local sm = summary(def, r, data, t)
                sm.ack = ackView(ctx, def, data)
                data._acks = nil
                list[#list + 1] = sm
                data._dest = nil
            end
        end
    end
    return { list = list }
end)

local function loadRow(ctx, id)
    local row = MySQL.single.await('SELECT * FROM `shado_pv_reg` WHERE `id` = ?', { tonumber(id) or 0 })
    if not row then return nil, nil, nil, 'Élément introuvable.' end
    local def = typeOf(row.type)
    if not def then return nil, nil, nil, 'Type inconnu.' end
    local data = decode(row)
    if not visible(ctx, def, row, data) then return nil, nil, nil, 'Accès refusé.' end
    return row, def, data
end

local function insTry(plate)
    if not PV.insuranceOf then return nil end
    local raw = tostring(plate or ''):upper():gsub('^%s+', ''):gsub('%s+$', '')
    if raw == '' then return nil end
    local tries = { raw, raw:gsub('[%s%-]', ''), (raw:gsub('[%s%-]', ''):gsub('^(%a%a)(%d%d%d)(%a%a)$', '%1 %2 %3')) }
    for _, p in ipairs(tries) do
        local r = PV.insuranceOf(p)
        if r and r.insured ~= false then return r end
    end
    return { insured = false }
end

register('t_regGet', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    local evs = {}
    for _, e in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_reg_ev` WHERE `reg_id` = ? ORDER BY `id` DESC LIMIT 100', { row.id }) or {}) do
        evs[#evs + 1] = { id = e.id, kind = e.kind, text = e.text, author = e.author, at = e.at }
    end
    local t = now()
    local extra = {}
    if def.insurance then
        extra.insurance = {}
        for _, k in ipairs(def.insurance) do extra.insurance[k] = insTry(data[k]) end
    end
    if def.confidential then pcall(PV.logConsult, ctx, 'inspection', row.number) end
    local ackv = ackView(ctx, def, data)
    data._dest = nil
    data._acks = nil
    local view = summary(def, row, data, t)
    view.ack = ackv
    view.events = evs
    view.extra = extra
    view.closed = isClosed(def, row.status)
    view.mine = row.author_id == ctx.identifier
    view.canEdit = not view.closed and canWrite(ctx, def) and (view.mine or canManage(ctx, def))
    local dest = def.respondDest and ctx.org ~= nil and ctx.org ~= row.org and decode(row)._dest == ctx.org
    view.dest = dest == true
    local ex = def.exec ~= nil and hasRole(ctx, def.exec)
    view.execOnly = ex and not (canManage(ctx, def) or view.mine)
    view.canStatus = not view.closed and (canManage(ctx, def) or view.mine or dest == true or ex)
    view.canCustody = def.custody == true and not view.closed and canWrite(ctx, def)
    return { item = view }
end)

local function prepare(ctx, def, row, data)
    local d = data
    if def.destSite then
        local site = tostring(d[def.destSite] or ''):match('^([%w_]+)')
        for _, s in ipairs(RG.sites or {}) do if s.key == site then d._dest = s.org end end
    end
    if def.destField then d._dest = tostring(d[def.destField] or '') end
    return d
end

register('t_regSave', function(ctx, p)
    local def = typeOf(p.type)
    if not on() or not def then return fail('Type inconnu.') end
    if not canWrite(ctx, def) then return fail('Votre habilitation ne permet pas cette saisie.') end
    if not PV.rate('regsave:' .. ctx.identifier, RG.rateMax or 40, 60) then return fail('Trop d\'actions : patientez une minute.') end
    local values, err = clean(ctx, def, p.values)
    if not values then return fail(err) end
    local t = now()
    local id = tonumber(p.id)
    if def.unique then
        local key = PV.norm(values[def.unique])
        if key == '' then return fail('Valeur unique manquante.') end
        local dup = MySQL.single.await('SELECT `id`, `number` FROM `shado_pv_reg` WHERE `type` = ? AND `pkey` = ? AND `id` <> ? LIMIT 1', { p.type, key, id or 0 })
        if dup then return fail(('Ce numéro existe déjà (%s).'):format(dup.number)) end
        values._pkey = key
    end
    if def.rights and values.cell then
        local busy = MySQL.single.await('SELECT `id` FROM `shado_pv_reg` WHERE `type` = ? AND `status` = ? AND `search` LIKE ? AND `id` <> ? LIMIT 1', { 'cellule', 'actif', '%' .. PV.norm(values.cell) .. '%', id or 0 })
        if busy then
            local rows = MySQL.query.await('SELECT `id`, `data` FROM `shado_pv_reg` WHERE `type` = ? AND `status` = ? AND `id` <> ?', { 'cellule', 'actif', id or 0 }) or {}
            for _, r in ipairs(rows) do if decode(r).cell == values.cell then return fail('Cette cellule est déjà occupée.') end end
        end
    end
    if id then
        local row, _, old, e2 = loadRow(ctx, id)
        if not row then return fail(e2) end
        if row.type ~= p.type then return fail('Type incohérent.') end
        if isClosed(def, row.status) then return fail('Dossier clos : modification impossible.') end
        if not (row.author_id == ctx.identifier or canManage(ctx, def)) then return fail('Seul l\'auteur ou un responsable peut modifier.') end
        for k, v in pairs(old) do if values[k] == nil and k:sub(1, 1) == '_' or k == 'rights' or k == 'points' then values[k] = v end end
        if def.ack then values._acks = nil end
        if old._lastPoint then values._lastPoint = old._lastPoint end
        prepare(ctx, def, row, values)
        local due = nextDue(def, values, row)
        MySQL.update.await('UPDATE `shado_pv_reg` SET `title` = ?, `data` = ?, `search` = ?, `pkey` = ?, `due_at` = ?, `updated_at` = ? WHERE `id` = ?',
            { fmt(def, values), json.encode(values), searchText(values), values._pkey, due, t, id })
        addEvent(id, 'edit', 'Fiche modifiée.', ctx.name)
        return { ok = true, id = id }
    end
    prepare(ctx, def, nil, values)
    if def.rights then values.rights = rightsInit(t) end
    if def.custody then values._holder = ctx.name; values._holderAt = t end
    local row = { created_at = t }
    local due = nextDue(def, values, row)
    local newId = MySQL.insert.await('INSERT INTO `shado_pv_reg` (`type`, `number`, `org`, `status`, `title`, `data`, `search`, `pkey`, `due_at`, `author`, `author_id`, `created_at`, `updated_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { p.type, '', ctx.org or '', def.start, fmt(def, values), json.encode(values), searchText(values), values._pkey, due, ctx.name, ctx.identifier, t, t })
    if not newId then return fail('Enregistrement impossible.') end
    local number = ('%s-%s-%04d'):format(def.prefix, os.date('%y', t), newId)
    MySQL.update.await('UPDATE `shado_pv_reg` SET `number` = ? WHERE `id` = ?', { number, newId })
    addEvent(newId, 'create', def.label .. ' enregistré(e).', ctx.name)
    if def.destField and values._dest and values._dest ~= '' then
        pcall(PV.notifyOrg, values._dest, 0, { cat = 'systeme', kind = 'info', title = 'Réquisition reçue', text = ('%s — %s'):format(number, values.objet or ''), at = t }, ctx.identifier)
    end
    if def.broadcast then
        for _, o in ipairs(orgList()) do
            pcall(PV.notifyOrg, o[1], 1, { cat = 'mandat', kind = 'warn', title = def.label .. ' délivré', text = ('%s — %s'):format(number, fmt(def, values)), at = t }, ctx.identifier)
        end
    end
    if def.ack and ctx.org then
        local k = values.prio == 'urgent' and 'danger' or values.prio == 'important' and 'warn' or 'info'
        pcall(PV.notifyOrg, ctx.org, 0, { cat = 'systeme', kind = k, title = 'Note de service', text = fmt(def, values), at = t }, ctx.identifier)
    end
    if def.destSite and values._dest and values._dest ~= ctx.org then
        pcall(PV.notifyOrg, values._dest, 1, { cat = 'systeme', kind = 'info', title = 'Transfèrement annoncé', text = fmt(def, values), at = t }, ctx.identifier)
    end
    return { ok = true, id = newId, number = number }
end)

register('t_regStatus', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    local target = tostring(p.status or '')
    local ok = false
    for _, s in ipairs(def.statuses) do if s[1] == target then ok = true end end
    if not ok then return fail('Statut inconnu.') end
    if isClosed(def, row.status) then return fail('Dossier déjà clos.') end
    local dest = def.respondDest and ctx.org and data._dest == ctx.org and ctx.org ~= row.org
    local author = row.author_id == ctx.identifier
    local ex = def.exec ~= nil and hasRole(ctx, def.exec) and (target == 'execution' or target == 'execute')
    if not (canManage(ctx, def) or author or dest or ex) then return fail('Action non autorisée.') end
    if dest and not (target == 'repondue' or target == 'refusee') then return fail('Le destinataire ne peut que répondre ou refuser.') end
    if (target == 'valide' or target == 'refuse') and row.type == 'transfert' and not canManage(ctx, def) then return fail('Validation réservée aux responsables.') end
    local note = clip(oneLine(p.note, 400), 380)
    if (isClosed(def, target) and (def.noteOnClose or dest)) and note == '' then return fail('Précisez la suite donnée (note obligatoire).') end
    local t = now()
    local closed = isClosed(def, target)
    local due = (not closed) and row.due_at or nil
    if def.dueOpen and not closed then
        local keep = false
        for _, s in ipairs(def.dueOpen) do if s == target then keep = true end end
        if not keep then due = nil end
    end
    if closed and row.type == 'cellule' then data.leftAt = t end
    MySQL.update.await('UPDATE `shado_pv_reg` SET `status` = ?, `due_at` = ?, `data` = ?, `updated_at` = ?, `closed_at` = ? WHERE `id` = ?', { target, due, json.encode(data), t, closed and t or nil, row.id })
    addEvent(row.id, 'status', ('%s%s'):format(statusLabel(def, target), note ~= '' and (' — ' .. note) or ''), ctx.name)
    if dest then notifyAuthor(row, def, { cat = 'systeme', kind = target == 'repondue' and 'ok' or 'warn', title = 'Réquisition : ' .. statusLabel(def, target), text = row.number, at = t }) end
    return { ok = true }
end)

register('t_regNote', function(ctx, p)
    local row, def, _, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not canWrite(ctx, def) and not canManage(ctx, def) then return fail('Action non autorisée.') end
    local note = clip(oneLine(p.text, 400), 380)
    if note == '' then return fail('Saisissez une note.') end
    addEvent(row.id, 'note', note, ctx.name)
    return { ok = true }
end)

register('t_regAck', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not def.ack or isClosed(def, row.status) then return fail('Action impossible.') end
    if not isMember(ctx) then return fail('Action non autorisée.') end
    data._acks = type(data._acks) == 'table' and data._acks or {}
    if data._acks[ctx.identifier] then return { ok = true } end
    data._acks[ctx.identifier] = { n = ctx.name, at = now() }
    MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ? WHERE `id` = ?', { json.encode(data), row.id })
    addEvent(row.id, 'ack', 'Lu et pris en compte.', ctx.name)
    return { ok = true }
end)

register('t_regCustody', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not def.custody or isClosed(def, row.status) then return fail('Action impossible.') end
    if not canWrite(ctx, def) then return fail('Action non autorisée.') end
    if not PV.rate('regcust:' .. ctx.identifier, 30, 60) then return fail('Trop d\'actions : patientez.') end
    local to = clip(oneLine(p.to, 80), 80)
    if to == '' then return fail('Indiquez le nouveau détenteur.') end
    local why = clip(oneLine(p.note, 160), 150)
    local from = data._holder or row.author
    local where
    for _, f in ipairs(def.fields) do
        if f.key == 'stockage' then
            for _, o in ipairs(f.options or {}) do if o[1] == tostring(p.where or '') then where = o end end
        end
    end
    data._holder = to
    data._holderAt = now()
    if where then data.stockage = where[1] end
    MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(data), now(), row.id })
    addEvent(row.id, 'custody', ('Garde transférée : %s → %s%s%s'):format(from, to, where and (' (' .. where[2] .. ')') or '', why ~= '' and (' — ' .. why) or ''), ctx.name)
    return { ok = true }
end)

register('t_regRight', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not def.rights or isClosed(def, row.status) then return fail('Action impossible.') end
    if not canWrite(ctx, def) then return fail('Action non autorisée.') end
    local key, state = tostring(p.key or ''), tostring(p.state or '')
    local r = (data.rights or {})[key]
    if not r or not (state == 'fait' or state == 'refuse' or state == 'attente') then return fail('Droit inconnu.') end
    local t = now()
    r.state = state
    r.at = state ~= 'attente' and t or nil
    r.by = state ~= 'attente' and ctx.name or nil
    r.note = clip(oneLine(p.note, 160), 150)
    r.sent = nil
    local label = key
    for _, d in ipairs(RG.cellRights or {}) do if d.key == key then label = d.label end end
    MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ?, `due_at` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(data), nextDue(def, data, row), t, row.id })
    addEvent(row.id, 'right', ('Droit « %s » : %s%s'):format(label, state == 'fait' and 'notifié / accompli' or state == 'refuse' and 'refusé par la personne' or 'remis en attente', r.note ~= '' and (' — ' .. r.note) or ''), ctx.name)
    return { ok = true }
end)

register('t_regPoint', function(ctx, p)
    local row, def, data, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not def.pointage or isClosed(def, row.status) then return fail('Action impossible.') end
    if not isMember(ctx) then return fail('Action non autorisée.') end
    local t = now()
    data._lastPoint = t
    data._missed = tonumber(data._missed) or 0
    data._sent = nil
    MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ?, `due_at` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(data), nextDue(def, data, row), t, row.id })
    addEvent(row.id, 'pointage', 'Pointage enregistré' .. (clip(oneLine(p.note, 160), 150) ~= '' and (' — ' .. clip(oneLine(p.note, 160), 150)) or '') .. '.', ctx.name)
    return { ok = true }
end)

register('t_regDelete', function(ctx, p)
    local row, def, _, err = loadRow(ctx, p.id)
    if not row then return fail(err) end
    if not ctx.boss or def.vis == 'inspection' then return fail('Suppression réservée à la direction.') end
    MySQL.update.await('DELETE FROM `shado_pv_reg` WHERE `id` = ?', { row.id })
    MySQL.update.await('DELETE FROM `shado_pv_reg_ev` WHERE `reg_id` = ?', { row.id })
    pcall(function() MySQL.update.await('DELETE FROM `shado_pv_attach` WHERE `kind` = ? AND `ref_id` = ?', { 'reg', row.id }) end)
    return { ok = true }
end)

register('t_heat', function(ctx, p)
    if not ctx.org or not (PV.canSeeStats and PV.canSeeStats(ctx)) then return fail('Accès refusé.') end
    local days = tonumber(p.days) or 7
    local okp = false
    for _, d in ipairs((RG.heat or {}).periods or { 1, 7, 30, 90 }) do if d == days then okp = true end end
    if not okp then days = 7 end
    local rows = {}
    local ok = pcall(function()
        rows = MySQL.query.await('SELECT `x`, `y`, `prio` FROM `shado_pv_cic_calls` WHERE `org` = ? AND `created_at` >= ? AND `x` IS NOT NULL AND `y` IS NOT NULL ORDER BY `id` DESC LIMIT 3000', { ctx.org, now() - days * 86400 }) or {}
    end)
    if not ok then rows = {} end
    local pts = {}
    for _, r in ipairs(rows) do pts[#pts + 1] = { r.x, r.y, r.prio } end
    return { points = pts, days = days, map = (T.cic or {}).map }
end)

CreateThread(function()
    Wait(20000)
    while true do
        local ok, err = pcall(function()
            local t = now()
            local rows = MySQL.query.await('SELECT * FROM `shado_pv_reg` WHERE `due_at` IS NOT NULL AND `due_at` < ? AND `closed_at` IS NULL LIMIT 200', { t }) or {}
            for _, row in ipairs(rows) do
                local def = typeOf(row.type)
                if def and not isClosed(def, row.status) then
                    local data = decode(row)
                    local alert = false
                    if def.rights then
                        for k, r in pairs(data.rights or {}) do
                            if r.state == 'attente' and r.limit < t and not r.sent then
                                r.sent = true
                                alert = true
                                local label = k
                                for _, d in ipairs(RG.cellRights or {}) do if d.key == k then label = d.label end end
                                addEvent(row.id, 'alert', ('Délai dépassé : droit « %s » non notifié.'):format(label), 'Système')
                                pcall(PV.notifyOrg, row.org, def.manageGrade or 1, { cat = 'gav', kind = 'danger', title = 'Cellule : droit en retard', text = ('%s — %s'):format(row.title, label), at = t })
                            end
                        end
                        if alert then
                            MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ?, `due_at` = ? WHERE `id` = ?', { json.encode(data), nextDue(def, data, row), row.id })
                        else
                            MySQL.update.await('UPDATE `shado_pv_reg` SET `due_at` = ? WHERE `id` = ?', { nextDue(def, data, row), row.id })
                        end
                    elseif def.recurring then
                        local period = (tonumber(data[def.pointage]) or 7) * 86400
                        local nd = row.due_at
                        while nd < t do nd = nd + period end
                        data._missed = (tonumber(data._missed) or 0) + 1
                        data._lastPoint = (data._lastPoint or row.created_at)
                        addEvent(row.id, 'alert', def.dueText, 'Système')
                        MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ?, `due_at` = ? WHERE `id` = ?', { json.encode(data), nd, row.id })
                        local n = { cat = 'mandat', kind = 'danger', title = 'Pointage manqué', text = row.title, at = t }
                        notifyAuthor(row, def, n)
                        pcall(PV.notifyOrg, row.org, def.manageGrade or 2, n, row.author_id)
                    elseif not data._sent then
                        data._sent = true
                        addEvent(row.id, 'alert', def.dueText or 'Échéance dépassée.', 'Système')
                        MySQL.update.await('UPDATE `shado_pv_reg` SET `data` = ? WHERE `id` = ?', { json.encode(data), row.id })
                        local n = { cat = 'systeme', kind = 'warn', title = def.label .. ' : échéance dépassée', text = ('%s — %s'):format(row.number, row.title), at = t }
                        notifyAuthor(row, def, n)
                        if def.alertDest and data._dest and data._dest ~= '' then pcall(PV.notifyOrg, data._dest, 0, n) end
                    end
                end
            end
            local keep = (RG.keepDays or 730) * 86400
            MySQL.update.await('DELETE FROM `shado_pv_reg` WHERE `closed_at` IS NOT NULL AND `closed_at` < ? AND `type` NOT IN (?, ?)', { t - keep, 'arme', 'cj' })
        end)
        if not ok then print(('^1[shado_pv] registre (boucle) : %s^7'):format(tostring(err))) end
        Wait(120000)
    end
end)
