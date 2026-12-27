-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
IsResourceAllowed = function(res)
    if not res then
        return false
    elseif res:lower() == GetCurrentResourceName():lower() then
        return true
    end

    res = res:lower()
    for k, data in pairs(Config.AllowedResources) do
        if res == data:lower() then
            return true
        end
    end
    return false
end

GiveCrutchTarget = function(target, time)
    local identifier = wsb.getIdentifier(target)

    if not time then
        activeCrutch[identifier] = nil
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
    else
        activeCrutch[identifier] = time
        TriggerClientEvent('wasabi_crutch:giveCrutch', target, time)
    end
end

GiveWheelchairTarget = function(target, time)
    local identifier = wsb.getIdentifier(target)

    if not time then
        activeChair[identifier] = nil
        TriggerClientEvent('wasabi_crutch:breakLoop', target)
    else
        activeChair[identifier] = time
        TriggerClientEvent('wasabi_crutch:giveChair', target, time)
    end
end

exports('GiveCrutchTarget', GiveCrutchTarget)
exports('GiveWheelchairTarget', GiveWheelchairTarget)

-- ParislifeRP : retire béquilles ET fauteuil d'un joueur (utilisé par wolf-admin,
-- « Revive (cheater/freekill) »), sans vérification de job ni de salle
ClearInjuryTarget = function(target)
    local identifier = wsb.getIdentifier(target)
    if not identifier then return end
    activeCrutch[identifier] = nil
    activeChair[identifier] = nil
    TriggerClientEvent('wasabi_crutch:breakLoop', target)
end

exports('ClearInjuryTarget', ClearInjuryTarget)
