local _ENV = PRLF_Core.Env("retour") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("retour") then return end

-- =====================================================================
--  PRLF_Core : messages privés Discord personnels + bonus de retour
--   1. Bienvenue            4. Ton entreprise a besoin de toi (patrons)
--   2. Paliers de jeu       5. Factures impayées
--   3. Anniversaire         6. Tu nous manques (+ bonus de retour en jeu)
--  Tous les messages passent par UNE file d'envoi : limites par jour et par semaine,
--  horaires, pause entre deux envois, arrêt immédiat si Discord demande d'attendre.
-- =====================================================================
local Config = ConfigRetour
local L = Config.Limits or {}

-- tolère les petites erreurs de config :
--   lien sans « https:// »  -> ajouté (sinon Discord n'en fait pas un lien cliquable)
--   lien complet du salon   -> on garde seulement l'ID (le dernier nombre)
local function fixLink(url)
    url = tostring(url or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if url ~= '' and not url:match('^https?://') then url = 'https://' .. url end
    return url
end
Config.ConnectLink = fixLink(Config.ConnectLink)
Config.DiscordLink = fixLink(Config.DiscordLink)
Config.Image = fixLink(Config.Image)
if Config.Absence and Config.Absence.PatchNotesChannel then
    Config.Absence.PatchNotesChannel = tostring(Config.Absence.PatchNotesChannel):match('(%d+)%D*$') or ''
end
local ESX = exports['es_extended']:getSharedObject()
local DAY = 86400

-- ====== Base de données ======
local function addColumn(tbl, col, def)
    local n = MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?]], { tbl, col })
    if tonumber(n) == 0 then MySQL.query.await(('ALTER TABLE `%s` ADD COLUMN `%s` %s'):format(tbl, col, def)) end
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_player_activity` (
            `identifier`  VARCHAR(60)  NOT NULL,
            `name`        VARCHAR(100) NOT NULL DEFAULT '',
            `discord_id`  VARCHAR(30)  NULL,
            `first_seen`  INT          NOT NULL DEFAULT 0,
            `last_seen`   INT          NOT NULL DEFAULT 0,
            `play_min`    INT          NOT NULL DEFAULT 0,
            `last_bonus`  INT          NOT NULL DEFAULT 0,
            `last_dm`     INT          NOT NULL DEFAULT 0,
            `dm_count`    INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`),
            KEY `last_seen` (`last_seen`)
        )
    ]])
    addColumn('prlf_player_activity', 'dm_optout', 'TINYINT NOT NULL DEFAULT 0')
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_daily_play` (
            `identifier` VARCHAR(60) NOT NULL,
            `day`        VARCHAR(10) NOT NULL,
            `minutes`    INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `day`),
            KEY `day` (`day`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_streak` (
            `identifier` VARCHAR(60) NOT NULL,
            `streak`     INT         NOT NULL DEFAULT 0,
            `best`       INT         NOT NULL DEFAULT 0,
            `last_day`   VARCHAR(10) NOT NULL DEFAULT '',
            PRIMARY KEY (`identifier`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_dm_threads` (
            `identifier` VARCHAR(60) NOT NULL,
            `thread_id`  VARCHAR(30) NOT NULL,
            `created_at` INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        )
    ]])
    addColumn('prlf_player_activity', 'welcome_sent', 'TINYINT NOT NULL DEFAULT 0')
    addColumn('prlf_player_activity', 'milestone_hours', 'INT NOT NULL DEFAULT 0')
    addColumn('prlf_player_activity', 'anniv_years', 'INT NOT NULL DEFAULT 0')
    addColumn('prlf_player_activity', 'pending_money', 'INT NOT NULL DEFAULT 0')
    addColumn('prlf_player_activity', 'pending_reason', 'VARCHAR(120) NULL')
    addColumn('prlf_player_activity', 'newbie_bonus', 'TINYINT NOT NULL DEFAULT 0')
    addColumn('prlf_player_activity', 'first_session_min', 'INT NULL')   -- ParislifeRP : durée de la 1re session (minutes)
    addColumn('prlf_player_activity', 'not_in_guild', 'INT NOT NULL DEFAULT 0') -- ParislifeRP : absent du Discord depuis (0 = présent)

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_retour_daily` (
            `day`    DATE NOT NULL,
            `sent`   INT  NOT NULL DEFAULT 0,
            `failed` INT  NOT NULL DEFAULT 0,
            PRIMARY KEY (`day`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_txadmin_bans` (
            `action_id`  VARCHAR(20)  NOT NULL,
            `ids`        TEXT         NOT NULL,
            `reason`     VARCHAR(255) NULL,
            `expiration` INT          NULL,
            `revoked`    TINYINT      NOT NULL DEFAULT 0,
            `created_at` INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`action_id`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_dm_log` (
            `id`         INT         NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(60) NOT NULL,
            `kind`       VARCHAR(20) NOT NULL,
            `sent_at`    INT         NOT NULL,
            PRIMARY KEY (`id`),
            KEY `ident_kind` (`identifier`, `kind`)
        )
    ]])
    MySQL.update('DELETE FROM `prlf_dm_log` WHERE `sent_at` < ?', { os.time() - 180 * DAY })
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_dm_attempts` (
            `id`         INT          NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(60)  NOT NULL,
            `kind`       VARCHAR(20)  NOT NULL,
            `ok`         TINYINT      NOT NULL DEFAULT 0,
            `reason`     VARCHAR(160) NULL,
            `at`         INT          NOT NULL,
            PRIMARY KEY (`id`),
            KEY `at` (`at`),
            KEY `kind_at` (`kind`, `at`)
        )
    ]])
    MySQL.update('DELETE FROM `prlf_dm_attempts` WHERE `at` < ?', { os.time() - 60 * DAY })

    -- Nos tables prennent l'encodage par défaut de la base, qui peut être différent de celui
    -- de la table `users` d'ESX (ex. utf8mb4_uca1400_ai_ci contre utf8mb4_unicode_ci) :
    -- MySQL refuse alors de les comparer. On aligne nos tables sur la table users.
    local usersCollation = MySQL.scalar.await([[SELECT `COLLATION_NAME` FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'identifier']])
    if usersCollation and usersCollation ~= '' then
        local charset = usersCollation:match('^([^_]+)') or 'utf8mb4'
        for _, tbl in ipairs({ 'prlf_player_activity', 'prlf_dm_log' }) do
            local current = MySQL.scalar.await([[SELECT `COLLATION_NAME` FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = 'identifier']], { tbl })
            if current and current ~= usersCollation then
                MySQL.query.await(('ALTER TABLE `%s` CONVERT TO CHARACTER SET %s COLLATE %s'):format(tbl, charset, usersCollation))
                print(('[PRLF_Core:retour] table %s alignée sur l\'encodage de users (%s)'):format(tbl, usersCollation))
            end
        end
    end

    -- 1er démarrage : dernière connexion connue de wolf-admin (bonus de retour pour les anciens)
    local hasWolf = MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wolfadmin_players']])
    if tonumber(hasWolf) == 1 then
        local n = MySQL.update.await([[
            INSERT IGNORE INTO `prlf_player_activity` (`identifier`, `name`, `first_seen`, `last_seen`, `play_min`, `welcome_sent`)
            SELECT `identifier`, COALESCE(`name`, ''), COALESCE(UNIX_TIMESTAMP(`first_connection`), 0), COALESCE(UNIX_TIMESTAMP(`last_connection`), 0),
                   IF(UNIX_TIMESTAMP(`last_connection`) - UNIX_TIMESTAMP(`first_connection`) > 86400, ?, 0), 1
            FROM `wolfadmin_players` WHERE `last_connection` IS NOT NULL
        ]], { (Config.Bonus.MinPlaytimeHours or 0) * 60 })
        if n and n > 0 then print(('[PRLF_Core:retour] %d joueur(s) repris de wolf-admin'):format(n)) end
    end
end)

-- ====== Outils ======
local function discordIdOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, 8) == 'discord:' then return id:sub(9) end
    end
end

local function money(v)
    local s = tostring(math.floor(v or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (s:gsub('^ ', '')) .. ' €'
end

-- « nouveau joueur » : parti peu de temps après sa toute 1re connexion
local function isNewPlayer(row)
    local N = Config.NewPlayer or {}
    return (row.first_seen or 0) > 0 and (row.last_seen or 0) - row.first_seen <= (N.NewForDays or 7) * 86400
end

-- fiche du joueur ; « name » = prénom et nom RP (table users d'ESX), sinon son pseudo FiveM
local function getRow(identifier)
    local row = MySQL.single.await([[SELECT a.*, u.`firstname`, u.`lastname` FROM `prlf_player_activity` a
        LEFT JOIN `users` u ON u.`identifier` = a.`identifier` WHERE a.`identifier` = ?]], { identifier })
    if row then
        row.pseudo = row.name
        local first, last = row.firstname or '', row.lastname or ''
        if (Config.NameStyle or 'rp') == 'rp' and (first ~= '' or last ~= '') then
            row.name = (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')
        end
    end
    return row
end

-- =====================================================================
--  Anti-cheaters : bans txAdmin
--  - en direct : événements txAdmin (ban / levée de ban)
--  - au démarrage : lecture du fichier des bans de txAdmin (bans déjà existants)
-- =====================================================================
local X = Config.Exclusions or {}
local banned = { discord = {}, license = {} } -- en mémoire, rechargé toutes les 10 min

local function reloadBans()
    local d, l = {}, {}
    local now = os.time()
    for _, r in ipairs(MySQL.query.await('SELECT `ids`, `expiration` FROM `prlf_txadmin_bans` WHERE `revoked` = 0') or {}) do
        if not r.expiration or r.expiration == 0 or r.expiration > now then
            local ok, ids = pcall(json.decode, r.ids or '[]')
            for _, id in ipairs(ok and ids or {}) do
                id = tostring(id)
                if id:sub(1, 8) == 'discord:' then d[id:sub(9)] = true
                elseif id:sub(1, 8) == 'license:' then l[id:sub(9)] = true end
            end
        end
    end
    banned = { discord = d, license = l }
end

local function saveBan(actionId, ids, reason, expiration)
    if not actionId or type(ids) ~= 'table' then return end
    MySQL.insert.await([[INSERT INTO `prlf_txadmin_bans` (`action_id`, `ids`, `reason`, `expiration`, `revoked`, `created_at`) VALUES (?, ?, ?, ?, 0, ?)
        ON DUPLICATE KEY UPDATE `ids` = VALUES(`ids`), `reason` = VALUES(`reason`), `expiration` = VALUES(`expiration`)]],
        { tostring(actionId), json.encode(ids), reason and tostring(reason):sub(1, 255) or nil, tonumber(expiration) or nil, os.time() })
end

-- le joueur (ligne de prlf_player_activity) est-il banni ?
local function isBanned(row)
    if not X.TxAdminBans or not row then return false end
    if row.discord_id and banned.discord[tostring(row.discord_id)] then return true end
    -- identifiant ESX = licence (avec ou sans « char1: » devant)
    local hash = tostring(row.identifier or ''):match('([%x]+)$')
    return hash ~= nil and banned.license[hash] == true
end

-- temps de jeu suffisant pour les messages « classiques » (hors nouveaux joueurs)
local function enoughPlaytime(row)
    return (row.play_min or 0) >= (X.MinPlaytimeHours or 0) * 60
end

-- txAdmin : nouveau ban
AddEventHandler('txAdmin:events:playerBanned', function(e)
    if type(e) ~= 'table' then return end
    local exp = e.expiration
    if exp == false or exp == nil then exp = 0 end
    if type(exp) == 'number' and exp > 1e12 then exp = math.floor(exp / 1000) end -- millisecondes
    saveBan(e.actionId, e.targetIds or {}, e.reason, exp)
    reloadBans()
end)

-- txAdmin : ban levé
AddEventHandler('txAdmin:events:actionRevoked', function(e)
    if type(e) ~= 'table' or not e.actionId then return end
    MySQL.update.await('UPDATE `prlf_txadmin_bans` SET `revoked` = 1 WHERE `action_id` = ?', { tostring(e.actionId) })
    reloadBans()
end)

-- lecture du fichier des bans de txAdmin (bans existants avant l'installation)
local function importTxAdminFile()
    if not X.TxAdminBans then return end
    local candidates = {}
    if X.TxPlayersDB and X.TxPlayersDB ~= '' then candidates[#candidates + 1] = X.TxPlayersDB end
    for _, base in ipairs({ '', '../', '../../', '../../../' }) do
        candidates[#candidates + 1] = base .. 'txData/default/data/playersDB.json'
    end
    local content, used
    for _, path in ipairs(candidates) do
        local f = io.open(path, 'r')
        if f then content = f:read('*a'); f:close(); used = path; break end
    end
    if not content then
        print('[PRLF_Core:retour] fichier des bans txAdmin introuvable : seuls les nouveaux bans seront pris en compte (renseigne Exclusions.TxPlayersDB)')
        return
    end
    local ok, db = pcall(json.decode, content)
    if not ok or type(db) ~= 'table' then return print('[PRLF_Core:retour] fichier txAdmin illisible : ' .. used) end
    local n = 0
    for _, a in ipairs(db.actions or {}) do
        if a.type == 'ban' and type(a.ids) == 'table' then
            local revoked = type(a.revocation) == 'table' and a.revocation.timestamp ~= nil and a.revocation.timestamp ~= json.null
            local exp = (a.expiration == false or a.expiration == nil) and 0 or tonumber(a.expiration) or 0
            if exp > 1e12 then exp = math.floor(exp / 1000) end
            if revoked then
                MySQL.update.await('UPDATE `prlf_txadmin_bans` SET `revoked` = 1 WHERE `action_id` = ?', { tostring(a.id) })
            elseif exp == 0 or exp > os.time() then
                saveBan(a.id, a.ids, a.reason, exp)
                n = n + 1
            end
        end
    end
    print(('[PRLF_Core:retour] %d ban(s) txAdmin en cours repris depuis %s'):format(n, used))
end

CreateThread(function()
    Wait(5000)
    pcall(importTxAdminFile)
    reloadBans()
    while true do
        Wait(10 * 60000)
        reloadBans() -- bans expirés retirés automatiquement
    end
end)

-- ====== Discord ======
local blockedUntil = 0 -- Discord a demandé d'attendre (429)

local function discord(method, path, body, cb)
    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then return cb and cb(0) end
    PerformHttpRequest('https://discord.com/api/v10' .. path, function(status, resp)
        local ok, data = pcall(json.decode, resp or '')
        data = ok and data or nil
        if status == 429 then
            local wait = math.ceil(tonumber(data and data.retry_after) or 60)
            blockedUntil = os.time() + ((data and data.global) and 24 * 3600 or math.max(wait, 600))
            print(('[PRLF_Core:retour] Discord limite les envois (429) : MP suspendus jusqu\'à %s'):format(os.date('%H:%M', blockedUntil)))
        end
        if cb then cb(status, data) end
    end, method, body and json.encode(body) or '', { ['Authorization'] = 'Bot ' .. token, ['Content-Type'] = 'application/json' })
end

local function awaitDiscord(method, path, body)
    local p = promise.new()
    discord(method, path, body, function(status, data) p:resolve({ status, data }) end)
    return table.unpack(Citizen.Await(p))
end

local function sentToday()
    return tonumber(MySQL.scalar.await('SELECT `sent` FROM `prlf_retour_daily` WHERE `day` = CURDATE()')) or 0
end

local function countDay(ok)
    MySQL.insert('INSERT INTO `prlf_retour_daily` (`day`, `sent`, `failed`) VALUES (CURDATE(), ?, ?) ON DUPLICATE KEY UPDATE `sent` = `sent` + VALUES(`sent`), `failed` = `failed` + VALUES(`failed`)',
        { ok and 1 or 0, ok and 0 or 1 })
end

local function sentThisWeek(identifier)
    return tonumber(MySQL.scalar.await("SELECT COUNT(*) FROM `prlf_dm_log` WHERE `identifier` = ? AND `kind` <> 'welcome' AND `sent_at` >= ?",
        { identifier, os.time() - 7 * DAY })) or 0
end

local function lastOfKind(identifier, kind)
    return tonumber(MySQL.scalar.await('SELECT MAX(`sent_at`) FROM `prlf_dm_log` WHERE `identifier` = ? AND `kind` = ?', { identifier, kind })) or 0
end

-- embed commun : titre, texte, champs, liens, bas de page (désinscription)
local function embed(title, lines, fields)
    local links = {}
    local TX = Config.Texts or {}
    if Config.ConnectLink ~= '' then links[#links + 1] = ('[%s](%s)'):format(TX.LinkConnect or 'Rejoindre le serveur', Config.ConnectLink) end
    if Config.DiscordLink ~= '' then links[#links + 1] = ('[%s](%s)'):format(TX.LinkDiscord or 'Discord', Config.DiscordLink) end
    fields = fields or {}
    if #links > 0 then fields[#fields + 1] = { name = TX.LinksTitle or '🔗 Liens', value = table.concat(links, '  •  ') } end
    local e = {
        title = title,
        description = table.concat(lines, '\n'),
        color = Config.Color or 1052771,
        fields = fields,
        footer = { text = ((Config.Texts or {}).Footer or '{server} · Pour ne plus recevoir ces messages : /mp off en jeu')
            :gsub('{server}', Config.ServerName) },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }
    if Config.Image ~= '' then e.image = { url = Config.Image } end
    return { embeds = { e } }
end

-- ====== Textes (config/retour.lua > Texts) ======
local T = Config.Texts or {}

-- remplace {name}, {days}... ; un mot-clé inconnu reste tel quel
local function fill(str, vars)
    vars = vars or {}
    vars.server = vars.server or Config.ServerName
    return (tostring(str or ''):gsub('{(%w+)}', function(k)
        local v = vars[k]
        if v == nil then return '{' .. k .. '}' end
        return tostring(v)
    end))
end

-- bloc { Title, Lines } -> titre, lignes ({tips} = conseils de bienvenue ; ligne vide après remplacement d'un seul mot-clé = supprimée)
local function block(b, vars)
    local lines = {}
    for _, line in ipairs((b and b.Lines) or {}) do
        if line == '{tips}' then
            lines[#lines + 1] = table.concat(Config.Welcome.Tips or {}, '\n')
        else
            local out = fill(line, vars)
            if not (line:match('^{%w+}$') and out == '') then lines[#lines + 1] = out end
        end
    end
    return fill(b and b.Title or '', vars), lines
end

local function msg(b, vars, fields)
    local title, lines = block(b, vars)
    return embed(title, lines, fields)
end

-- ====== File d'envoi ======
-- item = { identifier, kind, build = function(row) return message, onSent end, scheduled = bool }
local queue, queued = {}, {}

-- ParislifeRP : joueurs absents du Discord du serveur -> on ne leur écrit plus tant qu'ils n'y sont pas revenus
-- (revérifié à leur prochaine connexion en jeu, et au plus tard tous les RecheckDays jours)
local notInGuild = {}
local function absentRecheck() return ((Config.Limits or {}).AbsentRecheckDays or 7) * 86400 end
CreateThread(function()
    Wait(15000)
    while true do
        local ok, rows = pcall(MySQL.query.await, 'SELECT `identifier`, `not_in_guild` FROM `prlf_player_activity` WHERE `not_in_guild` > ?',
            { os.time() - absentRecheck() })
        if ok and rows then
            local t = {}
            for _, r in ipairs(rows) do t[r.identifier] = r.not_in_guild end
            notInGuild = t
        end
        Wait(10 * 60000)
    end
end)
local function markGuild(identifier, absent)
    if absent then
        notInGuild[identifier] = os.time()
        MySQL.update('UPDATE `prlf_player_activity` SET `not_in_guild` = ? WHERE `identifier` = ?', { os.time(), identifier })
    elseif notInGuild[identifier] then
        notInGuild[identifier] = nil
        MySQL.update('UPDATE `prlf_player_activity` SET `not_in_guild` = 0 WHERE `identifier` = ?', { identifier })
    end
end

local function enqueue(identifier, kind, build, scheduled, opts)
    local key = identifier .. ':' .. kind
    if queued[key] then return false end
    -- absent du Discord du serveur : pas de message (sauf envoi manuel depuis TAZE)
    local ng = notInGuild[identifier]
    if ng and os.time() - ng < absentRecheck() and not (opts and opts.front) then return false end
    queued[key] = true
    local item = { identifier = identifier, kind = kind, build = build, scheduled = scheduled ~= false,
        ignoreWeekly = opts and opts.ignoreWeekly or false, manual = opts and opts.front or false, queuedAt = os.time() }
    -- ParislifeRP : file triée par priorité (config/retour.lua > Limits.Priority)
    -- envois manuels (TAZE) : toujours en tête de file
    local P = L.Priority or {}
    item.prio = (opts and opts.front) and 1000 or (P[kind] or P.default or 40)
    local pos = #queue + 1
    for i = 1, #queue do
        if (queue[i].prio or 40) < item.prio then pos = i break end
    end
    table.insert(queue, pos, item)
    TriggerEvent('prlf_staffdash:changed', 'dm')
    return true
end

-- ParislifeRP : message privé demandé par un autre module (ex. parrainage)
-- bloc = { Title, Lines } avec {name}, {server} et les variables données
AddEventHandler('prlf:retour:dm', function(identifier, kind, bloc, vars)
    if type(identifier) ~= 'string' or type(bloc) ~= 'table' then return end
    enqueue(identifier, tostring(kind or 'autre'), function(r)
        local v = {}
        for k, val in pairs(vars or {}) do v[k] = val end
        v.name = r.name
        return msg(bloc, v)
    end, true, { ignoreWeekly = true })
end)

-- heure actuelle avec les minutes (22 h 30 = 22.5)
local function hourNow() return tonumber(os.date('%H')) + tonumber(os.date('%M')) / 60 end

local function inHours()
    local h = hourNow()
    local hours = L.Hours or { 10, 21 }
    return h >= hours[1] and h < hours[2]
end

-- raison lisible d'un échec renvoyé par Discord (avec le code exact pour pouvoir diagnostiquer)
local function failReason(step, status, data)
    local code = type(data) == 'table' and tonumber(data.code) or nil
    local dmsg = type(data) == 'table' and data.message and tostring(data.message):sub(1, 80) or nil
    if status == 0 or status == nil then return 'Discord ne répond pas (bot hors ligne ou coupure réseau)' end
    if status == 401 then return 'Token du bot invalide' end
    if code == 50007 then return 'MP fermés, ou joueur absent du Discord du serveur' end
    if code == 10013 then return 'Compte Discord introuvable (supprimé ?)' end
    if code == 50278 then return 'Le joueur a bloqué les messages de ce bot' end
    if code == 40003 then return 'Trop de conversations ouvertes par le bot (limite Discord)' end
    if code == 20026 then return 'Bot signalé par l’anti-spam de Discord (code 20026)' end
    if code == 40002 then return 'Le compte du bot doit être vérifié (code 40002)' end
    if status == 403 and not code then return 'Bloqué par Discord / Cloudflare (trop de requêtes refusées)' end
    if status == 403 then return ('Refusé par Discord (code %s%s)'):format(tostring(code), dmsg and (' : ' .. dmsg) or '') end
    if status == 404 then return 'Compte Discord introuvable' end
    if status == 400 then return ('Message refusé par Discord (%s%s)'):format(step, code and (', code ' .. code) or '') end
    return ('Erreur Discord %s (%s%s)'):format(tostring(status), step, code and (', code ' .. code) or '')
end

-- =====================================================================
--  Disjoncteur : si Discord refuse plusieurs messages d'affilée pour une raison
--  qui ne vient pas du joueur (bot bloqué, anti-spam, Cloudflare…), on met les
--  envois en pause au lieu d'insister : insister aggrave le blocage.
-- =====================================================================
local PLAYER_SIDE = { [50007] = true, [10013] = true, [50278] = true } -- refus « normaux » (le joueur)
local failStreak, botStreak = 0, 0
local function trackResult(ok, status, data)
    if ok then failStreak, botStreak = 0, 0 return end
    failStreak = failStreak + 1
    local code = type(data) == 'table' and tonumber(data.code) or nil
    if not PLAYER_SIDE[code] and status ~= 404 then
        botStreak = botStreak + 1
        if botStreak == 1 then
            print(('[PRLF_Core:retour] refus Discord inhabituel : statut %s, réponse %s'):format(tostring(status),
                type(data) == 'table' and json.encode(data):sub(1, 300) or 'non lisible (Cloudflare ?)'))
        end
    end
    if botStreak >= 5 then
        blockedUntil = os.time() + 3600
        print(('[PRLF_Core:retour] 5 refus de Discord d\'affilée côté bot : MP suspendus jusqu\'à %s. Vérifie le bot (anti-spam, token, Cloudflare).'):format(os.date('%H:%M', blockedUntil)))
        failStreak, botStreak = 0, 0
    elseif failStreak >= 40 then
        blockedUntil = os.time() + 900
        print(('[PRLF_Core:retour] 40 échecs d\'affilée : pause des MP jusqu\'à %s.'):format(os.date('%H:%M', blockedUntil)))
        failStreak = 0
    end
end

local function logAttempt(item, ok, reason)
    MySQL.insert('INSERT INTO `prlf_dm_attempts` (`identifier`, `kind`, `ok`, `reason`, `at`) VALUES (?, ?, ?, ?, ?)',
        { item.identifier, item.kind, ok and 1 or 0, reason, os.time() }, function()
            TriggerEvent('prlf_staffdash:changed', 'dm') -- TAZE ouvert : mis à jour tout de suite
        end)
end

-- =====================================================================
--  Salon « Parislife Infos » : fil privé par joueur (quand les MP sont fermés)
-- =====================================================================
local I = Config.Infos or {}
local function infosOn() return I.Enabled ~= false and tostring(I.ChannelId or ''):match('^%d+$') ~= nil end

local function threadFor(row, forceNew)
    if not forceNew then
        local t = MySQL.scalar.await('SELECT `thread_id` FROM `prlf_dm_threads` WHERE `identifier` = ?', { row.identifier })
        if t then return t end
    end
    local name = (I.ThreadName or '📬 {name}'):gsub('{name}', function() return tostring(row.name or row.pseudo or 'Joueur') end):sub(1, 90)
    local st, th = awaitDiscord('POST', ('/channels/%s/threads'):format(I.ChannelId),
        { name = name, type = 12, invitable = false, auto_archive_duration = 1440 })
    if st == 429 then return nil, 'wait' end
    if (st ~= 200 and st ~= 201) or not th or not th.id then return nil, failReason('création du fil privé', st, th) end
    MySQL.query.await('REPLACE INTO `prlf_dm_threads` (`identifier`, `thread_id`, `created_at`) VALUES (?, ?, ?)', { row.identifier, th.id, os.time() })
    return th.id
end

-- renvoie true, ou false + raison, ou 'wait'
local lastSent = nil -- dernier message envoyé { channel, message } (pour y ajouter des réactions)
local function sendInThread(row, message)
    for attempt = 1, 2 do
        local tid, err = threadFor(row, attempt == 2)
        if err == 'wait' then return 'wait' end
        if not tid then return false, err end
        -- le fil s'archive tout seul après 24 h sans message (Discord limite le nombre de fils actifs) :
        -- on le rouvre, puis on (ré)ajoute le joueur (sans effet s'il y est déjà)
        local su = awaitDiscord('PATCH', ('/channels/%s'):format(tid), { archived = false })
        if su == 429 then return 'wait' end
        local sa, ra = awaitDiscord('PUT', ('/channels/%s/thread-members/%s'):format(tid, row.discord_id))
        if sa == 429 then return 'wait' end
        if sa == 404 and type(ra) == 'table' and tonumber(ra.code) == 10003 and attempt == 1 then
            -- fil supprimé à la main : on en recrée un
        else
            local body = {}
            for k, v in pairs(message) do body[k] = v end
            body.content = ('<@%s>%s'):format(row.discord_id, message.content and ('\n' .. message.content) or '')
            body.allowed_mentions = { users = { tostring(row.discord_id) } }
            local s2, resp = awaitDiscord('POST', ('/channels/%s/messages'):format(tid), body)
            if s2 == 429 then return 'wait' end
            if s2 == 200 then lastSent = { channel = tid, message = resp and resp.id } return true end
            if s2 == 404 and attempt == 1 then
                -- fil introuvable : on en recrée un
            else
                return false, failReason('envoi dans le salon tes-infos-et-cadeaux', s2, resp)
            end
        end
    end
    return false, 'Fil privé introuvable'
end

local function trySend(item)
    local row = getRow(item.identifier)
    if not row or not row.discord_id or row.dm_optout == 1 then return 'skip' end
    if isBanned(row) then return 'skip' end                                    -- banni par txAdmin : jamais
    if (row.not_in_guild or 0) > 0 and os.time() - row.not_in_guild < absentRecheck() and not item.manual then
        return 'skip'                                                          -- ParislifeRP : absent du Discord
    end
    local forNewPlayers = item.kind == 'welcome' or item.kind == 'newbie'
    if not forNewPlayers and not enoughPlaytime(row) then return 'skip' end   -- moins de 3 h de jeu
    if item.kind ~= 'welcome' and not item.ignoreWeekly and sentThisWeek(item.identifier) >= (L.MaxPerWeek or 2) then return 'skip' end
    lastSent = nil
    local message, onSent = item.build(row)
    if not message then return 'skip' end

    -- le bot ne peut écrire qu'aux membres du Discord : on vérifie d'abord (évite des centaines de refus)
    local guild = tostring(Config.GuildId or '')
    if guild:match('^%d+$') then
        local gs, gm = awaitDiscord('GET', ('/guilds/%s/members/%s'):format(guild, row.discord_id))
        if gs == 429 then return 'wait' end
        if gs == 404 then
            -- ParislifeRP : ne compte pas dans la limite du jour, et plus aucun message tant qu'il n'est pas revenu
            markGuild(item.identifier, true)
            logAttempt(item, false, 'Joueur absent du Discord du serveur (message non tenté)')
            if onSent then onSent(false) end
            return 'absent'
        end
        if gs == 200 then markGuild(item.identifier, false) end
        -- autre réponse (bot sans accès au serveur…) : on tente quand même le message
    end

    local ok, reason, code = false, nil, nil
    if infosOn() and I.Always then
        code = 50007 -- envoi direct dans le salon
    else
        local status, channel = awaitDiscord('POST', '/users/@me/channels', { recipient_id = row.discord_id })
        if status == 429 then return 'wait' end
        if status == 200 and channel and channel.id then
            local s2, resp = awaitDiscord('POST', ('/channels/%s/messages'):format(channel.id), message)
            if s2 == 429 then return 'wait' end
            ok = s2 == 200
            if ok then lastSent = { channel = channel.id, message = resp and resp.id } end
            if not ok then reason = failReason('envoi du message', s2, resp); code = type(resp) == 'table' and tonumber(resp.code) or nil end
            if ok or code ~= 50007 then trackResult(ok, s2, resp) end
        else
            reason = failReason('ouverture de la conversation', status, channel)
            code = type(channel) == 'table' and tonumber(channel.code) or nil
            if code ~= 50007 then trackResult(false, status, channel) end
        end
    end
    -- MP fermés (ou trop de conversations ouvertes) : on passe par le salon « Parislife Infos »
    if not ok and (code == 50007 or code == 40003) and infosOn() then
        local r, why = sendInThread(row, message)
        if r == 'wait' then return 'wait' end
        ok = r == true
        reason = ok and 'envoyé dans le salon tes-infos-et-cadeaux' or ((reason or 'MP impossible') .. ' · salon : ' .. tostring(why))
        if ok then trackResult(true) end -- un échec du salon ne met pas les MP en pause
    end
    countDay(ok)
    logAttempt(item, ok, reason)
    if ok then
        MySQL.insert('INSERT INTO `prlf_dm_log` (`identifier`, `kind`, `sent_at`) VALUES (?, ?, ?)', { item.identifier, item.kind, os.time() })
    end
    if onSent then onSent(ok, ok and lastSent or nil) end -- même en échec : évite de réessayer en boucle (MP fermés, hors du Discord)
    return ok and 'sent' or 'failed'
end

-- ParislifeRP : supprime les messages en attente devenus trop vieux (config/retour.lua > Limits.ExpireHours)
local function maxAge(kind)
    local E = L.ExpireHours or {}
    local h = E[kind]
    if h == nil then h = E.default or 48 end
    return (tonumber(h) or 0) * 3600
end
local lastPurge = 0
local function purgeExpired()
    if os.time() - lastPurge < 60 then return end
    lastPurge = os.time()
    local now, removed = os.time(), 0
    for i = #queue, 1, -1 do
        local it = queue[i]
        local age = maxAge(it.kind)
        if age > 0 and it.queuedAt and now - it.queuedAt > age then
            table.remove(queue, i)
            queued[it.identifier .. ':' .. it.kind] = nil
            removed = removed + 1
        end
    end
    if removed > 0 then
        print(('[PRLF_Core:retour] %d message(s) trop ancien(s) retiré(s) de la file'):format(removed))
        TriggerEvent('prlf_staffdash:changed', 'dm')
    end
end

CreateThread(function()
    while true do
        purgeExpired()
        local item = queue[1]
        -- places réservées aux messages urgents jusqu'à ReserveUntil
        local cap = L.MaxPerDay or 300
        if item and (item.prio or 40) < (L.UrgentMin or 70) and hourNow() < (L.ReserveUntil or 21.5) then
            cap = cap - (L.Reserve or 0)
        end
        if not item or os.time() < blockedUntil or sentToday() >= cap
            or (item.scheduled and not inHours()) or GetConvar('prlf_discord_bot_token', '') == '' then
            Wait(30000)
        else
            local ok, res = pcall(trySend, item)
            if not ok then print('[PRLF_Core:retour] erreur : ' .. tostring(res)); res = 'failed' end
            if res ~= 'wait' then
                table.remove(queue, 1)
                queued[item.identifier .. ':' .. item.kind] = nil
            end
            Wait(res == 'skip' and 200 or (res == 'absent' and 1500) or math.max(2, L.DelaySeconds or 6) * 1000)
        end
    end
end)

-- ====== Récompenses en attente (versées à la connexion) ======
local function payPending(src, identifier)
    local row = getRow(identifier)
    if not row or (row.pending_money or 0) <= 0 then return end
    MySQL.update('UPDATE `prlf_player_activity` SET `pending_money` = 0, `pending_reason` = NULL WHERE `identifier` = ?', { identifier })
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    x.addAccountMoney(Config.Anniversary.Account or 'bank', row.pending_money)
    PRLF_Core.NotifyPlayer(src, ('%s : ~g~%s~s~ versés sur ton compte.'):format(row.pending_reason or 'Cadeau', money(row.pending_money)), 'Cadeau', 10000)
end

-- =====================================================================
--  1. Bienvenue (après la 1re connexion)
-- =====================================================================
function welcomeMessage(row)
    return msg(T.Welcome, { name = row.name ~= '' and row.name or 'toi' })
end

local function queueWelcome(identifier)
    enqueue(identifier, 'welcome', function(row)
        if row.welcome_sent == 1 then return nil end
        return welcomeMessage(row), function()
            MySQL.update('UPDATE `prlf_player_activity` SET `welcome_sent` = 1 WHERE `identifier` = ?', { row.identifier })
        end
    end, false) -- envoyé tout de suite, même hors horaires (le joueur vient de jouer)
end

-- =====================================================================
--  6. Bonus de retour (à la connexion)
-- =====================================================================
local function bonusFor(days)
    local best
    for _, t in ipairs(Config.Bonus.Tiers or {}) do
        if days >= t.days and (not best or t.days > best.days) then best = t end
    end
    return best
end

-- ParislifeRP : 1re session des nouveaux joueurs (src -> { identifier, start })
local firstSessions = {}

AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    src = tonumber(src)
    xPlayer = xPlayer or ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local identifier, now = xPlayer.identifier, os.time()
    local name, discordId = GetPlayerName(src) or '', discordIdOf(src)

    local row = getRow(identifier)
    if not row then
        MySQL.insert.await('INSERT INTO `prlf_player_activity` (`identifier`, `name`, `discord_id`, `first_seen`, `last_seen`) VALUES (?, ?, ?, ?, ?)',
            { identifier, name, discordId, now, now })
        if Config.Welcome.Enabled then
            SetTimeout((Config.Welcome.DelayMinutes or 15) * 60000, function() queueWelcome(identifier) end)
        end
        -- ParislifeRP : on mesure la durée de sa 1re session (TAZE > Analyse)
        firstSessions[src] = { identifier = identifier, start = now }
        -- ParislifeRP : annonce du cadeau du lendemain pendant la 1re session
        local N = Config.NewPlayer or {}
        if N.Enabled and N.NextDayGift and (N.ReturnBonus or 0) > 0 and T.InGameNextDayPromo then
            for _, m in ipairs(N.AnnounceMinutes or { 10, 40 }) do
                SetTimeout(m * 60000, function()
                    local x = ESX.GetPlayerFromId(src)
                    if not x or x.identifier ~= identifier then return end
                    PRLF_Core.NotifyPlayer(src, fill(T.InGameNextDayPromo, { money = money(N.ReturnBonus) }), 'Cadeau de bienvenue', 15000)
                end)
            end
        end
        return
    end

    local days = row.last_seen > 0 and math.floor((now - row.last_seen) / DAY) or 0
    MySQL.update('UPDATE `prlf_player_activity` SET `name` = ?, `discord_id` = COALESCE(?, `discord_id`), `last_seen` = ? WHERE `identifier` = ?',
        { name, discordId, now, identifier })

    SetTimeout(8000, function() payPending(src, identifier) end)

    -- ParislifeRP : il était absent du Discord ? on revérifie à sa connexion (1 seule requête)
    if (row.not_in_guild or 0) > 0 then
        local did = discordId or row.discord_id
        local guild = tostring(Config.GuildId or '')
        if did and guild:match('^%d+$') then
            CreateThread(function()
                local gs = awaitDiscord('GET', ('/guilds/%s/members/%s'):format(guild, did))
                if gs == 200 then markGuild(identifier, false) end
            end)
        end
    end

    -- cadeau de bienvenue : nouveau joueur qui revient après un message « on t'attend »
    local N = Config.NewPlayer or {}
    if N.Enabled and (N.ReturnBonus or 0) > 0 and row.newbie_bonus == 0 then
        local got = tonumber(MySQL.scalar.await("SELECT COUNT(*) FROM `prlf_dm_log` WHERE `identifier` = ? AND `kind` = 'newbie' AND `sent_at` > ?",
            { identifier, row.last_seen })) or 0
        -- ParislifeRP : récompense du lendemain : revient un autre jour que sa 1re connexion, dans les NewForDays jours
        local nextDay = N.NextDayGift and row.first_seen > 0 and now - row.first_seen <= (N.NewForDays or 7) * DAY
            and os.date('%Y-%m-%d', row.first_seen) ~= os.date('%Y-%m-%d', now)
        if got > 0 or nextDay then
            MySQL.update('UPDATE `prlf_player_activity` SET `newbie_bonus` = 1 WHERE `identifier` = ?', { identifier })
            SetTimeout(10000, function()
                local x = ESX.GetPlayerFromId(src)
                if not x or x.identifier ~= identifier then return end
                x.addAccountMoney(N.Account or 'bank', N.ReturnBonus)
                PRLF_Core.NotifyPlayer(src, fill(T.InGameNewPlayerReturn, { money = money(N.ReturnBonus) }), 'Bienvenue', 12000)
            end)
            return -- pas de bonus de retour classique en plus
        end
    end

    local B = Config.Bonus
    if not B.Enabled or days < 1 then return end
    local tier = bonusFor(days)
    if not tier then return end
    if (row.play_min or 0) < (B.MinPlaytimeHours or 0) * 60 then return end
    if row.last_bonus > 0 and now - row.last_bonus < (B.CooldownDays or 30) * DAY then return end

    MySQL.update('UPDATE `prlf_player_activity` SET `last_bonus` = ? WHERE `identifier` = ?', { now, identifier })
    SetTimeout(10000, function()
        local x = ESX.GetPlayerFromId(src)
        if not x or x.identifier ~= identifier then return end
        x.addAccountMoney(B.Account or 'bank', tier.money)
        PRLF_Core.NotifyPlayer(src, fill(T.InGameReturn, { days = days, money = money(tier.money) }), 'Bon retour', 12000)
    end)
end)

-- ParislifeRP : 1re session des nouveaux joueurs (src -> { identifier, start })
local function saveFirstSession(src)
    local fs = firstSessions[src]
    if not fs then return end
    local minutes = math.floor((os.time() - fs.start) / 60)
    MySQL.update('UPDATE `prlf_player_activity` SET `first_session_min` = ? WHERE `identifier` = ?', { minutes, fs.identifier })
end

-- =====================================================================
--  Activité (temps de jeu) + 2. paliers de temps de jeu
-- =====================================================================
local function checkMilestone(x)
    local M = Config.Milestones
    if not M.Enabled then return end
    local row = getRow(x.identifier)
    if not row then return end
    local hoursPlayed = (row.play_min or 0) / 60
    local reached
    for _, st in ipairs(M.Steps or {}) do
        if hoursPlayed >= st.hours and st.hours > (row.milestone_hours or 0) then reached = st end
    end
    if not reached then return end
    MySQL.update('UPDATE `prlf_player_activity` SET `milestone_hours` = ? WHERE `identifier` = ?', { reached.hours, x.identifier })
    if (reached.money or 0) > 0 then x.addAccountMoney(M.Account or 'bank', reached.money) end
    PRLF_Core.NotifyPlayer(x.source, fill(T.InGameMilestone, { hours = reached.hours, money = money(reached.money) }), 'Palier atteint', 12000)
    enqueue(x.identifier, 'milestone', function(r)
        return msg(T.Milestone, { name = r.name, hours = reached.hours, money = money(reached.money) })
    end)
end

CreateThread(function()
    local step = math.max(1, Config.HeartbeatMinutes or 5)
    while true do
        Wait(step * 60000)
        local now = os.time()
        PRLF_Core.EachXPlayer(function(x)
            MySQL.insert.await([[INSERT INTO `prlf_player_activity` (`identifier`, `name`, `first_seen`, `last_seen`, `play_min`) VALUES (?, ?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE `last_seen` = VALUES(`last_seen`), `play_min` = `play_min` + VALUES(`play_min`)]],
                { x.identifier, GetPlayerName(x.source) or '', now, now, step })
            checkMilestone(x)
        end)
        for src in pairs(firstSessions) do saveFirstSession(src) end -- au cas où le serveur s'arrête
    end
end)

AddEventHandler('esx:playerDropped', function(src)
    if firstSessions[src] then saveFirstSession(src); firstSessions[src] = nil end
    local x = ESX.GetPlayerFromId(src)
    if x then MySQL.update('UPDATE `prlf_player_activity` SET `last_seen` = ? WHERE `identifier` = ?', { os.time(), x.identifier }) end
end)

-- =====================================================================
--  Messages programmés (vérifiés toutes les heures)
-- =====================================================================
local function dateTs(str)
    local y, mo, d = tostring(str or ''):match('^(%d+)%-(%d+)%-(%d+)')
    return y and os.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = 12 }) or 0
end

local function newsSince(ts)
    local A, items = Config.Absence, {}
    if A.PatchNotesChannel and A.PatchNotesChannel ~= '' then
        local status, msgs = awaitDiscord('GET', ('/channels/%s/messages?limit=20'):format(A.PatchNotesChannel))
        if status == 200 and type(msgs) == 'table' then
            for _, m in ipairs(msgs) do
                local t = dateTs(m.timestamp)
                if t >= ts and m.content and m.content ~= '' then
                    local first = (m.content:match('([^\n]+)') or m.content)
                        :gsub('<a?:[%w_]+:%d+>', ''):gsub('<@&?%d+>', ''):gsub('[#*_~`>%[%]]', '')
                        :gsub('^%s+', ''):gsub('[%s:]+$', '') -- sans le « : » final
                    if first ~= '' then
                        -- lien cliquable vers le patch-note sur Discord
                        local link = ('https://discord.com/channels/%s/%s/%s'):format(Config.GuildId or '', A.PatchNotesChannel, m.id)
                        items[#items + 1] = ('[**%s** : %s](%s)'):format(os.date('%d/%m', t), first:sub(1, 100), link)
                    end
                end
                if #items >= 6 then break end
            end
        end
    end
    if #items == 0 then
        for _, n in ipairs(A.News or {}) do
            local t = dateTs(n.date)
            if t >= ts then items[#items + 1] = ('**%s** : %s'):format(os.date('%d/%m', t), n.text) end
        end
    end
    return items
end

local function online(identifier) return PRLF_Core.IsOnline(identifier) end -- optimisation : cache léger

-- 1 bis. Nouveaux joueurs qui ne reviennent pas
function newbieMessage(r, step)
    local N = Config.NewPlayer or {}
    local vars = { name = r.name ~= '' and r.name or 'toi', money = money(N.ReturnBonus or 0) }
    local fields = {}
    if (N.ReturnBonus or 0) > 0 then fields[#fields + 1] = { name = fill(T.NewPlayerGiftTitle, vars), value = fill(T.NewPlayerGift, vars) } end
    if T.Help and T.Help ~= '' then fields[#fields + 1] = { name = fill(T.HelpTitle, vars), value = fill(T.Help, vars) } end
    return msg(step == 1 and T.NewPlayer1 or T.NewPlayer2, vars, fields)
end

local function scheduleNewPlayers(now)
    local N = Config.NewPlayer or {}
    if not N.Enabled then return end
    local steps = N.AfterDays or { 1, 7 }
    local minDays = math.min(table.unpack(steps))
    for _, row in ipairs(MySQL.query.await([[SELECT * FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `first_seen` > 0 AND `last_seen` > 0
          AND `last_seen` - `first_seen` <= ? AND `last_seen` <= ? AND `last_seen` >= ?]],
        { (N.NewForDays or 7) * DAY, now - minDays * DAY, now - (steps[#steps] + 7) * DAY }) or {}) do
        if not online(row.identifier) then
            local already = tonumber(MySQL.scalar.await("SELECT COUNT(*) FROM `prlf_dm_log` WHERE `identifier` = ? AND `kind` = 'newbie' AND `sent_at` > ?",
                { row.identifier, row.last_seen })) or 0
            local due = steps[already + 1]
            local days = (now - row.last_seen) / DAY
            if due and days >= due then
                local step = already + 1
                enqueue(row.identifier, 'newbie', function(r) return newbieMessage(r, step) end)
            end
        end
    end
end

-- message « Tu nous manques » (utilisé par l'envoi et par la commande de test)
function absenceMessage(r)
    local d = math.floor((os.time() - r.last_seen) / DAY)
    local vars = { name = r.name ~= '' and r.name or 'toi', days = d }
    local fields = {}
    local news = newsSince(r.last_seen)
    if #news > 0 then fields[#fields + 1] = { name = fill(T.NewsTitle, vars), value = table.concat(news, '\n'):sub(1, 1000) } end
    local tier = Config.Bonus.Enabled and bonusFor(d + 1)
    if tier and (r.play_min or 0) >= (Config.Bonus.MinPlaytimeHours or 0) * 60 then
        vars.money = money(tier.money)
        fields[#fields + 1] = { name = fill(T.AbsenceGiftTitle, vars), value = fill(T.AbsenceGift, vars) }
    end
    return msg(T.Absence, vars, fields)
end

-- 6. Tu nous manques
local function scheduleAbsence(now)
    local A = Config.Absence
    if not A.Enabled then return end
    local steps = A.AfterDays or { 7 }
    local minDays = math.min(table.unpack(steps))
    for _, row in ipairs(MySQL.query.await([[SELECT `identifier`, `first_seen`, `last_seen`, `last_dm`, `dm_count` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` > 0 AND `last_seen` <= ? AND `last_seen` >= ?]],
        { now - minDays * DAY, now - (A.MaxAbsenceDays or 120) * DAY }) or {}) do
        local days = math.floor((now - row.last_seen) / DAY)
        local already = row.last_dm > row.last_seen and row.dm_count or 0
        local due = steps[already + 1]
        -- nouveau joueur : ses messages dédiés (1 j, 7 j) remplacent le 1er « Tu nous manques »
        local newbieSkip = (Config.NewPlayer or {}).Enabled and isNewPlayer(row) and already == 0
        if due and days >= due and not online(row.identifier) and not newbieSkip then
            enqueue(row.identifier, 'absence', function(r)
                return absenceMessage(r), function()
                    MySQL.update('UPDATE `prlf_player_activity` SET `last_dm` = ?, `dm_count` = ? WHERE `identifier` = ?',
                        { os.time(), already + 1, r.identifier })
                end
            end)
        end
    end
end

-- 9. Nouvelle mise à jour : annoncée aux absents dès qu'un patch-note est posté
local function cleanFirstLine(content)
    return ((content or ''):match('([^\n]+)') or '')
        :gsub('<a?:[%w_]+:%d+>', ''):gsub('<@&?%d+>', ''):gsub('[#*_~`>%[%]]', '')
        :gsub('^%s+', ''):gsub('[%s:]+$', '')
end

function updateMessage(r, title, link)
    local d = math.floor((os.time() - (r.last_seen or os.time())) / DAY)
    local vars = { name = r.name ~= '' and r.name or 'toi', update = title, link = link }
    local fields = {}
    if link and link ~= '' then fields[#fields + 1] = { name = fill(T.UpdateLinkTitle, vars), value = fill(T.UpdateLink, vars) } end
    local tier = Config.Bonus.Enabled and bonusFor(d + 1)
    if tier and (r.play_min or 0) >= (Config.Bonus.MinPlaytimeHours or 0) * 60 then
        vars.money = money(tier.money)
        fields[#fields + 1] = { name = fill(T.AbsenceGiftTitle, vars), value = fill(T.AbsenceGift, vars) }
    end
    return msg(T.Update, vars, fields)
end

local function scheduleUpdate(now)
    local U, A = Config.Update or {}, Config.Absence or {}
    if not U.Enabled or not A.PatchNotesChannel or A.PatchNotesChannel == '' then return end
    local status, msgs = awaitDiscord('GET', ('/channels/%s/messages?limit=1'):format(A.PatchNotesChannel))
    local m = status == 200 and type(msgs) == 'table' and msgs[1] or nil
    if not m or not m.id then return end

    local last = GetResourceKvpString('retour:update_last')
    if not last or last == '' then
        -- premier démarrage : le dernier patch-note déjà posté n'est pas annoncé
        SetResourceKvp('retour:update_last', m.id)
        return
    end
    if m.id == last then return end
    -- vu pour la 1re fois : annoncé à la vérification suivante (le temps de corriger le message)
    if GetResourceKvpString('retour:update_pending') ~= m.id then
        SetResourceKvp('retour:update_pending', m.id)
        return
    end
    SetResourceKvp('retour:update_last', m.id)
    if dateTs(m.timestamp) < now - 3 * DAY then return end -- trop ancien (patch-note supprimé puis ancien remonté)

    local title = cleanFirstLine(m.content)
    if title == '' then title = 'Nouveautés' end
    title = title:sub(1, 120)
    local link = ('https://discord.com/channels/%s/%s/%s'):format(Config.GuildId or '', A.PatchNotesChannel, m.id)

    local n = 0
    for _, row in ipairs(MySQL.query.await(([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` > 0 AND `last_seen` <= ? AND `last_seen` >= ?
        ORDER BY `last_seen` DESC LIMIT %d]]):format(math.floor(U.MaxRecipients or 250)),
        { now - (U.MinAbsentDays or 3) * DAY, now - (U.MaxAbsentDays or 120) * DAY }) or {}) do
        if not online(row.identifier) then
            if enqueue(row.identifier, 'update', function(r) return updateMessage(r, title, link) end) then n = n + 1 end
        end
    end
    print(('[PRLF_Core:retour] nouvelle mise à jour « %s » : %d absent(s) prévenu(s)'):format(title, n))
end

-- 3. Anniversaire sur le serveur
local function scheduleAnniversary(now)
    local An = Config.Anniversary
    if not An.Enabled then return end
    for _, row in ipairs(MySQL.query.await([[SELECT `identifier`, `first_seen`, `anniv_years` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `first_seen` > 0 AND `first_seen` <= ?]], { now - 365 * DAY }) or {}) do
        local years = math.floor((now - row.first_seen) / (365 * DAY))
        if years > (row.anniv_years or 0) then
            MySQL.update.await([[UPDATE `prlf_player_activity` SET `anniv_years` = ?, `pending_money` = `pending_money` + ?,
                `pending_reason` = ? WHERE `identifier` = ?]], { years, An.Money or 0, ('Cadeau pour tes %d an(s) à %s'):format(years, Config.ServerName), row.identifier })
            local x = PRLF_Core.IsOnline(row.identifier) and ESX.GetPlayerFromIdentifier(row.identifier)
            if x then payPending(x.source, row.identifier) end
            enqueue(row.identifier, 'anniversary', function(r)
                return msg(T.Anniversary, { name = r.name, years = years, money = money(An.Money or 0) })
            end)
        end
    end
end

-- 4. Ton entreprise a besoin de toi : joueur d'un métier absent depuis X jours
-- ParislifeRP : webhook Discord d'un métier (config/server/job_discord.lua) ou d'une orga illégale
-- renvoie l'entrée { webhook, ping } et le type : 'job' ou 'org'
local function discordHookFor(name)
    local I = ConfigIllegalDiscord
    if I and I.Enabled ~= false and I.Orgs and I.Orgs[name] and (I.Orgs[name].webhook or '') ~= '' then return I.Orgs[name], 'org' end
    local J2 = ConfigJobDiscord
    if J2 and J2.Enabled ~= false and J2.Jobs and J2.Jobs[name] and (J2.Jobs[name].webhook or '') ~= '' then return J2.Jobs[name], 'job' end
    return nil
end

-- copie d'un rappel « membre absent » dans le Discord du métier / de l'organisation, avec la mention du joueur
local idlePosted = {}
local function idleDiscordCopy(name, discordId, embedMsg)
    local o, kind = discordHookFor(name)
    if not o or not discordId then return end
    local max = kind == 'job' and ((ConfigJobDiscord or {}).MaxIdlePerDay or 5) or ((Config.OrgIdle or {}).DiscordMaxPerDay or 5)
    local k = name .. ':' .. os.date('%Y-%m-%d')
    if (idlePosted[k] or 0) >= max then return end
    idlePosted[k] = (idlePosted[k] or 0) + 1
    local e = type(embedMsg) == 'table' and (embedMsg.embeds and embedMsg.embeds[1] or embedMsg) or {}
    local body = {
        username = 'Parislife RP',
        content = ('<@%s>'):format(discordId),
        allowed_mentions = { users = { tostring(discordId) } },
        embeds = { { title = e.title, description = e.description, color = e.color or 10038562,
            footer = { text = 'Parislife RP' }, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') } },
    }
    PerformHttpRequest(o.webhook .. '?wait=true', function(status, resp)
        if status ~= 200 and status ~= 204 then
            print(('[PRLF_Core:retour] rappel Discord %s : refusé (statut %s) %s'):format(name, tostring(status), tostring(resp or ''):sub(1, 200)))
        end
    end, 'POST', json.encode(body), { ['Content-Type'] = 'application/json' })
end

local function scheduleCompanyIdle(now)
    local C = Config.CompanyIdle
    if not C.Enabled then return end
    local excluded = {}
    for _, j in ipairs(C.ExcludeJobs or {}) do excluded[j] = true end

    local rows = MySQL.query.await([[
        SELECT u.`identifier`, u.`job`, u.`job_grade`, a.`first_seen`, a.`last_seen`, j.`label` AS `job_label`, g.`label` AS `grade_label`
        FROM `users` u
        JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier`
        LEFT JOIN `jobs` j ON j.`name` = u.`job`
        LEFT JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade`
        WHERE a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0
          AND a.`last_seen` > 0 AND a.`last_seen` <= ? AND a.`last_seen` >= ?
    ]], { now - (C.Days or 2) * DAY, now - (C.MaxAbsenceDays or 60) * DAY }) or {}

    for _, r in ipairs(rows) do
        if r.job and not excluded[r.job] and not online(r.identifier)
            and not ((Config.NewPlayer or {}).Enabled and isNewPlayer(r)) -- nouveau joueur : messages dédiés
            and now - lastOfKind(r.identifier, 'company') >= (C.RepeatDays or 7) * DAY then
            local label, grade, job = r.job_label or r.job, r.grade_label, r.job
            enqueue(r.identifier, 'company', function(row)
                local C2 = T.Company or {}
                local colleagues = 0
                for _ in pairs(ESX.GetExtendedPlayers('job', job) or {}) do colleagues = colleagues + 1 end
                local vars = { name = row.name ~= '' and row.name or 'toi', job = label,
                    days = math.floor((os.time() - row.last_seen) / DAY) }
                vars.grade = grade and fill(C2.Grade or ' ({grade})', { grade = grade }) or ''
                vars.colleagues = colleagues > 0 and fill(C2.Colleagues or '', { colleagues = colleagues }) or ''
                local m = msg(C2, vars)
                local did = row.discord_id
                return m, function(ok)
                    if ok then pcall(idleDiscordCopy, job, did, m) end   -- ParislifeRP : copie sur le Discord du métier
                end
            end)
        end
    end
end

-- 5. Factures impayées
-- « Ton organisation a besoin de toi » : membres d'une cité / d'un groupe (job 2) absents depuis X jours
-- copie du rappel dans le Discord de l'organisation (config/server/illegal_discord.lua)
local function orgIdleDiscord(org, discordId, embedMsg)
    return idleDiscordCopy(org, discordId, embedMsg)
end

local function scheduleOrgIdle(now)
    local O = Config.OrgIdle or {}
    if not O.Enabled or not T.OrgIdle then return end
    local okCol = MySQL.scalar.await([[SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME = 'users' AND COLUMN_NAME = 'job2']])
    if not okCol then return end
    local excluded = {}
    for _, j in ipairs(O.ExcludeJobs2 or {}) do excluded[j] = true end
    local rows = MySQL.query.await([[
        SELECT u.`identifier`, u.`job2`, a.`first_seen`, a.`last_seen`
        FROM `users` u
        JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier`
        WHERE a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0 AND u.`job2` IS NOT NULL AND u.`job2` <> ''
          AND a.`last_seen` > 0 AND a.`last_seen` <= ? AND a.`last_seen` >= ?
    ]], { now - (O.Days or 2) * DAY, now - (O.MaxAbsenceDays or 60) * DAY }) or {}
    for _, r in ipairs(rows) do
        if not excluded[r.job2] and not online(r.identifier)
            and now - lastOfKind(r.identifier, 'orgidle') >= (O.RepeatDays or 7) * DAY then
            local org = r.job2
            enqueue(r.identifier, 'orgidle', function(row)
                local P = T.OrgIdle
                local okL, label = pcall(MySQL.scalar.await, 'SELECT `label` FROM `jobs2` WHERE `name` = ?', { org })
                label = (okL and label) or org
                local count = 0
                for _, x in ipairs(PRLF_Core.Online()) do
                    if x.job2 and x.job2.name == org then count = count + 1 end
                end
                local m = msg(P, { name = row.name ~= '' and row.name or 'toi', org = label,
                    days = math.floor((os.time() - row.last_seen) / DAY),
                    members = count > 0 and fill(P.Members or '', { count = count, org = label }) or '' })
                local did = row.discord_id
                return m, function(ok)
                    if ok and (Config.OrgIdle or {}).AlsoOrgDiscord ~= false then pcall(orgIdleDiscord, org, did, m) end
                end
            end)
        end
    end
end

local function scheduleBills(now)
    local Bi = Config.Bills
    if not Bi.Enabled then return end
    local okB, rows = pcall(MySQL.query.await, [[SELECT b.`identifier`, COUNT(*) AS `n`, SUM(b.`amount`) AS `total`
        FROM `billing` b JOIN `prlf_player_activity` a ON a.`identifier` = b.`identifier`
        WHERE a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0 AND a.`last_seen` <= ?
        GROUP BY b.`identifier`]], { now - (Bi.MinOfflineDays or 2) * DAY })
    for _, r in ipairs(okB and rows or {}) do
        if not online(r.identifier) and now - lastOfKind(r.identifier, 'bills') >= (Bi.RepeatDays or 7) * DAY then
            local n, total = tonumber(r.n) or 0, tonumber(r.total) or 0
            enqueue(r.identifier, 'bills', function(row)
                return embed('🧾 Des factures t\'attendent', {
                    ('Salut **%s**, tu as **%d facture%s impayée%s** pour un total de **%s**.'):format(row.name, n, n > 1 and 's' or '', n > 1 and 's' or '', money(total)),
                    'Pense à les régler à ta prochaine connexion (téléphone ou banque).',
                })
            end)
        end
    end
end

-- 7. « Tu as laissé filer… » : joueurs actifs cette semaine qui ne sont jamais passés en zone AFK
local function tableExists(name)
    return (tonumber(MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?]], { name })) or 0) == 1
end

-- =====================================================================
--  12. « Ce soir, ton métier t'attend »
-- =====================================================================
local function scheduleJobMotivation(now)
    local M = Config.JobMotivation or {}
    if not M.Enabled or not T.JobMotivation then return end
    local h, hours = tonumber(os.date('%H')), M.SendHours or { 17, 20 }
    if h < hours[1] or h >= hours[2] then return end
    local unemployed, excluded = {}, {}
    for _, j in ipairs(M.UnemployedJobs or {}) do unemployed[j] = true end
    for _, j in ipairs(M.ExcludeJobs or {}) do excluded[j] = true end

    local rows = MySQL.query.await([[
        SELECT u.`identifier`, u.`job`, u.`job_grade`, a.`first_seen`, a.`last_seen`, j.`label` AS `job_label`,
               g.`label` AS `grade_label`, g.`salary`
        FROM `users` u
        JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier`
        LEFT JOIN `jobs` j ON j.`name` = u.`job`
        LEFT JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade`
        WHERE a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0
          AND a.`last_seen` <= ? AND a.`last_seen` >= ?
    ]], { now - (M.MinAbsentHours or 18) * 3600, now - (M.MaxAbsentDays or 2) * DAY }) or {}

    for _, r in ipairs(rows) do
        if r.job and not excluded[r.job] and not online(r.identifier)
            and now - lastOfKind(r.identifier, 'jobmotiv') >= (M.RepeatDays or 7) * DAY then
            local job, label, grade, salary = r.job, r.job_label or r.job, r.grade_label, tonumber(r.salary) or 0
            local jobless = unemployed[job]
            enqueue(r.identifier, 'jobmotiv', function(row)
                local name = row.name ~= '' and row.name or 'toi'
                if jobless then return msg(T.JobMotivationUnemployed, { name = name }) end
                local P = T.JobMotivation
                local colleagues = 0
                for _ in pairs(ESX.GetExtendedPlayers('job', job) or {}) do colleagues = colleagues + 1 end
                local vars = { name = name, job = label }
                vars.colleagues = colleagues > 0 and fill(P.Colleagues or '', { colleagues = colleagues, job = label })
                    or fill(P.NoColleagues or '', { job = label })
                vars.salary = salary > 0 and fill(P.Salary or '', { salary = money(salary),
                    grade = grade and fill(P.Grade or '', { grade = grade }) or '' }) or ''
                return msg(P, vars)
            end)
        end
    end
end

-- jour d'envoi : fixe (1 = dimanche … 7 = samedi) ou, si 0, tiré au hasard une fois par semaine
-- (le même jour pour toute la semaine, même après un redémarrage ; différent selon le message)
function weekDay(day, salt)
    if day and day > 0 then return day end
    local key = os.date('%Y-%W') .. ':' .. tostring(salt)
    local h = 0
    for i = 1, #key do h = (h * 31 + key:byte(i)) % 1000003 end
    return (h % 7) + 1
end

-- =====================================================================
--  11. Concours de fin de semaine (VIP / RSA Diamond)
-- =====================================================================
function giveawayMessage(r)
    local GW = Config.Giveaway or {}
    return msg(T.Giveaway, {
        name = r.name ~= '' and r.name or 'toi',
        prize = GW.Prize or 'VIP', value = GW.Value or '', winners = GW.Winners or 2, hour = GW.FromHour or 21,
    })
end

local function scheduleGiveaway(now)
    local GW = Config.Giveaway or {}
    if not GW.Enabled or not T.Giveaway then return end
    if tonumber(os.date('%w')) + 1 ~= weekDay(GW.Day, 'giveaway') then return end
    local h, hours = tonumber(os.date('%H')), GW.SendHours or { 12, 20 }
    if h < hours[1] or h >= hours[2] then return end
    for _, row in ipairs(MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` >= ?]], { now - (GW.ActiveDays or 14) * DAY }) or {}) do
        if not online(row.identifier) and now - lastOfKind(row.identifier, 'giveaway') >= 6 * DAY then
            enqueue(row.identifier, 'giveaway', function(r) return giveawayMessage(r) end, true,
                { ignoreWeekly = GW.IgnoreWeeklyLimit ~= false })
        end
    end
end

local function scheduleAfkPromo(now)
    local A = Config.AfkPromo or {}
    -- la zone AFK (addon de PRLF_discordRPC) crée la table prlf_afk_daily
    if not A.Enabled or not tableExists('prlf_afk_daily') then return end
    if (A.Day or 0) > 0 and tonumber(os.date('%w')) + 1 ~= A.Day then return end

    -- joueurs passés en zone AFK ces 7 derniers jours (requête séparée : encodages de tables différents)
    local afk = {}
    for _, r in ipairs(MySQL.query.await('SELECT DISTINCT `identifier` FROM `prlf_afk_daily` WHERE `day` >= CURDATE() - INTERVAL 7 DAY AND `minutes` > 0') or {}) do
        afk[r.identifier] = true
    end
    -- le meilleur de la semaine (pour donner envie)
    local best = MySQL.single.await([[SELECT `identifier`, SUM(`earned`) AS `e` FROM `prlf_afk_daily`
        WHERE `day` >= CURDATE() - INTERVAL 7 DAY GROUP BY `identifier` ORDER BY `e` DESC LIMIT 1]])
    local leader
    if best and (tonumber(best.e) or 0) > 0 then
        local u = MySQL.single.await('SELECT `firstname`, `lastname` FROM `users` WHERE `identifier` = ?', { best.identifier })
        leader = { name = u and ((u.firstname or '') .. ' ' .. (u.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '') or 'un joueur', earned = tonumber(best.e) or 0 }
    end

    for _, row in ipairs(MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` >= ?]], { now - (A.ActiveDays or 7) * DAY }) or {}) do
        if not afk[row.identifier] and not online(row.identifier)
            and now - lastOfKind(row.identifier, 'afkpromo') >= (A.RepeatDays or 7) * DAY then
            enqueue(row.identifier, 'afkpromo', function(r)
                return afkPromoMessage(r, leader)
            end)
        end
    end
end

function afkPromoMessage(r, leader)
    local A, P = Config.AfkPromo or {}, T.AfkPromo or {}
    local night = A.NightEarnings or 30000
    local vars = {
        name = r.name ~= '' and r.name or 'toi',
        missed = money(night * (A.Nights or 7)),
        night = money(night),
        base = money(1000), maxHourly = money(3000),
        topReward = A.TopReward or 500, payHour = A.PayHour or 20,
    }
    vars.leader = leader and fill(P.Leader or '', { topName = leader.name, topEarned = money(leader.earned) }) or ''
    local fields = {}
    if P.How then fields[#fields + 1] = { name = fill(P.HowTitle, vars), value = fill(P.How, vars) } end
    if P.Top then fields[#fields + 1] = { name = fill(P.TopTitle, vars), value = fill(P.Top, vars) } end
    if P.Where then fields[#fields + 1] = { name = fill(P.WhereTitle, vars), value = fill(P.Where, vars) } end
    return msg(P, vars, fields)
end

-- =====================================================================
--  8. Appel aux membres d'un métier qui ne sont pas en ville (manuel TAZE + automatique)
-- =====================================================================
local J = Config.JobCall or {}

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_jobcall_log` (
            `id`      INT          NOT NULL AUTO_INCREMENT,
            `job`     VARCHAR(60)  NOT NULL,
            `job2`    TINYINT      NOT NULL DEFAULT 0,
            `manual`  TINYINT      NOT NULL DEFAULT 0,
            `by_name` VARCHAR(100) NULL,
            `targets` INT          NOT NULL DEFAULT 0,
            `at`      INT          NOT NULL,
            PRIMARY KEY (`id`),
            KEY `job_at` (`job`, `at`)
        )
    ]])
end)

local function jobLabel(job, second)
    local tbl = second and 'jobs2' or 'jobs'
    local ok, v = pcall(MySQL.scalar.await, ('SELECT `label` FROM `%s` WHERE `name` = ?'):format(tbl), { job })
    return ok and v or job
end

-- membres du métier : absents de la ville, actifs ces X jours, joignables sur Discord
local function jobTargets(job, second, activeDays)
    local col = second and 'job2' or 'job'
    local ok, members = pcall(MySQL.query.await, ('SELECT `identifier` FROM `users` WHERE `%s` = ?'):format(col), { job })
    if not ok then return {} end
    local out, since = {}, os.time() - (activeDays or J.ActiveDays or 30) * DAY
    for _, m in ipairs(members or {}) do
        if not online(m.identifier) then
            local r = MySQL.single.await('SELECT `discord_id`, `dm_optout`, `last_seen` FROM `prlf_player_activity` WHERE `identifier` = ?', { m.identifier })
            if r and r.discord_id and tonumber(r.dm_optout) ~= 1 and (tonumber(r.last_seen) or 0) >= since then
                out[#out + 1] = m.identifier
            end
        end
    end
    return out
end

function jobCallMessage(r, job, text)
    local P = T.JobCall or {}
    local vars = { name = r.name ~= '' and r.name or 'toi', job = job }
    vars.text = fill(text, vars)
    return msg(P, vars)
end

local function lastCall(job, manual)
    return tonumber(MySQL.scalar.await('SELECT MAX(`at`) FROM `prlf_jobcall_log` WHERE `job` = ? AND `manual` = ?', { job, manual and 1 or 0 })) or 0
end

-- aperçu pour TAZE : nombre de destinataires, texte proposé, délai restant
PRLF_Core.JobCallPreview = function(job, second)
    local label = jobLabel(job, second)
    local left = math.max(0, (J.ManualCooldownMinutes or 30) * 60 - (os.time() - lastCall(job, true)))
    return { job = job, label = label, targets = #jobTargets(job, second),
        text = fill((T.JobCall or {}).ManualText or '', { job = label }), cooldown = left,
        enabled = J.Enabled ~= false and GetConvar('prlf_discord_bot_token', '') ~= '' }
end

-- envoi manuel depuis TAZE
-- Discord des organisations illégales (config/server/illegal_discord.lua)
local lastOrgCall = {}
local function illegalDiscordCall(name, label, text, auto)
    local org, hookKind = discordHookFor(name)   -- organisation illégale OU métier
    if not org then return end
    if os.time() - (lastOrgCall[name] or 0) < 15 * 60 then return end
    lastOrgCall[name] = os.time()
    local ping, allowed = nil, { parse = {} }
    if org.ping == 'everyone' or org.ping == 'here' then
        ping = '@' .. org.ping; allowed = { parse = { 'everyone' } }
    elseif org.ping and tostring(org.ping):match('^%d+$') then
        ping = ('<@&%s>'):format(org.ping); allowed = { roles = { tostring(org.ping) } }
    end
    -- texte : appel automatique, appel manuel sans texte (message par défaut) ou texte écrit dans TAZE
    local default = (T.JobCall or {}).ManualText or ''
    local desc
    if auto and hookKind == 'job' then
        desc = ("Personne de **%s** n'est en service en ce moment… Connectez-vous pour reprendre le service ! 💼"):format(label)
    elseif auto then
        desc = ("Personne de **%s** n'est en ville en ce moment… Connectez-vous pour tenir le terrain ! 💪"):format(label)
    elseif text == nil or text == '' or text == default then
        desc = ("**%s** a besoin de renfort ! Connectez-vous dès que possible. 💪"):format(label)
    else
        desc = tostring(text):gsub('{job}', label)
    end
    -- ParislifeRP : message propre au métier (config/server/job_discord.lua > Messages), choisi au hasard
    local title = ('🚨 %s a besoin de vous !'):format(label)
    local custom = hookKind == 'job' and (auto or text == nil or text == '' or text == default)
        and ((ConfigJobDiscord or {}).Messages or {})[name]
    if type(custom) == 'table' and #custom > 0 then
        local pick = custom[math.random(#custom)]
        title = (pick.title or title):gsub('{job}', label)
        desc = (pick.text or desc):gsub('{job}', label)
    end
    local body = {
        username = 'Parislife RP',
        content = ping,
        allowed_mentions = allowed,
        embeds = { {
            title = title,
            description = desc,
            color = 10038562,
            footer = { text = 'Parislife RP · ' .. label },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        } },
    }
    PerformHttpRequest(org.webhook .. '?wait=true', function(status, resp)
        if status ~= 200 and status ~= 204 then
            print(('[PRLF_Core:retour] Discord de %s : refusé (statut %s) %s'):format(name, tostring(status), tostring(resp or ''):sub(1, 200)))
        end
    end, 'POST', json.encode(body), { ['Content-Type'] = 'application/json' })
end

PRLF_Core.JobCallSend = function(job, second, text, byName)
    if J.Enabled == false then return { error = 'désactivé' } end
    if os.time() - lastCall(job, true) < (J.ManualCooldownMinutes or 30) * 60 then return { error = 'cooldown' } end
    local label = jobLabel(job, second)
    text = tostring(text or ''):sub(1, 900)
    if text:gsub('%s', '') == '' then text = (T.JobCall or {}).ManualText or '' end
    local targets = jobTargets(job, second)
    local n = 0
    for _, id in ipairs(targets) do
        if enqueue(id, 'jobcall', function(r) return jobCallMessage(r, label, text) end, false, { ignoreWeekly = true, front = true }) then n = n + 1 end
    end
    MySQL.insert('INSERT INTO `prlf_jobcall_log` (`job`, `job2`, `manual`, `by_name`, `targets`, `at`) VALUES (?, ?, 1, ?, ?, ?)',
        { job, second and 1 or 0, byName, n, os.time() })
    if PRLF_Core.JobDiscordCall then CreateThread(function() pcall(PRLF_Core.JobDiscordCall, job, label, text, false) end) end -- Discord du métier
    pcall(illegalDiscordCall, job, label, text, false) -- Discord de l'organisation illégale
    return { sent = n, label = label }
end

-- automatique : métier vide depuis X min, en soirée
local emptySince = {}
CreateThread(function()
    local A = J.Auto or {}
    if J.Enabled == false or not A.Enabled then return end
    Wait(180000)
    while true do
        local now = os.time()
        local h = tonumber(os.date('%H'))
        local hours = A.Hours or { 18, 23 }
        local excluded = {}
        for _, j in ipairs(A.ExcludeJobs or {}) do excluded[j] = true end
        local lists = { { tbl = 'jobs', second = false } }
        if A.IncludeJob2 then lists[2] = { tbl = 'jobs2', second = true } end
        -- connectés par métier
        local onlineBy = { [false] = {}, [true] = {} }
        for _, x in ipairs(PRLF_Core.Online()) do
            if x.job then onlineBy[false][x.job.name] = (onlineBy[false][x.job.name] or 0) + 1 end
            if x.job2 then onlineBy[true][x.job2.name] = (onlineBy[true][x.job2.name] or 0) + 1 end
        end
        for _, L2 in ipairs(lists) do
            local ok, jobs = pcall(MySQL.query.await, ('SELECT `name` FROM `%s`'):format(L2.tbl))
            for _, j in ipairs(ok and jobs or {}) do
                local name = j.name
                local key = (L2.second and '2:' or '1:') .. name
                if not excluded[name] then
                    if (onlineBy[L2.second][name] or 0) > 0 then
                        emptySince[key] = nil
                    else
                        emptySince[key] = emptySince[key] or now
                        local inWindow = h >= hours[1] and h < hours[2]
                        local doneToday = A.OncePerDay ~= false and os.date('%Y-%m-%d', lastCall(name, false)) == os.date('%Y-%m-%d', now)
                        if inWindow and not doneToday and now - emptySince[key] >= (A.EmptyMinutes or 60) * 60 then
                            local label = jobLabel(name, L2.second)
                            local text = (T.JobCall or {}).AutoText or ''
                            local n = 0
                            for _, id in ipairs(jobTargets(name, L2.second)) do
                                if now - lastOfKind(id, 'jobcall') >= (A.PlayerRepeatDays or 7) * DAY then
                                    if enqueue(id, 'jobcall', function(r) return jobCallMessage(r, label, text) end) then n = n + 1 end
                                end
                            end
                            MySQL.insert('INSERT INTO `prlf_jobcall_log` (`job`, `job2`, `manual`, `by_name`, `targets`, `at`) VALUES (?, ?, 0, NULL, ?, ?)',
                                { name, L2.second and 1 or 0, n, now })
                            if n > 0 then print(('[PRLF_Core:retour] appel automatique : %s (%d membre(s))'):format(label, n)) end
                            if PRLF_Core.JobDiscordCall then pcall(PRLF_Core.JobDiscordCall, name, label, text, true) end -- Discord du métier
                            pcall(illegalDiscordCall, name, label, text, true) -- Discord de l'organisation illégale
                        end
                    end
                end
            end
        end
        Wait(5 * 60000)
    end
end)

-- =====================================================================
--  10. « Ta cité est en ville » : quand beaucoup de membres d'une cité / d'un groupe
--  sont connectés, les membres absents sont prévenus (avec les noms de ceux qui jouent)
-- =====================================================================
local G = Config.GroupOnline or {}

-- membres connectés d'un groupe : nombre + noms RP
local function groupOnline(name, second)
    local names = {}
    for _, x in pairs(ESX.GetExtendedPlayers()) do
        local j = second and x.job2 or x.job
        if j and j.name == name then
            local ok, n = pcall(function() return x.getName() end)
            names[#names + 1] = ok and n or nil
        end
    end
    return names
end

local function namesLine(names)
    local max = G.ShowNames or 3
    if #names == 0 or max <= 0 then return '' end
    local shown = {}
    for i = 1, math.min(max, #names) do shown[i] = '**' .. names[i] .. '**' end
    local rest = #names - #shown
    if rest > 0 then return table.concat(shown, ', ') .. (' et %d autre%s'):format(rest, rest > 1 and 's' or '') end
    if #shown == 1 then return shown[1] end
    return table.concat(shown, ', ', 1, #shown - 1) .. ' et ' .. shown[#shown]
end

function groupCallMessage(r, label, count, names)
    local P = T.GroupOnline or {}
    local vars = { name = r.name ~= '' and r.name or 'toi', group = label, count = count, names = names }
    return msg(P, vars)
end

CreateThread(function()
    if not G.Enabled then return end
    Wait(240000)
    local excluded = {}
    for _, j in ipairs(G.ExcludeJobs or {}) do excluded[j] = true end
    while true do
        local now = os.time()
        local h = tonumber(os.date('%H'))
        local hours = G.Hours or { 18, 23 }
        if h >= hours[1] and h < hours[2] and GetConvar('prlf_discord_bot_token', '') ~= '' then
            -- connectés par groupe (cités / groupes, et métiers si activé)
            local counts = { [true] = {}, [false] = {} }
            for _, x in ipairs(PRLF_Core.Online()) do
                if x.job2 then counts[true][x.job2.name] = (counts[true][x.job2.name] or 0) + 1 end
                if G.IncludeJobs and x.job then counts[false][x.job.name] = (counts[false][x.job.name] or 0) + 1 end
            end
            local today = os.date('%Y-%m-%d', now)
            for second, list in pairs(counts) do
                for name, n in pairs(list) do
                    local key = ('retour:group:%s:%s'):format(second and 2 or 1, name)
                    if not excluded[name] and n >= (G.MinOnline or 4) and GetResourceKvpString(key) ~= today then
                        SetResourceKvp(key, today) -- une fois par jour et par groupe
                        local label = jobLabel(name, second)
                        local sent = 0
                        for _, id in ipairs(jobTargets(name, second, G.ActiveDays or 14)) do
                            if now - lastOfKind(id, 'groupcall') >= (G.PlayerRepeatDays or 3) * DAY then
                                -- envoi tout de suite (l'info n'a de valeur que maintenant), contenu recalculé à l'envoi
                                if enqueue(id, 'groupcall', function(r)
                                    local names = groupOnline(name, second)
                                    if #names < (G.MinOnline or 4) or online(r.identifier) then return nil end
                                    return groupCallMessage(r, label, #names, namesLine(names))
                                end, false) then sent = sent + 1 end
                            end
                        end
                        if sent > 0 then print(('[PRLF_Core:retour] %s est en ville (%d connectés) : %d membre(s) prévenu(s)'):format(label, n, sent)) end
                    end
                end
            end
        end
        Wait(5 * 60000)
    end
end)

-- =====================================================================
--  13. Série de connexions
-- =====================================================================
local SK = Config.Streak or {}
local function dayKey(t) return os.date('%Y-%m-%d', t or os.time()) end
local function streakReward(n)
    local R = SK.Rewards or { 1000 }
    return R[math.min(math.max(n, 1), #R)] or 0
end

CreateThread(function()
    if not SK.Enabled then return end
    Wait(60000)
    while true do
        local today, yesterday = dayKey(), dayKey(os.time() - DAY)
        for _, x in ipairs(PRLF_Core.Online()) do
            local id = x.identifier
            if id then
                MySQL.query.await([[INSERT INTO `prlf_daily_play` (`identifier`, `day`, `minutes`) VALUES (?, ?, 5)
                    ON DUPLICATE KEY UPDATE `minutes` = `minutes` + 5]], { id, today })
                local mins = tonumber(MySQL.scalar.await('SELECT `minutes` FROM `prlf_daily_play` WHERE `identifier` = ? AND `day` = ?', { id, today })) or 0
                if mins >= (SK.MinMinutes or 20) then
                    local r = MySQL.single.await('SELECT `streak`, `best`, `last_day` FROM `prlf_streak` WHERE `identifier` = ?', { id })
                    if not r or r.last_day ~= today then
                        local streak = (r and r.last_day == yesterday) and (r.streak + 1) or 1
                        local best = math.max(streak, r and r.best or 0)
                        MySQL.query.await('REPLACE INTO `prlf_streak` (`identifier`, `streak`, `best`, `last_day`) VALUES (?, ?, ?, ?)', { id, streak, best, today })
                        local gain = streakReward(streak)
                        if gain > 0 then local xp = ESX.GetPlayerFromId(x.source); if xp then xp.addAccountMoney(SK.Account or 'bank', gain) end end
                        PRLF_Core.NotifyPlayer(x.source, fill(T.InGameStreak or '', { streak = streak, money = money(gain),
                            next = money(streakReward(streak + 1)) }), 'Série de connexions', 10000)
                    end
                end
            end
            Wait(50)
        end
        Wait(5 * 60000)
    end
end)

-- vers 20 h : « ta série se termine à minuit » à ceux qui n'ont pas encore joué aujourd'hui
local function scheduleStreakWarn(now)
    if not SK.Enabled or not T.Streak or tonumber(os.date('%H')) ~= (SK.WarnHour or 20) then return end
    local yesterday = dayKey(now - DAY)
    for _, r in ipairs(MySQL.query.await([[SELECT s.`identifier`, s.`streak` FROM `prlf_streak` s
        JOIN `prlf_player_activity` a ON a.`identifier` = s.`identifier`
        WHERE s.`last_day` = ? AND s.`streak` >= ? AND a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0]],
        { yesterday, SK.WarnMinStreak or 2 }) or {}) do
        if not online(r.identifier) and now - lastOfKind(r.identifier, 'streak') >= 20 * 3600 then
            local streak = r.streak
            enqueue(r.identifier, 'streak', function(row)
                return msg(T.Streak, { name = row.name ~= '' and row.name or 'toi', streak = streak, money = money(streakReward(streak + 1)) })
            end, true, { ignoreWeekly = true })
        end
    end
end

-- liste des joueurs à prévenir (venus récemment, pas connectés, pas prévenus récemment pour ce type)
local function recentPlayers(now, activeDays, kind, repeatDays, max)
    local out = {}
    for _, r in ipairs(MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` >= ? ORDER BY `last_seen` DESC]],
        { now - (activeDays or 7) * DAY }) or {}) do
        if #out >= (max or 150) then break end
        if not online(r.identifier) and now - lastOfKind(r.identifier, kind) >= (repeatDays or 3) * DAY then
            out[#out + 1] = r.identifier
        end
    end
    return out
end

-- =====================================================================
--  14. Événements annoncés à l'avance
-- =====================================================================
local EA = Config.EventAnnounce or {}
CreateThread(function()
    if not EA.Enabled or not T.EventAnnounce then return end
    local done = {}
    Wait(90000)
    while true do
        local auto = ConfigEvent and ConfigEvent.Auto
        if auto and auto.enabled and auto.fixedTimes then
            local now = os.time()
            local h, m, today = tonumber(os.date('%H')), tonumber(os.date('%M')), dayKey()
            for i, slot in ipairs(auto.fixedTimes) do
                local at = slot.hour * 60 + slot.minute - (EA.MinutesBefore or 30)
                local key = today .. ':' .. i
                if at >= 0 and h * 60 + m == at and not done[key] then
                    done[key] = true
                    local names, seen, reward = {}, {}, 0
                    local NAMES = { brinks = 'braquage du Brinks', truck = 'attaque de fourgon', halloween = 'chasse aux citrouilles' }
                    local md = tonumber(os.date('%m')) * 100 + tonumber(os.date('%d'))
                    local function inSeason(p) -- même règle que le module « event » (activeDates)
                        local d = p.activeDates
                        if type(d) ~= 'table' or not d.from or not d.to then return true end
                        local from, to = d.from.month * 100 + d.from.day, d.to.month * 100 + d.to.day
                        if from <= to then return md >= from and md <= to end
                        return md >= from or md <= to
                    end
                    for _, p in ipairs(auto.presets or {}) do
                        if p.eventType and not seen[p.eventType] and inSeason(p) then
                            seen[p.eventType] = true
                            names[#names + 1] = NAMES[p.eventType] or p.eventType
                        end
                        if inSeason(p) then reward = math.max(reward, tonumber(p.reward) or 0) end
                    end
                    local vars = { time = ('%d h%s'):format(slot.hour, slot.minute > 0 and ('%02d'):format(slot.minute) or ''),
                        events = table.concat(names, ', '), reward = money(reward) }
                    local n = 0
                    for _, id in ipairs(recentPlayers(now, EA.ActiveDays, 'event', EA.PlayerRepeatDays, EA.MaxRecipients)) do
                        if enqueue(id, 'event', function(row)
                            vars.name = row.name ~= '' and row.name or 'toi'
                            return msg(T.EventAnnounce, vars)
                        end, false, { ignoreWeekly = true, front = true }) then n = n + 1 end
                    end
                    print(('[PRLF_Core:retour] Annonce de l\'événement de %s : %d joueur(s) prévenu(s).'):format(vars.time, n))
                end
            end
        end
        Wait(30000)
    end
end)

-- =====================================================================
--  15. « La ville est pleine ce soir » (nombre réel de joueurs)
-- =====================================================================
local CF = Config.CityFull or {}
CreateThread(function()
    if not CF.Enabled or not T.CityFull then return end
    local lastDay = ''
    Wait(120000)
    while true do
        local now, h = os.time(), tonumber(os.date('%H'))
        local hours = CF.Hours or { 18, 23 }
        local count = #GetPlayers()
        if count >= (CF.MinPlayers or 60) and h >= hours[1] and h < hours[2] and lastDay ~= dayKey() then
            lastDay = dayKey()
            local n = 0
            for _, id in ipairs(recentPlayers(now, CF.ActiveDays, 'cityfull', CF.PlayerRepeatDays, CF.MaxRecipients)) do
                if enqueue(id, 'cityfull', function(row)
                    return msg(T.CityFull, { name = row.name ~= '' and row.name or 'toi', count = #GetPlayers() })
                end, false, { ignoreWeekly = true, front = true }) then n = n + 1 end
            end
            print(('[PRLF_Core:retour] Ville pleine (%d joueurs) : %d joueur(s) prévenu(s).'):format(count, n))
        end
        Wait(5 * 60000)
    end
end)

-- =====================================================================
--  16. Récap de la semaine (dimanche soir)
-- =====================================================================
local WR = Config.WeeklyRecap or {}
local function hm(minutes)
    local h, m = math.floor(minutes / 60), minutes % 60
    return h > 0 and (m > 0 and ('%d h %02d'):format(h, m) or ('%d h'):format(h)) or ('%d min'):format(m)
end

local function scheduleWeeklyRecap(now)
    if not WR.Enabled or not T.WeeklyRecap then return end
    if (WR.Day or 1) > 0 and tonumber(os.date('%w')) + 1 ~= (WR.Day or 1) then return end
    local h, hours = tonumber(os.date('%H')), WR.SendHours or { 18, 21 }
    if h < hours[1] or h >= hours[2] then return end
    local from = dayKey(now - 6 * DAY)
    local rows = MySQL.query.await([[SELECT d.`identifier`, SUM(d.`minutes`) AS `mins`, COUNT(*) AS `days`, u.`job`, j.`label` AS `job_label`
        FROM `prlf_daily_play` d
        JOIN `prlf_player_activity` a ON a.`identifier` = d.`identifier`
        LEFT JOIN `users` u ON u.`identifier` = d.`identifier`
        LEFT JOIN `jobs` j ON j.`name` = u.`job`
        WHERE d.`day` >= ? AND a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0
        GROUP BY d.`identifier`, u.`job`, j.`label`]], { from }) or {}
    if #rows == 0 then return end
    -- classements : tous les joueurs, et par métier
    table.sort(rows, function(a, b) return (tonumber(a.mins) or 0) > (tonumber(b.mins) or 0) end)
    local byJob, total = {}, #rows
    for i, r in ipairs(rows) do
        r.pos = i
        if r.job then byJob[r.job] = (byJob[r.job] or 0) + 1; r.jobPos = byJob[r.job] end
    end
    local excluded = { unemployed = true, chomeur = true }
    for _, r in ipairs(rows) do
        local mins = tonumber(r.mins) or 0
        if mins >= (WR.MinHours or 1) * 60 and now - lastOfKind(r.identifier, 'recap') >= 6 * DAY then
            local sk = MySQL.single.await('SELECT `streak`, `last_day` FROM `prlf_streak` WHERE `identifier` = ?', { r.identifier })
            local streak = (sk and (sk.last_day == dayKey(now) or sk.last_day == dayKey(now - DAY))) and sk.streak or 0
            local P = T.WeeklyRecap
            local top = math.max(1, math.ceil(r.pos / total * 100))
            local vars = {
                hours = hm(mins), days = r.days, goal = hm((math.floor(mins / 60) + 2) * 60),
                streak = streak >= 2 and fill(P.Streak or '', { streak = streak }) or '',
                rank = (top <= 50 and total >= 10) and fill(P.Rank or '', { top = top }) or '',
                jobRank = (r.job and not excluded[r.job] and (byJob[r.job] or 0) >= 3 and r.jobPos <= 3)
                    and fill(P.JobRank or '', { pos = r.jobPos, job = r.job_label or r.job }) or '',
            }
            enqueue(r.identifier, 'recap', function(row)
                vars.name = row.name ~= '' and row.name or 'toi'
                return msg(P, vars)
            end, true, { ignoreWeekly = true })
        end
    end
end

-- =====================================================================
--  17. Parrainage mis en avant (une fois par mois, joueurs fidèles)
-- =====================================================================
local RF = Config.Referral or {}
local function scheduleReferral(now)
    if not RF.Enabled or not T.Referral or not PRLF_Core.IsEnabled('parrainage') then return end
    local CP = ConfigParrainage or {}
    for _, r in ipairs(MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` >= ? AND `play_min` >= ?]],
        { now - (RF.ActiveDays or 7) * DAY, (RF.MinHours or 20) * 60 }) or {}) do
        if not online(r.identifier) and now - lastOfKind(r.identifier, 'referral') >= (RF.RepeatDays or 30) * DAY then
            enqueue(r.identifier, 'referral', function(row)
                return msg(T.Referral, { name = row.name ~= '' and row.name or 'toi', hours = CP.RewardHours or 10,
                    money = money(CP.RewardMoney or 0), percent = CP.CommissionPercent or 0 })
            end)
        end
    end
end

-- =====================================================================
--  18. « Joue avec tes amis » (filleuls connectés en même temps que le parrain)
-- =====================================================================
local SQ = Config.Squad or {}
local function weekKey() return os.date('%Y-%W') end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_squad` (
            `identifier` VARCHAR(60) NOT NULL,
            `week`       VARCHAR(8)  NOT NULL,
            `minutes`    INT         NOT NULL DEFAULT 0,
            `paid`       TINYINT     NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `week`)
        )
    ]])
end)

CreateThread(function()
    if not SQ.Enabled or not PRLF_Core.IsEnabled('parrainage') then return end
    Wait(90000)
    while true do
        local week = weekKey()
        local online = {}
        for _, x in pairs(ESX.GetExtendedPlayers() or {}) do if x.identifier then online[x.identifier] = x end end
        for id, x in pairs(online) do
            local ok, rows = pcall(MySQL.query.await, 'SELECT `filleul` FROM `prlf_parrainage` WHERE `parrain` = ?', { id })
            if ok and rows and #rows >= (SQ.Friends or 2) then
                local friends = {}
                for _, r in ipairs(rows) do if online[r.filleul] then friends[#friends + 1] = online[r.filleul] end end
                if #friends >= (SQ.Friends or 2) then
                    MySQL.query.await([[INSERT INTO `prlf_squad` (`identifier`, `week`, `minutes`) VALUES (?, ?, 5)
                        ON DUPLICATE KEY UPDATE `minutes` = `minutes` + 5]], { id, week })
                    local r = MySQL.single.await('SELECT `minutes`, `paid` FROM `prlf_squad` WHERE `identifier` = ? AND `week` = ?', { id, week })
                    if r and r.paid == 0 and r.minutes >= (SQ.MinutesTogether or 60) then
                        MySQL.query.await('UPDATE `prlf_squad` SET `paid` = 1 WHERE `identifier` = ? AND `week` = ?', { id, week })
                        local acc = SQ.Account or 'bank'
                        x.addAccountMoney(acc, SQ.Reward or 0)
                        PRLF_Core.NotifyPlayer(x.source, fill(T.InGameSquad or '', { hours = hm(r.minutes), money = money(SQ.Reward or 0) }), 'Joue avec tes amis', 12000)
                        local pname = x.getName and x.getName() or 'ton parrain'
                        for _, f in ipairs(friends) do
                            if (SQ.FriendReward or 0) > 0 then f.addAccountMoney(acc, SQ.FriendReward) end
                            PRLF_Core.NotifyPlayer(f.source, fill(T.InGameSquadFriend or '', { parrain = pname, money = money(SQ.FriendReward or 0) }), 'Joue avec tes amis', 12000)
                        end
                        print(('[PRLF_Core:retour] Joue avec tes amis : %s a joué %d min avec %d filleul(s), récompensé.'):format(id, r.minutes, #friends))
                    end
                end
            end
            Wait(50)
        end
        Wait(5 * 60000)
    end
end)

-- message de la semaine (un jour au hasard)
local function scheduleSquad(now)
    if not SQ.Enabled or not T.Squad or not PRLF_Core.IsEnabled('parrainage') then return end
    if tonumber(os.date('%w')) + 1 ~= weekDay(SQ.Day, 'squad') then return end
    local h, hours = tonumber(os.date('%H')), SQ.SendHours or { 12, 20 }
    if h < hours[1] or h >= hours[2] then return end
    local CP = ConfigParrainage or {}
    for _, row in ipairs(MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` >= ?]], { now - (SQ.ActiveDays or 7) * DAY }) or {}) do
        if not online(row.identifier) and now - lastOfKind(row.identifier, 'squad') >= 6 * DAY then
            enqueue(row.identifier, 'squad', function(r)
                return msg(T.Squad, { name = r.name ~= '' and r.name or 'toi', friends = SQ.Friends or 2,
                    hours = hm(SQ.MinutesTogether or 60), reward = money(SQ.Reward or 0), friendReward = money(SQ.FriendReward or 0),
                    money = money(CP.RewardMoney or 0), refHours = CP.RewardHours or 10 })
            end, true, { ignoreWeekly = true })
        end
    end
end

-- =====================================================================
--  19. Happy hour (paie et ventes du farm multipliées)
-- =====================================================================
local HH = Config.HappyHour or {}
local function happySlot(t)
    if not HH.Enabled then return nil end
    local d = os.date('*t', t or os.time())
    for _, sl in ipairs(HH.Slots or {}) do
        if sl.day == d.wday and d.hour >= sl.from and d.hour < sl.to then return sl end
    end
end
local function happyToday(t)
    local d = os.date('*t', t or os.time())
    for _, sl in ipairs(HH.Slots or {}) do if sl.day == d.wday then return sl end end
end
local function multText() return '×' .. tostring(HH.Multiplier or 2) end

-- utilisé par le module farm (prix de vente)
PRLF_Core.HappyHourMult = function() return happySlot() and (HH.Multiplier or 2) or 1 end

CreateThread(function()
    if not HH.Enabled then return end
    local was, lastPay = false, 0
    local excluded = {}
    for _, j in ipairs(HH.ExcludeJobs or {}) do excluded[j] = true end
    while true do
        local sl = happySlot()
        local on = sl ~= nil
        if on ~= was then
            was = on
            local txt = on and fill(T.InGameHappyStart or '', { to = sl.to, mult = multText() }) or (T.InGameHappyEnd or '')
            for _, x in pairs(ESX.GetExtendedPlayers() or {}) do PRLF_Core.NotifyPlayer(x.source, txt, 'Happy hour', 12000) end
            print(('[PRLF_Core:retour] Happy hour %s'):format(on and 'commencé' or 'terminé'))
            lastPay = os.time()
        end
        -- un salaire en plus à chaque paie, tant que le Happy hour dure
        if on and os.time() - lastPay >= (HH.PaycheckMinutes or 7) * 60 then
            lastPay = os.time()
            local extra = (HH.Multiplier or 2) - 1
            for _, x in pairs(ESX.GetExtendedPlayers() or {}) do
                local job = x.job
                local salary = job and tonumber(job.grade_salary) or 0
                if job and not excluded[job.name] and salary > 0 and extra > 0 then
                    local bonus = math.floor(salary * extra)
                    x.addAccountMoney('bank', bonus)
                    PRLF_Core.NotifyPlayer(x.source, ('⏰ Bonus Happy hour : ~g~+%s~s~ sur ta paie'):format(money(bonus)), 'Happy hour', 6000)
                end
            end
        end
        Wait(60000)
    end
end)

local function scheduleHappyHour(now)
    if not HH.Enabled or not T.HappyHour then return end
    local sl = happyToday(now)
    if not sl or tonumber(os.date('%H')) ~= (HH.AnnounceHour or 17) then return end
    for _, id in ipairs(recentPlayers(now, HH.ActiveDays or 7, 'happyhour', 0.8, 1000)) do
        enqueue(id, 'happyhour', function(row)
            return msg(T.HappyHour, { name = row.name ~= '' and row.name or 'toi', from = sl.from, to = sl.to, mult = multText() })
        end, false, { ignoreWeekly = true })
    end
end

-- =====================================================================
--  20. Missions de la semaine
-- =====================================================================
local MS = Config.Missions or {}
local function mondayKey(t)
    t = t or os.time()
    local wd = os.date('*t', t).wday           -- 1 = dimanche
    return dayKey(t - ((wd + 5) % 7) * DAY)    -- lundi de la semaine
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_missions` (
            `identifier` VARCHAR(60) NOT NULL,
            `week`       VARCHAR(10) NOT NULL,
            `events`     INT         NOT NULL DEFAULT 0,
            `farm`       INT         NOT NULL DEFAULT 0,
            `done`       VARCHAR(8)  NOT NULL DEFAULT '000',
            `allpaid`    TINYINT     NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `week`)
        )
    ]])
end)

local function isFarmJob(job)
    local FC = rawget(_G, 'Config')
    return job and type(FC) == 'table' and type(FC.Jobs) == 'table' and FC.Jobs[job] ~= nil
end

-- 3 missions tirées au hasard (toujours les mêmes pour un joueur pendant la semaine)
local function missionsOf(identifier, job, week)
    local seed = 0
    local key = tostring(identifier) .. ':' .. week
    for i = 1, #key do seed = (seed * 33 + key:byte(i)) % 2147483647 end
    local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return (seed // 65536) % n + 1 end
    local pool = {}
    for _, m in ipairs(MS.Pool or {}) do
        if m.kind ~= 'farm' or isFarmJob(job) then pool[#pool + 1] = m end
    end
    local out = {}
    while #out < 3 and #pool > 0 do
        local m = table.remove(pool, rnd(#pool))
        out[#out + 1] = { kind = m.kind, target = m.targets[rnd(#m.targets)] }
    end
    return out
end

local function missionLabel(m, plain)
    local target = m.kind == 'farm' and money(m.target) or m.target
    local l = fill((T.MissionLabels or {})[m.kind] or m.kind, { target = target })
    return plain and (l:gsub('%*%*', '')) or l
end

local function missionState(identifier, job)
    local week = mondayKey()
    local ms = missionsOf(identifier, job, week)
    local row = MySQL.single.await('SELECT * FROM `prlf_missions` WHERE `identifier` = ? AND `week` = ?', { identifier, week })
        or { events = 0, farm = 0, done = '000', allpaid = 0 }
    local play = MySQL.single.await([[SELECT COALESCE(SUM(`minutes`), 0) AS `m`, COALESCE(SUM(`minutes` >= ?), 0) AS `d`
        FROM `prlf_daily_play` WHERE `identifier` = ? AND `day` >= ?]], { (Config.Streak or {}).MinMinutes or 20, identifier, week }) or {}
    local sk = MySQL.single.await('SELECT `streak`, `last_day` FROM `prlf_streak` WHERE `identifier` = ?', { identifier })
    local streak = (sk and (sk.last_day == dayKey() or sk.last_day == dayKey(os.time() - DAY))) and sk.streak or 0
    for i, m in ipairs(ms) do
        if m.kind == 'play' then m.value = math.floor((tonumber(play.m) or 0) / 60)
        elseif m.kind == 'days' then m.value = tonumber(play.d) or 0
        elseif m.kind == 'streak' then m.value = streak
        elseif m.kind == 'event' then m.value = row.events
        elseif m.kind == 'farm' then m.value = row.farm end
        m.done = row.done:sub(i, i) == '1'
    end
    return ms, row, week
end

local function checkMissions(x)
    if not MS.Enabled or not x or not x.identifier then return end
    local ms, row, week = missionState(x.identifier, x.job and x.job.name)
    local done, changed, acc = row.done, false, MS.Account or 'bank'
    MySQL.query.await('INSERT IGNORE INTO `prlf_missions` (`identifier`, `week`) VALUES (?, ?)', { x.identifier, week })
    for i, m in ipairs(ms) do
        if not m.done and (m.value or 0) >= m.target then
            done = done:sub(1, i - 1) .. '1' .. done:sub(i + 1)
            changed = true
            x.addAccountMoney(acc, MS.PerMission or 0)
            PRLF_Core.NotifyPlayer(x.source, fill(T.InGameMission or '', { label = missionLabel(m, true), money = money(MS.PerMission or 0) }), 'Missions', 10000)
        end
    end
    if changed then
        MySQL.query.await('UPDATE `prlf_missions` SET `done` = ? WHERE `identifier` = ? AND `week` = ?', { done, x.identifier, week })
        if done == '111' and (row.allpaid or 0) == 0 then
            MySQL.query.await('UPDATE `prlf_missions` SET `allpaid` = 1 WHERE `identifier` = ? AND `week` = ?', { x.identifier, week })
            x.addAccountMoney(acc, MS.AllBonus or 0)
            PRLF_Core.NotifyPlayer(x.source, fill(T.InGameMissionAll or '', { money = money(MS.AllBonus or 0) }), 'Missions', 12000)
        end
    end
end

-- progression envoyée par les autres modules (événements, farm)
local seenEvent = {}
AddEventHandler('prlf:mission:progress', function(src, kind, value)
    if not MS.Enabled then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    local week = mondayKey()
    MySQL.query.await('INSERT IGNORE INTO `prlf_missions` (`identifier`, `week`) VALUES (?, ?)', { x.identifier, week })
    if kind == 'event' then
        local k = x.identifier .. ':' .. tostring(value)
        if seenEvent[k] then return end
        seenEvent[k] = true
        MySQL.query.await('UPDATE `prlf_missions` SET `events` = `events` + 1 WHERE `identifier` = ? AND `week` = ?', { x.identifier, week })
    elseif kind == 'farm' then
        MySQL.query.await('UPDATE `prlf_missions` SET `farm` = `farm` + ? WHERE `identifier` = ? AND `week` = ?', { math.floor(tonumber(value) or 0), x.identifier, week })
    end
    checkMissions(x)
end)

CreateThread(function()
    if not MS.Enabled then return end
    Wait(150000)
    while true do
        PRLF_Core.EachXPlayer(checkMissions, 50)
        Wait(5 * 60000)
    end
end)

RegisterCommand(MS.Command or 'missions', function(src)
    if src == 0 or not MS.Enabled then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    local ms = missionState(x.identifier, x.job and x.job.name)
    local lines = {}
    for _, m in ipairs(ms) do
        local v = m.kind == 'farm' and money(math.min(m.value or 0, m.target)) or math.min(m.value or 0, m.target)
        local t = m.kind == 'farm' and money(m.target) or m.target
        lines[#lines + 1] = ('%s %s (%s / %s)'):format(m.done and '~g~✔~s~' or '•', missionLabel(m, true), v, t)
    end
    PRLF_Core.NotifyPlayer(src, table.concat(lines, '\n'), 'Missions de la semaine', 15000)
end, false)

local function missionList(identifier, job, withProgress)
    local ms = missionState(identifier, job)
    local lines, left = {}, 0
    for _, m in ipairs(ms) do
        if withProgress then
            local v = m.kind == 'farm' and money(math.min(m.value or 0, m.target)) or math.min(m.value or 0, m.target)
            local t = m.kind == 'farm' and money(m.target) or m.target
            lines[#lines + 1] = ('%s %s (%s / %s)'):format(m.done and '✅' or '⬜', missionLabel(m), v, t)
        else
            lines[#lines + 1] = '🎯 ' .. missionLabel(m)
        end
        if not m.done then left = left + (MS.PerMission or 0) end
    end
    return table.concat(lines, '\n'), left, ms
end

local function scheduleMissions(now)
    if not MS.Enabled or not T.Missions then return end
    local wd, h = tonumber(os.date('%w')) + 1, tonumber(os.date('%H'))
    local hours = MS.SendHours or { 12, 20 }
    if h < hours[1] or h >= hours[2] then return end
    local monday, reminder = wd == 2, wd == (MS.ReminderDay or 5)
    if not monday and not reminder then return end
    local kind = monday and 'missions' or 'missionsrem'
    for _, r in ipairs(MySQL.query.await([[SELECT a.`identifier`, u.`job` FROM `prlf_player_activity` a
        LEFT JOIN `users` u ON u.`identifier` = a.`identifier`
        WHERE a.`discord_id` IS NOT NULL AND a.`dm_optout` = 0 AND a.`last_seen` >= ? AND a.`play_min` >= ?]],
        { now - (MS.ActiveDays or 7) * DAY, MS.MinPlayMinutes or 60 }) or {}) do
        if now - lastOfKind(r.identifier, kind) >= 3 * DAY then
            local id, job = r.identifier, r.job
            enqueue(id, kind, function(row)
                local list, left, ms = missionList(id, job, not monday)
                if not monday then
                    local all = true
                    for _, m in ipairs(ms) do if not m.done then all = false end end
                    if all then return nil end -- tout réussi : pas de rappel
                    left = left + (MS.AllBonus or 0)
                end
                return msg(monday and T.Missions or T.MissionsReminder, { name = row.name ~= '' and row.name or 'toi', list = list,
                    per = money(MS.PerMission or 0), bonus = money(MS.AllBonus or 0), cmd = MS.Command or 'missions', left = money(left) })
            end, true, { ignoreWeekly = true })
        end
    end
end

-- =====================================================================
--  21. « Pourquoi tu ne viens plus ? » (réponse par réaction, lue par le bot)
-- =====================================================================
local FB = Config.Feedback or {}
MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_feedback` (
            `identifier` VARCHAR(60)  NOT NULL,
            `channel_id` VARCHAR(30)  NOT NULL,
            `message_id` VARCHAR(30)  NOT NULL,
            `sent_at`    INT          NOT NULL,
            `answer`     VARCHAR(60)  NULL,
            `answered_at` INT         NULL,
            PRIMARY KEY (`identifier`, `message_id`)
        )
    ]])
    addColumn('prlf_feedback', 'kind', "VARCHAR(20) NOT NULL DEFAULT 'absent'")   -- absent / newbie
end)

local function urlencode(str)
    return (tostring(str):gsub('[^%w%-_%.~]', function(c) return ('%%%02X'):format(c:byte()) end))
end

-- ParislifeRP : « pourquoi tu n'es pas revenu ? » pour les nouveaux venus une seule fois
local NS = (Config.NewPlayer or {}).Survey or {}
local function choicesOf(kind)
    return (kind == 'newbie' and NS.Choices) or FB.Choices or {}
end

local function scheduleNewbieSurvey(now)
    if not NS.Enabled or not T.NewbieSurvey then return end
    local rows = MySQL.query.await([[SELECT `identifier` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `first_seen` > 0
          AND `last_seen` - `first_seen` < ? AND `last_seen` <= ? AND `last_seen` >= ?]],
        { 20 * 3600, now - (NS.AfterDays or 3) * DAY, now - (NS.MaxDays or 14) * DAY }) or {}
    local choices = {}
    for _, c in ipairs(NS.Choices or {}) do choices[#choices + 1] = c.emoji .. '  ' .. c.label end
    local gift = money((Config.NewPlayer or {}).ReturnBonus or 0)
    for _, r in ipairs(rows) do
        if not online(r.identifier) and lastOfKind(r.identifier, 'newbieq') == 0 then
            local id = r.identifier
            enqueue(id, 'newbieq', function(row)
                return msg(T.NewbieSurvey, { name = row.name ~= '' and row.name or 'toi', money = gift,
                    days = math.floor((os.time() - row.first_seen) / DAY), choices = table.concat(choices, '\n') }),
                function(ok, sent)
                    if not ok or not sent or not sent.message then return end
                    MySQL.insert("INSERT IGNORE INTO `prlf_feedback` (`identifier`, `channel_id`, `message_id`, `sent_at`, `kind`) VALUES (?, ?, ?, ?, 'newbie')",
                        { id, sent.channel, sent.message, os.time() })
                    for _, c in ipairs(NS.Choices or {}) do
                        awaitDiscord('PUT', ('/channels/%s/messages/%s/reactions/%s/@me'):format(sent.channel, sent.message, urlencode(c.emoji)))
                        Wait(400)
                    end
                end
            end, true, { ignoreWeekly = true })
        end
    end
end

local function scheduleFeedback(now)
    if not FB.Enabled or not T.Feedback then return end
    local rows = MySQL.query.await([[SELECT `identifier`, `last_seen` FROM `prlf_player_activity`
        WHERE `discord_id` IS NOT NULL AND `dm_optout` = 0 AND `last_seen` <= ? AND `last_seen` >= ?]],
        { now - (FB.AfterDays or 14) * DAY, now - (FB.MaxDays or 60) * DAY }) or {}
    local choices = {}
    for _, c in ipairs(FB.Choices or {}) do choices[#choices + 1] = c.emoji .. '  ' .. c.label end
    for _, r in ipairs(rows) do
        if lastOfKind(r.identifier, 'feedback') == 0 and lastOfKind(r.identifier, 'newbieq') == 0 then -- une seule fois par joueur
            local id = r.identifier
            enqueue(id, 'feedback', function(row)
                return msg(T.Feedback, { name = row.name ~= '' and row.name or 'toi',
                    days = math.floor((os.time() - row.last_seen) / DAY), choices = table.concat(choices, '\n') }),
                function(ok, sent)
                    if not ok or not sent or not sent.message then return end
                    MySQL.insert('INSERT IGNORE INTO `prlf_feedback` (`identifier`, `channel_id`, `message_id`, `sent_at`) VALUES (?, ?, ?, ?)',
                        { id, sent.channel, sent.message, os.time() })
                    for _, c in ipairs(FB.Choices or {}) do
                        awaitDiscord('PUT', ('/channels/%s/messages/%s/reactions/%s/@me'):format(sent.channel, sent.message, urlencode(c.emoji)))
                        Wait(400)
                    end
                end
            end)
        end
    end
end

-- lecture des réponses (toutes les 30 min, messages des 30 derniers jours)
CreateThread(function()
    if not FB.Enabled and not NS.Enabled then return end
    Wait(180000)
    while true do
        local rows = MySQL.query.await([[SELECT f.`identifier`, f.`channel_id`, f.`message_id`, f.`kind`, a.`discord_id` FROM `prlf_feedback` f
            JOIN `prlf_player_activity` a ON a.`identifier` = f.`identifier`
            WHERE f.`answer` IS NULL AND f.`sent_at` >= ? ORDER BY f.`sent_at` DESC LIMIT 40]], { os.time() - 30 * DAY }) or {}
        for _, r in ipairs(rows) do
            for _, c in ipairs(choicesOf(r.kind)) do
                local st, users = awaitDiscord('GET', ('/channels/%s/messages/%s/reactions/%s?limit=10'):format(r.channel_id, r.message_id, urlencode(c.emoji)))
                local found = false
                if st == 200 and type(users) == 'table' then
                    for _, u in ipairs(users) do if tostring(u.id) == tostring(r.discord_id) then found = true break end end
                end
                if found then
                    MySQL.update.await('UPDATE `prlf_feedback` SET `answer` = ?, `answered_at` = ? WHERE `identifier` = ? AND `message_id` = ?',
                        { c.label, os.time(), r.identifier, r.message_id })
                    break
                end
                Wait(1200)
            end
        end
        Wait(30 * 60000)
    end
end)

-- pour TAZE > Analyse
PRLF_Core.FeedbackStats = function(kind)
    kind = kind or 'absent'
    local rows = MySQL.query.await([[SELECT `answer`, COUNT(*) AS `n` FROM `prlf_feedback`
        WHERE `sent_at` >= ? AND `kind` = ? GROUP BY `answer`]], { os.time() - 60 * DAY, kind }) or {}
    local out, sent, answered = {}, 0, 0
    for _, r in ipairs(rows) do
        sent = sent + r.n
        if r.answer then answered = answered + r.n; out[#out + 1] = { label = r.answer, n = r.n } end
    end
    table.sort(out, function(a, b) return a.n > b.n end)
    local emo = {}
    for _, c in ipairs(choicesOf(kind)) do emo[c.label] = c.emoji end
    for _, o in ipairs(out) do o.emoji = emo[o.label] or '' end
    return { sent = sent, answered = answered, answers = out }
end

CreateThread(function()
    Wait(120000)
    while true do
        local now = os.time()
        for _, fn in ipairs({ scheduleUpdate, scheduleNewPlayers, scheduleAbsence, scheduleAnniversary, scheduleCompanyIdle, scheduleOrgIdle, scheduleBills, scheduleAfkPromo, scheduleGiveaway, scheduleJobMotivation, scheduleStreakWarn, scheduleWeeklyRecap, scheduleReferral, scheduleSquad, scheduleHappyHour, scheduleMissions, scheduleFeedback, scheduleNewbieSurvey }) do
            local ok, err = pcall(fn, now)
            if not ok then print('[PRLF_Core:retour] erreur : ' .. tostring(err)) end
        end
        Wait(60 * 60000) -- toutes les heures
    end
end)

-- état de la file, pour la rubrique « Analyse » de TAZE
PRLF_Core.RetourStatus = function()
    local counts = {}
    for _, it in ipairs(queue) do counts[it.kind] = (counts[it.kind] or 0) + 1 end
    return { size = #queue, kinds = counts, blockedUntil = blockedUntil > os.time() and blockedUntil or nil }
end

-- =====================================================================
--  Désinscription : /mp off  /mp on
-- =====================================================================
RegisterCommand(Config.OptOutCommand or 'mp', function(src, args)
    if src == 0 then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    local a = (args[1] or ''):lower()
    if a ~= 'on' and a ~= 'off' then
        local row = getRow(x.identifier)
        return PRLF_Core.NotifyPlayer(src, ('Messages privés Discord : %s\nTape ~b~/%s off~s~ pour ne plus en recevoir, ~b~/%s on~s~ pour les réactiver.')
            :format(row and row.dm_optout == 1 and '~r~désactivés~s~' or '~g~activés~s~', Config.OptOutCommand, Config.OptOutCommand), 'Discord', 8000)
    end
    MySQL.update('UPDATE `prlf_player_activity` SET `dm_optout` = ? WHERE `identifier` = ?', { a == 'off' and 1 or 0, x.identifier })
    PRLF_Core.NotifyPlayer(src, a == 'off' and "Tu ne recevras plus de messages privés de notre part sur Discord." or "Messages privés Discord réactivés.", 'Discord', 6000)
end, false)

-- =====================================================================
--  Console
--   retourdm                      : état de la file et du jour
--   retourdm test <discord_id>    : s'envoyer un exemple de chaque message
-- =====================================================================
RegisterCommand('retourdm', function(src, args)
    if src ~= 0 then return end
    if (args[1] or ''):lower() == 'test' and args[2] then
        -- les VRAIS messages, avec un joueur fictif « Exemple » absent depuis 14 jours
        local fake = { identifier = 'test', name = 'Jean Dupont', discord_id = args[2], last_seen = os.time() - 14 * DAY,
            first_seen = os.time() - 365 * DAY, play_min = 600 }
        local samples = {
            { 'bienvenue', welcomeMessage(fake) },
            { 'nouveau joueur J+1', newbieMessage(fake, 1) },
            { 'nouveau joueur J+7', newbieMessage(fake, 2) },
            { 'tu nous manques', absenceMessage(fake) },
            { 'cité en ville', groupCallMessage(fake, 'Les Bloods', 5, '**Kevin Delaire**, **Sarah Martin**, **Yanis Benali** et 2 autres') },
            { 'mise à jour', updateMessage(fake, 'MISE À JOUR ILLÉGAL', ('https://discord.com/channels/%s/%s'):format(Config.GuildId or '', Config.Absence.PatchNotesChannel or '')) },
            { 'zone AFK', afkPromoMessage(fake, { name = 'Kevin Delaire', earned = 96500 }) },
            { 'appel métier', jobCallMessage(fake, 'Police', fill((T.JobCall or {}).AutoText or '', { job = 'Police' })) },
            { 'palier', msg(T.Milestone, { name = fake.name, hours = 50, money = money(20000) }) },
            { 'entreprise', msg(T.Company, { name = fake.name, job = 'Paris Tabac', days = 3,
                grade = fill((T.Company or {}).Grade or '', { grade = 'Employé' }),
                colleagues = fill((T.Company or {}).Colleagues or '', { colleagues = 4 }) }) },
            { 'anniversaire', msg(T.Anniversary, { name = fake.name, years = 1, money = money(Config.Anniversary.Money or 0) }) },
        }
        local s1, ch = awaitDiscord('POST', '/users/@me/channels', { recipient_id = fake.discord_id })
        if s1 ~= 200 or not ch then return print(('[PRLF_Core:retour] impossible d\'ouvrir la conversation (%s)'):format(tostring(s1))) end
        for _, smp in ipairs(samples) do
            local s2 = awaitDiscord('POST', ('/channels/%s/messages'):format(ch.id), smp[2])
            print(('[PRLF_Core:retour] exemple « %s » : %s'):format(smp[1], s2 == 200 and 'envoyé' or ('échec ' .. tostring(s2))))
            Wait(2500)
        end
        return
    end
    local counts = {}
    for _, it in ipairs(queue) do counts[it.kind] = (counts[it.kind] or 0) + 1 end
    local parts = {}
    for k, v in pairs(counts) do parts[#parts + 1] = k .. '=' .. v end
    local nb = 0
    for _ in pairs(banned.discord) do nb = nb + 1 end
    for _ in pairs(banned.license) do nb = nb + 1 end
    print(('[PRLF_Core:retour] identifiants bannis par txAdmin exclus : %d'):format(nb))
    print(('[PRLF_Core:retour] aujourd\'hui : %d / %d envoyés | file : %d (%s)%s'):format(sentToday(), L.MaxPerDay or 300, #queue,
        table.concat(parts, ', '), os.time() < blockedUntil and (' | suspendu jusqu\'à ' .. os.date('%H:%M', blockedUntil)) or ''))
end, true)


-- =====================================================================
--  TAZE : détail des messages (à qui, envoyé ou non, et pourquoi)
-- =====================================================================
PRLF_Core.DmAttempts = function(filter)
    filter = type(filter) == 'table' and filter or {}
    local where, params = { '1 = 1' }, {}
    if filter.day then
        where[#where + 1] = "DATE(FROM_UNIXTIME(t.`at`)) = ?"; params[#params + 1] = filter.day
    else
        where[#where + 1] = 't.`at` >= ?'; params[#params + 1] = os.time() - (tonumber(filter.days) or 30) * DAY
    end
    if filter.kind then where[#where + 1] = 't.`kind` = ?'; params[#params + 1] = filter.kind end
    local rows = MySQL.query.await(([[SELECT t.`identifier`, t.`kind`, t.`ok`, t.`reason`, t.`at` FROM `prlf_dm_attempts` t
        WHERE %s ORDER BY t.`at` DESC LIMIT 400]]):format(table.concat(where, ' AND ')), params) or {}
    -- noms RP + pseudo + retour en jeu (requêtes séparées : encodages de tables différents)
    local ids, seen = {}, {}
    for _, r in ipairs(rows) do if not seen[r.identifier] then seen[r.identifier] = true; ids[#ids + 1] = r.identifier end end
    local info = {}
    if #ids > 0 then
        local ph = {}
        for i = 1, #ids do ph[i] = '?' end
        for _, u in ipairs(MySQL.query.await(('SELECT `identifier`, `firstname`, `lastname` FROM `users` WHERE `identifier` IN (%s)'):format(table.concat(ph, ',')), ids) or {}) do
            info[u.identifier] = { rp = ((u.firstname or '') .. ' ' .. (u.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '') }
        end
        for _, a in ipairs(MySQL.query.await(('SELECT `identifier`, `name`, `discord_id`, `last_seen` FROM `prlf_player_activity` WHERE `identifier` IN (%s)'):format(table.concat(ph, ',')), ids) or {}) do
            local i = info[a.identifier] or {}
            i.pseudo, i.discord, i.lastSeen = a.name, a.discord_id, tonumber(a.last_seen) or 0
            info[a.identifier] = i
        end
    end
    local out = {}
    for _, r in ipairs(rows) do
        local i = info[r.identifier] or {}
        out[#out + 1] = { name = (i.rp and i.rp ~= '') and i.rp or (i.pseudo or r.identifier), pseudo = i.pseudo, discord = i.discord,
            kind = r.kind, ok = tonumber(r.ok) == 1, reason = r.reason, at = tonumber(r.at) or 0,
            back = tonumber(r.ok) == 1 and (i.lastSeen or 0) > (tonumber(r.at) or 0) }
    end
    return out
end


-- =====================================================================
--  TAZE : prochains messages (file d'attente) avec l'heure d'envoi estimée
-- =====================================================================
PRLF_Core.RetourQueue = function()
    local now = os.time()
    local hours = L.Hours or { 10, 21 }
    local h = hourNow()
    local delay = math.max(2, L.DelaySeconds or 6)
    local today = sentToday()
    local maxDay = L.MaxPerDay or 300
    local token = GetConvar('prlf_discord_bot_token', '') ~= ''
    -- prochain créneau d'envoi (10 h) si on est en dehors des horaires
    local function nextWindow()
        local t = os.date('*t', now)
        if h >= hours[2] then t.day = t.day + 1 end
        t.hour, t.min, t.sec = math.floor(hours[1]), math.floor((hours[1] % 1) * 60 + 0.5), 0
        return os.time(t)
    end
    local inWindow = h >= hours[1] and h < hours[2]
    -- noms (requêtes séparées : encodages de tables différents)
    local ids, seen = {}, {}
    for i = 1, math.min(#queue, 300) do
        local id = queue[i].identifier
        if not seen[id] then seen[id] = true; ids[#ids + 1] = id end
    end
    local names = {}
    if #ids > 0 then
        local ph = {}
        for i = 1, #ids do ph[i] = '?' end
        for _, u in ipairs(MySQL.query.await(('SELECT `identifier`, `firstname`, `lastname` FROM `users` WHERE `identifier` IN (%s)'):format(table.concat(ph, ',')), ids) or {}) do
            names[u.identifier] = { rp = ((u.firstname or '') .. ' ' .. (u.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '') }
        end
        for _, a in ipairs(MySQL.query.await(('SELECT `identifier`, `name`, `discord_id` FROM `prlf_player_activity` WHERE `identifier` IN (%s)'):format(table.concat(ph, ',')), ids) or {}) do
            local n = names[a.identifier] or {}
            n.pseudo, n.discord = a.name, a.discord_id
            names[a.identifier] = n
        end
    end
    local list, t, sentSoFar = {}, now, today
    for i = 1, math.min(#queue, 300) do
        local it = queue[i]
        local n = names[it.identifier] or {}
        local status, eta
        if not token then status = 'Bot Discord non configuré'
        elseif now < blockedUntil then status = 'Suspendu par Discord'; eta = blockedUntil
        elseif sentSoFar >= maxDay then status = ('Limite du jour atteinte (%d)'):format(maxDay); eta = nextWindow()
        elseif (it.prio or 40) < (L.UrgentMin or 70) and h < (L.ReserveUntil or 21.5) and sentSoFar >= maxDay - (L.Reserve or 0) then
            status = 'Places restantes gardées pour les messages urgents'; eta = nil
        elseif it.scheduled and not inWindow then status = ('Envoi à partir de %d h'):format(math.floor(hours[1])); eta = nextWindow() + (i - 1) * delay
        else
            status = it.manual and 'Prioritaire (envoi manuel)' or 'En cours d\'envoi'
            t = t + delay
            eta = t
            sentSoFar = sentSoFar + 1
        end
        list[#list + 1] = {
            pos = i, kind = it.kind, manual = it.manual, queuedAt = it.queuedAt,
            name = (n.rp and n.rp ~= '') and n.rp or (n.pseudo or it.identifier), pseudo = n.pseudo, discord = n.discord,
            status = status, eta = eta,
        }
    end
    return { total = #queue, list = list, today = today, maxDay = maxDay, inWindow = inWindow, hours = hours,
        blockedUntil = blockedUntil > now and blockedUntil or nil, now = now }
end

-- =====================================================================
--  Rappel hebdomadaire de la réunion illégale (config/server/illegal_discord.lua)
-- =====================================================================
CreateThread(function()
    local lastDone = nil
    while true do
        Wait(30000)
        local C = ConfigIllegalDiscord
        local R = C and C.MeetingReminder
        if C and C.Enabled ~= false and R and R.Enabled and C.Orgs then
            local d = os.date('*t')
            local key = os.date('%Y-%m-%d')
            local target = (R.Hour or 18) * 60 + (R.Minute or 0)
            local nowMin = d.hour * 60 + d.min
            -- fenêtre de 10 min : rattrape un petit décalage, mais pas un redémarrage tardif
            if (d.wday - 1) == (R.Day or 0) and nowMin >= target and nowMin < target + 10 and lastDone ~= key then
                lastDone = key
                for name, org in pairs(C.Orgs) do
                    if org.webhook and org.webhook ~= '' then
                        local ping, allowed = nil, { parse = {} }
                        if org.ping == 'everyone' or org.ping == 'here' then
                            ping = '@' .. org.ping; allowed = { parse = { 'everyone' } }
                        elseif org.ping and tostring(org.ping):match('^%d+$') then
                            ping = ('<@&%s>'):format(org.ping); allowed = { roles = { tostring(org.ping) } }
                        end
                        local e = {
                            title = R.Title, description = table.concat(R.Lines or {}, '\n'),
                            color = R.Color or 15158332, footer = { text = 'Parislife RP' },
                            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
                        }
                        if R.Image and R.Image ~= '' then e.image = { url = R.Image } end
                        PerformHttpRequest(org.webhook .. '?wait=true', function(status, resp)
                            if status ~= 200 and status ~= 204 then
                                print(('[PRLF_Core:retour] rappel réunion %s : refusé (statut %s) %s'):format(name, tostring(status), tostring(resp or ''):sub(1, 200)))
                            end
                        end, 'POST', json.encode({ username = 'Parislife RP', content = ping, allowed_mentions = allowed, embeds = { e } }),
                            { ['Content-Type'] = 'application/json' })
                        Wait(1500)
                    end
                end
                print('[PRLF_Core:retour] rappel de la réunion illégale envoyé aux organisations')
            end
        end
    end
end)

