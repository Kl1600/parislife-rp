ESX = exports['es_extended']:getSharedObject()
RES = GetCurrentResourceName()

T = {
    ready = false,
    vehicles = {}, vehOrder = {},
    posts = {}, postOrder = {},
    inters = {},
    calls = {}, callSeq = 0,
    fires = {}, fireSeq = 0,
    stationnaires = {},
    settings = { stationnaireEnabled = ConfigSec.Stationnaire.Enabled == true },
    hydrants = 0,
    annonces = {},
    userColumns = {},
}
Actions = {}

local syncPending = false

function Now() return os.time() end

function Str(v, max)
    if type(v) ~= 'string' and type(v) ~= 'number' then return '' end
    v = tostring(v):gsub('^%s+', ''):gsub('%s+$', '')
    max = max or 255
    if #v > max then
        v = v:sub(1, max)
        while #v > 0 and not utf8.len(v) do v = v:sub(1, -2) end
    end
    return v
end

function List(v) return type(v) == 'table' and v or {} end

function Coords(c)
    if not c then return nil end
    local x, y = tonumber(c.x), tonumber(c.y)
    if not x or not y or math.abs(x) > 20000 or math.abs(y) > 20000 then return nil end
    return { x = x, y = y, z = tonumber(c.z) or 0.0 }
end

function Contains(list, value)
    for _, v in ipairs(list or {}) do if v == value then return true end end
    return false
end

function Ok(extra)
    local r = extra or {}
    r.ok = true
    return r
end

function Fail(msg) return { ok = false, msg = msg } end

function Decode(s)
    if type(s) ~= 'string' or s == '' then return {} end
    local ok, v = pcall(json.decode, s)
    return ok and type(v) == 'table' and v or {}
end

function JobKey(name)
    local key = ConfigSec.FindJob(name)
    return key
end

