-- =====================================================================
--  ParislifeRP : DÉTECTEUR « Favelas » (lecture seule, ne modifie RIEN)
--  Au démarrage du serveur, fouille toutes les tables de la base et
--  affiche dans la console où le mot « favela » est enregistré.
--  À supprimer une fois le résultat récupéré.
-- =====================================================================
local TAG = '^3[PRLF_RenamePantin]^0 '
local function log(msg, ...) print(TAG .. msg:format(...)) end

local TEXT_TYPES = "('char','varchar','tinytext','text','mediumtext','longtext','json','enum','set')"

CreateThread(function()
    Wait(30000) -- attend la fin du démarrage pour ne pas le ralentir
    log('Recherche de « favela » dans toute la base...')

    local cols = MySQL.query.await(([[
        SELECT TABLE_NAME AS t, COLUMN_NAME AS c
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND DATA_TYPE IN %s
        ORDER BY TABLE_NAME, ORDINAL_POSITION
    ]]):format(TEXT_TYPES)) or {}

    local found = 0
    for _, col in ipairs(cols) do
        local ok, rows = pcall(MySQL.query.await, ([[
            SELECT SUBSTRING(CAST(`%s` AS CHAR), GREATEST(LOCATE('favela', LOWER(CAST(`%s` AS CHAR))) - 60, 1), 160) AS extrait
            FROM `%s`
            WHERE LOWER(CAST(`%s` AS CHAR)) LIKE '%%favela%%'
            LIMIT 5
        ]]):format(col.c, col.c, col.t, col.c))
        if ok and rows then
            for _, r in ipairs(rows) do
                found = found + 1
                log('TROUVÉ  table: ^2%s^0  colonne: ^2%s^0  ->  %s', col.t, col.c, tostring(r.extrait):gsub('[\r\n]', ' '))
            end
        end
        Wait(0)
    end

    if found == 0 then
        log('Aucune trace de « favela » dans la base de données.')
    else
        log('Fin de la recherche : %d résultat(s). Rien n\'a été modifié.', found)
    end
end)
