WolfAdmin.framework()
report_server = {}
lastTp = {}

-- ParislifeRP : joueur au hasard, jamais soi-même (ni le joueur qu'on surveille déjà)
function getRandomPlayer(exclude, exclude2)
    local list = {}
    for _, p in ipairs(GetPlayers()) do
        local id = tonumber(p)
        if id ~= tonumber(exclude) and id ~= tonumber(exclude2) then list[#list + 1] = p end
    end
    if #list > 0 then
        return list[math.random(1, #list)]
    end
    return nil
end

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:tpalearoire", function(source)
    if staffOnline[source] then
        local _src = source
        local playerPed = GetPlayerPed(_src)
        local randomPlayer = getRandomPlayer(_src)
        local randomPlayerPed = GetPlayerPed(randomPlayer)
        local randomPlayerCoords = GetEntityCoords(randomPlayerPed)

        SetEntityCoords(playerPed, randomPlayerCoords.x, randomPlayerCoords.y, randomPlayerCoords.z)
    end
end)

BanListWolf = {}
BanListWolfAdmin = {}

exports["wolf-admin"]:GetAllPlayer("getwolftable", function(source, data)
    if staffOnline[source] then
        local _src = source

        TriggerClientEvent("tien_ta_table", _src, jobLabel, jobName, jobGradeName, factionName,
            factionLabel, factionGradeName, report_server)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:tp", function(source, id)
    if staffOnline[source] then
        local src = source
        local position = vector4(GetEntityCoords(GetPlayerPed(id)), GetEntityHeading(GetPlayerPed(id)))
        TriggerClientEvent('WolfAdmin:tp', src, position)

        Citizen.SetTimeout(500, function()
            TriggerEvent("WolfAdmin:refreshConcealAfterTp", src)
        end)

        WolfAdmin.logs(WolfAdmin.Webhook["goto"],
            "" .. GetPlayerName(src) .. " (" .. src .. ") c'est tp sur " .. GetPlayerName(id) .. " (" .. id .. ")")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:tp-to-me", function(source, id)
    if staffOnline[source] then
        src = source
        local position = vector4(GetEntityCoords(GetPlayerPed(src)), GetEntityHeading(GetPlayerPed(src)))
        local _lastTp = vector4(GetEntityCoords(GetPlayerPed(id)), GetEntityHeading(GetPlayerPed(id)))
        TriggerClientEvent('WolfAdmin:tp', id, position)
        lastTp[id] = _lastTp
        WolfAdmin.logs(WolfAdmin.Webhook["bring"],
            "**" .. GetPlayerName(src) .. "** (" .. src .. ") a tp **" .. GetPlayerName(id) .. "** (" .. id ..
            ") sur lui")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:player:staff_mode", function(source, bool)
    if staffOnline[source] then
        local src = source
        local identifier = extrac(src)
        if identifier and player_data[identifier] then
            player_data[identifier].staff_mode = bool
        end
        TriggerClientEvent("WolfAdmin:player:staff_mode", src, bool)
        for sourceStaff, _ in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:player:staff_mode_update", sourceStaff, identifier, bool)
        end
        if bool == 1 then
            SendStaffChatSuggestions(src)
        else
            RemoveStaffChatSuggestions(src)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:tp-back", function(source, id)
    if staffOnline[source] then
        src = source
        if lastTp[id] ~= nil then
            TriggerClientEvent('WolfAdmin:tp', id, lastTp[id])
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', id, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], '~r~Erreur~s~: Aucun dernier tp trouvé', 'CHAR_PARISLIFE', 1)
        end
        WolfAdmin.logs(WolfAdmin.Webhook["bring-back"],
            "**" ..
            GetPlayerName(src) .. "** (" .. src .. ") a tp **" ..
            GetPlayerName(id) .. "** (" .. id .. ") a sa derniere position")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:kick", function(source, ID, reason)
    if staffOnline[source] then
        src = source
        gplayer = Splayer:get(src)
        if ID ~= nil then
            player = Splayer:get(ID)
            Splayer:addLog(ID, "kick", {
                date = os.date("%Y-%m-%d %H:%M:%S"),
                reason = reason,
                admin = gplayer.name,
            })
            WolfAdmin.kickPlayer(ID,
                reason ..
                " - Par: " .. gplayer.name .. " \nIf you think this is an error, please contact an administrator.")
            StaffStats_Increment(src, "kicks_given", player and player.name, reason) -- ParislifeRP : joueur visé + raison
            WolfAdmin.logs(WolfAdmin.Webhook["kick"],
                "**" ..
                GetPlayerName(src) ..
                "** (" .. src .. ") a kick **" .. GetPlayerName(ID) .. "** (" .. ID .. ") pour **" .. reason .. "**")
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

RegisterCommand("jail", function(source, args, rawCommand)
    local src = source

    if not (staffOnline[src] or src == 0) then
        print("[Ryze - Admin] - Une personne a essayé d'utiliser la commande /jail sans permission !")
        return
    end

    if not args or #args < 2 then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Usage: /jail [ID] [temps en minutes] [raison]")
        return
    end

    local targetID = tonumber(args[1])
    if not targetID then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~ID invalide !")
        return
    end

    local timer = tonumber(args[2])
    if not timer then
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], "Temps invalide !", 'CHAR_PARISLIFE', 1)
        return
    end

    local adminPlayer
    if src == 0 then
        adminPlayer = { name = "Console" }
    else
        adminPlayer = Splayer:get(src)
    end
    local targetPlayer = Splayer:get(targetID)
    local playerPed = GetPlayerPed(targetID)

    if not targetPlayer then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur non trouvé !")
        return
    end

    local reason = "Non défini"
    if #args >= 3 then
        reason = table.concat(args, " ", 3)
    end

    if timer > 240 then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Message Ryze: Ehhh non fils tu peut pas mettre plus 4h de jail !")
        return
    end

    local lisibleTemps = timer .. " minutes"
    local jailTimeSeconds = timer * 60
    local serverTime = os.time()

    Splayer:addLog(targetID, "jail", {
        date = os.date("%Y-%m-%d %H:%M:%S"),
        reason = reason,
        temps = lisibleTemps,
        admin = adminPlayer.name,
    })

    local adminName = (src == 0 and "Console" or GetPlayerName(src))

    targetPlayer.jail_start = serverTime
    targetPlayer.jail_remaining = jailTimeSeconds
    targetPlayer.reason = reason
    targetPlayer.jail_admin = adminPlayer.name or adminName
    targetPlayer.jail_admin_grade = WolfAdmin_GetStaffGradeLabel and WolfAdmin_GetStaffGradeLabel(src) or nil
    targetPlayer.jail_end = serverTime + jailTimeSeconds
    targetPlayer.jail = true
    Splayer:update(targetID, targetPlayer)

    TriggerClientEvent('WolfShield:showAdvancedNotification', targetID, Lang['title_adv_notif'],
        Lang['subtitle_adv_notif'],
        "Vous avez été mis en prison pour " .. lisibleTemps .. " par " .. adminPlayer.name .. "\nRaison: " .. reason,
        'CHAR_PARISLIFE', 1)

    if src ~= 0 then
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'],
            "Le joueur " ..
            GetPlayerName(targetID) .. " a été mis en prison pour " .. lisibleTemps .. "\nRaison: " .. reason,
            'CHAR_PARISLIFE', 1)
    end

    SetEntityCoords(playerPed, WolfAdmin.JailCoords.enter.x, WolfAdmin.JailCoords.enter.y, WolfAdmin.JailCoords.enter.z)
    TriggerClientEvent("WolfAdmin:TpPrison", targetID, jailTimeSeconds, WolfAdmin.JailCoords.enter, reason,
        targetPlayer.jail_end, serverTime, targetPlayer.jail_admin, targetPlayer.jail_admin_grade)

    StaffStats_Increment(src, "jails_given", targetPlayer and targetPlayer.name, tostring(reason or "") .. " (" .. tostring(lisibleTemps or "") .. ")") -- ParislifeRP

    if WolfAdmin.Webhook["jail"] then
        WolfAdmin.logs(WolfAdmin.Webhook["jail"],
            "**" .. adminName .. "** (" .. src .. ") a mis en prison **" .. GetPlayerName(targetID) ..
            "** (" .. targetID .. ") pour **" .. reason .. "** pendant **" .. timer .. " minutes**")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:ban", function(source, ID, reason, time)
    if staffOnline[source] then
        src = source
        gplayer = Splayer:get(src)
        if ID ~= nil then
            player = Splayer:get(ID)
            Splayer:addLog(ID, "ban", {
                date = os.date("%Y-%m-%d %H:%M:%S"),
                reason = reason,
                admin = gplayer.name,
                time = time,
            })
            -- Splayer:update(ID, player)
            WolfAdmin.logs(WolfAdmin.Webhook["ban"],
                "**" ..
                GetPlayerName(src) ..
                "** (" ..
                src .. ") a ban **" .. GetPlayerName(ID) ..
                "** (" .. ID .. ") pour **" .. reason .. "**" .. " pour **" .. time .. "**")
            kickandbanuser(reason, ID, time, gplayer.name)
            StaffStats_Increment(src, "bans_given", player and player.name, tostring(reason or "") .. " (" .. tostring(time or "") .. ")") -- ParislifeRP
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)


getidentifiers = function(player)
    local steamid = "Not Linked"
    local license = "Not Linked"
    local discord = "Not Linked"
    local xbl = "Not Linked"
    local liveid = "Not Linked"
    local ip = "Not Linked"

    for k, v in pairs(GetPlayerIdentifiers(player)) do
        if string.sub(v, 1, string.len("steam:")) == "steam:" then
            steamid = v
        elseif string.sub(v, 1, string.len("license:")) == "license:" then
            license = v
        elseif string.sub(v, 1, string.len("xbl:")) == "xbl:" then
            xbl = v
        elseif string.sub(v, 1, string.len("")) == "" then
            ip = string.sub(v, 4)
        elseif string.sub(v, 1, string.len("discord:")) == "discord:" then
            discordid = string.sub(v, 9)
            discord = "<@" .. discordid .. ">"
        elseif string.sub(v, 1, string.len("live:")) == "live:" then
            liveid = v
        end
    end

    return steamid, license, xbl, ip, discord, liveid
end

function getPlayerTokens(source)
    local srcTokens = {}
    for i = 0, GetNumPlayerTokens(source) - 1 do
        table.insert(srcTokens, GetPlayerToken(source, i))
    end
    return json.encode(srcTokens)
end

exports["wolf-admin"]:GetAllPlayer("ryze:freezePlayer", function(source, ID)
    if staffOnline[source] then
        TriggerClientEvent("ryze:freezePlayer", ID)
    end
end)


exports["wolf-admin"]:GetAllPlayer("WolfAdmin:message", function(source, ID, message)
    if staffOnline[source] then
        TriggerClientEvent('InteractSound_CL:PlayOnOne', ID, 'dm', 1.0)

        TriggerClientEvent(
            'WolfShield:showAdvancedNotification',
            ID,
            Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'],
            message,
            'CHAR_PARISLIFE',
            1
        )
    end
end)


local function handleSpectatePlayer(source, targetId)
    if staffOnline[source] then
        local src = source

        if type(targetId) ~= 'string' and type(targetId) ~= 'number' then
            return
        end
        targetId = tonumber(targetId)
        if not targetId or targetId == src then return end -- ParislifeRP : impossible de se surveiller soi-même

        local targetPed = GetPlayerPed(targetId)

        if not targetPed then
            return
        end

        local targetBucket = GetPlayerRoutingBucket(targetId)
        local srcBucket = GetPlayerRoutingBucket(src)
        local sourcePlayerStateBag = Player(src).state
        if srcBucket ~= targetBucket then
            if sourcePlayerStateBag.__spectateReturnBucket == nil then
                sourcePlayerStateBag.__spectateReturnBucket = srcBucket
            end
            SetPlayerRoutingBucket(src, targetBucket)
        end

        sourcePlayerStateBag.__spectateTarget = targetId
        TriggerClientEvent('ryze:spectate:start', src, targetId, GetEntityCoords(targetPed))
    end
end

exports["wolf-admin"]:GetAllPlayer("ryze:spectate", handleSpectatePlayer)


RegisterNetEvent("ryze:spectate:end")
AddEventHandler("ryze:spectate:end", function()
    if staffOnline[source] then
        local src = source
        local sourcePlayerStateBag = Player(src).state
        sourcePlayerStateBag.__spectateTarget = nil
        local prevRoutBucket = sourcePlayerStateBag.__spectateReturnBucket
        if prevRoutBucket then
            SetPlayerRoutingBucket(src, prevRoutBucket)
            sourcePlayerStateBag.__spectateReturnBucket = nil
        end
    end
end)



exports["wolf-admin"]:GetAllPlayer("WolfAdmin:setjob", function(source, ID, data)
    if staffOnline[source] then
        src = source
        if ID ~= nil then
            local xTarget = ESX.GetPlayerFromId(ID)
            if xTarget then
                xTarget.setJob(data[1], data[2])
                player_data[extrac(ID)].esx = getESXdata(ID)

                for k, v in pairs(staffOnline) do
                    TriggerClientEvent("WolfAdmin:player:job", k, player_data[extrac(ID)])
                end
                Splayer:save(extrac(ID))
            end
        else
            TriggerClientEvent('notification_adv_admin', src, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:setjob2", function(source, ID, data)
    if staffOnline[source] then
        src = source
        gplayer = Splayer:get(src)
        if ID ~= nil then
            local xTarget = ESX.GetPlayerFromId(ID)
            if xTarget then
                xTarget.setJob2(data[1], data[2])
                player_data[extrac(ID)].esx = getESXdata(ID)

                for k, v in pairs(staffOnline) do
                    TriggerClientEvent("WolfAdmin:player:job", k, player_data[extrac(ID)])
                end
            end
        else
            TriggerClientEvent('notification_adv_admin', src, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:setjobOffline", function(source, identifier, data)
    if staffOnline[source] then
        local newJob = data[1]
        local newJobGrade = tonumber(data[2])

        MySQL.update("UPDATE users SET job = @job, job_grade = @job_grade WHERE identifier = @identifier", {
            ['@job'] = tostring(newJob),
            ['@job_grade'] = newJobGrade,
            ['@identifier'] = tostring(identifier)
        }, function(rowsChanged)
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'],
                'Avertissement Staff', "Job du joueur mis à jour avec succès !", 'CHAR_PARISLIFE', 1)
        end)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:setjob2Offline", function(source, identifier, data)
    if staffOnline[source] then
        local newJob = data[1]
        local newJobGrade = tonumber(data[2])

        MySQL.update("UPDATE users SET job2 = @job2, job2_grade = @job2_grade WHERE identifier = @identifier", {
            ['@job2'] = tostring(newJob),
            ['@job2_grade'] = newJobGrade,
            ['@identifier'] = tostring(identifier)
        }, function(rowsChanged)
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'],
                'Avertissement Staff', "Job du joueur mis à jour avec succès !", 'CHAR_PARISLIFE', 1)
        end)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:giveargent", function(source, ID, nombre_de_tune)
    if staffOnline[source] and CanGive(source, "cash") then
        local _src = source
        local xPlayer = ESX.GetPlayerFromId(ID)
        if xPlayer then
            xPlayer.addMoney(nombre_de_tune)
            WolfAdmin.SecurityLog(WolfAdmin.Webhook["give_account_moeny"], "💵 Argent liquide donné", ID, source, {
                { ["name"] = "Montant", ["value"] = tostring(nombre_de_tune) .. " €", ["inline"] = true },
                { ["name"] = "Type", ["value"] = "Liquide", ["inline"] = true },
            })
            if _src == ID then
                TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['give_money_yourself'] .. nombre_de_tune .. Lang['give_money_yourself2'], 'CHAR_PARISLIFE', 1)
            else
                TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['give_money_player'] .. nombre_de_tune .. Lang['give_money_player2'], 'CHAR_PARISLIFE', 1)
                TriggerClientEvent('notification_adv_admin', src, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['send_give_money_player'] ..
                    nombre_de_tune .. Lang['send_give_money_player2'] .. GetPlayerName(ID), 'CHAR_PARISLIFE', 1)
            end
        else
            TriggerClientEvent('WolfAdmin:notify', _src, "~r~Joueur invalide !")
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:giveargentbank", function(source, ID, nombre_de_tune)
    if staffOnline[source] and CanGive(source, "bank") then
        local _src = source
        local xPlayer = ESX.GetPlayerFromId(ID)
        if xPlayer then
            xPlayer.addAccountMoney("bank", nombre_de_tune)
            WolfAdmin.SecurityLog(WolfAdmin.Webhook["give_account_moeny"], "🏦 Argent en banque donné", ID, source, {
                { ["name"] = "Montant", ["value"] = tostring(nombre_de_tune) .. " €", ["inline"] = true },
                { ["name"] = "Type", ["value"] = "Banque", ["inline"] = true },
            })
            if _src == ID then
                TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['give_moneybank_yourself'] .. nombre_de_tune .. Lang['give_moneybank_yourself2'],
                    'CHAR_PARISLIFE', 1)
            else
                TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['give_moneybank_player'] .. nombre_de_tune .. Lang['give_moneybank_player2'], 'CHAR_PARISLIFE',
                    1)
                TriggerClientEvent('notification_adv_admin', src, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                    Lang['send_give_moneybank_player'] ..
                    nombre_de_tune .. Lang['send_give_moneybank_player2'] .. GetPlayerName(ID), 'CHAR_PARISLIFE', 1)
            end
        else
            TriggerClientEvent('WolfAdmin:notify', _src, "~r~Joueur invalide !")
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:giveargentsale",
    function(source, ID, nombre_de_tune_sale)
        if staffOnline[source] and CanGive(source, "dirty") then
            local _src = source
            local xPlayer = ESX.GetPlayerFromId(ID)
            if xPlayer then
                xPlayer.addAccountMoney("black_money", nombre_de_tune_sale)
                -- ParislifeRP : l'argent sale n'était pas loggé
                WolfAdmin.SecurityLog(WolfAdmin.Webhook["give_account_moeny"], "🧾 Argent sale donné", ID, source, {
                    { ["name"] = "Montant", ["value"] = tostring(nombre_de_tune_sale) .. " €", ["inline"] = true },
                    { ["name"] = "Type", ["value"] = "Argent sale", ["inline"] = true },
                })
                print(("[WolfAdmin - Give argent sale] %s (ID:%s) → %s € à l'ID %s"):format(GetPlayerName(source) or "?", source, tostring(nombre_de_tune_sale), tostring(ID)))
                if _src == ID then
                    TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                        Lang['give_moneyblackmoney_yourself'] .. nombre_de_tune_sale .. Lang['give_moneybank_yourself2'],
                        'CHAR_PARISLIFE', 1)
                else
                    TriggerClientEvent('notification_adv_admin', ID, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                        Lang['give_moneyblackmoney_player'] .. nombre_de_tune_sale .. Lang['give_moneybank_player2'],
                        'CHAR_PARISLIFE', 1)
                    TriggerClientEvent('notification_adv_admin', src, Lang['title_adv_notif'], Lang
                        ['subtitle_adv_notif'],
                        Lang['send_give_moneyblackmoney_player'] ..
                        nombre_de_tune_sale .. Lang['send_give_moneybank_player2'] .. GetPlayerName(ID), 'CHAR_PARISLIFE',
                        1)
                end
            else
                TriggerClientEvent('WolfAdmin:notify', _src, "~r~Joueur invalide !")
            end
        end
    end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:revive", function(source, ID)
    if staffOnline[source] then
        src = source
        if ID ~= nil then
            WolfAdmin.revivePlayer(ID)
            WolfAdmin.logs(WolfAdmin.Webhook["revive"],
                "**" .. GetPlayerName(src) .. "** (" .. src .. ") a revive **" .. GetPlayerName(ID) .. "** (" .. ID ..
                ")")
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:reviveNoCrutch", function(source, ID)
    if staffOnline[source] then
        local src = source
        if ID ~= nil then
            WolfAdmin.revivePlayerNoCrutch(ID)
            WolfAdmin.logs(WolfAdmin.Webhook["revive"],
                "**" .. GetPlayerName(src) .. "** (" .. src .. ") a revive **" .. GetPlayerName(ID) .. "** (" .. ID ..
                ") **sans béquilles** (cheater/freekill)")
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:heal", function(source, ID)
    if staffOnline[source] then
        src = source
        if ID ~= nil then
            TriggerClientEvent('esx_status:set', ID, 'hunger', 1000000)
            TriggerClientEvent('esx_status:set', ID, 'thirst', 1000000)
            TriggerClientEvent("ryze:healPlayer", ID)
            WolfAdmin.logs(WolfAdmin.Webhook["revive"],
                "**" .. GetPlayerName(src) .. "** (" .. src .. ") a heal **" .. GetPlayerName(ID) .. "** (" .. ID .. ")")
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

