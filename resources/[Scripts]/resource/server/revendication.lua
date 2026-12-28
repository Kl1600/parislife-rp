ESX = exports.es_extended:getSharedObject()

pending = {}
playerRev = {}
revendication = {}
local globalAlive = {}

local function clearPlayerIndex(revId)
    local p = pending[revId]
    if p then
        playerRev[p.source] = nil
        playerRev[p.target] = nil
        return
    end
    local r = revendication[revId]
    if r then
        playerRev[r.source] = nil
        playerRev[r.target] = nil
    end
end

function NotifyRevendication(revId, group, message)
    local r = revendication[revId]
    if not r or not r.group or not message then return end

    local function notify(pid)
        if pid and ESX.GetPlayerFromId(pid) then
            TriggerClientEvent('revendication:notify', pid, message)
        end
    end

    local sent = {}
    if group == "all" then
        for _, list in pairs(r.group) do
            if type(list) == "table" then
                for _, pid in ipairs(list) do
                    if not sent[pid] then
                        sent[pid] = true
                        notify(pid)
                    end
                end
            end
        end
        return
    end

    if type(group) == "table" then
        for _, gname in ipairs(group) do
            local list = r.group[gname]
            if type(list) == "table" then
                for _, pid in ipairs(list) do
                    if not sent[pid] then
                        sent[pid] = true
                        notify(pid)
                    end
                end
            end
        end
        return
    end

    local list = r.group[group]
    if type(list) == "table" then
        for _, pid in ipairs(list) do
            notify(pid)
        end
    end
end

RegisterServerEvent("revendication:requestOpportunity")
AddEventHandler("revendication:requestOpportunity", function(target, item)
    local src = source
    local sourcePlayer = ESX.GetPlayerFromId(src)
    local targetPlayer = ESX.GetPlayerFromId(target)
    if not targetPlayer or not sourcePlayer then return end

    local jobTarget = targetPlayer[Config.SelectedJob]
    local jobSource = sourcePlayer[Config.SelectedJob]
    if jobTarget.grade_name ~= "boss" then
        return TriggerClientEvent('revendication:notify', src, Lang("not_boss_target"))
    end
    if jobSource.grade_name ~= "boss" then
        return TriggerClientEvent('revendication:notify', src, Lang("not_boss_self"))
    end

    if playerRev[src] then
        TriggerClientEvent('revendication:notify', src, Lang("already_pending"))
        print(("[PL-Revendication] - Player %s tried to request a new revendication while already having one."):format(src))
        return
    end

    local revId = newRevId()
    pending[revId] = {
        id = revId,
        item = item,
        source = src,
        target = target,
        date = { lancement = os.date("%Y-%m-%d %H:%M:%S") },
        group = {
            [jobTarget.name] = {},
            [jobSource.name] = {}
        }
    }
    playerRev[src] = revId
    playerRev[target] = revId

    TriggerClientEvent('revendication:notify', src, Lang("request_sent"))
    print(("[PL-Revendication] - Received revendication request (revId=%s) for item: %s"):format(revId, item))

    TriggerClientEvent("revendication:requestOpportunity", target, revId, src, item)
end)

