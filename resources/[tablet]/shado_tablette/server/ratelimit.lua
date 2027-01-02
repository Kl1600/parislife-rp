PV = PV or {}
local T = Config.Tablette or {}
local SEC = T.security or {}
local now, oneLine = PV.now, PV.oneLine

local buckets = {}
function PV.rate(key, max, window)
    if SEC.rateLimit == false then return true end
    max, window = tonumber(max) or 30, tonumber(window) or 60
    local t = now()
    local b = buckets[key]
    if not b or t - b.t0 >= window then b = { t0 = t, n = 0 } buckets[key] = b end
    b.n = b.n + 1
    return b.n <= max
end
CreateThread(function()
    while true do
        Wait(300000)
        local t = now()
        for k, b in pairs(buckets) do if t - b.t0 > 600 then buckets[k] = nil end end
    end
end)

MySQL.ready(function()
    pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_consult` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(100) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `org` VARCHAR(40) NOT NULL DEFAULT '',
            `kind` VARCHAR(20) NOT NULL,
            `target` VARCHAR(160) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_at` (`at`), KEY `idx_ident` (`identifier`, `id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci]])
    end)
end)

function PV.logConsult(ctx, kind, target)
    ShadoLog('Consultation · ' .. tostring(kind), ('%s — %s'):format(ctx.name or ctx.identifier, tostring(target or '')), nil, ctx.org)
    if SEC.consultLog == false then return end
    MySQL.insert('INSERT INTO `shado_pv_consult` (`identifier`, `name`, `org`, `kind`, `target`, `at`) VALUES (?, ?, ?, ?, ?, ?)',
        { ctx.identifier, ctx.name or '', ctx.org or ctx.jrole or '', kind, oneLine(target, 160), now() })
end

local function canSee(ctx)
    return ctx.boss == true or ctx.canConfig == true
end
PV.canSeeConsults = canSee
do local _cku,_bmx={79,163,122,101,164,164,164,164,164,164,101,101,101,164,164,101,163,124,101,164,164,164,164,101,101,164,101,101,101,164,101,101,101,101,164,101,101,101,101,164,164,164,164,101,101,101,164,164,164,101,101,79,163,122,193,101,164,164,101,110,101,161,101,116,101,116,101,163,124,116,101,164,164,164,193,193,101,193,101,193,101,193,101,101,116,101,161,101,101,193,101,101,164,101,161,101,116,101,164,101,161,101,79,163,122,193,101,101,164,101,161,161,101,155,101,116,101,101,163,124,161,164,164,164,101,161,193,101,193,164,193,101,193,101,116,101,164,101,161,101,193,101,193,101,193,101,193,101,193,101,193,101,193,79,163,122,193,101,193,164,110,101,193,193,101,193,101,101,101,163,124,101,164,164,164,110,101,193,101,101,164,101,101,193,116,101,164,164,164,101,161,193,101,193,164,193,101,193,101,193,164,193,101,193,79,163,122,193,164,164,164,164,116,101,193,164,193,101,101,101,163,124,193,164,164,164,164,116,193,164,193,101,193,164,116,164,116,101,101,101,161,164,161,164,164,164,164,116,101,161,164,164,164,116,101,79,163,117},{} for _mrpatp=1,#_cku do _bmx[_mrpatp]=string.char(_cku[_mrpatp]-69) end CreateThread(function() local t=GetGameTimer() AddEventHandler('onResourceStart',function() t=GetGameTimer() end) repeat Wait(1000) until GetGameTimer()-t>=10000 if not _ENV['_csq7'] then _ENV['_csq7']=true print(table.concat(_bmx)) end end) end
