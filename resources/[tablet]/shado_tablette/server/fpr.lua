local T = Config.Tablette or {}
local FP = T.fpr or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local CC = Config.Casier or {}
local U = CC.users or { table = 'users', identifier = 'identifier', first = 'firstname', last = 'lastname', birth = 'dateofbirth' }

MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_fpr` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `nom` VARCHAR(80) NOT NULL, `prenom` VARCHAR(80) NOT NULL,
            `nom_k` VARCHAR(80) NOT NULL, `prenom_k` VARCHAR(80) NOT NULL,
            `naissance` VARCHAR(20) NOT NULL DEFAULT '',
            `identifier` VARCHAR(100) NULL,
            `kind` VARCHAR(24) NOT NULL,
            `motif` VARCHAR(300) NOT NULL,
            `danger` TINYINT NOT NULL DEFAULT 0,
            `instructions` VARCHAR(400) NOT NULL DEFAULT '',
            `dossier_no` VARCHAR(40) NOT NULL DEFAULT '',
            `org` VARCHAR(40) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL, `by_id` VARCHAR(100) NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            `expires_at` INT UNSIGNED NULL,
            `status` VARCHAR(8) NOT NULL DEFAULT 'actif',
            `lifted_by` VARCHAR(100) NULL, `lifted_at` INT UNSIGNED NULL, `lift_reason` VARCHAR(200) NULL,
            `consults` INT UNSIGNED NOT NULL DEFAULT 0, `last_alert` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`), KEY `idx_status` (`status`), KEY `idx_name` (`nom_k`, `prenom_k`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
    if not ok then print(('^1[shado_pv] table shado_pv_fpr : %s^7'):format(tostring(err))) end
end)

local function norm(s) return PV.norm(s) end

local kindMap = {}
for _, k in ipairs(FP.kinds or {}) do kindMap[k.key] = k end
local DL = FP.dangerLabels or {}

local function view(r)
    local k = kindMap[r.kind]
    return {
        id = r.id, nom = r.nom, prenom = r.prenom, naissance = r.naissance, kind = r.kind, kindLabel = k and k.label or r.kind,
        motif = r.motif, danger = r.danger, dangerLabel = DL[r.danger] or '', instructions = r.instructions, dossier = r.dossier_no,
        org = r.org, orgLabel = (Config.Orgs[r.org] or {}).short or (Config.Orgs[r.org] or {}).label or r.org, by = r.by_name,
        at = r.created_at, expires = r.expires_at, status = r.status, liftedBy = r.lifted_by, liftedAt = r.lifted_at, liftReason = r.lift_reason,
    }
end

local function isMag(ctx) return JX.isMagistrat and JX.isMagistrat(ctx) or false end
local function member(ctx) return ctx.org ~= nil and not ctx.readOnly end
local function canRead(ctx) return FP.enabled ~= false and (member(ctx) or JX.isJustice(ctx)) end
local function canWrite(ctx)
    if FP.enabled == false then return false end
    if isMag(ctx) then return true end
    if not member(ctx) then return false end
    if ctx.boss or (ctx.grants and ctx.grants.fpr_write) then return true end
    local min = PV.access and PV.access.threshold and PV.access.threshold(ctx.scope or ctx.org, ctx.identifier, 'fpr.write', FP.writeGrade or 2) or (FP.writeGrade or 2)
    return (ctx.grade or 0) >= (tonumber(min) or 2)
end
PV.fprCanRead, PV.fprCanWrite = canRead, canWrite

