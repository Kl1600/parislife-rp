local worldBlips = {}
local worldTeleports = {}

local function serialiseBlip(data)
    return {
        id = data.id,
        name = data.name,
        sprite = data.sprite,
        colour = data.colour,
        scale = data.scale,
        shortRange = data.shortRange,
        coords = { x = data.coords.x, y = data.coords.y, z = data.coords.z },
    }
end

local function serialiseTeleport(data)
    return {
        id = data.id,
        name = data.name,
        coords = { x = data.coords.x, y = data.coords.y, z = data.coords.z },
    }
end

local function broadcastBlips()
    local payload = {}
    for _, data in pairs(worldBlips) do
        payload[#payload + 1] = serialiseBlip(data)
    end
    table.sort(payload, function(a, b)
        return (a.name or '') < (b.name or '')
    end)
    TriggerClientEvent('WolfAdmin:world:syncBlips', -1, payload)
end

local function broadcastTeleports()
    local payload = {}
    for _, data in pairs(worldTeleports) do
        payload[#payload + 1] = serialiseTeleport(data)
    end
    table.sort(payload, function(a, b)
        return (a.name or '') < (b.name or '')
    end)
    TriggerClientEvent('WolfAdmin:world:syncTeleports', -1, payload)
end

local function loadWorldState()
    local blipRows = MySQL.Sync.fetchAll('SELECT * FROM wolfadmin_blips', {})
    for _, row in ipairs(blipRows) do
        worldBlips[row.id] = {
            id = row.id,
            name = row.name,
            sprite = row.sprite,
            colour = row.colour,
            scale = row.scale or 1.0,
            shortRange = row.short_range == 1,
            coords = vector3(row.x + 0.0, row.y + 0.0, row.z + 0.0),
        }
    end

    local tpRows = MySQL.Sync.fetchAll('SELECT * FROM wolfadmin_teleports', {})
    for _, row in ipairs(tpRows) do
        worldTeleports[row.id] = {
            id = row.id,
            name = row.name,
            coords = vector3(row.x + 0.0, row.y + 0.0, row.z + 0.0),
        }
    end

    broadcastBlips()
    broadcastTeleports()
end

local function ensureStaff(source)
    if staffOnline[source] then
        return true
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return false
    end

    local identifier = xPlayer.identifier
    local data = player_data[identifier]
    return data and data.group and data.group ~= 'user'
end

RegisterServerCallback('WolfAdmin:world:getBlips', function(source, cb)
    local payload = {}
    for _, data in pairs(worldBlips) do
        payload[#payload + 1] = serialiseBlip(data)
    end
    table.sort(payload, function(a, b)
        return (a.name or '') < (b.name or '')
    end)
    cb(payload)
end)

RegisterServerCallback('WolfAdmin:world:getTeleports', function(source, cb)
    local payload = {}
    for _, data in pairs(worldTeleports) do
        payload[#payload + 1] = serialiseTeleport(data)
    end
    table.sort(payload, function(a, b)
        return (a.name or '') < (b.name or '')
    end)
    cb(payload)
end)

RegisterNetEvent('WolfAdmin:world:createBlip', function(payload)
    local src = source
    if not ensureStaff(src) then
        return
    end

    if type(payload) ~= 'table' or not payload.coords then
        return
    end

    local result = MySQL.insert('INSERT INTO wolfadmin_blips (name, sprite, colour, scale, short_range, x, y, z) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        payload.name or 'Blip',
        tonumber(payload.sprite) or 1,
        tonumber(payload.colour) or 0,
        tonumber(payload.scale) or 1.0,
        payload.shortRange and 1 or 0,
        payload.coords.x,
        payload.coords.y,
        payload.coords.z
    })

    local id = result
    if not id then
        return
    end

    local data = {
        id = id,
        name = payload.name or ('Blip #' .. id),
        sprite = tonumber(payload.sprite) or 1,
        colour = tonumber(payload.colour) or 0,
        scale = tonumber(payload.scale) or 1.0,
        shortRange = payload.shortRange and true or false,
        coords = vector3(payload.coords.x + 0.0, payload.coords.y + 0.0, payload.coords.z + 0.0),
    }

    worldBlips[id] = data
    broadcastBlips()
end)

RegisterNetEvent('WolfAdmin:world:removeBlip', function(id)
    local src = source
    if not ensureStaff(src) then
        return
    end

    id = tonumber(id)
    if not id or not worldBlips[id] then
        return
    end

    MySQL.update('DELETE FROM wolfadmin_blips WHERE id = ?', { id })
    worldBlips[id] = nil
    broadcastBlips()
end)

RegisterNetEvent('WolfAdmin:world:createTeleport', function(payload)
    local src = source
    if not ensureStaff(src) then
        return
    end

    if type(payload) ~= 'table' or not payload.coords then
        return
    end

    local result = MySQL.insert('INSERT INTO wolfadmin_teleports (name, x, y, z) VALUES (?, ?, ?, ?)', {
        payload.name or 'Teleport',
        payload.coords.x,
        payload.coords.y,
        payload.coords.z
    })

    local id = result
    if not id then
        return
    end

    local data = {
        id = id,
        name = payload.name or ('TP #' .. id),
        coords = vector3(payload.coords.x + 0.0, payload.coords.y + 0.0, payload.coords.z + 0.0),
    }

    worldTeleports[id] = data
    broadcastTeleports()
end)

RegisterNetEvent('WolfAdmin:world:removeTeleport', function(id)
    local src = source
    if not ensureStaff(src) then
        return
    end

    id = tonumber(id)
    if not id or not worldTeleports[id] then
        return
    end

    MySQL.update('DELETE FROM wolfadmin_teleports WHERE id = ?', { id })
    worldTeleports[id] = nil
    broadcastTeleports()
end)

AddEventHandler('playerConnecting', function()
    local src = source
    local payload = {}
    for _, data in pairs(worldBlips) do
        payload[#payload + 1] = serialiseBlip(data)
    end
    TriggerClientEvent('WolfAdmin:world:syncBlips', src, payload)

    local teleports = {}
    for _, data in pairs(worldTeleports) do
        teleports[#teleports + 1] = serialiseTeleport(data)
    end
    TriggerClientEvent('WolfAdmin:world:syncTeleports', src, teleports)
end)

MySQL.ready(function()
    loadWorldState()
end)
