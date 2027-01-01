Splayer = {}
online = {}
player_data = {}
staffOnline = {}
local isDataLoaded = false

-- ============================================================
-- Report HUD stats : UN SEUL passage sur la liste des joueurs
-- toutes les 3s, calcule tous les compteurs d'un coup, et les
-- POUSSE aux staffs connectés (au lieu que chaque client staff
-- vienne les redemander individuellement). Le coût ne dépend
-- donc plus du nombre de staffs qui regardent le HUD.
-- ============================================================
local jobGroupsForHud = {
    pn   = "police",
    pm   = "municipale",
    gn   = "gn",
    bspp = "pompier",
    chu  = "ambulance",
}

local staffGroups = { ["f"] = true, ["gm"] = true, ["gs"] = true, ["m"] = true }
local cmGroups = { ["cm"] = true, ["cm+"] = true, ["cmplus"] = true }

-- Optimisation (profiler) : avant, ESX.GetPlayerFromId() était appelé pour CHAQUE joueur
-- à chaque calcul (≈ 50 ms de blocage). Maintenant on garde le métier de chacun en mémoire,
-- mis à jour par les événements ESX : le calcul ne touche plus du tout à ESX.
local hudJob1, hudJob2 = {}, {}   -- [src] = nom du job / job2

local function hudSet(src, job, job2)
    src = tonumber(src); if not src then return end
    if job then hudJob1[src] = job.name end
    if job2 then hudJob2[src] = job2.name end
end

AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    if type(xPlayer) == 'table' then hudSet(src, xPlayer.job, xPlayer.job2) end
end)
AddEventHandler('esx:setJob', function(src, job) hudSet(src, job, nil) end)
AddEventHandler('esx:setJob2', function(src, job2) hudSet(src, nil, job2) end)
AddEventHandler('playerDropped', function()
    hudJob1[source], hudJob2[source] = nil, nil
end)

-- au démarrage / restart : un seul scan, 1 joueur par frame
CreateThread(function()
    Wait(5000)
    for _, pid in ipairs(GetPlayers()) do
        local id = tonumber(pid)
        local xPlayer = ESX.GetPlayerFromId(id)
        if xPlayer then hudSet(id, xPlayer.job, xPlayer.job2 or (xPlayer.getJob2 and xPlayer.getJob2())) end
        Wait(0)
    end
end)

local hudByJob = {}
for key, name in pairs(jobGroupsForHud) do hudByJob[name] = key end

