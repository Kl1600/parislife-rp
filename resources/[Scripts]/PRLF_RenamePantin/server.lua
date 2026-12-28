-- =====================================================================
--  ParislifeRP : renommage du gang « Favela » -> « Pantin X »
--  Ne change QUE le nom affiché (label) du groupe dont l'identifiant
--  interne est « favela ». L'identifiant reste « favela » : les membres,
--  grades, coffres et territoires ne bougent pas.
--  Rien d'autre n'est touché (messages, tenues, logs des joueurs...).
--  Le script ne fait rien si le nom est déjà « Pantin X ».
--  À supprimer une fois le résultat vérifié.
-- =====================================================================
local JOB_ID    = 'favela'     -- identifiant interne (ne change pas)
local NEW_LABEL = 'Pantin X'   -- nouveau nom affiché
local TAG       = '^3[PRLF_RenamePantin]^0 '

local function log(msg, ...) print(TAG .. msg:format(...)) end

MySQL.ready(function()
    local total = 0

    -- 1) Le groupe (jobs2) et le classement du menu illégal (group_stats)
    local targets = {
        { tbl = 'jobs2',       key = 'name'     },
        { tbl = 'group_stats', key = 'job_name' },
    }
    for _, t in ipairs(targets) do
        local old = MySQL.scalar.await(('SELECT label FROM `%s` WHERE `%s` = ?'):format(t.tbl, t.key), { JOB_ID })
        if old and old ~= NEW_LABEL then
            MySQL.update.await(('UPDATE `%s` SET label = ? WHERE `%s` = ?'):format(t.tbl, t.key), { NEW_LABEL, JOB_ID })
            log('%s : "%s" -> "%s"', t.tbl, old, NEW_LABEL)
            total = total + 1
        end
    end

    -- 2) Les données du gang (skGangBuilder) : uniquement le champ "label"
    local row = MySQL.single.await('SELECT ID, data FROM skGangBuilder WHERE name = ?', { JOB_ID })
    if row and row.data then
        local ok, data = pcall(json.decode, row.data)
        if ok and type(data) == 'table' then
            if data.label ~= NEW_LABEL then
                local old = tostring(data.label)
                data.label = NEW_LABEL
                MySQL.update.await('UPDATE skGangBuilder SET data = ? WHERE ID = ?', { json.encode(data), row.ID })
                log('skGangBuilder : "%s" -> "%s"', old, NEW_LABEL)
                total = total + 1
            end
        else
            log('^1skGangBuilder : données illisibles, rien modifié^0')
        end
    end

    if total > 0 then
        log('^2%d changement(s) fait(s). Redémarre le serveur maintenant pour que « %s » s\'affiche partout.^0', total, NEW_LABEL)
    else
        log('Rien à faire : le nom est déjà « %s ». Ce script peut être supprimé.', NEW_LABEL)
    end
end)
