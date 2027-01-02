local PV = PV

local D = {}
PV.documents = D

MySQL.ready(function()
    local ok, err = pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_docs` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `kind` VARCHAR(20) NOT NULL,
            `title` VARCHAR(160) NOT NULL,
            `number` VARCHAR(40) NOT NULL DEFAULT '',
            `holder_id` VARCHAR(100) NOT NULL,
            `issued_by` VARCHAR(100) NOT NULL,
            `content` LONGTEXT NOT NULL,
            `created_at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_holder` (`holder_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
    if not ok then print(('^1[shado_pv] Documents : %s^7'):format(tostring(err))) end
end)

local recent = {}

function D.throttle(src)
    local limit = (Config.Documents and Config.Documents.perMinute) or 8
    local t = os.time()
    local keep = {}
    for _, at in ipairs(recent[src] or {}) do
        if t - at < 60 then keep[#keep + 1] = at end
    end
    recent[src] = keep
    if #keep >= limit then return true end
    keep[#keep + 1] = t
    return false
end

function D.issue(src, ctx, doc)
    if D.throttle(src) then return nil, 'Trop d\'impressions en peu de temps. Patientez un instant.' end
    local item = doc.item or Config.Copies.item
    if not exports.ox_inventory:Items(item) then return nil, ('Objet « %s » absent d\'ox_inventory : ajoutez-le dans data/items.lua puis redémarrez le serveur.'):format(item) end
    if not exports.ox_inventory:CanCarryItem(src, item, 1) then return nil, 'Inventaire plein.' end

    doc.issuedBy, doc.issuedAt = ctx.name, PV.now()
    local id = MySQL.insert.await(
        'INSERT INTO `shado_pv_docs` (`kind`, `title`, `number`, `holder_id`, `issued_by`, `content`, `created_at`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { doc.kind, doc.title, doc.number or '', ctx.identifier, ctx.name, json.encode(doc), doc.issuedAt })
    if not id then return nil, 'Impression impossible.' end

    local title = doc.item and doc.title:find('^Relevé') and 'Relevé préfecture' or doc.title
    local label = doc.number and doc.number ~= '' and ('%s — %s'):format(title, doc.number) or title
    local added = exports.ox_inventory:AddItem(src, item, 1, { doc_id = id, label = label, description = ('Document officiel édité par %s'):format(ctx.name) })
    if not added then
        MySQL.update.await('DELETE FROM `shado_pv_docs` WHERE `id` = ?', { id })
        return nil, 'Impossible d\'ajouter le document à l\'inventaire.'
    end
    return id
end

ESX.RegisterServerCallback('shado_pv:readDoc', function(src, cb, p)
    p = type(p) == 'table' and p or {}
    local docId = tonumber(p.docId)
    if not docId then return cb({ error = 'Document illisible.' }) end

    local owns = false
    for _, item in ipairs({ Config.Copies.item, ConfigUrssaf and ConfigUrssaf.ItemDocument }) do
        for _, slot in ipairs(exports.ox_inventory:Search(src, 'slots', item) or {}) do
            if slot.metadata and tonumber(slot.metadata.doc_id) == docId then owns = true break end
        end
    end
    if not owns then return cb({ error = 'Document illisible.' }) end

    local row = MySQL.single.await('SELECT `content` FROM `shado_pv_docs` WHERE `id` = ?', { docId })
    local doc = row and PV.decode(row.content, nil)
    if not doc then return cb({ error = 'Ce document n\'existe plus.' }) end
    cb({ doc = doc })
end)
