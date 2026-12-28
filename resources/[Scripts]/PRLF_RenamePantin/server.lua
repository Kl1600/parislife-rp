-- =====================================================================
--  ParislifeRP : renommage « Les Favelas » -> « Pantin X » (une seule fois)
--  Ne change QUE les noms affichés (label). Les identifiants internes
--  (nom du job, nom du gang) ne sont pas touchés, rien d'autre ne change.
--  Chaque modification est écrite dans la console (ancien -> nouveau).
--  Une fois fait, ce script ne trouve plus rien et ne fait plus rien.
--  Il peut ensuite être supprimé.
-- =====================================================================
local NEW_LABEL = 'Pantin X'
local SEARCH    = '%avelas%'      -- trouve « Favelas » / « favelas »
local TAG       = '^3[PRLF_RenamePantin]^0 '

local function log(msg, ...) print(TAG .. msg:format(...)) end

local function tableExists(name)
    local n = MySQL.scalar.await(
        'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ?', { name })
    return (tonumber(n) or 0) > 0
end

-- Remplace les textes contenant « favelas » dans les données du gang,
-- sauf les clés qui servent d'identifiant interne.
local PROTECTED = { name = true, job = true, jobName = true, job_name = true, id = true }
local function renameInTable(t, changes, path)
    for k, v in pairs(t) do
        local key = tostring(k)
        if type(v) == 'table' then
            renameInTable(v, changes, path .. '.' .. key)
        elseif type(v) == 'string' and not PROTECTED[key] and v:lower():find('favelas', 1, true) then
            changes[#changes + 1] = ('%s.%s : "%s" -> "%s"'):format(path, key, v, NEW_LABEL)
            t[k] = NEW_LABEL
        end
    end
end

MySQL.ready(function()
    local total = 0

    -- 1) Métier/groupe (table jobs2) et classement du menu illégal (group_stats)
    for _, tbl in ipairs({ 'jobs2', 'group_stats' }) do
        if tableExists(tbl) then
            local keyCol = tbl == 'jobs2' and 'name' or 'job_name'
            local rows = MySQL.query.await(('SELECT `%s` AS k, label FROM `%s` WHERE label LIKE ?'):format(keyCol, tbl), { SEARCH }) or {}
            for _, r in ipairs(rows) do
                MySQL.update.await(('UPDATE `%s` SET label = ? WHERE `%s` = ?'):format(tbl, keyCol), { NEW_LABEL, r.k })
                log('%s [%s] : "%s" -> "%s"', tbl, tostring(r.k), tostring(r.label), NEW_LABEL)
                total = total + 1
            end
        end
    end

    -- 2) Données du gang (skGangBuilder), si le nom y est aussi enregistré
    if tableExists('skGangBuilder') then
        local rows = MySQL.query.await('SELECT ID, name, data FROM skGangBuilder WHERE data LIKE ?', { SEARCH }) or {}
        for _, r in ipairs(rows) do
            local ok, data = pcall(json.decode, r.data or '')
            if ok and type(data) == 'table' then
                local changes = {}
                renameInTable(data, changes, 'data')
                if #changes > 0 then
                    MySQL.update.await('UPDATE skGangBuilder SET data = ? WHERE ID = ?', { json.encode(data), r.ID })
                    for _, c in ipairs(changes) do log('skGangBuilder [%s] %s', tostring(r.name), c) end
                    total = total + 1
                end
            else
                log('^1skGangBuilder [%s] : données illisibles, rien modifié^0', tostring(r.name))
            end
        end
    end

    if total > 0 then
        log('^2%d ligne(s) renommée(s). Redémarre le serveur une fois de plus pour que le nouveau nom s\'affiche partout.^0', total)
    else
        log('Rien à renommer (déjà fait). Ce script peut être supprimé.')
    end
end)
