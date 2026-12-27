ESX                 = exports["es_extended"]:getSharedObject()

local cooldownCache = {}

local function setCooldown(pointId, unixTime)
    cooldownCache[pointId] = unixTime
    MySQL.insert.await([[
        INSERT INTO territory_cooldowns (point_id, cooldown_until)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE cooldown_until = VALUES(cooldown_until)
    ]], { pointId, unixTime })
end

local function getCooldown(pointId)
    if cooldownCache[pointId] then
        return cooldownCache[pointId]
    end

    local row = MySQL.single.await([[
        SELECT cooldown_until FROM territory_cooldowns WHERE point_id = ?
    ]], { pointId })

    local value = (row and tonumber(row.cooldown_until)) or 0
    cooldownCache[pointId] = value
    return value
end


local function deleteAllCooldowns()
    cooldownCache = {}
    MySQL.update.await([[DELETE FROM territory_cooldowns]])
end

local function GetPlayerGroupName(src)
    local xP = ESX.GetPlayerFromId(src)
    if not xP then return nil end
    local job = xP.job2
    if not job or job.name == "unemployed2" then return nil end
    return job.name, (job.label or job.name)
end

local function GetPlayersNear(coords, radius)
    local list = {}
    for _, ply in ipairs(ESX.GetPlayers()) do
        local ped = GetPlayerPed(ply)
        if ped and DoesEntityExist(ped) then
            local pC = GetEntityCoords(ped)
            if #(pC - coords) <= radius then
                table.insert(list, ply)
            end
        end
    end
    return list
end

local function CountPerGroup(srcList)
    local t = {}
    for _, pid in ipairs(srcList) do
        local g = GetPlayerGroupName(pid)
        if g then
            t[g] = (t[g] or 0) + 1
        end
    end
    return t
end

local function FindRevPoint(pointId)
    for _, p in ipairs(Config.Points) do
        if p.id == pointId then return p end
    end
    return nil
end

local function AnyGFActive(exceptRevId)
    for id, r in pairs(revendication) do
        if r and not r.closed and r.gfActive and id ~= exceptRevId then
            return true, id
        end
    end
    return false, nil
end

local function resolveGroupIdByJob(jobName)
    if not jobName or jobName == "" then return nil end
    local row = MySQL.single.await('SELECT id FROM group_stats WHERE job_name = ?', { jobName })
    return row and tonumber(row.id) or nil
end

local function callAddPoints(jobName, activity, points, reason)
    if not activity or not points or points <= 0 then return end
    if type(AddPoints) == "function" then
        AddPoints(jobName, activity, points, reason)
        return
    end
    if Config.AddPointsExportResource then
        pcall(function()
            exports[Config.AddPointsExportResource]:AddPoints(jobName, activity, points, reason)
        end)
    end
end

local function NotifyList(pids, msg)
    if type(pids) ~= "table" then return end
    for _, pid in ipairs(pids) do
        if GetPlayerName(pid) then
            TriggerClientEvent('revendication:notify', pid, msg)
        end
    end
end

local function CollectParticipants(r)
    local atk, def = {}, {}
    if not r or not r.group then return atk, def end
    local attacker = r.attackerJob
    for g, list in pairs(r.group) do
        if type(list) == "table" then
            if g == attacker then
                for _, pid in ipairs(list) do table.insert(atk, pid) end
            else
                for _, pid in ipairs(list) do table.insert(def, pid) end
            end
        end
    end
    return atk, def
end

local AliveByGroup

local function GetGFParticipants(r)
    local pids = {}
    if not r then return pids end
    for pid, _ in pairs(r.alive or {}) do
        if GetPlayerName(pid) then
            table.insert(pids, pid)
        end
    end
    if r.eliminated then
        for pid, _ in pairs(r.eliminated) do
            if GetPlayerName(pid) then
                table.insert(pids, pid)
            end
        end
    end
    return pids
end

local function CountInitialGroup(r, groupName)
    if not r or not r._initialCounts then return 0 end
    return r._initialCounts[groupName] or 0
end

function BroadcastGFScore(revId)
    local r = revendication[revId]
    if not r or r.closed or not r.gfActive then return end

    local aliveBy = AliveByGroup(revId)
    local atkJob = r.attackerJob or "atk"
    local defJob = r.defenderJob or "def"

    local scoreData = {
        atkJob      = atkJob,
        defJob      = defJob,
        atkAlive    = aliveBy[atkJob] or 0,
        defAlive    = aliveBy[defJob] or 0,
        atkTotal    = CountInitialGroup(r, atkJob),
        defTotal    = CountInitialGroup(r, defJob),
        gfRemaining = (r.gfEndsAt or 0) - os.time(),
        shrinking   = r._shrinking or false,
    }

    local participants = GetGFParticipants(r)
    for _, pid in ipairs(participants) do
        TriggerClientEvent("revendication:gfScoreUpdate", pid, revId, scoreData)
    end
