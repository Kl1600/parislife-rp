Sperm = {}
Sperm_data = {}

function Sperm:get(name)
    return Sperm_data[name]
end

function Sperm:set(data)
    Sperm_data[data.name] = data
    Sperm:save(data.name)
end

function Sperm:get_all()
    return Sperm_data
end

function Sperm:register(data)
    Sperm_data[data.name] = data
    Sperm:save(data.name)
end

function Sperm:unregister(name)
    Sperm_data[name] = nil
    MySQL.update('DELETE FROM wolfadmin_ranks WHERE name = ?', { name })
end

function Sperm:update(data)
    Sperm_data[data.name] = data
    Sperm:save(data.name)
end

function Sperm:save(rankName)
    if not rankName then
        for name, _ in pairs(Sperm_data) do
            self:save(name)
        end
        return
    end

    local data = Sperm_data[rankName]
    if not data then return end

    MySQL.insert(
        'INSERT INTO wolfadmin_ranks (name, label, color, permissions, skin) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE label = VALUES(label), color = VALUES(color), permissions = VALUES(permissions), skin = VALUES(skin)',
        {
            data.name,
            data.label,
            data.color,
            json.encode(data.permission or {}),
            json.encode(data.skin or {})
        })
end

function Sperm:load()
    local rows = MySQL.Sync.fetchAll('SELECT * FROM wolfadmin_ranks', {})

    if #rows == 0 then
        local content = LoadResourceFile(GetCurrentResourceName(), "data/rank.json")
        if content then
            local decoded = json.decode(content)
            if decoded then
                Sperm_data = decoded
                Sperm:save() -- Mass save
            end
        end
        return
    end

    for _, row in ipairs(rows) do
        Sperm_data[row.name] = {
            name = row.name,
            label = row.label,
            color = row.color,
            permission = json.decode(row.permissions) or {},
            skin = json.decode(row.skin) or {}
        }
    end
end

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:perm:update", function(source, data)
    Sperm:update(data)
    for sourceStaff, value in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:perm:update", sourceStaff, data)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:perm:register", function(source, data)
    Sperm:register(data)
    for sourceStaff, value in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:perm:register", sourceStaff, data)
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:perm:unregister", function(source, data)
    Sperm:unregister(data.name)
    for sourceStaff, value in pairs(staffOnline) do
        TriggerClientEvent("WolfAdmin:perm:unregister", sourceStaff, data.name)
    end
end)

RegisterServerCallback("WolfAdmin:perm:get", function(source, cb)
    cb(Sperm:get_all())
end)


MySQL.ready(function()
    Sperm:load()
end)
