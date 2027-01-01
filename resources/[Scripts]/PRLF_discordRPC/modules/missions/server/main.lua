-- =====================================================================
--  ParislifeRP : « Mes missions » du menu illégal (ressource « resource », touche F7)
--  Rassemble chaque activité illégale : gain, temps restant (cooldown du joueur),
--  policiers requis / en ville, et les points GPS pour le bouton « Braquer ».
--  Appel : lib.callback.await('prlf:missions:get', false)
-- =====================================================================
Core.RegisterModule("missions", "server")

-- ---------------------------------------------------------------------
--  Optimisation : tout ce qui ne dépend pas du joueur est mis en cache.
--  * forces de l'ordre en ville : 1 seul parcours des joueurs toutes les 2 minutes
--  * gains, points GPS, temps totaux : recalculés toutes les 60 s
--  * la vérification en arrière-plan ne lit que les cooldowns (mode « léger »)
-- ---------------------------------------------------------------------
local COPS_TTL, STATIC_TTL = 120, 60
local copsCache, copsAt = {}, -COPS_TTL

-- Optimisation (profiler) : métier / job2 de chaque joueur gardés en mémoire via les
-- événements ESX, au lieu de copier tous les joueurs avec ESX.GetExtendedPlayers().
local jobOf, job2Of = {}, {}
local function keep(src, job, job2)
    src = tonumber(src); if not src then return end
    if job then jobOf[src] = job.name end
    if job2 then job2Of[src] = job2.name end
end
AddEventHandler('esx:playerLoaded', function(src, xp) if type(xp) == 'table' then keep(src, xp.job, xp.job2) end end)
AddEventHandler('esx:setJob', function(src, job) keep(src, job, nil) end)
AddEventHandler('esx:setJob2', function(src, job2) keep(src, nil, job2) end)
AddEventHandler('esx:playerLogout', function(src) src = tonumber(src); if src then jobOf[src], job2Of[src] = nil, nil end end)
AddEventHandler('playerDropped', function() jobOf[source], job2Of[source] = nil, nil end)
CreateThread(function()   -- démarrage / restart : 1 joueur par frame
    Wait(3000)
    for _, pid in ipairs(GetPlayers()) do
        local id = tonumber(pid)
        local xp = ESX.GetPlayerFromId(id)
        if xp then keep(id, xp.job, xp.job2 or (xp.getJob2 and xp.getJob2())) end
        Wait(0)
    end
end)

local function refreshCops()
    local t = os.time()
    if t - copsAt < COPS_TTL then return end
    copsAt = t
    local counts = {}
    for _, j in pairs(jobOf) do counts[j] = (counts[j] or 0) + 1 end
    copsCache = counts
end

local function copsOnline(jobs)
    refreshCops()
    local n = 0
    for _, job in ipairs(jobs or {}) do n = n + (copsCache[job] or 0) end
    return n
end

local function kvpLeft(key)
    return math.max(0, GetResourceKvpInt(key) - os.time())
end

local function vec(v)
    return { x = v.x + 0.0, y = v.y + 0.0, z = v.z + 0.0 }
end

local function money(a, b)
    local function f(n) return tostring(math.floor(n)) end
    if b and b ~= a then return ('%s/%s €'):format(f(a), f(b)) end
    return ('%s €'):format(f(a))
end

local function safe(fn, fallback)
    local ok, res = pcall(fn)
    if ok and res ~= nil then return res end
    return fallback
end

local function houseStarted()
    return GetResourceState('skHouseRobbery') == 'started'
end

-- temps restant du cambriolage : export léger si présent, sinon l'ancien export complet
local hasLightExport = nil
local function houseLeft(src)
    if hasLightExport ~= false then
        local ok, left = pcall(function() return exports['skHouseRobbery']:GetCooldownLeft(src) end)
        if ok and left then hasLightExport = true return left end
        hasLightExport = false
    end
    local info = safe(function() return exports['skHouseRobbery']:GetMissionInfo(src) end, nil)
    return info and info.left or 0
end