local function computeReportHudStats()
    local stats = { joueurs = 0, pn = 0, pm = 0, gn = 0, bspp = 0, chu = 0, illegal = 0 }
    stats.joueurs = GetNumPlayerIndices()

    for _, name in pairs(hudJob1) do
        local key = hudByJob[name]
        if key then stats[key] = stats[key] + 1 end
    end
    for _, name in pairs(hudJob2) do
        if name and name ~= "unemployed2" then stats.illegal = stats.illegal + 1 end
    end

    local staffCount, cmCount = 0, 0
    for src in pairs(staffOnline) do
        do
            local data = Splayer:get(src)   -- données wolf-admin locales (plus d'appel ESX)
            if data and data.group then
                local group = string.lower(data.group)
                if staffGroups[group] then
                    staffCount = staffCount + 1
                elseif cmGroups[group] then
                    cmCount = cmCount + 1
                end
            end
        end
    end
    stats.staff = staffCount
    stats.cm = cmCount

    return stats
end

CreateThread(function()
    while true do
        Wait(60000)
        local stats = computeReportHudStats()
        for src in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:reportHudStats", src, stats)
        end
    end
end)

-- Rafraîchissement immédiat à la demande (ex: première ouverture du HUD),
-- sans attendre le prochain cycle de la minute.
RegisterNetEvent("WolfAdmin:requestHudStats")
AddEventHandler("WolfAdmin:requestHudStats", function()
    local src = source
    if staffOnline[src] then
        TriggerClientEvent("WolfAdmin:reportHudStats", src, computeReportHudStats())
    end
end)

local function ensureLogTables(data)
    data.logs = data.logs or {}
    data.logs.report = data.logs.report or {}
    data.logs.ban = data.logs.ban or {}
    data.logs.kick = data.logs.kick or {}
    data.logs.jail = data.logs.jail or {}
    data.logs.warn = data.logs.warn or {}
    data.logs.note = data.logs.note or {}
    data.logs.screenshot = data.logs.screenshot or {}
end

local function safe_datetime(s, fallback)
    if type(s) == 'string' and #s >= 19 then return s end
    if type(s) == 'number' then return os.date("%Y-%m-%d %H:%M:%S", math.floor(s / 1000)) end
    return fallback or os.date("%Y-%m-%d %H:%M:%S")
end

local function safe_int(n, fallback)
    if type(n) ~= 'number' then
        return fallback or 0
    end
    return math.floor(n)
end

local function loadLogs(identifier, data)
    ensureLogTables(data)
    local logs = MySQL.Sync.fetchAll('SELECT * FROM wolfadmin_logs WHERE identifier = ?', { identifier })

    for _, log in ipairs(logs) do
        local logType = log.type
        local entry = {
            date = safe_datetime(log.date),
            reason = log.reason,
            admin = log.admin,
        }

        if logType == 'jail' then
            entry.temps = log.content
        elseif logType == 'ban' then
            entry.time = log.content
        elseif logType == 'screenshot' then
            entry.screenshot = log.content
        elseif logType == 'note' then
            entry.note = log.content
        elseif logType == 'warn' then
            entry.raison = log.reason
        end

        if data.logs[logType] then
            table.insert(data.logs[logType], entry)
        end
    end
end

function Splayer:addLog(id, type, logData)
    local identifier = extrac(id)
    if not identifier then
        if player_data[id] then identifier = id else return end
    end

    local player = player_data[identifier]
    if not player then return end

    ensureLogTables(player)
    if not player.logs[type] then player.logs[type] = {} end
    table.insert(player.logs[type], logData)

    local content = nil
    if type == 'jail' then content = logData.temps end
    if type == 'ban' then content = logData.time end
    if type == 'screenshot' then content = logData.screenshot end
    if type == 'note' then content = logData.note end

    local reason = logData.reason or logData.raison or ""
    local admin = logData.admin or ""
    local dateStr = logData.date or os.date("%Y-%m-%d %H:%M:%S")

    MySQL.insert('INSERT INTO wolfadmin_logs (identifier, type, admin, date, content, reason) VALUES (?, ?, ?, ?, ?, ?)',
        {
            identifier, type, admin, dateStr, content, reason
        })

    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:player:update", sourceStaff, identifier, player)
    end
end

local function persistPlayer(identifier)
    local data = player_data[identifier]
    if not data then return end

    local now             = os.date("%Y-%m-%d %H:%M:%S")
    local lastConnection  = safe_datetime(data.last_connection, now)
    local firstConnection = safe_datetime(data.first_connection, lastConnection)

    MySQL.insert(
        'INSERT INTO wolfadmin_players (identifier, name, group_name, data, last_connection, first_connection, last_id, jail, jail_start, jail_end, jail_remaining, jail_reason) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE name = VALUES(name), group_name = VALUES(group_name), last_connection = VALUES(last_connection), first_connection = VALUES(first_connection), last_id = VALUES(last_id), jail = VALUES(jail), jail_start = VALUES(jail_start), jail_end = VALUES(jail_end), jail_remaining = VALUES(jail_remaining), jail_reason = VALUES(jail_reason)',
        {
            identifier,
            data.name or "",
            data.group or "user",
            "",
            lastConnection,
            firstConnection,
            safe_int(data.last_id or 0, 0),
            data.jail and 1 or 0,
            safe_int(data.jail_start or 0, 0),
            safe_int(data.jail_end or 0, 0),
            safe_int(data.jail_remaining or 0, 0),
            type(data.reason) == "string" and data.reason or ""
        }
    )
end

-- Optimisation (profiler) : l'identifiant de chaque joueur est gardé en mémoire
-- au lieu de redemander l'objet joueur complet à ESX à chaque appel.
local idCache = {}
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    src = tonumber(src)
    if src then idCache[src] = type(xPlayer) == 'table' and xPlayer.identifier or nil end
end)
AddEventHandler('esx:playerLogout', function(src) src = tonumber(src); if src then idCache[src] = nil end end)
AddEventHandler('playerDropped', function() idCache[source] = nil end)

