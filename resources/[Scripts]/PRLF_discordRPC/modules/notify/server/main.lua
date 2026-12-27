Core.RegisterModule("notify", "server")

function Notify.allPlayers(subject, message, image)
    if not subject or not message then return end
    TriggerClientEvent("prlf_discordrpc:dNotifAnnounce", -1, subject, message, image)
end

for _, announce in ipairs(Config.Notify.Announcements) do
    lib.cron.new(announce.cron, function()
        Notify.allPlayers(announce.subject, announce.message, announce.image)
    end)
end

-- =====================================================================
--  /testannonce : tester les annonces Weazel News (staff uniquement)
--    /testannonce         -> les 3 annonces à la suite, pour toi seul
--    /testannonce 2       -> l'annonce n°2, pour toi seul
--    /testannonce 2 all   -> l'annonce n°2, pour tout le serveur
-- =====================================================================
local STAFF_GROUPS = (Config.Notify and Config.Notify.StaffGroups) or { admin = true, superadmin = true }

local function IsStaff(src)
    if src == 0 then return true end -- console serveur
    local xPlayer = ESX and ESX.GetPlayerFromId(src)
    return xPlayer ~= nil and STAFF_GROUPS[xPlayer.getGroup()] == true
end

local function Reply(src, msg)
    if src == 0 then
        print(("[testannonce] %s"):format(msg))
    else
        TriggerClientEvent('chatMessage', src, ('^5[Annonce]^0 %s'):format(msg))
    end
end

RegisterCommand('testannonce', function(source, args)
    local src = source
    if not IsStaff(src) then
        return Reply(src, "^1Tu n'as pas la permission d'utiliser cette commande.")
    end

    local list = Config.Notify.Announcements or {}
    local index = tonumber(args[1])
    local toAll = (args[2] == "all") or (src == 0)
    local target = toAll and -1 or src
    local delay = ((Config.Notify.Weazel and Config.Notify.Weazel.time) or 10000) + 500

    if index and not list[index] then
        return Reply(src, ("^1Annonce introuvable. Choisis un numéro entre 1 et %d."):format(#list))
    end

    local toSend = index and { list[index] } or list
    CreateThread(function()
        for i, a in ipairs(toSend) do
            TriggerClientEvent("prlf_discordrpc:dNotifAnnounce", target, a.subject, a.message, a.image)
            if i < #toSend then Wait(delay) end
        end
    end)

    Reply(src, ("%d annonce(s) envoyée(s) %s."):format(#toSend, toAll and "à tout le serveur" or "pour toi seul"))
end, false)
