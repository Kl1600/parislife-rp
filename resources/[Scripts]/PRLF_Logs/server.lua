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
-- Salons du Discord de logs (ordre = ordre de création par PRLF_LogsSetup)
-- clé = nom technique (server.cfg : set prlf_logs_<clé> "URL"), name = nom du salon Discord
local THEMES_ORDER = {
    { key = 'deconnexion',         name = '❌・déconnexion',              label = 'Déconnexion',          color = 0xE74C3C, icon = '❌' },
    { key = 'nouveau_joueur',      name = '🆕・nouveau-joueur',           label = 'Nouveau joueur',       color = 0x3498DB, icon = '🆕' },
    { key = 'log_parislife',       name = '🔰・log-parislife',            label = 'Log Parislife',        color = 0x95A5A6, icon = '🔰' },
    { key = 'admin',               name = '❗・admin',                    label = 'Admin',                color = 0x9B59B6, icon = '🛡️' },
    { key = 'give_admin',          name = '❗・give-admin',               label = 'Give admin',           color = 0x9B59B6, icon = '🎁' },
    { key = 'wype',                name = '👷・wype-detecter',            label = 'Wype',                 color = 0x9B59B6, icon = '👷' },
    { key = 'snap',                name = '❗・snap',                     label = 'Captures staff',       color = 0x9B59B6, icon = '📸' },
    { key = 'taze',                name = '🤴・taze',                     label = 'Taze',                 color = 0x9B59B6, icon = '🤴' },
    { key = 'revive_log',          name = '🔰・revive-log',               label = 'Revive',               color = 0x2ECC71, icon = '💉' },
    { key = 'mort_log',            name = '🔰・mort-log',                 label = 'Morts',                color = 0xE74C3C, icon = '💀' },
    { key = 'combat_log',          name = '🔰・combat-log',               label = 'Combats',              color = 0xE67E22, icon = '⚔️' },
    { key = 'facture',             name = '🔰・facture',                  label = 'Factures',             color = 0x1ABC9C, icon = '🧾' },
    { key = 'amende_police',       name = '🔰・facture-amende-police',    label = 'Amendes police',       color = 0x2E86DE, icon = '🚨' },
    { key = 'pn_gn_armu',          name = '🔫・pn-gn-armu',               label = 'Armurerie PN / GN',    color = 0x2E86DE, icon = '🔫' },
    { key = 'armurerie',           name = '🔫・armurerie',                label = 'Armurerie',            color = 0xE67E22, icon = '🔫' },
    { key = 'feu_bspp',            name = '🔥・feu-bspp',                 label = 'Feux BSPP',            color = 0xE74C3C, icon = '🔥' },
    { key = 'societe',             name = '💲・société',                  label = 'Sociétés',             color = 0x2ECC71, icon = '💲' },
    { key = 'section_metier',      name = '💼・section-métier',           label = 'Métiers',              color = 0x2ECC71, icon = '💼' },
    { key = 'concess',             name = '🚗・concess',                  label = 'Concession',           color = 0xF39C12, icon = '🚗' },
    { key = 'agent_immo',          name = '🏠・agent-immo',               label = 'Agence immobilière',   color = 0x2ECC71, icon = '🏠' },
    { key = 'metier_farm',         name = '🏠・métier-farm',              label = 'Farm',                 color = 0x2ECC71, icon = '🌾' },
    { key = 'ltd',                 name = '🏠・ltd',                      label = 'LTD',                  color = 0x1ABC9C, icon = '🏪' },
    { key = 'peche',               name = '❗・pêche',                    label = 'Pêche',                color = 0x1ABC9C, icon = '🎣' },
    { key = 'rsa',                 name = '❗・rsa',                      label = 'RSA',                  color = 0x1ABC9C, icon = '💶' },
    { key = 'boutique',            name = '🎁・boutique',                 label = 'Boutique',             color = 0xF1C40F, icon = '🛒' },
    { key = 'iphone',              name = '📱・iphone',                   label = 'Téléphone',            color = 0x7F8C8D, icon = '📱' },
    { key = 'tweet',               name = '🔷・tweet',                    label = 'Tweets',               color = 0x1DA1F2, icon = '🔷' },
    { key = 'section_illegal',     name = '🏴・section-illégal',          label = 'Illégal',              color = 0x8E44AD, icon = '🏴' },
    { key = 'marche_noir',         name = '💀・marché-noir',              label = 'Marché noir',          color = 0x8E44AD, icon = '💀' },
    { key = 'drogues',             name = '💊・log-drogues',              label = 'Drogues',              color = 0x8E44AD, icon = '💊' },
    { key = 'blanchiment',         name = '💸・blanchiment',              label = 'Blanchiment',          color = 0x8E44AD, icon = '💸' },
    { key = 'demantelement',       name = '👮・démantèlement-blanchiment', label = 'Démantèlement',       color = 0x2E86DE, icon = '👮' },
    { key = 'gofast',              name = '🚗・gofast-voiture',           label = 'Gofast',               color = 0x8E44AD, icon = '🚗' },
    { key = 'contenaires',         name = '💀・contenaires',              label = 'Conteneurs',           color = 0x8E44AD, icon = '📦' },
    { key = 'kidnapping',          name = '💀・kidnapping',               label = 'Kidnapping',           color = 0xE67E22, icon = '💀' },
    { key = 'atm',                 name = '💸・atm',                      label = 'Braquage ATM',         color = 0xE67E22, icon = '🏧' },
    { key = 'braquage_ltd',        name = '💸・braquage-ltd',             label = 'Braquage LTD',         color = 0xE67E22, icon = '💰' },
    { key = 'braquage_banque',     name = '💸・braquage-banque-pop',      label = 'Braquage banque',      color = 0xE67E22, icon = '🏦' },
    { key = 'braquage_bijouterie', name = '💸・braquage-bijouterie',      label = 'Braquage bijouterie',  color = 0xE67E22, icon = '💎' },
    { key = 'cambriolage',         name = '🏠・cambriolage',              label = 'Cambriolages',         color = 0xE67E22, icon = '🏠' },
    -- catégorie parislife-protect
    { key = 'taze_anticheat',      name = '🔰・taze-anticheat',           label = 'Taze',                 color = 0xF1C40F, icon = '⚡' },
    { key = 'bannissements',       name = '🔰・bannissements',            label = 'Bannissements',        color = 0xC0392B, icon = '🔨' },
    { key = 'deban_anticheat',     name = '🔵・deban-anticheat',          label = 'Débannissements',      color = 0x3498DB, icon = '🔓' },
}

