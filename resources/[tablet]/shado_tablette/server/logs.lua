local C = ConfigDiscord or {}
local queues = {}                      -- une file par webhook

local function filled(url) return type(url) == 'string' and url ~= '' end

function ShadoLogActive()
    if filled(C.webhook) then return true end
    for _, url in pairs(C.services or {}) do
        if filled(url) then return true end
    end
    return false
end

-- Retient quel joueur a déclenché l'action en cours, pour retrouver son service
local actor = setmetatable({}, { __mode = 'k' })
local function track(register)
    return function(name, fn, ...)
        return register(name, function(src, ...)
            actor[coroutine.running()] = src
            return fn(src, ...)
        end, ...)
    end
end
ESX.RegisterServerCallback = track(ESX.RegisterServerCallback)
if lib and lib.callback then
    local cb = lib.callback
    local original = cb.register
    cb.register = track(original)
end

local function serviceOf(job)
    job = tostring(job or ''):lower()
    for key, jobs in pairs(Config.Jobs or {}) do
        for _, j in ipairs(jobs) do
            if j:lower() == job then return key end
        end
    end
    for key, def in pairs((ConfigSec or {}).Jobs or {}) do
        if key:lower() == job then return 'secours' end
        for _, a in ipairs(def.aliases or {}) do
            if a:lower() == job then return 'secours' end
        end
    end
    if job == tostring((ConfigUrssaf or {}).Job or ''):lower() then return 'prefecture' end
    for j in pairs((Config.Justice or {}).jobs or {}) do
        if tostring(j):lower() == job then return 'justice' end
    end
end

function ShadoServiceOf(src)
    local x = src and ESX.GetPlayerFromId(src)
    local job = x and (x.getJob and x.getJob() or x.job)
    return job and serviceOf(job.name)
end

local function clean(s, max)
    s = tostring(s or ''):gsub('@', '@\226\128\139')
    if #s > max then
        local cut = max - 3
        -- ne pas couper un caractère accentué en deux
        while cut > 0 and (s:byte(cut + 1) or 0) >= 128 and (s:byte(cut + 1) or 0) < 192 do cut = cut - 1 end
        s = s:sub(1, cut) .. '…'
    end
    return s
end

local function push(url, entry)
    local q = queues[url] or {}
    queues[url] = q
    if #q < 500 then q[#q + 1] = entry end
end

-- service : 'police', 'secours'… ou une liste ; sans précision, celui du joueur qui agit
function ShadoLog(title, description, fields, service)
    if not ShadoLogActive() then return end
    local desc = tostring(description or '')
    for _, f in ipairs(fields or {}) do desc = desc .. '\n**' .. tostring(f.name) .. '** : ' .. tostring(f.value) end
    local entry = { title = clean(title, 100), description = clean(desc, 500), color = C.couleur or 3447003,
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') }
    if service == nil then service = ShadoServiceOf(actor[coroutine.running()]) end
    local urls = {}
    if filled(C.webhook) then urls[C.webhook] = true end
    for _, s in ipairs(type(service) == 'table' and service or { service }) do
        local url = (C.services or {})[s]
        if filled(url) then urls[url] = true end
    end
    for url in pairs(urls) do push(url, entry) end
end

-- Envoi groupé (5 logs par message, 1 message toutes les 2,5 s par webhook)
CreateThread(function()
    while true do
        Wait(2500)
        local due = {}
        for url, q in pairs(queues) do
            if #q > 0 then due[#due + 1] = url end
        end
        for _, url in ipairs(due) do
            local q, batch = queues[url], {}
            while #q > 0 and #batch < 5 do batch[#batch + 1] = table.remove(q, 1) end
            PerformHttpRequest(url, function(code)
                if code == 429 then
                    for i = #batch, 1, -1 do table.insert(q, 1, batch[i]) end
                elseif code and code >= 400 then
                    print('^3[logs] Webhook Discord : HTTP ' .. tostring(code) .. '^7')
                end
            end, 'POST', json.encode({ username = C.nom, embeds = batch, allowed_mentions = { parse = {} } }),
                { ['Content-Type'] = 'application/json' })
        end
    end
end)
