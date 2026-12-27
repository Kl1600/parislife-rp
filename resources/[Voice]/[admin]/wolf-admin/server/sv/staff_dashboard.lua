-- =====================================================================
--  ParislifeRP : données du dashboard staff (affiché par PRLF_Core, /staffdash)
--  Enregistre l'activité de chaque membre du staff :
--    - reports pris en charge (+ temps de réponse) et clôturés
--    - sanctions : jail, kick, ban
--    - temps de jeu par jour
--  et fournit tout au dashboard via l'export StaffDash_GetData.
-- =====================================================================
StaffDashConfig = {
    -- Rangs affichés dans le dashboard, du plus BAS au plus HAUT (noms des groupes wolf-admin)
    -- Ajoute ici les groupes du Support quand ils existent dans wolf-admin, ex. 'support', 'rsupport'
    ranks = {
        -- 'support',    -- Support
        -- 'rsupport',   -- Responsable Support
        'm',             -- Modérateur
        'cm',            -- Gérant CM
        'gm',            -- Gérant Modérateurs
        'gs',            -- Gérant Staffs
        'f',             -- Fondateur
    },

    -- Nom affiché de chaque rang (comme sur Discord). Sans ligne ici : nom du menu rangs de wolf-admin
    labels = {
        support  = 'Support',
        rsupport = 'Responsable Support',
        m        = 'Modérateur',
        cm       = 'Gérant CM',
        gm       = 'Gérant Modérateurs',
        gs       = 'Gérant Staffs',
        f        = 'Fondateur',
    },
    -- jours d'historique conservés en base
    keepDays = 120,

    -- ===== Gestion des rangs depuis le dashboard (en jeu + rôles Discord) =====
    -- Groupes qui peuvent promouvoir / rétrograder / retirer du staff
    actionGroups = { 'gs', 'f' },
    -- niveau des groupes hors liste « ranks » (la Fonda est au-dessus de tout)
    extraLevels = { f = 99 },

    discord = {
        guildId = '1185677572768542791',
        -- rôle Discord de chaque groupe wolf-admin
        roles = {
            f  = '1185678492038336596', -- Fondateur
            gs = '1346893661052604490', -- Gérant Staffs
            gm = '1185914676001919026', -- Gérant Modérateurs
            cm = '1438311682526019646', -- Gérant CM
            m  = '1185678496169742397', -- Modérateur
        },
        -- autres rôles staff retirés avec « Retirer du staff » (pas de groupe en jeu)
        otherStaffRoles = {
            '1226747499360813138', -- Responsable Support
            '1185678497839075418', -- Support
        },
    },

    -- salon de logs des changements de rang (webhook). Vide = webhook des logs de wolf-admin
    logWebhook = '',

    -- ===== Objectifs hebdomadaires (du lundi 00h au dimanche 23h59) =====
    -- hours = heures de présence en jeu, reports = reports pris en charge. Rang absent = pas d'objectif
    objectives = {
        m  = { hours = 5, reports = 15 },  -- Modérateur
        cm = { hours = 5, reports = 10 },  -- Gérant CM
        gm = { hours = 5, reports = 10 },  -- Gérant Modérateurs
        gs = { hours = 3, reports = 5 },   -- Gérant Staffs
    },

    -- ===== Récap automatique sur Discord (semaine précédente) =====
    recap = {
        webhook = '',   -- webhook du salon staff. Vide = pas de récap
        weekday = 1,    -- 1 = lundi (0 = dimanche ... 6 = samedi)
        hour    = 10,   -- envoyé à partir de 10 h
        top     = 5,    -- nombre de membres dans les classements
    },

    -- ===== Absences =====
    absenceMaxDays = 60,   -- durée maximum d'une absence déclarée
}