local THEMES = {}
for _, t in ipairs(THEMES_ORDER) do THEMES[t.key] = t end

-- anciens noms de salons (version à 12 salons) -> nouveau salon, pour ne rien perdre
local ALIASES = {
    connexions = 'deconnexion', staff = 'admin', jobs = 'section_metier', inventaire = 'log_parislife',
    police = 'pn_gn_armu', ems = 'mort_log', illegal = 'section_illegal', braquages = 'log_parislife',
    commerces = 'ltd', evenements = 'log_parislife', telephone = 'iphone',
}

-- messages sans intérêt pour le staff (démarrage des scripts) : jamais envoyés
local SKIP_PATTERNS = {
    'charg[ée]+ avec succ', 'script loaded', 'a été chargé', '^%s*.- charg[ée]+%s*$',
}

-- même message envoyé deux fois dans ce délai = un seul envoi
local DEDUP_SECONDS = 10

local FOOTER = 'ParisLife RP'
local SEND_INTERVAL = 1200 -- ms entre deux messages sur le même salon (limite Discord)

local function urlFor(theme)
    return GetConvar('prlf_logs_' .. theme, '')
end

local missingWarned = {}
local lastSent = {}

-- nettoyage de la mémoire anti-doublon
CreateThread(function()
    while true do
        Wait(60000)
        local now = os.time()
        for k, ts in pairs(lastSent) do
            if now - ts > DEDUP_SECONDS then lastSent[k] = nil end
        end
    end
end)

-- ----------------------------------------------------------------- mise en forme
local function clip(s, max)
    s = tostring(s or '')
    if #s > max then s = s:sub(1, max - 3) .. '...' end
    return s
end

