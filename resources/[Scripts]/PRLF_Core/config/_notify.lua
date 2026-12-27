-- =====================================================================
--  NOTIFICATIONS — toutes les notifs de PRLF_Core passent par ici
--  Style « Parislife RP » de dNotif (logo, titre, sous-titre, mots colorés).
--  Codes couleur acceptés : ~g~ vert, ~r~ rouge, ~b~ bleu, ~o~ orange,
--  ~y~ jaune, ~s~ retour au blanc.
-- =====================================================================
PRLF_Core = PRLF_Core or {}

PRLF_Core.NotifTime = 5000        -- durée d'affichage (ms)
PRLF_Core.NotifSubtitle = "Général" -- sous-titre par défaut

if IsDuplicityVersion() then
    -- Serveur : notif à un joueur (ou -1 pour tout le monde)
    function PRLF_Core.NotifyPlayer(target, msg, subtitle, time)
        TriggerClientEvent("dNotif:SendBrandNotif", target, tostring(msg or ""),
            time or PRLF_Core.NotifTime, subtitle or PRLF_Core.NotifSubtitle)
    end
else
    -- Client : notif au joueur local
    function PRLF_Core.Notify(msg, subtitle, time)
        msg = tostring(msg or "")
        if GetResourceState("dNotif") == "started" then
            exports["dNotif"]:SendBrandNotif(msg, time or PRLF_Core.NotifTime, subtitle or PRLF_Core.NotifSubtitle)
        else
            local ESXObj = ESX or exports["es_extended"]:getSharedObject()
            ESXObj.ShowNotification(msg)
        end
    end
end