RegisterServerEvent("revendication:handleChoose")
AddEventHandler("revendication:handleChoose", function(choose, revId, item)
    local src = source

    if not revId or not pending[revId] then
        TriggerClientEvent('revendication:notify', src, Lang("no_request"))
        return
    end

    local req = pending[revId]
    if req.item ~= item then
        TriggerClientEvent('revendication:notify', src, Lang("invalid_item"))
        return
    end

    if choose == "accepted" then
        local zone = {
            x = Config.BlanchimentPoint.x,
            y = Config.BlanchimentPoint.y,
            z = Config.BlanchimentPoint.z,
            radius =
                Config.BlanchimentRadius,
            duration = 10 * 60 * 1000
        }

        revendication[revId] = {
            id        = revId,
            item      = req.item,
            source    = req.source,
            target    = req.target,
            startedAt = os.date("%Y-%m-%d %H:%M:%S"),
            zone      = zone,
            closed    = false,
            deaths    = {},
            group     = req.group,
            keyA      = (function() for k, v in pairs(req.group) do return k end end)(),
            keyB      = (function()
                local i = 0; for k, v in pairs(req.group) do
                    i = i + 1; if i == 2 then return k end
                end
            end)()
        }
        pending[revId] = nil

        TriggerClientEvent('revendication:notify', req.source, Lang("accept_self"))
        TriggerClientEvent('revendication:notify', req.target, Lang("accept_target"))

        local selected, status, counts = ZoneCheckPlayer(revId)
        if status ~= "ok" then
            TriggerClientEvent('revendication:notify', req.source, Lang("not_enough"))
            TriggerClientEvent('revendication:notify', req.target, Lang("not_enough"))
            return
        end

        for pid, _ in pairs(selected) do
            local xP = ESX.GetPlayerFromId(pid)
            if xP and xP[Config.SelectedJob] and revendication[revId].group[xP[Config.SelectedJob].name] then
                table.insert(revendication[revId].group[xP[Config.SelectedJob].name], pid)
            end
            TriggerClientEvent("revendication:createZone", pid, revId, zone, req.item)
        end


        SetTimeout(zone.duration, function()
            if revendication[revId] and not revendication[revId].closed then
                CloseRev(revId, "timeout")
            end
        end)
    elseif choose == "rejected" then
        TriggerClientEvent('revendication:notify', req.source, Lang("reject_self"))
        TriggerClientEvent('revendication:notify', req.target, Lang("reject_target"))
        pending[revId] = nil
        clearPlayerIndex(revId)
    else
        TriggerClientEvent('revendication:notify', src, Lang("invalid_choice"))
    end
end)

local function notifyBoth(r, msg)
    if r and r.source then TriggerClientEvent('revendication:notify', r.source, msg) end
    if r and r.target then TriggerClientEvent('revendication:notify', r.target, msg) end
end

function CloseRev(revId, reason)
    local r = revendication[revId]
    if not r then return end
    r.closed = true

    TriggerClientEvent("revendication:removeZone", -1, revId, reason or "closed")
    -- notifyBoth(r, Lang("rev_closed", reason or "fin"))

    revendication[revId] = nil
    clearPlayerIndex(revId)
end

RegisterServerEvent("revendication:close")
AddEventHandler("revendication:close", function(revId, reason)
    if not revendication[revId] then return end
    CloseRev(revId, reason or "manual")
end)

AddEventHandler("playerDropped", function()
    local src = source
    local revId = playerRev[src]

    globalAlive[src] = nil
    for _, r in pairs(revendication) do
        if r.alive then r.alive[src] = nil end
    end
    if not revId then return end

    if pending[revId] then
        local p = pending[revId]
        TriggerClientEvent('revendication:notify', p.source, Lang("rev_cancel_disc"))
        TriggerClientEvent('revendication:notify', p.target, Lang("rev_cancel_disc"))
        pending[revId] = nil
        clearPlayerIndex(revId)
    end
end)



function DeletePlayerInRevendication(revId, group, playerId)
    if not revendication[revId] then return end
    if not revendication[revId].group[group] then return end

    for i, pid in ipairs(revendication[revId].group[group]) do
        if tonumber(pid) == playerId then
            table.remove(revendication[revId].group[group], i)
            break
        end
    end
end

RegisterNetEvent("revendication:leaveZone")
AddEventHandler("revendication:leaveZone", function(revId)
    local src = source
    local xP = ESX.GetPlayerFromId(src)
    if revendication[revId] and xP and xP[Config.SelectedJob] then
        DeletePlayerInRevendication(revId, xP[Config.SelectedJob].name, src)
        NotifyRevendication(revId, xP[Config.SelectedJob].name, Lang("player_left", xP.getName()))
    end
end)

RegisterNetEvent('revendication:setAliveState', function(revId, isAlive)
    local src = source
    local xP = ESX.GetPlayerFromId(src)
    isAlive = (isAlive == true)

    if isAlive then
        DeletePlayerInRevendication(revId, xP[Config.SelectedJob].name, src)
    end
    if revId and revendication[revId] then
        revendication[revId].alive = revendication[revId].alive or {}
        revendication[revId].alive[src] = isAlive
    else
        globalAlive[src] = isAlive
    end
end)