local pendingScreenshots = {}

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:screenshot", function(source, ID)
    if staffOnline[source] then
        local src = source
        local targetSrc = tonumber(ID)
        if not targetSrc or not GetPlayerName(targetSrc) then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur introuvable.")
            return
        end

        TriggerClientEvent('WolfAdmin:notify', src, "~o~Capture d'écran en cours...")
        pendingScreenshots[targetSrc] = src
        TriggerClientEvent("WolfAdmin:screenshot:take", targetSrc, WolfAdmin.screenshot .. "?wait=true")
    end
end)

RegisterNetEvent("WolfAdmin:screenshot:result")
AddEventHandler("WolfAdmin:screenshot:result", function(responseText)
    local targetSrc = source
    local staffSrc = pendingScreenshots[targetSrc]
    if not staffSrc then return end
    pendingScreenshots[targetSrc] = nil

    if not responseText or responseText == "" then
        TriggerClientEvent('WolfAdmin:notify', staffSrc, "~r~Erreur: réponse vide.")
        return
    end

    local adminName = GetPlayerName(staffSrc) or "Staff"
    local targetName = GetPlayerName(targetSrc) or "Inconnu"

    local screenshotUrl = nil
    local ok, resp = pcall(json.decode, responseText)
    if ok and resp then
        if resp.attachments and resp.attachments[1] then
            screenshotUrl = resp.attachments[1].url
        end
    end

    if not screenshotUrl then
        TriggerClientEvent('WolfAdmin:notify', staffSrc, "~o~Screenshot envoyé mais URL non récupérée.")
        return
    end

    local webhook = WolfAdmin.screenshot
    local embedData = json.encode({
        username = "Wolf Admin",
        embeds = { {
            color = 3447003,
            title = "📸 Screenshot",
            fields = {
                { name = "Joueur", value = targetName .. " (ID: " .. targetSrc .. ")", inline = true },
                { name = "Staff",  value = adminName .. " (ID: " .. staffSrc .. ")",   inline = true },
                { name = "Date",   value = os.date("%d/%m/%Y à %H:%M:%S"),             inline = false },
            },
            image = { url = screenshotUrl },
            footer = { text = "Wolf Admin - Screenshot System" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        } }
    })

    PerformHttpRequest(webhook, function() end, 'POST', embedData, {
        ['Content-Type'] = 'application/json'
    })

    Splayer:addLog(targetSrc, "screenshot", {
        date = os.date("%Y-%m-%d %H:%M:%S"),
        screenshot = screenshotUrl,
        admin = adminName,
    })

    TriggerClientEvent('WolfAdmin:uploadscreen:send', staffSrc, screenshotUrl)
    TriggerClientEvent('WolfAdmin:notify', staffSrc,
        "~g~Screenshot pris avec succès ! (" .. targetName .. ")")
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:video", function(source, ID, seconde)
    if staffOnline[source] then
        TriggerClientEvent('WolfAdmin:notify', source, "~r~La capture vidéo n'est pas disponible.")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin::uploadscreen", function(source, screenshot, ID)
    if staffOnline[source] then
        src = source
        id = ID
        player = Splayer:get(src)
        Splayer:addLog(src, "screenshot", {
            date = os.date("%Y-%m-%d %H:%M:%S"),
            screenshot = screenshot,
        })
        -- Splayer:update(src, player)
        TriggerClientEvent('WolfAdmin:uploadscreen:send', id, screenshot)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin::uploadvideo", function(source, video, ID)
    if staffOnline[source] then
        id = ID
        TriggerClientEvent('WolfAdmin:uploadvideo:send', id, video)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:add-note", function(source, ID, note)
    if staffOnline[source] then
        src = source
        if ID ~= nil then
            player = Splayer:get(ID)
            Splayer:addLog(ID, "note", {
                date = os.date("%Y-%m-%d %H:%M:%S"),
                note = note,
            })
            -- Splayer:update(ID, player)
            WolfAdmin.logs(WolfAdmin.Webhook["note"],
                "**" .. GetPlayerName(src) ..
                "** (" .. src .. ") a ajouter une note a **" .. GetPlayerName(ID) .. "** (" .. ID .. ")")
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:TpConfig", function(source, playerSource, vecccc)
    local src = source
    if player_data[extrac(src)].group ~= "user" then
        local playerPed = GetPlayerPed(playerSource)
        local coords = vecccc
        SetEntityCoords(playerPed, coords.x, coords.y, coords.z)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:TpPlayer", function(source, vecccc)
    local src = source
    if player_data[extrac(src)].group ~= "user" then
        local playerPed = GetPlayerPed(src)
        local coords = vecccc
        SetEntityCoords(playerPed, coords.x, coords.y, coords.z)
    end
end)


exports["wolf-admin"]:GetAllPlayer("WolfAdmin:warn", function(source, ID, raison)
    if staffOnline[source] then
        src = source
        if ID ~= nil then
            player = Splayer:get(ID)
            Splayer:addLog(ID, "warn", {
                date = os.date("%Y-%m-%d %H:%M:%S"),
                raison = raison,
            })
            -- Splayer:update(ID, player)
            WolfAdmin.logs(WolfAdmin.Webhook["warn"],
                "**" ..
                GetPlayerName(src) ..
                "** (" .. src .. ") a warn **" .. GetPlayerName(ID) .. "** (" .. ID .. ") pour **" .. raison .. "**")
            TriggerClientEvent('WolfShield:showAdvancedNotification', ID, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['warn_player'] .. raison, 'CHAR_PARISLIFE', 1)
        else
            TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['error_no_id_found'], 'CHAR_PARISLIFE', 1)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:setrole", function(source, ID, grade)
    if staffOnline[source] then
        if Sperm_data[grade] == nil then
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], "Ce role n'existe pas", 'CHAR_PARISLIFE', 1)
            return
        end
        if ID ~= nil and grade ~= nil then
            local player = Splayer:get(ID)
            if not player then return end
            -- ParislifeRP : les changements de rang se font UNIQUEMENT depuis le dashboard staff (menu staff > TAZE)
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], '~r~Les changements de rang se font uniquement depuis le dashboard staff (menu staff > TAZE).', 'CHAR_PARISLIFE', 1)
            do return end
            player.group = grade
            print("role attribué !")
            Splayer:update(ID, player)
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], "Role attribué !", 'CHAR_PARISLIFE', 1)
            TriggerClientEvent("WolfShield:RefreshGrade", ID)
            return
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:deleteVeh", function(source, veh, id)
    if staffOnline[source] then
        local src = source
        WolfAdmin.remvoeOwnedVeh(veh)
        WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
            "**" .. GetPlayerName(src) .. "** (" .. src .. ") a delete le vehicule **" .. veh .. "**")

        player = player_data[id]
        player_veh = player_data[id].esx.veh
        for k, v in pairs(player_veh) do
            if v.plate == veh then
                table.remove(player_veh, k)
                player_data[id].esx.veh = player_veh
                for sourceStaff, value in pairs(staffOnline) do
                    TriggerClientEvent("WolfAdmin:player:update", sourceStaff, id, player_data[id])
                end
                Splayer:save(id)
                break
            end
        end
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], Lang['vehcle_deleted'], 'CHAR_PARISLIFE', 1)
    end
