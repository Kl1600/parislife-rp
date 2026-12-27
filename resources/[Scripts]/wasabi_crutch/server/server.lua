-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
activeCrutch, activeChair, objects = {}, {}, {}

AddEventHandler('playerDropped', function(reason)
    local obj = NetworkGetEntityFromNetworkId(objects[source])
    if DoesEntityExist(obj) then
        objects[source] = nil
        DeleteEntity(obj)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    local obj

    for k, data in pairs(objects) do
        obj = NetworkGetEntityFromNetworkId(data)
        DeleteEntity(obj)
    end
end)

RegisterNetEvent('wasabi_crutch:sendObject', function(netid)
    local identifier = wsb.getIdentifier(source)
    if not activeCrutch[identifier] then return end
    objects[source] = netid
end)

RegisterNetEvent('wasabi_crutch:giveCrutch', function(target, time)
    local found = false

    if IsResourceAllowed(GetInvokingResource()) then
        found = true
    else
        for i=1, #Config.jobRequirement.jobs do
            if wsb.hasGroup(source, Config.jobRequirement.jobs[i]) then
                found = true
                break
            end
        end
    end

    if found then
        GiveCrutchTarget(target, time)
    else
        GiveCrutchTarget(source, time)
    end
end)

RegisterNetEvent('wasabi_crutch:giveChair', function(target, time)
    local found = false

    if IsResourceAllowed(GetInvokingResource()) then
        found = true
    else
        for i=1, #Config.jobRequirement.jobs do
            if wsb.hasGroup(source, Config.jobRequirement.jobs[i]) then
                found = true
                break
            end
        end
    end

    if found then
        GiveWheelchairTarget(target, time)
    else
        GiveWheelchairTarget(source, time)
    end
end)

-- ParislifeRP : seul le CHU (Config.jobRequirement) peut retirer des béquilles / un fauteuil.
-- Exceptions pour le joueur lui-même : mort, zone gunfight (automatique).
-- Le patient est-il dans la salle prévue (salle A1) et allongé sur une de ses tables ?
-- Renvoie true, ou false + la raison
local function InRemovalRoom(target, kind)
    local room = Config.removalRoom
    if not room or not room.enabled then return true end
    if room.coords.x == 0.0 and room.coords.y == 0.0 then return true end -- salle pas encore configurée
    target = tonumber(target)
    local ped = target and GetPlayerPed(target)
    if not ped or ped == 0 then return false, 'room' end

    if #(GetEntityCoords(ped) - room.coords) > (room.radius or 8.0) then
        return false, 'room'
    end

    -- en fauteuil roulant on ne peut pas s'allonger : la salle suffit
    if room.requireLying and kind ~= 'chair' then
        local bed = Player(target).state.lyingBed
        if type(bed) ~= 'table' or not bed.x then return false, 'lying' end
        if #(vector3(bed.x, bed.y, bed.z) - room.coords) > (room.radius or 8.0) then return false, 'lying' end
    end
    return true
end

local function CanRemove(src, target, kind)
    if IsResourceAllowed(GetInvokingResource()) then return true end
    target = tonumber(target)

    -- Retrait automatique pour soi-même : à la mort ou en zone gunfight
    if target == src then
        local st = Player(src).state
        if st.inGunfight or st.isDead or st.dead then return true end
    end

    for i = 1, #Config.jobRequirement.jobs do
        if wsb.hasGroup(src, Config.jobRequirement.jobs[i]) then
            local ok, reason = InRemovalRoom(target, kind)
            if not ok then
                local label = Config.removalRoom.label or 'la salle prévue'
                local toEms, toPatient
                if reason == 'lying' then
                    toEms = ('Le patient doit être allongé sur la table de la %s pour pouvoir lui retirer ses béquilles ou son fauteuil.'):format(label)
                    toPatient = ('Allongez-vous sur la table de la %s pour qu\'on vous retire vos béquilles ou votre fauteuil.'):format(label)
                else
                    toEms = ('Le patient doit être dans la %s pour pouvoir lui retirer ses béquilles ou son fauteuil.'):format(label)
                    toPatient = ('Rendez-vous dans la %s de l\'hôpital pour qu\'on vous retire vos béquilles ou votre fauteuil.'):format(label)
                end
                TriggerClientEvent('wasabi_bridge:notify', src, 'Salle requise', toEms, 'error')
                if target and target ~= src then
                    TriggerClientEvent('wasabi_bridge:notify', target, 'Salle requise', toPatient, 'inform')
                end
                return false
            end
            return true
        end
    end
    return false