end

local function MarkEliminated(revId, pid, why)
    local r = revendication[revId]
    if not r or r.closed then return end
    r.eliminated = r.eliminated or {}
    if r.eliminated[pid] then return end
    r.eliminated[pid] = why or "elim"
    r.alive = r.alive or {}
    r.alive[pid] = false
    if r.group then
        for g, list in pairs(r.group) do
            if type(list) == "table" then
                for i = #list, 1, -1 do
                    if tonumber(list[i]) == tonumber(pid) then
                        table.remove(list, i)
                    end
                end
            end
        end
    end
    TriggerClientEvent("revendication:youEliminated", pid, revId, why or "elim")

    local participants = GetGFParticipants(r)
    local playerName = GetPlayerName(pid) or "?"
    for _, p in ipairs(participants) do
        TriggerClientEvent("revendication:gfElimSound", p, revId, playerName)
    end

    BroadcastGFScore(revId)
end

AliveByGroup = function(revId)
    local r = revendication[revId]
    local counts = {}
    if not r then return counts end

    if r.group then
        for g, _ in pairs(r.group) do counts[g] = 0 end
    end

    for pid, alive in pairs(r.alive or {}) do
        if alive then
            local xP = ESX.GetPlayerFromId(pid)
            if xP and xP[Config.SelectedJob] then
                local g = xP[Config.SelectedJob].name
                counts[g] = (counts[g] or 0) + 1
            else
                if not r.eliminated or not r.eliminated[pid] then
                    MarkEliminated(revId, pid, "job_invalid")
                end
            end
        end
    end

    return counts
end

local function DecideWinnerIfAny(revId)
    local r = revendication[revId]
    if not r or r.closed then return end

    local aliveBy = AliveByGroup(revId)
    local contenders = {}
    for g, c in pairs(aliveBy) do
        if c > 0 then table.insert(contenders, g) end
    end

    local territoryId = r.territoryId


    if #contenders == 1 then
        local winnerJob = contenders[1]

        print(("[territories:DecideWinner] Un seul groupe restant: %s"):format(winnerJob))

        if r.attackerJob and winnerJob == r.attackerJob then
            if territoryId and TERRITORY_WHITELIST and TERRITORY_WHITELIST[territoryId] then
                local gid = resolveGroupIdByJob(winnerJob)
                if gid then
                    local ok, err = assignTerritory(territoryId, gid, 0, ('rev:win:%s'):format(winnerJob))
                    if ok then
                        local tp = Config.TerritoryPoints and Config.TerritoryPoints[territoryId]
                        if tp and tp.activity and tp.points then
                            callAddPoints(winnerJob, tp.activity, tp.points, ("revendication:%s"):format(territoryId))
                        end
                    end
                end
            end

            local atk, def = CollectParticipants(r)
            local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or territoryId
            NotifyList(atk, ("~g~Victoire !~s~ Vous avez gagné la revendication ~y~%s~s~."):format(lbl))
            NotifyList(def, ("~r~Défaite !~s~ La revendication ~y~%s~s~ a été prise par les attaquants."):format(lbl))

            for _, p in ipairs(atk) do TriggerClientEvent("revendication:gfEndSound", p, revId, "win") end
            for _, p in ipairs(def) do TriggerClientEvent("revendication:gfEndSound", p, revId, "lose") end

            TriggerClientEvent("revendication:removeZone", -1, revId, "fin", "autres", winnerJob)
            CloseRev(revId, "winner:" .. winnerJob)
            return true
        else
            local atk, def = CollectParticipants(r)
            local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or territoryId
            NotifyList(def, ("~g~Victoire !~s~ Vous avez défendu la revendication ~y~%s~s~."):format(lbl))
            NotifyList(atk, ("~r~Défaite !~s~ Les défenseurs ont gardé la revendication ~y~%s~s~."):format(lbl))

            for _, p in ipairs(def) do TriggerClientEvent("revendication:gfEndSound", p, revId, "win") end
            for _, p in ipairs(atk) do TriggerClientEvent("revendication:gfEndSound", p, revId, "lose") end

            TriggerClientEvent("revendication:removeZone", -1, revId, "defense_win", "autres", winnerJob)
            CloseRev(revId, "defense_win:" .. tostring(winnerJob))
            return true
        end
    elseif #contenders == 0 then
        if r.gfActive and r.attackerJob then
            local winnerJob = r.attackerJob
            if territoryId and TERRITORY_WHITELIST and TERRITORY_WHITELIST[territoryId] then
                local gid = resolveGroupIdByJob(winnerJob)
                if gid then
                    local ok, err = assignTerritory(territoryId, gid, 0, ('rev:win:%s:all_dead'):format(winnerJob))
                    if ok then
                        local tp = Config.TerritoryPoints and Config.TerritoryPoints[territoryId]
                        if tp and tp.activity and tp.points then
                            callAddPoints(winnerJob, tp.activity, tp.points, ("revendication:%s"):format(territoryId))
                        end
                    end
                end
            end

            local atk, def = CollectParticipants(r)
            local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or territoryId
            NotifyList(atk,
                ("~g~Victoire !~s~ Vous avez gagné la revendication ~y~%s~s~ (tous les ennemis hors-combat)."):format(
                    lbl))
            NotifyList(def, ("~r~Défaite !~s~ Revendication ~y~%s~s~ perdue (tous morts)."):format(lbl))

            for _, p in ipairs(atk) do TriggerClientEvent("revendication:gfEndSound", p, revId, "win") end
            for _, p in ipairs(def) do TriggerClientEvent("revendication:gfEndSound", p, revId, "lose") end

            TriggerClientEvent("revendication:removeZone", -1, revId, "all_dead", "N/A", winnerJob)
            CloseRev(revId, "winner_all_dead:" .. winnerJob)
            return true
        else
            local atk, def = CollectParticipants(r)
            local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or territoryId
            NotifyList(atk, ("~o~Revendication ~y~%s~s~ terminée par ~o~timeout~s~ (pas de combat)."):format(lbl))
            NotifyList(def, ("~o~Revendication ~y~%s~s~ terminée par ~o~timeout~s~ (pas de combat)."):format(lbl))

            TriggerClientEvent("revendication:removeZone", -1, revId, "timeout", "N/A", "N/A")
            CloseRev(revId, "timeout")
            return true
        end
    end

    return false
