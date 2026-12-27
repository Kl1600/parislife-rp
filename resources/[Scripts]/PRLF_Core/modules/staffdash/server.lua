local _ENV = PRLF_Core.Env("staffdash") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("staffdash") then return end

-- =====================================================================
--  PRLF_Core : dashboard du staff (serveur)
--  Accès :
--    - gérants (AllowedGroups)          : tout le dashboard
--    - référents (simple membre staff)  : uniquement l'onglet Référents, pour leurs métiers
--  Groupes lus dans wolf-admin.
-- =====================================================================
local Config = ConfigStaffdash
local Ref = Config.Referents or { Categories = {}, ManagerGroups = {}, MaxPerMember = 2 }
local ESX = exports['es_extended']:getSharedObject()

local function inList(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

local function staffGroup(src)
    if GetResourceState('wolf-admin') ~= 'started' then return nil end
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    return ok and group or nil
end

local function identifierOf(src)
    local x = ESX.GetPlayerFromId(src)
    return x and x.identifier or nil
end

-- =====================================================================
--  Mise à jour en direct : le serveur prévient les TAZE ouverts dès qu'une
--  information change (messages privés, joueurs, staff, référents, métiers…).
--  Les changements rapprochés sont regroupés (1 envoi par seconde maximum).
-- =====================================================================
local viewers = {}       -- [src] = true quand TAZE est ouvert
local pending, pendingTimer = {}, false

function StaffdashPush(topic)
    if next(viewers) == nil then return end
    pending[topic or 'all'] = true
    if pendingTimer then return end
    pendingTimer = true
    SetTimeout(1000, function()
        pendingTimer = false
        local topics = {}
        for t in pairs(pending) do topics[#topics + 1] = t end
        pending = {}
        for src in pairs(viewers) do TriggerClientEvent('prlf_staffdash:changed', src, topics) end
    end)
end

-- autres modules / ressources (retour, wolf-admin…) : TriggerEvent('prlf_staffdash:changed', 'sujet')
AddEventHandler('prlf_staffdash:changed', function(topic)
    StaffdashPush(type(topic) == 'string' and topic or 'all')
end)

AddEventHandler('playerJoining', function() StaffdashPush('players') end)
AddEventHandler('playerDropped', function()
    viewers[source] = nil
    StaffdashPush('players')
end)
AddEventHandler('esx:playerLoaded', function() StaffdashPush('players') end)
AddEventHandler('esx:setJob', function() StaffdashPush('jobs') end)
AddEventHandler('esx:setJob2', function() StaffdashPush('jobs') end)

-- métiers connus
local JOBS, JOB_CAT = {}, {}
for ci, cat in ipairs(Ref.Categories or {}) do
    for _, job in ipairs(cat.jobs or {}) do
        JOBS[job.key] = job
        JOB_CAT[job.key] = ci
    end
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_staff_referents` (
            `job_key`     VARCHAR(40)  NOT NULL,
            `identifier`  VARCHAR(60)  NOT NULL,
            `name`        VARCHAR(100) NOT NULL DEFAULT '',
            `assigned_by` VARCHAR(100) NULL,
            `created_at`  INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`job_key`, `identifier`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_job_discord` (
            `job_key`    VARCHAR(40)  NOT NULL,
            `guild_id`   VARCHAR(30)  NOT NULL DEFAULT '',
            `channel_id` VARCHAR(30)  NOT NULL DEFAULT '',
            `role_id`    VARCHAR(30)  NOT NULL DEFAULT '',
            `webhook`    VARCHAR(255) NOT NULL DEFAULT '',
            `updated_by` VARCHAR(100) NULL,
            `updated_at` INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`job_key`)
        )
    ]])
    -- ancienne version de la table (sans webhook)
    if not MySQL.scalar.await([[SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME = 'prlf_job_discord' AND COLUMN_NAME = 'webhook']]) then
        MySQL.query.await("ALTER TABLE `prlf_job_discord` ADD COLUMN `webhook` VARCHAR(255) NOT NULL DEFAULT ''")
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_staff_remontees` (
            `id`            INT          NOT NULL AUTO_INCREMENT,
            `job_key`       VARCHAR(40)  NOT NULL,
            `author_id`     VARCHAR(60)  NOT NULL,
            `author_name`   VARCHAR(100) NOT NULL DEFAULT '',
            `type`          VARCHAR(20)  NOT NULL DEFAULT 'info',
            `text`          TEXT         NOT NULL,
            `status`        VARCHAR(10)  NOT NULL DEFAULT 'open',
            `handled_by`    VARCHAR(100) NULL,
            `handled_at`    INT          NULL,
            `created_at`    INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `job_key` (`job_key`)
        )
    ]])
end)

local function myJobs(identifier)
    local jobs = {}
    for _, r in ipairs(MySQL.query.await('SELECT `job_key` FROM `prlf_staff_referents` WHERE `identifier` = ?', { identifier }) or {}) do
        if JOBS[r.job_key] then jobs[#jobs + 1] = r.job_key end
    end
    return jobs
end

-- « full » (gérant), « referent » (onglet Référents seulement) ou nil
local function accessOf(src)
    local group = staffGroup(src)
    if not group or group == 'user' then return nil end
    -- en cours de développement : Fondateur uniquement
    if Config.FounderOnly then return inList(Config.FounderGroups or { 'f' }, group) and 'full' or nil end
    if inList(Config.AllowedGroups, group) then return 'full' end
    local identifier = identifierOf(src)
    if identifier and #myJobs(identifier) > 0 then return 'referent' end
    return nil
end

local function canManageRefs(src) return inList(Ref.ManagerGroups, staffGroup(src)) end

local function sendLog(title, description, color)
    local hook = (ConfigStaffdashServer or {}).ReferentsLogWebhook or ''
    if hook == '' then return end
    PerformHttpRequest(hook, function() end, 'POST', json.encode({
        username = 'Dashboard staff',
        embeds = { { title = title, description = description, color = color or 1052771,
            footer = { text = 'Parislife RP · Référents' }, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') } },
    }), { ['Content-Type'] = 'application/json' })
end

-- appelle un export « avec callback » de wolf-admin et attend sa réponse (15 s max)
local function await(fn)
    local p, finished = promise.new(), false
    local function done(...)
        if finished then return end
        finished = true
        p:resolve({ ... })
    end
    if not pcall(fn, done) then return nil end
    SetTimeout(15000, function() done(nil) end)
    return table.unpack(Citizen.Await(p))
end

-- ====== Données des référents ======
local function referentsPayload(src, access)
    local identifier = identifierOf(src)
    local mine = identifier and myJobs(identifier) or {}
    local mineSet = {}
    for _, k in ipairs(mine) do mineSet[k] = true end

    local assignments = MySQL.query.await('SELECT `job_key`, `identifier`, `name`, `created_at` FROM `prlf_staff_referents`') or {}
    local remontees = MySQL.query.await([[
        SELECT `id`, `job_key`, `author_id`, `author_name`, `type`, `text`, `status`, `handled_by`, `handled_at`, `created_at`
        FROM `prlf_staff_remontees` ORDER BY `id` DESC LIMIT 300
    ]]) or {}
    if access ~= 'full' then -- un référent ne voit que les remontées de ses métiers
        local filtered = {}
        for _, r in ipairs(remontees) do if mineSet[r.job_key] then filtered[#filtered + 1] = r end end
        remontees = filtered
    end

    -- Discord de chaque métier (appel « on a besoin de vous »)
    local discords = {}
    for _, r in ipairs(MySQL.query.await('SELECT `job_key`, `role_id`, `webhook`, `updated_by`, `updated_at` FROM `prlf_job_discord`') or {}) do
        if access == 'full' or mineSet[r.job_key] then
            -- l'adresse du webhook reste secrète : on dit seulement s'il y en a un
            discords[r.job_key] = { role_id = r.role_id, has_webhook = (r.webhook or '') ~= '', updated_by = r.updated_by, updated_at = r.updated_at }
        end
    end

    return {
        jobDiscord = Config.JobDiscord == true,
        discords = discords,
        categories = Ref.Categories,
        types = Ref.Types,
        maxPerMember = Ref.MaxPerMember,
        assignments = assignments,
        remontees = remontees,
        myJobs = mine,
        me = identifier,
        canAssign = canManageRefs(src),
    }
end

-- nombre de « métiers » d'un membre pour la limite (catégorie countsAsOne = 1)
local function countUnits(jobs)
    local units, seenCat = 0, {}
    for _, k in ipairs(jobs) do
        local ci = JOB_CAT[k]
        local cat = ci and Ref.Categories[ci]
        if cat and cat.countsAsOne then
            if not seenCat[ci] then seenCat[ci] = true; units = units + 1 end
        elseif cat then
            units = units + 1
        end
    end
    return units
end

-- ====== Callbacks ======
lib.callback.register('prlf_staffdash:canOpen', function(src)
    return accessOf(src) or false
end)

RegisterNetEvent('prlf_staffdash:viewing', function(state)
    local src = source
    if state and accessOf(src) then viewers[src] = true else viewers[src] = nil end
end)

lib.callback.register('prlf_staffdash:get', function(src, days)
    local access = accessOf(src)
    if not access then return nil end
    local data = await(function(done)
        exports['wolf-admin']:StaffDash_GetData(tonumber(days) or Config.DefaultPeriod, done, src)
    end)
    if not data then return nil end

    data.mode = access
    data.playersOnline = #GetPlayers() -- joueurs connectés sur le serveur
    data.txAdminUrl = ((ConfigStaffdashServer or {}).TxAdminUrl or ''):gsub('/+$', '')
    data.inactiveDays = Config.InactiveDays
    data.rankStyles = Config.RankStyles
    data.referents = referentsPayload(src, access)

    if access ~= 'full' then
        -- référent : uniquement le nom, le rang, la photo et le statut en ligne des membres
        local light = {}
        for _, m in ipairs(data.members or {}) do
            light[#light + 1] = { identifier = m.identifier, name = m.name, group = m.group, rank = m.rank,
                rankOrder = m.rankOrder, online = m.online, avatar = m.avatar, discordName = m.discordName }
        end
        data.members, data.daily, data.canManage, data.assignable = light, {}, false, {}
    end
    return data
end)

lib.callback.register('prlf_staffdash:history', function(src, identifier)
    if accessOf(src) ~= 'full' or type(identifier) ~= 'string' then return nil end
    return await(function(done) exports['wolf-admin']:StaffDash_GetHistory(identifier, done) end)
end)

lib.callback.register('prlf_staffdash:member', function(src, identifier)
    if accessOf(src) ~= 'full' or type(identifier) ~= 'string' then return nil end
    return await(function(done) exports['wolf-admin']:StaffDash_GetMemberInfo(identifier, done) end)
end)

lib.callback.register('prlf_staffdash:setRank', function(src, identifier, group)
    if accessOf(src) ~= 'full' or type(identifier) ~= 'string' or type(group) ~= 'string' then
        return { ok = false, msg = "Vous n'avez pas la permission." }
    end
    local ok, msg = await(function(done) exports['wolf-admin']:StaffDash_SetRank(src, identifier, group, done) end)
    if ok == true then StaffdashPush('staff') end
    return { ok = ok == true, msg = msg or 'Aucune réponse de wolf-admin.' }
end)

lib.callback.register('prlf_staffdash:linkDiscord', function(src, identifier, discordId)
    if accessOf(src) ~= 'full' or type(identifier) ~= 'string' then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local ok, msg = await(function(done) exports['wolf-admin']:StaffDash_LinkDiscord(src, identifier, discordId, done) end)
    if ok == true then StaffdashPush('staff') end
    return { ok = ok == true, msg = msg or 'Aucune réponse de wolf-admin.' }
end)

-- ====== Référents : nommer / retirer ======
lib.callback.register('prlf_staffdash:refAssign', function(src, jobKey, identifier)
    if not canManageRefs(src) then return { ok = false, msg = "Vous n'avez pas la permission." } end
    if not JOBS[jobKey] or type(identifier) ~= 'string' then return { ok = false, msg = 'Métier ou membre invalide.' } end

    local staff = MySQL.single.await('SELECT `name`, `group_name` FROM `wolfadmin_players` WHERE `identifier` = ?', { identifier })
    if not staff or not staff.group_name or staff.group_name == 'user' then return { ok = false, msg = "Ce joueur ne fait pas partie du staff." } end

    local jobs = myJobs(identifier)
    for _, k in ipairs(jobs) do
        if k == jobKey then return { ok = false, msg = 'Ce membre est déjà référent de ce métier.' } end
    end
    jobs[#jobs + 1] = jobKey
    if countUnits(jobs) > (Ref.MaxPerMember or 2) then
        return { ok = false, msg = ('Ce membre est déjà référent de %d métier(s) (maximum %d).'):format(countUnits(jobs) - 1, Ref.MaxPerMember or 2) }
    end

    local by = GetPlayerName(src) or '?'
    MySQL.insert.await('INSERT INTO `prlf_staff_referents` (`job_key`, `identifier`, `name`, `assigned_by`, `created_at`) VALUES (?, ?, ?, ?, ?)',
        { jobKey, identifier, staff.name or '', by, os.time() })
    sendLog('Nouveau référent', ('**%s** est référent de **%s %s**\nNommé par : %s'):format(staff.name or identifier, JOBS[jobKey].emoji or '', JOBS[jobKey].label, by), 3066993)
    StaffdashPush('refs')
    return { ok = true, msg = ('%s est référent de %s.'):format(staff.name or 'Le membre', JOBS[jobKey].label), referents = referentsPayload(src, 'full') }
end)

lib.callback.register('prlf_staffdash:refRemove', function(src, jobKey, identifier)
    if not canManageRefs(src) then return { ok = false, msg = "Vous n'avez pas la permission." } end
    if not JOBS[jobKey] or type(identifier) ~= 'string' then return { ok = false, msg = 'Métier ou membre invalide.' } end
    local row = MySQL.single.await('SELECT `name` FROM `prlf_staff_referents` WHERE `job_key` = ? AND `identifier` = ?', { jobKey, identifier })
    if not row then return { ok = false, msg = "Ce membre n'est pas référent de ce métier." } end
    MySQL.update.await('DELETE FROM `prlf_staff_referents` WHERE `job_key` = ? AND `identifier` = ?', { jobKey, identifier })
    local by = GetPlayerName(src) or '?'
    sendLog('Référent retiré', ('**%s** n\'est plus référent de **%s %s**\nPar : %s'):format(row.name or identifier, JOBS[jobKey].emoji or '', JOBS[jobKey].label, by), 15548997)
    StaffdashPush('refs')
    return { ok = true, msg = ('%s n\'est plus référent de %s.'):format(row.name ~= '' and row.name or 'Le membre', JOBS[jobKey].label), referents = referentsPayload(src, 'full') }
end)

-- ====== Remontées ======
lib.callback.register('prlf_staffdash:refPost', function(src, jobKey, kind, text)
    local access = accessOf(src)
    if not access or not JOBS[jobKey] then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local identifier = identifierOf(src)
    local allowed = access == 'full' and canManageRefs(src)
    if not allowed then
        for _, k in ipairs(myJobs(identifier)) do if k == jobKey then allowed = true end end
    end
    if not allowed then return { ok = false, msg = "Vous n'êtes pas référent de ce métier." } end

    text = tostring(text or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if #text < 5 then return { ok = false, msg = 'La remontée est trop courte.' } end
    if #text > 1500 then text = text:sub(1, 1500) end
    local validType = false
    for _, t in ipairs(Ref.Types or {}) do if t.key == kind then validType = true end end
    if not validType then kind = 'info' end

    local name = GetPlayerName(src) or '?'
    MySQL.insert.await('INSERT INTO `prlf_staff_remontees` (`job_key`, `author_id`, `author_name`, `type`, `text`, `created_at`) VALUES (?, ?, ?, ?, ?, ?)',
        { jobKey, identifier, name, kind, text, os.time() })
    sendLog(('Remontée : %s %s'):format(JOBS[jobKey].emoji or '', JOBS[jobKey].label), ('**%s** (%s)\n%s'):format(name, kind, text), 15105570)

    -- prévient les gérants connectés
    for _, p in ipairs(GetPlayers()) do
        local id = tonumber(p)
        if id ~= src and canManageRefs(id) then
            PRLF_Core.NotifyPlayer(id, ('Nouvelle remontée sur ~b~%s~s~ par %s.'):format(JOBS[jobKey].label, name), 'Référents', 6000)
        end
    end
    StaffdashPush('refs')
    return { ok = true, msg = 'Remontée envoyée.', referents = referentsPayload(src, access) }
end)

lib.callback.register('prlf_staffdash:refStatus', function(src, id, status)
    if not canManageRefs(src) then return { ok = false, msg = "Vous n'avez pas la permission." } end
    status = status == 'done' and 'done' or 'open'
    local by = GetPlayerName(src) or '?'
    MySQL.update.await('UPDATE `prlf_staff_remontees` SET `status` = ?, `handled_by` = ?, `handled_at` = ? WHERE `id` = ?',
        { status, status == 'done' and by or nil, status == 'done' and os.time() or nil, tonumber(id) })
    StaffdashPush('refs')
    return { ok = true, msg = status == 'done' and 'Remontée marquée comme traitée.' or 'Remontée rouverte.', referents = referentsPayload(src, 'full') }
end)

-- =====================================================================
--  Discord de chaque métier (par WEBHOOK) : quand on appelle les membres d'un métier
--  (TAZE ou appel automatique), un message avec la mention du rôle part aussi sur le Discord du métier.
--  Le référent colle l'URL d'un webhook du salon voulu (Paramètres du salon > Intégrations > Webhooks).
-- =====================================================================
local function canEditJob(src, jobKey)
    if canManageRefs(src) then return true end
    if accessOf(src) == 'full' then return true end
    local identifier = identifierOf(src)
    for _, k in ipairs(myJobs(identifier or '')) do if k == jobKey then return true end end
    return false
end

local function validWebhook(url)
    return type(url) == 'string' and url:match('^https://[%w%.]*discord%.com/api/webhooks/%d+/[%w_%-]+$') ~= nil
        or (type(url) == 'string' and url:match('^https://[%w%.]*discordapp%.com/api/webhooks/%d+/[%w_%-]+$') ~= nil)
end

local function webhookPost(url, body)
    local p = promise.new()
    PerformHttpRequest(url .. '?wait=true', function(status, resp)
        local ok, data = pcall(json.decode, resp or '')
        p:resolve({ status, ok and data or nil })
    end, 'POST', json.encode(body), { ['Content-Type'] = 'application/json' })
    return table.unpack(Citizen.Await(p))
end

local function webhookError(status, data)
    local code = type(data) == 'table' and tonumber(data.code) or nil
    if status == 0 then return 'Discord ne répond pas' end
    if status == 404 or code == 10015 then return 'webhook introuvable (supprimé ? recrée-le et recolle l\'URL)' end
    if status == 401 or code == 50027 then return 'URL du webhook invalide' end
    if status == 429 then return 'trop de messages, réessaie dans un moment' end
    return ('erreur Discord %s%s'):format(tostring(status), code and (' (code ' .. code .. ')') or '')
end

local function callMessage(job, cfg, title, text, online)
    local role = tostring(cfg.role_id or '')
    local hasRole = role:match('^%d+$') ~= nil
    return {
        username = 'Parislife RP',
        content = hasRole and ('<@&%s>'):format(role) or nil,
        allowed_mentions = { roles = hasRole and { role } or {} },
        embeds = { {
            title = title,
            description = text,
            color = 15548997,
            fields = { { name = '👥 Joueurs en ville', value = tostring(online), inline = true } },
            footer = { text = 'Parislife RP · ' .. (job.label or '') },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        } },
    }
end

-- url vide = on garde le webhook déjà enregistré ; remove = true pour tout retirer
lib.callback.register('prlf_staffdash:refDiscordSave', function(src, jobKey, url, role, remove)
    if not JOBS[jobKey] or not canEditJob(src, jobKey) then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local by = GetPlayerName(src) or '?'
    if remove then
        MySQL.update.await('DELETE FROM `prlf_job_discord` WHERE `job_key` = ?', { jobKey })
        sendLog('Discord du métier', ('**%s %s** : webhook retiré\nPar : %s'):format(JOBS[jobKey].emoji or '', JOBS[jobKey].label, by), 15548997)
        StaffdashPush('refs')
        return { ok = true, msg = 'Discord du métier retiré.', referents = referentsPayload(src, accessOf(src)) }
    end
    url = tostring(url or ''):gsub('%s', '')
    role = tostring(role or ''):gsub('%D', '')
    local cur = MySQL.single.await('SELECT `webhook` FROM `prlf_job_discord` WHERE `job_key` = ?', { jobKey })
    if url == '' then url = cur and cur.webhook or '' end
    if url == '' then return { ok = false, msg = "Colle l'URL du webhook du salon." } end
    if not validWebhook(url) then return { ok = false, msg = "Ce n'est pas une URL de webhook Discord (https://discord.com/api/webhooks/…)." } end
    if role ~= '' and (#role < 17 or #role > 20) then return { ok = false, msg = 'ID du rôle invalide (17 à 20 chiffres).' } end
    MySQL.query.await('REPLACE INTO `prlf_job_discord` (`job_key`, `guild_id`, `channel_id`, `role_id`, `webhook`, `updated_by`, `updated_at`) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { jobKey, '', '', role, url, by, os.time() })
    sendLog('Discord du métier', ('**%s %s** : webhook enregistré, rôle %s\nPar : %s'):format(JOBS[jobKey].emoji or '', JOBS[jobKey].label,
        role ~= '' and role or '(aucun)', by), 3447003)
    StaffdashPush('refs')
    return { ok = true, msg = 'Discord du métier enregistré.', referents = referentsPayload(src, accessOf(src)) }
end)

lib.callback.register('prlf_staffdash:refDiscordTest', function(src, jobKey)
    if not JOBS[jobKey] or not canEditJob(src, jobKey) then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local cfg = MySQL.single.await('SELECT * FROM `prlf_job_discord` WHERE `job_key` = ?', { jobKey })
    if not cfg or (cfg.webhook or '') == '' then return { ok = false, msg = "Enregistre d'abord le webhook du Discord." } end
    local body = callMessage(JOBS[jobKey], cfg, '✅ Test : le Discord du métier est bien relié',
        ('Ce salon recevra les appels « on a besoin de vous » de **%s**.\nTest envoyé par %s.'):format(JOBS[jobKey].label, GetPlayerName(src) or '?'), #GetPlayers())
    local st, data = webhookPost(cfg.webhook, body)
    if st == 200 or st == 204 then return { ok = true, msg = 'Message de test envoyé sur le Discord du métier.' } end
    return { ok = false, msg = 'Échec : ' .. webhookError(st, data) }
end)

-- appelé par le module « retour » à chaque appel d'un métier (manuel ou automatique)
local lastDiscordCall = {}
PRLF_Core.JobDiscordCall = function(esxJob, label, text, auto)
    if not Config.JobDiscord then return end -- désactivé (config/staffdash.lua > JobDiscord)
    local key
    for k, job in pairs(JOBS) do
        for _, e in ipairs(job.esxJobs or {}) do if e == esxJob then key = k end end
    end
    if not key then return end
    if os.time() - (lastDiscordCall[key] or 0) < 15 * 60 then return end -- pas deux appels en 15 min (métiers regroupés)
    local cfg = MySQL.single.await('SELECT * FROM `prlf_job_discord` WHERE `job_key` = ?', { key })
    if not cfg or (cfg.webhook or '') == '' then return end
    lastDiscordCall[key] = os.time()
    local body = callMessage(JOBS[key], cfg, ('🚨 %s a besoin de vous !'):format(label or JOBS[key].label),
        auto and ("Personne de **%s** n'est en ville en ce moment… Les Parisiens ont besoin de vous : connectez-vous pour prendre votre service ! 💪"):format(label or JOBS[key].label)
        or tostring(text or ''), #GetPlayers())
    local st, data = webhookPost(cfg.webhook, body)
    if st ~= 200 and st ~= 204 then print(('[PRLF_Core:staffdash] Discord du métier %s : %s'):format(key, webhookError(st, data))) end
end

-- =====================================================================
--  Stats des métiers pour les référents : employés, en ligne, en service,
--  solde et chiffre d'affaires de la société (comme pour le farm).
--  Le chiffre d'affaires vient d'un relevé régulier du solde de chaque compte de société.
-- =====================================================================
local SOC_POLL_MIN = 5

local function societiesOf(job)
    local list = {}
    for _, name in ipairs(job.esxJobs or {}) do
        list[#list + 1] = { job = name, society = (job.societies and job.societies[name]) or ('society_' .. name) }
    end
    return list
end

local function sharedBalance(society)
    local p, done = promise.new(), false
    TriggerEvent('esx_addonaccount:getSharedAccount', society, function(account)
        if done then return end
        done = true
        p:resolve(account and math.floor(account.money or 0) or false)
    end)
    SetTimeout(3000, function() if not done then done = true; p:resolve(false) end end)
    return Citizen.Await(p) or nil
end

local lastSoc = {}
local function trackSociety(society)
    local money = sharedBalance(society)
    if not money then return nil end
    local last = lastSoc[society]
    lastSoc[society] = money
    if last ~= nil and last ~= money then
        local d = money - last
        MySQL.insert([[INSERT INTO `prlf_staff_society_hist` (`society`, `day`, `income`, `expense`, `balance`) VALUES (?, CURDATE(), ?, ?, ?)
            ON DUPLICATE KEY UPDATE `income` = `income` + VALUES(`income`), `expense` = `expense` + VALUES(`expense`), `balance` = VALUES(`balance`)]],
            { society, d > 0 and d or 0, d < 0 and -d or 0, money })
    end
    return money
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_staff_society_hist` (
            `society` VARCHAR(60) NOT NULL,
            `day`     DATE        NOT NULL,
            `income`  INT         NOT NULL DEFAULT 0,
            `expense` INT         NOT NULL DEFAULT 0,
            `balance` INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`society`, `day`)
        )
    ]])
    MySQL.update('DELETE FROM `prlf_staff_society_hist` WHERE `day` < (CURDATE() - INTERVAL 90 DAY)')
