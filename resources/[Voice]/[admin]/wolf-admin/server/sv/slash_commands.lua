RegisterCommand("stafftp", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /stafftp [id]")
        return
    end
    if not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur introuvable.")
        return
    end
    local pos = vector4(GetEntityCoords(GetPlayerPed(id)), GetEntityHeading(GetPlayerPed(id)))
    TriggerClientEvent('WolfAdmin:tp', src, pos)
    TriggerEvent("WolfAdmin:refreshConcealAfterTp", src)
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Téléporté sur le joueur " .. GetPlayerName(id))
end)

RegisterCommand("staffbring", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffbring [id]")
        return
    end
    local targetPed = GetPlayerPed(id)
    lastTp[id] = vector4(GetEntityCoords(targetPed), GetEntityHeading(targetPed))
    local staffPos = vector4(GetEntityCoords(GetPlayerPed(src)), GetEntityHeading(GetPlayerPed(src)))
    TriggerClientEvent('WolfAdmin:tp', id, staffPos)
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. GetPlayerName(id) .. " bring vers vous.")
    TriggerClientEvent('WolfAdmin:notify', id, "~o~Vous avez été bring par un staff.")
end)

RegisterCommand("staffbringback", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffbringback [id]")
        return
    end
    if lastTp[id] then
        TriggerClientEvent('WolfAdmin:tp', id, lastTp[id])
        TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur renvoyé à sa position d'origine.")
        TriggerClientEvent('WolfAdmin:notify', id, "~o~Vous avez été renvoyé à votre position précédente.")
        lastTp[id] = nil
    else
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Aucune position sauvegardée pour ce joueur.")
    end
end)

RegisterCommand("staffheal", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffheal [id]")
        return
    end
    TriggerClientEvent('esx_status:set', id, 'hunger', 1000000)
    TriggerClientEvent('esx_status:set', id, 'thirst', 1000000)
    TriggerClientEvent("ryze:healPlayer", id)
    WolfAdmin.logs(WolfAdmin.Webhook["revive"],
        "**" .. GetPlayerName(src) .. "** (" .. src .. ") a heal **" .. GetPlayerName(id) .. "** (" .. id .. ")")
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. GetPlayerName(id) .. " heal.")
end)

RegisterCommand("staffrevive", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffrevive [id]")
        return
    end
    WolfAdmin.revivePlayer(id)
    WolfAdmin.logs(WolfAdmin.Webhook["revive"],
        "**" .. GetPlayerName(src) .. "** (" .. src .. ") a revive **" .. GetPlayerName(ID) .. "** (" .. ID ..
        ")")
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. GetPlayerName(id) .. " revive.")
end)

RegisterCommand("stafffreeze", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /stafffreeze [id]")
        return
    end
    TriggerClientEvent("ryze:freezePlayer", id)
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. GetPlayerName(id) .. " freeze toggle.")
end)

RegisterCommand("staffkick", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffkick [id] [raison]")
        return
    end
    local reason = table.concat(args, " ", 2)
    if reason == "" then reason = "Aucune raison spécifiée" end
    local targetName = GetPlayerName(id) -- ParislifeRP : avant la déconnexion
    DropPlayer(id, "Kick par staff: " .. reason)
    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. tostring(targetName) .. " kick.")
    StaffStats_Increment(src, "kicks_given", targetName, reason)
end)

RegisterCommand("staffmessage", function(src, args)
    if not staffOnline[src] then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffmessage [id] [raison]")
        return
    end
    local reason = table.concat(args, " ", 2)
    if reason == "" then reason = "Aucune raison spécifiée" end
    local adminName = GetPlayerName(src)

    TriggerClientEvent('WolfShield:showAdvancedNotification', id, Lang['title_adv_notif'],
        Lang['subtitle_adv_notif'],
        "Un message a été envoyé par " .. adminName .. "\nMessage: " .. reason,
        'CHAR_PARISLIFE', 1)

    TriggerClientEvent('WolfAdmin:notify', src, "~g~Joueur " .. GetPlayerName(id) .. " warn.")
end)

