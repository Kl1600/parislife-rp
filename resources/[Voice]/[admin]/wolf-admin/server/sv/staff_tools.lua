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

local function collectStaffList()
    local staffList = {}
    for identifier, data in pairs(player_data) do
        if data.group and data.group ~= 'user' then
            staffList[#staffList + 1] = {
                identifier = identifier,
                name = data.name,
                group = data.group,
                last_connection = data.last_connection,
                online = WolfAdmin_OnlineSrc(identifier, data) ~= nil,
            }
        end
    end

    table.sort(staffList, function(a, b)
        return (a.name or a.identifier) < (b.name or b.identifier)
    end)

    return staffList
end

RegisterServerCallback('WolfAdmin:staff:getOffline', function(source, cb)
    cb(collectStaffList())
end)

RegisterNetEvent('WolfAdmin:staff:updateGroup', function(identifier, group)
    local src = source
    if not ensureStaff(src) then
        return
    end

    if type(identifier) ~= 'string' or type(group) ~= 'string' then
        return
    end

    local data = player_data[identifier]
    if not data then
        return
    end

    -- ParislifeRP : les changements de rang se font UNIQUEMENT depuis le dashboard staff (menu staff > TAZE)
    TriggerClientEvent('WolfAdmin:notify', src, '~r~Les changements de rang se font uniquement depuis le dashboard staff (menu staff > TAZE).')
    do return end

    data.group = group

    local onlineSrc = WolfAdmin_OnlineSrc(identifier, data) -- ParislifeRP : vrai joueur seulement
    if onlineSrc then
        local target = ESX.GetPlayerFromId(onlineSrc)
        if target then
            target.setGroup(group)
        end
        Splayer:update(onlineSrc, data)
    else
        player_data[identifier] = data
        Splayer:save(identifier)
    end

    TriggerClientEvent("WolfShield:RefreshGrade", src)
    TriggerClientEvent('WolfAdmin:staff:groupUpdated', -1, identifier, group)
    TriggerClientEvent('WolfAdmin:staff:syncOffline', -1, collectStaffList())
end)


RegisterNetEvent('WolfAdmin:inventory:openStaff', function(targetID)
    local src = source
    if not ensureStaff(src) then
        return
    end
    targetID = tonumber(targetID)

    local target = ESX.GetPlayerFromId(targetID)
    if target ~= nil then
        exports.ox_inventory:forceOpenInventory(src, 'player', targetID)
    else
        TriggerClientEvent('WolfAdmin:notify', src, "L'inventaire du joueur est introuvable.")
    end
end)

RegisterNetEvent('WolfAdmin:player:updateIdentity', function(identifier, payload)
    local src = source
    if not ensureStaff(src) then
        return
    end

    if type(identifier) ~= 'string' or type(payload) ~= 'table' then
        return
    end

    local data = player_data[identifier]
    if not data then
        return
    end

    local firstname = payload.firstname or ''
    local lastname = payload.lastname or ''
    local dob = payload.dob or ''
    local sex = payload.sex or ''
    local height = tonumber(payload.height) or payload.height or ''

    MySQL.update(
        'UPDATE users SET firstname = ?, lastname = ?, dateofbirth = ?, sex = ?, height = ? WHERE identifier = ?', {
            firstname,
            lastname,
            dob,
            sex,
            height,
            identifier
        })

    data.esx = data.esx or {}
    data.esx.firstname = firstname
    data.esx.lastname = lastname
    data.esx.dateofbirth = dob
    data.esx.dob = dob
    data.esx.sex = sex
    data.esx.height = height
    local newName = (firstname ~= '' or lastname ~= '') and (firstname .. ' ' .. lastname) or data.name or ''
    if newName ~= '' then
        data.name = newName
        data.esx.rp_name = newName
    end


    local onlineSrc = WolfAdmin_OnlineSrc(identifier, data) -- ParislifeRP : vrai joueur seulement
    if onlineSrc then
        local target = ESX.GetPlayerFromId(onlineSrc)
        if target and target.setName and newName ~= '' then
            target.setName(newName)
        end

        target.set("firstName", firstname)
        target.set("lastName", lastname)
        target.set("dateofbirth", dob)
        target.set("sex", sex)
        target.set("height", height)

        Splayer:update(onlineSrc, data)
    else
        player_data[identifier] = data
        Splayer:save(identifier)
    end

    TriggerClientEvent('WolfAdmin:player:identityUpdated', -1, identifier, data.esx)
end)


local ESX = exports['es_extended']:getSharedObject()

local function getIdentityFromXPlayer(xPlayer)
    if not xPlayer then return nil end
    local firstname = xPlayer.get('firstName') or xPlayer.get('firstname')
    local lastname  = xPlayer.get('lastName') or xPlayer.get('lastname')
    local dob       = xPlayer.get('dateofbirth') or xPlayer.get('dob')
    local sex       = xPlayer.get('sex')
    local height    = xPlayer.get('height')
    return {
        firstname = firstname or '',
        lastname  = lastname or '',
        dob       = dob or '',
        sex       = sex or '',
        height    = height or ''
    }
end

RegisterNetEvent('WolfAdmin:player:requestIdentity', function(identifier)
    local src = source

    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    local identity = getIdentityFromXPlayer(xPlayer)

    if identity then
        TriggerClientEvent('WolfAdmin:player:identityLoaded', src, identifier, identity)
        return
    end

    exports.oxmysql:single(
        'SELECT firstname, lastname, dateofbirth, sex, height FROM users WHERE identifier = ? LIMIT 1',
        { identifier },
        function(row)
            local data = {
                firstname = row and row.firstname or '',
                lastname  = row and row.lastname or '',
                dob       = row and (row.dateofbirth or row.dob) or '',
                sex       = row and row.sex or '',
                height    = row and tostring(row.height or '') or ''
            }
            TriggerClientEvent('WolfAdmin:player:identityLoaded', src, identifier, data)
        end
    )
end)