end

function IsPlayerInGF(pid)
    for revId, r in pairs(revendication) do
        if r and not r.closed and r.gfActive then
            if r.alive and r.alive[pid] then
                return true, revId
            end
        end
    end
    return false, nil
end

function StartGFServerCheck(revId)
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(5000)
            local r = revendication[revId]
            if not r or r.closed then return end
            if not r.gfActive then return end

            if r.gfEndsAt then
                local remaining = r.gfEndsAt - os.time()
                if remaining <= 120 and remaining > 0 and not r._shrinking then
                    r._shrinking = true
                    local participants = GetGFParticipants(r)
                    for _, pid in ipairs(participants) do
                        TriggerClientEvent("revendication:gfZoneShrink", pid, revId, 120)
                    end
                    BroadcastGFScore(revId)
                end
            end

            if r.gfEndsAt and os.time() >= r.gfEndsAt then
                local aliveBy = AliveByGroup(revId)
                local bestGroup, bestCount = nil, 0
                for g, c in pairs(aliveBy) do
                    if c > bestCount then
                        bestGroup = g
                        bestCount = c
                    end
                end
                local winnerJob = bestGroup or r.attackerJob
                local territoryId = r.territoryId

                local participants = GetGFParticipants(r)
                if winnerJob then
                    if r.attackerJob and winnerJob == r.attackerJob then
                        if territoryId and TERRITORY_WHITELIST and TERRITORY_WHITELIST[territoryId] then
                            local gid = resolveGroupIdByJob(winnerJob)
                            if gid then
                                assignTerritory(territoryId, gid, 0, ('rev:win:%s:gf_timeout'):format(winnerJob))
                                local tp = Config.TerritoryPoints and Config.TerritoryPoints[territoryId]
                                if tp and tp.activity and tp.points then
                                    callAddPoints(winnerJob, tp.activity, tp.points,
                                        ("revendication:%s"):format(territoryId))
                                end
                            end
                        end
                        local atk, def = CollectParticipants(r)
                        local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or
                            territoryId
                        NotifyList(atk, ("~g~Victoire !~s~ Temps écoulé — ~y~%s~s~ remportée."):format(lbl))
                        NotifyList(def, ("~r~Défaite !~s~ Temps écoulé — ~y~%s~s~ perdue."):format(lbl))
                        for _, pid in ipairs(participants) do
                            TriggerClientEvent("revendication:gfEndSound", pid, revId, pid == atk[1] and "win" or "lose")
                        end
                    else
                        local atk, def = CollectParticipants(r)
                        local lbl = (TERRITORY_META[territoryId] and TERRITORY_META[territoryId].label) or r.item or
                            territoryId
                        NotifyList(def, ("~g~Victoire !~s~ Temps écoulé — ~y~%s~s~ défendue."):format(lbl))
                        NotifyList(atk, ("~r~Défaite !~s~ Temps écoulé — ~y~%s~s~ non conquise."):format(lbl))
                        for _, pid in ipairs(participants) do
                            TriggerClientEvent("revendication:gfEndSound", pid, revId, pid == def[1] and "win" or "lose")
                        end
                    end
                    TriggerClientEvent("revendication:removeZone", -1, revId, "gf_timeout", "N/A", winnerJob)
                    CloseRev(revId, "gf_timeout:" .. tostring(winnerJob))
                else
                    TriggerClientEvent("revendication:removeZone", -1, revId, "gf_timeout", "N/A", "N/A")
                    CloseRev(revId, "gf_timeout:no_winner")
                end
                return
            end

            local changed = false
            for pid, isAlive in pairs(r.alive or {}) do
                if isAlive then
                    local playerName = GetPlayerName(pid)
                    if not playerName then
                        MarkEliminated(revId, pid, "deconnexion_check")
                        changed = true
                    else
                        local deadState = Player(pid).state.dead
                        local isDeadState = Player(pid).state.isDead
                        local isDead = (deadState and deadState ~= false) or (isDeadState == true)

                        if not isDead then
                            local ped = GetPlayerPed(pid)
                            if ped and DoesEntityExist(ped) then
                                local health = GetEntityHealth(ped)
                                if health <= 0 then
                                    isDead = true
                                end
                            end
                        end

                        if isDead then
                            MarkEliminated(revId, pid, "mort_server")
                            changed = true
                        end
                    end
                end
            end

            if changed then
                DecideWinnerIfAny(revId)
            end
        end
    end)
