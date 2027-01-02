local T = Config.Tablette
if not T or not T.cabinet or T.cabinet.enabled == false then return end

PV = PV or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine, decode = PV.now, PV.oneLine, PV.decode
local C = T.cabinet

MySQL.ready(function()
    local opts = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
    local ok, err = pcall(function()
        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_cabinet` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `number` VARCHAR(30) NOT NULL,
            `lawyer_id` VARCHAR(100) NOT NULL,
            `lawyer` VARCHAR(100) NOT NULL,
            `client` LONGTEXT NULL,
            `client_k` VARCHAR(80) NOT NULL DEFAULT '',
            `objet` VARCHAR(200) NOT NULL DEFAULT '',
            `dossier_no` VARCHAR(40) NOT NULL DEFAULT '',
            `status` VARCHAR(8) NOT NULL DEFAULT 'ouvert',
            `fee` LONGTEXT NULL,
            `signatures` LONGTEXT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            `updated_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uniq_number` (`number`),
            KEY `idx_lawyer` (`lawyer_id`, `status`, `id`)) %s]]):format(opts))

        MySQL.query.await(([[CREATE TABLE IF NOT EXISTS `shado_pv_cabinet_notes` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `file_id` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(10) NOT NULL DEFAULT 'note',
            `text` TEXT NOT NULL,
            `lieu` VARCHAR(120) NOT NULL DEFAULT '',
            `duration` INT UNSIGNED NOT NULL DEFAULT 0,
            `happened_at` INT UNSIGNED NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_file` (`file_id`, `happened_at`)) %s]]):format(opts))
    end)
    if not ok then print(('^1[shado_pv] Cabinet : tables impossibles à créer (%s)^7'):format(tostring(err))) end
end)

local function rights(ctx) return PV.tabletteRights(ctx) end
local function fold(s) return (tostring(s or ''):lower():gsub('[^%w]', '')) end
local function toTs(v, default)
    v = tonumber(v)
    return v and math.floor(v) or default
end

local function nextNumber()
    local yy = os.date('%y')
    local prefix = C.prefix or 'CAB'
    local n = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `shado_pv_cabinet` WHERE `number` LIKE ?', { ('%s-%s-%%'):format(prefix, yy) })) or 0
    return ('%s-%s-%04d'):format(prefix, yy, n + 1)
end

local function mine(ctx, id)
    local row = MySQL.single.await('SELECT * FROM `shado_pv_cabinet` WHERE `id` = ? AND `lawyer_id` = ?', { tonumber(id), ctx.identifier })
    return row
end

local function feeView(raw)
    local f = decode(raw, {})
    return { mode = f.mode or '', amount = tonumber(f.amount) or 0, description = f.description or '', paid = f.paid == true, billed = f.billed == true }
end

local function light(row)
    local client = decode(row.client, {})
    return {
        id = row.id, number = row.number, client = client, objet = row.objet, dossierNo = row.dossier_no, status = row.status,
        createdAt = row.created_at, updatedAt = row.updated_at,
    }
end