extrac = function(s)
    if not s then return nil end
    if type(s) == 'string' and string.len(s) > 5 then return s end -- Assume it's already an identifier
    local n = tonumber(s)
    if n and idCache[n] then return idCache[n] end
    local xPlayer = ESX.GetPlayerFromId(s)
    if xPlayer then
        if n then idCache[n] = xPlayer.identifier end
        return xPlayer.identifier
    end
    return nil
end

function extractIdentifier(src)
    return ESX.GetPlayerFromId(src).identifier
end

function Splayer:get(id)
    return player_data[extrac(id)]
end

function Splayer:set(id, data)
    player_data[extrac(id)] = data
end

function Splayer:get_all()
    return player_data
end

function Splayer:register(s, data)
    player_data[extrac(s)] = data
    Splayer:set_online(s)
    Splayer:save(extrac(s))
    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:player:register", sourceStaff, extrac(s), data)
    end
end

function Splayer:unregister(id)
    player_data[extrac(id)] = nil
end

function Splayer:save(identifier)
    if identifier then
        persistPlayer(identifier)
        return
    end

    for id, _ in pairs(player_data) do
        persistPlayer(id)
    end
end

function Splayer:load()
    local rows = MySQL.Sync.fetchAll('SELECT * FROM wolfadmin_players', {})

    for _, row in ipairs(rows) do
        local decoded = {}

        if row.data and row.data ~= "" and row.data ~= "{}" and row.data ~= "[]" then
            local ok, payload = pcall(json.decode, row.data)
            if ok and type(payload) == "table" then
                if payload.logs then
                    for logType, logList in pairs(payload.logs) do
                        for _, logEntry in ipairs(logList) do
                            local content = nil
                            if logType == 'jail' then content = logEntry.temps end
                            if logType == 'ban' then content = logEntry.time end
                            if logType == 'screenshot' then content = logEntry.screenshot end
                            if logType == 'note' then content = logEntry.note end

                            local reason = logEntry.reason or logEntry.raison or ""
                            local admin = logEntry.admin or ""
                            local dateStr = logEntry.date or os.date("%Y-%m-%d %H:%M:%S")

                            MySQL.insert(
                                'INSERT INTO wolfadmin_logs (identifier, type, admin, date, content, reason) VALUES (?, ?, ?, ?, ?, ?)',
                                {
                                    row.identifier, logType, admin, dateStr, content, reason
                                })
                        end
                    end
                end
                MySQL.update('UPDATE wolfadmin_players SET data = "" WHERE identifier = ?', { row.identifier })
            end
        end

        decoded.identifier = row.identifier
        decoded.name = row.name
        decoded.group = row.group_name or "user"
        decoded.last_connection = safe_datetime(row.last_connection)
        decoded.first_connection = safe_datetime(row.first_connection)
        decoded.last_id = row.last_id
        decoded.jail = row.jail == 1
        decoded.jail_start = row.jail_start
        decoded.jail_end = row.jail_end
        decoded.jail_remaining = row.jail_remaining
        decoded.reason = row.jail_reason or ""

        ensureLogTables(decoded)
        loadLogs(row.identifier, decoded)

        player_data[row.identifier] = decoded
    end
    isDataLoaded = true
end

function Splayer:get_online()
    return online
end

-- ParislifeRP : renvoie l'ID serveur du joueur SEULEMENT s'il est vraiment connecté avec ce compte.
-- (les ID serveur sont réutilisés : « last_id » peut désigner un AUTRE joueur connecté avec le même ID ;
--  sans cette vérification, modifier un joueur hors ligne écrasait les infos du joueur qui avait repris son ID)
function WolfAdmin_OnlineSrc(identifier, data)
    data = data or player_data[identifier]
    local id = data and data.last_id
    if not id or not online[id] then return nil end
    if extrac(id) ~= identifier then return nil end
    return id
end

