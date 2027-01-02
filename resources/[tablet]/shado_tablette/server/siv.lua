local T = Config.Tablette
if not T or not T.siv or T.siv.enabled == false then return end

PV = PV or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local S = T.siv
local V = S.vehicles or {}
local CC = Config.Casier or {}

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local ok, err = pcall(function()
        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_siv_flags` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `plate_k` VARCHAR(12) NOT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `kind` VARCHAR(20) NOT NULL,
            `motif` VARCHAR(300) NOT NULL,
            `pv_number` VARCHAR(40) NOT NULL DEFAULT '',
            `status` VARCHAR(8) NOT NULL DEFAULT 'active',
            `by_name` VARCHAR(100) NOT NULL,
            `by_org` VARCHAR(40) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            `lifted_by` VARCHAR(100) NOT NULL DEFAULT '',
            `lifted_at` INT UNSIGNED NULL,
            `lift_motif` VARCHAR(300) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `idx_plate` (`plate_k`, `status`),
            KEY `idx_status` (`status`, `id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_siv_pound` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `plate_k` VARCHAR(12) NOT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `motif` VARCHAR(300) NOT NULL,
            `lieu` VARCHAR(120) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL,
            `by_org` VARCHAR(40) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            `released_at` INT UNSIGNED NULL,
            `released_by` VARCHAR(100) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `idx_plate` (`plate_k`, `released_at`),
            KEY `idx_open` (`released_at`, `id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_siv_insur` (
            `plate_k` VARCHAR(12) NOT NULL,
            `insurer` VARCHAR(60) NOT NULL DEFAULT '',
            `policy` VARCHAR(40) NOT NULL DEFAULT '',
            `valid_until` INT UNSIGNED NULL,
            `status` VARCHAR(10) NOT NULL DEFAULT 'valide',
            `set_by` VARCHAR(100) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`plate_k`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_siv_fines` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `plate_k` VARCHAR(12) NOT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `amount` INT UNSIGNED NOT NULL,
            `motif` VARCHAR(300) NOT NULL,
            `pv_number` VARCHAR(40) NOT NULL DEFAULT '',
            `paid` TINYINT(1) NOT NULL DEFAULT 0,
            `by_name` VARCHAR(100) NOT NULL,
            `by_org` VARCHAR(40) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_plate` (`plate_k`, `id`)) %s]]):format(opts))
        if not MySQL.scalar.await("SELECT 1 FROM information_schema.COLUMNS WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'shado_pv_siv_fines' AND `COLUMN_NAME` = 'bill_id'") then
            MySQL.query.await('ALTER TABLE `shado_pv_siv_fines` ADD COLUMN `bill_id` INT UNSIGNED NULL')
        end

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_siv_log` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(100) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `plate_k` VARCHAR(12) NOT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_ident` (`identifier`, `id`)) %s]]):format(opts))
    end)
    if not ok then print(('^1[shado_pv] SIV : tables impossibles à créer (%s)^7'):format(tostring(err))) end
end)

local function norm(plate) return (tostring(plate or ''):upper():gsub('[^%w]', '')) end

local function pretty(raw)
    local k = norm(raw)
    local a, b, c = k:match('^(%a%a)(%d%d%d)(%a%a)$')
    if a then return ('%s-%s-%s'):format(a, b, c) end
    return oneLine(tostring(raw or ''):upper(), 16)
end

local function validPlate(raw)
    local k = norm(raw)
    if #k < 2 or #k > 8 then return nil end
    return k
end

local KIND_LABEL = {}
for _, k in ipairs(S.flagKinds or {}) do KIND_LABEL[k.key] = k.label end

local function oneOf(list, value, default)
    for _, x in ipairs(list or {}) do
        local k = type(x) == 'table' and x.key or x
        if k == value then return k end
    end
    return default
end

local function toTs(v)
    v = tonumber(v)
    return v and math.floor(v) or nil
end

local function rights(ctx) return PV.tabletteRights(ctx) end

local function needSiv(ctx)
    local r = rights(ctx)
    if not r.siv then return nil, fail('Accès refusé.') end
    return r
end

local function findVehicle(k)
    if not V.table or not V.plate then return nil end
    local sel = ('`%s` AS plate, `%s` AS owner, %s AS props'):format(V.plate, V.owner or V.plate, V.props and ('`' .. V.props .. '`') or "''")
    local ok, row = pcall(function()
        return MySQL.single.await(('SELECT %s FROM `%s` WHERE REPLACE(REPLACE(UPPER(`%s`), \' \', \'\'), \'-\', \'\') = ? LIMIT 1')
            :format(sel, V.table, V.plate), { k })
    end)
    if not ok then
        print('^3[shado_pv] SIV : lecture de la table des véhicules impossible, vérifiez Config.Tablette.siv.vehicles.^7')
        return nil
    end
    return row
end

local INS = S.insuranceScript or {}
local function insuranceScript(plateRaw)
    if INS.enabled == false or not INS.resource or INS.resource == '' then return nil end
    if GetResourceState(INS.resource) ~= 'started' then return nil end
    local ok, res = pcall(function() return exports[INS.resource]:GetVehicleInsurance(plateRaw) end)
    if not ok then return nil end
    if not res then return { insured = false } end
    local days = tonumber(res.daysRemaining)
    return { insured = res.insured ~= false and (days == nil or days > 0), days = days, validUntil = days and (now() + math.floor(days * 86400)) or nil, ownerName = res.ownerName, since = res.insuredDate }
end
function PV.insuranceOf(plateRaw) return insuranceScript(plateRaw) end
function PV.uninsuredPlates(identifier)
    if INS.enabled == false or not INS.resource or GetResourceState(INS.resource) ~= 'started' then return nil end
    local ok, res = pcall(function() return exports[INS.resource]:GetPlayerUninsuredPlates(identifier) end)
    return ok and type(res) == 'table' and res or nil
end

local function ownerOf(identifier)
    local u = CC.users
    if not u or not identifier or identifier == '' then return nil end
    local ok, row = pcall(function()
        return MySQL.single.await(('SELECT `%s` AS first, `%s` AS last, `%s` AS birth FROM `%s` WHERE `%s` = ?')
            :format(u.first, u.last, u.birth, u.table, u.identifier), { identifier })
    end)
    if not ok or not row then return nil end
    return { ref = identifier, nom = row.last or '', prenom = row.first or '', naissance = row.birth or '' }
end

local function flagView(f)
    return {
        id = f.id, plate = f.plate, kind = f.kind, kindLabel = KIND_LABEL[f.kind] or f.kind, motif = f.motif, pvNumber = f.pv_number,
        status = f.status, by = f.by_name, org = f.by_org, at = f.at, liftedBy = f.lifted_by, liftedAt = f.lifted_at, liftMotif = f.lift_motif,
    }
end

local function poundView(p)
    return { id = p.id, plate = p.plate, motif = p.motif, lieu = p.lieu, by = p.by_name, org = p.by_org, at = p.at, releasedAt = p.released_at, releasedBy = p.released_by }
end

local function buildView(k, shown)
    local veh = findVehicle(k)
    local props = veh and PV.decode(veh.props, {}) or {}
    local view = {
        plate = veh and pretty(veh.plate) or shown or pretty(k),
        plateK = k,
        registered = veh ~= nil,
        vehicle = veh and { model = props.model, modelName = props.modelName or '' } or nil,
        owner = veh and ownerOf(veh.owner) or nil,
        flags = {}, flagHistory = {}, pound = nil, poundHistory = {}, fines = {}, finesDue = 0,
    }
    view.fpr = {}
    if view.owner and PV.fprMatch then
        local ok, res = pcall(PV.fprMatch, view.owner.nom, view.owner.prenom, veh and veh.owner or nil)
        if ok then view.fpr = res end
    end
    for _, f in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_siv_flags` WHERE `plate_k` = ? ORDER BY `id` DESC LIMIT 30', { k }) or {}) do
        if f.status == 'active' then view.flags[#view.flags + 1] = flagView(f) else view.flagHistory[#view.flagHistory + 1] = flagView(f) end
    end
    for _, p in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_siv_pound` WHERE `plate_k` = ? ORDER BY `id` DESC LIMIT 15', { k }) or {}) do
        if p.released_at == nil then view.pound = view.pound or poundView(p) else view.poundHistory[#view.poundHistory + 1] = poundView(p) end
    end
    local ins = MySQL.single.await('SELECT * FROM `shado_pv_siv_insur` WHERE `plate_k` = ?', { k })
    local ext = veh and insuranceScript(veh.plate) or nil
    if ext then
        view.insurance = { known = true, insurer = 'Assurance serveur', policy = '', validUntil = ext.validUntil, status = ext.insured and 'valide' or 'expiree', setBy = 'Registre des assurances', at = now(), daysRemaining = ext.days, auto = true }
    elseif ins then
        local st = ins.status
        if st == 'valide' and ins.valid_until and ins.valid_until < now() then st = 'expiree' end
        view.insurance = { known = true, insurer = ins.insurer, policy = ins.policy, validUntil = ins.valid_until, status = st, setBy = ins.set_by, at = ins.at }
    else
        view.insurance = { known = false }
    end
    for _, f in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_siv_fines` WHERE `plate_k` = ? ORDER BY `id` DESC LIMIT 25', { k }) or {}) do
        -- Facture réglée depuis esx_billing : l'amende passe en « réglée ».
        if f.paid ~= 1 and f.bill_id and not MySQL.scalar.await('SELECT 1 FROM `billing` WHERE `id` = ?', { f.bill_id }) then
            MySQL.update.await('UPDATE `shado_pv_siv_fines` SET `paid` = 1 WHERE `id` = ?', { f.id })
            f.paid = 1
        end
        view.fines[#view.fines + 1] = { id = f.id, amount = f.amount, motif = f.motif, pvNumber = f.pv_number, paid = f.paid == 1, by = f.by_name, org = f.by_org, at = f.at }
        if f.paid ~= 1 then view.finesDue = view.finesDue + f.amount end
    end
    return view
end

local function counts()
    return {
        fvv = tonumber(MySQL.scalar.await("SELECT COUNT(*) FROM `shado_pv_siv_flags` WHERE `status` = 'active'")) or 0,
        pound = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_siv_pound` WHERE `released_at` IS NULL')) or 0,
    }
end

local function recent(identifier)
    local list = {}
    for _, r in ipairs(MySQL.query.await('SELECT `plate`, MAX(`at`) AS `at` FROM `shado_pv_siv_log` WHERE `identifier` = ? GROUP BY `plate_k`, `plate` ORDER BY `at` DESC LIMIT 8', { identifier }) or {}) do
        list[#list + 1] = { plate = r.plate, at = r.at }
    end
    return list
end

register('t_sivState', function(ctx)
    if not needSiv(ctx) then return fail('Accès refusé.') end
    local c = counts()
    return { recent = recent(ctx.identifier), fvv = c.fvv, pound = c.pound }
end)

register('t_sivSearch', function(ctx, p)
    if not needSiv(ctx) then return fail('Accès refusé.') end
    local k = validPlate(p.plate)
    if not k then return fail('Immatriculation invalide (2 à 8 caractères).') end
    if not PV.rate('siv:' .. ctx.identifier, (T.siv or {}).rateMax or 30, 60) then return fail('Trop de recherches : patientez une minute.') end
    if PV.logConsult then PV.logConsult(ctx, 'plaque', pretty(p.plate)) end
    local view = buildView(k, pretty(p.plate))
    if view.fpr and #view.fpr > 0 and PV.fprConsulted then pcall(PV.fprConsulted, ctx, view.fpr, ('plaque %s'):format(view.plate)) end
    MySQL.insert.await('INSERT INTO `shado_pv_siv_log` (`identifier`, `name`, `plate_k`, `plate`, `at`) VALUES (?, ?, ?, ?, ?)', { ctx.identifier, ctx.name, k, view.plate, now() })
    MySQL.update.await([[DELETE FROM `shado_pv_siv_log` WHERE `identifier` = ? AND `id` NOT IN
        (SELECT `id` FROM (SELECT `id` FROM `shado_pv_siv_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 60) AS keep)]], { ctx.identifier, ctx.identifier })
    local c = counts()
    return { view = view, recent = recent(ctx.identifier), fvv = c.fvv, pound = c.pound }
