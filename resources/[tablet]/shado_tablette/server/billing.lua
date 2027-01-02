-- Amendes de la tablette envoyées dans esx_billing (table `billing`) :
-- elles apparaissent dans tous les menus de factures reliés à esx_billing.
PV = PV or {}
local B = {}
PV.billing = B

local function cfg() return Config.Facturation or {} end

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_amendes` (
        `id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `identifier` VARCHAR(100) NOT NULL, `bill_id` INT UNSIGNED NOT NULL,
        `amount` INT UNSIGNED NOT NULL, `motif` VARCHAR(300) NOT NULL, `by_name` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL,
        PRIMARY KEY (`id`), KEY `idx_ident` (`identifier`, `id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
end)

local function societyOf(job)
    local name = (cfg().societes or {})[job] or ('society_' .. tostring(job))
    local found
    TriggerEvent('esx_addonaccount:getSharedAccount', name, function(acc) found = acc end)
    return found and name or nil, name
end

-- Retourne l'id de la facture, ou nil et la raison.
function B.send(identifier, ctx, label, amount, notFine)
    amount = math.floor(tonumber(amount) or 0)
    if cfg().enabled == false then return nil, 'facturation désactivée' end
    if not identifier or identifier == '' or amount < 1 then return nil, 'personne introuvable' end
    local society, wanted = societyOf(ctx.job)
    if not society then return nil, 'compte société introuvable : ' .. wanted end
    local ok, id = pcall(MySQL.insert.await,
        'INSERT INTO `billing` (`identifier`,`sender`,`target_type`,`target`,`label`,`amount`) VALUES (?,?,?,?,?,?)',
        { identifier, ctx.identifier, 'society', society, tostring(label):sub(1, 90), amount })
    if not ok or not id then return nil, 'écriture dans billing impossible' end
    if not notFine then MySQL.insert.await('INSERT INTO `shado_pv_amendes` (`identifier`, `bill_id`, `amount`, `motif`, `by_name`, `at`) VALUES (?, ?, ?, ?, ?, ?)',
        { identifier, id, amount, tostring(label):sub(1, 300), ctx.name, os.time() }) end
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then PV.toast(x.source, ('Nouvelle facture : %s (%d €)'):format(label, amount), 'info', 'Factures') end
    return id
end

local function ymd(v)
    local a, b, c = tostring(v or ''):match('(%d+)%D(%d+)%D(%d+)')
    if not a then return nil end
    if #a == 4 then a, c = c, a end
    return ('%d-%d-%d'):format(tonumber(c), tonumber(b), tonumber(a))
end

-- Identifiant d'une personne d'après son identité ; nil s'il y a un doute.
function B.find(nom, prenom, naissance)
    local u = (Config.Casier or {}).users
    if not u or (nom or '') == '' or (prenom or '') == '' then return nil end
    local ok, rows = pcall(MySQL.query.await, ('SELECT `%s` AS id, `%s` AS birth FROM `%s` WHERE `%s` = ? AND `%s` = ? LIMIT 20')
        :format(u.identifier, u.birth, u.table, u.last, u.first), { nom, prenom })
    if not ok or not rows then return nil end
    if #rows == 1 then return rows[1].id end
    local wanted, match = ymd(naissance), nil
    for _, r in ipairs(rows) do
        if wanted and ymd(r.birth) == wanted then
            if match then return nil end
            match = r.id
        end
    end
    return match
end

-- Message au policier ou au magistrat.
function B.report(ctx, msg, good)
    local x = ESX.GetPlayerFromIdentifier(ctx.identifier)
    if x then PV.toast(x.source, msg, good and 'success' or 'error', 'Factures') end
end
