local _ENV = PRLF2_Env('blackmarket') -- PRLF_Core2 : environnement isolé (ryze_blackmarket)
if Ryze.Framework == "qb" then
    QBCore = exports["qb-core"]:GetCoreObject()
else
    ESX = nil
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
end

Notify = function(text)
    if Ryze.Framework == "qb" then
        return QBCore.Functions.Notify(text)
    else
        return ESX.ShowNotification(text)
    end
end
PRLF2_Done('blackmarket') -- PRLF_Core2 : fichier chargé jusqu'au bout
