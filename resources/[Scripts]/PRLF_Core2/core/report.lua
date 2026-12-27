-- =====================================================================
--  PRLF_Core2 : récapitulatif au démarrage
--  Serveur : console du serveur. Client : console F8.
--  Une app est OK quand tous ses fichiers ont été chargés jusqu'au bout,
--  et que les ressources dont elle a besoin sont démarrées.
-- =====================================================================
local IS_SERVER = IsDuplicityVersion()
local SIDE = IS_SERVER and 'server' or 'client'

-- ressources nécessaires à chaque app
local DEPENDENCIES = {
    prlfcontext = { 'es_extended', 'ox_lib' },
    guetteur    = { 'es_extended', 'ox_lib', 'ox_target' },
    agence      = { 'es_extended', 'oxmysql', 'ox_lib', 'ox_inventory' },
    drugs       = { 'es_extended', 'oxmysql' },
    justice     = { 'es_extended', 'ox_inventory' },
    police2     = { 'es_extended', 'ox_lib', 'ox_inventory', 'ox_target' },
    props       = { 'es_extended', 'ox_lib', 'ox_target' },
    radar       = { 'es_extended', 'ox_lib' },
    chh         = { 'oxmysql' },
    mortier     = { 'es_extended', 'ox_inventory', 'dNotif' },
    blackmarket = { 'es_extended' },
    ryzedrugs   = { 'es_extended', 'ox_inventory' },
    police      = { 'es_extended', 'ox_lib', 'oxmysql', 'ox_inventory', 'dNotif' },
}

CreateThread(function()
    Wait(IS_SERVER and 2000 or 5000)
    local ok, ko, line, problems = 0, 0, {}, {}
    for _, app in ipairs(PRLF2_Expected or {}) do
        local expected = app[SIDE] or 0
        if expected > 0 then
            local done = PRLF2_Finished[app.key] or 0
            local missing = {}
            for _, res in ipairs(DEPENDENCIES[app.key] or {}) do
                if GetResourceState(res) ~= 'started' then missing[#missing + 1] = res end
            end
            if done >= expected and #missing == 0 then
                ok = ok + 1
                line[#line + 1] = '^2' .. app.name .. '^0'
            else
                ko = ko + 1
                line[#line + 1] = '^1' .. app.name .. '^0'
                if done < expected then
                    problems[#problems + 1] = ('^1[PRLF_Core2]^0 ^1%s^0 (%s) : %d/%d fichiers chargés, une erreur a bloqué le chargement (voir le message rouge plus haut).')
                        :format(app.name, app.label, done, expected)
                end
                if #missing > 0 then
                    problems[#problems + 1] = ('^3[PRLF_Core2]^0 ^3%s^0 (%s) : ressource(s) non démarrée(s) : ^3%s^0')
                        :format(app.name, app.label, table.concat(missing, ', '))
                end
            end
        end
    end
    print(('^5[PRLF_Core2]^0 Scripts (%s) : %s'):format(IS_SERVER and 'serveur' or 'client', table.concat(line, ' | ')))
    for _, p in ipairs(problems) do print(p) end
    if ko == 0 then
        print(('^5[PRLF_Core2]^0 ^2%d/%d scripts lancés correctement.^0'):format(ok, ok))
    else
        print(('^5[PRLF_Core2]^0 ^1%d script(s) en erreur^0, ^2%d OK^0.'):format(ko, ok))
    end
end)