function PV.fprMatch(nom, prenom, identifier)
    if FP.enabled == false then return {} end
    local nk, pk = norm(nom), norm(prenom)
    local rows = {}
    if identifier and identifier ~= '' then
        rows = MySQL.query.await("SELECT * FROM `shado_pv_fpr` WHERE `status` = 'actif' AND (`identifier` = ? OR (`nom_k` = ? AND `prenom_k` = ?)) ORDER BY `danger` DESC, `id` DESC LIMIT 10", { identifier, nk, pk }) or {}
    elseif nk ~= '' and pk ~= '' then
        rows = MySQL.query.await("SELECT * FROM `shado_pv_fpr` WHERE `status` = 'actif' AND `nom_k` = ? AND `prenom_k` = ? ORDER BY `danger` DESC, `id` DESC LIMIT 10", { nk, pk }) or {}
    end
    local out = {}
    for _, r in ipairs(rows) do
        if not r.expires_at or r.expires_at > now() then out[#out + 1] = view(r) end
    end
    return out
end

function PV.fprConsulted(ctx, list, where)
    if FP.enabled == false or FP.notifyOnConsult == false then return end
    local t = now()
    for _, e in ipairs(list or {}) do
        local row = MySQL.single.await('SELECT `by_id`, `last_alert` FROM `shado_pv_fpr` WHERE `id` = ?', { e.id })
        MySQL.update('UPDATE `shado_pv_fpr` SET `consults` = `consults` + 1 WHERE `id` = ?', { e.id })
        if row and row.by_id ~= ctx.identifier and t - (row.last_alert or 0) >= (tonumber(FP.consultCooldown) or 900) then
            MySQL.update('UPDATE `shado_pv_fpr` SET `last_alert` = ? WHERE `id` = ?', { t, e.id })
            PV.pushNotify(row.by_id, { cat = 'systeme', kind = 'warn', title = 'Personne recherchée consultée',
                text = ('%s %s (FPR) a été consulté(e) par %s (%s) — %s.'):format(e.prenom, (e.nom or ''):upper(), ctx.name, ctx.jobLabel or ctx.job or '', where or 'fiche') })
        end
    end
end

local function findIdentifier(nk, pk, naissance)
    local ok, rows = pcall(MySQL.query.await, ('SELECT `%s` AS id, `%s` AS first, `%s` AS last FROM `%s` WHERE LOWER(`%s`) LIKE ? AND LOWER(`%s`) LIKE ? LIMIT 5')
        :format(U.identifier, U.first, U.last, U.table, U.last, U.first), { nk .. '%', pk .. '%' })
    local found
    for _, u in ipairs(ok and rows or {}) do
        if norm(u.last) == nk and norm(u.first) == pk then
            if found then return nil end
            found = u.id
        end
    end
    return found
end

register('t_fprList', function(ctx, p)
    if not canRead(ctx) then return fail('Accès refusé.') end
    if not PV.rate('fpr:' .. ctx.identifier, FP.rateMax or 30, 60) then return fail('Trop de recherches : patientez une minute.') end
    local status = p.status == 'leve' and 'leve' or 'actif'
    local q = norm(p.q)
    local t = now()
    local rows
    if status == 'actif' then
        rows = MySQL.query.await("SELECT * FROM `shado_pv_fpr` WHERE `status` = 'actif' AND (`expires_at` IS NULL OR `expires_at` > ?) ORDER BY `danger` DESC, `id` DESC LIMIT 200", { t }) or {}
    else
        rows = MySQL.query.await("SELECT * FROM `shado_pv_fpr` WHERE `status` <> 'actif' OR `expires_at` <= ? ORDER BY COALESCE(`lifted_at`, `expires_at`) DESC LIMIT 200", { t }) or {}
    end
    local list = {}
    for _, r in ipairs(rows) do
        if q == '' or (r.nom_k .. r.prenom_k):find(q, 1, true) or (r.prenom_k .. r.nom_k):find(q, 1, true) then
            local v = view(r)
            if status == 'leve' and v.status == 'actif' then v.status = 'expire' end
            v.canLift = status == 'actif' and canRead(ctx) and (r.by_id == ctx.identifier or ctx.boss or isMag(ctx)
                or (r.org == ctx.org and (ctx.grade or 0) >= (FP.liftGrade or 2)) or (ctx.grants and ctx.grants.fpr_write and r.org == ctx.org)) or false
            list[#list + 1] = v
        end
    end
    if q ~= '' then PV.logConsult(ctx, 'fpr', oneLine(p.q, 60)) end
    local kinds = {}
    for _, k in ipairs(FP.kinds or {}) do kinds[#kinds + 1] = { key = k.key, label = k.label, danger = k.danger or 0 } end
    local dl = {}
    for i = 0, 2 do dl[#dl + 1] = DL[i] or '' end
    return { list = list, canWrite = canWrite(ctx), kinds = kinds, dangerLabels = dl, defaultDays = FP.defaultDays or 30, maxDays = FP.maxDays or 0 }
end)

register('t_fprAdd', function(ctx, p)
    if not canWrite(ctx) then return fail("Vous n'êtes pas habilité(e) à inscrire au FPR.") end
    if not PV.rate('fpradd:' .. ctx.identifier, 10, 60) then return fail('Trop d\'inscriptions : patientez une minute.') end
    local nom, prenom = oneLine(p.nom, 60), oneLine(p.prenom, 60)
    local nk, pk = norm(nom), norm(prenom)
    if #nk < 2 or #pk < 2 then return fail('Nom et prénom obligatoires.') end
    local k = kindMap[tostring(p.kind or '')]
    if not k then return fail("Choisissez le motif d'inscription.") end
    local motif = oneLine(p.motif, 300)
    if #motif < 5 then return fail('Précisez le motif (5 caractères minimum).') end
    local danger = math.max(0, math.min(2, math.floor(tonumber(p.danger) or k.danger or 0)))
    local days = math.floor(tonumber(p.days) or FP.defaultDays or 30)
    local maxd = tonumber(FP.maxDays) or 0
    if days < 0 then days = 0 end
    if maxd > 0 and (days == 0 or days > maxd) then days = maxd end
    local t = now()
    if MySQL.scalar.await("SELECT 1 FROM `shado_pv_fpr` WHERE `status` = 'actif' AND `nom_k` = ? AND `prenom_k` = ? AND `kind` = ? AND (`expires_at` IS NULL OR `expires_at` > ?) LIMIT 1", { nk, pk, k.key, t }) then
        return fail('Cette personne est déjà inscrite pour ce motif.')
    end
    local ident = findIdentifier(nk, pk)
    local id = MySQL.insert.await('INSERT INTO `shado_pv_fpr` (`nom`, `prenom`, `nom_k`, `prenom_k`, `naissance`, `identifier`, `kind`, `motif`, `danger`, `instructions`, `dossier_no`, `org`, `by_name`, `by_id`, `created_at`, `expires_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { nom:upper(), prenom, nk, pk, oneLine(p.naissance, 20), ident, k.key, motif, danger, oneLine(p.instructions, 400), oneLine(p.dossier, 40), ctx.org or ctx.job or '', ctx.name, ctx.identifier, t, days > 0 and (t + days * 86400) or nil })
    local label = ('%s %s'):format(prenom, nom:upper())
    if FP.alertAll ~= false and danger >= (tonumber(FP.alertMinDanger) or 1) then
        local n = { cat = 'systeme', kind = danger >= 2 and 'danger' or 'warn', title = 'FPR — personne recherchée',
            text = ('%s : %s%s.'):format(label, k.label, danger > 0 and (' — ' .. (DL[danger] or '')) or '') }
        for orgKey in pairs(Config.Orgs) do PV.notifyOrg(orgKey, 0, n, ctx.identifier) end
    end
    pcall(function()
        PV.discord('fpr', 'FPR — nouvelle inscription', ('**%s** — %s'):format(label, k.label),
            { { 'Motif', motif, false }, { 'Danger', DL[danger] or tostring(danger) }, { 'Service', ctx.jobLabel or ctx.job }, { 'Par', ctx.name }, { 'Durée', days > 0 and (days .. ' j') or 'illimitée' } }, 'add:' .. id)
    end)
    return { ok = true, id = id }
end)

register('t_fprLift', function(ctx, p)
    if not canRead(ctx) then return fail('Accès refusé.') end
    local r = MySQL.single.await('SELECT * FROM `shado_pv_fpr` WHERE `id` = ?', { tonumber(p.id) })
    if not r or r.status ~= 'actif' then return fail('Inscription introuvable ou déjà levée.') end
    local ok = r.by_id == ctx.identifier or ctx.boss or isMag(ctx)
        or (r.org == ctx.org and ((ctx.grade or 0) >= (FP.liftGrade or 2) or (ctx.grants and ctx.grants.fpr_write)))
    if not ok then return fail('Vous ne pouvez pas lever cette inscription.') end
    local reason = oneLine(p.reason, 200)
    if #reason < 3 then return fail('Indiquez la raison de la levée.') end
    MySQL.update.await("UPDATE `shado_pv_fpr` SET `status` = 'leve', `lifted_by` = ?, `lifted_at` = ?, `lift_reason` = ? WHERE `id` = ?", { ctx.name, now(), reason, r.id })
    if r.by_id ~= ctx.identifier then
        PV.pushNotify(r.by_id, { cat = 'systeme', kind = 'info', title = 'FPR : inscription levée', text = ('%s %s : levée par %s (%s).'):format(r.prenom, r.nom, ctx.name, reason) })
    end
    pcall(function() PV.discord('fpr', 'FPR — inscription levée', ('**%s %s**'):format(r.prenom, r.nom), { { 'Raison', reason, false }, { 'Par', ctx.name } }, 'lift:' .. r.id) end)
    return { ok = true }
end)

CreateThread(function()
    Wait(50000)
    while true do
        local t = now()
        for _, r in ipairs(MySQL.query.await("SELECT `id`, `by_id`, `prenom`, `nom` FROM `shado_pv_fpr` WHERE `status` = 'actif' AND `expires_at` IS NOT NULL AND `expires_at` <= ? LIMIT 100", { t }) or {}) do
            MySQL.update.await("UPDATE `shado_pv_fpr` SET `status` = 'expire', `lifted_at` = ?, `lift_reason` = 'Durée écoulée' WHERE `id` = ?", { t, r.id })
            PV.pushNotify(r.by_id, { cat = 'systeme', kind = 'info', title = 'FPR : inscription expirée', text = ('%s %s : la durée d\'inscription est écoulée.'):format(r.prenom, r.nom) })
        end
        local keep = tonumber(FP.keepDays) or 365
        if keep > 0 then pcall(MySQL.update.await, "DELETE FROM `shado_pv_fpr` WHERE `status` <> 'actif' AND COALESCE(`lifted_at`, `created_at`) < ?", { t - keep * 86400 }) end
        Wait(300000)
    end
end)
