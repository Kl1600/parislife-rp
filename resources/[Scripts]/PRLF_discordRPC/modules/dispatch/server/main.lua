-- =====================================================================
--  Appels police : remplace exports["lb-tablet"]:AddDispatch
--  Même format de données que lb-tablet :
--    { job, priority, title, description, code, location = { label, coords }, time }
--  Utilisation :
--    dans PRLF_discordRPC : PRLF_AddDispatch({ ... })
--    depuis une autre ressource : exports['PRLF_discordRPC']:AddDispatch({ ... })
--  Un appel envoyé à plusieurs métiers (pn, gn, police) en même temps
--  ne forme qu'un seul appel : une seule personne peut le prendre.
-- =====================================================================
Core.RegisterModule("dispatch", "server")

local calls, nextId = {}, 0

-- même appel envoyé à un autre métier dans les 5 secondes : on regroupe
local function findSameCall(title, c)
    local now = os.time()
    for id, call in pairs(calls) do
        if call.title == title and now - call.createdAt <= 5
            and #(vector3(call.coords.x, call.coords.y, call.coords.z) - vector3(c.x, c.y, c.z)) < 5.0 then
            return id, call
        end
    end
end

local function AddDispatch(data)
    if type(data) ~= 'table' or not data.job then return end
    local loc = data.location or {}
    local c = loc.coords
    if not c then return end
    local title = data.title or 'Appel'
    local duration = tonumber(data.time) or 600

    local id, call = findSameCall(title, c)
    if not call then
        nextId = nextId + 1
        id = nextId
        call = { title = title, jobs = {}, coords = { x = c.x + 0.0, y = c.y + 0.0, z = c.z + 0.0 },
                 createdAt = os.time(), expires = os.time() + duration, takenBy = nil,
                 priority = data.priority or 'medium' }
        calls[id] = call
    end
    if call.jobs[data.job] then return id end
    call.jobs[data.job] = true

    -- ParislifeRP : l'appel arrive aussi dans la tablette shado
    -- (police / gendarmerie / municipale, sinon secours : pompiers, SAMU)
    if GetResourceState('shado_tablette') == 'started' then
        local info = { title = title, description = data.description or '', priority = data.priority or 'medium',
            coords = call.coords, address = loc.label or '' }
        local ok, err = pcall(function()
            if not exports['shado_tablette']:DispatchCall(id, data.job, info) then
                exports['shado_tablette']:DispatchSecours(id, data.job, info)
            end
        end)
        if not ok then print(('[dispatch] envoi vers shado_tablette impossible : %s'):format(err)) end
    end

    local payload = {
        id = id,
        job = data.job,
        title = title,
        description = data.description or '',
        code = data.code or '',
        priority = data.priority or 'medium',
        coords = call.coords,
        time = duration,
    }
    for _, xPlayer in pairs(ESX.GetExtendedPlayers('job', data.job)) do
        TriggerClientEvent('prlf_dispatch:call', xPlayer.source, payload)
    end
    -- ParislifeRP : envoie aussi l'appel aux métiers liés (ex. police -> municipale), même appel partagé
    local extra = ((Config.Dispatch or {}).AlsoNotify or {})[data.job]
    for _, job2 in ipairs(extra or {}) do
        if not call.jobs[job2] then
            local copy = {}
            for k, v in pairs(data) do copy[k] = v end
            copy.job = job2
            AddDispatch(copy)
        end
    end
    return id
end

PRLF_AddDispatch = AddDispatch
exports('AddDispatch', AddDispatch)

RegisterNetEvent('prlf_dispatch:accept', function(id)
    local src = source
    id = tonumber(id)
    local call = calls[id]
    if not call or os.time() > call.expires then
        return TriggerClientEvent('prlf_dispatch:refused', src, id, nil)
    end
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not call.jobs[xPlayer.job.name] then return end

    if call.takenBy then
        return TriggerClientEvent('prlf_dispatch:refused', src, id, call.takenBy)
    end

    -- ParislifeRP : la tablette shado valide la prise de l'appel (service, intervention en cours...)
    if GetResourceState('shado_tablette') == 'started' then
        local ok, canTake, reason = pcall(function()
            return exports['shado_tablette']:PrendreAppel(src, { id = id, title = call.title, coords = call.coords, priority = call.priority })
        end)
        if ok and canTake == false then
            return TriggerClientEvent('prlf_dispatch:refused', src, id, nil, reason or 'Impossible de prendre cet appel.')
        end
    end

    call.takenBy = ('%s (%s)'):format(xPlayer.getName(), xPlayer.job.label or xPlayer.job.name)
    TriggerClientEvent('prlf_dispatch:accepted', src, id)
    if GetResourceState('shado_tablette') == 'started' then
        pcall(function() exports['shado_tablette']:DispatchTaken(id, call.takenBy) end)
    end

    for job in pairs(call.jobs) do
        for _, other in pairs(ESX.GetExtendedPlayers('job', job)) do
            if other.source ~= src then
                TriggerClientEvent('prlf_dispatch:taken', other.source, id, call.takenBy, call.title)
            end
        end
    end
end)

-- nettoyage des appels expirés
CreateThread(function()
    while true do
        Wait(60000)
        local now = os.time()
        for id, call in pairs(calls) do
            if now > call.expires then calls[id] = nil end
        end
    end
end)