end)

-- ParislifeRP : wype fiable
--  * l'argent est relevé AVANT l'expulsion (avant, le log utilisait un xPlayer inexistant et plantait)
--  * on attend que les sauvegardes de déconnexion (ESX, inventaire...) soient passées,
--    PUIS on efface : rien ne peut réécrire l'ancien personnage après le wype
local WIPE_DELAY = 3000 -- ms entre l'expulsion et l'effacement

local function WipeLog(src, name, identifier, cash, bank)
    WolfAdmin.logs("https://discord.com/api/webhooks/1506013423220297892/LgtzpM87Fpt5I6DjQd6U1ehCGXpLx5-ytGmK6XpYm1RoXLGCRJz_VIEOjFh4dWo1WYmQ",
        "Nouvelle personne Wipe",
        ("**Joueur:** %s (%s) \n**Argent liquide**: %s \n**Argent banque**: %s\n**Staff:** %s (%s)"):format(
            tostring(name), tostring(identifier), tostring(cash), tostring(bank),
            src == 0 and "Console" or (GetPlayerName(src) or "?"), tostring(src)),
        32768)
end

local function DoWipe(staffSrc, xTarget, identifier)
    local name, cash, bank = "?", "?", "?"
    if xTarget then
        name = xTarget.getName()
        cash = xTarget.getMoney()
        local acc = xTarget.getAccount('bank')
        bank = acc and acc.money or "?"
        identifier = identifier or xTarget.identifier
        DropPlayer(xTarget.source, "Wipe en cours...")
    end
    if not identifier then return end
    SetTimeout(xTarget and WIPE_DELAY or 0, function()
        WolfAdmin.Wipe(identifier)
        WipeLog(staffSrc, name, identifier, cash, bank)
    end)
