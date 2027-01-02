local me = GetCurrentResourceName()
local names = IsDuplicityVersion() and { 'EmergencyCall', 'ReportFire', 'ExtinguishFire', 'GetLicensePoints' }
    or { 'open', 'useCopy', 'openTablet', 'ClassifyFire' }
for _, old in ipairs({ 'shado_pv', 'shado_tablette_secours' }) do
    if old ~= me then
        for _, name in ipairs(names) do
            AddEventHandler(('__cfx_export_%s_%s'):format(old, name), function(setCB)
                setCB(function(...)
                    local res = exports[me]
                    return res[name](res, ...)
                end)
            end)
        end
    end
end