end)

CreateThread(function()
    Wait(15000)
    while true do
        local seen = {}
        for _, cat in ipairs(Ref.Categories or {}) do
            for _, job in ipairs(cat.jobs or {}) do
                for _, s in ipairs(societiesOf(job)) do
                    if not seen[s.society] then seen[s.society] = true; trackSociety(s.society) end
                end
            end
        end
        Wait(SOC_POLL_MIN * 60000)
    end
end)

local function isOnDuty(xPlayer, jobName)
    if xPlayer.job and xPlayer.job.onDuty ~= nil then return xPlayer.job.onDuty == true end -- ESX récent
    local st = Player(xPlayer.source).state
    if st and st.prlfFarmDuty then return st.prlfFarmDuty == jobName end           -- métiers de farm
    return nil                                                                    -- service non géré
end

lib.callback.register('prlf_staffdash:jobStats', function(src, jobKey)
    local access = accessOf(src)
    local job = JOBS[jobKey]
    if not access or not job then return nil end
    if access ~= 'full' then
        local ok = false
        for _, k in ipairs(myJobs(identifierOf(src))) do if k == jobKey then ok = true end end
        if not ok then return nil end
    end

    local socs = societiesOf(job)
    if #socs == 0 then return { linked = false } end

    local out = { linked = true, rows = {}, total = { employees = 0, online = 0, duty = 0, dutyKnown = false, balance = 0, income = 0, expense = 0 }, daily = {} }
    local socNames = {}
    for _, s in ipairs(socs) do
        local employees = MySQL.scalar.await('SELECT COUNT(*) FROM `users` WHERE `job` = ?', { s.job }) or 0
        local online, duty, dutyKnown = 0, 0, false
        for _, x in pairs(ESX.GetExtendedPlayers('job', s.job) or {}) do
            online = online + 1
            local d = isOnDuty(x, s.job)
            if d ~= nil then dutyKnown = true; if d then duty = duty + 1 end end
        end
        local balance = trackSociety(s.society)
        local h = MySQL.single.await([[SELECT COALESCE(SUM(`income`), 0) AS `i`, COALESCE(SUM(`expense`), 0) AS `e` FROM `prlf_staff_society_hist`
            WHERE `society` = ? AND `day` >= (CURDATE() - INTERVAL 6 DAY)]], { s.society }) or {}
        local label = MySQL.scalar.await('SELECT `label` FROM `jobs` WHERE `name` = ?', { s.job }) or s.job
        local row = { job = s.job, label = label, employees = tonumber(employees) or 0, online = online, duty = duty, dutyKnown = dutyKnown,
            balance = balance, income = tonumber(h.i) or 0, expense = tonumber(h.e) or 0 }
        out.rows[#out.rows + 1] = row
        local t = out.total
        t.employees, t.online, t.duty = t.employees + row.employees, t.online + online, t.duty + duty
        t.dutyKnown = t.dutyKnown or dutyKnown
        t.balance = t.balance + (balance or 0)
        t.income, t.expense = t.income + row.income, t.expense + row.expense
        socNames[#socNames + 1] = s.society
    end

    -- courbe 7 jours (toutes les sociétés du métier)
    local ph = {}
    for i = 1, #socNames do ph[i] = '?' end
    for _, r in ipairs(MySQL.query.await(([[SELECT DATE_FORMAT(`day`, '%%Y-%%m-%%d') AS `d`, SUM(`income`) AS `i`, SUM(`expense`) AS `e`
        FROM `prlf_staff_society_hist` WHERE `society` IN (%s) AND `day` >= (CURDATE() - INTERVAL 6 DAY) GROUP BY `d`]]):format(table.concat(ph, ',')), socNames) or {}) do
        out.daily[r.d] = { income = tonumber(r.i) or 0, expense = tonumber(r.e) or 0 }
    end
    out.now = os.time()
    return out
end)

-- ====== Absences (dashboard) ======
lib.callback.register('prlf_staffdash:absenceAdd', function(src, identifier, startStr, endStr, reason)
    if accessOf(src) ~= 'full' then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local ok, msg = await(function(done) exports['wolf-admin']:StaffDash_AddAbsence(src, identifier, startStr, endStr, reason, done) end)
    if ok == true then StaffdashPush('staff') end
    return { ok = ok == true, msg = msg or 'Aucune réponse de wolf-admin.' }
end)

lib.callback.register('prlf_staffdash:absenceRemove', function(src, id)
    if accessOf(src) ~= 'full' then return { ok = false, msg = "Vous n'avez pas la permission." } end
    local ok, msg = await(function(done) exports['wolf-admin']:StaffDash_RemoveAbsence(src, id, done) end)
    if ok == true then StaffdashPush('staff') end
    return { ok = ok == true, msg = msg or 'Aucune réponse de wolf-admin.' }
end)

-- =====================================================================
--  TAZE : rubrique « Joueurs » (toutes les données de chaque joueur)
-- =====================================================================
local hasCol, colCache = nil, {}
hasCol = function(tbl, col)
    local key = tbl .. '.' .. col
    if colCache[key] == nil then
        local n = MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?]], { tbl, col })
        colCache[key] = tonumber(n) == 1
    end
    return colCache[key]
