ESX = exports['es_extended']:getSharedObject()

-- =====================================================================
--  Notifications dNotif Parislife (logo Paris), sous-titre « Illégal »
--  Toutes les notifs de la ressource passent par ici.
-- =====================================================================
function IllegalNotify(msg)
    msg = tostring(msg or '')
    if msg == '' then return end
    if GetResourceState('dNotif') == 'started' then
        exports.dNotif:SendBrandNotif(msg, 5000, 'Illégal')
    else
        ESX.ShowNotification(msg)
    end
end

RegisterNetEvent('revendication:notify', function(msg)
    IllegalNotify(msg)
end)

Revendication = {
    Data = {
        Barber = { "coke", "meth" }
    }
}
ActiveZones = {}  -- [revId] = {center=vector3(x,y,z), radius=number, endsAt=ms, item=string, blip=int, pinId=int}
