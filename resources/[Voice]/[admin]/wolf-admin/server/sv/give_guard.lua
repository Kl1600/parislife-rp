-- =====================================================================
--  ParislifeRP : contrôle des gives côté serveur
--  Avant, seul « staff en service » était vérifié : n'importe quel grade
--  pouvait se donner de l'argent ou des items en trichant.
-- =====================================================================

-- Grades qui ne peuvent JAMAIS give (même si la permission est cochée dans le menu Rangs)
GIVE_BLOCKED_GROUPS = {
    gm = true, -- G.M
}

-- Permission du menu Rangs correspondant à chaque give
GIVE_PERMS = {
    cash   = "open.gestion.player.giveargent",
    bank   = "open.gestion.player.giveargentbank",
    dirty  = "open.gestion.player.giveargentdirty",
    items  = "open.gestion.rank",
}

function CanGive(src, kind)
    local data = Splayer and Splayer:get(src)
    local group = data and data.group
    local allowed = false
    if group and not GIVE_BLOCKED_GROUPS[group] then
        local rank = Sperm_data and Sperm_data[group]
        local perm = GIVE_PERMS[kind]
        allowed = rank and rank.permission and perm and rank.permission[perm] == true or false
    end
    if not allowed then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Ton grade ne te permet pas de give.")
        print(("^3[WolfAdmin] Give refusé (%s) pour %s [%s] - grade : %s^0"):format(kind, GetPlayerName(src) or "?", src, tostring(group)))
        if WolfAdmin.Webhook and WolfAdmin.Webhook["give_account_moeny"] and WolfAdmin.SecurityLog then
            pcall(function()
                WolfAdmin.SecurityLog(WolfAdmin.Webhook["give_account_moeny"], "⛔ Give refusé (" .. kind .. ")", src, src, {
                    { ["name"] = "Grade", ["value"] = tostring(group), ["inline"] = true },
                })
            end)
        end
    end
    return allowed
end
