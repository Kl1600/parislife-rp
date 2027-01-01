-- PRLF_DBTools : commandes utilisables UNIQUEMENT depuis la console serveur / txAdmin.
-- Aucune partie client, aucun event réseau : rien n'est déclenchable depuis le jeu.

local function consoleOnly(source)
    if source ~= 0 then
        print('^1[PRLF_DBTools] Commande refusée : console serveur uniquement.^7')
        return false
    end
    return true
end

-- Sauvegarde de la table drugs (une seule fois, la première sauvegarde est conservée)
local function backupDrugs()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS drugs_backup_prlf AS SELECT * FROM drugs')
end

-- prlf_drugs_list : affiche les drogues et leur point de récolte actuel
RegisterCommand('prlf_drugs_list', function(source)
    if not consoleOnly(source) then return end
    CreateThread(function()
        local rows = MySQL.query.await("SELECT id, label, JSON_EXTRACT(drugsInfos, '$.harvest') AS recolte FROM drugs ORDER BY id") or {}
        print('^3[PRLF_DBTools] Drogues (id | nom | récolte) :^7')
        for _, r in ipairs(rows) do
            print(('  %s | %s | %s'):format(r.id, r.label, tostring(r.recolte)))
        end
        if #rows == 0 then print('  (aucune drogue)') end
    end)
end, true)

-- prlf_drugs_recolte <id> <x> <y> <z> : change UNIQUEMENT la position de récolte
RegisterCommand('prlf_drugs_recolte', function(source, args)
    if not consoleOnly(source) then return end
    local id = tonumber(args[1])
    local x = tonumber(((args[2] or ''):gsub(',', '')))
    local y = tonumber(((args[3] or ''):gsub(',', '')))
    local z = tonumber(((args[4] or ''):gsub(',', '')))
    if not (id and x and y and z) then
        print('^1[PRLF_DBTools] Usage : prlf_drugs_recolte <id> <x> <y> <z>^7')
        return
    end
    CreateThread(function()
        local row = MySQL.single.await('SELECT id, label FROM drugs WHERE id = ?', { id })
        if not row then
            print(('^1[PRLF_DBTools] Aucune drogue avec l\'id %s (voir prlf_drugs_list).^7'):format(id))
            return
        end
        backupDrugs()
        local changed = MySQL.update.await(
            "UPDATE drugs SET drugsInfos = JSON_SET(drugsInfos, '$.harvest.x', ?, '$.harvest.y', ?, '$.harvest.z', ?) WHERE id = ?",
            { x, y, z, id }
        )
        print(('^2[PRLF_DBTools] %s (id %s) : récolte -> %.4f, %.4f, %.4f (%s ligne modifiée)^7'):format(row.label, id, x, y, z, tostring(changed)))
        print('^3[PRLF_DBTools] Pense à faire "restart PRLF_Core2" pour appliquer en jeu.^7')
    end)
end, true)

-- prlf_vehicule <texte> : cherche un véhicule du catalogue concess (table vehicles), lecture seule
RegisterCommand('prlf_vehicule', function(source, args)
    if not consoleOnly(source) then return end
    local q = table.concat(args, ' ')
    if q == '' then
        print('^1[PRLF_DBTools] Usage : prlf_vehicule <texte>  (ex. prlf_vehicule pagotte)^7')
        return
    end
    CreateThread(function()
        local like = '%' .. q .. '%'
        local rows = MySQL.query.await('SELECT name, model, price, category FROM vehicles WHERE name LIKE ? OR model LIKE ? ORDER BY price LIMIT 30', { like, like }) or {}
        print(('^3[PRLF_DBTools] Véhicules trouvés pour "%s" (nom | modèle à spawn | prix | catégorie) :^7'):format(q))
        for _, r in ipairs(rows) do
            print(('  %s | %s | %s€ | %s'):format(tostring(r.name), tostring(r.model), tostring(r.price), tostring(r.category)))
        end
        if #rows == 0 then print('  (aucun véhicule)') end
    end)
end, true)