end
local function hasTable(tbl)
    local key = tbl .. '.*'
    if colCache[key] == nil then
        local n = MySQL.scalar.await([[SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?]], { tbl })
        colCache[key] = tonumber(n) == 1
    end
    return colCache[key]
end

-- libellés des métiers / grades (mis en cache 5 min)
local labels, labelsAt = nil, 0
local function jobLabels()
    if labels and os.time() - labelsAt < 300 then return labels end
    labels = { jobs = {}, grades = {}, jobs2 = {}, grades2 = {} }
    for _, r in ipairs(MySQL.query.await('SELECT `name`, `label` FROM `jobs`') or {}) do labels.jobs[r.name] = r.label end
    for _, r in ipairs(MySQL.query.await('SELECT `job_name`, `grade`, `label` FROM `job_grades`') or {}) do labels.grades[r.job_name .. ':' .. r.grade] = r.label end
    if hasTable('jobs2') then
        for _, r in ipairs(MySQL.query.await('SELECT `name`, `label` FROM `jobs2`') or {}) do labels.jobs2[r.name] = r.label end
    end
    if hasTable('job2_grades') then
        for _, r in ipairs(MySQL.query.await('SELECT `job2_name`, `grade`, `label` FROM `job2_grades`') or {}) do labels.grades2[r.job2_name .. ':' .. r.grade] = r.label end
    end
    labelsAt = os.time()
    return labels