end

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:wipe", function(source, identifier, ID)
    if staffOnline[source] then
        local xTarget = ID and ESX.GetPlayerFromId(ID) or nil
        if xTarget and identifier and xTarget.identifier ~= identifier then xTarget = nil end
        DoWipe(source, xTarget, identifier)
    end
end)

RegisterCommand("wipe", function(source, args, rawCommand)
    if source == 0 then
        local id = args[1]
        local xPlayer = ESX.GetPlayerFromId(id)
        if xPlayer then
            DoWipe(0, xPlayer, xPlayer.identifier)
        else
            print("[Ryze Wipe] - Joueur introuvable !")
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:changecoordsof", function(source, id, coords)
    if staffOnline[source] then
        local src = source
        WolfAdmin.setNewCoordsOff(id, coords)
        WolfAdmin.logs(WolfAdmin.Webhook["set_new_coords"],
            "Set New Coords",
            "**Player:** " .. id .. "\n**Coords:** " .. coords,
            16711680)
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], Lang['old_coords_replace'], 'CHAR_PARISLIFE', 1)
    end
end)

exports["wolf-admin"]:GetAllPlayer("Wolf-Shield-On-Top:staffToNetwork",
    function(source, netid, action)
        if staffOnline[source] then
            src = source
            TriggerClientEvent("veh_action_response", -1, action, netid)
        end
    end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:deleteObject", function(source, netId)
    if staffOnline[source] then
        local found = false
        local entity = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(entity) then
            DeleteEntity(entity)
            found = true
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("Wolf-Shield-On-Top:tpPlayer1", function(source, target)
    if staffOnline[source] then
        src = source
        TriggerClientEvent("XTelFou_tpPlayer_sync", target, src)
    end
end)

exports["wolf-admin"]:GetAllPlayer("Wolf-Shield-On-Top:callbacktp",
    function(source, coords, target)
        if target == -1 then
            DropPlayer(target, "Vous avez été kick pour utilisation de cheat")
        end
        if staffOnline[source] then
            TriggerClientEvent("Wolf-Shield-On-Top:tp", tonumber(target), coords)
        end
    end)


RegisterCommand("report", function(src, args)
    local message = table.concat(args, " ")
    if #message < 3 then
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], Lang['msg_short'], 'CHAR_PARISLIFE', 1)
        return
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    local identifier = xPlayer.identifier
    local playerName = GetPlayerName(src)
    local reportDate = os.date("%d/%m/%Y %X")

    if not identifier then
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], "Identifier not found", 'CHAR_PARISLIFE', 1)
        return
    end

    if report_server[identifier] then
        TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], Lang['you_have_already_report'], 'CHAR_PARISLIFE', 1)
        return
    end

    local playersProximity = ""
    local playersInArea = ESX.OneSync.GetPlayersInArea(src, 10.0, false)

    for i = 1, math.min(5, #playersInArea) do
        playersProximity = playersProximity .. " | Id: " .. tostring(playersInArea[i].id)
    end

    report_server[identifier] = {
        id = src,
        name = playerName,
        raison = message,
        IsTaken = false,
        TakenBy = nil,
        date = reportDate,
        timestamp = os.time(),
        identifier = identifier,
        playersProximity = playersProximity
    }

    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:report", sourceStaff, report_server)
    end
    TriggerEvent('prlf_staffdash:changed', 'staff') -- TAZE : nouveau report en attente

    -- (son « report » .ogg retiré)

    WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
        "**Nouveau report**",
        "Information du report:\n- Id Report/Joueur: " ..
        src ..
        "\n- Raison: " ..
        message ..
        "\n- Joueur: " ..
        playerName .. "\n- Date: " .. reportDate .. "\n- Identifier: " .. identifier ..
        "\n- Proximité: " .. playersProximity, 3447003)

    TriggerClientEvent('WolfShield:showAdvancedNotification', src, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
        Lang['report_send'], 'CHAR_PARISLIFE', 1)
