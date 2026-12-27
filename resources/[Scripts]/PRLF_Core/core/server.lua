-- Récapitulatif au démarrage + vérification des dépendances par module

local DEPENDENCIES = {
    garage   = { 'vConcessjob' },
    location = { 'vConcessjob' },
    peage    = { 'PRLF_discordRPC', 'interact-sound' },
    ltd      = { 'ox_lib', 'vMecanoBuilder' },
    ammu     = { 'ox_lib', 'ox_inventory', 'ryze_vip' },
    farm     = { 'ox_lib', 'ox_inventory' },
    boutique = { 'vConcessjob' },
    lits     = { 'ox_target' },
    bank     = { 'ox_inventory', 'ox_target' },
}

CreateThread(function()
    Wait(1000)
    local order = { 'garage', 'location', 'event', 'peage', 'ltd', 'ammu', 'farm', 'boutique', 'pole', 'barber', 'tattoo', 'bank', 'lits' }
    local line = {}

    for _, name in ipairs(order) do
        line[#line + 1] = (PRLF_Core.IsEnabled(name) and '^2' or '^1') .. name .. '^0'
    end
    print(('^5[PRLF_Core]^0 Modules : %s'):format(table.concat(line, ' | ')))

    for name, deps in pairs(DEPENDENCIES) do
        if PRLF_Core.IsEnabled(name) then
            for _, res in ipairs(deps) do
                if GetResourceState(res) ~= 'started' then
                    print(('^3[PRLF_Core]^0 Module ^3%s^0 : la ressource ^3%s^0 n\'est pas démarrée (état : %s).')
                        :format(name, res, GetResourceState(res)))
                end
            end
        end
    end
end)
