ESX = exports.es_extended:getSharedObject()

-- =====================================================================
--  ParislifeRP : l'ancien appel police (bulletin, « E pour prendre l'appel ») est remplacé
--  par le système d'appels de PRLF_discordRPC (voir serverAlertPolice dans shared/config.lua) :
--  notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, un seul agent, point GPS.
-- =====================================================================

-- notifications envoyées par le serveur -> dNotif
RegisterNetEvent('skHouseRobbery:prlfNotify', function(message, time)
    PRLF_HouseNotify(message, time)
end)