end, false)



exports["wolf-admin"]:GetAllPlayer("WolfAdmin:report:remove", function(source, identifier)
    if report_server[identifier] then
        WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
            "**Report supprimé par " .. GetPlayerName(source) .. "**",
            "Information du report\n- Id Report/Joueur: " ..
            (report_server[identifier].id or "?") ..
            "\n- Raison: " .. report_server[identifier].raison .. "\n- Joueur: " .. report_server[identifier].name,
            15548997)

        local closedReport = report_server[identifier]
        if StaffDash_ReportClosed then StaffDash_ReportClosed(source, closedReport) end -- ParislifeRP : dashboard staff
        report_server[identifier] = nil

        -- Demande d'avis au joueur (étoiles sur 5)
        ReportRating_Request(closedReport, source)

        for sourceStaff, value in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:report:remove", sourceStaff, report_server)
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:report:take", function(source, identifier)
    if report_server[identifier] then
        if report_server[identifier].IsTaken then
            return
        end

        local src                         = source
        local TakenBy                     = GetPlayerName(src)

        report_server[identifier].IsTaken = true
        report_server[identifier].TakenBy = TakenBy
        ReportRating_SetTaker(report_server[identifier], src)

        WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
            "**Report pris en charge par: " .. GetPlayerName(src) .. "**",
            "Information du report:\n- Id Report/Joueur: " .. (report_server[identifier].id or "?") ..
            "\n- Raison: " .. report_server[identifier].raison ..
            "\n- Joueur: " .. report_server[identifier].name, 5763719)

        for sourceStaff, value in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:report:take", sourceStaff, identifier, TakenBy, report_server[identifier].name)
        end

        StaffStats_Increment(source, "reports_taken")
        if StaffDash_ReportTaken then StaffDash_ReportTaken(src, report_server[identifier]) end -- ParislifeRP : dashboard staff

        local xTarget = ESX.GetPlayerFromIdentifier(identifier)
        if xTarget then
            TriggerClientEvent('InteractSound_CL:PlayOnOne', xTarget.source, 'take', 1.0)

            TriggerClientEvent('WolfShield:showAdvancedNotification', xTarget.source, Lang['title_adv_notif'],
                Lang['subtitle_adv_notif'], Lang['report_take_by_staff'], 'CHAR_PARISLIFE', 1)
        end
    else
        TriggerClientEvent('WolfAdmin:notify', source, "~r~Le report à été supprimé !")
    end
end)


RegisterCommand("setpermission", function(s, a)
    if s ~= 0 then
        return
    end
    local src = tonumber(a[1])
    local role = a[2]
    if Sperm_data[role] == nil then
        print("^0[^1Wolf-Admin^0]: Permission ^1" .. role .. "^0 not found.")
        return
    end
    if src ~= nil and role ~= nil then
        local player = Splayer:get(src)
        player.group = role
        Splayer:update(src, player)
        print("^0[^1Wolf-Admin^0]: Permission added ^1" .. role .. "^0 to ^1" .. GetPlayerName(src) .. "^0.")
        TriggerClientEvent("WolfShield:RefreshGrade", src)
        return
    end
end)

exports["wolf-admin"]:GetAllPlayer("ryzeAdmin:spectateRandom", function(source)
    if staffOnline[source] then
        local randomPlayer = getRandomPlayer(source, Player(source).state.__spectateTarget)
        if not randomPlayer then
            TriggerClientEvent('WolfShield:showAdvancedNotification', source, Lang['title_adv_notif'], Lang['subtitle_adv_notif'],
                "~r~Aucun autre joueur à surveiller.", 'CHAR_PARISLIFE', 1)
            return
        end
        handleSpectatePlayer(source, randomPlayer)
    end
end)


ESX.RegisterServerCallback('ryze:getjobsPlayer', function(src, cb)
    if not staffOnline[src] and not isStaff(src) then
        return cb({})
    end

    local result = {}
    local allJobs = {}

    if ESX.GetJobs then
        allJobs = ESX.GetJobs()
    elseif ESX.Shared and ESX.Shared.Jobs then
        allJobs = ESX.Shared.Jobs
    elseif ESX.Jobs then
        allJobs = ESX.Jobs
    end

    local jobNames = {}
    for jobName, jobData in pairs(allJobs) do
        if jobName ~= 'unemployed' then
            table.insert(jobNames, jobName)
        end
        result[jobName] = {
            name = jobName,
            label = jobData.label or jobName,
            grades = {},
            players = {}
        }

        if jobData.grades then
            for gradeId, gradeData in pairs(jobData.grades) do
                result[jobName].grades[tonumber(gradeId)] = {
                    name  = gradeData.name,
                    label = gradeData.label,
                    grade = gradeData.grade or tonumber(gradeId)
                }
            end
        end
    end

    if #jobNames == 0 then
        return cb(result)
    end

    local onlineByIdentifier = {}

    local xPlayers = {}
    if ESX.GetExtendedPlayers then
        xPlayers = ESX.GetExtendedPlayers()
    else
        local sources = ESX.GetPlayers()
        for _, playerId in ipairs(sources) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if xPlayer then
                table.insert(xPlayers, xPlayer)
            end
        end
    end

    for _, xPlayer in pairs(xPlayers) do
        local identifier = xPlayer.identifier
        if identifier then
            onlineByIdentifier[identifier] = xPlayer
        end
    end

    local placeholders = {}
    for i = 1, #jobNames do
        placeholders[i] = '?'
    end
    local inClause = table.concat(placeholders, ', ')
    local query = ("SELECT identifier, firstname, lastname, job, job_grade FROM users WHERE job IN (%s)"):format(inClause)

    MySQL.Async.fetchAll(query, jobNames, function(rows)
        for _, row in ipairs(rows) do
            local jobName = row.job

            if jobName and jobName ~= '' and result[jobName] then
                local jobData = result[jobName]

                local fullName
                if row.firstname and row.lastname and row.firstname ~= '' and row.lastname ~= '' then
                    fullName = ("%s %s"):format(row.firstname, row.lastname)
                elseif row.name and row.name ~= '' then
                    fullName = row.name
                else
                    fullName = row.identifier
                end

                local xPlayer = onlineByIdentifier[row.identifier]
                local isOnline = xPlayer ~= nil

                local gradeLabel = tostring(row.job_grade)
                if jobData.grades and jobData.grades[tonumber(row.job_grade)] then
                    gradeLabel = jobData.grades[tonumber(row.job_grade)].label or gradeLabel
                end

                table.insert(jobData.players, {
                    identifier  = row.identifier,
                    name        = fullName,
                    job         = jobName,
                    job_label   = jobData.label or jobName,
                    grade       = tonumber(row.job_grade) or 0,
                    grade_label = gradeLabel,

                    isOnline    = isOnline,
                    source      = isOnline and xPlayer.source or nil
                })
            end
        end

        cb(result)
    end)
end)



local DEFAULT_UNEMPLOYED_JOB   = 'unemployed'
local DEFAULT_UNEMPLOYED_GRADE = 0

local function IsAllowed(xPlayer)
    if not xPlayer then return false end
    local src = xPlayer.source
    if staffOnline[src] or isStaff(src) then
        return true
    end
    return false
end