end

-- Retour à l'hôpital : remplace les béquilles par le fauteuil roulant (pour soi uniquement)
RegisterNetEvent('wasabi_crutch:swapToChair', function(time)
    local src = source
    local identifier = wsb.getIdentifier(src)
    if activeCrutch[identifier] then
        activeCrutch[identifier] = nil
        TriggerClientEvent('wasabi_crutch:breakLoop', src)
        SetTimeout(2000, function() GiveWheelchairTarget(src, time) end)
    else
        GiveWheelchairTarget(src, time)
    end
end)

RegisterNetEvent('wasabi_crutch:updateCrutch', function(time, target)
    if not time and not CanRemove(source, target, 'crutch') then return end
    local identifier = wsb.getIdentifier(target)
    if activeChair[identifier] then activeChair[identifier] = nil end
    if not time then
        activeCrutch[identifier] = nil
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
        return
    end
    if activeCrutch[identifier] then
        activeCrutch[identifier] = activeCrutch[identifier] - 1
        if activeCrutch[identifier] < 1 then
            activeCrutch[identifier] = nil
            TriggerClientEvent('wasabi_bridge:notify', target, Strings.crutch_removed, Strings.crutch_removed_desc, 'success')
            TriggerClientEvent('wasabi_crutch:breakLoop', target)
        end
    else
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
    end
end)

RegisterNetEvent('wasabi_crutch:updateChair', function(time, target)
    if not time and not CanRemove(source, target, 'chair') then return end
    local identifier = wsb.getIdentifier(target)
    if not time then
        activeChair[identifier] = nil
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
        return
    end
    if activeChair[identifier] then
        activeChair[identifier] = activeChair[identifier] - 1
        if activeChair[identifier] < 1 then
            activeChair[identifier] = nil
            TriggerClientEvent('wasabi_bridge:notify', target, Strings.chair_removed, Strings.chair_removed_desc, 'success')
            TriggerClientEvent('wasabi_crutch:breakLoop', target)
        end
    else
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
    end
end)

if Config.usableCrutchItem.enabled or Config.usableWheelchairItem.enabled then
    RegisterNetEvent('wasabi_crutch:removeItem', function(item)
        wsb.removeItem(source, item, 1)
    end)
end

if Config.usableCrutchItem.enabled then
    wsb.registerUsableItem(Config.usableCrutchItem.item, function(source)
        TriggerClientEvent('wasabi_crutch:givePlayerCrutch', source, true)
    end)
end

if Config.usableWheelchairItem.enabled then
    wsb.registerUsableItem(Config.usableWheelchairItem.item, function(source)
        TriggerClientEvent('wasabi_crutch:givePlayerChair', source, true)
    end)
end

--Callbacks
lib.callback.register('wasabi_crutch:getPlayerData', function(source, data)
    local newData
    for i=1, #data do
        if not newData then newData = {} end
        newData[#newData + 1] = {
            id = data[i].id,
            name = wsb.getName(data[i].id),
        }
    end
    while not #newData == #data do Wait() end
    return newData
end)

lib.callback.register('wasabi_crutch:checkInjuryTime', function(source)
    local identifier = wsb.getIdentifier(source)
    local data = {
        chair = false,
        crutch = false,
        time = 0
    }
    if activeChair[identifier] and activeCrutch[identifier] then
        if activeChair[identifier] >= activeCrutch[identifier] then
            activeCrutch[identifier] = nil
            data.chair = true
            data.time = activeChair[identifier]
            return data
        else
            activeChair[identifier] = nil
            data.crutch = true
            data.time = activeCrutch[identifier]
            return data
        end
    elseif activeChair[identifier] then
        data.chair = true
        data.time = activeChair[identifier]
        return data
    elseif activeCrutch[identifier] then
        data.crutch = true
        data.time = activeCrutch[identifier]
        return data
    end
end)