-- =====================================================================
--  ParislifeRP : écran « Jouer » (serveur) : nom, joueurs en ligne, temps de jeu, dernière connexion
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local sessionStart = {} -- [source] = os.time() d'arrivée
local lastSeenBefore = {} -- [source] = dernière connexion avant celle-ci

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS prlf_playtime (
            identifier VARCHAR(60) NOT NULL PRIMARY KEY,
            seconds INT NOT NULL DEFAULT 0,
            last_seen TIMESTAMP NULL DEFAULT NULL
        )
    ]])
end)

local function Identifier(src)
    local x = ESX.GetPlayerFromId(src)
    return x and x.identifier or nil
end

-- ajoute le temps passé depuis le dernier enregistrement
local function SaveTime(src)
    local start = sessionStart[src]
    local ident = Identifier(src)
    if not start or not ident then return end
    local now = os.time()
    local add = now - start
    sessionStart[src] = now
    MySQL.query([[
        INSERT INTO prlf_playtime (identifier, seconds, last_seen) VALUES (?, ?, NOW())
        ON DUPLICATE KEY UPDATE seconds = seconds + VALUES(seconds), last_seen = NOW()
    ]], { ident, add })
end

-- avatar + pseudo Discord du joueur (bot de PRLF_Core : set prlf_discord_bot_token "..." dans le server.cfg)
local avatarCache = {} -- [discordId] = { url, name, at }

local function DiscordInfo(src)
    local did = GetPlayerIdentifierByType(src, 'discord')
    if not did then return nil end
    did = did:gsub('^discord:', '')
    local c = avatarCache[did]
    if c and os.time() - c.at < 3600 then return c.url, c.name end
    local token = GetConvar('prlf_discord_bot_token', '')
    if token == '' then return nil end
    local p = promise.new()
    PerformHttpRequest('https://discord.com/api/v10/users/' .. did, function(code, body)
        local url, name = nil, nil
        if code == 200 and body then
            local ok, u = pcall(json.decode, body)
            if ok and u then name = u.global_name or u.username end
            if ok and u and u.avatar then
                url = ('https://cdn.discordapp.com/avatars/%s/%s.png?size=128'):format(did, u.avatar)
            elseif ok and u then
                -- pas d'avatar perso : avatar par défaut de Discord
                local idx = (tonumber(did:sub(-6)) or 0) % 6
                url = ('https://cdn.discordapp.com/embed/avatars/%d.png'):format(idx)
            end
        end
        p:resolve({ url = url, name = name })
    end, 'GET', '', { ['Authorization'] = 'Bot ' .. token })
    SetTimeout(4000, function() if p.state == 0 then p:resolve({}) end end)
    local r = Citizen.Await(p) or {}
    if r.url or r.name then avatarCache[did] = { url = r.url, name = r.name, at = os.time() } end
    return r.url, r.name
end

-- phrase personnalisée (métier, retour après une absence)
local function Phrase(x, firstname, lastTs)
    local P = ConfigJouer.Phrases or {}
    local job = x.getJob() or {}
    local list
    if lastTs and os.time() - lastTs >= 2 * 86400 and P.comeback and #P.comeback > 0 then
        list = P.comeback
    else
        list = (P.jobs and P.jobs[job.name]) or P.default
    end
    if not list or #list == 0 then return '' end
    local t = list[math.random(#list)]
    local rep = { prenom = firstname or '', metier = job.label or '', grade = job.grade_label or '' }
    t = t:gsub('{(%w+)}', function(k) return rep[k] or '' end)
    return (t:gsub('%s+', ' '):gsub(' ([,%.!%?])', '%1'))
end

local function Ago(ts)
    if not ts then return 'Première connexion' end
    local d = os.time() - ts
    if d < 3600 then return 'Il y a ' .. math.max(1, math.floor(d / 60)) .. ' min' end
    if d < 86400 then return 'Il y a ' .. math.floor(d / 3600) .. ' h' end
    local days = math.floor(d / 86400)
    return days == 1 and 'Hier' or ('Il y a ' .. days .. ' jours')
end

ESX.RegisterServerCallback('prlf_jouer:getInfos', function(src, cb)
    local x = ESX.GetPlayerFromId(src)
    if not x then return cb(nil) end
    local row = MySQL.single.await('SELECT seconds, UNIX_TIMESTAMP(last_seen) AS ls FROM prlf_playtime WHERE identifier = ?', { x.identifier })
    -- 1re demande de la session : on retient la dernière connexion puis on démarre le compteur
    if not sessionStart[src] then
        lastSeenBefore[src] = row and tonumber(row.ls) or false
        sessionStart[src] = os.time()
    end
    local u = MySQL.single.await('SELECT firstname, lastname FROM users WHERE identifier = ?', { x.identifier }) or {}
    local name = ((u.firstname or '') .. ' ' .. (u.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    local avatar, discordName = DiscordInfo(src)
    cb({
        name = name ~= '' and name or x.getName(),   -- prénom + nom RP du personnage
        account = discordName or GetPlayerName(src) or '', -- pseudo Discord
        avatar = avatar,
        seconds = row and tonumber(row.seconds) or 0,
        last = Ago(lastSeenBefore[src] or nil),
        phrase = Phrase(x, u.firstname, lastSeenBefore[src] or nil),
    })
end)

CreateThread(function()
    while true do
        Wait((ConfigJouer.SaveEveryMinutes or 5) * 60000)
        for src in pairs(sessionStart) do SaveTime(src) end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    SaveTime(src)
    sessionStart[src], lastSeenBefore[src] = nil, nil
end)
