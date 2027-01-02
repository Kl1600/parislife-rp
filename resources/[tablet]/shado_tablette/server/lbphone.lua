LBP = {}

local function cfg() return Config.LbPhone or {} end

function LBP.resource()
    if GetResourceState('lb-phone') == 'started' then return 'lb-phone' end
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and name:lower():match('^lb[%-_ ]?phone') and GetResourceState(name) == 'started' then return name end
    end
    return nil
end

local function ready()
    return cfg().enabled ~= false and LBP.resource() ~= nil
end

local lookups
local function detect()
    local found = {}
    for _, t in ipairs({ 'phone_phones', 'phone_last_phone' }) do
        local ok, rows = pcall(MySQL.query.await, 'SELECT `COLUMN_NAME` AS c FROM information_schema.COLUMNS WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ?', { t })
        local has = {}
        for _, r in ipairs(ok and rows or {}) do has[r.c] = true end
        local number = has.phone_number and 'phone_number' or has.number and 'number' or nil
        if number then
            for _, owner in ipairs({ 'owner_id', 'owner', 'identifier', 'citizenid', 'id' }) do
                if has[owner] and owner ~= number then
                    found[#found + 1] = ('SELECT `%s` FROM `%s` WHERE `%s` = ? LIMIT 1'):format(number, t, owner)
                end
            end
        end
    end
    return found
end

-- Numéro lu dans la base de lb-phone (joueur hors ligne).
function LBP.stored(identifier)
    if not lookups or #lookups == 0 then lookups = detect() end
    for _, sql in ipairs(lookups) do
        local ok, n = pcall(MySQL.scalar.await, sql, { identifier })
        if ok and n and n ~= '' then return tostring(n) end
    end
    return nil
end

-- Source de vérité : la table phone_phones. Le téléphone équipé passe en premier
-- quand lb-phone répond (cas d'un joueur qui possède plusieurs téléphones).
function LBP.number(target)
    if cfg().numbers == false or not target then return nil end
    if ready() then
        local ok, n = pcall(function() return exports[LBP.resource()]:GetEquippedPhoneNumber(target) end)
        if ok and n and n ~= '' then return tostring(n) end
    end
    if type(target) == 'number' then
        local x = ESX.GetPlayerFromId(target)
        target = x and x.identifier
    end
    return target and LBP.stored(target) or nil
end

function LBP.notify(src, title, content)
    if not src or not ready() or cfg().notifications == false then return end
    CreateThread(function()
        local ok, err = pcall(function()
            local number = exports[LBP.resource() or 'lb-phone']:GetEquippedPhoneNumber(src)
            exports[LBP.resource() or 'lb-phone']:SendNotification(number or src, {
                app = cfg().app or 'Services',
                title = tostring(title or 'Tablette'),
                content = tostring(content or ''),
            })
        end)
        if not ok then print(('[shado_tablette] notification lb-phone impossible : %s'):format(err)) end
    end)
end
