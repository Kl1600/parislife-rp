local ESX = exports.es_extended:getSharedObject()
local lastNotify = 0

function StripColourCodes(text)
    return (text:gsub('~%a~', ''))
end

function ShowNotification(text)
    if not Config.Notifications.enabled then return end

    if Config.Notifications.cooldown.enabled then
        local now = GetGameTimer()
        if now - lastNotify < Config.Notifications.cooldown.duration then return end
        lastNotify = now
    end

    ESX.ShowNotification(StripColourCodes(text), Config.Notifications.type)
end

RegisterNetEvent('smartfires:client:notify', function(message)
    ShowNotification(message)
end)
