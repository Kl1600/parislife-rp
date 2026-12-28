-- =====================================================================
--  PRLF_Logs : logs de la catégorie parislife-protect
--    taze_anticheat  : chaque coup de taser sur un joueur (alerte si hors police)
--    bannissements   : bans / débans txAdmin (les bans wolf-admin y vont aussi)
--  Les détections WaveShield (spoofer, aimbot...) se règlent dans le panel WaveShield.
-- =====================================================================
local POLICE_JOBS = { police = true, gn = true, municipale = true, douane = true }
local TAZE_COOLDOWN = 3        -- secondes : un seul log par tireur/cible (le taser envoie plusieurs coups)
local SPAM_COUNT, SPAM_WINDOW = 4, 60 -- au-delà de 4 tazes en 60 s : alerte spam

local STUNGUNS = {}
for _, name in ipairs({ 'WEAPON_STUNGUN', 'WEAPON_STUNGUN_MP' }) do
    STUNGUNS[GetHashKey(name) & 0xFFFFFFFF] = true
end

local ESX
local function getESX()
    if not ESX then
        local ok, obj = pcall(function() return exports.es_extended:getSharedObject() end)
        if ok then ESX = obj end
    end
    return ESX
end

local function ident(src, kind)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, #kind + 1) == kind .. ':' then return id:sub(#kind + 2) end
    end
    return nil
end

local function describe(src)
    local name = GetPlayerName(src) or '?'
    local esx = getESX()
    local job, rp = '?', nil
    if esx then
        local xp = esx.GetPlayerFromId(src)
        if xp then
            job = (xp.job and xp.job.name or '?') .. (xp.job and xp.job.grade_label and (' - ' .. xp.job.grade_label) or '')
            rp = xp.getName and xp.getName() or nil
        end
    end
    local discord = ident(src, 'discord')
    return {
        name = name, rp = rp, job = job,
        jobName = esx and (esx.GetPlayerFromId(src) or {}).job and esx.GetPlayerFromId(src).job.name or nil,
        line = ('%s%s (ID %s)%s'):format(name, rp and (' / ' .. rp) or '', src, discord and (' <@' .. discord .. '>') or ''),
        license = ident(src, 'license') or '?',
    }
end

local function send(theme, title, msg, color)
    exports.PRLF_Logs:Send(theme, title, msg, color)
end

-- ----------------------------------------------------------------- taser
local lastTaze, tazeCount = {}, {}

AddEventHandler('weaponDamageEvent', function(sender, data)
    if type(data) ~= 'table' or not data.weaponType then return end
    if not STUNGUNS[data.weaponType & 0xFFFFFFFF] then return end
    local shooter = tonumber(sender)
    if not shooter or shooter <= 0 then return end

    local netId = data.hitGlobalId or (data.hitGlobalIds and data.hitGlobalIds[1])
    if not netId then return end
    local ent = NetworkGetEntityFromNetworkId(netId)
    if not ent or ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 1 or not IsPedAPlayer(ent) then return end
    local target = NetworkGetEntityOwner(ent)
    if not target or target <= 0 or target == shooter then return end

    local now = os.time()
    local key = shooter .. ':' .. target
    if lastTaze[key] and now - lastTaze[key] < TAZE_COOLDOWN then return end
    lastTaze[key] = now

    local hist = tazeCount[shooter] or {}
    local kept = {}
    for _, t in ipairs(hist) do if now - t < SPAM_WINDOW then kept[#kept + 1] = t end end
    kept[#kept + 1] = now
    tazeCount[shooter] = kept

    local s, t = describe(shooter), describe(target)
    local alerts = {}
    if not POLICE_JOBS[s.jobName or ''] then alerts[#alerts + 1] = '⚠️ Tireur hors police' end
    if #kept > SPAM_COUNT then alerts[#alerts + 1] = ('⚠️ %d tazes en %d s'):format(#kept, SPAM_WINDOW) end

    local d1, d2 = GetEntityCoords(GetPlayerPed(shooter)), GetEntityCoords(ent)
    local msg = ('**Tireur :** %s\n**Métier tireur :** %s\n**Licence tireur :** %s\n**Cible :** %s\n**Métier cible :** %s\n**Distance :** %.1f m'):format(
        s.line, s.job, s.license, t.line, t.job, #(d1 - d2))
    if #alerts > 0 then msg = table.concat(alerts, '\n') .. '\n' .. msg end
    send('taze_anticheat', #alerts > 0 and '⚡ Taze suspect' or '⚡ Taze', msg, #alerts > 0 and 0xE74C3C or 0xF1C40F)
end)

AddEventHandler('playerDropped', function()
    local src = source
    tazeCount[src] = nil
    for k in pairs(lastTaze) do
        if k:find('^' .. src .. ':') or k:find(':' .. src .. '$') then lastTaze[k] = nil end
    end
end)

-- ----------------------------------------------------------------- txAdmin
local function idsText(ids)
    if type(ids) ~= 'table' then return '?' end
    local out = {}
    for _, id in ipairs(ids) do
        if type(id) == 'string' and (id:find('^license:') or id:find('^discord:') or id:find('^fivem:')) then
            out[#out + 1] = '`' .. id .. '`'
        end
    end
    return #out > 0 and table.concat(out, ' ') or '?'
end

AddEventHandler('txAdmin:events:playerBanned', function(d)
    if type(d) ~= 'table' then return end
    local duree = d.durationTranslated or (d.expiration and d.expiration ~= false and os.date('jusqu\'au %d/%m/%Y %H:%M', d.expiration)) or 'Définitif'
    send('bannissements', '🔨 Bannissement (txAdmin)', ('**Joueur :** %s%s\n**Par :** %s\n**Raison :** %s\n**Durée :** %s\n**ID du ban :** `%s`\n**Identifiants :** %s'):format(
        tostring(d.targetName or '?'), d.targetNetId and (' (ID ' .. d.targetNetId .. ')') or '',
        tostring(d.author or '?'), tostring(d.reason or '?'), tostring(duree), tostring(d.actionId or '?'), idsText(d.targetIds)), 0xC0392B)
end)

AddEventHandler('txAdmin:events:actionRevoked', function(d)
    if type(d) ~= 'table' or d.actionType ~= 'ban' then return end
    send('bannissements', '🔓 Débannissement (txAdmin)', ('**Joueur :** %s\n**Débanni par :** %s\n**Ban d\'origine :** %s (par %s)\n**ID du ban :** `%s`\n**Identifiants :** %s'):format(
        tostring(d.playerName or '?'), tostring(d.revokedBy or '?'), tostring(d.actionReason or '?'), tostring(d.actionAuthor or '?'),
        tostring(d.actionId or '?'), idsText(d.playerIds)), 0x2ECC71)
end)