-- ParislifeRP : /staffinv et /staffinvoffline réservés à certains grades
-- (ils permettent de prendre ou déposer des objets dans l'inventaire d'un joueur)
local STAFFINV_GROUPS = {
    gs = true, -- G.S
    f  = true, -- Fondateur
}

local function CanStaffInv(src)
    local data = Splayer and Splayer:get(src)
    if data and STAFFINV_GROUPS[data.group] then return true end
    TriggerClientEvent('WolfAdmin:notify', src, "~r~Ton grade ne te permet pas d'ouvrir l'inventaire d'un joueur.")
    return false
end

RegisterCommand("staffinv", function(src, args)
    if not staffOnline[src] then return end
    if not CanStaffInv(src) then return end
    local id = tonumber(args[1])
    if not id or not GetPlayerName(id) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffinv [id]")
        return
    end
    local target = ESX.GetPlayerFromId(id)
    if target then
        local ok, err = pcall(function()
            exports.ox_inventory:forceOpenInventory(src, 'player', id)
        end)
        if not ok then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Erreur ouverture inventaire: " .. tostring(err))
        end
    else
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur introuvable.")
    end
end)

local activeOfflineInv = {}

RegisterCommand("staffinvoffline", function(src, args)
    if not staffOnline[src] then return end
    if not CanStaffInv(src) then return end
    local identifier = args[1]
    if not identifier or identifier == "" then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffinvoffline [license]  (ex: license:xxxx)")
        return
    end

    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then
        local ok, err = pcall(function()
            exports.ox_inventory:forceOpenInventory(src, 'player', xTarget.source)
        end)
        if not ok then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Erreur ouverture inventaire: " .. tostring(err))
        else
            WolfAdmin.logs(WolfAdmin.Webhook["giveitem"],
                "📦 Inventaire Staff (Online)",
                "**" ..
                GetPlayerName(src) ..
                "** (" ..
                src ..
                ") a ouvert l'inventaire de **" .. GetPlayerName(xTarget.source) .. "** (" .. xTarget.source .. ")")
        end
        return
    end

    if activeOfflineInv[src] then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Vous avez déjà un inventaire offline ouvert.")
        return
    end

    Citizen.CreateThread(function()
        local row = MySQL.single.await(
            'SELECT identifier, firstname, lastname, inventory FROM users WHERE identifier = ? LIMIT 1', { identifier })
        if not row then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Aucun joueur trouvé avec cet identifiant.")
            return
        end

        local stashName = 'staffview_' .. identifier
        local playerName = ((row.firstname or '') .. ' ' .. (row.lastname or '')):gsub("^%s+", ""):gsub("%s+$", "")
        if playerName == '' then playerName = identifier end
        local inventoryData = row.inventory or '[]'

        MySQL.query.await(
            'INSERT INTO ox_inventory (data, owner, name) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)',
            { inventoryData, '', stashName }
        )

        exports.ox_inventory:RegisterStash(stashName, 'Inv: ' .. playerName, 50, 120000)

        activeOfflineInv[src] = { identifier = identifier, stashName = stashName }

        Wait(200)

        local ok, err = pcall(function()
            exports.ox_inventory:forceOpenInventory(src, 'stash', stashName)
        end)
        if not ok then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Erreur ouverture inventaire offline: " .. tostring(err))
            activeOfflineInv[src] = nil
        else
            TriggerClientEvent('WolfAdmin:notify', src, "~g~Inventaire offline ouvert pour: " .. playerName)
            WolfAdmin.logs(WolfAdmin.Webhook["giveitem"],
                "📦 Inventaire Staff (Offline)",
                "**" ..
                GetPlayerName(src) ..
                "** (" .. src .. ") a ouvert l'inventaire offline de **" .. playerName .. "** (" .. identifier .. ")")
        end
    end)
end)

