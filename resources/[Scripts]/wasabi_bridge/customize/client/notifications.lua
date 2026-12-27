-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

-- Customize this to customize notifications accross all Wasabi Scripts

-- Notifications
ESX = exports.es_extended:getSharedObject()
function WSB.showNotification(title, desc, style, icon, id)
    -- Edit code below to use your own notification system

    -- (This supports wasabi_notify, bridge's built-in notify, and ox_lib is commented out if desired!)
    -- Get wasabi_notify here: https://store.wasabiscripts.com/package/6215100

--[[     if GetResourceState('wasabi_notify') == 'started' then -- If using wasabi_notify, automatic detection
        if style == 'inform' or style == 'primary' then style = 'info' end

        return exports.wasabi_notify:notify(title, desc, Config.Notifications.defaults.time or 3500, style or 'info',
            Config.NotificationSound or Config.Notifications.defaults.sound or false, icon, id)
    end ]]

    --[[
    if GetResourceState('ox_lib') == 'started' then -- If using ox_lib and not wasabi_notfy automatic detection
        if style == 'info' then style = 'inform' end
        exports.ox_lib:notify({
            title = title,
            description = desc or false,
            id = id or false,
            position = 'top-right',
            icon = icon or false,
            duration = 3500,
            type = style or 'inform'
        })
        return
    end
]]                                                        --

    -- ParislifeRP : toutes les notifications Wasabi (ambulance, béquilles...) passent par dNotif
    -- avec le style « Parislife RP » (logo + titre + sous-titre), comme PRLF_Core
    if GetResourceState('dNotif') == 'started' then
        local message = (type(desc) == 'string' and desc ~= '') and desc or (type(title) == 'string' and title or '')
        if message ~= '' then
            exports['dNotif']:SendBrandNotif(message, 5000, 'Général') -- même durée que PRLF_Core
        end
        return true
    end

    ESX.ShowNotification(desc)
    return true -- Secours si dNotif n'est pas lancé

    -- Edit Code above to use your own notification system
end

RegisterNetEvent('wasabi_bridge:notify', function(title, desc, style, icon, id)
    return WSB.showNotification(title, desc, style, icon, id)
end)

exports('showNotification', WSB.showNotification) -- Export for use in other scripts