-- répare les accents cassés (« Ã© » au lieu de « é ») des scripts mal encodés
local CP1252 = { [0x20AC]=0x80,[0x201A]=0x82,[0x0192]=0x83,[0x201E]=0x84,[0x2026]=0x85,[0x2020]=0x86,[0x2021]=0x87,
    [0x02C6]=0x88,[0x2030]=0x89,[0x0160]=0x8A,[0x2039]=0x8B,[0x0152]=0x8C,[0x017D]=0x8E,[0x2018]=0x91,[0x2019]=0x92,
    [0x201C]=0x93,[0x201D]=0x94,[0x2022]=0x95,[0x2013]=0x96,[0x2014]=0x97,[0x02DC]=0x98,[0x2122]=0x99,[0x0161]=0x9A,
    [0x203A]=0x9B,[0x0153]=0x9C,[0x017E]=0x9E,[0x0178]=0x9F }

local function fixAccents(s)
    if type(s) ~= 'string' or not (s:find('Ã', 1, true) or s:find('Â', 1, true) or s:find('â€', 1, true)) then
        return s
    end
    if not utf8.len(s) then return s end
    local out = {}
    for _, cp in utf8.codes(s) do
        local b = cp < 0x80 and cp or (cp >= 0xA0 and cp <= 0xFF and cp) or CP1252[cp]
        if not b then return s end -- vrai caractère spécial : on ne touche à rien
        out[#out + 1] = string.char(b)
    end
    local fixed = table.concat(out)
    if utf8.len(fixed) then return fixed end
    return s
end

local function noPings(s)
    if type(s) ~= 'string' then return s end
    s = fixAccents(s)
    return (s:gsub('@everyone', 'everyone'):gsub('@here', 'here'))
end

-- rend une valeur facile à lire / à copier
local function prettyValue(label, value)
    value = tostring(value or ''):gsub('^%s+', ''):gsub('%s+$', '')
    -- coordonnées : vector3(123.456789, ...) -> 123.5, -456.8, 30.1
    value = value:gsub('vector[34]%(([^%)]+)%)', function(inner)
        local parts = {}
        for n in inner:gmatch('[-%d%.]+') do parts[#parts + 1] = ('%.1f'):format(tonumber(n) or 0) end
        return table.concat(parts, ', ')
    end)
    local l = (label or ''):lower()
    -- identifiants : en `code` pour les copier / les chercher dans Discord en un clic
    if value ~= '' and not value:find('`', 1, true) and (l:find('identifi') or l:find('license') or l:find('licence')
        or l:find('steam') or l:find('discord') or l == 'id' or l:find('^id ') or l:find('plaque')) then
        value = '`' .. value .. '`'
    end
    return value
end

-- « **Joueur :** Jean » / « Joueur : Jean » -> champs Discord (une info par case)
local function descriptionToFields(desc, fields)
    local keep = {}
    for rawLine in (desc .. '\n'):gmatch('(.-)\r?\n') do
        local line = rawLine:gsub('^%s*[%-•]%s+', '') -- puces « - » en début de ligne
        local label, value = line:match('^%s*%*%*(.-)%s*:?%s*%*%*%s*:?%s*(.+)$')
        if not label then label, value = line:match('^%s*([%wÀ-ÿ%s\'%-/%.]-)%s*:%s+(.+)$') end
        if label and value and #label > 0 and #label <= 40 and #fields < 25 then
            label = label:gsub('%*', ''):gsub(':%s*$', '')
            fields[#fields + 1] = { name = label, value = prettyValue(label, value), inline = #value <= 40 }
        elseif line:match('%S') then
            keep[#keep + 1] = line
        end
    end
    return table.concat(keep, '\n')
end

local function cleanEmbed(e, theme)
    if type(e) ~= 'table' then return nil end
    local fields = {}
    local description = e.description and noPings(tostring(e.description)) or nil
    if description then
        description = descriptionToFields(description, fields)
        if description == '' then description = nil end
    end
    local title = e.title and noPings(tostring(e.title)):gsub('%*%*', '') or nil
    if title and title:byte(1) and title:byte(1) < 0xE2 then title = THEMES[theme].icon .. '  ' .. title end
    local out = {
        title = title and clip(title, 256) or nil,
        description = description and clip(description, 4000) or nil,
        color = tonumber(e.color) or THEMES[theme].color,
        footer = { text = FOOTER .. ' • ' .. THEMES[theme].label },
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        thumbnail = e.thumbnail,
        image = e.image,
        url = e.url,
    }
    if type(e.fields) == 'table' then
        for _, f in ipairs(e.fields) do
            if type(f) == 'table' and f.value ~= nil and tostring(f.value) ~= '' and #fields < 25 then
                local name = noPings(tostring(f.name or '-')):gsub('%*', '')
                local value = prettyValue(name, noPings(tostring(f.value)))
                fields[#fields + 1] = { name = name, value = value, inline = #value <= 40 }
            end
        end
    end
    if #fields > 0 then
        for _, f in ipairs(fields) do
            f.name = clip(f.name, 256)
            f.value = clip(f.value, 1024)
        end
        out.fields = fields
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

    -- messages de démarrage de scripts : inutiles pour le staff
    local first = embeds[1]
    local probe = ((first.title or '') .. ' ' .. (first.description or '')):lower()
    for _, pat in ipairs(SKIP_PATTERNS) do
        if probe:find(pat) then return nil end
    end

    return {
        username = 'ParisLife • ' .. THEMES[theme].label,
        embeds = embeds,
        allowed_mentions = { parse = {} }, -- jamais de @everyone dans les logs
    }
end

-- ----------------------------------------------------------------- ID Discord des joueurs
-- Ajoute à chaque log un champ « 🆔 Discord » pour chaque joueur cité :
--   repéré par sa licence / son identifiant, son nom RP, son nom FiveM ou « ID 12 ».
--   Joueur déconnecté : ID Discord retrouvé dans la table prlf_player_activity.
local MAX_TAGGED = 5
local ESX_
local function esx()
    if not ESX_ then
        local ok, obj = pcall(function() return exports.es_extended:getSharedObject() end)
        if ok then ESX_ = obj end
    end
    return ESX_
end

local function plainFind(hay, needle)
    return needle and #needle > 0 and hay:find(needle, 1, true) ~= nil
end

local function onlinePlayers()
    local list = {}
    local E = esx()
    for _, sid in ipairs(GetPlayers()) do
        local src = tonumber(sid)
        local p = { src = src, name = GetPlayerName(src) }
        for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
            local kind, val = id:match('^(%w+):(.+)$')
            if kind == 'license' then p.license = val:lower()
            elseif kind == 'discord' then p.discord = val end
        end
        if E then
            local ok, xp = pcall(E.GetPlayerFromId, src)
            if ok and xp then
                p.identifier = xp.identifier and tostring(xp.identifier):lower() or nil
                local ok2, rp = pcall(function() return xp.getName() end)
                if ok2 and type(rp) == 'string' then p.rp = rp end
            end
        end
        list[#list + 1] = p
    end
    return list
end

local function embedText(e)
    local parts = { e.title or '', e.description or '' }
    for _, f in ipairs(e.fields or {}) do parts[#parts + 1] = (f.name or '') .. ' : ' .. (f.value or '') end
    return table.concat(parts, '\n')
end

local function discordFromDb(identifier)
    local ok, res = pcall(function()
        return MySQL.scalar.await('SELECT `discord_id` FROM `prlf_player_activity` WHERE `identifier` = ? LIMIT 1', { identifier })
    end)
    if ok and res and tostring(res) ~= '' then return tostring(res):gsub('^discord:', '') end
    return nil
end

local function addDiscord(payload)
    local e = payload.embeds and payload.embeds[1]
    if not e then return end
    local text = embedText(e)
    local low = text:lower()
    local found, seen = {}, {}
    local function add(discord, label, license)
        if not discord or seen[discord] or #found >= MAX_TAGGED then return end
        if plainFind(text, '<@' .. discord .. '>') then seen[discord] = true return end -- déjà présent
        seen[discord] = true
        -- la license est ajoutée pour pouvoir retrouver le joueur par sa license (assistant logs du bot)
        local lic = (license and not plainFind(low, license)) and (' • license `' .. license .. '`') or ''
        found[#found + 1] = ('<@%s> `%s`%s%s'):format(discord, discord, label and (' • ' .. label) or '', lic)
    end

    -- numéros « ID 12 » / « (ID: 12) » / « Source : 12 » (pas « ID du ban »)
    local ids = {}
    for n in text:gmatch('%f[%w][Ii][Dd]%s*:?%s*`?(%d+)') do ids[tonumber(n)] = true end
    for n in text:gmatch('[Ss]ource%s*:?%s*`?(%d+)') do ids[tonumber(n)] = true end
    -- « ID joueur : 3 », « ID cible : 3 », « ID serveur : 3 »
    for n in text:gmatch('%f[%w][Ii][Dd]%s+[Jj]oueur%s*:?%s*`?(%d+)') do ids[tonumber(n)] = true end
    for n in text:gmatch('%f[%w][Ii][Dd]%s+[Cc]ible%s*:?%s*`?(%d+)') do ids[tonumber(n)] = true end
    for n in text:gmatch('%f[%w][Ii][Dd]%s+[Ss]erveur%s*:?%s*`?(%d+)') do ids[tonumber(n)] = true end

    local matchedIdents = {}
    for _, p in ipairs(onlinePlayers()) do
        local hit = (p.license and plainFind(low, p.license))
            or (p.identifier and #p.identifier >= 16 and plainFind(low, p.identifier))
            or (p.rp and #p.rp >= 5 and plainFind(low, p.rp:lower()))
            or (p.name and #p.name >= 4 and plainFind(low, p.name:lower()))
            or ids[p.src]
        if hit then
            if p.license then matchedIdents[p.license] = true end
            if p.identifier then matchedIdents[p.identifier] = true end
            if p.discord then add(p.discord, (p.rp or p.name or '?') .. ' (ID ' .. p.src .. ')', p.license)
            else found[#found + 1] = ('Pas de Discord lié • %s (ID %s)'):format(p.rp or p.name or '?', p.src) end
        end
    end

    -- joueurs déconnectés : identifiants de 40 caractères cités dans le log
    local lookups = 0
    for hex in low:gmatch('%x+') do
        if #hex == 40 and not matchedIdents[hex] and lookups < 3 and #found < MAX_TAGGED then
            matchedIdents[hex] = true
            lookups = lookups + 1
            local d = discordFromDb(hex)
            if d then add(d, 'hors ligne') end
        end
    end

    if #found == 0 then return end
    e.fields = e.fields or {}
    if #e.fields >= 25 then return end
    e.fields[#e.fields + 1] = { name = '🆔 Discord', value = table.concat(found, '\n'):sub(1, 1024), inline = false }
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
            if not payload.__d then pcall(addDiscord, payload) payload.__d = true end
            local sendPayload = { username = payload.username, embeds = payload.embeds, allowed_mentions = payload.allowed_mentions }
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
            end, 'POST', json.encode(sendPayload), { ['Content-Type'] = 'application/json' })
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

    theme = ALIASES[theme] or theme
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
    if payload then
        -- anti-doublon : même contenu sur le même salon il y a moins de DEDUP_SECONDS
        local e = payload.embeds[1]
        local key = theme .. '|' .. (e.title or '') .. '|' .. (e.description or '') .. '|' .. json.encode(e.fields or {})
        local now = os.time()
        if lastSent[key] and now - lastSent[key] < DEDUP_SECONDS then return end
        lastSent[key] = now
        enqueue(url, payload)
    end
    if cb then cb(204, '', {}) end
end

local function Send(theme, title, message, color, fields)
    Post(theme, nil, 'POST', { embeds = { { title = title, description = message, color = color, fields = fields } } })
end

exports('Post', Post)

-- retrouve le salon à partir d'un lien de webhook (pour les scripts qui manipulent des liens)
exports('ThemeForUrl', function(url)
    if type(url) ~= 'string' or url == '' then return nil end
    for _, t in ipairs(THEMES_ORDER) do
        if GetConvar('prlf_logs_' .. t.key, '') == url then return t.key end
    end
    return nil
end)

-- liste des salons (utilisée par PRLF_LogsSetup pour les créer sur Discord)
exports('GetChannels', function()
    local list = {}
    for _, t in ipairs(THEMES_ORDER) do list[#list + 1] = { key = t.key, name = t.name } end
    return list
end)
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