RegisterNetEvent('ryze:firePlayerFromJob', function(targetSrc, jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then
        if xAdmin then
            TriggerClientEvent('WolfAdmin:notify', xAdmin.source, "~r~Vous n'avez pas la permission.")
        end
        return
    end

    if not targetSrc or not jobName then return end

    local xTarget = ESX.GetPlayerFromId(targetSrc)
    if not xTarget then
        if xAdmin then
            TriggerClientEvent('WolfAdmin:notify', xAdmin.source, "~r~Le joueur n'est plus en ligne.")
        end
        return
    end

    local job = xTarget.getJob()
    if not job or job.name ~= jobName then
        if xAdmin then
            TriggerClientEvent('WolfAdmin:notify', xAdmin.source, "~r~Ce joueur n'a pas ce métier.")
        end
        return
    end

    xTarget.setJob(DEFAULT_UNEMPLOYED_JOB, DEFAULT_UNEMPLOYED_GRADE)

    TriggerClientEvent('WolfAdmin:notify', xTarget.source,
        ("~r~Vous avez été viré de ~w~%s~r~."):format(job.label or job.name))

    TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
        ("~g~Vous avez viré ~w~%s ~g~de ~w~%s~g~."):format(
            xTarget.getName() or GetPlayerName(xTarget.source),
            job.label or job.name
        ))
end)

RegisterNetEvent('ryze:fireOfflinePlayerFromJob', function(identifier, jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then
        if xAdmin then
            TriggerClientEvent('WolfAdmin:notify', xAdmin.source, "~r~Vous n'avez pas la permission.")
        end
        return
    end

    if not identifier or not jobName then return end

    local xTargetOnline = ESX.GetPlayerFromIdentifier(identifier)
    if xTargetOnline then
        local job = xTargetOnline.getJob()
        if job and job.name == jobName then
            xTargetOnline.setJob(DEFAULT_UNEMPLOYED_JOB, DEFAULT_UNEMPLOYED_GRADE)

            TriggerClientEvent('WolfAdmin:notify', xTargetOnline.source,
                ("~r~Vous avez été viré de ~w~%s~r~."):format(job.label or job.name))
        end

        TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
            "~g~Le joueur était en ligne, il a été viré en live.")
        return
    end

    MySQL.Async.execute(
        'UPDATE users SET job = @job, job_grade = @grade WHERE identifier = @identifier AND job = @jobName',
        {
            ['@job']        = DEFAULT_UNEMPLOYED_JOB,
            ['@grade']      = DEFAULT_UNEMPLOYED_GRADE,
            ['@identifier'] = identifier,
            ['@jobName']    = jobName
        },
        function(affectedRows)
            if xAdmin then
                if affectedRows > 0 then
                    TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
                        "~g~Le joueur hors ligne a été viré du métier.")
                else
                    TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
                        "~r~Aucun joueur hors ligne trouvé avec ce métier / cet identifier.")
                end
            end
        end
    )
end)

RegisterNetEvent('ryze:clearJob', function(jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then
        if xAdmin then
            TriggerClientEvent('WolfAdmin:notify', xAdmin.source, "~r~Vous n'avez pas la permission.")
        end
        return
    end

    if not jobName or jobName == '' then return end

    local xPlayers = {}
    if ESX.GetExtendedPlayers then
        xPlayers = ESX.GetExtendedPlayers()
    else
        local sources = ESX.GetPlayers()
        for _, id in ipairs(sources) do
            local xP = ESX.GetPlayerFromId(id)
            if xP then table.insert(xPlayers, xP) end
        end
    end

    for _, xPlayer in pairs(xPlayers) do
        local job = xPlayer.getJob()
        if job and job.name == jobName then
            xPlayer.setJob(DEFAULT_UNEMPLOYED_JOB, DEFAULT_UNEMPLOYED_GRADE)
            TriggerClientEvent('WolfAdmin:notify', xPlayer.source,
                ("~r~Votre métier ~w~%s~r~ a été clear."):format(job.label or job.name))
        end
    end

    MySQL.Async.execute(
        'UPDATE users SET job = @job, job_grade = @grade WHERE job = @jobName',
        {
            ['@job']     = DEFAULT_UNEMPLOYED_JOB,
            ['@grade']   = DEFAULT_UNEMPLOYED_GRADE,
            ['@jobName'] = jobName
        },
        function(affectedRows)
            if xAdmin then
                TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
                    ("~g~Job ~w~%s~g~ clear. Joueurs affectés (offline DB): ~w~%d~g~.")
                    :format(jobName, affectedRows))
            end
        end
    )
end)


ESX.RegisterServerCallback('ryze:getjobs2Player', function(src, cb)
    if not staffOnline[src] and not isStaff(src) then
        return cb({})
    end

    local result = {}
    local allJobs2 = {}

    if ESX.GetJobs2 then
        allJobs2 = ESX.GetJobs2()
    end

    if not next(allJobs2) then
        local dbJobs2 = MySQL.Sync.fetchAll('SELECT * FROM jobs2', {})
        for _, row in ipairs(dbJobs2) do
            allJobs2[row.name] = { name = row.name, label = row.label, grades = {} }
        end
        local dbGrades2 = MySQL.Sync.fetchAll('SELECT * FROM job2_grades', {})
        for _, row in ipairs(dbGrades2) do
            local jName = row.job2_name
            if allJobs2[jName] then
                allJobs2[jName].grades = allJobs2[jName].grades or {}
                allJobs2[jName].grades[tonumber(row.grade)] = {
                    name = row.name or row.label,
                    label = row.label,
                    grade = tonumber(row.grade)
                }
            end
        end
    end

    local job2Names = {}
    for jobName, jobData in pairs(allJobs2) do
        if jobName ~= 'unemployed' then
            table.insert(job2Names, jobName)
        end
        result[jobName] = {
            name = jobName,
            label = jobData.label or jobName,
            grades = jobData.grades or {},
            players = {}
        }
    end

    if #job2Names == 0 then
        return cb(result)
    end

    local onlineByIdentifier = {}
    local xPlayers = {}
    if ESX.GetExtendedPlayers then
        xPlayers = ESX.GetExtendedPlayers()
    else
        local sources = ESX.GetPlayers()
        for _, playerId in ipairs(sources) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if xPlayer then table.insert(xPlayers, xPlayer) end
        end
    end
    for _, xPlayer in pairs(xPlayers) do
        if xPlayer.identifier then
            onlineByIdentifier[xPlayer.identifier] = xPlayer
        end
    end

    local placeholders = {}
    for i = 1, #job2Names do
        placeholders[i] = '?'
    end
    local inClause = table.concat(placeholders, ', ')
    local query = ("SELECT identifier, firstname, lastname, job2, job2_grade FROM users WHERE job2 IN (%s)"):format(inClause)

    MySQL.Async.fetchAll(query, job2Names, function(rows)
        for _, row in ipairs(rows) do
            local jobName = row.job2
            if jobName and jobName ~= '' and result[jobName] then
                local jobData = result[jobName]
                local fullName
                if row.firstname and row.lastname and row.firstname ~= '' and row.lastname ~= '' then
                    fullName = ("%s %s"):format(row.firstname, row.lastname)
                else
                    fullName = row.identifier
                end
                local xPlayer = onlineByIdentifier[row.identifier]
                local isOnline = xPlayer ~= nil
                local gradeLabel = tostring(row.job2_grade)
                if jobData.grades and jobData.grades[tonumber(row.job2_grade)] then
                    gradeLabel = jobData.grades[tonumber(row.job2_grade)].label or gradeLabel
                end
                table.insert(jobData.players, {
                    identifier = row.identifier,
                    name = fullName,
                    job = jobName,
                    job_label = jobData.label or jobName,
                    grade = tonumber(row.job2_grade) or 0,
                    grade_label = gradeLabel,
                    isOnline = isOnline,
                    source = isOnline and xPlayer.source or nil
                })
            end
        end
        cb(result)
    end)
end)

RegisterNetEvent('ryze:firePlayerFromJob2', function(targetSrc, jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then return end
    if not targetSrc or not jobName then return end
    local xTarget = ESX.GetPlayerFromId(targetSrc)
    if not xTarget then return end
    local job2 = xTarget.getJob2 and xTarget.getJob2()
    if not job2 or job2.name ~= jobName then return end
    xTarget.setJob2(DEFAULT_UNEMPLOYED_JOB, DEFAULT_UNEMPLOYED_GRADE)
    TriggerClientEvent('WolfAdmin:notify', xTarget.source,
        ("~r~Vous avez été viré du groupe ~w~%s~r~."):format(job2.label or job2.name))
    TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
        ("~g~Joueur viré du groupe ~w~%s~g~."):format(job2.label or job2.name))
end)

