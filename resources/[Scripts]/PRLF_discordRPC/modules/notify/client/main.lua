-- Annonces automatiques : notification Weazel News de dNotif,
-- avec l'affiche Parislife (logo en haut à gauche) propre à chaque annonce.
-- Les affiches sont dans web/shared/ de cette ressource.

local RESOURCE = GetCurrentResourceName()

local function ImageUrl(image)
    if not image or image == "" then return nil end
    if image:find("://") then return image end
    return ("https://cfx-nui-%s/web/shared/%s"):format(RESOURCE, image)
end

RegisterNetEvent('prlf_discordrpc:dNotifAnnounce')
AddEventHandler('prlf_discordrpc:dNotifAnnounce', function(subject, message, image)
    local weazel = (Config.Notify and Config.Notify.Weazel) or {}
    local text = tostring(message or ""):gsub("~[%a]~", "")

    if image then
        exports['dNotif']:SendWeazelNotif(text, ImageUrl(image), weazel.time or 10000, weazel.color or "BLEU")
    else
        -- annonce sans affiche : notification Parislife RP
        exports['dNotif']:SendBrandNotif(tostring(message or ""), 8000, tostring(subject or "Annonce"))
    end
end)
