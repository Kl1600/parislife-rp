if not Config.OxTargetEnabled then return end

local function CopyEmote(target)
    local ent = Entity(target)
    if not ent then 
        SimpleNotify(Translate('no_copy_emote'))
        return 
    end

    local emoteName = ent.state.currentEmote
    
    if emoteName then
        OnEmotePlay(emoteName)
    else
        SimpleNotify(Translate('no_copy_emote'))
    end
end

CreateThread(function()
    local options = {
        {
            name = 'rpemotes:copyEmote',
            icon = 'fa-solid fa-copy',
            label = Translate('copy_emote'),
            action = function(data)
                CopyEmote(data.entity)
            end,
            canInteract = function(entity)
                return not IsPedInAnyVehicle(PlayerPedId(), true) and Entity(entity).state.currentEmote ~= nil
            end
        }
    }
    exports.ox_target:addGlobalPlayer(options)
end)