-- =====================================================================
--  ParislifeRP : file d'attente des logs Discord de wolf-admin
--  - les messages sont envoyés un par un, par webhook (pas de rafale)
--  - si Discord refuse (trop de messages / erreur), on réessaie
--  - si un webhook ne marche plus (supprimé / invalide), alerte console
--  Tous les logs de wolf-admin passent par ici, sans rien changer ailleurs.
-- =====================================================================
local RawHttp = PerformHttpRequest

local SPACING_MS  = 700   -- délai minimum entre deux messages d'un même webhook
local MAX_RETRIES = 6     -- erreurs Discord / réseau avant abandon
local MAX_QUEUE   = 500   -- sécurité mémoire

local queues, running = {}, {}
local lastAlert = {}

local function ShortUrl(url)
    return (url:gsub("(webhooks/%d+/).*", "%1***"))
end

local function Alert(url, msg)
    local now = os.time()
    if lastAlert[url] and now - lastAlert[url] < 60 then return end
    lastAlert[url] = now
    print(("^1[WolfAdmin - Logs] %s (%s)^0"):format(msg, ShortUrl(url)))
end

local function Process(url)
    if running[url] then return end
    running[url] = true
    CreateThread(function()
        local q = queues[url]
        while q and #q > 0 do
            local job = q[1]
            local done, status, body, headers = false
            RawHttp(url, function(code, b, h) status, body, headers, done = code, b, h, true end,
                job.method, job.data, job.headers)

            local t = GetGameTimer()
            while not done and GetGameTimer() - t < 15000 do Wait(50) end

            if done and status and status >= 200 and status < 300 then
                table.remove(q, 1)
                if job.cb then pcall(job.cb, status, body, headers) end
                Wait(SPACING_MS)
            elseif status == 429 then
                -- trop de messages : Discord indique combien de temps attendre
                local wait = 2000
                local ok, decoded = pcall(json.decode, body or "")
                if ok and decoded and decoded.retry_after then
                    wait = math.floor((tonumber(decoded.retry_after) or 2) * 1000) + 250
                end
                Wait(math.min(wait, 60000))
            elseif status == 401 or status == 403 or status == 404 then
                Alert(url, ("Webhook Discord invalide ou supprimé (erreur %s) : ces logs sont PERDUS, remplace le lien dans shared/server.lua"):format(status))
                table.remove(q, 1)
                if job.cb then pcall(job.cb, status, body, headers) end
            else
                -- erreur Discord / réseau : on réessaie un peu plus tard
                job.tries = (job.tries or 0) + 1
                if job.tries >= MAX_RETRIES then
                    Alert(url, ("Log Discord abandonné après %d essais (dernière erreur %s)"):format(job.tries, tostring(status)))
                    table.remove(q, 1)
                    if job.cb then pcall(job.cb, status, body, headers) end
                else
                    Wait(2000 * job.tries)
                end
            end
        end
        running[url] = false
    end)
end

-- Remplace l'envoi HTTP pour les webhooks Discord uniquement
PerformHttpRequest = function(url, cb, method, data, headers, options)
    if type(url) == "string" and url:find("discord%.com/api/webhooks/") or (type(url) == "string" and url:find("discordapp%.com/api/webhooks/")) then
        queues[url] = queues[url] or {}
        if #queues[url] >= MAX_QUEUE then
            Alert(url, "File d'attente des logs pleine : des logs sont ignorés")
            return
        end
        table.insert(queues[url], { cb = cb, method = method or "POST", data = data or "", headers = headers or {} })
        Process(url)
        return
    end
    return RawHttp(url, cb, method, data, headers, options)
end

print("[WolfAdmin] File d'attente des logs Discord active")
