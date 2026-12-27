-- =====================================================================
--  Notifications : toutes en dNotif Parislife (logo Paris)
-- =====================================================================
function MecaNotify(msg, subtitle, time)
    msg = tostring(msg or '')
    if msg:gsub('~%a~', ''):gsub('%s', '') == '' then return end
    subtitle = subtitle and (tostring(subtitle):gsub('~%a~', '')) or 'Mécano'
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, time or 6000, subtitle)
    else
        local esx = ESX or exports['es_extended']:getSharedObject()
        esx.ShowNotification(msg)
    end
end

RegisterNetEvent('vMecano:notify')
AddEventHandler('vMecano:notify', function(msg, subtitle, time)
    MecaNotify(msg, subtitle, time)
end)
