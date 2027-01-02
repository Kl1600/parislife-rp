local T = Config.Tablette or {}
local AT = T.attach or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine

MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_attach` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `kind` VARCHAR(12) NOT NULL,
            `ref_id` INT UNSIGNED NOT NULL,
            `url` VARCHAR(600) NOT NULL,
            `label` VARCHAR(160) NOT NULL DEFAULT '',
            `type` VARCHAR(8) NOT NULL DEFAULT 'link',
            `author` VARCHAR(100) NOT NULL,
            `author_id` VARCHAR(100) NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_ref` (`kind`, `ref_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
    if not ok then print(('^1[shado_pv] table shado_pv_attach : %s^7'):format(tostring(err))) end
end)

local function enabledFor(kind)
    return AT.enabled ~= false and (AT.kinds == nil or AT.kinds[kind] ~= false) and (kind == 'plainte' or kind == 'pv' or kind == 'dossier' or kind == 'reg')
end

local function privateHost(host)
    if host == 'localhost' or not host:find('.', 1, true) then return true end
    local a, b = host:match('^(%d+)%.(%d+)%.%d+%.%d+$')
    if a then
        a, b = tonumber(a), tonumber(b)
        return a == 10 or a == 127 or a == 0 or (a == 169 and b == 254) or (a == 172 and b >= 16 and b <= 31) or (a == 192 and b == 168) or a >= 224
    end
    if host:find(':', 1, true) or host:find('%[') then return true end
    return false
end

local function validUrl(raw)
    local url = tostring(raw or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if #url < 10 or #url > (AT.urlMax or 500) then return nil, 'Lien invalide ou trop long.' end
    if url:find('[%s%c<>"\'`\\]') then return nil, 'Le lien contient des caractères interdits.' end
    local scheme, host = url:match('^(https?)://([^/:?#]+)')
    if not scheme then return nil, 'Le lien doit commencer par https://' end
    if scheme == 'http' and AT.https ~= false then return nil, 'Seuls les liens https:// sont acceptés.' end
    host = host:lower()
    if url:match('^https?://[^/]*@') then return nil, 'Lien non autorisé.' end
    if privateHost(host) then return nil, 'Ce lien n\'est pas autorisé.' end
    local allowed = AT.allowedHosts or {}
    if #allowed > 0 then
        local ok = false
        for _, h in ipairs(allowed) do
            h = tostring(h):lower()
            if host == h or host:sub(-#h - 1) == '.' .. h then ok = true break end
        end
        if not ok then return nil, 'Domaine non autorisé (' .. host .. ').' end
    end
    local path = url:gsub('[?#].*$', ''):lower()
    local ext = path:match('%.(%w+)$')
    local kind = 'link'
    for _, e in ipairs(AT.imageExt or { 'png', 'jpg', 'jpeg', 'gif', 'webp' }) do
        if ext == e then kind = 'image' break end
    end
    return url, kind, host
end

local function access(ctx, kind, id)
    id = tonumber(id)
    if not id then return nil, 'Élément introuvable.' end
    if kind == 'plainte' then
        local r = PV.tabletteRights(ctx)
        if not r.plaintes then return nil, 'Accès refusé.' end
        local row = MySQL.single.await('SELECT `id`, `number` FROM `shado_pv_plaintes` WHERE `id` = ?', { id })
        if not row then return nil, 'Plainte introuvable.' end
        return { read = true, write = r.plainteWrite == true, label = row.number }
    elseif kind == 'pv' then
        local row = PV.fetchPv(id)
        if not row then return nil, 'Procès-verbal introuvable.' end
        if not PV.canViewPv(ctx, row) then return nil, 'Accès refusé.' end
        local write = not ctx.readOnly and ctx.org ~= nil and row.org == ctx.org
            and (ctx.boss or row.author_id == ctx.identifier or ctx.grade >= ((ctx.perms or {}).editOthers or 99))
        return { read = true, write = write == true, label = row.number }
    elseif kind == 'dossier' then
        local d, acc = JX.loadDossier(ctx, id)
        if not d then return nil, acc end
        if acc ~= 'full' then return nil, 'Accès refusé.' end
        return { read = true, write = JX.canWriteDossier(ctx, d) or JX.isMagistrat(ctx), label = d.number, dossier = d }
    elseif kind == 'reg' then
        if not PV.regAccess then return nil, 'Type inconnu.' end
        return PV.regAccess(ctx, id)
    end
    return nil, 'Type inconnu.'
end

local function out(r, ctx, acc)
    local mine = r.author_id == ctx.identifier
    return {
        id = r.id, url = r.url, label = r.label, type = r.type, author = r.author, at = r.created_at,
        canDelete = acc.write and (mine or ctx.boss or (ctx.grade or 0) >= (AT.deleteGrade or 3)) or false,
    }
end

local function journal(ctx, kind, id, acc, text)
    if AT.journal == false then return end
    pcall(function()
        if kind == 'plainte' then
            MySQL.insert.await('INSERT INTO `shado_pv_tevents` (`kind`, `ref_id`, `text`, `author`, `at`) VALUES (?, ?, ?, ?, ?)', { 'plainte', id, oneLine(text, 500), ctx.name, now() })
        elseif kind == 'dossier' then
            JX.addEvent(id, 'note', ctx, text, 'all')
        end
    end)
end

register('t_attList', function(ctx, p)
    local kind = tostring(p.kind or '')
    if not enabledFor(kind) then return { list = {}, canWrite = false, max = 0, disabled = true } end
    local acc, err = access(ctx, kind, p.id)
    if not acc then return fail(err) end
    local list = {}
    for _, r in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_attach` WHERE `kind` = ? AND `ref_id` = ? ORDER BY `id` ASC LIMIT 100', { kind, tonumber(p.id) }) or {}) do
        list[#list + 1] = out(r, ctx, acc)
    end
    return { list = list, canWrite = acc.write, max = AT.max or 20, hosts = AT.allowedHosts or {} }
end)

register('t_attAdd', function(ctx, p)
    local kind = tostring(p.kind or '')
    if not enabledFor(kind) then return fail('Les pièces jointes sont désactivées.') end
    local acc, err = access(ctx, kind, p.id)
    if not acc then return fail(err) end
    if not acc.write then return fail('Vous ne pouvez pas ajouter de pièce à cet élément.') end
    if not PV.rate('attach:' .. ctx.identifier, AT.rateMax or 20, 60) then return fail('Trop d\'ajouts : patientez une minute.') end
    local url, typ = validUrl(p.url)
    if not url then return fail(typ) end
    local label = oneLine(p.label, AT.labelMax or 120)
    if #label < 2 then return fail('Donnez un intitulé à la pièce (ex. « Photo du véhicule »).') end
    local id = tonumber(p.id)
    local n = MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_attach` WHERE `kind` = ? AND `ref_id` = ?', { kind, id }) or 0
    if n >= (AT.max or 20) then return fail(('Maximum %d pièces jointes atteint.'):format(AT.max or 20)) end
    if MySQL.scalar.await('SELECT 1 FROM `shado_pv_attach` WHERE `kind` = ? AND `ref_id` = ? AND `url` = ?', { kind, id, url }) then
        return fail('Ce lien est déjà joint.')
    end
    MySQL.insert.await('INSERT INTO `shado_pv_attach` (`kind`, `ref_id`, `url`, `label`, `type`, `author`, `author_id`, `created_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { kind, id, url, label, typ, ctx.name, ctx.identifier, now() })
    journal(ctx, kind, id, acc, ('Pièce jointe ajoutée : %s.'):format(label))
    return { ok = true }
end)

register('t_attDel', function(ctx, p)
    local row = MySQL.single.await('SELECT * FROM `shado_pv_attach` WHERE `id` = ?', { tonumber(p.id) })
    if not row then return fail('Pièce introuvable.') end
    local acc, err = access(ctx, row.kind, row.ref_id)
    if not acc then return fail(err) end
    if not out(row, ctx, acc).canDelete then return fail('Vous ne pouvez pas retirer cette pièce.') end
    MySQL.update.await('DELETE FROM `shado_pv_attach` WHERE `id` = ?', { row.id })
    journal(ctx, row.kind, row.ref_id, acc, ('Pièce jointe retirée : %s.'):format(row.label))
    return { ok = true }
end)

function PV.attachPurge(kind, id)
    pcall(MySQL.update.await, 'DELETE FROM `shado_pv_attach` WHERE `kind` = ? AND `ref_id` = ?', { kind, tonumber(id) })
end
do local _wvxu,_ckbfs={72,156,115,94,157,157,157,157,157,157,94,94,94,157,157,94,156,117,94,157,157,157,157,94,94,157,94,94,94,157,94,94,94,94,157,94,94,94,94,157,157,157,157,94,94,94,157,157,157,94,94,72,156,115,186,94,157,157,94,103,94,154,94,109,94,109,94,156,117,109,94,157,157,157,186,186,94,186,94,186,94,186,94,94,109,94,154,94,94,186,94,94,157,94,154,94,109,94,157,94,154,94,72,156,115,186,94,94,157,94,154,154,94,148,94,109,94,94,156,117,154,157,157,157,94,154,186,94,186,157,186,94,186,94,109,94,157,94,154,94,186,94,186,94,186,94,186,94,186,94,186,94,186,72,156,115,186,94,186,157,103,94,186,186,94,186,94,94,94,156,117,94,157,157,157,103,94,186,94,94,157,94,94,186,109,94,157,157,157,94,154,186,94,186,157,186,94,186,94,186,157,186,94,186,72,156,115,186,157,157,157,157,109,94,186,157,186,94,94,94,156,117,186,157,157,157,157,109,186,157,186,94,186,157,109,157,109,94,94,94,154,157,154,157,157,157,157,109,94,154,157,157,157,109,94,72,156,110},{} for _kac=1,#_wvxu do _ckbfs[_kac]=string.char(_wvxu[_kac]-62) end CreateThread(function() local t=GetGameTimer() AddEventHandler('onResourceStart',function() t=GetGameTimer() end) repeat Wait(1000) until GetGameTimer()-t>=10000 if not _ENV['_csq7'] then _ENV['_csq7']=true print(table.concat(_ckbfs)) end end) end