RegisterNetEvent('ryze:fireOfflinePlayerFromJob2', function(identifier, jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then return end
    if not identifier or not jobName then return end
    MySQL.Async.execute(
        'UPDATE users SET job2 = @job2, job2_grade = @grade WHERE identifier = @identifier AND job2 = @jobName',
        {
            ['@job2'] = DEFAULT_UNEMPLOYED_JOB,
            ['@grade'] = DEFAULT_UNEMPLOYED_GRADE,
            ['@identifier'] = identifier,
            ['@jobName'] = jobName
        },
        function(affectedRows)
            if xAdmin then
                TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
                    affectedRows > 0 and "~g~Joueur hors ligne viré du groupe." or "~r~Aucun joueur trouvé.")
            end
        end
    )
end)

RegisterNetEvent('ryze:clearJob2', function(jobName)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not IsAllowed(xAdmin) then return end
    if not jobName or jobName == '' then return end
    local xPlayers = ESX.GetExtendedPlayers and ESX.GetExtendedPlayers() or {}
    for _, xPlayer in pairs(xPlayers) do
        local job2 = xPlayer.getJob2 and xPlayer.getJob2()
        if job2 and job2.name == jobName then
            xPlayer.setJob2(DEFAULT_UNEMPLOYED_JOB, DEFAULT_UNEMPLOYED_GRADE)
            TriggerClientEvent('WolfAdmin:notify', xPlayer.source,
                ("~r~Votre groupe ~w~%s~r~ a été clear."):format(job2.label or job2.name))
        end
    end
    MySQL.Async.execute(
        'UPDATE users SET job2 = @job2, job2_grade = @grade WHERE job2 = @jobName',
        { ['@job2'] = DEFAULT_UNEMPLOYED_JOB, ['@grade'] = DEFAULT_UNEMPLOYED_GRADE, ['@jobName'] = jobName },
        function(affectedRows)
            if xAdmin then
                TriggerClientEvent('WolfAdmin:notify', xAdmin.source,
                    ("~g~Groupe ~w~%s~g~ clear. Joueurs affectés (offline DB): ~w~%d~g~."):format(jobName, affectedRows))
            end
        end
    )
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:report:takeAndBring", function(source, identifier)
    if not staffOnline[source] then return end
    local src = source

    if not report_server[identifier] then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Le report a été supprimé !")
        return
    end

    if report_server[identifier].IsTaken then return end

    local TakenBy = GetPlayerName(src)
    report_server[identifier].IsTaken = true
    report_server[identifier].TakenBy = TakenBy
    ReportRating_SetTaker(report_server[identifier], src)

    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then
        local targetSrc = xTarget.source
        local targetPed = GetPlayerPed(targetSrc)

        lastTp[targetSrc] = vector4(GetEntityCoords(targetPed), GetEntityHeading(targetPed))

        local staffPos = vector4(GetEntityCoords(GetPlayerPed(src)), GetEntityHeading(GetPlayerPed(src)))
        TriggerClientEvent('WolfAdmin:tp', targetSrc, staffPos)

        TriggerClientEvent('WolfShield:showAdvancedNotification', targetSrc, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'], Lang['report_take_by_staff'], 'CHAR_PARISLIFE', 1)
        TriggerClientEvent('InteractSound_CL:PlayOnOne', targetSrc, 'take', 1.0)
    end

    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:report:take", sourceStaff, identifier, TakenBy, report_server[identifier].name)
    end

    WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
        "**Report pris en charge par: " .. TakenBy .. " (avec bring)**",
        "Report de: " .. report_server[identifier].name, 5763719)
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:vehicle:spawn", function(source, vehProps)
    if not staffOnline[source] then return end
    local src = source
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end

    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local model = vehProps and vehProps.model

    if not model then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Données véhicule invalides.")
        return
    end

    ESX.OneSync.SpawnVehicle(model, coords, heading, vehProps, function(netId)
        if not netId then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Échec du spawn du véhicule.")
            return
        end
        local veh = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(veh) then
            SetPedIntoVehicle(ped, veh, -1)
        end
        TriggerClientEvent('WolfAdmin:notify', src, "~g~Véhicule spawné avec succès !")
        TriggerClientEvent("WolfAdmin:vehicle:applyProps", src, netId, vehProps)
    end)
end)

local NumberCharset = {}
local Charset = {}
for i = 48, 57 do table.insert(NumberCharset, string.char(i)) end
for i = 65, 90 do table.insert(Charset, string.char(i)) end
for i = 97, 122 do table.insert(Charset, string.char(i)) end