end)

register('t_sivFvv', function(ctx)
    if not needSiv(ctx) then return fail('Accès refusé.') end
    local list = {}
    for _, f in ipairs(MySQL.query.await("SELECT * FROM `shado_pv_siv_flags` WHERE `status` = 'active' ORDER BY `id` DESC LIMIT 100") or {}) do list[#list + 1] = flagView(f) end
    return { list = list }
end)

register('t_sivPound', function(ctx)
    if not needSiv(ctx) then return fail('Accès refusé.') end
    local list = {}
    for _, f in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_siv_pound` WHERE `released_at` IS NULL ORDER BY `id` DESC LIMIT 100') or {}) do list[#list + 1] = poundView(f) end
    return { list = list }
end)

local function afterWrite(k, shown)
    local c = counts()
    return { view = buildView(k, shown), fvv = c.fvv, pound = c.pound }
end

local function needMotif(p, field)
    local m = oneLine(p[field or 'motif'], 300)
    if #m < 3 then return nil, 'Indiquez le motif.' end
    return m
end

register('t_sivFlag', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivFlag then return fail('Accès refusé.') end
    local k = validPlate(p.plate)
    if not k then return fail('Immatriculation invalide.') end
    local kind = oneOf(S.flagKinds, p.kind, nil)
    if not kind then return fail("Choisissez le motif d'inscription.") end
    local motif, err = needMotif(p)
    if not motif then return fail(err) end
    if MySQL.scalar.await("SELECT `id` FROM `shado_pv_siv_flags` WHERE `plate_k` = ? AND `kind` = ? AND `status` = 'active' LIMIT 1", { k, kind }) then
        return fail('Ce véhicule est déjà inscrit pour ce motif.')
    end
    local shown = pretty(p.plate)
    MySQL.insert.await('INSERT INTO `shado_pv_siv_flags` (`plate_k`, `plate`, `kind`, `motif`, `pv_number`, `by_name`, `by_org`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { k, shown, kind, motif, oneLine(p.pvNumber, 40), ctx.name, ctx.org or ctx.job or '', now() })
    TriggerEvent('shado_tablette:vehicleFlagged', shown, kind, motif)
    return afterWrite(k, shown)
end)

register('t_sivLift', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivLift then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_siv_flags` WHERE `id` = ?', { tonumber(p.id) })
    if not row or row.status ~= 'active' then return fail('Inscription introuvable ou déjà radiée.') end
    local motif, err = needMotif(p)
    if not motif then return fail(err) end
    MySQL.update.await("UPDATE `shado_pv_siv_flags` SET `status` = 'lifted', `lifted_by` = ?, `lifted_at` = ?, `lift_motif` = ? WHERE `id` = ?", { ctx.name, now(), motif, row.id })
    return afterWrite(row.plate_k, row.plate)
end)

register('t_sivImpound', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivImpound then return fail('Accès refusé.') end
    local k = validPlate(p.plate)
    if not k then return fail('Immatriculation invalide.') end
    local motif, err = needMotif(p)
    if not motif then return fail(err) end
    if MySQL.scalar.await('SELECT `id` FROM `shado_pv_siv_pound` WHERE `plate_k` = ? AND `released_at` IS NULL LIMIT 1', { k }) then
        return fail('Ce véhicule est déjà en fourrière.')
    end
    local shown, lieu = pretty(p.plate), oneLine(p.lieu, 120)
    MySQL.insert.await('INSERT INTO `shado_pv_siv_pound` (`plate_k`, `plate`, `motif`, `lieu`, `by_name`, `by_org`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { k, shown, motif, lieu, ctx.name, ctx.org or ctx.job or '', now() })
    TriggerEvent('shado_tablette:vehicleImpounded', shown, motif, lieu, ctx.src)
    return afterWrite(k, shown)
end)

register('t_sivRelease', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivRelease then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_siv_pound` WHERE `id` = ?', { tonumber(p.id) })
    if not row or row.released_at ~= nil then return fail('Mise en fourrière introuvable ou déjà levée.') end
    MySQL.update.await('UPDATE `shado_pv_siv_pound` SET `released_at` = ?, `released_by` = ? WHERE `id` = ?', { now(), ctx.name, row.id })
    TriggerEvent('shado_tablette:vehicleReleased', row.plate)
    return afterWrite(row.plate_k, row.plate)
end)

register('t_sivInsurance', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivInsurance then return fail('Accès refusé.') end
    local k = validPlate(p.plate)
    if not k then return fail('Immatriculation invalide.') end
    local insurer = oneLine(p.insurer, 60)
    if insurer == '' then return fail("Indiquez l'assureur.") end
    local status = oneOf({ 'valide', 'expiree', 'resiliee' }, p.status, 'valide')
    local untilAt = toTs(p.validUntil)
    if status == 'valide' and untilAt and untilAt < now() then return fail('La date de validité est déjà dépassée.') end
    MySQL.query.await([[INSERT INTO `shado_pv_siv_insur` (`plate_k`, `insurer`, `policy`, `valid_until`, `status`, `set_by`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `insurer` = VALUES(`insurer`), `policy` = VALUES(`policy`), `valid_until` = VALUES(`valid_until`), `status` = VALUES(`status`), `set_by` = VALUES(`set_by`), `at` = VALUES(`at`)]],
        { k, insurer, oneLine(p.policy, 40), untilAt, status, ctx.name, now() })
    return afterWrite(k, pretty(p.plate))
end)

register('t_sivFine', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivFine then return fail('Accès refusé.') end
    local k = validPlate(p.plate)
    if not k then return fail('Immatriculation invalide.') end
    local amount = math.floor(tonumber(p.amount) or 0)
    local max = S.maxFine or 2000
    if amount < 1 or amount > max then return fail(('Montant de 1 à %d €.'):format(max)) end
    local motif, err = needMotif(p)
    if not motif then return fail(err) end
    local shown = pretty(p.plate)
    local fineId = MySQL.insert.await('INSERT INTO `shado_pv_siv_fines` (`plate_k`, `plate`, `amount`, `motif`, `pv_number`, `by_name`, `by_org`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { k, shown, amount, motif, oneLine(p.pvNumber, 40), ctx.name, ctx.org or ctx.job or '', now() })
    local veh = findVehicle(k)
    local owner = veh and ownerOf(veh.owner)
    local billId, why = PV.billing.send(owner and owner.ref, ctx, ('Amende %s : %s'):format(shown, motif), amount)
    if billId then
        MySQL.update.await('UPDATE `shado_pv_siv_fines` SET `bill_id` = ? WHERE `id` = ?', { billId, fineId })
        PV.billing.report(ctx, 'Facture envoyée au propriétaire du véhicule.', true)
    else
        PV.billing.report(ctx, 'Amende enregistrée sans facture : ' .. why .. '.')
    end
    return afterWrite(k, shown)
end)

register('t_sivFinePay', function(ctx, p)
    local r = needSiv(ctx)
    if not r or not r.sivFine then return fail('Accès refusé.') end
    local row = MySQL.single.await('SELECT * FROM `shado_pv_siv_fines` WHERE `id` = ?', { tonumber(p.id) })
    if not row or row.paid == 1 then return fail('Amende introuvable ou déjà réglée.') end
    MySQL.update.await('UPDATE `shado_pv_siv_fines` SET `paid` = 1 WHERE `id` = ?', { row.id })
    -- Réglée sur place : on retire la facture pour ne pas faire payer deux fois.
    if row.bill_id then MySQL.update.await('DELETE FROM `billing` WHERE `id` = ?', { row.bill_id }) end
    return afterWrite(row.plate_k, row.plate)
end)