RegisterServerEvent('ox_inventory:closeInventory')
AddEventHandler('ox_inventory:closeInventory', function()
    local src = source
    if not activeOfflineInv[src] then return end

    local data = activeOfflineInv[src]
    activeOfflineInv[src] = nil

    Citizen.CreateThread(function()
        Wait(500)

        local items = exports.ox_inventory:GetInventoryItems(data.stashName)
        if items then
            local serialized = {}
            for slot, item in pairs(items) do
                serialized[#serialized + 1] = {
                    name = item.name,
                    count = item.count,
                    slot = slot,
                    metadata = next(item.metadata) and item.metadata or nil
                }
            end
            local jsonData = json.encode(serialized)
            MySQL.update.await('UPDATE users SET inventory = ? WHERE identifier = ?', { jsonData, data.identifier })
        end

        MySQL.query('DELETE FROM ox_inventory WHERE owner = ? AND name = ?', { '', data.stashName })

        TriggerClientEvent('WolfAdmin:notify', src, "~g~Inventaire offline sauvegardé.")
        WolfAdmin.logs(WolfAdmin.Webhook["giveitem"],
            "💾 Inventaire Offline Sauvegardé",
            "**" ..
            GetPlayerName(src) ..
            "** (" .. src .. ") a fermé et sauvegardé l'inventaire offline de **" .. data.identifier .. "**")
    end)
end)

RegisterCommand("staffchat", function(src, args)
    if not staffOnline[src] and not isStaff(src) then return end
    local message = table.concat(args, " ")
    if message == "" then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /staffchat [message]")
        return
    end
    local staffName = GetPlayerName(src)
    
    local xPlayers = ESX.GetExtendedPlayers and ESX.GetExtendedPlayers() or {}
    for _, xPlayer in pairs(xPlayers) do
        local targetSrc = xPlayer.source
        if staffOnline[targetSrc] or isStaff(targetSrc) then
            TriggerClientEvent('chat:addMessage', targetSrc, {
                color = { 255, 50, 50 },
                multiline = true,
                args = { "[STAFF] " .. staffName, message }
            })
        end
    end
end)

local staffChatSuggestions = {
    { command = "/stafftp",         help = "Se TP sur un joueur",                        params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffbring",      help = "Bring un joueur",                            params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffbringback",  help = "Renvoyer un joueur à sa position",           params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffheal",       help = "Heal un joueur",                             params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffrevive",     help = "Revive un joueur",                           params = { { name = "id", help = "ID du joueur" } } },
    { command = "/stafffreeze",     help = "Freeze/Unfreeze un joueur",                  params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffkick",       help = "Kick un joueur",                             params = { { name = "id", help = "ID du joueur" }, { name = "raison", help = "Raison du kick" } } },
    { command = "/staffmessage",    help = "Message a un joueur",                        params = { { name = "id", help = "ID du joueur" }, { name = "message", help = "Message a envoyer" } } },
    { command = "/staffinv",        help = "Ouvrir l'inventaire d'un joueur",            params = { { name = "id", help = "ID du joueur" } } },
    { command = "/staffinvoffline", help = "Ouvrir l'inventaire d'un joueur hors-ligne", params = { { name = "license", help = "License du joueur (ex: license:xxxxx)" } } },
    { command = "/staffchat",       help = "Envoyer un message au staff",                params = { { name = "message", help = "Message à envoyer" } } },
    { command = "/jailby",          help = "Jail par identifiant",                       params = { { name = "type", help = "license/rockstar/ip/discord" }, { name = "valeur", help = "Identifiant" }, { name = "temps", help = "Temps en minutes" }, { name = "raison", help = "Raison du jail" } } },
    { command = "/streamhack",      help = "Active/désactive le mode stream (mute les joueurs < 1h de jeu)", params = {} },
}

function SendStaffChatSuggestions(src)
    for _, suggestion in ipairs(staffChatSuggestions) do
        TriggerClientEvent('chat:addSuggestion', src, suggestion.command, suggestion.help, suggestion.params)
    end
end

function RemoveStaffChatSuggestions(src)
    for _, suggestion in ipairs(staffChatSuggestions) do
        TriggerClientEvent('chat:removeSuggestion', src, suggestion.command)
    end
end
