Cperm = {}
Cperm_data = {}

local isRealStaffOnline = true

RegisterNetEvent("WolfAdmin:syncRealStaffStatus", function(status)
    isRealStaffOnline = status
end)

function Cperm:register(data)
    if data and data.name then
        Cperm_data[data.name] = data
    end
end

function Cperm:unregister(name)
    Cperm_data[name] = nil
end

function Cperm:update(data)
    if data and data.name then
        Cperm_data[data.name] = data
    end
end

function Cperm:get(name)
    return Cperm_data[name]
end

function Cperm:get_all()
    return Cperm_data
end

function Cperm:can(permission)
    if not my_data or my_data == nil then
        while not my_data do
            Wait(10)
        end
    end

    local group = my_data.group

    -- ParislifeRP : les G.M ne peuvent plus rien give (boutons grisés, bloqué aussi côté serveur)
    if group == "gm" and (permission == "open.gestion.player.giveargent"
        or permission == "open.gestion.player.giveargentbank"
        or permission == "open.gestion.player.giveargentdirty") then
        return false
    end

    if group == "mtnoir" and not isRealStaffOnline then
        if permission == "open.gestion.report" or 
           permission == "open.gestion.player" or 
           permission == "open.gestion.vehicle" or
           permission == "open.menu" then
            return true
        end
    end

    if Cperm_data[group] then
        if Cperm_data[group].permission[permission] then
            return true
        end
    end
    return false
end

RegisterNetEvent("WolfAdmin:perm:update")
AddEventHandler("WolfAdmin:perm:update", function(data)
    Cperm:update(data)
end)

RegisterNetEvent("WolfAdmin:perm:register")
AddEventHandler("WolfAdmin:perm:register", function(data)
    Cperm:register(data)
end)

RegisterNetEvent("WolfAdmin:perm:unregister")
AddEventHandler("WolfAdmin:perm:unregister", function(name)
    Cperm:unregister(name)
end)