end

local function accountsOf(raw)
    local ok, acc = pcall(json.decode, raw or '{}')
    acc = ok and type(acc) == 'table' and acc or {}
    return tonumber(acc.bank) or 0, tonumber(acc.money) or 0, tonumber(acc.black_money) or 0
end

local function playerRow(r, L)
    local bank, cash, dirty = accountsOf(r.accounts)
    local x = PRLF_Core.IsOnline(r.identifier) and ESX.GetPlayerFromIdentifier(r.identifier)
    if x then -- en ligne : argent en direct
        local a = x.getAccount('bank'); bank = a and a.money or bank
        local m = x.getAccount('money'); cash = m and m.money or cash
        local d = x.getAccount('black_money'); dirty = d and d.money or dirty
    end
    return {
        identifier = r.identifier,
        rpName = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
        pseudo = r.pseudo,
        online = x ~= nil, serverId = x and x.source or nil,
        job = r.job and { label = L.jobs[r.job] or r.job, grade = L.grades[(r.job or '') .. ':' .. tostring(r.job_grade)] or tostring(r.job_grade) } or nil,
        job2 = r.job2 and r.job2 ~= '' and { label = L.jobs2[r.job2] or r.job2, grade = L.grades2[r.job2 .. ':' .. tostring(r.job2_grade)] or tostring(r.job2_grade) } or nil,
        bank = bank, cash = cash, dirty = dirty,
        firstSeen = tonumber(r.first_seen) or 0, lastSeen = x and os.time() or (tonumber(r.last_seen) or 0),
        playMin = tonumber(r.play_min) or 0,
        discordId = r.discord_id, optout = tonumber(r.dm_optout) == 1,
    }
end

