local C = Config.Alertes
if not C or not C.enabled then return end
local RES = GetCurrentResourceName()
local last, lastAll, alerts, seq = {}, {}, {}, 0

local policeJobs, secoursJobs = {}, {}
for _, org in pairs(Config.Orgs or {}) do
    for _, j in ipairs(org.jobs or {}) do policeJobs[j:lower()] = true end
end
for key, job in pairs((ConfigSec or {}).Jobs or {}) do
    secoursJobs[key:lower()] = true
    for _, a in ipairs(job.aliases or {}) do secoursJobs[a:lower()] = true end
end

local function groupOf(x)
    if not x then return nil end
    local job = x.getJob and x.getJob() or x.job
    local name = job and tostring(job.name):lower()
    local group = (policeJobs[name] and 'police') or (secoursJobs[name] and 'secours')
    if not group then return nil end
    if PV and PV.dutyIsOn and not PV.dutyIsOn(x.identifier, job.name) then return nil end
    return group
end

local function broadcast(kind, author, coords, street)
    local t = C.types[kind]
    local wanted = {}
    for _, g in ipairs(t.to) do wanted[g] = true end
    seq = seq + 1
    local data = { id = seq, time = t.time, label = t.label, author = author, street = street, color = t.color, sprite = t.sprite,
        urgent = t.urgent == true, x = coords.x, y = coords.y, z = coords.z }
    alerts[seq] = { wanted = wanted, resp = {}, count = 0, id = seq, label = t.label, street = street,
        x = coords.x, y = coords.y, urgent = t.urgent == true }
    alerts[seq - 50] = nil
    local services = {}
    for _, g in ipairs(t.to) do
        if g == 'police' then
            for key in pairs(Config.Jobs or {}) do services[#services + 1] = key end
        else
            services[#services + 1] = g
        end
    end
    ShadoLog('Alerte · ' .. t.label, street, nil, services)
    local function deliver(skip)
        for _, id in ipairs(GetPlayers()) do
            local x = ESX.GetPlayerFromId(tonumber(id))
            local job = x and (x.getJob and x.getJob() or x.job)
            if wanted[groupOf(x) or ''] and not skip[job.name] then
                TriggerClientEvent(RES .. ':alerte:show', tonumber(id), data)
            end
        end
    end
    if not t.auto then return deliver({}) end
    SetTimeout(3000, function()
        local skip = {}
        if GetResourceState('PRLF_discordRPC') == 'started' then
            pcall(function()
                skip = exports['PRLF_discordRPC']:RecentJobs({ x = coords.x, y = coords.y }) or {}
            end)
        end
        deliver(skip)
    end)
end

RegisterNetEvent(RES .. ':alerte:send', function(kind, street)
    local src = source
    local t = type(kind) == 'string' and C.types[kind]
    local x = ESX.GetPlayerFromId(src)
    if not t or not x then return end
    local coords = GetEntityCoords(GetPlayerPed(src))
    local now = os.time()
    street = tostring(street or ''):sub(1, 80)

    if t.auto then
        if not C.auto.enabled or kind == 'explosion' or groupOf(x) == 'police' then return end
        local key = kind .. x.identifier
        if now - (last[key] or 0) < math.max(t.cooldown or 0, 10) then return end
        if now - (lastAll[kind] or 0) < (t.serverCooldown or 0) then return end
        last[key], lastAll[kind] = now, now
        return broadcast(kind, nil, coords, street)
    end

    if groupOf(x) ~= t.from then return end
    if now - (last[x.identifier] or 0) < C.cooldown then
        return PV.toast(src, 'Alerte déjà envoyée, patientez.', 'warn', 'Alerte')
    end
    last[x.identifier] = now
    broadcast(kind, x.getName(), coords, street)
end)

AddEventHandler('explosionEvent', function(_, ev)
    local t = C.types.explosion
    if not t or not C.auto.enabled then return end
    for _, ignored in ipairs(C.ignoredExplosions) do
        if ev.explosionType == ignored then return end
    end
    local now = os.time()
    if now - (lastAll.explosion or 0) < (t.serverCooldown or 0) then return end
    lastAll.explosion = now
    broadcast('explosion', nil, vector3(ev.posX, ev.posY, ev.posZ), '')
end)

RegisterNetEvent(RES .. ':alerte:respond', function(id)
    local src = source
    local al = alerts[id]
    local x = ESX.GetPlayerFromId(src)
    if not al or not x or not al.wanted[groupOf(x) or ''] or al.resp[x.identifier] then return end
    if groupOf(x) == 'police' then
        if not PV.cicAlertTake then return PV.toast(src, 'Centre opérationnel indisponible.', 'warn', 'Alerte') end
        local ok, msg = PV.cicAlertTake(x.identifier, al)
        if not ok then return PV.toast(src, msg, 'warn', 'Alerte') end
    else
        PV.statusSet(x.identifier, 'occupe')
    end
    al.resp[x.identifier] = true
    ShadoLog('Alerte prise · ' .. al.label, x.getName(), nil, ShadoServiceOf(src))
    TriggerClientEvent(RES .. ':alerte:taken', src, id)
    al.count = al.count + 1
    for _, pid in ipairs(GetPlayers()) do
        if al.wanted[groupOf(ESX.GetPlayerFromId(tonumber(pid))) or ''] then
            TriggerClientEvent(RES .. ':alerte:count', tonumber(pid), id, al.count, x.getName())
        end
    end
end)

lib.callback.register(RES .. ':alerte:group', function(src) return groupOf(ESX.GetPlayerFromId(src)) end)

-- Pont avec le dispatch perso (PRLF_discordRPC) : prise d'un appel avec [E]
-- Retourne true si l'appel peut être pris, sinon false + la raison.
exports('PrendreAppel', function(src, appel)
    local x = ESX.GetPlayerFromId(src)
    local group = groupOf(x)
    if not group then return true end
    if group ~= 'police' then
        PV.statusSet(x.identifier, 'occupe')
        return true
    end
    if not PV.cicAlertTake then return true end
    local c = appel.coords or {}
    local ok, msg = PV.cicAlertTake(x.identifier, { id = 'prlf' .. tostring(appel.id), label = appel.title, street = '',
        x = c.x, y = c.y, urgent = appel.priority == 'high' })
    if not ok then return false, msg end
    ShadoLog('Appel pris · ' .. tostring(appel.title), x.getName(), nil, ShadoServiceOf(src))
    return true
end)
