local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

ESX = exports.es_extended:getSharedObject()


RegisterServerEvent("ryze_farm:sendAnnounce")
AddEventHandler("ryze_farm:sendAnnounce", function (type)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local jobConfig = Config.Jobs[xPlayer.job.name]

    if jobConfig and IsFarmOnDuty and not IsFarmOnDuty(src, xPlayer.job.name) then
        PRLF_Core.NotifyPlayer(src, "Vous devez ~r~prendre votre service~s~ pour faire une annonce.")
        return
    end

    if jobConfig then
        local annonceData = jobConfig.Announce[type]
        if annonceData then
            local title = annonceData.Title
            local subtitle = annonceData.Subtitle
            local message = annonceData.Message
            local char = annonceData.Char or "CHAR_LIFEINVADER"

            -- ParislifeRP : notif dNotif = métier en titre, nom prénom RP de l'auteur en sous-titre, logo du métier
            TriggerClientEvent("prlf_farm:announce", -1, title or jobConfig.Label, xPlayer.getName(), tostring(message), jobConfig.Logo) -- title = "👨‍🌾 Tabac" (avec l'emoji)
        else
            print("Type d'annonce invalide : " .. type)
        end
    end
end)