end

local _playerInZoneCooldown = {} -- [src] = os.time() of last check

RegisterNetEvent("revendication:playerInZone")
AddEventHandler("revendication:playerInZone", function(revId)
    local src = source
    local now = os.time()

    if _playerInZoneCooldown[src] and (now - _playerInZoneCooldown[src]) < 2 then return end
    _playerInZoneCooldown[src] = now

    local r = revendication[revId]
    if not r or r.closed or r.gfActive then return end

    local xP = ESX.GetPlayerFromId(src)
    if not xP or not xP[Config.SelectedJob] then return end
    local playerJob = xP[Config.SelectedJob].name

    local atkJob = r.attackerJob
    local defJob = r.defenderJob
    if not defJob then return end -- No defender job defined

    local isDefender = (playerJob == defJob)
    local isAttacker = (playerJob == atkJob)
    if not isDefender and not isAttacker then return end

    -- Validate position server-side
    local ped = GetPlayerPed(src)
    if not ped or not DoesEntityExist(ped) then return end
    local pC = GetEntityCoords(ped)
    local center = vector3(r.zone.x + 0.0, r.zone.y + 0.0, r.zone.z + 0.0)
    local radius = r.zone.radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0)
    local dist = #(pC - center)

    if dist > radius then return end -- Player not actually in zone

    -- If this is a defender entering the zone, immediately try to start GF
    if isDefender then
        -- Count all players currently in zone
        local near2 = GetPlayersNear(center, radius + 20.0)
        r.alive = r.alive or {}
        local atkCount, defCount = 0, 0

        for _, pid in ipairs(near2) do
            local ped2 = GetPlayerPed(pid)
            if ped2 and DoesEntityExist(ped2) then
                local pC2 = GetEntityCoords(ped2)
                if #(pC2 - center) <= radius then
                    local xP2 = ESX.GetPlayerFromId(pid)
                    if xP2 and xP2[Config.SelectedJob] then
                        local pJob = xP2[Config.SelectedJob].name
                        if pJob == atkJob then
                            r.alive[pid] = true
                            atkCount = atkCount + 1
                        elseif pJob == defJob then
                            r.alive[pid] = true
                            defCount = defCount + 1
                        end
                    end
                end
            end
        end

        if defCount > 0 then
            -- Reconstruire r.group avec les joueurs confirmés dans la zone
            r.group[atkJob] = {}
            r.group[defJob] = {}
            for pid, isAlive in pairs(r.alive) do
                if isAlive then
                    local xP2 = ESX.GetPlayerFromId(pid)
                    if xP2 and xP2[Config.SelectedJob] then
                        local pJob = xP2[Config.SelectedJob].name
                        if pJob == atkJob then
                            table.insert(r.group[atkJob], pid)
                        elseif pJob == defJob then
                            table.insert(r.group[defJob], pid)
                        end
                    end
                end
            end

            r._initialCounts = { [atkJob] = atkCount }
            r._initialCounts[defJob] = defCount

            r.gfActive = true
            r._shrinking = false
            r.gfEndsAt = os.time() + (Config.Rev and Config.Rev.GFFallbackMinutes or 10) * 60

            local gfData = {
                center      = { x = center.x, y = center.y, z = center.z },
                radius      = radius,
                gfRemaining = r.gfEndsAt - os.time(),
                atkJob      = atkJob,
                defJob      = defJob or "defenders",
                atkTotal    = atkCount,
                defTotal    = defCount,
            }
            -- N'envoyer startGF qu'aux joueurs confirmés dans la zone
            for pid, isAlive in pairs(r.alive) do
                if isAlive then
                    TriggerClientEvent("revendication:startGF", pid, revId, gfData)
                end
            end

            StartGFServerCheck(revId)
        end
    end