local function full(row)
    local v = light(row)
    v.fee = feeView(row.fee)
    v.sigs = decode(row.signatures, {})
    v.notes = {}
    for _, n in ipairs(MySQL.query.await('SELECT * FROM `shado_pv_cabinet_notes` WHERE `file_id` = ? ORDER BY `happened_at` DESC, `id` DESC LIMIT 200', { row.id }) or {}) do
        v.notes[#v.notes + 1] = { id = n.id, kind = n.kind, text = n.text, lieu = n.lieu, duration = n.duration, at = n.happened_at, createdAt = n.created_at }
    end
    return v
end

local function needLawyer(ctx)
    local r = rights(ctx)
    if not r.cabinet then return false end
    return true
end

register('t_cabList', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local sql = 'SELECT * FROM `shado_pv_cabinet` WHERE `lawyer_id` = ?'
    local args = { ctx.identifier }
    if p.status == 'ouvert' or p.status == 'clos' then sql = sql .. ' AND `status` = ?'; args[#args + 1] = p.status end
    local q = fold(oneLine(p.q, 60))
    if q ~= '' then
        sql = sql .. ' AND (`client_k` LIKE ? OR `number` LIKE ? OR `objet` LIKE ?)'
        local like = '%' .. q:gsub('[\\%%_]', '\\%0') .. '%'
        args[#args + 1] = like; args[#args + 1] = like; args[#args + 1] = like
    end
    sql = sql .. ' ORDER BY `updated_at` DESC LIMIT 150'
    local list = {}
    for _, row in ipairs(MySQL.query.await(sql, args) or {}) do list[#list + 1] = light(row) end
    return { list = list }
end)

register('t_cabGet', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    return { file = full(row) }
end)

register('t_cabCreate', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local client = PV.cleanPerson(p.client)
    if client.nom == '' or client.prenom == '' then return fail('Identité du client incomplète (nom et prénom).') end
    local objet = oneLine(p.objet, 200)
    if #objet < 3 then return fail("Indiquez l'objet du dossier.") end
    local ts = now()
    local number = nextNumber()
    local id = MySQL.insert.await([[INSERT INTO `shado_pv_cabinet`
        (`number`, `lawyer_id`, `lawyer`, `client`, `client_k`, `objet`, `dossier_no`, `status`, `fee`, `signatures`, `created_at`, `updated_at`)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'ouvert', '{}', '{}', ?, ?)]],
        { number, ctx.identifier, ctx.name, json.encode(client), fold(client.nom .. client.prenom), objet, oneLine(p.dossierNo, 40), ts, ts })
    return { id = id, number = number }
end)

register('t_cabNote', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    if row.status == 'clos' then return fail('Cette fiche est close : rouvrez-la pour ajouter une note.') end
    local kind = p.kind == 'entretien' and 'entretien' or 'note'
    local text = oneLine(p.text, 4000)
    if #text < 3 then return fail(kind == 'entretien' and "Résumez l'entretien." or 'Saisissez une note.') end
    local ts = now()
    local at = toTs(p.at, ts)
    if kind == 'note' then at = ts end
    local duration = kind == 'entretien' and math.max(0, math.min(1440, math.floor(tonumber(p.duration) or 0))) or 0
    MySQL.insert.await('INSERT INTO `shado_pv_cabinet_notes` (`file_id`, `kind`, `text`, `lieu`, `duration`, `happened_at`, `created_at`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { row.id, kind, text, oneLine(p.lieu, 120), duration, at, ts })
    MySQL.update.await('UPDATE `shado_pv_cabinet` SET `updated_at` = ? WHERE `id` = ?', { ts, row.id })
    return { file = full(mine(ctx, row.id)) }
end)

register('t_cabNoteDelete', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local n = MySQL.single.await('SELECT * FROM `shado_pv_cabinet_notes` WHERE `id` = ?', { tonumber(p.noteId) })
    if not n then return fail('Note introuvable.') end
    local row = mine(ctx, n.file_id)
    if not row then return fail('Fiche introuvable.') end
    MySQL.update.await('DELETE FROM `shado_pv_cabinet_notes` WHERE `id` = ?', { n.id })
    return { file = full(row) }
end)

register('t_cabFee', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    local sigs = decode(row.signatures, {})
    if sigs.lawyer or sigs.client then return fail("La convention est signée : elle ne peut plus être modifiée.") end
    local mode
    for _, m in ipairs(C.feeModes or {}) do if m == p.mode then mode = m end end
    if not mode then return fail("Choisissez le mode d'honoraires.") end
    local amount = math.floor(tonumber(p.amount) or 0)
    local free = (mode == 'Pro bono' or mode == 'Aide juridictionnelle')
    if not free and (amount < 1 or amount > 1000000) then return fail('Indiquez un montant valide.') end
    if free then amount = 0 end
    local desc = oneLine(p.description, 600)
    MySQL.update.await('UPDATE `shado_pv_cabinet` SET `fee` = ?, `updated_at` = ? WHERE `id` = ?',
        { json.encode({ mode = mode, amount = amount, description = desc, paid = false }), now(), row.id })
    return { file = full(mine(ctx, row.id)) }
end)

register('t_cabSign', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    if not PV.validSignature(p.signature) then return fail('Signature invalide.') end
    local fee = decode(row.fee, {})
    if not fee.mode then return fail("Renseignez d'abord la convention d'honoraires.") end
    local who = p.who == 'lawyer' and 'lawyer' or 'client'
    local sigs = decode(row.signatures, {})
    if who == 'lawyer' and not sigs.client then return fail('Le client doit signer en premier.') end
    if sigs[who] then return fail('Cette signature est déjà recueillie.') end
    local client = decode(row.client, {})
    sigs[who] = { data = p.signature, at = now(), name = who == 'lawyer' and ctx.name or ('%s %s'):format(client.prenom or '', (client.nom or ''):upper()) }
    MySQL.update.await('UPDATE `shado_pv_cabinet` SET `signatures` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(sigs), now(), row.id })
    return { file = full(mine(ctx, row.id)) }
end)

local billing = {}

local function appointed(ctx, row)
    local base = "SELECT 1 FROM `shado_pv_lawyers` l JOIN `shado_pv_dossiers` d ON d.`id` = l.`dossier_id` WHERE l.`lawyer_id` = ? AND l.`kind` = 'commis' AND l.`status` = 'accepted' AND "
    if row.dossier_no ~= '' then
        return MySQL.scalar.await(base .. 'd.`number` = ? LIMIT 1', { ctx.identifier, row.dossier_no }) ~= nil
    end
    local client = decode(row.client, {})
    return MySQL.scalar.await(base .. 'd.`suspect_nom` = ? AND d.`suspect_prenom` = ? LIMIT 1', { ctx.identifier, client.nom or '', client.prenom or '' }) ~= nil
end

register('t_cabBill', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    if billing[row.id] then return fail('Envoi déjà en cours.') end
    local sigs, fee = decode(row.signatures, {}), decode(row.fee, {})
    if not (sigs.lawyer and sigs.client) then return fail('La convention doit être signée par les deux parties.') end
    if fee.billed or fee.paid then return fail('Cette prestation est déjà facturée ou réglée.') end
    local amount = math.floor(tonumber(fee.amount) or 0)
    if amount < 1 or fee.mode == 'Pro bono' or fee.mode == 'Aide juridictionnelle' then return fail('Aucun montant à facturer.') end
    billing[row.id] = true
    local done, result = pcall(function()
        if appointed(ctx, row) then return fail('Avocat commis d\'office : pas de facture au client.') end
        local client = decode(row.client, {})
        local who = PV.billing.find(client.nom, client.prenom, client.naissance)
        if not who then return fail('Client introuvable : vérifiez nom, prénom et date de naissance.') end
        if who == ctx.identifier then return fail('Vous ne pouvez pas vous facturer vous-même.') end
        local id, why = PV.billing.send(who, ctx, 'Honoraires ' .. row.number, amount, true)
        if not id then return fail('Facture non envoyée : ' .. why .. '.') end
        fee.billed, fee.billId = true, id
        MySQL.update.await('UPDATE `shado_pv_cabinet` SET `fee` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(fee), now(), row.id })
        return { file = full(mine(ctx, row.id)) }
    end)
    billing[row.id] = nil
    if not done then
        print('^1[cabinet] ' .. tostring(result) .. '^7')
        return fail('Erreur serveur.')
    end
    return result
end)

register('t_cabPaid', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    local sigs = decode(row.signatures, {})
    if not (sigs.lawyer and sigs.client) then return fail('La convention doit être signée par les deux parties.') end
    local fee = decode(row.fee, {})
    fee.paid = p.paid == true
    MySQL.update.await('UPDATE `shado_pv_cabinet` SET `fee` = ?, `updated_at` = ? WHERE `id` = ?', { json.encode(fee), now(), row.id })
    return { file = full(mine(ctx, row.id)) }
end)

register('t_cabStatus', function(ctx, p)
    if not needLawyer(ctx) then return fail('Accès refusé.') end
    local row = mine(ctx, p.id)
    if not row then return fail('Fiche introuvable.') end
    local st = p.status == 'clos' and 'clos' or 'ouvert'
    MySQL.update.await('UPDATE `shado_pv_cabinet` SET `status` = ?, `updated_at` = ? WHERE `id` = ?', { st, now(), row.id })
    return { file = full(mine(ctx, row.id)) }
end)