local function IsPlayerAliveServer(pid, revId)
    if revId and revendication[revId] and revendication[revId].alive then
        local st = revendication[revId].alive[pid]
        if st == nil then
            if globalAlive[pid] ~= nil then return globalAlive[pid] end
            return true
        end
        return st
    end
    if globalAlive[pid] ~= nil then return globalAlive[pid] end
    return true
end

local function CountGroupOnlineAlive(list, revId, onlineCache)
    local online, alive = 0, 0
    for _, pid in ipairs(list or {}) do
        if onlineCache[pid] then
            online = online + 1
            if IsPlayerAliveServer(pid, revId) then
                alive = alive + 1
            end
        end
    end
    return online, alive
end

local function RevivePid(pid, revId)
    TriggerClientEvent('esx_ambulancejob:revive', pid)

    if revId and revendication[revId] then
        revendication[revId].alive = revendication[revId].alive or {}
        revendication[revId].alive[pid] = true
    else
        globalAlive[pid] = true
    end
end

local function GiveBlanchimentToWinner(jobName, revId)
    if not jobName or jobName == "" then return end

    local gs = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { jobName })
    if not gs or not gs.id then
        print(("[revendication] winner '%s' introuvable dans group_stats"):format(tostring(jobName)))
        return
    end
    local groupId = tonumber(gs.id)

    local okAssign, msg = assignTerritory("points_blanchiment", groupId, 0, ('rev:win:%s'):format(jobName))
    if not okAssign then
        print(("[revendication] assignTerritory(points_blanchiment) échec: %s"):format(msg or "inconnu"))
        return
    end

    print(("[revendication] points_blanchiment attribué au groupe %s (%s)"):format(groupId, jobName))
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2000)
        local now = GetGameTimer()

        local xPlayers = ESX.GetPlayers()
        local onlineCache = {}
        for i = 1, #xPlayers do onlineCache[xPlayers[i]] = true end

        for revId, r in pairs(revendication) do
            if r and not r.closed and r.group then
                local A, B = r.keyA, r.keyB
                if not A or not B then
                    local names = {}
                    for gname, _ in pairs(r.group) do table.insert(names, gname) end
                    if #names >= 2 then
                        A, B = names[1], names[2]
                        r.keyA, r.keyB = A, B -- Cache it now
                    end
                end

                if not A or not B then goto continue_rev end

                local listA, listB = r.group[A] or {}, r.group[B] or {}
                local onlineA, aliveA = CountGroupOnlineAlive(listA, revId, onlineCache)
                local onlineB, aliveB = CountGroupOnlineAlive(listB, revId, onlineCache)

                if r._roundLock and now < (r._roundLock + 3000) then
                    goto continue_rev
                end

                if r.joinEndsAt and os.time() < r.joinEndsAt and not r.gfActive then
                    goto continue_rev
                end

                local wiped, winner = nil, nil

                if onlineA > 0 and onlineB > 0 then
                    if aliveA == 0 and aliveB > 0 then
                        wiped, winner = A, B
                    elseif aliveB == 0 and aliveA > 0 then
                        wiped, winner = B, A
                    end
                end

                if not winner then
                    if onlineA > 0 and onlineB == 0 then
                        wiped = B
                        winner = A
                    elseif onlineB > 0 and onlineA == 0 then
                        wiped = A
                        winner = B
                    end
                end

                if winner then
                    r._roundLock = now
                    NotifyRevendication(revId, "all", Lang("rev_round_end", winner))
                    TriggerClientEvent("revendication:removeZone", -1, revId, "fin", wiped, winner)

                    if r.territoryId then
                        local gid = resolveGroupIdByJob(winner)
                        if gid then
                            assignTerritory(r.territoryId, gid, 0, ('rev:win:%s:auto_detected'):format(winner))
                        end
                    else
                        GiveBlanchimentToWinner(winner, revId)
                    end
                    clearPlayerIndex(revId)
                    CloseRev(revId, "winner:" .. winner)
                end
            end
            ::continue_rev::
        end
    end
end)
