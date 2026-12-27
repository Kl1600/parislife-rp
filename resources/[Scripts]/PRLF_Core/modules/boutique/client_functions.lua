local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("boutique") then return end

ESX = exports.es_extended:getSharedObject()
-- Notifications dNotif style Parislife (voir config/_notify.lua)
function Notify(text)
    PRLF_Core.Notify(text)
end