-- données fixes de chaque mission (sans cooldown ni joueur)
local staticCache, staticAt = nil, -STATIC_TTL
local function getStatic()
    local t = os.time()
    if staticCache and t - staticAt < STATIC_TTL then return staticCache end
    staticAt = t
    local S = {}

    if AtmRobbery then
        S.atm = {
            jobs = AtmRobbery.Police.Job or { 'police', 'gn' },
            gain = money(AtmRobbery.Hacking.MinReward, AtmRobbery.Hacking.MaxReward) .. ' d\'argent sale',
            need = 'Objet : ' .. tostring(AtmRobbery.HackingItem),
            total = (AtmRobbery.PlayerCooldownMinutes or 120) * 60,
            required = AtmRobbery.Police.required or 0,
        }
    end

    if LTD then
        local pts = {}
        for _, v in ipairs((LTD.Locations or {}).Registers or {}) do pts[#pts + 1] = vec(v) end
        S.superette = {
            pts = pts,
            gain = money(LTD.RegisterRewardMinQuantity or 0, LTD.RegisterRewardMaxQuantity or 0) .. ' d\'argent sale',
            need = 'Objet : ' .. tostring(LTD.RegisterRobberyItem or 'lockpick'),
            required = LTD.RequirePolice and (LTD.PoliceCount or 0) or 0,
            jobs = LTD.PoliceJobs,
        }
    end

    if Kidnapping then
        S.kidnapping = {
            gain = money(Kidnapping['rewardCash'] or 0) .. ' d\'argent sale par vidéo',
            total = Kidnapping['nextNapping'] or 7200,
            required = Kidnapping['requiredPoliceCount'] or 0,
            jobs = Kidnapping['dispatchJobs'],
            pts = { vec(Kidnapping['start'].ped.pos) },
        }
    end

    local C = PRLF_CONTAINER_ENV
    if C and C.config then
        local minA, maxA
        for _, r in ipairs(C.config.rewardItems or {}) do
            if r.item == 'black_money' and r.ammout then minA, maxA = r.ammout[1], r.ammout[2] end
        end
        S.container = {
            gain = minA and (money(minA, maxA) .. ' d\'argent sale') or 'Butin',
            required = C.config.policeMin or 0,
            jobs = C.config.policeJobs,
        }
    end

    if houseStarted() then
        local info = safe(function() return exports['skHouseRobbery']:GetMissionInfo(-1) end, nil)
        if info then
            S.cambriolage = { total = info.total or 7200, pts = info.points or {}, jobs = info.jobs or { 'police', 'gn' } }
        end
    end

    local G = PRLF_GOFAST_ENV
    if G and G.Config and G.Config.Livraison then
        local lo, hi
        for _, l in pairs(G.Config.Livraison) do
            local r = l.reward
            local a, b = type(r) == 'table' and r[1] or r, type(r) == 'table' and r[2] or r
            lo = lo and math.min(lo, a) or a
            hi = hi and math.max(hi, b) or b
        end
        S.gofast = {
            gain = money(lo or 0, hi or 0) .. ' d\'argent sale',
            total = math.floor((G.Config.CooldownGoFast or 0) / 1000),
            required = G.Config.PoliceMin or 0,
            jobs = G.Config.PoliceJobs,
            pts = { vec(G.Config.Position.Marker.Position) },
        }
    end

    local B = PRLF_GOFAST_BATEAU_ENV
    if B and B.Ryze and B.Ryze.gofasts and B.Ryze.gofasts[1] then
        local gf = B.Ryze.gofasts[1]
        S.gofast_bateau = {
            gfId = gf.id,
            wait = B.Ryze.cooldown.WaitTime or 86400,
            required = B.Ryze.Cops.requiredStartGofast or 0,
            jobs = B.Ryze.Cops.jobs,
            pts = { vec(gf.coords) },
        }
    end

    staticCache = S
    return S
end

-- light = true : uniquement id, label et cooldowns (vérification en arrière-plan)
local function BuildMissions(src, light)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return {} end
    local id = xPlayer.identifier
    local S = getStatic()
    local list = {}

    local function add(m, s, gps)
        if not light then
            m.gain = m.gain or s.gain
            m.need = m.need or s.need
            m.policeRequired = s.required or 0
            m.policeOnline = copsOnline(s.jobs)
            m.gps = gps
        end
        list[#list + 1] = m
    end

    if S.atm then
        add({ id = 'atm', label = 'Braquage ATM', category = 'Braquage', icon = 'atm',
            cooldownLeft = kvpLeft('atm_cd:' .. id), cooldownTotal = S.atm.total }, S.atm, { kind = 'nearestAtm' })
    end

    if S.superette then
        add({ id = 'superette', label = 'Braquage LTD', category = 'Braquage', icon = 'store',
            cooldownLeft = safe(function() return PRLF_MissionCooldowns.superette(id) end, 0), cooldownTotal = 7200 },
            S.superette, { kind = 'nearest', label = 'LTD', points = S.superette.pts })
    end

    if S.kidnapping then
        local left, player = 0, 0
        if PRLF_MissionCooldowns and PRLF_MissionCooldowns.kidnapping then
            local ok, a, b = pcall(PRLF_MissionCooldowns.kidnapping, id)
            if ok then left, player = a or 0, b or 0 end
        end
        add({ id = 'kidnapping', label = 'Kidnapping', category = 'Braquage', icon = 'kidnap',
            cooldownLeft = left, doneLeft = player, cooldownTotal = S.kidnapping.total },
            S.kidnapping, { kind = 'nearest', label = 'Contact du kidnapping', points = S.kidnapping.pts })
    end

    local C = PRLF_CONTAINER_ENV
    if S.container and C then
        local m = { id = 'container', label = 'Braquage de conteneur', category = 'Braquage', icon = 'container',
            cooldownLeft = safe(function() return C.PRLF_ContainerCooldownLeft(id) end, 0), cooldownTotal = 7200 }
        local pts
        if not light then
            -- conteneurs libres : change souvent, donc lu à chaque ouverture du menu
            pts = {}
            for _, v in ipairs(C.config.pos or {}) do
                if not v.isOpen and not v.taskOpen and not v.cooldownProcess then pts[#pts + 1] = vec(v.pos[1]) end
            end
            m.note = #pts == 0 and 'Tous les conteneurs ont déjà été fouillés, reviens plus tard.' or nil
        end
        add(m, S.container, { kind = 'nearest', label = 'Conteneur', points = pts })
    end

    if S.cambriolage and houseStarted() then
        add({ id = 'cambriolage', label = 'Cambriolage de maison', category = 'Trafic', icon = 'house',
            gain = 'env. 3000/6000 € d\'argent sale + 2 objets', need = 'Objet : lockpick',
            cooldownLeft = houseLeft(src), cooldownTotal = S.cambriolage.total },
            { required = 0, jobs = S.cambriolage.jobs },
            { kind = 'nearest', label = 'Maison à cambrioler', points = S.cambriolage.pts })
    end

    if S.gofast then
        add({ id = 'gofast', label = 'Go Fast Voiture', category = 'GoFast', icon = 'car',
            cooldownLeft = kvpLeft('gofast_cd:' .. id), cooldownTotal = S.gofast.total },
            S.gofast, { kind = 'nearest', label = 'Départ du Go Fast Voiture', points = S.gofast.pts })
    end

    local B = PRLF_GOFAST_BATEAU_ENV
    if S.gofast_bateau and B then
        local s = S.gofast_bateau
        local data = B.goFastData and B.goFastData[id]
        local last = data and data.cooldowns and data.cooldowns[s.gfId]
        add({ id = 'gofast_bateau', label = 'Go Fast Bateau', category = 'GoFast', icon = 'boat',
            gain = '4850/6000 € d\'argent sale',
            cooldownLeft = last and math.max(0, last + s.wait - os.time()) or 0, cooldownTotal = s.wait },
            s, { kind = 'nearest', label = 'Départ du Go Fast Bateau', points = s.pts })
    end

    return list
end

-- =====================================================================
--  Défi « toutes les missions » + notifications dNotif
-- =====================================================================
local MC = Config.Missions or {}
local BONUS = MC.Bonus or 30000
local BONUS_ACCOUNT = MC.BonusAccount or 'black_money'
local LOGIN_DELAY = (MC.LoginNotifMinutes or 5) * 60 * 1000
local BLACKLIST = {}
for _, j in ipairs(MC.BlacklistJob2 or { 'unemployed2' }) do BLACKLIST[j] = true end

-- uniquement les joueurs qui ont un groupe illégal (job2)
local function inGang(xPlayer)
    local j2 = xPlayer and xPlayer.job2
    return j2 and j2.name and not BLACKLIST[j2.name]
end

-- progression du défi : missions faites depuis le dernier bonus (sauvegardée)
local function getProgress(identifier)
    local raw = GetResourceKvpString('missions_done:' .. identifier)
    local ok, t = pcall(json.decode, raw or '{}')
    return (ok and type(t) == 'table') and t or {}
end
local function setProgress(identifier, t)
    SetResourceKvp('missions_done:' .. identifier, json.encode(t))
end

local function notify(src, msg, time)
    PRLF_NotifyAdvanced(src, 'Mes missions', 'Menu illégal', msg, MC.NotifLogo or 'parislife.png', time or 9000)
end

local function isReady(m)
    return (m.cooldownLeft or 0) <= 0 and (m.policeOnline or 0) >= (m.policeRequired or 0)
        and not (m.gps and m.gps.kind == 'nearest' and (not m.gps.points or #m.gps.points == 0))
end

lib.callback.register('prlf:missions:get', function(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    local list = BuildMissions(src)
    local done = xPlayer and getProgress(xPlayer.identifier) or {}
    for _, m in ipairs(list) do m.done = done[m.id] == true end
    local count = 0
    for _, m in ipairs(list) do if m.done then count = count + 1 end end
    return { list = list, challenge = { done = count, total = #list, bonus = BONUS } }
end)

-- état précédent de chaque mission, par joueur : { [id] = { left, doneLeft } }
local lastState = {}

local function checkPlayer(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not inGang(xPlayer) then lastState[src] = nil return end
    local list = BuildMissions(src, true)
    local prev = lastState[src]
    local now = {}
    local progress, changed = getProgress(xPlayer.identifier), false

    for _, m in ipairs(list) do
        local left = m.cooldownLeft or 0
        local doneLeft = m.doneLeft or left
        now[m.id] = { left = left, doneLeft = doneLeft }
        local p = prev and prev[m.id]
        if p then
            -- la mission vient d'être faite (son cooldown vient de démarrer)
            if p.doneLeft <= 0 and doneLeft > 0 and not progress[m.id] then
                progress[m.id] = true
                changed = true
                local n = 0
                for _ in pairs(progress) do n = n + 1 end
                if n < #list then
                    notify(src, ('~g~%s~s~ effectuée !\nDéfi : ~b~%d/%d~s~ missions. Termine-les toutes pour gagner ~g~%s €~s~ d\'argent sale.')
                        :format(m.label, n, #list, tostring(BONUS)))
                end
            end
            -- la mission est de nouveau disponible (son cooldown est terminé)
            if p.left > 0 and left <= 0 then
                notify(src, ('~g~%s~s~ est de nouveau disponible !\nOuvre le menu illégal (F7) > ~b~Mes missions~s~ pour placer le GPS.'):format(m.label))
            end
        end
    end

    -- toutes les missions faites : bonus
    if changed then
        local all = #list > 0
        for _, m in ipairs(list) do if not progress[m.id] then all = false break end end
        if all then
            xPlayer.addAccountMoney(BONUS_ACCOUNT, BONUS)
            progress = {}
            notify(src, ('~g~Bravo, tu as terminé toutes tes missions !~s~\nBonus : ~g~%s €~s~ d\'argent sale. Le défi recommence à zéro.'):format(tostring(BONUS)), 12000)
        end
        setProgress(xPlayer.identifier, progress)
    end

    lastState[src] = now
end

CreateThread(function()
    Wait(10000)
    local interval = (MC.CheckSeconds or 30) * 1000
    while true do
        -- seulement les joueurs avec un groupe illégal, répartis sur tout l'intervalle
        local players = {}
        for src, j2 in pairs(job2Of) do
            if inGang({ job2 = { name = j2 } }) then players[#players + 1] = src
            else lastState[src] = nil end
        end
        local step = #players > 0 and math.max(50, math.floor(interval / #players)) or interval
        for i = 1, #players do
            checkPlayer(players[i])
            Wait(step)
        end
        if #players == 0 then Wait(interval) end
    end
end)

-- 5 minutes après la connexion : « tu as des missions disponibles »
AddEventHandler('esx:playerLoaded', function(src)
    SetTimeout(LOGIN_DELAY, function()
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer or not inGang(xPlayer) then return end
        local ready = {}
        for _, m in ipairs(BuildMissions(src)) do
            if isReady(m) then ready[#ready + 1] = m.label end
        end
        if #ready == 0 then return end
        notify(src, ('Tu as ~g~%d mission%s disponible%s~s~ : %s.\nOuvre le menu illégal (F7) > ~b~Mes missions~s~.')
            :format(#ready, #ready > 1 and 's' or '', #ready > 1 and 's' or '', table.concat(ready, ', ')), 12000)
    end)
end)

AddEventHandler('playerDropped', function()
    lastState[source] = nil
end)

-- =====================================================================
--  ParislifeRP : GPS retiré du menu illégal (carte Trello « Menu illégal »).
--  prlf_positions_illegal (console uniquement) : sort la liste de toutes les
--  positions, prête à coller dans le salon référent illégal, et l'enregistre
--  dans PRLF_discordRPC/positions_illegal.txt
-- =====================================================================
RegisterCommand('prlf_positions_illegal', function(source)
    if source ~= 0 then
        print('^1[Missions] Commande refusée : console serveur uniquement.^7')
        return
    end
    staticCache = nil -- relit les configs à jour
    local S = getStatic()
    local out = {}
    local function add(s) out[#out + 1] = s end
    local function fmt(p) return ('%.2f, %.2f, %.2f'):format(p.x, p.y, p.z) end
    local function section(title, pts, label)
        if not pts or #pts == 0 then return end
        add('')
        add('**' .. title .. '** (' .. #pts .. ')')
        for i, p in ipairs(pts) do add(('- %s %d : `%s`'):format(label, i, fmt(p))) end
    end

    add('# Positions illégales - ParisLife RP')
    add('_Le GPS a été retiré du menu illégal (F7). Toutes les positions sont ici._')

    add('')
    add('**Points de blanchiment** (2)')
    add('- Blanchiment 1 : `551.19, -2043.13`')
    add('- Blanchiment 2 : `2193.31, 5596.78`')

    if S.atm then
        add('')
        add('**Braquage ATM** : n\'importe quel distributeur de la ville.')
    end
    section('Braquage LTD (caisses)', S.superette and S.superette.pts, 'Caisse')
    section('Kidnapping (contact)', S.kidnapping and S.kidnapping.pts, 'Contact')

    local C = PRLF_CONTAINER_ENV
    if C and C.config and C.config.pos then
        local pts = {}
        for _, v in ipairs(C.config.pos) do if v.pos and v.pos[1] then pts[#pts + 1] = vec(v.pos[1]) end end
        section('Conteneurs', pts, 'Conteneur')
    end

    if houseStarted() then
        local info = safe(function() return exports['skHouseRobbery']:GetMissionInfo(-1) end, nil)
        local pts = {}
        for _, p in ipairs((info and info.points) or {}) do
            if p.x then pts[#pts + 1] = vec(p) end
        end
        section('Cambriolages (maisons)', pts, 'Maison')
    end

    section('Go Fast Voiture (départ)', S.gofast and S.gofast.pts, 'Départ')
    section('Go Fast Bateau (départ)', S.gofast_bateau and S.gofast_bateau.pts, 'Départ')

    local text = table.concat(out, '\n')
    SaveResourceFile(GetCurrentResourceName(), 'positions_illegal.txt', text, -1)
    print('^3========== POSITIONS ILLÉGALES (à copier) ==========^7')
    print(text)
    print(('^2[Missions] %d lignes, enregistrées dans %s/positions_illegal.txt^7'):format(#out, GetCurrentResourceName()))
end, true)
