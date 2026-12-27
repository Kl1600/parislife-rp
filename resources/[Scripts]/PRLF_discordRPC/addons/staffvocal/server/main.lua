-- =====================================================================
--  Vocaux staff réservés au staff connecté en jeu (ancien PRLF_StaffVocal)
--  Réglages : addons/staffvocal/shared/config.lua
-- =====================================================================
local C = StaffVocal
local API = 'https://discord.com/api/v10'

local channels = {}     -- [channelId] = { name, parent }
local lastDM = {}       -- [discordId] = os.time() du dernier message dans le salon
local staffInfo = {}    -- [discordId] = { name, role } ou false (pas du staff concerné), lu à la connexion
local pending = {}      -- [discordId] = jeton du retrait programmé (annulé si le joueur revient)
local startedAt = os.time()

-- membres qui ont un rôle « en jeu » (sauvegardé : retiré après un reboot s'ils ne reviennent pas)
local KVP = 'staffvocal:given'
local given = {}
do
    local ok, t = pcall(json.decode, GetResourceKvpString(KVP) or '{}')
    if ok and type(t) == 'table' then given = t end
end
local function saveGiven() SetResourceKvp(KVP, json.encode(given)) end

-- staff déjà vu en jeu au moins une fois (contrôlé en continu dans les vocaux S / M)
local KVP_KNOWN = 'staffvocal:known'
local known = {}
do
    local ok, t = pcall(json.decode, GetResourceKvpString(KVP_KNOWN) or '{}')
    if ok and type(t) == 'table' then known = t end
end
local function saveKnown() SetResourceKvp(KVP_KNOWN, json.encode(known)) end

-- salon du message de chaque membre (gardé après un reboot)
local KVP_NOTICE = 'staffvocal:notice'
local noticeOf = {}
do
    local ok, t = pcall(json.decode, GetResourceKvpString(KVP_NOTICE) or '{}')
    if ok and type(t) == 'table' then noticeOf = t end
end

local function log(msg) print(('^5[StaffVocal]^7 %s'):format(msg)) end

-- bot dédié (server.cfg : set prlf_staffvocal_bot_token "...") sinon le bot de PRLF_Core
local function token()
    local t = GetConvar('prlf_staffvocal_bot_token', '')
    if t == '' then t = GetConvar('prlf_discord_bot_token', '') end
    return t
end

-- ---------- Discord (REST) ----------
local function request(method, path, body, reason)
    local headers = { ['Authorization'] = 'Bot ' .. token(), ['Content-Type'] = 'application/json' }
    if reason then headers['X-Audit-Log-Reason'] = reason:gsub('[^%w%s%-%.,:]', '') end
    for _ = 1, 2 do
        local p = promise.new()
        PerformHttpRequest(API .. path, function(status, resp)
            local ok, data = pcall(json.decode, resp or '')
            p:resolve({ status, ok and data or nil })
        end, method, type(body) == 'string' and body or (body and json.encode(body) or ''), headers)
        local status, data = table.unpack(Citizen.Await(p))
        if status ~= 429 then return status, data end
        local wait = tonumber(data and data.retry_after) or 5
        Wait(math.ceil(wait * 1000) + 250) -- Discord demande d'attendre : on réessaie une fois
    end
    return 429, nil
end

-- ---------- Configuration ----------
local function toSet(list)
    local s = {}
    for _, v in ipairs(list or {}) do s[tostring(v)] = true end
    return s
end
local CATEGORIES, CHANNELS, ALLOWED, EXEMPT = toSet(C.Categories), toSet(C.Channels), toSet(C.AllowedChannels), toSet(C.ExemptRoles)
local WATCH_ALL = next(CATEGORIES) == nil and next(CHANNELS) == nil

local function isWatched(channelId)
    if not channelId or ALLOWED[channelId] then return false end
    if WATCH_ALL or CHANNELS[channelId] then return true end
    local ch = channels[channelId]
    return ch ~= nil and ch.parent ~= nil and CATEGORIES[ch.parent] == true
end

-- ---------- Salons (pour savoir si le membre est dans un vocal staff) ----------
local function refreshChannels()
    local status, data = request('GET', ('/guilds/%s/channels'):format(C.GuildId))
    if status ~= 200 or type(data) ~= 'table' then
        log(('^1Impossible de lire les salons (code %s)^7'):format(tostring(status)))
        return
    end
    local map = {}
    for _, ch in ipairs(data) do map[ch.id] = { name = ch.name, parent = ch.parent_id } end
    channels = map
end

-- ---------- Joueurs ----------
local function discordOf(src)
    local id = GetPlayerIdentifierByType(src, 'discord')
    return id and id:gsub('^discord:', '') or nil
end

local function isOnline(did)
    for _, src in ipairs(GetPlayers()) do
        if discordOf(src) == did then return true end
    end
    return false
end

-- rôles du membre : une seule requête, pour le joueur qui se connecte
local function getStaffInfo(did)
    local status, m = request('GET', ('/guilds/%s/members/%s'):format(C.GuildId, did))
    if status == 404 then return false end
    if status ~= 200 or type(m) ~= 'table' then return nil end
    local labels, give, seen, notice, rank = {}, {}, {}, nil, -1
    for _, r in ipairs(m.roles or {}) do
        if EXEMPT[r] then return false end
        local def = C.Roles[r]
        if def then
            labels[#labels + 1] = def.label
            if (def.rank or 0) > rank then rank, notice = def.rank or 0, def.notice end
            if def.inGame and not seen[def.inGame] then
                seen[def.inGame] = true
                give[#give + 1] = def.inGame
            end
        end
    end
    if #give == 0 then return false end
    local u = m.user or {}
    return { name = m.nick or u.global_name or u.username or did, role = table.concat(labels, ', '), give = give, notice = notice }
end

-- ---------- Sortie du vocal ----------
-- message dans le salon choisi (le membre est mentionné)
local function sendNotice(did)
    local N = C.Notice
    if not N then return end
    -- salon selon le grade (Support, Responsable Support…), lu à la connexion
    local channelId = noticeOf[did]
    if channelId == '' then channelId = nil end
    channelId = channelId or N.ChannelId
    if not channelId or channelId == '' then return end
    if lastDM[did] and os.time() - lastDM[did] < 600 then return end
    lastDM[did] = os.time()
    local mention = ('<@%s>'):format(did)
    request('POST', ('/channels/%s/messages'):format(channelId), {
        content = mention, -- pour que la mention le notifie
        embeds = { { title = 'Vocal staff', description = (N.Text or ''):gsub('{mention}', mention), color = N.Color or 1052771 } },
        allowed_mentions = { users = { did } },
    })
end

local function sendLog(did, role, channelId)
    if not C.LogChannelId or C.LogChannelId == '' then return end
    local ch = channels[channelId]
    request('POST', ('/channels/%s/messages'):format(C.LogChannelId), {
        embeds = { {
            title = 'Vocal staff : membre retiré',
            description = ('<@%s> (%s) a quitté le jeu : sorti de **%s**.'):format(did, role or 'staff', ch and ch.name or channelId),
            color = 15158332,
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        } },
    })
end

-- tous les rôles « en jeu » possibles (pour nettoyer une ancienne sauvegarde)
local function allInGameRoles()
    local list, seen = {}, {}
    for _, def in pairs(C.Roles) do
        if def.inGame and not seen[def.inGame] then seen[def.inGame] = true list[#list + 1] = def.inGame end
    end
    return list
end

local function giveRole(did, roles)
    local done = {}
    for _, roleId in ipairs(roles) do
        local status = request('PUT', ('/guilds/%s/members/%s/roles/%s'):format(C.GuildId, did, roleId), nil, 'Staff connecte en jeu')
        if status == 204 or status == 200 then
            done[#done + 1] = roleId
        elseif status == 403 then
            log(('^1Le bot ne peut pas donner le rôle %s : « Gérer les rôles » + rôle du bot au-dessus.^7'):format(roleId))
        end
    end
    if #done > 0 then
        given[did] = done
        saveGiven()
        local info = staffInfo[did]
        noticeOf[did] = info and info.notice or nil
        SetResourceKvp(KVP_NOTICE, json.encode(noticeOf))
    end
end

-- sort le membre d'un vocal S / M s'il y est
local function kickIfInVoice(did, why)
    local status, vs = request('GET', ('/guilds/%s/voice-states/%s'):format(C.GuildId, did))
    if status ~= 200 or not vs or not isWatched(vs.channel_id) then return false end
    local s2 = request('PATCH', ('/guilds/%s/members/%s'):format(C.GuildId, did), '{"channel_id":null}', 'Vocal staff : non connecte en jeu')
    if s2 == 200 or s2 == 204 then
        local info = staffInfo[did]
        log(('%s retiré du vocal staff : %s.'):format(info and info.name or did, why))
        sendNotice(did)
        sendLog(did, info and info.role, vs.channel_id)
        return true
    elseif s2 == 403 then
        log('^1Le bot n\'a pas la permission « Déplacer des membres » sur ce vocal.^7')
    end
    return false
end

-- retire le rôle et sort le membre du vocal staff s'il y est encore
local function removeAccess(did)
    local roles = type(given[did]) == 'table' and given[did] or allInGameRoles()
    for _, roleId in ipairs(roles) do
        request('DELETE', ('/guilds/%s/members/%s/roles/%s'):format(C.GuildId, did, roleId), nil, 'Staff deconnecte du jeu')
    end
    given[did] = nil
    saveGiven()
    kickIfInVoice(did, 'a quitté le jeu')
end

-- retrait après le délai de grâce, annulé si le joueur revient entre-temps
local function scheduleRemove(did, delay)
    local tokenId = {}
    pending[did] = tokenId
    SetTimeout(delay, function()
        if pending[did] ~= tokenId then return end
        pending[did] = nil
        CreateThread(function()
            if not isOnline(did) and given[did] then removeAccess(did) end
        end)
    end)
end

-- ---------- Connexion / déconnexion ----------
local function onJoin(src)
    local did = discordOf(src)
    if not did then return end
    pending[did] = nil -- revenu à temps : on garde le rôle
    if given[did] then return end
    if staffInfo[did] == nil then
        staffInfo[did] = getStaffInfo(did)
    end
    if staffInfo[did] then
        if not known[did] then known[did] = true saveKnown() end
        giveRole(did, staffInfo[did].give)
    elseif staffInfo[did] == false and known[did] then
        known[did] = nil saveKnown() -- n'est plus dans le staff concerné
    end
end

AddEventHandler('playerJoining', function()
    local src = source
    CreateThread(function() onJoin(src) end)
end)

-- ---------- Reboots (heure de Paris) ----------
-- heure de Paris calculée depuis l'heure UTC (heure d'été : du dernier dimanche
-- de mars au dernier dimanche d'octobre, à 1 h UTC), quel que soit le fuseau de la machine
local function lastSunday(year, month)
    local t = os.time({ year = year, month = month + 1, day = 1, hour = 12 }) - 86400
    local d = os.date('!*t', t)
    return d.day - (d.wday - 1)
end
local function parisMinutes()
    local u = os.date('!*t')
    local offset = 1
    local m, day = u.month, u.day
    if m > 3 and m < 10 then offset = 2
    elseif m == 3 then
        local ls = lastSunday(u.year, 3)
        if day > ls or (day == ls and u.hour >= 1) then offset = 2 end
    elseif m == 10 then
        local ls = lastSunday(u.year, 10)
        if day < ls or (day == ls and u.hour < 1) then offset = 2 end
    end
    return ((u.hour + offset) % 24) * 60 + u.min
end

local REBOOTS = {}
for _, hm in ipairs(C.RebootTimes or {}) do
    local h, mi = tostring(hm):match('^(%d+):(%d+)$')
    if h then REBOOTS[#REBOOTS + 1] = tonumber(h) * 60 + tonumber(mi) end
end

-- vrai pendant les minutes autour d'un reboot
local function nearReboot()
    local now, win = parisMinutes(), C.RebootWindowMinutes or 5
    for _, r in ipairs(REBOOTS) do
        local diff = math.abs(now - r)
        diff = math.min(diff, 1440 - diff)
        if diff <= win then return true end
    end
    return false
end

AddEventHandler('playerDropped', function()
    local did = discordOf(source)
    if did and given[did] then
        -- autour d'un reboot : on laisse le temps de revenir (sinon tout le staff serait sorti du vocal)
        local delay = nearReboot() and (C.StartupGraceMinutes or 5) * 60000 or (C.GraceSeconds or 10) * 1000
        scheduleRemove(did, delay)
    end
end)

-- ---------- Démarrage ----------
CreateThread(function()
    Wait(3000)
    if token() == '' then
        return log('^1Pas de token : ajoute  set prlf_staffvocal_bot_token "..."  dans le server.cfg.^7')
    end
    for id, def in pairs(C.Roles) do
        if id:find('^0+%d?%d?$') or not def.inGame or def.inGame:find('^0+%d?%d?$') then
            return log('^1Remplis les ID des rôles (Roles et inGame) dans config.lua.^7')
        end
    end
    refreshChannels()
    -- staff déjà en jeu (redémarrage de la ressource)
    for _, src in ipairs(GetPlayers()) do
        onJoin(tonumber(src))
        Wait(300)
    end
    -- rôles restés d'avant le reboot : retirés si la personne n'est pas revenue
    for did in pairs(given) do
        if not isOnline(did) then
            scheduleRemove(did, (C.StartupGraceMinutes or 5) * 60000)
        end
    end
    log('Prêt.')
    while true do
        Wait(30 * 60000)
        refreshChannels()
        staffInfo = {} -- rôles relus à la prochaine connexion (staff promu / retiré)
    end
end)

-- ---------- Contrôle continu des vocaux S / M ----------
-- Un Support / Resp. Support / Modo hors jeu qu'on a déplacé dans un vocal S ou M est sorti.
-- Seul le staff déjà vu en jeu est vérifié (pas les 20 000 membres), une requête par personne hors jeu.
CreateThread(function()
    local interval = (C.CheckSeconds or 30) * 1000
    while true do
        Wait(interval)
        if token() ~= '' and os.time() - startedAt >= (C.StartupGraceMinutes or 5) * 60 and not nearReboot() then
            local online = {}
            for _, src in ipairs(GetPlayers()) do
                local did = discordOf(src)
                if did then online[did] = true end
            end
            for did in pairs(known) do
                -- hors jeu, et pas dans les 10 s de grâce après avoir quitté
                if not online[did] and not pending[did] then
                    kickIfInVoice(did, 'pas connecté en jeu')
                    Wait(300)
                end
            end
        end
    end
end)

-- Console du serveur : staffvocal  (qui a un rôle « en jeu »)
RegisterCommand('staffvocal', function(src)
    if src ~= 0 then return end
    local n = 0
    for did in pairs(given) do
        n = n + 1
        local info = staffInfo[did]
        print(('  %-25s %-20s %s'):format(info and info.name or did, info and info.role or '', isOnline(did) and '^2en jeu^7' or '^3déconnecté (retrait programmé)^7'))
    end
    log(('%d membre(s) avec un rôle « en jeu ».'):format(n))
end, true)
