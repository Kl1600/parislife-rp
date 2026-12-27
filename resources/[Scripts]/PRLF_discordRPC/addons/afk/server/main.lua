Core.RegisterAddon("afk", "server")

-- =====================================================================
--  Addon « afk » de PRLF_discordRPC : zone AFK (serveur)
--  - instance à part (routing bucket), retour à la position d'avant en sortant
--  - gain toutes les X min, multiplicateur qui monte à chaque heure SANS interruption
--  - plafond d'heures payées par jour
--  - déconnexion / redémarrage : le joueur est remis à sa position d'avant à sa reconnexion
-- =====================================================================
local Config = ConfigAfk
local ESX = exports['es_extended']:getSharedObject()

-- notification au joueur : dNotif (style Parislife) si lancé, sinon ESX
local function notify(src, msg, _, time)
    if GetResourceState('dNotif') == 'started' then
        TriggerClientEvent('dNotif:SendBrandNotif', src, tostring(msg or ''), time or 5000, Config.NotifTitle or 'Zone AFK')
    else
        TriggerClientEvent('esx:showNotification', src, tostring(msg or ''))
    end
end

local sessions = {} -- [src] = { identifier, enteredAt, minutes, earned, prev = {x,y,z,h} }

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_afk` (
            `identifier` VARCHAR(60) NOT NULL,
            `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL, `h` FLOAT NOT NULL DEFAULT 0,
            `entered_at` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_afk_daily` (
            `identifier` VARCHAR(60) NOT NULL,
            `day`        DATE        NOT NULL,
            `minutes`    INT         NOT NULL DEFAULT 0,
            `earned`     INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `day`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_afk_zone` (
            `id`     INT      NOT NULL,
            `points` LONGTEXT NOT NULL,
            PRIMARY KEY (`id`)
        )
    ]])
    local raw = MySQL.scalar.await('SELECT `points` FROM `prlf_afk_zone` WHERE `id` = 1')
    local ok, pts = pcall(json.decode, raw or '[]')
    AfkZonePoints = ok and type(pts) == 'table' and pts or {}
    print(('[afk] limites de la zone : %s'):format(#AfkZonePoints >= 3 and (#AfkZonePoints .. ' points') or ('aucune (rayon de ' .. (Config.Radius or 60) .. ' m)')))
    TriggerClientEvent('prlf_afk:zone', -1, AfkZonePoints)
    SetRoutingBucketPopulationEnabled(Config.Bucket, false)  -- pas de PNJ dans la zone
    SetRoutingBucketEntityLockdownMode(Config.Bucket, 'strict') -- personne ne fait apparaître de véhicule / objet
end)

local function money(v)
    local s = tostring(math.floor(v or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (s:gsub('^ ', '')) .. ' €'
end

-- 1.25 -> « 1,25 » ; 3.0 -> « 3 »
local function mult(v) return (('%g'):format(v):gsub('%.', ',')) end

local function multiplier(minutes)
    local m = 1.0 + (Config.StepPerHour or 0.25) * math.floor(minutes / 60)
    return math.min(m, Config.MaxMultiplier or 3.0)
end

-- « jour AFK » : décalé de (24 - heure du versement) heures, pour que la semaine du classement
-- se termine pile le dimanche à l'heure du versement (20 h) et que la suivante commence aussitôt
AFK_SHIFT = 24 - (((Config.Weekly or {}).PayHour) or 20)
local function afkDay() return ('DATE(NOW() + INTERVAL %d HOUR)'):format(AFK_SHIFT) end

local function todayStats(identifier)
    local r = MySQL.single.await(('SELECT `minutes`, `earned` FROM `prlf_afk_daily` WHERE `identifier` = ? AND `day` = %s'):format(afkDay()), { identifier })
    return tonumber(r and r.minutes) or 0, tonumber(r and r.earned) or 0
end

-- plafond journalier (0 = illimité)
local function capMinutes() return (Config.MaxHoursPerDay or 0) > 0 and Config.MaxHoursPerDay * 60 or math.huge end

local function state(src)
    local s = sessions[src]
    if not s then return nil end
    local every = Config.PayEveryMinutes or 10
    local base = Config.BaseHourly or 600
    local m = multiplier(s.minutes)
    local maxM = Config.MaxMultiplier or 3.0
    local step = Config.StepPerHour or 0.25
    -- minutes avant le multiplicateur maximum
    local hoursToMax = math.max(0, math.ceil((maxM - 1.0) / step))
    local maxIn = math.max(0, hoursToMax * 60 - s.minutes)
    return {
        minutes = s.minutes,
        multiplier = m,
        nextMultiplier = math.min(maxM, m + step),
        maxMultiplier = maxM,
        maxIn = maxIn,
        base = base,
        hourly = math.floor(base * m),
        nextHourly = math.floor(base * math.min(maxM, m + step)),
        earned = s.earned,
        dayEarned = s.dayEarned,
        nextPayIn = every - (s.minutes % every),
        nextPay = math.floor(base / 60 * every * m),
        every = every,
        dayMinutes = s.dayMinutes,
        capReached = s.dayMinutes >= capMinutes(),
        capHours = Config.MaxHoursPerDay or 0,
    }
end

local function sendState(src)
    TriggerClientEvent('prlf_afk:state', src, state(src))
    -- montant au-dessus de la tête (vu par tous les joueurs de la zone AFK)
    local st = sessions[src]
    Player(src).state:set('prlfAfk', st and { earned = st.earned, mult = multiplier(st.minutes) } or nil, true)
end

-- ====== Entrer ======
local function enter(src, check)
    local x = ESX.GetPlayerFromId(src)
    if not x or sessions[src] then return end
    if type(check) ~= 'table' then check = {} end
    if check.dead then return notify(src, "~r~Impossible d'aller en zone AFK : tu es inconscient.", 'Zone AFK', 5000) end
    if check.cuffed then return notify(src, "~r~Impossible d'aller en zone AFK : tu es menotté.", 'Zone AFK', 5000) end
    if check.vehicle then return notify(src, "~r~Descends de ton véhicule pour aller en zone AFK.", 'Zone AFK', 5000) end
    if check.hurt then return notify(src, ("~r~Tu as été blessé récemment, attends %d secondes."):format(Config.DamageCooldown or 60), 'Zone AFK', 5000) end
    for _, j in ipairs(Config.BlockedJobsOnDuty or {}) do
        if x.job and x.job.name == j and x.job.onDuty == true then -- seulement si le service est géré et actif
            return notify(src, "~r~Quitte ton service avant d'aller en zone AFK.", 'Zone AFK', 5000)
        end
    end

    local ped = GetPlayerPed(src)
    local c, h = GetEntityCoords(ped), GetEntityHeading(ped)
    -- seule façon d'entrer : le PNJ d'accueil (vérifié par le serveur, impossible à contourner)
    local nearEntry = false
    for _, p in ipairs(Config.EntryPoints or {}) do
        if #(c - p) <= (Config.EntryDistance or 2.0) + 3.0 then nearEntry = true break end
    end
    if not nearEntry then
        return notify(src, "Pour rejoindre la zone AFK, va voir le ~b~PNJ « Zone AFK »~s~.", 'Zone AFK', 6000)
    end
    MySQL.insert.await('INSERT INTO `prlf_afk` (`identifier`, `x`, `y`, `z`, `h`, `entered_at`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `x` = VALUES(`x`), `y` = VALUES(`y`), `z` = VALUES(`z`), `h` = VALUES(`h`), `entered_at` = VALUES(`entered_at`)',
        { x.identifier, c.x, c.y, c.z, h, os.time() })
    local dayMin, dayEarned = todayStats(x.identifier)
    sessions[src] = { identifier = x.identifier, enteredAt = os.time(), minutes = 0, earned = 0, dayMinutes = dayMin, dayEarned = dayEarned,
        prev = { x = c.x, y = c.y, z = c.z, h = h } }

    SetPlayerRoutingBucket(src, Config.Bucket)
    if Config.MuteVoice then MumbleSetPlayerMuted(src, true) end -- ne peut plus parler
    TriggerEvent('prlf_afk:entered', src)
    TriggerClientEvent('prlf_afk:enter', src, Config.Spawn)
    sendState(src)
    local s = state(src)
    notify(src, s.capReached
        and ("Bienvenue en zone AFK.\nTu as déjà atteint les ~r~%d h payées~s~ aujourd'hui.\nPlus de gain AFK avant demain."):format(s.capHours)
        or ("Bienvenue en zone AFK !\n~g~%s / h~s~, multiplié à chaque heure sans interruption (jusqu'à ×%s).\n~b~/%s~s~ pour sortir.")
            :format(money(Config.BaseHourly), mult(Config.MaxMultiplier), Config.Command), 'Zone AFK', 9000)
end

-- ====== Sortir ======
local function leave(src, silent)
    local s = sessions[src]
    if not s then return end
    sessions[src] = nil
    Player(src).state:set('prlfAfk', nil, true)
    if Config.MuteVoice then MumbleSetPlayerMuted(src, false) end
    SetPlayerRoutingBucket(src, 0)
    MySQL.update('DELETE FROM `prlf_afk` WHERE `identifier` = ?', { s.identifier })
    TriggerClientEvent('prlf_afk:leave', src, s.prev)
    if not silent then
        local h, m = math.floor(s.minutes / 60), s.minutes % 60
        notify(src, ("Tu quittes la zone AFK après ~b~%dh%02d~s~.\n~g~%s~s~ gagnés.\nÀ bientôt !"):format(h, m, money(s.earned)), 'Zone AFK', 8000)
    end
end

-- Le joueur est-il physiquement dans la zone AFK (instance AFK ou près du point d'arrivée) ?
local function isInAfkArea(src)
    if GetPlayerRoutingBucket(src) == Config.Bucket then return true end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    local sp = Config.Spawn
    return #(GetEntityCoords(ped) - vector3(sp.x, sp.y, sp.z)) <= math.max(300.0, (Config.Radius or 60.0) * 3)
end

-- Sortie de secours : le joueur est dans la zone mais le serveur n'a plus sa session
-- (reconnexion, restart, session perdue...). On le ramène à sa position d'avant si on l'a,
-- sinon devant le PNJ d'accueil.
local function rescue(src)
    local x = ESX.GetPlayerFromId(src)
    local dest
    if x then
        local row = MySQL.single.await('SELECT `x`, `y`, `z`, `h` FROM `prlf_afk` WHERE `identifier` = ?', { x.identifier })
        if row then
            dest = { x = row.x, y = row.y, z = row.z, h = row.h }
            MySQL.update('DELETE FROM `prlf_afk` WHERE `identifier` = ?', { x.identifier })
        end
    end
    if not dest then
        local pc = Config.Ped and Config.Ped.Coords
        local ep = (Config.EntryPoints or {})[1]
        if pc then dest = { x = pc.x, y = pc.y, z = pc.z, h = (pc.w or 0.0) + 180.0 }
        elseif ep then dest = { x = ep.x, y = ep.y, z = ep.z, h = 0.0 } end
    end
    Player(src).state:set('prlfAfk', nil, true)
    SetPlayerRoutingBucket(src, 0)
    MumbleSetPlayerMuted(src, false)
    TriggerClientEvent('prlf_afk:leave', src, dest)
    notify(src, "Tu quittes la zone AFK.\nÀ bientôt !", 'Zone AFK', 6000)
end

RegisterNetEvent('prlf_afk:toggle', function(check)
    local src = source
    if sessions[src] then return leave(src) end
    -- pas de session mais bien dans la zone : /afk doit TOUJOURS permettre de sortir
    if isInAfkArea(src) then return rescue(src) end
    enter(src, check)
end)

-- demandé par le client quand il se retrouve dans la zone sans être en AFK (après une reconnexion par ex.)
RegisterNetEvent('prlf_afk:rescue', function()
    local src = source
    if sessions[src] or not isInAfkArea(src) then return end
    rescue(src)
end)

-- ====== Gains (chaque minute) ======
CreateThread(function()
    while true do
        Wait(60000)
        local every = Config.PayEveryMinutes or 10
        local capMin = capMinutes()
        for src, s in pairs(sessions) do
            if not GetPlayerName(src) then
                sessions[src] = nil
            else
                s.minutes = s.minutes + 1
                local counted = s.dayMinutes < capMin
                if counted then
                    s.dayMinutes = s.dayMinutes + 1
                    MySQL.insert(('INSERT INTO `prlf_afk_daily` (`identifier`, `day`, `minutes`) VALUES (?, %s, 1) ON DUPLICATE KEY UPDATE `minutes` = `minutes` + 1'):format(afkDay()),
                        { s.identifier })
                end
                if s.minutes % every == 0 and counted then
                    -- multiplicateur de l'heure qui vient de s'écouler
                    local pay = math.floor((Config.BaseHourly or 600) / 60 * every * multiplier(s.minutes - 1))
                    local x = ESX.GetPlayerFromId(src)
                    if x and pay > 0 then
                        x.addAccountMoney(Config.Account or 'bank', pay)
                        s.earned = s.earned + pay
                        s.dayEarned = (s.dayEarned or 0) + pay
                        MySQL.update(('UPDATE `prlf_afk_daily` SET `earned` = `earned` + ? WHERE `identifier` = ? AND `day` = %s'):format(afkDay()), { pay, s.identifier })
                        TriggerClientEvent('prlf_afk:paid', src, pay)
                    end
                end
                if s.minutes % 60 == 0 and multiplier(s.minutes) > multiplier(s.minutes - 1) then
                    notify(src, ("Une heure de plus sans interruption !\nMultiplicateur : ~g~×%s~s~"):format(
                        mult(multiplier(s.minutes))), 'Zone AFK', 6000)
                end
                if capMin ~= math.huge and s.dayMinutes == capMin and counted then
                    notify(src, ("Tu as atteint les ~r~%d h payées~s~ en zone AFK aujourd'hui.\nReviens demain !"):format(Config.MaxHoursPerDay or 10), 'Zone AFK', 8000)
                end
                sendState(src)
            end
        end
    end
end)

-- ====== Déconnexion / reconnexion ======
AddEventHandler('playerDropped', function()
    sessions[source] = nil -- la ligne prlf_afk reste : position d'avant remise à la reconnexion
end)

AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    src = tonumber(src)
    xPlayer = xPlayer or ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local row = MySQL.single.await('SELECT `x`, `y`, `z`, `h` FROM `prlf_afk` WHERE `identifier` = ?', { xPlayer.identifier })
    if not row then return end
    MySQL.update('DELETE FROM `prlf_afk` WHERE `identifier` = ?', { xPlayer.identifier })
    SetTimeout(4000, function()
        if not GetPlayerName(src) then return end
        SetPlayerRoutingBucket(src, 0)
        MumbleSetPlayerMuted(src, false)
        TriggerClientEvent('prlf_afk:leave', src, { x = row.x, y = row.y, z = row.z, h = row.h })
        notify(src, "Tu étais en zone AFK lors de ta déconnexion.\nTu as été ramené à ta position d'avant.", 'Zone AFK', 7000)
    end)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for src, s in pairs(sessions) do
        SetPlayerRoutingBucket(src, 0)
        MumbleSetPlayerMuted(src, false)
        TriggerClientEvent('prlf_afk:leave', src, s.prev)
        MySQL.update('DELETE FROM `prlf_afk` WHERE `identifier` = ?', { s.identifier })
    end
end)

-- nombre de joueurs en zone AFK : exports.PRLF_discordRPC:AfkCount()
exports('AfkCount', function()
    local n = 0
    for _ in pairs(sessions) do n = n + 1 end
    return n
end)
exports('AfkIsInZone', function(src) return sessions[tonumber(src)] ~= nil end)

-- =====================================================================
--  Limites de la zone AFK (polyzone dessinée en jeu)
-- =====================================================================
AfkZonePoints = AfkZonePoints or {}

local function isAdmin(src)
    local x = ESX.GetPlayerFromId(src)
    local g = x and x.getGroup and x.getGroup()
    for _, a in ipairs(Config.AdminGroups or {}) do if g == a then return true end end
    if GetResourceState('wolf-admin') == 'started' then
        local ok, wg = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
        for _, a in ipairs(Config.AdminWolfGroups or {}) do if ok and wg == a then return true end end
    end
    return false
end

RegisterNetEvent('prlf_afk:zoneRequest', function() TriggerClientEvent('prlf_afk:zone', source, AfkZonePoints) end)

RegisterNetEvent('prlf_afk:zoneSave', function(points)
    local src = source
    if not isAdmin(src) then return end
    local clean = {}
    for _, p in ipairs(type(points) == 'table' and points or {}) do
        local x, y, z = tonumber(p.x), tonumber(p.y), tonumber(p.z)
        if x and y and z then clean[#clean + 1] = { x = x, y = y, z = z } end
    end
    if #clean < 3 then return notify(src, '~r~Il faut au moins 3 points.') end
    if #clean > 200 then return notify(src, '~r~200 points maximum.') end
    MySQL.insert.await('INSERT INTO `prlf_afk_zone` (`id`, `points`) VALUES (1, ?) ON DUPLICATE KEY UPDATE `points` = VALUES(`points`)', { json.encode(clean) })
    AfkZonePoints = clean
    TriggerClientEvent('prlf_afk:zone', -1, AfkZonePoints)
    TriggerClientEvent('prlf_afk:zoneEditDone', src)
    notify(src, ('~g~Limites de la zone AFK enregistrées~s~ (%d points). Les joueurs AFK ne peuvent plus en sortir.'):format(#clean), nil, 7000)
end)

RegisterCommand(Config.ZoneCommand or 'afkzone', function(src, args)
    if src == 0 then return print('Commande à utiliser en jeu.') end
    if not isAdmin(src) then return notify(src, "~r~Vous n'avez pas la permission.") end
    local a = (args[1] or ''):lower()
    if a == 'create' then
        TriggerClientEvent('prlf_afk:zoneEdit', src)
    elseif a == 'save' or a == 'cancel' or a == 'undo' or a == 'point' then
        TriggerClientEvent('prlf_afk:zoneEditAction', src, a)
    elseif a == 'show' then
        TriggerClientEvent('prlf_afk:zoneToggleShow', src)
    elseif a == 'delete' then
        MySQL.update.await('DELETE FROM `prlf_afk_zone` WHERE `id` = 1')
        AfkZonePoints = {}
        TriggerClientEvent('prlf_afk:zone', -1, AfkZonePoints)
        notify(src, ('Limites supprimées : retour à la limite de secours (%d m autour du point d\'arrivée).'):format(Config.Radius or 60), nil, 7000)
    else
        notify(src, ('~b~/%s create~s~ : dessiner la zone (E = point, X = retirer)\n~b~/%s save~s~ · ~b~cancel~s~ · ~b~show~s~ · ~b~delete~s~')
            :format(Config.ZoneCommand, Config.ZoneCommand), nil, 9000)
    end
end, false)

-- =====================================================================
--  Classement de la semaine + récompenses GC versées le dimanche
-- =====================================================================
local W = Config.Weekly or {}

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_afk_discord` (
            `identifier` VARCHAR(60) NOT NULL,
            `discord_id` VARCHAR(30) NOT NULL,
            PRIMARY KEY (`identifier`)
        )
    ]])
    for _, col in ipairs({ { 'avatar', 'VARCHAR(255) NULL' }, { 'avatar_at', 'INT NOT NULL DEFAULT 0' } }) do
        local n = MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'prlf_afk_discord' AND COLUMN_NAME = ?]], { col[1] })
        if tonumber(n) == 0 then MySQL.query.await(('ALTER TABLE `prlf_afk_discord` ADD COLUMN `%s` %s'):format(col[1], col[2])) end
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_afk_weekly_paid` (
            `week`     INT  NOT NULL,
            `paid_at`  INT  NOT NULL,
            `winners`  TEXT NULL,
            PRIMARY KEY (`week`)
        )
    ]])
    if (tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_afk_weekly_paid`')) or 0) == 0 then
        MySQL.insert.await('INSERT IGNORE INTO `prlf_afk_weekly_paid` (`week`, `paid_at`, `winners`) VALUES (YEARWEEK(DATE(NOW() + INTERVAL ? HOUR) - INTERVAL 1 WEEK, 1), ?, ?)',
            { 24 - ((W.PayHour) or 20), os.time(), '[]' })
    end
end)

local function fmtDur(m)
    m = math.floor(m or 0)
    local h = math.floor(m / 60)
    return h > 0 and ('%d h %02d'):format(h, m % 60) or (m .. ' min')
end

-- photo de profil Discord (via le bot), mise en cache 12 h
local function avatarOf(identifier)
    local row = MySQL.single.await('SELECT `discord_id`, `avatar`, `avatar_at` FROM `prlf_afk_discord` WHERE `identifier` = ?', { identifier })
    if not row or not row.discord_id then return nil end
    if row.avatar and os.time() - (tonumber(row.avatar_at) or 0) < 12 * 3600 then return row.avatar end
    local token = GetConvar('prlf_discord_bot_token', '')
    local did = row.discord_id
    -- avatar par défaut de Discord si pas de bot ou pas de photo
    local fallback = ('https://cdn.discordapp.com/embed/avatars/%d.png'):format((tonumber(did:sub(-3)) or 0) % 6)
    if token == '' then return row.avatar or fallback end
    local p = promise.new()
    PerformHttpRequest(('https://discord.com/api/v10/users/%s'):format(did), function(status, body)
        local url = fallback
        if status == 200 then
            local ok, u = pcall(json.decode, body or '')
            if ok and u and u.avatar then
                url = ('https://cdn.discordapp.com/avatars/%s/%s.%s?size=128'):format(did, u.avatar, u.avatar:sub(1, 2) == 'a_' and 'gif' or 'png')
            end
        end
        p:resolve(url)
    end, 'GET', '', { ['Authorization'] = 'Bot ' .. token })
    SetTimeout(5000, function() if p.state == 0 then p:resolve(row.avatar or fallback) end end)
    local url = Citizen.Await(p)
    MySQL.update('UPDATE `prlf_afk_discord` SET `avatar` = ?, `avatar_at` = ? WHERE `identifier` = ?', { url, os.time(), identifier })
    return url
end

-- noms RP (requête séparée : pas de jointure entre tables d'encodages différents)
local function rpNames(ids)
    local names = {}
    if #ids == 0 then return names end
    local ph = {}
    for i = 1, #ids do ph[i] = '?' end
    for _, r in ipairs(MySQL.query.await(('SELECT `identifier`, `firstname`, `lastname` FROM `users` WHERE `identifier` IN (%s)'):format(table.concat(ph, ',')), ids) or {}) do
        local n = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
        names[r.identifier] = n ~= '' and n or nil
    end
    return names
end

-- classement d'une semaine (offset 0 = cette semaine, 1 = la semaine dernière)
local function ranking(offset, limit)
    local order = W.RankBy == 'earned' and '`e` DESC, `m` DESC' or '`m` DESC, `e` DESC'
    local rows = MySQL.query.await(([[
        SELECT `identifier`, SUM(`minutes`) AS `m`, SUM(`earned`) AS `e`
        FROM `prlf_afk_daily`
        WHERE YEARWEEK(`day`, 1) = YEARWEEK({AFKDAY} - INTERVAL ? WEEK, 1)
        GROUP BY `identifier` HAVING `m` > 0
        ORDER BY %s LIMIT ?]]):format(order):gsub('{AFKDAY}', afkDay()):sub(1), { offset or 0, limit or 10 }) or {}
    local ids = {}
    for _, r in ipairs(rows) do ids[#ids + 1] = r.identifier end
    local names = rpNames(ids)
    for i, r in ipairs(rows) do
        r.rank = i
        r.m, r.e = tonumber(r.m) or 0, tonumber(r.e) or 0
        r.name = names[r.identifier] or 'Inconnu'
    end
    return rows
end

local function weekKey(offset)
    return tonumber(MySQL.scalar.await(('SELECT YEARWEEK(%s - INTERVAL ? WEEK, 1)'):format(afkDay()), { offset or 0 })) or 0
end

-- GC dans la boutique (table `boutique`, colonne `points`)
local function giveGC(identifier, amount)
    local ok = pcall(function()
        local n = MySQL.update.await('UPDATE `boutique` SET `points` = `points` + ? WHERE `citizenID` = ?', { amount, identifier })
        if (n or 0) == 0 then
            MySQL.insert.await('INSERT INTO `boutique` (`citizenID`, `points`) VALUES (?, ?)', { identifier, amount })
        end
    end)
    if not ok then return false end
    local x = ESX.GetPlayerFromIdentifier(identifier)
    if x then
        local total = tonumber(MySQL.scalar.await('SELECT `points` FROM `boutique` WHERE `citizenID` = ?', { identifier })) or 0
        TriggerClientEvent('ReceivePlayerCredit', x.source, total) -- solde à jour dans la boutique
    end
    return true
end

local function webhook(title, desc)
    local url = GetConvar('prlf_afk_webhook', '')
    if url == '' then return end
    PerformHttpRequest(url, function() end, 'POST', json.encode({ embeds = { {
        title = title, description = desc, color = 1052771, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        footer = { text = 'Parislife RP · Zone AFK' } } } }), { ['Content-Type'] = 'application/json' })
end

local function discordIdOf(identifier)
    local d = MySQL.scalar.await('SELECT `discord_id` FROM `prlf_afk_discord` WHERE `identifier` = ?', { identifier })
    if d then return d end
    local ok, v = pcall(MySQL.scalar.await, 'SELECT `discord_id` FROM `prlf_player_activity` WHERE `identifier` = ?', { identifier })
    return ok and v or nil
end

-- annonce du podium dans le salon Discord, avec le rôle et les gagnants mentionnés
local function announce(winners, top)
    local D = W.Discord or {}
    local token = GetConvar('prlf_discord_bot_token', '')
    if not D.Enabled or (D.ChannelId or '') == '' or token == '' then return end
    local medals, places = { '🥇', '🥈', '🥉' }, { '1er', '2e', '3e' }
    local lines, users, mentions = {}, {}, {}
    for i, w in ipairs(winners) do
        local r = top[i]
        local did = discordIdOf(w.identifier)
        local who = did and ('<@%s>'):format(did) or ('**%s**'):format(w.name)
        if did then users[#users + 1] = did; mentions[#mentions + 1] = ('<@%s>'):format(did) end
        lines[#lines + 1] = ('%s **%s** · %s\n> %s en zone AFK · %s gagnés · **+%d GC**'):format(
            medals[i] or ('#' .. i), places[i] or (i .. 'e'), who, fmtDur(r and r.m), money(r and r.e), w.gc)
    end
    local embed = {
        title = '🏆 Classement Zone AFK de la semaine',
        description = #lines > 0
            and ('Bravo aux 3 Parisiens les plus fidèles de la semaine !\n\n%s\n\nLes GoldCoins ont été versés dans leur boutique. 💰'):format(table.concat(lines, '\n\n'))
            or 'Personne n\'est passé en zone AFK cette semaine… La place est libre la semaine prochaine !',
        color = 1052771,
        fields = { { name = '⏳ Nouvelle semaine', value = 'Le classement repart de zéro : passe en **zone AFK** pour tenter de gagner **500 GC** dimanche prochain à 20 h !' } },
        footer = { text = 'Parislife RP · Zone AFK' },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }
    local content = ((D.PingRole or '') ~= '' and ('<@&%s> '):format(D.PingRole) or '') .. table.concat(mentions, ' ')
    local url = ('https://discord.com/api/v10/channels/%s/messages'):format(D.ChannelId)
    local function payload()
        return {
            content = content,
            embeds = { embed },
            allowed_mentions = { roles = (D.PingRole or '') ~= '' and { D.PingRole } or {}, users = users },
        }
    end
    local function sendJson()
        PerformHttpRequest(url, function(status, resp)
            if status ~= 200 then print(('[afk] annonce Discord impossible (%s) : %s'):format(tostring(status), tostring(resp))) end
        end, 'POST', json.encode(payload()), { ['Authorization'] = 'Bot ' .. token, ['Content-Type'] = 'application/json' })
    end

    if (D.Image or '') ~= '' then
        embed.image = { url = D.Image }
        return sendJson()
    end
    -- bannière fournie avec la ressource, envoyée en pièce jointe
    local file = LoadResourceFile(GetCurrentResourceName(), 'addons/afk/discord/banner_afk.png') -- lu par le serveur seulement (pas téléchargé par les joueurs)
    if not file then return sendJson() end
    embed.image = { url = 'attachment://banner_afk.png' }
    local boundary = '----prlfafk' .. math.random(100000, 999999)
    local body = table.concat({
        '--' .. boundary,
        'Content-Disposition: form-data; name="payload_json"',
        'Content-Type: application/json',
        '',
        json.encode(payload()),
        '--' .. boundary,
        'Content-Disposition: form-data; name="files[0]"; filename="banner_afk.png"',
        'Content-Type: image/png',
        '',
        file,
        '--' .. boundary .. '--',
        '',
    }, '\r\n')
    PerformHttpRequest(url, function(status, resp)
        if status ~= 200 then
            print(('[afk] envoi de la bannière impossible (%s), annonce envoyée sans image'):format(tostring(status)))
            embed.image = nil
            sendJson()
        end
    end, 'POST', body, { ['Authorization'] = 'Bot ' .. token, ['Content-Type'] = 'multipart/form-data; boundary=' .. boundary })
end

local function payWeek(offset)
    local key = weekKey(offset)
    if key == 0 or MySQL.scalar.await('SELECT 1 FROM `prlf_afk_weekly_paid` WHERE `week` = ?', { key }) then return end
    local top = ranking(offset, #(W.Rewards or {}))
    local medals = { '🥇', '🥈', '🥉' }
    local lines, winners = {}, {}
    for i, r in ipairs(top) do
        local gc = (W.Rewards or {})[i] or 0
        if gc > 0 and giveGC(r.identifier, gc) then
            winners[#winners + 1] = { identifier = r.identifier, name = r.name, gc = gc }
            lines[#lines + 1] = ('%s **%s** · %s · %s → **%d GC**'):format(medals[i] or ('#' .. i), r.name, fmtDur(r.m), money(r.e), gc)
            local x = ESX.GetPlayerFromIdentifier(r.identifier)
            if x then
                local place = i == 1 and '1er' or (i .. 'e')
                notify(x.source, ('~b~Félicitations !~s~\nTu as terminé ~g~%s~s~ de la zone AFK cette semaine\net tu remportes ~y~%d GC~s~ !'):format(place, gc), nil, 12000)
            end
        end
    end
    MySQL.insert.await('INSERT INTO `prlf_afk_weekly_paid` (`week`, `paid_at`, `winners`) VALUES (?, ?, ?)', { key, os.time(), json.encode(winners) })
    print(('[afk] récompenses de la semaine %d versées : %d gagnant(s)'):format(key, #winners))
    webhook('🏆 Classement AFK de la semaine', #lines > 0 and table.concat(lines, '\n') or 'Aucun joueur cette semaine.')
    pcall(announce, winners, top)
end

-- vérification chaque minute : dimanche à partir de l'heure prévue ; rattrapage le lundi si le serveur était éteint
CreateThread(function()
    if not W.Enabled then return end
    Wait(30000)
    while true do
        -- la semaine AFK se termine le dimanche à l'heure du versement : on verse la semaine qui vient de finir
        -- (si le serveur était éteint à ce moment-là, le versement se fait dès le redémarrage)
        pcall(payWeek, 1)
        Wait(60000)
    end
end)

-- tableau envoyé aux joueurs en zone AFK (toutes les minutes)
local function boardFor(top, identifier)
    local me
    for _, r in ipairs(top) do if r.identifier == identifier then me = r end end
    if not me then
        local mine = MySQL.single.await(([[SELECT SUM(`minutes`) AS `m`, SUM(`earned`) AS `e` FROM `prlf_afk_daily`
            WHERE `identifier` = ? AND YEARWEEK(`day`, 1) = YEARWEEK({AFKDAY}, 1)]]):gsub('{AFKDAY}', afkDay()):sub(1), { identifier })
        local m, e = tonumber(mine and mine.m) or 0, tonumber(mine and mine.e) or 0
        local col = W.RankBy == 'earned' and 'e' or 'm'
        local val = col == 'e' and e or m
        local better = tonumber(MySQL.scalar.await(([[SELECT COUNT(*) FROM (SELECT SUM(`minutes`) AS `m`, SUM(`earned`) AS `e` FROM `prlf_afk_daily`
            WHERE YEARWEEK(`day`, 1) = YEARWEEK({AFKDAY}, 1) GROUP BY `identifier`) t WHERE t.`%s` > ?]]):format(col):gsub('{AFKDAY}', afkDay()):sub(1), { val })) or 0
        me = { rank = better + 1, m = m, e = e }
    end
    return me
end

local function sendBoard(targets)
    if not W.Enabled then return end
    local top = ranking(0, W.ShowTop or 10)
    local list = {}
    for i, r in ipairs(top) do
        local ok, av = true, nil
        if i <= (W.ShowTop or 10) then ok, av = pcall(avatarOf, r.identifier) end
        list[#list + 1] = { rank = r.rank, name = r.name, minutes = r.m, earned = r.e, gc = (W.Rewards or {})[r.rank], avatar = ok and av or nil }
    end
    for src, s in pairs(targets) do
        local me = boardFor(top, s.identifier)
        TriggerClientEvent('prlf_afk:board', src, {
            top = list, rankBy = W.RankBy or 'time', rewards = W.Rewards or {}, payHour = W.PayHour or 23,
            me = { rank = me.rank, minutes = me.m, earned = me.e },
        })
    end
end

CreateThread(function()
    if not W.Enabled then return end
    while true do
        Wait(60000)
        pcall(sendBoard, sessions)
    end
end)

-- dès l'entrée dans la zone
AddEventHandler('prlf_afk:entered', function(src)
    -- ID Discord gardé pour mentionner le joueur s'il gagne
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, 8) == 'discord:' and sessions[src] then
            MySQL.insert('INSERT INTO `prlf_afk_discord` (`identifier`, `discord_id`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `discord_id` = VALUES(`discord_id`)',
                { sessions[src].identifier, id:sub(9) })
        end
    end
    local s = sessions[src]
    if s then pcall(sendBoard, { [src] = s }) end
end)

-- console : « afkweekly » = afficher le classement ; « afkweekly pay » = verser maintenant (test)
RegisterCommand('afkweekly', function(src, args)
    if src ~= 0 then return end
    if args[1] == 'announce' then
        -- aperçu de l'annonce Discord avec le classement actuel (rien n'est versé)
        local top = ranking(0, #(W.Rewards or {}))
        local winners = {}
        for i, r in ipairs(top) do winners[#winners + 1] = { identifier = r.identifier, name = r.name, gc = (W.Rewards or {})[i] or 0 } end
        announce(winners, top)
        return print('[afk] annonce de test envoyée sur Discord')
    end
    if args[1] == 'pay' then
        MySQL.update.await('DELETE FROM `prlf_afk_weekly_paid` WHERE `week` = ?', { weekKey(0) })
        payWeek(0) -- test : verse la semaine EN COURS
        return
    end
    for _, r in ipairs(ranking(0, 10)) do
        print(('#%d %s · %s · %s'):format(r.rank, r.name, fmtDur(r.m), money(r.e)))
    end
end, true)

-- =====================================================================
--  Données pour TAZE (onglet Analyse > Zone AFK) : exports.prlf_afk:GetOverview()
-- =====================================================================
exports('GetAfkOverview', function()
    local now = os.time()
    local players = {}
    for src, s in pairs(sessions) do
        local x = ESX.GetPlayerFromId(src)
        players[#players + 1] = {
            id = src,
            identifier = s.identifier,
            name = x and x.getName and x.getName() or GetPlayerName(src),
            pseudo = GetPlayerName(src),
            minutes = s.minutes,
            multiplier = multiplier(s.minutes),
            earned = s.earned,
            dayEarned = s.dayEarned or 0,
            hourly = math.floor((Config.BaseHourly or 1000) * multiplier(s.minutes)),
        }
    end
    table.sort(players, function(a, b) return a.minutes > b.minutes end)

    local day = afkDay()
    local today = MySQL.single.await(('SELECT COALESCE(SUM(`earned`), 0) AS `e`, COALESCE(SUM(`minutes`), 0) AS `m`, COUNT(DISTINCT `identifier`) AS `n` FROM `prlf_afk_daily` WHERE `day` = %s'):format(day)) or {}
    local week = MySQL.single.await(('SELECT COALESCE(SUM(`earned`), 0) AS `e`, COALESCE(SUM(`minutes`), 0) AS `m`, COUNT(DISTINCT `identifier`) AS `n` FROM `prlf_afk_daily` WHERE YEARWEEK(`day`, 1) = YEARWEEK(%s, 1)'):format(day)) or {}
    local daily = MySQL.query.await(('SELECT DATE_FORMAT(`day`, \'%%Y-%%m-%%d\') AS `d`, SUM(`earned`) AS `e`, SUM(`minutes`) AS `m`, COUNT(DISTINCT `identifier`) AS `n` FROM `prlf_afk_daily` WHERE `day` >= %s - INTERVAL 13 DAY GROUP BY `day` ORDER BY `day`'):format(day)) or {}

    local top = {}
    for _, r in ipairs(ranking(0, 10)) do
        top[#top + 1] = { rank = r.rank, name = r.name, minutes = r.m, earned = r.e, gc = ((W or {}).Rewards or {})[r.rank] }
    end
    local lastPaid = MySQL.single.await('SELECT `week`, `paid_at`, `winners` FROM `prlf_afk_weekly_paid` WHERE `winners` <> ? ORDER BY `paid_at` DESC LIMIT 1', { '[]' })
    local winners = {}
    if lastPaid then
        local ok, w = pcall(json.decode, lastPaid.winners or '[]')
        winners = ok and w or {}
    end
    return {
        now = now,
        players = players,
        today = { earned = tonumber(today.e) or 0, minutes = tonumber(today.m) or 0, players = tonumber(today.n) or 0 },
        week = { earned = tonumber(week.e) or 0, minutes = tonumber(week.m) or 0, players = tonumber(week.n) or 0 },
        daily = daily,
        top = top,
        lastPaid = lastPaid and { at = tonumber(lastPaid.paid_at) or 0, winners = winners } or nil,
        settings = {
            base = Config.BaseHourly or 1000, step = Config.StepPerHour or 0.25, max = Config.MaxMultiplier or 3.0,
            rewards = (W or {}).Rewards or {}, payHour = (W or {}).PayHour or 20,
        },
    }
end)
