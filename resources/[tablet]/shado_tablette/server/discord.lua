local D = Config.Discord or {}
local now = PV.now
local recent = {}

local function clean(s, max)
    s = tostring(s or '')
    s = s:gsub('@everyone', '@\226\128\139everyone'):gsub('@here', '@\226\128\139here'):gsub('<@', '<\226\128\139@')
    s = s:gsub('[%c]', ' ')
    if #s > max then s = s:sub(1, max - 1) .. '…' end
    return s
end

function PV.discord(kind, title, desc, fields, dedupe)
    local one = ShadoLogActive()
    if not one and not D.enabled then return false end
    local ev = (D.events or {})[kind] or (one and {})
    if not ev or (not one and ev.enabled == false) then return false end
    local url = (ev.url and ev.url ~= '' and ev.url) or (D.url and D.url ~= '' and D.url) or Config.Webhook
    if not one and (not url or url == '') then return false end
    if dedupe then
        local k = kind .. ':' .. tostring(dedupe)
        local t = now()
        if recent[k] and t - recent[k] < (tonumber(D.timeout) or 8) then return false end
        recent[k] = t
    end
    local fl = {}
    for _, f in ipairs(fields or {}) do
        if f[2] ~= nil and tostring(f[2]) ~= '' then
            fl[#fl + 1] = { name = clean(f[1], 60), value = clean(f[2], 300), inline = f[3] ~= false }
        end
        if #fl >= 10 then break end
    end
    if one then ShadoLog(title or ev.label or kind, desc, fl, (kind == 'gav_expired' or kind == 'gav_long') and { 'police', 'gendarmerie', 'municipale' } or nil) return true end
    local mention = ev.mention and ev.mention ~= '' and ev.mention or nil
    local body = {
        username = D.username or 'Tablette',
        content = mention,
        allowed_mentions = { parse = mention and { 'everyone', 'roles', 'users' } or {} },
        embeds = { {
            title = clean(title or ev.label or kind, 200),
            description = clean(desc or '', 1500),
            color = tonumber(ev.color) or 3447003,
            fields = fl,
            footer = { text = clean(ev.label or kind, 80) },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        } },
    }
    if D.avatar and D.avatar ~= '' then body.avatar_url = D.avatar end
    PerformHttpRequest(url, function(code)
        if code and code >= 400 then print(('^3[shado_pv] Webhook Discord (%s) : HTTP %s^7'):format(kind, tostring(code))) end
    end, 'POST', json.encode(body), { ['Content-Type'] = 'application/json' })
    return true
end