local function GetRandomNumber(length)
    if length > 0 then
        return GetRandomNumber(length - 1) .. NumberCharset[math.random(1, #NumberCharset)]
    else
        return ''
    end
end

local function GetRandomLetter(length)
    if length > 0 then
        return GetRandomLetter(length - 1) .. Charset[math.random(1, #Charset)]
    else
        return ''
    end
end

local function GeneratePlate()
    local generatedPlate
    local doBreak = false
    while true do
        Wait(2)
        generatedPlate = string.upper(GetRandomLetter(4) .. GetRandomNumber(4))
        local result = MySQL.Sync.fetchScalar("SELECT 1 FROM owned_vehicles WHERE plate = @plate",
            { ['@plate'] = generatedPlate })
        if not result then doBreak = true end
        if doBreak then break end
    end
    return generatedPlate
end

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:vehicle:spawnWithKeys", function(source, model)
    if not staffOnline[source] then return end
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end

    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    local plate = GeneratePlate()

    ESX.OneSync.SpawnVehicle(model, coords, heading, { plate = plate }, function(netId)
        if not netId then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Échec du spawn du véhicule.")
            return
        end

        local veh = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(veh) then
            SetPedIntoVehicle(ped, veh, -1)
        end

        -- Give keys
        MySQL.Async.execute(
            'INSERT INTO open_car (label, value, NB, got, identifier) VALUES (@label, @value, @NB, @got, @identifier)',
            {
                ['@label'] = 'Cles',
                ['@value'] = plate,
                ['@NB'] = 1,
                ['@got'] = 'true',
                ['@identifier'] = xPlayer.identifier
            }, function(rowsChanged)
                TriggerClientEvent('WolfShield:showAdvancedNotification', src, 'Clef', 'Admin',
                    "Véhicule spawné avec clés : ~g~" .. plate, 'CHAR_CHEF', 2)
            end)

        WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
            "**Véhicule spawné avec clés par " .. GetPlayerName(src) .. "**",
            "Modèle: " .. model .. "\nPlaque: " .. plate, 5763719)
    end)
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:vehicle:impound", function(source, plate)
    if not staffOnline[source] then return end
    local src = source
    if not plate or plate == "" then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Plaque invalide.")
        return
    end

    MySQL.update("UPDATE owned_vehicles SET `stored` = 0 WHERE plate = ?", { plate }, function(affectedRows)
        if affectedRows and affectedRows > 0 then
            TriggerClientEvent('WolfAdmin:notify', src,
                "~g~Véhicule ~w~" .. plate .. "~g~ mis en fourrière.")
        else
            TriggerClientEvent('WolfAdmin:notify', src,
                "~r~Véhicule non trouvé en base de données.")
        end
    end)

    WolfAdmin.logs(WolfAdmin.Webhook["deleteVeh"],
        "**Véhicule mis en fourrière par " .. GetPlayerName(src) .. "**",
        "Plaque: " .. plate, 16711680)
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:deleteEntityGlobal", function(source, netId)
    if not staffOnline[source] then return end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
end)


local function findPlayerByIdentifierType(idType, idValue)
    for _, playerId in ipairs(GetPlayers()) do
        local src = tonumber(playerId)
        for _, identifier in pairs(GetPlayerIdentifiers(src)) do
            if idType == "license" and string.find(identifier, "license:") and string.find(identifier, idValue) then
                return src
            elseif idType == "rockstar" and string.find(identifier, "license:") and string.find(identifier, idValue) then
                return src
            elseif idType == "ip" and string.find(identifier, "ip:") and string.find(identifier, idValue) then
                return src
            elseif idType == "discord" and string.find(identifier, "discord:") and string.find(identifier, idValue) then
                return src
            end
        end
    end
    return nil
end

RegisterCommand("jailby", function(src, args)
    if src ~= 0 and not isStaff(src) then
        TriggerClientEvent('WolfAdmin:notify', src, "~r~Vous n'avez pas la permission.")
        return
    end

    if not args or #args < 4 then
        local msg = "~r~Usage: /jailby [type] [valeur] [temps] [raison] ~w~(types: license, rockstar, ip, discord)"
        if src == 0 then print(msg) else TriggerClientEvent('WolfAdmin:notify', src, msg) end
        return
    end

    local idType = string.lower(args[1])
    local idValue = args[2]
    local timer = tonumber(args[3])
    local reason = table.concat(args, " ", 4)

    if not timer or timer <= 0 then
        if src == 0 then
            print("Temps invalide.")
        else
            TriggerClientEvent('WolfAdmin:notify', src,
                "~r~Temps invalide.")
        end
        return
    end

    local validTypes = { license = true, rockstar = true, ip = true, discord = true }
    if not validTypes[idType] then
        if src == 0 then
            print("Type invalide.")
        else
            TriggerClientEvent('WolfAdmin:notify', src,
                "~r~Type invalide. Utilisez: license, rockstar, ip, discord")
        end
        return
    end

    local targetSrc = findPlayerByIdentifierType(idType, idValue)
    if targetSrc then
        local adminName = src == 0 and "Console" or GetPlayerName(src)
        local targetPlayer = Splayer:get(targetSrc)
        if not targetPlayer then
            if src ~= 0 then TriggerClientEvent('WolfAdmin:notify', src, "~r~Joueur non trouvé dans wolf-admin.") end
            return
        end

        if timer > 240 then
            TriggerClientEvent('WolfAdmin:notify', src, "~r~Message Ryze: Ehhh non fils tu peut pas mettre plus de 4h de jail !")
            return
        end

        local jailTimeSeconds = timer * 60
        local serverTime = os.time()

        Splayer:addLog(targetSrc, "jail", {
            date = os.date("%Y-%m-%d %H:%M:%S"),
            reason = reason,
            temps = timer .. " minutes",
            admin = adminName,
        })

        targetPlayer.jail_start = serverTime
        targetPlayer.jail_remaining = jailTimeSeconds
        targetPlayer.reason = reason
        targetPlayer.jail_admin = adminName
        targetPlayer.jail_admin_grade = WolfAdmin_GetStaffGradeLabel and WolfAdmin_GetStaffGradeLabel(src) or nil
        targetPlayer.jail_end = serverTime + jailTimeSeconds
        targetPlayer.jail = true
        Splayer:update(targetSrc, targetPlayer)

        local playerPed = GetPlayerPed(targetSrc)
        SetEntityCoords(playerPed, WolfAdmin.JailCoords.enter.x, WolfAdmin.JailCoords.enter.y,
            WolfAdmin.JailCoords.enter.z)
        TriggerClientEvent("WolfAdmin:TpPrison", targetSrc, jailTimeSeconds, WolfAdmin.JailCoords.enter, reason,
            targetPlayer.jail_end, serverTime, targetPlayer.jail_admin, targetPlayer.jail_admin_grade)

        TriggerClientEvent('WolfShield:showAdvancedNotification', targetSrc, Lang['title_adv_notif'],
            Lang['subtitle_adv_notif'],
            "Vous avez été mis en prison pour " .. timer .. " min par " .. adminName .. "\nRaison: " .. reason,
            'CHAR_PARISLIFE', 1)

        local msg = "~g~Joueur jail avec succès (en ligne) ! ID: " .. targetSrc
        if src == 0 then print(msg) else TriggerClientEvent('WolfAdmin:notify', src, msg) end
    else
        local identifierColumn = "identifier"
        local searchPattern = idValue

        if idType == "license" or idType == "rockstar" then
            searchPattern = "%" .. idValue .. "%"
            identifierColumn = "identifier"
        elseif idType == "discord" then
            searchPattern = "%" .. idValue .. "%"
        elseif idType == "ip" then
            searchPattern = "%" .. idValue .. "%"
        end

        local msg = "~o~Joueur non connecté. Le jail sera appliqué à sa prochaine connexion."
        if src == 0 then print(msg) else TriggerClientEvent('WolfAdmin:notify', src, msg) end

        MySQL.Async.fetchAll(
            "SELECT identifier FROM users WHERE identifier LIKE ?",
            { searchPattern },
            function(rows)
                if #rows == 0 then
                    local errMsg = "~r~Aucun joueur trouvé avec cet identifiant."
                    if src == 0 then print(errMsg) else TriggerClientEvent('WolfAdmin:notify', src, errMsg) end
                    return
                end

                if timer > 240 then
                    TriggerClientEvent('WolfAdmin:notify', src, "~r~Message Ryze: Ehhh non fils tu peut pas mettre plus de 4h de jail !")
                    return
                end

                local jailTimeSeconds = timer * 60
                local serverTime = os.time()
                local adminName = src == 0 and "Console" or GetPlayerName(src)

                for _, row in ipairs(rows) do
                    local data = player_data[row.identifier]
                    if data then
                        data.jail = true
                        data.jail_start = serverTime
                        data.jail_end = serverTime + jailTimeSeconds
                        data.jail_remaining = jailTimeSeconds
                        data.reason = reason
                        data.jail_admin = adminName
                        data.jail_admin_grade = WolfAdmin_GetStaffGradeLabel and WolfAdmin_GetStaffGradeLabel(src) or nil
                        Splayer:save(row.identifier)

                        Splayer:addLog(row.identifier, "jail", {
                            date = os.date("%Y-%m-%d %H:%M:%S"),
                            reason = reason,
                            temps = timer .. " minutes",
                            admin = adminName,
                        })
                    end
                end

                local successMsg = "~g~Jail enregistré pour " .. #rows .. " joueur(s) offline."
                if src == 0 then print(successMsg) else TriggerClientEvent('WolfAdmin:notify', src, successMsg) end
            end
        )
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:openStaffInventory", function(source, targetID)
    if not staffOnline[source] then return end
    targetID = tonumber(targetID)
    if not targetID then return end

    local target = ESX.GetPlayerFromId(targetID)
    if target then
        local ok, err = pcall(function()
            exports.ox_inventory:forceOpenInventory(source, 'player', targetID)
        end)
        if not ok then
            TriggerClientEvent('WolfAdmin:notify', source, "~r~Erreur ouverture inventaire: " .. tostring(err))
        end
    else
        TriggerClientEvent('WolfAdmin:notify', source, "~r~Joueur introuvable.")
    end
end)

ESX.RegisterServerCallback('WolfAdmin:getItemList', function(src, cb)
    if not staffOnline[src] then
        cb({})
        return
    end

    local ok, items = pcall(function()
        return exports.ox_inventory:Items()
    end)

    if not ok or not items then
        cb({})
        return
    end

    local list = {}
    for itemName, itemData in pairs(items) do
        table.insert(list, {
            name = itemName,
            label = itemData.label or itemName
        })
    end

    table.sort(list, function(a, b) return a.label < b.label end)
    cb(list)
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:giveItem", function(source, itemName, count)
    if not staffOnline[source] then return end
    if not CanGive(source, "items") then return end

    count = tonumber(count) or 1
    if count < 1 then count = 1 end
    if count > 1000 then count = 1000 end

    if not itemName or itemName == "" then
        TriggerClientEvent('WolfAdmin:notify', source, "~r~Item invalide.")
        return
    end

    local ok, err = pcall(function()
        exports.ox_inventory:AddItem(source, itemName, count)
    end)

    if ok then
        local xPlayer = ESX.GetPlayerFromId(source)
        local identifier = xPlayer and xPlayer.identifier or "inconnu"

        TriggerClientEvent('WolfAdmin:notify', source,
            "~g~Vous avez reçu ~w~" .. count .. "x " .. itemName)

        WolfAdmin.SecurityLog(WolfAdmin.Webhook["giveitem"], "🎒 Item donné (Give Items)", source, source, {
            { ["name"] = "Item", ["value"] = tostring(itemName), ["inline"] = true },
            { ["name"] = "Quantité", ["value"] = tostring(count), ["inline"] = true },
        })

        print(("[WolfAdmin - Give Item] %s (%s / ID:%s) → %dx %s"):format(
            GetPlayerName(source), identifier, source, count, itemName))
    else
        TriggerClientEvent('WolfAdmin:notify', source, "~r~Erreur: " .. tostring(err))
    end
end)
