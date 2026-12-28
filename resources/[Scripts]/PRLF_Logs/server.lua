-- =====================================================================
--  PRLF_Logs : tous les logs staff passent par ici.
--
--  Les liens des webhooks ne sont JAMAIS dans le code (le dépôt GitHub est public).
--  Ils sont dans server.cfg, une ligne par salon :
--      set prlf_logs_connexions "https://discord.com/api/webhooks/..."
--
--  Utilisation dans un script (même forme que PerformHttpRequest) :
--      exports.PRLF_Logs:Post('police', nil, 'POST', json.encode({ embeds = {...} }), headers)
--  ou plus simple :
--      exports.PRLF_Logs:Send('police', 'Titre', 'Texte', couleur)
-- =====================================================================

-- salons du Discord de logs : nom technique = libellé + couleur par défaut
local THEMES = {
    connexions = { label = 'Connexions',    color = 0x3498DB },
    staff      = { label = 'Staff',         color = 0x9B59B6 },
    jobs       = { label = 'Entreprises',   color = 0x2ECC71 },
    boutique   = { label = 'Boutique',      color = 0xF1C40F },
    inventaire = { label = 'Inventaire',    color = 0x95A5A6 },
    police     = { label = 'Police',        color = 0x2E86DE },
    ems        = { label = 'EMS / Pompiers', color = 0xE74C3C },
    illegal    = { label = 'Illégal',       color = 0x8E44AD },
    braquages  = { label = 'Braquages',     color = 0xE67E22 },
    commerces  = { label = 'Commerces',     color = 0x1ABC9C },
    evenements = { label = 'Événements',    color = 0xFF66CC },
    telephone  = { label = 'Téléphone',     color = 0x7F8C8D },
}

local FOOTER = 'ParisLife RP'
local SEND_INTERVAL = 1200 -- ms entre deux messages sur le même salon (limite Discord)

local function urlFor(theme)
    return GetConvar('prlf_logs_' .. theme, '')
end

local missingWarned = {}

-- ----------------------------------------------------------------- mise en forme
local function clip(s, max)
    s = tostring(s or '')
    if #s > max then s = s:sub(1, max - 3) .. '...' end
    return s
end

local function noPings(s)
    if type(s) ~= 'string' then return s end
    return (s:gsub('@everyone', 'everyone'):gsub('@here', 'here'))
end

local function cleanEmbed(e, theme)
    if type(e) ~= 'table' then return nil end
    local out = {
        title = e.title and clip(noPings(e.title):gsub('%*%*', ''), 256) or nil,
        description = e.description and clip(noPings(e.description), 4000) or nil,
        color = tonumber(e.color) or THEMES[theme].color,
        footer = { text = FOOTER .. ' • ' .. THEMES[theme].label },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        thumbnail = e.thumbnail,
        image = e.image,
        url = e.url,
    }
    if type(e.fields) == 'table' then
        out.fields = {}
        for _, f in ipairs(e.fields) do
            if type(f) == 'table' and f.value ~= nil and tostring(f.value) ~= '' and #out.fields < 25 then
                out.fields[#out.fields + 1] = {
                    name = clip(noPings(f.name or '-'), 256),
                    value = clip(noPings(f.value), 1024),
                    inline = f.inline and true or false,
                }
            end
        end
        if #out.fields == 0 then out.fields = nil end
    end
    if not out.title and not out.description and not out.fields then return nil end
    return out
end