end)

local _lastStart = {}

local function IsAnyRevActive()
    for id, r in pairs(revendication) do
        if r and not r.closed then
            return true, id
        end
    end
    return false, nil
end

RegisterNetEvent("revendication:startAttack")
AddEventHandler("revendication:startAttack", function(pointId)
    local src = source

    local xP = ESX.GetPlayerFromId(src)
    if not xP or not xP[Config.SelectedJob] or xP[Config.SelectedJob].grade_name ~= "boss" then
        return TriggerClientEvent('revendication:notify', src, "~r~Seul le boss peut lancer une revendication.")
    end

    -- anti-spam
    local nowt = os.time()
    _lastStart = _lastStart or {}
    if _lastStart[src] and (nowt - _lastStart[src]) < 2 then return end
    _lastStart[src] = nowt

    local jobName, jobLabel = GetPlayerGroupName(src)
    if not jobName then
        return TriggerClientEvent('revendication:notify', src, "~r~Groupe invalide.")
    end

    local point = FindRevPoint(pointId)
    if not point then
        return TriggerClientEvent('revendication:notify', src, "~r~Point introuvable.")
    end

    if not TERRITORY_WHITELIST[point.id] then
        return TriggerClientEvent('revendication:notify', src, "~r~Ce territoire n'est pas revendicable.")
    end
    local meta = TERRITORY_META[point.id]
    if not meta then
        return TriggerClientEvent('revendication:notify', src, "~r~Territoire non configuré (META).")
    end

    local anyActive = IsAnyRevActive and IsAnyRevActive()
    if anyActive then
        return TriggerClientEvent('revendication:notify', src, "~o~Une revendication est déjà en cours.")
    end
    local gfBusy = AnyGFActive and AnyGFActive(nil)
    if gfBusy then
        return TriggerClientEvent('revendication:notify', src, "~o~Impossible de lancer : un GF est déjà en cours.")
    end

    local near = GetPlayersNear(point.coords, (point.radius or Config.Rev.DefaultRadius) + 80.0)
    local counts = CountPerGroup(near)
    local atkCount = counts[jobName] or 0
    if atkCount < (Config.Rev.MinAttackers or 5) then
        return TriggerClientEvent('revendication:notify', src,
            ("~r~Au moins %d attaquants requis à proximité."):format(Config.Rev.MinAttackers or 5))
    end



    local defJob, defLabel = nil, "Défenseurs"
    do
        local row = MySQL.single.await([[
            SELECT t.controller_group_id AS gid, g.job_name, g.label
            FROM territories t
            LEFT JOIN group_stats g ON g.id = t.controller_group_id
            WHERE t.id = ?
        ]], { point.id })
        if row and row.gid then
            defJob, defLabel = row.job_name, (row.label or row.job_name)
        end
    end

    if defJob and defJob == jobName then
        return TriggerClientEvent('revendication:notify', src,
            "~r~Vous ne pouvez pas attaquer un territoire qui vous appartient déjà.")
    end

    if defJob then
        local defOnline = 0
        for _, pid in ipairs(ESX.GetPlayers()) do
            local p = ESX.GetPlayerFromId(pid)
            if p and p[Config.SelectedJob] and p[Config.SelectedJob].name == defJob then
                defOnline = defOnline + 1
            end
        end
        if defOnline < (Config.Rev.MinDefenders or 2) then
            return TriggerClientEvent('revendication:notify', src,
                ("~r~Impossible de lancer la revendication : il faut au moins ~y~%d défenseur(s)~r~ en ligne (actuellement %d).")
                :format(Config.Rev.MinDefenders or 2, defOnline))
        end
    end

    local groupId = resolveGroupIdByJob(jobName)
    if not groupId then
        return TriggerClientEvent('revendication:notify', src, "~r~Groupe introuvable (group_stats).")
    end

    local owned = MySQL.query.await('SELECT id FROM territories WHERE controller_group_id = ?', { groupId }) or {}
    local drugCount, claimCount, blanchCount, munitionsCount, armesCount = 0, 0, 0, 0, 0
    for _, r in ipairs(owned) do
        local m = TERRITORY_META[r.id]
        if m then
            if m.category == 'drug' then drugCount = drugCount + 1 end
            if m.category == 'claim' then claimCount = claimCount + 1 end
            if m.category == 'blanchiment' then blanchCount = blanchCount + 1 end
            if m.category == 'munitions' then munitionsCount = munitionsCount + 1 end
            if m.category == 'armes' then armesCount = armesCount + 1 end
        end
    end

    if meta.category == 'drug' and drugCount >= 1 then
        return TriggerClientEvent('revendication:notify', src,
            ("🚫 Ton groupe possède déjà %d drogue. Maximum 1."):format(drugCount))
    end
    if meta.category == 'claim' and claimCount >= 1 then
        return TriggerClientEvent('revendication:notify', src,
            ("🚫 Ton groupe possède déjà %d revendication. Maximum 1."):format(claimCount))
    end

    if meta.category == 'blanchiment' and blanchCount >= 1 then
        return TriggerClientEvent('revendication:notify', src,
            ("🚫 Ton groupe possède déjà %d blanchiment. Maximum 1."):format(blanchCount))
    end

    if meta.category == 'munitions' and munitionsCount >= 1 then
        return TriggerClientEvent('revendication:notify', src,
            ("🚫 Ton groupe possède déjà %d munitions. Maximum 1."):format(munitionsCount))
    end
    if meta.category == 'armes' and armesCount >= 1 then
        return TriggerClientEvent('revendication:notify', src,
            ("🚫 Ton groupe possède déjà %d arme(s). Maximum 1."):format(armesCount))
    end
    local now = os.time()
    local nextAllowed = getCooldown(point.id)
    if now < nextAllowed then
        local remaining = nextAllowed - now
        local days      = math.floor(remaining / 86400)
        local hours     = math.floor((remaining % 86400) / 3600)
        local minutes   = math.floor((remaining % 3600) / 60)
        local seconds   = remaining % 60
        local timeStr
        if days > 0 then
            timeStr = ("%dj %dh"):format(days, hours)
        elseif hours > 0 then
            timeStr = ("%dh %02dm"):format(hours, minutes)
        else
            timeStr = ("%02dm %02ds"):format(minutes, seconds)
        end
        return TriggerClientEvent('revendication:notify', src,
            ("Vous ne pouvez pas attaquer ce point pour le moment, réessayez dans ~y~%s"):format(timeStr))
    end

    local revId = newRevId()
    revendication[revId] = {
        id          = revId,
        item        = point.name,
        zone        = {
            x = point.coords.x,
            y = point.coords.y,
            z = point.coords.z,
            radius = point.radius or Config.Rev.DefaultRadius or 60.0,
        },
        source      = src,
        target      = -1,
        startedAt   = os.date("%Y-%m-%d %H:%M:%S"),
        closed      = false,
        deaths      = {},
        alive       = {},
        group       = { [jobName] = {}, [defJob or "defenseurs"] = {} },
        joinEndsAt  = os.time() + (Config.Rev.JoinMinutes or 20) * 60,
        territoryId = point.id,
        gfActive    = false,
        attackerJob = jobName,
        defenderJob = defJob,
    }

    local pointCooldown = (Config.PointCooldowns and Config.PointCooldowns[point.id]) or Config.Rev.PointCooldownSec or
        86400
    setCooldown(point.id, os.time() + pointCooldown)

    local function sendToJob(job, isAttacker)
        if not job then return end
        for _, pid in ipairs(ESX.GetPlayers()) do
            local p = ESX.GetPlayerFromId(pid)
            if p and p[Config.SelectedJob] and p[Config.SelectedJob].name == job then
                TriggerClientEvent("revendication:createZoneV2", pid, revId, {
                    center         = point.coords,
                    radius         = point.radius or Config.Rev.DefaultRadius or 60.0,
                    pointName      = point.name,
                    isAttacker     = isAttacker,
                    atkGroup       = jobLabel,
                    defGroup       = defLabel,
                    joinEndsInSec  = revendication[revId].joinEndsAt - os.time(),
                })
                table.insert(revendication[revId].group[job], pid)
            end
        end
    end

    sendToJob(jobName, true)
    if defJob and defJob ~= jobName then
        sendToJob(defJob, false)
    end

    local function pollDefenders()
        local r = revendication[revId]
        if not r or r.closed or r.gfActive then return end

        if os.time() >= (r.joinEndsAt or 0) then
            return
        end

        local center = vector3(r.zone.x + 0.0, r.zone.y + 0.0, r.zone.z + 0.0)
        local radius = r.zone.radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0)
        local near2 = GetPlayersNear(center, radius + 20.0)

        local defJobToCheck = r.defenderJob or defJob

        r.alive = r.alive or {}
        local atkCount, defCount2 = 0, 0
        for _, pid in ipairs(near2) do
            local ped = GetPlayerPed(pid)
            if ped and DoesEntityExist(ped) then
                local pC = GetEntityCoords(ped)
                local dist = #(pC - center)
                if dist <= radius then
                    local xP2 = ESX.GetPlayerFromId(pid)
                    if xP2 and xP2[Config.SelectedJob] then
                        if xP2[Config.SelectedJob].name == jobName then
                            atkCount = atkCount + 1
                        elseif defJobToCheck and xP2[Config.SelectedJob].name == defJobToCheck then
                            defCount2 = defCount2 + 1
                        end
                    end
                end
            end
        end

        if defCount2 > 0 then
            for _, pid in ipairs(near2) do
                local ped = GetPlayerPed(pid)
                if ped and DoesEntityExist(ped) then
                    local pC = GetEntityCoords(ped)
                    if #(pC - center) <= radius then
                        local xP2 = ESX.GetPlayerFromId(pid)
                        if xP2 and xP2[Config.SelectedJob] then
                            local pJob = xP2[Config.SelectedJob].name
                            if pJob == jobName or (defJobToCheck and pJob == defJobToCheck) then
                                r.alive[pid] = true
                            end
                        end
                    end
                end
            end

            r.group[jobName] = {}
            if defJob then r.group[defJob] = {} end
            for pid, isAlive in pairs(r.alive) do
                if isAlive then
                    local xP2 = ESX.GetPlayerFromId(pid)
                    if xP2 and xP2[Config.SelectedJob] then
                        local pJob = xP2[Config.SelectedJob].name
                        if pJob == jobName then
                            table.insert(r.group[jobName], pid)
                        elseif defJob and pJob == defJob then
                            table.insert(r.group[defJob], pid)
                        end
                    end
                end
            end

            r._initialCounts = { [jobName] = atkCount }
            if defJob then r._initialCounts[defJob] = defCount2 end

            r.gfActive = true
            r._shrinking = false
            r.gfEndsAt = os.time() + (Config.Rev and Config.Rev.GFFallbackMinutes or 10) * 60

            print(("[territories:pollDefenders] GF STARTED! RevId=%s | ATK=%d | DEF=%d"):format(
                tostring(revId), atkCount, defCount2))

            local gfData = {
                center      = { x = center.x, y = center.y, z = center.z },
                radius      = radius,
                gfRemaining = r.gfEndsAt - os.time(),
                atkJob      = jobName,
                defJob      = defJob or "defenders",
                atkTotal    = atkCount,
                defTotal    = defCount2,
            }
            for pid, isAlive in pairs(r.alive) do
                if isAlive then
                    TriggerClientEvent("revendication:startGF", pid, revId, gfData)
                end
            end

            StartGFServerCheck(revId)

            return
        end

        SetTimeout(5000, pollDefenders)
    end

    pollDefenders()


    SetTimeout(math.floor((Config.Rev.JoinMinutes or 20) * 60 * 1000), function()
        local r = revendication[revId]
        if not r or r.closed or r.gfActive then return end

        local center = vector3(r.zone.x + 0.0, r.zone.y + 0.0, r.zone.z + 0.0)
        local near2 = GetPlayersNear(center, (r.zone.radius or (Config.Rev.DefaultRadius or 60.0)) + 20.0)
        local counts2 = CountPerGroup(near2)

        local defCount = 0
        if defJob then
            defCount = counts2[defJob] or 0
        else
            for gname, cnt in pairs(counts2) do
                if gname ~= jobName then defCount = defCount + cnt end
            end
        end

        if defCount == 0 then
            local winnerJob = jobName
            local tid = r.territoryId
            if tid and TERRITORY_WHITELIST and TERRITORY_WHITELIST[tid] then
                local gid = resolveGroupIdByJob and resolveGroupIdByJob(winnerJob) or nil
                if gid then
                    assignTerritory(tid, gid, 0, ('rev:win:%s:no_defenders'):format(winnerJob))
                    local tp = Config.TerritoryPoints and Config.TerritoryPoints[tid]
                    if tp and tp.activity and tp.points then
                        callAddPoints(winnerJob, tp.activity, tp.points, ("revendication:%s"):format(tid))
                    end
                end
            end
            local atk, def = CollectParticipants(r)
            local lbl = (TERRITORY_META[tid] and TERRITORY_META[tid].label) or r.item or tid
            NotifyList(atk, ("~g~Victoire !~s~ Vous avez gagné la revendication ~y~%s~s~ (aucun défenseur)."):format(lbl))
            NotifyList(def,
                ("~r~Défaite !~s~ La revendication ~y~%s~s~ a été prise par les attaquants (aucun défenseur)."):format(
                    lbl))

            TriggerClientEvent("revendication:removeZone", -1, revId, "no_defenders", defLabel, jobLabel)
            CloseRev(revId, "winner:" .. winnerJob)
            return
        end
    end)