lib.callback.register('prlf_staffdash:players', function(src, q)
    if accessOf(src) ~= 'full' then return nil end
    q = type(q) == 'table' and q or {}
    local search = tostring(q.search or ''):sub(1, 60)
    local page = math.max(0, math.floor(tonumber(q.page) or 0))
    local per = 40
    -- tri par colonne : clé + sens (asc = croissant)
    local COLS = {
        recent = 'COALESCE(a.`last_seen`, 0)',
        new    = 'COALESCE(a.`first_seen`, 0)',
        play   = 'COALESCE(a.`play_min`, 0)',
        bank   = "CAST(JSON_UNQUOTE(JSON_EXTRACT(u.`accounts`, '$.bank')) AS SIGNED)",
        cash   = "CAST(JSON_UNQUOTE(JSON_EXTRACT(u.`accounts`, '$.money')) AS SIGNED)",
        name   = "CONCAT(COALESCE(u.`firstname`, ''), ' ', COALESCE(u.`lastname`, ''))",
        job    = 'u.`job`',
        job2   = hasCol('users', 'job2') and 'u.`job2`' or 'u.`job`',
    }
    local key = COLS[q.sort] and q.sort or 'recent'
    local dir = q.asc == true and 'ASC' or 'DESC'
    local order = COLS[key] .. ' ' .. dir .. ', u.`identifier` ASC'
    local job2 = hasCol('users', 'job2') and ', u.`job2`, u.`job2_grade`' or ''
    local conds, params = {}, {}
    if search ~= '' then
        local like = '%' .. search:gsub('[%%_]', '') .. '%'
        conds[#conds + 1] = [[(CONCAT(COALESCE(u.`firstname`, ''), ' ', COALESCE(u.`lastname`, '')) LIKE ? OR a.`name` LIKE ?
            OR u.`identifier` LIKE ? OR a.`discord_id` LIKE ?)]]
        for _ = 1, 4 do params[#params + 1] = like end
    end
    -- « En ligne » : seulement les joueurs connectés en ce moment
    if q.online == true or q.sort == 'online' then
        local ids = {}
        for _, x in ipairs(PRLF_Core.Online()) do ids[#ids + 1] = x.identifier end
        if #ids == 0 then return { total = 0, page = 0, per = per, players = {}, now = os.time(), online = #GetPlayers() } end
        local ph = {}
        for i, id in ipairs(ids) do ph[i] = '?'; params[#params + 1] = id end
        conds[#conds + 1] = ('u.`identifier` IN (%s)'):format(table.concat(ph, ','))
    end
    local where = #conds > 0 and ('WHERE ' .. table.concat(conds, ' AND ')) or ''
    local total = MySQL.scalar.await(('SELECT COUNT(*) FROM `users` u LEFT JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier` %s'):format(where), params) or 0
    local p2 = {}
    for _, v in ipairs(params) do p2[#p2 + 1] = v end
    p2[#p2 + 1] = per; p2[#p2 + 1] = page * per
    local rows = MySQL.query.await(([[SELECT u.`identifier`, u.`firstname`, u.`lastname`, u.`job`, u.`job_grade`%s, u.`accounts`,
            a.`name` AS `pseudo`, a.`first_seen`, a.`last_seen`, a.`play_min`, a.`discord_id`, a.`dm_optout`
        FROM `users` u LEFT JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier`
        %s ORDER BY %s LIMIT ? OFFSET ?]]):format(job2, where, order), p2) or {}
    local L = jobLabels()
    local list = {}
    for _, r in ipairs(rows) do list[#list + 1] = playerRow(r, L) end
    return { total = tonumber(total) or 0, page = page, per = per, players = list, now = os.time(),
        online = #GetPlayers() }
end)

lib.callback.register('prlf_staffdash:playerDetail', function(src, identifier)
    if accessOf(src) ~= 'full' or type(identifier) ~= 'string' then return nil end
    local cols = { 'identifier', 'firstname', 'lastname', 'job', 'job_grade', 'accounts' }
    for _, c in ipairs({ 'job2', 'job2_grade', 'dateofbirth', 'sex', 'height', 'group', 'phone_number' }) do
        if hasCol('users', c) then cols[#cols + 1] = c end
    end
    local sel = {}
    for _, c in ipairs(cols) do sel[#sel + 1] = 'u.`' .. c .. '`' end
    local r = MySQL.single.await(([[SELECT %s, a.`name` AS `pseudo`, a.`first_seen`, a.`last_seen`, a.`play_min`, a.`discord_id`,
            a.`dm_optout`, a.`last_bonus`, a.`milestone_hours`, a.`newbie_bonus`
        FROM `users` u LEFT JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier` WHERE u.`identifier` = ?]]):format(table.concat(sel, ', ')),
        { identifier })
    if not r then return nil end
    local out = playerRow(r, jobLabels())
    out.dateofbirth, out.sex, out.height, out.phone = r.dateofbirth, r.sex, r.height, r.phone_number
    out.lastBonus, out.milestone, out.newbieBonus = tonumber(r.last_bonus) or 0, tonumber(r.milestone_hours) or 0, tonumber(r.newbie_bonus) == 1

    if hasTable('wolfadmin_players') then
        local w = MySQL.single.await([[SELECT `name`, `group_name`, UNIX_TIMESTAMP(`first_connection`) AS `fc`, UNIX_TIMESTAMP(`last_connection`) AS `lc`
            FROM `wolfadmin_players` WHERE `identifier` = ?]], { identifier })
        if w then
            out.group = w.group_name
            out.wolfName = w.name
            if (out.firstSeen or 0) == 0 then out.firstSeen = tonumber(w.fc) or 0 end
            if (out.lastSeen or 0) == 0 then out.lastSeen = tonumber(w.lc) or 0 end
        end
    end
    if hasTable('wolfadmin_logs') then
        out.sanctions = MySQL.query.await([[SELECT `type`, `admin`, UNIX_TIMESTAMP(`date`) AS `ts`, `content` FROM `wolfadmin_logs`
            WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 25]], { identifier }) or {}
    end
    out.messages = MySQL.query.await('SELECT `kind`, `sent_at` FROM `prlf_dm_log` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT 25', { identifier }) or {}
    if hasTable('owned_vehicles') then
        out.vehicles = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `owned_vehicles` WHERE `owner` = ?', { identifier })) or 0
    end
    if hasTable('billing') then
        local b = MySQL.single.await('SELECT COUNT(*) AS `n`, COALESCE(SUM(`amount`), 0) AS `t` FROM `billing` WHERE `identifier` = ?', { identifier })
        out.bills = b and { count = tonumber(b.n) or 0, total = tonumber(b.t) or 0 } or nil
    end
    out.now = os.time()
    return out
end)

-- =====================================================================
--  TAZE : rubrique « Analyse » (messages envoyés, efficacité, joueurs)
-- =====================================================================
lib.callback.register('prlf_staffdash:analysis', function(src)
    if accessOf(src) ~= 'full' then return nil end
    local now, DAY = os.time(), 86400
    local out = { now = now }

    -- messages privés : par jour (14 j), par type (30 j), désinscriptions
    out.daily = MySQL.query.await([[SELECT DATE_FORMAT(`day`, '%Y-%m-%d') AS `d`, `sent`, `failed` FROM `prlf_retour_daily`
        WHERE `day` >= (CURDATE() - INTERVAL 13 DAY) ORDER BY `day`]]) or {}
    out.kinds = MySQL.query.await([[SELECT l.`kind`, COUNT(*) AS `sent`,
            SUM(CASE WHEN a.`last_seen` > l.`sent_at` THEN 1 ELSE 0 END) AS `returned`
        FROM `prlf_dm_log` l LEFT JOIN `prlf_player_activity` a ON a.`identifier` = l.`identifier`
        WHERE l.`sent_at` >= ? GROUP BY l.`kind`]], { now - 30 * DAY }) or {}
    out.totalSent = tonumber(MySQL.scalar.await('SELECT COALESCE(SUM(`sent`), 0) FROM `prlf_retour_daily`')) or 0
    out.totalFailed = tonumber(MySQL.scalar.await('SELECT COALESCE(SUM(`failed`), 0) FROM `prlf_retour_daily`')) or 0
    out.today = tonumber(MySQL.scalar.await('SELECT `sent` FROM `prlf_retour_daily` WHERE `day` = CURDATE()')) or 0
    out.optouts = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `dm_optout` = 1')) or 0
    out.withDiscord = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `discord_id` IS NOT NULL')) or 0
    out.recent = MySQL.query.await([[SELECT l.`kind`, l.`sent_at`, a.`name` FROM `prlf_dm_log` l
        LEFT JOIN `prlf_player_activity` a ON a.`identifier` = l.`identifier` ORDER BY l.`id` DESC LIMIT 30]]) or {}
    out.queue = PRLF_Core.RetourStatus and PRLF_Core.RetourStatus() or nil
    out.maxPerDay = ConfigRetour and ConfigRetour.Limits and ConfigRetour.Limits.MaxPerDay or 300

    -- bonus versés
    out.bonus30 = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `last_bonus` >= ?', { now - 30 * DAY })) or 0
    out.newbieBonus = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `newbie_bonus` = 1')) or 0

    -- joueurs : actifs, nouveaux, rétention
    out.players = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `users`')) or 0
    out.online = #GetPlayers()
    out.active1 = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `last_seen` >= ?', { now - DAY })) or 0
    out.active7 = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `last_seen` >= ?', { now - 7 * DAY })) or 0
    out.active30 = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM `prlf_player_activity` WHERE `last_seen` >= ?', { now - 30 * DAY })) or 0
    out.newDaily = MySQL.query.await([[SELECT DATE_FORMAT(FROM_UNIXTIME(`first_seen`), '%Y-%m-%d') AS `d`, COUNT(*) AS `n`
        FROM `prlf_player_activity` WHERE `first_seen` >= ? GROUP BY `d` ORDER BY `d`]], { now - 14 * DAY }) or {}
    local function ratio(minAge, gap)
        local r = MySQL.single.await([[SELECT COUNT(*) AS `n`, SUM(CASE WHEN `last_seen` - `first_seen` >= ? THEN 1 ELSE 0 END) AS `ok`
            FROM `prlf_player_activity` WHERE `first_seen` >= ? AND `first_seen` <= ?]], { gap, now - 30 * DAY, now - minAge })
        return { total = tonumber(r and r.n) or 0, back = tonumber(r and r.ok) or 0 }
    end
    out.retentionD1 = ratio(DAY, 20 * 3600)       -- revenus après leur 1er jour
    out.retentionD7 = ratio(7 * DAY, 7 * DAY)     -- encore là une semaine après
    out.avgPlay = tonumber(MySQL.scalar.await('SELECT COALESCE(AVG(`play_min`), 0) FROM `prlf_player_activity` WHERE `last_seen` >= ?', { now - 30 * DAY })) or 0
    -- ParislifeRP : durée de la 1re session des nouveaux (30 derniers jours)
    local okFs, fs = pcall(MySQL.single.await, [[SELECT COUNT(*) AS `n`,
        SUM(`first_session_min` < 5) AS `a`, SUM(`first_session_min` >= 5 AND `first_session_min` < 15) AS `b`,
        SUM(`first_session_min` >= 15 AND `first_session_min` < 30) AS `c`, SUM(`first_session_min` >= 30 AND `first_session_min` < 60) AS `d`,
        SUM(`first_session_min` >= 60) AS `e`,
        SUM(`first_session_min` < 5 AND `last_seen` - `first_seen` >= 72000) AS `ab`, SUM(`first_session_min` >= 5 AND `first_session_min` < 15 AND `last_seen` - `first_seen` >= 72000) AS `bb`,
        SUM(`first_session_min` >= 15 AND `first_session_min` < 30 AND `last_seen` - `first_seen` >= 72000) AS `cb`, SUM(`first_session_min` >= 30 AND `first_session_min` < 60 AND `last_seen` - `first_seen` >= 72000) AS `db`,
        SUM(`first_session_min` >= 60 AND `last_seen` - `first_seen` >= 72000) AS `eb`
        FROM `prlf_player_activity` WHERE `first_session_min` IS NOT NULL AND `first_seen` >= ?]], { now - 30 * DAY })
    if okFs and fs then
        local n = function(k) return tonumber(fs[k]) or 0 end
        out.firstSession = { total = n('n'), buckets = {
            { label = 'Moins de 5 min', n = n('a'), back = n('ab') }, { label = '5 à 15 min', n = n('b'), back = n('bb') },
            { label = '15 à 30 min', n = n('c'), back = n('cb') }, { label = '30 min à 1 h', n = n('d'), back = n('db') },
            { label = 'Plus d\'1 h', n = n('e'), back = n('eb') } } }
    end
    -- « Pourquoi tu ne viens plus ? » (module retour)
    if PRLF_Core.FeedbackStats then
        local ok, fb = pcall(PRLF_Core.FeedbackStats, 'absent')
        if ok then out.feedback = fb end
        local ok2, fbn = pcall(PRLF_Core.FeedbackStats, 'newbie')
        if ok2 then out.feedbackNew = fbn end
    end
    return out
end)

-- =====================================================================
--  TAZE > Analyse > Métiers : tous les métiers (et jobs 2) avec leurs joueurs
-- =====================================================================
lib.callback.register('prlf_staffdash:jobsOverview', function(src)
    if accessOf(src) ~= 'full' then return nil end
    local now = os.time()
    local L = jobLabels()

    local function overview(jobCol, gradeCol, jobsTbl, gradeKey)
        if not hasCol('users', jobCol) then return nil end
        local list, index = {}, {}
        local function entry(name)
            if not name or name == '' then return nil end
            if not index[name] then
                local e = { name = name, label = (gradeKey == 'grades2' and L.jobs2[name] or L.jobs[name]) or name,
                    players = 0, active7 = 0, online = 0, duty = 0, grades = {}, society = nil }
                index[name] = e
                list[#list + 1] = e
            end
            return index[name]
        end
        -- tous les métiers déclarés, même vides
        if hasTable(jobsTbl) then
            for _, r in ipairs(MySQL.query.await(('SELECT `name` FROM `%s`'):format(jobsTbl)) or {}) do entry(r.name) end
        end
        -- joueurs par métier et par grade
        for _, r in ipairs(MySQL.query.await(('SELECT `%s` AS `j`, `%s` AS `g`, COUNT(*) AS `n` FROM `users` GROUP BY `%s`, `%s`')
            :format(jobCol, gradeCol, jobCol, gradeCol)) or {}) do
            local e = entry(r.j)
            if e then
                local n = tonumber(r.n) or 0
                e.players = e.players + n
                e.grades[#e.grades + 1] = { grade = tonumber(r.g) or 0, label = L[gradeKey][r.j .. ':' .. tostring(r.g)] or tostring(r.g), count = n }
            end
        end
        -- actifs sur 7 jours
        for _, r in ipairs(MySQL.query.await(([[SELECT u.`%s` AS `j`, COUNT(*) AS `n` FROM `users` u
            JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier` WHERE a.`last_seen` >= ? GROUP BY u.`%s`]]):format(jobCol, jobCol),
            { now - 7 * 86400 }) or {}) do
            local e = index[r.j]
            if e then e.active7 = tonumber(r.n) or 0 end
        end
        return list, index
    end

    local jobs, jobIndex = overview('job', 'job_grade', 'jobs', 'grades')
    local jobs2, job2Index = nil, nil
    if hasCol('users', 'job2') and hasCol('users', 'job2_grade') then
        jobs2, job2Index = overview('job2', 'job2_grade', 'jobs2', 'grades2')
    end

    -- en ligne / en service (en direct)
    for _, x in ipairs(PRLF_Core.Online()) do
        local e = x.job and jobIndex and jobIndex[x.job.name]
        if e then
            e.online = e.online + 1
            if x.job.onDuty == true or (Player(x.source).state.prlfFarmDuty == x.job.name) then e.duty = e.duty + 1 end
        end
        local e2 = x.job2 and job2Index and job2Index[x.job2.name]
        if e2 then e2.online = e2.online + 1 end
    end

    -- solde des sociétés (comptes « society_<métier> »)
    if hasTable('addon_account_data') then
        for _, r in ipairs(MySQL.query.await([[SELECT `account_name`, `money` FROM `addon_account_data`
            WHERE `account_name` LIKE 'society\_%' AND (`owner` IS NULL OR `owner` = '')]]) or {}) do
            local name = tostring(r.account_name):gsub('^society_', '')
            if jobIndex and jobIndex[name] then jobIndex[name].society = tonumber(r.money) or 0 end
            if job2Index and job2Index[name] then job2Index[name].society = tonumber(r.money) or 0 end
        end
    end

    return { now = now, jobs = jobs or {}, jobs2 = jobs2, online = #GetPlayers() }
end)

-- =====================================================================
--  TAZE > Analyse > Zone AFK (données de la ressource prlf_afk)
-- =====================================================================
lib.callback.register('prlf_staffdash:afk', function(src)
    if accessOf(src) ~= 'full' then return nil end
    -- zone AFK : addon de PRLF_discordRPC (ou l'ancienne ressource prlf_afk)
    local ok, data
    if GetResourceState('PRLF_discordRPC') == 'started' then
        ok, data = pcall(function() return exports['PRLF_discordRPC']:GetAfkOverview() end)
    end
    if (not ok or type(data) ~= 'table') and GetResourceState('prlf_afk') == 'started' then
        ok, data = pcall(function() return exports['prlf_afk']:GetOverview() end)
    end
    if not ok and data == nil then return { missing = true } end
    if not ok or type(data) ~= 'table' then return { error = true } end
    return data
end)

-- =====================================================================
--  TAZE > Analyse > Véhicules (module vehusage de PRLF_Core)
--  Modèles jamais conduits / pas conduits depuis X jours, pour savoir quoi supprimer.
-- =====================================================================
lib.callback.register('prlf_staffdash:vehicles', function(src)
    if accessOf(src) ~= 'full' then return nil end
    local ok, data = pcall(function() return exports[GetCurrentResourceName()]:VehUsageReport() end)
    if not ok or type(data) ~= 'table' then return { error = true } end
    return data
end)

-- Supprimer un véhicule : déplace stream/<dossier> et data/<dossier> dans PRLF_Core/data/vehicules_supprimes
lib.callback.register('prlf_staffdash:vehicleDelete', function(src, d)
    if accessOf(src) ~= 'full' or type(d) ~= 'table' then return nil end
    local ok, res = pcall(function() return exports[GetCurrentResourceName()]:VehUsageDelete(tostring(d.res), tostring(d.folder), GetPlayerName(src)) end)
    return ok and res or { error = tostring(res) }
end)

-- Restaurer un véhicule supprimé
lib.callback.register('prlf_staffdash:vehicleRestore', function(src, d)
    if accessOf(src) ~= 'full' or type(d) ~= 'table' then return nil end
    local ok, res = pcall(function() return exports[GetCurrentResourceName()]:VehUsageRestore(tostring(d.id), GetPlayerName(src)) end)
    return ok and res or { error = tostring(res) }
end)

-- =====================================================================
--  TAZE : « 📩 Appeler les absents » d'un métier (messages privés Discord, module « retour »)
-- =====================================================================
lib.callback.register('prlf_staffdash:jobCallPreview', function(src, d)
    if accessOf(src) ~= 'full' or type(d) ~= 'table' or type(d.job) ~= 'string' then return nil end
    if not PRLF_Core.JobCallPreview then return { error = 'retour' } end
    local ok, res = pcall(PRLF_Core.JobCallPreview, d.job, d.second == true)
    return ok and res or { error = tostring(res) }
end)

lib.callback.register('prlf_staffdash:jobCallSend', function(src, d)
    if accessOf(src) ~= 'full' or type(d) ~= 'table' or type(d.job) ~= 'string' then return nil end
    if not PRLF_Core.JobCallSend then return { error = 'retour' } end
    local ok, res = pcall(PRLF_Core.JobCallSend, d.job, d.second == true, d.text, GetPlayerName(src))
    StaffdashPush('dm')
    return ok and res or { error = tostring(res) }
end)

-- TAZE > Analyse : détail des messages privés (à qui, envoyé ou non, raison)
lib.callback.register('prlf_staffdash:dmLog', function(src, filter)
    if accessOf(src) ~= 'full' then return nil end
    if not PRLF_Core.DmAttempts then return { error = 'retour' } end
    local ok, rows = pcall(PRLF_Core.DmAttempts, filter)
    return ok and { rows = rows } or { error = tostring(rows) }
end)

-- TAZE > Analyse : prochains messages privés (file d'attente)
lib.callback.register('prlf_staffdash:dmQueue', function(src)
    if accessOf(src) ~= 'full' then return nil end
    if not PRLF_Core.RetourQueue then return { error = 'retour' } end
    local ok, res = pcall(PRLF_Core.RetourQueue)
    return ok and res or { error = tostring(res) }
end)


-- =====================================================================
--  Rapport des métiers sur Discord (chaque soir à 21 h, salon du staff)
--  Pour chaque métier de l'onglet Référents : employés, connectés, en service.
--  Un métier sans aucun employé connecté est « fermé » : depuis combien de temps.
--  « Ouvert » = au moins un employé connecté (relevé chaque minute).
-- =====================================================================
local JR = ((ConfigStaffdashServer or {}).JobsReport) or {}

MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `prlf_job_open` (
            `job_key`   VARCHAR(50) NOT NULL,
            `last_open` INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`job_key`)
        ) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end)

-- métiers suivis (catégories de l'onglet Référents) : key -> { label, emoji, esx = { job = true } }
local function reportUnits()
    local units = {}
    for _, cat in ipairs(Ref.Categories or {}) do
        local list = {}
        for _, job in ipairs(cat.jobs or {}) do
            local esx = {}
            for _, j in ipairs(job.esxJobs or {}) do esx[j] = true end
            if next(esx) then list[#list + 1] = { key = job.key, label = job.label, emoji = job.emoji or '', esx = esx } end
        end
        if #list > 0 then units[#units + 1] = { label = cat.label, jobs = list } end
    end
    return units
end

-- employés connectés / en service, en direct
local function liveCounts()
    local online, duty = {}, {}
    for _, x in ipairs(PRLF_Core.Online()) do
        local j = x.job and x.job.name
        if j then
            online[j] = (online[j] or 0) + 1
            if x.job.onDuty == true or (Player(x.source).state.prlfFarmDuty == j) then duty[j] = (duty[j] or 0) + 1 end
        end
    end
    return online, duty
end

-- relevé chaque minute : dernière fois qu'un métier avait quelqu'un de connecté
CreateThread(function()
    Wait(30000)
    while true do
        local online = liveCounts()
        local now, keys = os.time(), {}
        for _, cat in ipairs(reportUnits()) do
            for _, u in ipairs(cat.jobs) do
                for j in pairs(u.esx) do
                    if (online[j] or 0) > 0 then keys[#keys + 1] = u.key break end
                end
            end
        end
        for _, k in ipairs(keys) do
            MySQL.insert('INSERT INTO `prlf_job_open` (`job_key`, `last_open`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `last_open` = VALUES(`last_open`)', { k, now })
        end
        Wait(60000)
    end
end)

local function durationText(sec)
    sec = math.max(0, math.floor(sec))
    local d, h, m = sec // 86400, (sec % 86400) // 3600, (sec % 3600) // 60
    if d > 0 then return ('%d j %d h'):format(d, h) end
    if h > 0 then return ('%d h %02d'):format(h, m) end
    return ('%d min'):format(math.max(1, m))
end

local REPORT_STATS = {} -- chiffres repris dans la conclusion

local function buildJobsReport()
    local now = os.time()
    local online, duty = liveCounts()
    local units = reportUnits()

    -- employés par métier ESX (table users)
    local employees = {}
    for _, r in ipairs(MySQL.query.await('SELECT `job`, COUNT(*) AS `n` FROM `users` GROUP BY `job`') or {}) do
        employees[r.job] = tonumber(r.n) or 0
    end
    -- dernière ouverture relevée
    local lastOpen = {}
    for _, r in ipairs(MySQL.query.await('SELECT `job_key`, `last_open` FROM `prlf_job_open`') or {}) do
        lastOpen[r.job_key] = tonumber(r.last_open) or 0
    end
    -- secours : dernière connexion d'un employé (si le relevé ne connaît pas encore le métier)
    local lastSeenJob = {}
    if hasTable('prlf_player_activity') then
        local okQ, rows = pcall(MySQL.query.await, [[SELECT u.`job` AS `j`, MAX(a.`last_seen`) AS `t` FROM `users` u
            JOIN `prlf_player_activity` a ON a.`identifier` = u.`identifier` GROUP BY u.`job`]])
        for _, r in ipairs(okQ and rows or {}) do
            lastSeenJob[r.j] = tonumber(r.t) or 0
        end
    end

    local fields, openN, totalN, closedList = {}, 0, 0, {}
    for _, cat in ipairs(units) do
        local lines = {}
        for _, u in ipairs(cat.jobs) do
            local emp, on, sv, seen = 0, 0, 0, 0
            for j in pairs(u.esx) do
                emp, on, sv = emp + (employees[j] or 0), on + (online[j] or 0), sv + (duty[j] or 0)
                seen = math.max(seen, lastSeenJob[j] or 0)
            end
            totalN = totalN + 1
            if on > 0 then
                openN = openN + 1
                lines[#lines + 1] = ('🟢 %s **%s** — **%d** connecté%s%s · %d employé%s'):format(u.emoji, u.label,
                    on, on > 1 and 's' or '', sv > 0 and (' (' .. sv .. ' en service)') or '', emp, emp > 1 and 's' or '')
            else
                local last = math.max(lastOpen[u.key] or 0, seen)
                local since = last > 0 and ('fermé depuis **' .. durationText(now - last) .. '**') or 'fermé (jamais vu ouvert)'
                lines[#lines + 1] = ('🔴 %s **%s** — %s · %d employé%s'):format(u.emoji, u.label, since, emp, emp > 1 and 's' or '')
                closedList[#closedList + 1] = { label = u.label, emoji = u.emoji, last = last }
            end
        end
        -- un champ Discord fait 1024 caractères maximum : on coupe si besoin
        local chunk, part = '', 1
        for _, l in ipairs(lines) do
            if #chunk + #l + 1 > 1000 then
                fields[#fields + 1] = { name = part == 1 and cat.label or (cat.label .. ' (suite)'), value = chunk, inline = false }
                chunk, part = '', part + 1
            end
            chunk = chunk == '' and l or (chunk .. '\n' .. l)
        end
        if chunk ~= '' then fields[#fields + 1] = { name = part == 1 and cat.label or (cat.label .. ' (suite)'), value = chunk, inline = false } end
    end

    -- fermés depuis le plus longtemps
    table.sort(closedList, function(a, b) return a.last < b.last end)
    if #closedList > 0 then
        local top = {}
        for i = 1, math.min(5, #closedList) do
            local c = closedList[i]
            top[#top + 1] = ('%s %s — %s'):format(c.emoji, c.label, c.last > 0 and durationText(now - c.last) or 'jamais vu ouvert')
        end
        fields[#fields + 1] = { name = '⏳ Fermés depuis le plus longtemps', value = table.concat(top, '\n'), inline = false }
    end

    REPORT_STATS.jobs = { open = openN, total = totalN, closed = closedList, now = now }
    return {
        title = ('📊 Rapport des métiers — %s'):format(os.date('%d/%m/%Y à %Hh%M')),
        description = ('**%d / %d** métiers ouverts · **%d** joueurs connectés sur le serveur'):format(openN, totalN, #GetPlayers()),
        color = 1056099, -- bleu Parislife
        fields = fields,
        footer = { text = 'Parislife RP · TAZE · ouvert = au moins un employé connecté' },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }
end

-- embed du staff : membres, temps de jeu (aujourd'hui / semaine), dernière connexion
local function buildStaffReport()
    if GetResourceState('wolf-admin') ~= 'started' then return nil end
    local data = await(function(done) exports['wolf-admin']:StaffDash_GetData(1, done) end)
    if not data or not data.members then return nil end
    local now = os.time()
    local M = data.members
    table.sort(M, function(a, b)
        if a.online ~= b.online then return a.online end
        if (a.rankOrder or 0) ~= (b.rankOrder or 0) then return (a.rankOrder or 0) > (b.rankOrder or 0) end
        return (a.lastConnection or 0) > (b.lastConnection or 0)
    end)

    local function who(m)
        -- une mention dans un embed s'affiche cliquable mais ne notifie personne
        return m.discordId and ('<@' .. m.discordId .. '>') or ('**' .. (m.name or 'Inconnu') .. '**')
    end
    local function hm(min) min = math.floor(min or 0); return min < 60 and (min .. ' min') or ('%d h %02d'):format(min // 60, min % 60) end

    local byRank, onlineN = {}, 0
    local onLines, offLines = {}, {}
    for _, m in ipairs(M) do
        byRank[m.rank or '?'] = (byRank[m.rank or '?'] or 0) + 1
        local week = m.week and m.week.playMin or 0
        local abs = m.absence and ' · 🏖️ absent' or ''
        if m.online then
            onlineN = onlineN + 1
            onLines[#onLines + 1] = ('🟢 %s · %s — aujourd’hui **%s** · semaine %s%s'):format(who(m), m.rank or '?', hm(m.playMin), hm(week), abs)
        else
            local last = tonumber(m.lastConnection) or 0
            local since = last > 0 and ('pas connecté depuis **' .. durationText(now - last) .. '**') or 'jamais connecté'
            offLines[#offLines + 1] = ('⚪ %s · %s — %s · aujourd’hui %s · semaine %s%s'):format(who(m), m.rank or '?', since, hm(m.playMin), hm(week), abs)
        end
    end

    local fields = {}
    local function addField(name, lines)
        local chunk, part = '', 1
        for _, l in ipairs(lines) do
            if #chunk + #l + 1 > 1000 then
                fields[#fields + 1] = { name = part == 1 and name or (name .. ' (suite)'), value = chunk }
                chunk, part = '', part + 1
            end
            chunk = chunk == '' and l or (chunk .. '\n' .. l)
        end
        if chunk ~= '' then fields[#fields + 1] = { name = part == 1 and name or (name .. ' (suite)'), value = chunk } end
    end
    addField(('🟢 Connectés (%d)'):format(onlineN), onLines)
    addField(('⚪ Pas connectés (%d)'):format(#M - onlineN), offLines)

    -- effectif par rang, du plus haut au plus bas
    local rankLines = {}
    local R = data.ranks or {}
    table.sort(R, function(a, b) return (a.order or 0) > (b.order or 0) end)
    for _, r in ipairs(R) do
        local n = byRank[r.label]
        if n then rankLines[#rankLines + 1] = ('%s : **%d**'):format(r.label, n) end
    end

    local top, inactive, absent, todayTotal = nil, 0, 0, 0
    for _, m in ipairs(M) do
        todayTotal = todayTotal + (m.playMin or 0)
        if (m.playMin or 0) > 0 and (not top or m.playMin > top.playMin) then top = m end
        if m.absence then absent = absent + 1
        elseif not m.online and (now - (tonumber(m.lastConnection) or 0)) > 7 * 86400 then inactive = inactive + 1 end
    end
    REPORT_STATS.staff = { total = #M, online = onlineN, waiting = data.reportsWaiting or 0, top = top and who(top),
        topMin = top and top.playMin or 0, inactive = inactive, absent = absent, todayMin = todayTotal }
    return {
        title = '🛡️ Staff — ' .. os.date('%d/%m/%Y'),
        description = ('**%d** membres du staff · **%d** connectés · %d report(s) en attente\n%s'):format(#M, onlineN,
            data.reportsWaiting or 0, table.concat(rankLines, ' · ')),
        color = 1056099,
        fields = fields,
        footer = { text = 'Parislife RP · TAZE · temps de jeu : aujourd’hui / semaine en cours' },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }
end

-- conclusion : quelques phrases simples à partir des chiffres du jour
local function buildConclusion()
    local J, S = REPORT_STATS.jobs, REPORT_STATS.staff
    local lines = {}
    if J then
        local long = {}
        for _, c in ipairs(J.closed or {}) do
            if c.last == 0 or J.now - c.last > 2 * 86400 then long[#long + 1] = c.emoji .. ' ' .. c.label end
        end
        local ratio = J.total > 0 and J.open / J.total or 0
        if ratio >= 0.7 then
            lines[#lines + 1] = ('🏙️ Belle soirée pour la ville : **%d / %d** métiers ouverts, continuez comme ça !'):format(J.open, J.total)
        elseif ratio >= 0.4 then
            lines[#lines + 1] = ('🏙️ **%d / %d** métiers ouverts ce soir : on peut faire mieux, chaque métier ouvert fait vivre le RP.'):format(J.open, J.total)
        else
            lines[#lines + 1] = ('🏙️ Seulement **%d / %d** métiers ouverts ce soir : il faut relancer l’activité des entreprises.'):format(J.open, J.total)
        end
        if #long > 0 then
            lines[#lines + 1] = ('📌 Fermés depuis plus de 48 h : %s. Référents, faites une **remontée** dans TAZE et prenez contact avec les patrons pour comprendre ce qui bloque.')
                :format(table.concat(long, ', ', 1, math.min(#long, 4)) .. (#long > 4 and (' et ' .. (#long - 4) .. ' autre(s)') or ''))
        end
    end
    if S then
        if S.top then
            lines[#lines + 1] = ('🏅 Merci à toute l’équipe ! Mention spéciale à %s, le plus présent aujourd’hui (**%s**).')
                :format(S.top, S.topMin < 60 and (S.topMin .. ' min') or ('%d h %02d'):format(S.topMin // 60, S.topMin % 60))
        end
        if S.waiting > 0 then
            lines[#lines + 1] = ('🎫 **%d** report(s) en attente : un petit passage en jeu ce soir aiderait beaucoup les joueurs.'):format(S.waiting)
        end
        if S.inactive > 0 then
            lines[#lines + 1] = ('💤 **%d** membre(s) pas connecté(s) depuis plus de 7 jours sans absence déclarée : pensez à prévenir en déclarant vos absences.'):format(S.inactive)
        end
    end
    lines[#lines + 1] = '💬 Une idée, un souci sur un métier ou dans l’équipe ? Faites une **remontée** dans TAZE : chaque retour compte pour améliorer Parislife !'
    local text = table.concat(lines, '\n\n')
    if #text > 1024 then text = text:sub(1, 1020) .. '…' end
    return { name = '📝 Conclusion', value = text, inline = false }
end

local function postDiscord(channel, token, payload, cb)
    PerformHttpRequest(('https://discord.com/api/v10/channels/%s/messages'):format(channel), function(status, body)
        local ok = status == 200 or status == 201
        if not ok then
            print(('^1[PRLF_Core][TAZE]^7 rapport non envoyé (Discord %s) : %s'):format(tostring(status), tostring(body or ''):sub(1, 200)))
        end
        if cb then cb(ok) end
    end, 'POST', json.encode(payload), { ['Authorization'] = 'Bot ' .. token, ['Content-Type'] = 'application/json' })
end

local function sendJobsReport(cb)
    local token, channel = GetConvar('prlf_discord_bot_token', ''), tostring(JR.Channel or '')
    if token == '' or not channel:match('^%d+$') then
        print('^3[PRLF_Core][TAZE]^7 rapport des métiers : bot Discord (prlf_discord_bot_token) ou salon manquant')
        if cb then cb(false) end
        return
    end
    CreateThread(function()
        REPORT_STATS = {}
        local embed = buildJobsReport()
        -- rôles à mentionner (ping)
        local roles, tags = {}, {}
        for _, r in ipairs(JR.PingRoles or {}) do
            r = tostring(r)
            if r:match('^%d+$') then roles[#roles + 1] = r; tags[#tags + 1] = '<@&' .. r .. '>' end
        end
        local content = table.concat(tags, ' ')
        local okStaff, staffEmbed = pcall(buildStaffReport)
        if not okStaff then print('^1[PRLF_Core][TAZE]^7 rapport du staff : ' .. tostring(staffEmbed)); staffEmbed = nil end
        -- conclusion à la fin du récap (dans le dernier message)
        local okC, conclusion = pcall(buildConclusion)
        local extra = nil -- conclusion envoyée à part si le dernier embed est déjà trop rempli
        if okC and conclusion then
            local last = staffEmbed or embed
            last.fields = last.fields or {}
            local size = #(last.title or '') + #(last.description or '')
            for _, f in ipairs(last.fields) do size = size + #f.name + #f.value end
            if #last.fields < 25 and size + #conclusion.value < 5500 then
                last.fields[#last.fields + 1] = conclusion
            else
                extra = { title = conclusion.name, description = conclusion.value, color = 1056099 }
            end
        end
        postDiscord(channel, token, { content = content ~= '' and content or nil, embeds = { embed },
            allowed_mentions = { parse = {}, roles = roles } }, function(ok)
            if not staffEmbed then
                if extra then return postDiscord(channel, token, { embeds = { extra }, allowed_mentions = { parse = {} } }, cb) end
                if cb then cb(ok) end
                return
            end
            -- 2e message : le staff (mentions affichées sans notifier)
            postDiscord(channel, token, { embeds = { staffEmbed }, allowed_mentions = { parse = {} } }, function(ok2)
                if not extra then if cb then cb(ok and ok2) end return end
                postDiscord(channel, token, { embeds = { extra }, allowed_mentions = { parse = {} } }, function(ok3)
                    if cb then cb(ok and ok2 and ok3) end
                end)
            end)
        end)
    end)
end

-- envoi automatique, une seule fois par jour (même si le serveur redémarre après 21 h)
CreateThread(function()
    if JR.Enabled == false then return end
    Wait(60000)
    while true do
        local t = os.date('*t')
        local today = os.date('%Y-%m-%d')
        local due = t.hour > (JR.Hour or 21) or (t.hour == (JR.Hour or 21) and t.min >= (JR.Minute or 0))
        -- uniquement dans l'heure qui suit (pas d'envoi au démarrage à 3 h du matin)
        local late = t.hour >= (JR.Hour or 21) + 1 and t.min >= (JR.Minute or 0)
        if due and not late and GetResourceKvpString('prlf_jobsreport_last') ~= today then
            SetResourceKvp('prlf_jobsreport_last', today)
            sendJobsReport()
        end
        Wait(30000)
    end
end)

-- test depuis la console du serveur : tazerapport
RegisterCommand('tazerapport', function(src)
    if src ~= 0 then return end
    sendJobsReport(function(ok) print(ok and '^2[TAZE]^7 rapport des métiers envoyé.' or '^1[TAZE]^7 échec de l\'envoi.') end)
end, true)