local function normalize(theme, body)
    local data = body
    if type(body) == 'string' then
        local ok, decoded = pcall(json.decode, body)
        data = ok and decoded or { content = body }
    end
    if type(data) ~= 'table' then return nil end

    local embeds = {}
    local list = data.embeds
    if type(list) == 'table' and list.title == nil and list.description == nil and list.fields == nil then
        for _, e in ipairs(list) do embeds[#embeds + 1] = cleanEmbed(e, theme) end
    elseif type(list) == 'table' then
        embeds[1] = cleanEmbed(list, theme) -- un seul embed passé sans tableau
    end
    -- message texte seul -> mis dans un embed pour que tout ait la même forme
    if #embeds == 0 and data.content and tostring(data.content) ~= '' then
        embeds[1] = cleanEmbed({ description = data.content }, theme)
    end
    if #embeds == 0 then return nil end
    while #embeds > 10 do table.remove(embeds) end

    return {
        username = 'ParisLife • ' .. THEMES[theme].label,
        embeds = embeds,
        allowed_mentions = { parse = {} }, -- jamais de @everyone dans les logs
    }
end

-- ----------------------------------------------------------------- file d'envoi
local queues = {}
local function pump(url)
    local q = queues[url]
    if q.running then return end
    q.running = true
    CreateThread(function()
        while #q.items > 0 do
            local payload = table.remove(q.items, 1)
            local waitMs = SEND_INTERVAL
            local p = promise.new()
            PerformHttpRequest(url, function(status, _, headers)
                if status == 429 then
                    -- limite Discord : on remet le message en tête et on attend
                    table.insert(q.items, 1, payload)
                    local retry = tonumber(headers and (headers['Retry-After'] or headers['retry-after'])) or 2
                    waitMs = math.floor(retry * 1000) + 250
                elseif status and status >= 400 and status ~= 429 then
                    print(('^3[PRLF_Logs] Discord a refusé un log (code %s).^0'):format(status))
                end
                p:resolve()
            end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
            Citizen.Await(p)
            Wait(waitMs)
        end
        q.running = false
    end)
end

local function enqueue(url, payload)
    queues[url] = queues[url] or { items = {}, running = false }
    local q = queues[url]
    if #q.items >= 200 then table.remove(q.items, 1) end -- évite de saturer la mémoire
    q.items[#q.items + 1] = payload
    pump(url)
end

-- ----------------------------------------------------------------- exports
-- Même forme que PerformHttpRequest : Post(salon, callback, méthode, corps, en-têtes)
-- Si on passe une vraie URL (commence par http), le message part tel quel :
-- c'est réservé aux messages pour les joueurs (Discord principal).
local function Post(theme, cb, method, body, headers)
    if type(theme) ~= 'string' or theme == '' then return end

    if theme:sub(1, 4) == 'http' then
        PerformHttpRequest(theme, cb or function() end, method or 'POST', body, headers or { ['Content-Type'] = 'application/json' })
        return
    end

    if not THEMES[theme] then
        print(('^3[PRLF_Logs] Salon inconnu : %s^0'):format(theme))
        return
    end

    local url = urlFor(theme)
    if url == '' then
        if not missingWarned[theme] then
            missingWarned[theme] = true
            print(('^3[PRLF_Logs] Salon « %s » pas configuré : ajoute  set prlf_logs_%s "URL"  dans server.cfg^0'):format(theme, theme))
        end
        return
    end

    local payload = normalize(theme, body)
    if payload then enqueue(url, payload) end
    if cb then cb(204, '', {}) end
end

local function Send(theme, title, message, color, fields)
    Post(theme, nil, 'POST', { embeds = { { title = title, description = message, color = color, fields = fields } } })
end

exports('Post', Post)
exports('Send', Send)

-- ----------------------------------------------------------------- démarrage
CreateThread(function()
    Wait(2000)
    local ok, missing = 0, {}
    for theme in pairs(THEMES) do
        if urlFor(theme) ~= '' then ok = ok + 1 else missing[#missing + 1] = theme end
    end
    table.sort(missing)
    print(('^2[PRLF_Logs] %d salon(s) de logs configuré(s).^0'):format(ok))
    if #missing > 0 then
        print('^3[PRLF_Logs] Pas encore configurés : ' .. table.concat(missing, ', ') .. '^0')
    end
end)

-- test depuis la console : prlflogs_test police
RegisterCommand('prlflogs_test', function(source, args)
    if source ~= 0 then return end
    local theme = args[1]
    if not theme or not THEMES[theme] then
        local names = {}
        for k in pairs(THEMES) do names[#names + 1] = k end
        table.sort(names)
        return print('Utilisation : prlflogs_test <salon>  (' .. table.concat(names, ', ') .. ')')
    end
    Send(theme, 'Test des logs', 'Si tu vois ce message, le salon **' .. THEMES[theme].label .. '** fonctionne.')
    print('[PRLF_Logs] Message de test envoyé vers ' .. theme)
end, true)