end)

RegisterNetEvent('revendication:setAliveState')
AddEventHandler('revendication:setAliveState', function(revId, isAlive)
    local src = source
    local r = revendication[revId]
    if not r or r.closed then return end

    isAlive = (isAlive == true)
    r.alive = r.alive or {}

    if not isAlive then
        MarkEliminated(revId, src, "mort")
        r.alive[src] = false
        DecideWinnerIfAny(revId)
        return
    end

    if r.eliminated and r.eliminated[src] then
        print(("[Security] Player %s tried to revive in rev %s but is eliminated (%s)"):format(src, revId,
            r.eliminated[src]))
        return
    end

    if r.gfActive then
        r.alive[src] = true
        return
    end

    r.alive[src] = true
end)

RegisterNetEvent("revendication:leaveZone")
AddEventHandler("revendication:leaveZone", function(revId)
    local src = source
    local r = revendication[revId]
    if not r or r.closed then return end

    if r.joinEndsAt and os.time() < r.joinEndsAt and not r.gfActive then
        MarkEliminated(revId, src, "hors_zone")
        r.alive = r.alive or {}
        r.alive[src] = false
        return
    end

    MarkEliminated(revId, src, "hors_zone")
    r.alive = r.alive or {}
    r.alive[src] = false
    DecideWinnerIfAny(revId)
end)


RegisterCommand("resetcooldown", function(src, args, raw)
    if src ~= 0 then
        local xP = ESX.GetPlayerFromId(src)
        if not xP or (xP.getGroup and xP.getGroup() ~= "admin") then
            return TriggerClientEvent('revendication:notify', src, "~r~Vous n'avez pas la permission.")
        end
    end

    deleteAllCooldowns()

    print("[territories] Tous les cooldowns ont été réinitialisés par " .. (src == 0 and "console" or GetPlayerName(src)))

    if src ~= 0 then
        TriggerClientEvent('revendication:notify', src, "~g~Tous les cooldowns d'attaque ont été réinitialisés !")
    end
end, false)

AddEventHandler("playerDropped", function(reason)
    local src = source
    if not revendication then return end

    for revId, r in pairs(revendication) do
        if r and not r.closed then
            local involved = false
            if r.alive and r.alive[src] then
                involved = true
            elseif r.group then
                for gName, list in pairs(r.group) do
                    for _, pid in ipairs(list) do
                        if pid == src then
                            involved = true
                            break
                        end
                    end
                end
            end

            if involved then
                MarkEliminated(revId, src, "deconnexion")
                DecideWinnerIfAny(revId)
            end
        end
    end
end)