function JobNames(key)
    local cfg = ConfigSec.Jobs[key]
    local out, seen = {}, {}
    local function add(n) if not seen[n] then seen[n] = true; out[#out + 1] = n end end
    add(key)
    for _, a in ipairs(cfg and cfg.aliases or {}) do add(a) end
    return out
end

function Agent(src)
    local x = ESX.GetPlayerFromId(src)
    if not x or not x.job then return nil end
    local key, cfg = ConfigSec.FindJob(x.job.name)
    if not key then return nil end
    local grade = tonumber(x.job.grade) or 0
    local bossMin = PV.bossGrade(x.job.name)
    local boss = Contains(ConfigSec.BossGrades, x.job.grade_name) or (bossMin ~= nil and grade >= bossMin)
    return {
        src = src, x = x,
        identifier = x.identifier,
        name = x.getName(),
        jobKey = key, jobName = x.job.name,
        grade = grade, gradeLabel = x.job.grade_label or '',
        isBoss = boss,
        isManager = boss or grade >= (ConfigSec.ManagerMinGrade or 3),
        canMedical = cfg.canAccessMedical == true,
        canPatients = cfg.canAccessPatients == true,
        canIncendie = cfg.canAccessIncendie == true,
    }
end

function Agents(jobKey)
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        local a = Agent(tonumber(id))
        if a and (not jobKey or a.jobKey == jobKey) then out[#out + 1] = a end
    end
    return out
end

function OnlineByIdentifier()
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        local x = ESX.GetPlayerFromId(tonumber(id))
        if x then out[x.identifier] = tonumber(id) end
    end
    return out
end

function IsStationnaire(a)
    local s = T.stationnaires[a.src]
    return s ~= nil and s.job == a.jobKey
end

function CanManage(a) return a.isManager or IsStationnaire(a) end

function Notify(src, msg, kind)
    TriggerClientEvent(RES .. ':sec:client:notify', src, msg, kind or 'inform')
end

function Bip(identifiers, data)
    local online, n, done = OnlineByIdentifier(), 0, {}
    for _, ident in ipairs(identifiers) do
        local src = online[ident]
        if src and not done[src] then
            done[src] = true
            n = n + 1
            TriggerClientEvent(RES .. ':sec:client:bip', src, data)
            if data.title ~= 'RENFORT' then LBP.notify(src, data.title or 'BIP', data.message) end
        end
    end
    return n
end

function ServiceIdentifiers(jobKey)
    local out = {}
    for _, a in ipairs(Agents(jobKey)) do out[#out + 1] = a.identifier end
    return out
end

for _, v in ipairs(ConfigSec.Vehicles) do
    T.vehicles[v.id] = {
        id = v.id, label = v.label, type = v.type, job = JobKey(v.job), caserne = v.caserne, sound = v.sound,
        status = 1, intervention = nil,
        crew = { chef = nil, conducteur = nil, equipiers = {} }, astreinte = {},
    }
    T.vehOrder[#T.vehOrder + 1] = v.id
end
for _, p in ipairs(ConfigSec.GardePosts) do
    T.posts[p.id] = { id = p.id, label = p.label, job = JobKey(p.job), armement = {}, astreinte = {} }
    T.postOrder[#T.postOrder + 1] = p.id
end

function CrewList(v)
    local out = {}
    if v.crew.chef then out[#out + 1] = v.crew.chef end
    if v.crew.conducteur then out[#out + 1] = v.crew.conducteur end
    for _, m in ipairs(v.crew.equipiers) do out[#out + 1] = m end
    return out
end

function Identifiers(list)
    local out = {}
    for _, m in ipairs(list) do out[#out + 1] = m.identifier end
    return out
end

function SaveGarde()
    local data = { vehicles = {}, posts = {}, settings = T.settings }
    for id, v in pairs(T.vehicles) do
        data.vehicles[id] = { status = v.status, intervention = v.intervention, crew = v.crew, astreinte = v.astreinte }
    end
    for id, p in pairs(T.posts) do data.posts[id] = { armement = p.armement, astreinte = p.astreinte } end
    MySQL.prepare.await('REPLACE INTO shado_sec_kv (k, v) VALUES (?, ?)', { 'garde', json.encode(data) })
end

local function members(list, online)
    local out = {}
    for _, m in ipairs(list) do out[#out + 1] = { identifier = m.identifier, name = m.name, online = online[m.identifier] ~= nil } end
    return out
end

function InterView(i, jobKey)
    local o = {}
    for k, v in pairs(i) do o[k] = v end
    o.own = i.job == jobKey
    return o
end

function SharedWith(from, to)
    local s = ConfigSec.SharedAlerts
    return s ~= nil and s.Enabled and from ~= to and Contains(s.Services, from) and Contains(s.Services, to)
end

function CanSee(i, jobKey)
    return i.job == jobKey or (i.renforts or {})[jobKey] ~= nil or (i.partage or {})[jobKey] == true
end

function BuildState(a, online)
    online = online or OnlineByIdentifier()
    local job = a.jobKey
    local st = {
        vehicles = {}, posts = {}, interventions = {}, calls = {}, stationnaires = {}, others = {}, fires = {},
        annonces = {}, settings = T.settings, hydrants = T.hydrants,
    }
    for _, id in ipairs(T.vehOrder) do
        local v = T.vehicles[id]
        if v.job == job then
            local crew = { equipiers = members(v.crew.equipiers, online) }
            if v.crew.chef then crew.chef = members({ v.crew.chef }, online)[1] end
            if v.crew.conducteur then crew.conducteur = members({ v.crew.conducteur }, online)[1] end
            st.vehicles[#st.vehicles + 1] = {
                id = v.id, label = v.label, type = v.type, job = v.job, caserne = v.caserne,
                status = v.status, intervention = v.intervention, crew = crew, astreinte = members(v.astreinte, online),
            }
        end
    end
    for _, id in ipairs(T.postOrder) do
        local p = T.posts[id]
        if p.job == job then
            st.posts[#st.posts + 1] = { id = p.id, label = p.label, armement = members(p.armement, online), astreinte = members(p.astreinte, online) }
        end
    end
    local seen = {}
    for _, i in pairs(T.inters) do
        if CanSee(i, job) then
            st.interventions[#st.interventions + 1] = InterView(i, job)
            for _, vid in ipairs(i.vehicles) do
                local v = T.vehicles[vid]
                if v and v.job ~= job and not seen[vid] then
                    seen[vid] = true
                    st.others[#st.others + 1] = { id = v.id, job = v.job, label = v.label, type = v.type, status = v.status, intervention = v.intervention, crewCount = #CrewList(v) }
                end
            end
        end
    end
    table.sort(st.interventions, function(x, y) return x.id > y.id end)
    for _, c in ipairs(T.calls) do if c.job == job or (ConfigSec.SharedAlerts and ConfigSec.SharedAlerts.Calls and SharedWith(c.job, job)) then st.calls[#st.calls + 1] = c end end
    for _, s in pairs(T.stationnaires) do if s.job == job then st.stationnaires[#st.stationnaires + 1] = { src = s.src, name = s.name } end end
    for _, an in ipairs(T.annonces) do if an.job == job then st.annonces[#st.annonces + 1] = an end end
    if a.canIncendie then
        for _, f in ipairs(T.fires) do st.fires[#st.fires + 1] = f end
    end
    return st
end

function Sync()
    if syncPending then return end
    syncPending = true
    SetTimeout(150, function()
        syncPending = false
        local online = OnlineByIdentifier()
        for _, a in ipairs(Agents()) do
            TriggerClientEvent(RES .. ':sec:client:sync', a.src, BuildState(a, online))
        end
    end)
end

function ClientConfig()
    local casernes = {}
    for k, c in pairs(ConfigSec.Casernes) do
        casernes[k] = { label = c.label, job = JobKey(c.job), x = c.coords.x, y = c.coords.y }
    end
    local jobs = {}
    for k, j in pairs(ConfigSec.Jobs) do
        jobs[k] = {
            label = j.label, shortLabel = j.shortLabel, logo = j.logo, headerTitle = j.headerTitle, staLabel = j.staLabel,
            canAccessMedical = j.canAccessMedical, theme = j.theme,
        }
    end
    return {
        statusList = ConfigSec.StatusList, availableStatus = ConfigSec.AvailableStatus, conduites = ConfigSec.Conduites,
        vehicleTypes = ConfigSec.VehicleTypes, casernes = casernes, jobs = jobs, motifs = ConfigSec.Motifs,
        priorites = ConfigSec.Priorites, demandeurs = ConfigSec.Demandeurs, sounds = ConfigSec.Sounds, defaultSound = ConfigSec.DefaultSound,
        bipSound = ConfigSec.BipSound, bipVolume = ConfigSec.BipVolume, callSound = ConfigSec.CallSound,
        interPopupTime = ConfigSec.InterPopupTime, mapPOI = ConfigSec.MapPOI, medical = ConfigSec.Medical,
        incendie = { enabled = ConfigSec.Incendie.Enabled, job = ConfigSec.Incendie.Job, categories = ConfigSec.Incendie.Categories },
    }
end

Actions.init = function(a)
    return Ok({
        me = {
            src = a.src, identifier = a.identifier, name = a.name, jobKey = a.jobKey, grade = a.grade, gradeLabel = a.gradeLabel,
            isBoss = a.isBoss, isManager = a.isManager, canMedical = a.canMedical, canPatients = a.canPatients, canIncendie = a.canIncendie,
        },
        config = ClientConfig(),
        account = SecAccount(a),
        state = BuildState(a),
    })
end

local TABLES = {
    'CREATE TABLE IF NOT EXISTS shado_sec_kv (k VARCHAR(40) PRIMARY KEY, v LONGTEXT)',
    [[CREATE TABLE IF NOT EXISTS shado_sec_interventions (
        id INT AUTO_INCREMENT PRIMARY KEY, numero VARCHAR(20), job VARCHAR(40), status VARCHAR(12),
        motif VARCHAR(160), adresse VARCHAR(255), created_at BIGINT, closed_at BIGINT NULL, data LONGTEXT,
        INDEX (status), INDEX (created_at))]],
    [[CREATE TABLE IF NOT EXISTS shado_sec_bilans (
        id INT AUTO_INCREMENT PRIMARY KEY, intervention_id INT NULL, numero VARCHAR(20) NULL, dossier_id INT NULL,
        victime VARCHAR(120), author VARCHAR(80), job VARCHAR(40), created_at BIGINT, data LONGTEXT, INDEX (created_at))]],
    [[CREATE TABLE IF NOT EXISTS shado_sec_fiches (
        id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(10), categorie VARCHAR(20), intervention_id INT NULL,
        numero VARCHAR(20) NULL, adresse VARCHAR(255), author VARCHAR(80), created_at BIGINT, data LONGTEXT)]],
    [[CREATE TABLE IF NOT EXISTS shado_sec_dossiers (
        id INT AUTO_INCREMENT PRIMARY KEY, nom VARCHAR(60), prenom VARCHAR(60), dob VARCHAR(20), sexe VARCHAR(10),
        groupe VARCHAR(10), telephone VARCHAR(30), allergies TEXT, antecedents TEXT, created_at BIGINT)]],
    [[CREATE TABLE IF NOT EXISTS shado_sec_documents (
        id INT AUTO_INCREMENT PRIMARY KEY, dossier_id INT, type VARCHAR(20), doctor VARCHAR(100), created_at BIGINT, data LONGTEXT, INDEX (dossier_id))]],
    'CREATE TABLE IF NOT EXISTS shado_sec_hydrants (id INT AUTO_INCREMENT PRIMARY KEY, label VARCHAR(80), x DOUBLE, y DOUBLE, z DOUBLE)',
    'CREATE TABLE IF NOT EXISTS shado_sec_annonces (id INT AUTO_INCREMENT PRIMARY KEY, job VARCHAR(40), title VARCHAR(120), content TEXT, author VARCHAR(80), created_at BIGINT)',
}

function LoadAll()
    for _, q in ipairs(TABLES) do MySQL.query.await(q) end

    local saved = Decode(MySQL.scalar.await('SELECT v FROM shado_sec_kv WHERE k = ?', { 'garde' }))
    if saved.settings and saved.settings.stationnaireEnabled ~= nil then T.settings.stationnaireEnabled = saved.settings.stationnaireEnabled end

    for _, row in ipairs(MySQL.query.await("SELECT id, data FROM shado_sec_interventions WHERE status <> 'cloturee'") or {}) do
        local i = Decode(row.data)
        i.id = row.id
        for _, k in ipairs({ 'vehicles', 'agents', 'timeline', 'pending', 'renforts' }) do i[k] = i[k] or {} end
        T.inters[row.id] = i
    end

    for id, s in pairs(saved.vehicles or {}) do
        local v = T.vehicles[id]
        if v then
            v.status = tonumber(s.status) or 1
            v.intervention = (s.intervention and T.inters[s.intervention]) and s.intervention or nil
            v.crew = { chef = s.crew and s.crew.chef, conducteur = s.crew and s.crew.conducteur, equipiers = List(s.crew and s.crew.equipiers) }
            v.astreinte = List(s.astreinte)
        end
    end
    for id, s in pairs(saved.posts or {}) do
        local p = T.posts[id]
        if p then p.armement, p.astreinte = List(s.armement), List(s.astreinte) end
    end

    T.hydrants = tonumber(MySQL.scalar.await('SELECT COUNT(*) FROM shado_sec_hydrants')) or 0
    T.annonces = MySQL.query.await('SELECT id, job, title, content, author, created_at FROM shado_sec_annonces ORDER BY id DESC LIMIT 60') or {}

    for _, c in ipairs(MySQL.query.await('SHOW COLUMNS FROM users') or {}) do T.userColumns[c.Field] = true end
    T.ready = true
end