local TYPES = { kicks_given = 'kick', jails_given = 'jail', bans_given = 'ban', warns_given = 'warn' }

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_events` (
            `id`          INT          NOT NULL AUTO_INCREMENT,
            `identifier`  VARCHAR(60)  NOT NULL,
            `staff_name`  VARCHAR(100) NOT NULL DEFAULT '',
            `type`        VARCHAR(20)  NOT NULL,
            `target_name` VARCHAR(100) NULL,
            `detail`      VARCHAR(255) NULL,
            `duration_s`  INT          NULL,
            `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`),
            KEY `created_at` (`created_at`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_daily` (
            `identifier` VARCHAR(60) NOT NULL,
            `day`        DATE        NOT NULL,
            `play_min`   INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `day`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_discord` (
            `identifier` VARCHAR(60)  NOT NULL,
            `discord_id` VARCHAR(30)  NOT NULL,
            `avatar_url` VARCHAR(255) NULL,
            `updated_at` INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        )
    ]])
    local hasDName = MySQL.scalar.await([[
        SELECT COUNT(*) FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wolfadmin_staff_discord' AND COLUMN_NAME = 'discord_name'
    ]])
    if tonumber(hasDName) == 0 then
        MySQL.query.await('ALTER TABLE `wolfadmin_staff_discord` ADD COLUMN `discord_name` VARCHAR(100) NULL AFTER `avatar_url`')
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_absences` (
            `id`         INT          NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(60)  NOT NULL,
            `start_date` DATE         NOT NULL,
            `end_date`   DATE         NOT NULL,
            `reason`     VARCHAR(255) NOT NULL DEFAULT '',
            `created_by` VARCHAR(100) NULL,
            `created_at` INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_settings` (
            `name`  VARCHAR(40) NOT NULL,
            `value` VARCHAR(80) NOT NULL,
            PRIMARY KEY (`name`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `wolfadmin_staff_jobs` (
            `identifier` VARCHAR(60) NOT NULL,
            `job`        VARCHAR(60) NULL,
            `job_since`  INT         NOT NULL DEFAULT 0,
            `job2`       VARCHAR(60) NULL,
            `job2_since` INT         NOT NULL DEFAULT 0,
            `job_exact`  TINYINT     NOT NULL DEFAULT 0,  -- 0 = date du premier relevé (ancienneté réelle inconnue)
            `job2_exact` TINYINT     NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        )
    ]])
    MySQL.update('DELETE FROM `wolfadmin_staff_events` WHERE `created_at` < (NOW() - INTERVAL ? DAY)', { StaffDashConfig.keepDays })
    MySQL.update('DELETE FROM `wolfadmin_staff_daily` WHERE `day` < (CURDATE() - INTERVAL ? DAY)', { StaffDashConfig.keepDays })
end)

local function staffIdentity(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.identifier then return nil end
    return xPlayer.identifier, GetPlayerName(src) or 'Inconnu'
end

-- ====== Enregistrement ======
function StaffDash_Log(src, statName, targetName, detail, duration)
    local kind = TYPES[statName] or statName
    if kind == 'reports_taken' then return end -- enregistré par StaffDash_ReportTaken (avec le temps de réponse)
    local identifier, name = staffIdentity(src)
    if not identifier then return end
    MySQL.insert('INSERT INTO `wolfadmin_staff_events` (`identifier`, `staff_name`, `type`, `target_name`, `detail`, `duration_s`) VALUES (?, ?, ?, ?, ?, ?)',
        { identifier, name, kind, targetName, detail and tostring(detail):sub(1, 255) or nil, duration },
        function() TriggerEvent('prlf_staffdash:changed', 'staff') end) -- TAZE (PRLF_Core) mis à jour en direct
end

function StaffDash_ReportTaken(src, report)
    local identifier, name = staffIdentity(src)
    if not identifier or type(report) ~= 'table' then return end
    local wait = report.timestamp and math.max(0, os.time() - report.timestamp) or nil
    MySQL.insert('INSERT INTO `wolfadmin_staff_events` (`identifier`, `staff_name`, `type`, `target_name`, `detail`, `duration_s`) VALUES (?, ?, ?, ?, ?, ?)',
        { identifier, name, 'report_taken', report.name, report.raison and tostring(report.raison):sub(1, 255) or nil, wait },
        function() TriggerEvent('prlf_staffdash:changed', 'staff') end) -- TAZE (PRLF_Core) mis à jour en direct
end

function StaffDash_ReportClosed(src, report)
    if type(report) ~= 'table' then return end
    StaffDash_Log(src, 'report_closed', report.name, report.raison)
end

-- ====== Photo Discord des membres ======
-- Récupérée avec un bot Discord (server.cfg :  set prlf_discord_bot_token "TOKEN_DU_BOT")
-- Sans bot : avatar Discord par défaut. Mise à jour toutes les 12 h quand le membre est connecté.
local AVATAR_REFRESH = 12 * 3600
local avatarCache = {} -- [identifier] = updated_at

local function discordIdOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, 8) == 'discord:' then return id:sub(9) end
    end
end

local function defaultAvatar(discordId)
    local n = tonumber(discordId)
    local index = n and ((n >> 22) % 6) or 0
    return ('https://cdn.discordapp.com/embed/avatars/%d.png'):format(index)
end

local function saveAvatar(identifier, discordId, url, discordName)
    avatarCache[identifier] = os.time()
    MySQL.insert([[INSERT INTO `wolfadmin_staff_discord` (`identifier`, `discord_id`, `avatar_url`, `discord_name`, `updated_at`) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `discord_id` = VALUES(`discord_id`), `avatar_url` = VALUES(`avatar_url`),
        `discord_name` = COALESCE(VALUES(`discord_name`), `discord_name`), `updated_at` = VALUES(`updated_at`)]],
        { identifier, discordId, url, discordName, os.time() })
end

-- pseudo Discord : nom d'utilisateur (@pseudo), et nom d'affichage s'il est différent
local function discordNameOf(user)
    if type(user) ~= 'table' or not user.username then return nil end
    if user.global_name and user.global_name ~= '' and user.global_name ~= user.username then
        return ('%s (@%s)'):format(user.global_name, user.username)
    end
    return '@' .. user.username
end

local function refreshAvatar(src, identifier, force, report)
    report = report or function() end
    if not force and avatarCache[identifier] and os.time() - avatarCache[identifier] < AVATAR_REFRESH then return end
    local discordId = discordIdOf(src)
    if not discordId then
        return report(('%s (%s) : AUCUN identifiant Discord (Discord fermé au lancement de FiveM ou compte non relié)'):format(GetPlayerName(src) or '?', src))
    end
    avatarCache[identifier] = os.time()

    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then
        saveAvatar(identifier, discordId, defaultAvatar(discordId))
        return report(('%s : Discord %s, PAS DE TOKEN (convar prlf_discord_bot_token vide) -> avatar par défaut'):format(GetPlayerName(src) or '?', discordId))
    end

    PerformHttpRequest('https://discord.com/api/v10/users/' .. discordId, function(status, body)
        local url, info, dname = defaultAvatar(discordId), ('réponse Discord %s'):format(tostring(status)), nil
        if status == 200 and body then
            local ok, user = pcall(json.decode, body)
            if ok and type(user) == 'table' then
                dname = discordNameOf(user)
                if user.avatar then
                    local ext = tostring(user.avatar):sub(1, 2) == 'a_' and 'gif' or 'png'
                    url = ('https://cdn.discordapp.com/avatars/%s/%s.%s?size=128'):format(discordId, user.avatar, ext)
                    info = 'photo trouvée'
                else
                    info = 'pas de photo sur ce compte -> avatar par défaut'
                end
            end
        elseif status == 401 then
            info = 'TOKEN INVALIDE (401)'
        end
        saveAvatar(identifier, discordId, url, dname)
        report(('%s : Discord %s %s, %s'):format(GetPlayerName(src) or '?', discordId, dname or '', info))
    end, 'GET', '', { ['Authorization'] = 'Bot ' .. token })
end

-- Photo d'un identifiant Discord, sans que le membre soit connecté (bot Discord)
local function fetchAvatar(discordId, cb)
    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then return cb(defaultAvatar(discordId), 'pas de token', 0) end
    PerformHttpRequest('https://discord.com/api/v10/users/' .. discordId, function(status, body)
        local url, dname = defaultAvatar(discordId), nil
        if status == 200 and body then
            local ok, user = pcall(json.decode, body)
            if ok and type(user) == 'table' then
                dname = discordNameOf(user)
                if user.avatar then
                    local ext = tostring(user.avatar):sub(1, 2) == 'a_' and 'gif' or 'png'
                    url = ('https://cdn.discordapp.com/avatars/%s/%s.%s?size=128'):format(discordId, user.avatar, ext)
                end
            end
        end
        cb(url, tostring(status), status, dname)
    end, 'GET', '', { ['Authorization'] = 'Bot ' .. token })
end

-- Membres HORS LIGNE : leurs photos sont remises à jour avec l'identifiant Discord enregistré
-- (au démarrage puis toutes les 30 min ; une requête par seconde pour respecter les limites de Discord)
CreateThread(function()
    Wait(20000)
    while true do
        local rows = MySQL.query.await('SELECT `identifier`, `discord_id` FROM `wolfadmin_staff_discord` WHERE `updated_at` < ? OR `discord_name` IS NULL',
            { os.time() - AVATAR_REFRESH }) or {}
        for _, r in ipairs(rows) do
            local p = promise.new()
            fetchAvatar(r.discord_id, function(url, _, _, dname) saveAvatar(r.identifier, r.discord_id, url, dname); p:resolve() end)
            Citizen.Await(p)
            Wait(1000)
        end
        Wait(30 * 60000)
    end
end)

-- Au démarrage : photos des staffs déjà connectés
CreateThread(function()
    Wait(15000)
    for src in pairs(staffOnline or {}) do
        local identifier = staffIdentity(src)
        if identifier then refreshAvatar(src, identifier) end
    end
end)

-- Console du serveur : « staffavatars » = met à jour et affiche le diagnostic des photos Discord
RegisterCommand('staffavatars', function(src)
    if src ~= 0 then return end
    local n = 0
    for s in pairs(staffOnline or {}) do
        local identifier = staffIdentity(s)
        if identifier then
            n = n + 1
            refreshAvatar(s, identifier, true, function(msg) print('^3[StaffDash]^0 ' .. msg) end)
        end
    end
    print(('^3[StaffDash]^0 %d staff(s) connecté(s) vérifié(s). Les photos des membres hors ligne arriveront à leur prochaine connexion.'):format(n))
end, true)

-- Temps de jeu : +1 minute par minute pour chaque staff connecté
CreateThread(function()
    while true do
        Wait(60000)
        for src in pairs(staffOnline or {}) do
            local identifier = staffIdentity(src)
            if identifier then
                refreshAvatar(src, identifier)
                if StaffDash_TrackOnline then StaffDash_TrackOnline(src, identifier) end
                MySQL.insert('INSERT INTO `wolfadmin_staff_daily` (`identifier`, `day`, `play_min`) VALUES (?, CURDATE(), 1) ON DUPLICATE KEY UPDATE `play_min` = `play_min` + 1',
                    { identifier })
            end
        end
    end
end)

-- ====== Lecture pour le dashboard ======
local function toTs(str)
    if type(str) ~= 'string' then return nil end
    local y, m, d, h, mi, s = str:match('(%d+)%-(%d+)%-(%d+)%s+(%d+):(%d+):?(%d*)')
    if not y then return nil end
    return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = tonumber(h), min = tonumber(mi), sec = tonumber(s) or 0 })
end

local function rankInfo()
    local order, byName = {}, {}
    for i, name in ipairs(StaffDashConfig.ranks) do
        local r = Sperm_data and Sperm_data[name]
        local label = (StaffDashConfig.labels and StaffDashConfig.labels[name]) or (r and r.label) or name
        local info = { name = name, label = label, color = (r and r.color) or nil, order = i }
        order[#order + 1] = info
        byName[name] = info
    end
    return order, byName
end

local function onlineByIdentifier()
    local map = {}
    for src in pairs(staffOnline or {}) do
        local identifier = staffIdentity(src)
        if identifier then map[identifier] = src end
    end
    return map
end

-- StaffDash_GetData(jours, function(data) ... end)
-- ====== Niveaux / droits ======
local function levelOf(group)
    if not group or group == 'user' then return 0 end
    if StaffDashConfig.extraLevels[group] then return StaffDashConfig.extraLevels[group] end
    for i, name in ipairs(StaffDashConfig.ranks) do
        if name == group then return i end
    end
    return 98 -- rang non classé (ex. [MT] Noir) : seule la Fonda peut le donner ou le retirer
end

local function groupOf(src)
    local data = src and Splayer and Splayer:get(src)
    return data and data.group or nil
end

local function canManage(src)
    local g = groupOf(src)
    for _, a in ipairs(StaffDashConfig.actionGroups) do
        if a == g then return true end
    end
    return false
end

-- StaffDash_GetData(jours, function(data) ... end [, source du lecteur])
exports('StaffDash_GetData', function(days, cb, viewerSrc)
    days = math.max(1, math.min(StaffDashConfig.keepDays, math.floor(tonumber(days) or 7)))
    CreateThread(function()
        local ranks, byName = rankInfo()
        local online = onlineByIdentifier()

        -- membres du staff (rangs suivis uniquement)
        local members, index = {}, {}
        for identifier, data in pairs(player_data or {}) do
            local rank = data and byName[data.group]
            if rank then
                local m = {
                    identifier = identifier,
                    name = data.name or 'Inconnu',                       -- pseudo FiveM
                    rpName = data.esx and data.esx.rp_name or nil,       -- nom RP (si connecté)
                    group = data.group,
                    rank = rank.label,
                    rankOrder = rank.order,
                    online = online[identifier] ~= nil,
                    serverId = online[identifier],
                    lastConnection = toTs(data.last_connection),
                    firstConnection = toTs(data.first_connection),
                    reports = 0, closed = 0, jails = 0, kicks = 0, bans = 0, warns = 0,
                    avgResponse = nil, playMin = 0, ratingAvg = nil, ratingCount = 0,
                }
                members[#members + 1] = m
                index[identifier] = m
            end
        end

        -- photo Discord
        for _, r in ipairs(MySQL.query.await('SELECT `identifier`, `discord_id`, `avatar_url`, `discord_name` FROM `wolfadmin_staff_discord`') or {}) do
            local m = index[r.identifier]
            if m then m.avatar = r.avatar_url; m.discordId = r.discord_id; m.discordName = r.discord_name end
        end

        -- activité sur la période
        local ev = MySQL.query.await([[
            SELECT `identifier`, `type`, COUNT(*) AS `c`, AVG(`duration_s`) AS `avg_d`
            FROM `wolfadmin_staff_events`
            WHERE `created_at` >= (NOW() - INTERVAL ? DAY)
            GROUP BY `identifier`, `type`
        ]], { days }) or {}
        local FIELD = { report_taken = 'reports', report_closed = 'closed', jail = 'jails', kick = 'kicks', ban = 'bans', warn = 'warns' }
        for _, r in ipairs(ev) do
            local m, f = index[r.identifier], FIELD[r.type]
            if m and f then
                m[f] = tonumber(r.c) or 0
                if r.type == 'report_taken' and r.avg_d then m.avgResponse = math.floor(tonumber(r.avg_d) + 0.5) end
            end
        end

        for _, r in ipairs(MySQL.query.await([[
            SELECT `identifier`, SUM(`play_min`) AS `p` FROM `wolfadmin_staff_daily`
            WHERE `day` >= (CURDATE() - INTERVAL ? DAY) GROUP BY `identifier`
        ]], { days - 1 }) or {}) do
            local m = index[r.identifier]
            if m then m.playMin = tonumber(r.p) or 0 end
        end

        local okRatings, ratings = pcall(MySQL.query.await, [[
            SELECT `staff_identifier` AS `identifier`, ROUND(AVG(`stars`), 1) AS `a`, COUNT(*) AS `c`
            FROM `wolfadmin_staff_ratings` WHERE `created_at` >= (NOW() - INTERVAL ? DAY) GROUP BY `staff_identifier`
        ]], { days })
        for _, r in ipairs(okRatings and ratings or {}) do
            local m = index[r.identifier]
            if m then m.ratingAvg = tonumber(r.a); m.ratingCount = tonumber(r.c) or 0 end
        end

        -- courbe jour par jour
        local daily = {}
        for _, r in ipairs(MySQL.query.await([[
            SELECT DATE_FORMAT(`created_at`, '%Y-%m-%d') AS `d`, `type`, COUNT(*) AS `c`
            FROM `wolfadmin_staff_events` WHERE `created_at` >= (CURDATE() - INTERVAL ? DAY)
            GROUP BY `d`, `type`
        ]], { days - 1 }) or {}) do
            daily[r.d] = daily[r.d] or { reports = 0, sanctions = 0, playMin = 0 }
            if r.type == 'report_taken' then daily[r.d].reports = daily[r.d].reports + (tonumber(r.c) or 0)
            elseif r.type == 'jail' then -- ParislifeRP : seuls les jails comptent (les bans passent par txAdmin)
                daily[r.d].sanctions = daily[r.d].sanctions + (tonumber(r.c) or 0)
            end
        end
        for _, r in ipairs(MySQL.query.await([[
            SELECT DATE_FORMAT(`day`, '%Y-%m-%d') AS `d`, SUM(`play_min`) AS `p` FROM `wolfadmin_staff_daily`
            WHERE `day` >= (CURDATE() - INTERVAL ? DAY) GROUP BY `d`
        ]], { days - 1 }) or {}) do
            daily[r.d] = daily[r.d] or { reports = 0, sanctions = 0, playMin = 0 }
            daily[r.d].playMin = tonumber(r.p) or 0
        end

        -- reports en attente en ce moment
        local waiting, inProgress = 0, 0
        for _, rep in pairs(report_server or {}) do
            if rep.IsTaken then inProgress = inProgress + 1 else waiting = waiting + 1 end
        end

        -- semaine en cours (objectifs) + absences
        local weekStart = StaffDash_WeekStart()
        local week = StaffDash_Aggregate(weekStart, weekStart + 7 * 86400)
        local absences = StaffDash_ActiveAbsences()
        for _, m in ipairs(members) do
            local w = week[m.identifier] or {}
            m.week = { playMin = w.playMin or 0, reports = w.reports or 0 }
            local obj = StaffDashConfig.objectives and StaffDashConfig.objectives[m.group]
            m.objective = obj and { hours = obj.hours or 0, reports = obj.reports or 0 } or nil
            m.absence = absences.current[m.identifier]
            m.absences = absences.byMember[m.identifier]
        end
        local weekInfo = { start = weekStart, finish = weekStart + 7 * 86400 }

        -- droits du lecteur : quels membres peut-il modifier, quels rangs peut-il donner
        local viewerLevel = viewerSrc and canManage(viewerSrc) and levelOf(groupOf(viewerSrc)) or 0
        local viewerId = viewerSrc and staffIdentity(viewerSrc)
        for _, m in ipairs(members) do
            m.canEdit = viewerLevel > 0 and m.identifier ~= viewerId and levelOf(m.group) < viewerLevel
        end
        local assignable = {}
        for _, r in ipairs(ranks) do
            if viewerLevel > 0 and levelOf(r.name) < viewerLevel then assignable[#assignable + 1] = r.name end
        end

        cb({
            week = weekInfo,
            canManage = viewerLevel > 0,
            assignable = assignable,
            days = days,
            now = os.time(),
            ranks = ranks,
            members = members,
            daily = daily,
            reportsWaiting = waiting,
            reportsInProgress = inProgress,
        })
    end)
end)

-- StaffDash_GetHistory(identifier, function(liste) ... end) : 50 dernières actions d'un membre
exports('StaffDash_GetHistory', function(identifier, cb)
    CreateThread(function()
        local rows = MySQL.query.await([[
            SELECT `type`, `target_name`, `detail`, `duration_s`, UNIX_TIMESTAMP(`created_at`) AS `ts`
            FROM `wolfadmin_staff_events` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 50
        ]], { tostring(identifier) }) or {}
        cb(rows)
    end)
end)

-- =====================================================================
--  Changement de rang depuis le dashboard : en jeu (wolf-admin + ESX) et sur Discord
--  StaffDash_SetRank(source de l'auteur, identifier du membre, nouveau groupe ou 'user', function(ok, message) end)
-- =====================================================================
local function discordRequest(method, url, reason, cb)
    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then return cb(false, 'pas de bot Discord (prlf_discord_bot_token)') end
    PerformHttpRequest(url, function(status)
        cb(status == 204 or status == 200, status)
    end, method, '', {
        ['Authorization'] = 'Bot ' .. token,
        ['X-Audit-Log-Reason'] = reason,
        ['Content-Length'] = '0',
    })
end

local function discordIdFor(identifier, onlineSrc)
    if onlineSrc then
        for _, id in ipairs(GetPlayerIdentifiers(onlineSrc) or {}) do
            if id:sub(1, 8) == 'discord:' then return id:sub(9) end
        end
    end
    return MySQL.scalar.await('SELECT `discord_id` FROM `wolfadmin_staff_discord` WHERE `identifier` = ?', { identifier })
end

-- retire les rôles staff que le membre possède VRAIMENT (sauf celui à garder) puis ajoute le nouveau.
-- On ne touche qu'aux rôles qu'il a : sinon Discord refuse le retrait des rôles placés au-dessus du bot
-- (ex. Fondateur) et tout le changement était marqué « échec ».
local function roleName(roleId)
    local cfg = StaffDashConfig.discord
    for g, id in pairs(cfg.roles) do if id == roleId then return (StaffDashConfig.labels and StaffDashConfig.labels[g]) or g end end
    return roleId
end

local function applyDiscordRoles(discordId, newRole, reason, done)
    local cfg = StaffDashConfig.discord
    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then return done(false, 'pas de bot Discord (prlf_discord_bot_token)') end
    local base = ('https://discord.com/api/v10/guilds/%s/members/%s'):format(cfg.guildId, discordId)

    PerformHttpRequest(base, function(status, body)
        if status == 404 then return done(false, "le membre n'est pas (ou plus) sur le Discord") end
        if status ~= 200 then return done(false, ('lecture du membre impossible (erreur Discord %s)'):format(tostring(status))) end
        local ok, member = pcall(json.decode, body or '')
        local has = {}
        for _, r in ipairs(ok and member and member.roles or {}) do has[tostring(r)] = true end

        local queue = {}
        for _, roleId in pairs(cfg.roles) do
            if roleId ~= newRole and has[roleId] then queue[#queue + 1] = { 'DELETE', roleId } end
        end
        for _, roleId in ipairs(cfg.otherStaffRoles or {}) do
            if has[roleId] then queue[#queue + 1] = { 'DELETE', roleId } end
        end
        if newRole and not has[newRole] then queue[#queue + 1] = { 'PUT', newRole } end

        local failed = {}
        local function step(i)
            local op = queue[i]
            if not op then
                if #failed == 0 then return done(true, 'rôles mis à jour') end
                return done(false, ('échec sur %s : place le rôle du bot AU-DESSUS de ces rôles dans Paramètres du serveur > Rôles, et donne-lui « Gérer les rôles »')
                    :format(table.concat(failed, ', ')))
            end
            discordRequest(op[1], base .. '/roles/' .. op[2], reason, function(okReq, st)
                if not okReq then failed[#failed + 1] = ('%s « %s » (erreur %s)'):format(op[1] == 'PUT' and 'ajout' or 'retrait', roleName(op[2]), tostring(st)) end
                SetTimeout(250, function() step(i + 1) end) -- évite la limite de requêtes de Discord
            end)
        end
        step(1)
    end, 'GET', '', { ['Authorization'] = 'Bot ' .. token })
end

exports('StaffDash_SetRank', function(actorSrc, identifier, newGroup, cb)
    CreateThread(function()
        local function reply(ok, msg) if cb then cb(ok, msg) end end

        if not canManage(actorSrc) then return reply(false, "Vous n'avez pas la permission.") end
        local data = player_data and player_data[identifier]
        if not data then return reply(false, 'Membre introuvable.') end

        newGroup = tostring(newGroup or '')
        local actorLevel = levelOf(groupOf(actorSrc))
        local actorId, actorName = staffIdentity(actorSrc)
        if identifier == actorId then return reply(false, 'Vous ne pouvez pas modifier votre propre rang.') end
        if levelOf(data.group) >= actorLevel then return reply(false, 'Ce membre a un rang égal ou supérieur au vôtre.') end
        if newGroup ~= 'user' then
            if levelOf(newGroup) == 0 or (Sperm_data and not Sperm_data[newGroup]) then return reply(false, 'Rang inconnu.') end
            if levelOf(newGroup) >= actorLevel then return reply(false, 'Vous ne pouvez pas donner un rang égal ou supérieur au vôtre.') end
        end
        if data.group == newGroup then return reply(false, 'Le membre a déjà ce rang.') end

        local oldGroup = data.group
        local function label(g)
            if g == 'user' then return 'Joueur' end
            return (StaffDashConfig.labels and StaffDashConfig.labels[g]) or (Sperm_data and Sperm_data[g] and Sperm_data[g].label) or g
        end

        -- 1) en jeu : wolf-admin + ESX
        data.group = newGroup
        local targetSrc = WolfAdmin_OnlineSrc and WolfAdmin_OnlineSrc(identifier, data) or nil -- vrai joueur seulement
        if targetSrc then
            local target = ESX.GetPlayerFromId(targetSrc)
            if target then target.setGroup(newGroup) end
            Splayer:update(targetSrc, data)
            if newGroup == 'user' then staffOnline[targetSrc] = nil else staffOnline[targetSrc] = true end
            if syncRealStaffStatus then syncRealStaffStatus() end
            TriggerClientEvent('WolfShield:RefreshGrade', targetSrc)
        else
            player_data[identifier] = data
            Splayer:save(identifier)
            MySQL.update('UPDATE `users` SET `group` = ? WHERE `identifier` = ?', { newGroup, identifier })
        end
        TriggerClientEvent('WolfAdmin:staff:groupUpdated', -1, identifier, newGroup)

        -- 2) Discord
        local reason = ('%s via le dashboard staff : %s -> %s'):format(actorName or '?', label(oldGroup), label(newGroup))
        local discordId = discordIdFor(identifier, targetSrc)
        local function finish(discordOk, discordMsg)
            local action = newGroup == 'user' and 'retiré du staff' or ('passé ' .. label(newGroup))
            WolfAdmin.logs(StaffDashConfig.logWebhook ~= '' and StaffDashConfig.logWebhook or WolfAdmin.Webhook['deleteVeh'],
                '**Dashboard staff : changement de rang**',
                ('- Membre : **%s**\n- Ancien rang : %s\n- Nouveau rang : %s\n- Par : **%s**\n- Discord : %s'):format(
                    data.name or identifier, label(oldGroup), label(newGroup), actorName or '?', discordMsg),
                newGroup == 'user' and 15548997 or 3447003)
            StaffDash_Log(actorSrc, 'rank_change', data.name, ('%s -> %s'):format(label(oldGroup), label(newGroup)))
            reply(true, ('%s a été %s. %s'):format(data.name or 'Le membre', action,
                discordOk and 'Rôles Discord mis à jour.' or ('Discord : ' .. discordMsg .. '.')))
        end

        if not discordId then return finish(false, 'identifiant Discord inconnu (le membre doit se connecter une fois)') end
        applyDiscordRoles(discordId, StaffDashConfig.discord.roles[newGroup], reason, function(ok, msg)
            finish(ok, msg or (ok and 'rôles mis à jour' or 'échec'))
        end)
    end)
end)

-- =====================================================================
--  Règles de rang communes au dashboard ET au menu wolf-admin
--  (changement de groupe et /setrole) : renvoie true, ou false + message
-- =====================================================================
function StaffDash_CheckRankChange(actorSrc, targetIdentifier, currentGroup, newGroup)
    if actorSrc == 0 then return true end -- console
    if not canManage(actorSrc) then return false, "Vous n'avez pas la permission de changer les rangs." end
    local actorLevel = levelOf(groupOf(actorSrc))
    local actorId = staffIdentity(actorSrc)
    if targetIdentifier and targetIdentifier == actorId then return false, 'Vous ne pouvez pas modifier votre propre rang.' end
    if levelOf(currentGroup) >= actorLevel then return false, 'Ce joueur a un rang égal ou supérieur au vôtre.' end
    if levelOf(newGroup) >= actorLevel then return false, 'Vous ne pouvez pas donner un rang égal ou supérieur au vôtre.' end
    return true
end

-- =====================================================================
--  Lier manuellement l'identifiant Discord d'un membre (dashboard, Gérant Staffs / Fonda)
--  Utile pour un membre qui ne s'est pas encore connecté depuis l'installation.
--  StaffDash_LinkDiscord(source de l'auteur, identifier du membre, identifiant Discord, function(ok, message) end)
-- =====================================================================
exports('StaffDash_LinkDiscord', function(actorSrc, identifier, discordId, cb)
    local function reply(ok, msg) if cb then cb(ok, msg) end end
    if not canManage(actorSrc) then return reply(false, "Vous n'avez pas la permission.") end
    if not (player_data and player_data[identifier]) then return reply(false, 'Membre introuvable.') end
    discordId = tostring(discordId or ''):gsub('%D', '')
    if #discordId < 17 or #discordId > 20 then return reply(false, 'Identifiant Discord invalide (17 à 20 chiffres).') end
    fetchAvatar(discordId, function(url, _, status, dname)
        if status == 404 then return reply(false, "Aucun compte Discord avec cet identifiant.") end
        saveAvatar(identifier, discordId, url, dname)
        reply(true, 'Compte Discord lié.')
    end)
end)

-- =====================================================================
--  Fiche membre : identité RP, métier + job2 (grades, ancienneté), argent en banque
--  L'ancienneté est suivie à partir de l'installation du dashboard : le serveur note
--  la date à chaque changement de métier / job2 (avant, ESX ne la garde pas).
-- =====================================================================
local function trackJobs(identifier, job, job2)
    local row = MySQL.single.await('SELECT * FROM `wolfadmin_staff_jobs` WHERE `identifier` = ?', { identifier })
    local now = os.time()
    if not row then
        MySQL.insert('INSERT INTO `wolfadmin_staff_jobs` (`identifier`, `job`, `job_since`, `job2`, `job2_since`) VALUES (?, ?, ?, ?, ?)',
            { identifier, job, now, job2, now })
        return now, now, false, false
    end
    local jobSince, job2Since = row.job_since, row.job2_since
    local jobExact, job2Exact = row.job_exact == 1, row.job2_exact == 1
    if row.job ~= job then jobSince, jobExact = now, true end
    if row.job2 ~= job2 then job2Since, job2Exact = now, true end
    if row.job ~= job or row.job2 ~= job2 then
        MySQL.update('UPDATE `wolfadmin_staff_jobs` SET `job` = ?, `job_since` = ?, `job_exact` = ?, `job2` = ?, `job2_since` = ?, `job2_exact` = ? WHERE `identifier` = ?',
            { job, jobSince, jobExact and 1 or 0, job2, job2Since, job2Exact and 1 or 0, identifier })
    end
    return jobSince, job2Since, jobExact, job2Exact
end

-- relevé des métiers des staffs connectés (au plus toutes les 10 min par membre)
local lastJobCheck = {}
function StaffDash_TrackOnline(src, identifier)
    if lastJobCheck[identifier] and os.time() - lastJobCheck[identifier] < 600 then return end
    lastJobCheck[identifier] = os.time()
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then trackJobs(identifier, xPlayer.job and xPlayer.job.name, xPlayer.job2 and xPlayer.job2.name) end
end

-- changements de métier en direct (date exacte)
AddEventHandler('esx:setJob', function(src, job, lastJob)
    if not (job and lastJob) or job.name == lastJob.name then return end
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and player_data and player_data[xPlayer.identifier] and player_data[xPlayer.identifier].group ~= 'user' then
        local job2 = xPlayer.job2 and xPlayer.job2.name or nil
        trackJobs(xPlayer.identifier, job.name, job2)
    end
end)

local function gradeLabel(tbl, jobCol, jobName, grade)
    if not jobName then return nil end
    local ok, label = pcall(MySQL.scalar.await,
        ('SELECT `label` FROM `%s` WHERE `%s` = ? AND `grade` = ?'):format(tbl, jobCol), { jobName, tonumber(grade) or 0 })
    return ok and label or nil
end
local function jobLabel(tbl, jobName)
    if not jobName then return nil end
    local ok, label = pcall(MySQL.scalar.await, ('SELECT `label` FROM `%s` WHERE `name` = ?'):format(tbl), { jobName })
    return ok and label or nil
end

exports('StaffDash_GetMemberInfo', function(identifier, cb)
    CreateThread(function()
        local info = {}
        local xPlayer = ESX.GetPlayerFromIdentifier and ESX.GetPlayerFromIdentifier(identifier)
        local row = MySQL.single.await('SELECT * FROM `users` WHERE `identifier` = ?', { identifier }) or {}

        info.firstname, info.lastname = row.firstname, row.lastname

        local job, jobGrade, job2, job2Grade
        if xPlayer then
            job, jobGrade = xPlayer.job and xPlayer.job.name, xPlayer.job and xPlayer.job.grade
            job2, job2Grade = xPlayer.job2 and xPlayer.job2.name, xPlayer.job2 and xPlayer.job2.grade
            info.bank = xPlayer.getAccount('bank') and xPlayer.getAccount('bank').money or 0
            info.job = { label = xPlayer.job and xPlayer.job.label, grade = xPlayer.job and xPlayer.job.grade_label }
            info.job2 = xPlayer.job2 and { label = xPlayer.job2.label, grade = xPlayer.job2.grade_label } or nil
        else
            job, jobGrade, job2, job2Grade = row.job, row.job_grade, row.job2, row.job2_grade
            local ok, accounts = pcall(json.decode, row.accounts or '{}')
            info.bank = ok and type(accounts) == 'table' and tonumber(accounts.bank) or 0
            info.job = { label = jobLabel('jobs', job) or job, grade = gradeLabel('job_grades', 'job_name', job, jobGrade) }
            info.job2 = job2 and { label = jobLabel('jobs2', job2) or job2, grade = gradeLabel('job2_grades', 'job2_name', job2, job2Grade) } or nil
        end

        local jobSince, job2Since, jobExact, job2Exact = trackJobs(identifier, job, job2)
        info.job.since, info.job.exact = jobSince, jobExact
        if info.job2 then info.job2.since, info.job2.exact = job2Since, job2Exact end
        cb(info)
    end)
end)

-- =====================================================================
--  Semaines, agrégats, absences, récap Discord
-- =====================================================================
-- lundi 00:00 de la semaine en cours (heure du serveur)
function StaffDash_WeekStart(ts)
    ts = ts or os.time()
    local t = os.date('*t', ts)
    local sinceMonday = (t.wday + 5) % 7
    return os.time({ year = t.year, month = t.month, day = t.day - sinceMonday, hour = 0, min = 0, sec = 0 })
end

-- activité par membre entre deux dates (timestamps) : reports, sanctions, temps de jeu
function StaffDash_Aggregate(fromTs, toTs)
    local out = {}
    local function e(id) out[id] = out[id] or { reports = 0, closed = 0, sanctions = 0, playMin = 0 }; return out[id] end
    for _, r in ipairs(MySQL.query.await([[
        SELECT `identifier`, `type`, COUNT(*) AS `c` FROM `wolfadmin_staff_events`
        WHERE `created_at` >= FROM_UNIXTIME(?) AND `created_at` < FROM_UNIXTIME(?) GROUP BY `identifier`, `type`
    ]], { fromTs, toTs }) or {}) do
        local x, c = e(r.identifier), tonumber(r.c) or 0
        if r.type == 'report_taken' then x.reports = x.reports + c
        elseif r.type == 'report_closed' then x.closed = x.closed + c
        elseif r.type == 'jail' then x.sanctions = x.sanctions + c end -- jails seulement
    end
    for _, r in ipairs(MySQL.query.await([[
        SELECT `identifier`, SUM(`play_min`) AS `p` FROM `wolfadmin_staff_daily`
        WHERE `day` >= DATE(FROM_UNIXTIME(?)) AND `day` < DATE(FROM_UNIXTIME(?)) GROUP BY `identifier`
    ]], { fromTs, toTs }) or {}) do
        e(r.identifier).playMin = tonumber(r.p) or 0
    end
    return out
end

-- absences en cours (aujourd'hui) et à venir, par membre
function StaffDash_ActiveAbsences()
    local current, byMember = {}, {}
    for _, r in ipairs(MySQL.query.await([[
        SELECT `id`, `identifier`, UNIX_TIMESTAMP(`start_date`) AS `s`, UNIX_TIMESTAMP(`end_date`) AS `e`, `reason`, `created_by`,
               (CURDATE() BETWEEN `start_date` AND `end_date`) AS `now`
        FROM `wolfadmin_staff_absences` WHERE `end_date` >= CURDATE() ORDER BY `start_date`
    ]]) or {}) do
        local a = { id = r.id, start = tonumber(r.s), finish = tonumber(r.e), reason = r.reason, by = r.created_by }
        byMember[r.identifier] = byMember[r.identifier] or {}
        table.insert(byMember[r.identifier], a)
        if tonumber(r.now) == 1 and not current[r.identifier] then current[r.identifier] = a end
    end
    return { current = current, byMember = byMember }
end

-- « 20/10 » ou « 20/10/2026 » -> 'AAAA-MM-JJ'
local function parseDate(str, refYear)
    local d, m, y = tostring(str or ''):match('^(%d%d?)[/%-%.](%d%d?)[/%-%.]?(%d*)$')
    d, m, y = tonumber(d), tonumber(m), tonumber(y)
    if not d or not m or d < 1 or d > 31 or m < 1 or m > 12 then return nil end
    if y and y < 100 then y = 2000 + y end
    y = y or refYear or tonumber(os.date('%Y'))
    local ts = os.time({ year = y, month = m, day = d, hour = 12 })
    return os.date('%Y-%m-%d', ts), ts
end

-- StaffDash_AddAbsence(source de l'auteur, identifier du membre (nil = lui-même), début, fin, raison, function(ok, message) end)
function StaffDash_AddAbsence(actorSrc, identifier, startStr, endStr, reason, cb)
    local function reply(ok, msg) if cb then cb(ok, msg) end end
    local actorId, actorName = staffIdentity(actorSrc)
    identifier = identifier or actorId
    if not identifier or not (player_data and player_data[identifier]) then return reply(false, 'Membre introuvable.') end
    if identifier ~= actorId and not canManage(actorSrc) then return reply(false, "Vous ne pouvez déclarer que vos propres absences.") end
    if (player_data[identifier].group or 'user') == 'user' then return reply(false, "Ce joueur ne fait pas partie du staff.") end

    local s1, t1 = parseDate(startStr)
    local s2, t2 = parseDate(endStr)
    if not s1 or not s2 then return reply(false, 'Dates invalides. Exemple : 20/10 27/10') end
    if t2 < t1 then -- ex. 28/12 -> 04/01 : l'année suivante
        s2, t2 = parseDate(endStr, tonumber(os.date('%Y', t1)) + 1)
    end
    if (t2 - t1) / 86400 > (StaffDashConfig.absenceMaxDays or 60) then
        return reply(false, ('Absence trop longue (%d jours maximum).'):format(StaffDashConfig.absenceMaxDays or 60))
    end
    if t2 < os.time() - 86400 then return reply(false, 'Cette absence est déjà terminée.') end
    reason = tostring(reason or ''):sub(1, 255)
    if #reason < 3 then return reply(false, 'Indique une raison.') end

    MySQL.insert('INSERT INTO `wolfadmin_staff_absences` (`identifier`, `start_date`, `end_date`, `reason`, `created_by`, `created_at`) VALUES (?, ?, ?, ?, ?, ?)',
        { identifier, s1, s2, reason, actorName, os.time() }, function()
            local who = player_data[identifier].name or identifier
            WolfAdmin.logs(StaffDashConfig.logWebhook ~= '' and StaffDashConfig.logWebhook or WolfAdmin.Webhook['deleteVeh'],
                '**Absence staff déclarée**',
                ('- Membre : **%s**\n- Du %s au %s\n- Raison : %s\n- Déclarée par : %s'):format(
                    who, os.date('%d/%m/%Y', t1), os.date('%d/%m/%Y', t2), reason, actorName or '?'), 3447003)
            reply(true, ('Absence enregistrée du %s au %s.'):format(os.date('%d/%m', t1), os.date('%d/%m', t2)))
        end)
end
exports('StaffDash_AddAbsence', StaffDash_AddAbsence)

exports('StaffDash_RemoveAbsence', function(actorSrc, id, cb)
    local function reply(ok, msg) if cb then cb(ok, msg) end end
    local row = MySQL.single.await('SELECT `identifier` FROM `wolfadmin_staff_absences` WHERE `id` = ?', { tonumber(id) })
    if not row then return reply(false, 'Absence introuvable.') end
    local actorId = staffIdentity(actorSrc)
    if row.identifier ~= actorId and not canManage(actorSrc) then return reply(false, "Vous n'avez pas la permission.") end
    MySQL.update.await('DELETE FROM `wolfadmin_staff_absences` WHERE `id` = ?', { tonumber(id) })
    reply(true, 'Absence supprimée.')
end)

-- /absence 20/10 27/10 raison   |   /absence liste   |   /absence annuler
RegisterCommand('absence', function(src, args)
    if src == 0 or not staffOnline[src] then return end
    local function notify(msg) TriggerClientEvent('WolfAdmin:notify', src, msg) end
    local sub = (args[1] or ''):lower()
    local identifier = staffIdentity(src)

    if sub == 'liste' or sub == 'annuler' then
        local rows = MySQL.query.await('SELECT `id`, DATE_FORMAT(`start_date`, \'%d/%m\') AS `s`, DATE_FORMAT(`end_date`, \'%d/%m\') AS `e`, `reason` FROM `wolfadmin_staff_absences` WHERE `identifier` = ? AND `end_date` >= CURDATE() ORDER BY `start_date`', { identifier }) or {}
        if #rows == 0 then return notify('Aucune absence en cours ou à venir.') end
        if sub == 'annuler' then
            local last = rows[#rows]
            MySQL.update.await('DELETE FROM `wolfadmin_staff_absences` WHERE `id` = ?', { last.id })
            return notify(('~g~Absence du %s au %s annulée.'):format(last.s, last.e))
        end
        local lines = {}
        for _, r in ipairs(rows) do lines[#lines + 1] = ('%s → %s : %s'):format(r.s, r.e, r.reason) end
        return notify(table.concat(lines, '\n'))
    end

    local reason = table.concat(args, ' ', 3)
    StaffDash_AddAbsence(src, nil, args[1], args[2], reason, function(ok, msg)
        notify((ok and '~g~' or '~r~') .. msg .. (ok and '' or '\nUsage : /absence 20/10 27/10 raison'))
    end)
end, false)

-- ====== Récap hebdomadaire sur Discord ======
local function namesOf(list, max)
    local out = {}
    for i = 1, math.min(#list, max) do out[#out + 1] = list[i] end
    if #list > max then out[#out + 1] = ('… et %d autre(s)'):format(#list - max) end
    return #out > 0 and table.concat(out, '\n') or 'Aucun'
end

local function hm(min) min = math.floor(min or 0); return ('%d h %02d'):format(min // 60, min % 60) end

function StaffDash_SendRecap(force)
    local cfg = StaffDashConfig.recap or {}
    if not cfg.webhook or cfg.webhook == '' then return false, 'Aucun webhook de récap configuré (StaffDashConfig.recap.webhook).' end

    local thisWeek = StaffDash_WeekStart()
    local from, to = thisWeek - 7 * 86400, thisWeek
    local agg = StaffDash_Aggregate(from, to)
    local _, byName = rankInfo()
    local absences = StaffDash_ActiveAbsences().current
    local members = {}
    for identifier, data in pairs(player_data or {}) do
        if data and byName[data.group] then
            local a = agg[identifier] or { reports = 0, closed = 0, sanctions = 0, playMin = 0 }
            members[#members + 1] = { id = identifier, name = data.name or '?', group = data.group, rank = byName[data.group].label,
                last = toTs(data.last_connection), a = a }
        end
    end

    local tot = { reports = 0, closed = 0, sanctions = 0, playMin = 0, active = 0 }
    for _, m in ipairs(members) do
        tot.reports = tot.reports + m.a.reports; tot.closed = tot.closed + m.a.closed
        tot.sanctions = tot.sanctions + m.a.sanctions; tot.playMin = tot.playMin + m.a.playMin
        if m.a.playMin > 0 then tot.active = tot.active + 1 end
    end

    local function top(key, fmt)
        table.sort(members, function(x, y) return x.a[key] > y.a[key] end)
        local medals, lines = { '🥇', '🥈', '🥉' }, {}
        for i = 1, math.min(cfg.top or 5, #members) do
            local m = members[i]
            if m.a[key] <= 0 then break end
            lines[#lines + 1] = ('%s **%s** (%s) : %s'):format(medals[i] or ('%d.'):format(i), m.name, m.rank, fmt(m.a[key]))
        end
        return #lines > 0 and table.concat(lines, '\n') or 'Aucun'
    end

    local missed, inactive = {}, {}
    for _, m in ipairs(members) do
        local obj = StaffDashConfig.objectives and StaffDashConfig.objectives[m.group]
        if obj and not absences[m.id] and (m.a.playMin < (obj.hours or 0) * 60 or m.a.reports < (obj.reports or 0)) then
            missed[#missed + 1] = ('%s (%s) : %s / %d h, %d / %d reports'):format(m.name, m.rank, hm(m.a.playMin), obj.hours or 0, m.a.reports, obj.reports or 0)
        end
        if not absences[m.id] and (not m.last or os.time() - m.last >= 7 * 86400) then
            inactive[#inactive + 1] = ('%s (%s) : %s'):format(m.name, m.rank, m.last and os.date('dernière connexion le %d/%m', m.last) or 'jamais connecté')
        end
    end
    local absentList = {}
    for id, a in pairs(absences) do
        local d = player_data[id]
        absentList[#absentList + 1] = ('%s : jusqu\'au %s (%s)'):format(d and d.name or id, os.date('%d/%m', a.finish), a.reason)
    end

    local embed = {
        title = ('📊 Récap staff : semaine du %s au %s'):format(os.date('%d/%m', from), os.date('%d/%m', to - 1)),
        color = 1052771,
        fields = {
            { name = 'Statistiques globales', value = ('**%d** reports pris en charge (%d clôturés)\n**%d** jails\n**%s** de présence staff\n**%d / %d** membres actifs'):format(
                tot.reports, tot.closed, tot.sanctions, hm(tot.playMin), tot.active, #members), inline = false },
            { name = '🏆 Reports pris en charge', value = top('reports', function(v) return v .. ' report(s)' end), inline = true },
            { name = '⏱️ Temps de présence', value = top('playMin', hm), inline = true },
            { name = ('⚠️ Objectifs non atteints (%d)'):format(#missed), value = namesOf(missed, 15), inline = false },
            { name = ('💤 Inactifs depuis 7 jours ou plus (%d)'):format(#inactive), value = namesOf(inactive, 15), inline = false },
            { name = ('🌴 Absences en cours (%d)'):format(#absentList), value = namesOf(absentList, 10), inline = false },
        },
        footer = { text = 'Parislife RP · Dashboard staff' },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }
    for _, f in ipairs(embed.fields) do if #f.value > 1024 then f.value = f.value:sub(1, 1000) .. '…' end end

    PerformHttpRequest(cfg.webhook, function() end, 'POST', json.encode({ username = 'Dashboard staff', embeds = { embed } }),
        { ['Content-Type'] = 'application/json' })
    MySQL.insert('INSERT INTO `wolfadmin_staff_settings` (`name`, `value`) VALUES (\'last_recap\', ?) ON DUPLICATE KEY UPDATE `value` = VALUES(`value`)',
        { tostring(thisWeek) })
    return true, 'Récap envoyé.'
end

CreateThread(function()
    Wait(60000)
    while true do
        local cfg = StaffDashConfig.recap or {}
        if cfg.webhook and cfg.webhook ~= '' then
            local t = os.date('*t')
            if (t.wday - 1) == (cfg.weekday or 1) and t.hour >= (cfg.hour or 10) then
                local last = MySQL.scalar.await("SELECT `value` FROM `wolfadmin_staff_settings` WHERE `name` = 'last_recap'")
                if tostring(last) ~= tostring(StaffDash_WeekStart()) then StaffDash_SendRecap() end
            end
        end
        Wait(10 * 60000)
    end
end)

-- console : « staffrecap » = envoie le récap tout de suite (test)
RegisterCommand('staffrecap', function(src)
    if src ~= 0 then return end
    local _, msg = StaffDash_SendRecap(true)
    print('^3[StaffDash]^0 ' .. msg)
end, true)