function Splayer:set_online(id)
    local identifier = extrac(id)
    -- ParislifeRP : répare une fiche partagée / écrasée par un autre joueur (ancien bug du last_id)
    local entry = player_data[identifier]
    if entry and entry.identifier and entry.identifier ~= identifier then
        local copy = {}
        for k, v in pairs(entry) do copy[k] = v end
        copy.identifier = identifier
        player_data[identifier] = copy
    end
    -- pseudo toujours à jour avec le pseudo FiveM actuel du joueur
    if player_data[identifier] then
        local fivemName = GetPlayerName(id)
        if fivemName and fivemName ~= '' then player_data[identifier].name = fivemName end
    end
    -- ParislifeRP : un joueur n'a qu'un seul ID en ligne. On retire une ancienne entrée laissée
    -- par une session précédente (crash puis reconnexion avec un nouvel ID).
    for oldId, entryOnline in pairs(online) do
        if oldId ~= id and entryOnline and entryOnline.identifier == identifier then
            online[oldId] = nil
        end
    end
    online[id] = player_data[identifier]
    player_data[identifier].last_connection = os.date("%Y-%m-%d %H:%M:%S")
    player_data[identifier].last_id = id
    player_data[identifier].esx = getESXdata(id)
    print(("[WolfAdmin][rpname-debug] source %s : rp_name premier passage = '%s'"):format(id,
        tostring(player_data[identifier].esx.rp_name)))
    Splayer:save(identifier)
    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:player:online", sourceStaff, id, player_data[identifier])
    end
end

-- ESX déclenche cet événement une seule fois par connexion, précisément
-- quand les données du joueur (identité comprise) sont prêtes. On s'en sert
-- pour corriger rp_name si le premier passage (ci-dessus) était trop tôt.
-- Comme cet événement peut arriver avant que wolf-admin ait fini
-- d'initialiser ses propres données pour ce joueur, on attend que ce soit
-- prêt au lieu d'abandonner silencieusement.
AddEventHandler("esx:playerLoaded", function(source)
    local src = tonumber(source)
    if not src then return end

    print(("[WolfAdmin][rpname-debug] esx:playerLoaded reçu pour source %s"):format(src))

    Citizen.CreateThread(function()
        local identifier = nil
        for _ = 1, 100 do
            local ok, id = pcall(extractIdentifier, src)
            if ok and id then
                identifier = id
                break
            end
            Citizen.Wait(100)
        end
        if not identifier then
            print(("[WolfAdmin][rpname-debug] source %s : identifiant introuvable après 10s, abandon"):format(src))
            return
        end
        print(("[WolfAdmin][rpname-debug] source %s : identifiant = %s"):format(src, identifier))

        for _ = 1, 100 do
            if player_data[identifier] then break end
            Citizen.Wait(100)
        end
        if not player_data[identifier] then
            print(("[WolfAdmin][rpname-debug] source %s : player_data jamais apparu après 10s, abandon"):format(src))
            return
        end

        player_data[identifier].esx = getESXdata(src)
        Splayer:save(identifier)
        print(("[WolfAdmin][rpname-debug] source %s : rp_name recalculé = '%s'"):format(src,
            tostring(player_data[identifier].esx.rp_name)))
        TriggerClientEvent("WolfAdmin:player:refreshMy", src, player_data[identifier])
        for sourceStaff, _ in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:player:online", sourceStaff, src, player_data[identifier])
        end
    end)
end)

function Splayer:set_offline(data, src)
    -- ParislifeRP : on libère l'ID qui se déconnecte vraiment (src), pas le dernier ID connu du joueur
    if src then online[src] = nil end
    if not data then
        return
    end
    src = src or data.last_id
    online[src] = nil
    -- reconnecté entre-temps avec un autre ID (crash puis reconnexion) : il reste en ligne sous ce nouvel ID
    if data.last_id and data.last_id ~= src and online[data.last_id] and online[data.last_id].identifier == data.identifier then
        return
    end
    data.last_connection = os.date("%Y-%m-%d %H:%M:%S")
    Splayer:save(data.identifier)
    for sourceStaff, _ in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:player:offline", sourceStaff, data)
    end
end

function Splayer:update(id, data)
    local identifier = extrac(id)
    if not identifier and player_data[id] then identifier = id end

    if identifier then
        player_data[identifier] = data
        for sourceStaff, _ in pairs(staffOnline) do
            TriggerClientEvent("WolfAdmin:player:update", sourceStaff, identifier, data)
        end
        Splayer:save(identifier)
    end
