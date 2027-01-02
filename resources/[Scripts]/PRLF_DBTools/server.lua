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

-- =====================================================================
-- Suppression du job Hornys (carte Trello « Horny's »)
-- prlf_hornys            : affiche ce qui sera supprimé (lecture seule)
-- prlf_hornys_supprimer OUI : sauvegarde puis supprime
-- =====================================================================
local HORNYS_LIKE = '%horny%'

local function safeQuery(sql, params)
    local ok, res = pcall(MySQL.query.await, sql, params or {})
    if ok then return res end
    return nil
end

local function safeScalar(sql, params)
    local ok, res = pcall(MySQL.scalar.await, sql, params or {})
    if ok then return res end
    return nil
end

local function safeExec(sql, params)
    local ok, res = pcall(MySQL.update.await, sql, params or {})
    if ok then return res or 0 end
    print(('^1[PRLF_DBTools]   échec : %s^7'):format(sql))
    return nil
end

local function getESX()
    local ok, obj = pcall(function() return exports['es_extended']:getSharedObject() end)
    return ok and obj or nil
end

local function hornysOnline(ESX)
    local list = {}
    if not ESX then return list end
    for _, xPlayer in pairs(ESX.GetExtendedPlayers('job', 'hornys') or {}) do
        list[#list + 1] = xPlayer
    end
    return list
end

local function hornysBars()
    return safeQuery('SELECT id, LEFT(infobar, 150) AS info FROM bar_builder WHERE infobar LIKE ? OR blipsinfo LIKE ? OR data LIKE ?',
        { HORNYS_LIKE, HORNYS_LIKE, HORNYS_LIKE })
end

RegisterCommand('prlf_hornys', function(source)
    if not consoleOnly(source) then return end
    CreateThread(function()
        print('^3[PRLF_DBTools] Job Hornys : ce qui sera supprimé (rien n\'est modifié ici)^7')
        print(('  Job (table jobs)          : %s'):format(tostring(safeScalar('SELECT COUNT(*) FROM jobs WHERE name = ?', { 'hornys' }))))
        print(('  Grades (table job_grades) : %s'):format(tostring(safeScalar('SELECT COUNT(*) FROM job_grades WHERE job_name = ?', { 'hornys' }))))
        print(('  Joueurs avec ce job       : %s (ils passeront chômeurs)'):format(tostring(safeScalar('SELECT COUNT(*) FROM users WHERE job = ?', { 'hornys' }))))
        local job2 = safeScalar('SELECT COUNT(*) FROM users WHERE job2 = ?', { 'hornys' })
        if job2 and job2 > 0 then print(('  Joueurs avec hornys en job2 : %s (non modifiés, à voir)'):format(job2)) end
        print(('  Joueurs connectés avec ce job : %s'):format(#hornysOnline(getESX())))
        print(('  Argent société society_hornys : %s€'):format(tostring(safeScalar("SELECT money FROM addon_account_data WHERE account_name = 'society_hornys'"))))
        local bars = hornysBars()
        if bars == nil then
            print('  Bar (BarBuilder) : table bar_builder introuvable')
        else
            print(('  Bar (BarBuilder, crée le blip) : %s ligne(s)'):format(#bars))
            for _, b in ipairs(bars) do print(('    id %s : %s'):format(b.id, tostring(b.info))) end
        end
        print('^3  Si tout est correct : prlf_hornys_supprimer OUI^7')
    end)
end, true)

RegisterCommand('prlf_hornys_supprimer', function(source, args)
    if not consoleOnly(source) then return end
    if args[1] ~= 'OUI' then
        print('^1[PRLF_DBTools] Vérifie d\'abord avec prlf_hornys, puis tape : prlf_hornys_supprimer OUI^7')
        return
    end
    CreateThread(function()
        print('^3[PRLF_DBTools] Sauvegarde avant suppression...^7')
        safeExec("CREATE TABLE IF NOT EXISTS hornys_backup_users AS SELECT identifier, job, job_grade FROM users WHERE job = 'hornys'")
        safeExec("CREATE TABLE IF NOT EXISTS hornys_backup_jobs AS SELECT * FROM jobs WHERE name = 'hornys'")
        safeExec("CREATE TABLE IF NOT EXISTS hornys_backup_job_grades AS SELECT * FROM job_grades WHERE job_name = 'hornys'")
        safeExec("CREATE TABLE IF NOT EXISTS hornys_backup_account AS SELECT * FROM addon_account_data WHERE account_name = 'society_hornys'")
        safeExec('CREATE TABLE IF NOT EXISTS hornys_backup_bar AS SELECT * FROM bar_builder WHERE infobar LIKE ? OR blipsinfo LIKE ? OR data LIKE ?',
            { HORNYS_LIKE, HORNYS_LIKE, HORNYS_LIKE })

        -- joueurs connectés : passés chômeurs tout de suite (sinon leur sauvegarde remettrait hornys)
        local online = hornysOnline(getESX())
        for _, xPlayer in ipairs(online) do
            pcall(function() xPlayer.setJob('unemployed', 0) end)
        end

        local users  = safeExec("UPDATE users SET job = 'unemployed', job_grade = 0 WHERE job = 'hornys'")
        local bars   = safeExec('DELETE FROM bar_builder WHERE infobar LIKE ? OR blipsinfo LIKE ? OR data LIKE ?', { HORNYS_LIKE, HORNYS_LIKE, HORNYS_LIKE })
        local grades = safeExec("DELETE FROM job_grades WHERE job_name = 'hornys'")
        local jobs   = safeExec("DELETE FROM jobs WHERE name = 'hornys'")
        local accD   = safeExec("DELETE FROM addon_account_data WHERE account_name = 'society_hornys'")
        local acc    = safeExec("DELETE FROM addon_account WHERE name = 'society_hornys'")

        local ESX = getESX()
        if ESX and ESX.RefreshJobs then pcall(ESX.RefreshJobs) end

        print(('^2[PRLF_DBTools] Hornys supprimé : %s joueur(s) connecté(s) et %s en base passés chômeurs, %s bar, %s grade(s), %s job, compte société %s/%s.^7')
            :format(#online, tostring(users), tostring(bars), tostring(grades), tostring(jobs), tostring(acc), tostring(accD)))
        print('^3[PRLF_DBTools] Sauvegardes : tables hornys_backup_*. Fais maintenant : restart BarBuilder (retire le blip).^7')
    end)
end, true)

-- =====================================================================
-- Suppression du job Douane (02/01/2027)
-- prlf_douane              : affiche ce qui sera supprimé (lecture seule)
-- prlf_douane_supprimer OUI : sauvegarde (tables douane_backup_*) puis supprime
-- =====================================================================
local DOUANE_STASHES = { 'coffre_douane', 'coffre_douane2', 'coffre_douanee' }

local function douaneOnline(ESX)
    local list = {}
    if not ESX then return list end
    for _, xPlayer in pairs(ESX.GetExtendedPlayers('job', 'douane') or {}) do
        list[#list + 1] = xPlayer
    end
    return list
end

RegisterCommand('prlf_douane', function(source)
    if not consoleOnly(source) then return end
    CreateThread(function()
        print('^3[PRLF_DBTools] Job Douane : ce qui sera supprimé (rien n\'est modifié ici)^7')
        print(('  Job (table jobs)          : %s'):format(tostring(safeScalar('SELECT COUNT(*) FROM jobs WHERE name = ?', { 'douane' }))))
        print(('  Grades (table job_grades) : %s'):format(tostring(safeScalar('SELECT COUNT(*) FROM job_grades WHERE job_name = ?', { 'douane' }))))
        print(('  Joueurs avec ce job       : %s (ils passeront chômeurs)'):format(tostring(safeScalar('SELECT COUNT(*) FROM users WHERE job = ?', { 'douane' }))))
        print(('  Joueurs connectés avec ce job : %s'):format(#douaneOnline(getESX())))
        print(('  Argent société society_douane : %s€'):format(tostring(safeScalar("SELECT money FROM addon_account_data WHERE account_name = 'society_douane'"))))
        print(('  Coffres (ox_inventory)    : %s'):format(tostring(safeScalar('SELECT COUNT(*) FROM ox_inventory WHERE name IN (?, ?, ?)', DOUANE_STASHES))))
        print('^3  Si tout est correct : prlf_douane_supprimer OUI^7')
    end)
end, true)

RegisterCommand('prlf_douane_supprimer', function(source, args)
    if not consoleOnly(source) then return end
    if args[1] ~= 'OUI' then
        print('^1[PRLF_DBTools] Vérifie d\'abord avec prlf_douane, puis tape : prlf_douane_supprimer OUI^7')
        return
    end
    CreateThread(function()
        print('^3[PRLF_DBTools] Sauvegarde avant suppression...^7')
        safeExec("CREATE TABLE IF NOT EXISTS douane_backup_users AS SELECT identifier, job, job_grade FROM users WHERE job = 'douane'")
        safeExec("CREATE TABLE IF NOT EXISTS douane_backup_jobs AS SELECT * FROM jobs WHERE name = 'douane'")
        safeExec("CREATE TABLE IF NOT EXISTS douane_backup_job_grades AS SELECT * FROM job_grades WHERE job_name = 'douane'")
        safeExec("CREATE TABLE IF NOT EXISTS douane_backup_account AS SELECT * FROM addon_account_data WHERE account_name = 'society_douane'")
        safeExec('CREATE TABLE IF NOT EXISTS douane_backup_stash AS SELECT * FROM ox_inventory WHERE name IN (?, ?, ?)', DOUANE_STASHES)

        -- joueurs connectés : passés chômeurs tout de suite (sinon leur sauvegarde remettrait douane)
        local online = douaneOnline(getESX())
        for _, xPlayer in ipairs(online) do
            pcall(function() xPlayer.setJob('unemployed', 0) end)
        end

        local users  = safeExec("UPDATE users SET job = 'unemployed', job_grade = 0 WHERE job = 'douane'")
        local grades = safeExec("DELETE FROM job_grades WHERE job_name = 'douane'")
        local jobs   = safeExec("DELETE FROM jobs WHERE name = 'douane'")
        local accD   = safeExec("DELETE FROM addon_account_data WHERE account_name = 'society_douane'")
        local acc    = safeExec("DELETE FROM addon_account WHERE name = 'society_douane'")
        local stash  = safeExec('DELETE FROM ox_inventory WHERE name IN (?, ?, ?)', DOUANE_STASHES)

        local ESX = getESX()
        if ESX and ESX.RefreshJobs then pcall(ESX.RefreshJobs) end

        print(('^2[PRLF_DBTools] Douane supprimée : %s joueur(s) connecté(s) et %s en base passés chômeurs, %s grade(s), %s job, compte société %s/%s, %s coffre(s).^7')
            :format(#online, tostring(users), tostring(grades), tostring(jobs), tostring(acc), tostring(accD), tostring(stash)))
        print('^3[PRLF_DBTools] Sauvegardes : tables douane_backup_*.^7')
    end)
end, true)