end

RegisterServerCallback("WolfAdmin:player:get", function(source, cb)
    if not isStaff(source) then
        return cb({}, {})
    end

    local currentIdByIdentifier = {}
    for serverId, data in pairs(online) do
        if data and data.identifier then
            currentIdByIdentifier[data.identifier] = serverId
        end
    end

    local lightData = {}
    for id, data in pairs(player_data) do
        local entry = {}
        for k, v in pairs(data) do
            if k ~= "logs" then
                entry[k] = v
            end
        end
        if not entry.jail_count then
            entry.jail_count = data.jail_count or (data.logs and data.logs.jail and #data.logs.jail) or 0
        end
        local currentId = currentIdByIdentifier[id]
        if currentId then
            entry.last_id = currentId
        end
        lightData[id] = entry
    end

    cb(lightData, Splayer:get_online())
end)

RegisterServerCallback("WolfAdmin:player:getDetails", function(source, cb, identifier)
    cb(Splayer:get(identifier))
end)

RegisterServerCallback("WolfAdmin:player:getByServerId", function(source, cb, targetId)
    local numericId = tonumber(targetId)
    if not numericId then
        cb(nil)
        return
    end

    local ok, identifier = pcall(extractIdentifier, numericId)
    if ok and identifier and player_data[identifier] then
        player_data[identifier].esx = getESXdata(numericId)
        Splayer:save(identifier)
        cb(player_data[identifier])
    else
        cb(nil)
    end
end)

RegisterServerCallback("WolfAdmin:player:getmy", function(source, cb)
    local identifier = extrac(source)
    if player_data[identifier] then
        player_data[identifier].esx = getESXdata(source)
        Splayer:save(identifier)
    end
    cb(player_data[identifier])
end)


AddEventHandler("playerDropped", function(reason)
    local src = source
    -- ParislifeRP : avant, si ESX avait déjà retiré le joueur, on abandonnait ici sans libérer son ID :
    -- le joueur suivant qui recevait ce numéro apparaissait sous le nom de l'ancien dans le menu staff.
    local entryOnline = online[src]
    local identifier = (entryOnline and entryOnline.identifier) or extrac(src)

    if staffOnline[src] then
        staffOnline[src] = nil
        syncRealStaffStatus()
    end

    local player = online[src]
    if player and (player.jail or (player.jail_remaining and player.jail_remaining > 0)) then
        local now = os.time()
        if player.jail_end then
            local remainingTime = math.max(0, player.jail_end - now)
            print("[WolfAdmin] Sauvegarde Jail Déconnexion - Source: " .. src .. " - Remaining: " .. remainingTime)
            player.jail_remaining = remainingTime

            if remainingTime > 0 then
                player.jail = true
            end

            Splayer:save(player.identifier)

            print("[Admin]:  Le joueur " ..
                src .. " s'est déconnecté avec " .. remainingTime .. " secondes restantes en prison.")
        end
    end

    local data = identifier and player_data[identifier] or entryOnline
    Splayer:set_offline(data, src)
end)

function checkIsOnTheTable(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    return player_data[xPlayer.identifier] ~= nil
end

function checkJail(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return false
    end

    local data = player_data[xPlayer.identifier]
    return data and (data.jail or (data.jail_remaining and data.jail_remaining > 0)) or false
end

function isStaff(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end

    local data = player_data[xPlayer.identifier]
    if not data then return false end

    if data.group ~= "user" then
        return true
    else
        return false
    end
end

RegisterCommand("unjail", function(source, args, rawCommand)
    if staffOnline[source] or source == 0 then
        local xPlayer = ESX.GetPlayerFromId(args[1])
        if xPlayer then
            local playerPed = GetPlayerPed(xPlayer.source)
            if playerPed then
                player_data[xPlayer.identifier].jail = false
                player_data[xPlayer.identifier].jail_end = 0
                player_data[xPlayer.identifier].jail_remaining = 0
                player_data[xPlayer.identifier].reason = ""
                player_data[xPlayer.identifier].jail_admin = nil
                player_data[xPlayer.identifier].jail_admin_grade = nil
                player_data[xPlayer.identifier].jail_start = 0
                Splayer:save(xPlayer.identifier)
                TriggerClientEvent("WolfAdmin:unJail", xPlayer.source)
                SetEntityCoords(playerPed, WolfAdmin.JailCoords.out.x, WolfAdmin.JailCoords.out.y,
                    WolfAdmin.JailCoords.out.z)
            end
        end
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:unJail", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerPed = GetPlayerPed(source)
    local actualTime = os.time()
    local playerInfo = player_data[xPlayer.identifier]
    if not playerInfo then
        return
    end

    local endJail = playerInfo.jail_end or 0
    local remainingTime = endJail - actualTime

    if remainingTime < 3 then
        playerInfo.jail = false
        playerInfo.jail_end = 0
        playerInfo.jail_remaining = 0
        playerInfo.reason = ""
        playerInfo.jail_admin = nil
        playerInfo.jail_admin_grade = nil
        playerInfo.jail_start = 0
        Splayer:save(xPlayer.identifier)
        SetEntityCoords(playerPed, WolfAdmin.JailCoords.out.x, WolfAdmin.JailCoords.out.y, WolfAdmin.JailCoords.out.z)
    end
end)

local checkConnectionKey = "WolfAdmin:player:ckeck:connection"

exports["wolf-admin"]:GetAllPlayer(checkConnectionKey, function(source)
    CreateThread(function()
        while not isDataLoaded do
            Wait(100)
        end

        if not checkIsOnTheTable(source) then
            local playerName = GetPlayerName(source)
            local identifier = extrac(source)
            if not identifier then
                return DropPlayer(source, "You need to have a steam account to play on this server")
            end
            if not playerName then
                return DropPlayer(source, "Your steam account is not linked to your FiveM account")
            end

            local currentDateTime = os.date("%Y-%m-%d %H:%M:%S")
            local data = {
                name = playerName,
                identifier = identifier,
                last_connection = currentDateTime,
                first_connection = currentDateTime, -- Correction de "frist_connection"
                last_id = source,
                group = "user",
                logs = {
                    report = {},
                    ban = {},
                    kick = {},
                    jail = {},
                    warn = {},
                    note = {},
                    screenshot = {},
                },
            }

            Splayer:register(source, data)
            return
        end

        if isStaff(source) then
            staffOnline[source] = true
            syncRealStaffStatus()
        end

        if checkJail(source) then
            local xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer then
                local player = Splayer:get(source)
                local now = os.time()
                player.jail_start = now
                player.jail_end = now + (player.jail_remaining or 0)

                TriggerClientEvent('WolfShield:showAdvancedNotification', source,
                    Lang['title_adv_notif'],
                    Lang['subtitle_adv_notif'],
                    "Vous avez été mis en prison avant votre déconnexion",
                    'CHAR_PARISLIFE', 1)

                local jailCoords = WolfAdmin.JailCoords.enter
                SetEntityCoords(GetPlayerPed(source), jailCoords.x, jailCoords.y, jailCoords.z)
                -- staff qui a mis le jail (sinon : dernier jail de l'historique)
                local jailAdmin = player.jail_admin
                if not jailAdmin and player.logs and player.logs.jail and #player.logs.jail > 0 then
                    jailAdmin = player.logs.jail[#player.logs.jail].admin
                end
                TriggerClientEvent("WolfAdmin:TpPrison", source, player.jail_remaining or 0, jailCoords, player.reason,
                    player.jail_end, now, jailAdmin, player.jail_admin_grade)

                Splayer:update(source, player)
            end
        end

        Splayer:set_online(source)
    end)
end)

function getRealStaffCount()
    local count = 0
    for src, _ in pairs(staffOnline) do
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            local data = player_data[xPlayer.identifier]
            if data and data.group ~= "user" and data.group ~= "mtnoir" then
                count = count + 1
            end
        end
    end
    return count
end

function syncRealStaffStatus()
    local count = getRealStaffCount()
    local isAvailable = count > 0
    for src, _ in pairs(staffOnline) do
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            local data = player_data[xPlayer.identifier]
            if data and data.group == "mtnoir" then
                TriggerClientEvent("WolfAdmin:syncRealStaffStatus", src, isAvailable)
            end
        end
    end
end

MySQL.ready(function()
    Splayer:load()
end)
